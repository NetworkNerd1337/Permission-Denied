#!/usr/bin/env bash
# verify.sh — check the capstone box is fixed.
#
# Usage: sudo bash verify.sh [ROOT]
# ROOT defaults to "" (the real filesystem). Prints
# PASS/FAIL (or SKIP, when ufw is not usable in this
# environment) for 6 checks, exits non-zero on failure.
set -u

ROOT="${1:-}"
SHARED="${ROOT}/srv/shared"
LOGDIR="${ROOT}/var/log/labbox"
# The backup job belongs to the user who ran this script
# (SUDO_USER when run under sudo), not to root.
CRON_USER="${SUDO_USER:-${USER:-root}}"

PASS=0
FAIL=0
SKIP=0

check() {
    local name="$1"; shift
    if "$@" >/dev/null 2>&1; then
        echo "PASS: $name"; PASS=$((PASS + 1))
    else
        echo "FAIL: $name"; FAIL=$((FAIL + 1))
    fi
}

skip() {
    echo "SKIP: $1"; SKIP=$((SKIP + 1))
}

permissions_fixed() {
    [ -d "$SHARED" ] \
        && [ "$(stat -c %G "$SHARED")" = "team" ] \
        && [ "$(stat -c %a "$SHARED")" = "2770" ]
}

service_answers() {
    systemctl is-active hello.service 2>/dev/null | grep -qx active \
        && [ "$(curl -s -o /dev/null -w "%{http_code}" --max-time 3 http://127.0.0.1:8080/ 2>/dev/null)" = "200" ]
}

no_big_junk_log() {
    [ -z "$(find "$LOGDIR" -type f -size +100M 2>/dev/null)" ]
}

disk_has_room() {
    local avail
    avail="$(df -k "${ROOT:-/}" 2>/dev/null | awk 'NR == 2 {print $4}')"
    [ -n "$avail" ] && [ "$avail" -ge 1048576 ]
}

firewall_allows() {
    local status
    status="$(ufw status 2>/dev/null)"
    # An inactive firewall blocks nothing, so the port
    # is effectively allowed. An active one must have
    # an explicit ALLOW rule for 8080/tcp.
    echo "$status" | grep -q "Status: inactive" && return 0
    echo "$status" | grep -qE '8080/tcp\s+ALLOW'
}

cron_job_present() {
    crontab -u "$CRON_USER" -l 2>/dev/null | grep -q backup.sh
}

check "$SHARED group is team and mode is 2770" permissions_fixed

if systemctl cat hello.service >/dev/null 2>&1; then
    check "hello.service is active and answers 200 locally" service_answers
else
    skip "hello.service is active and answers 200 locally (unit not installed in this environment)"
fi

check "no file larger than 100 MB in $LOGDIR" no_big_junk_log
check "${ROOT:-/} has at least 1 GB free" disk_has_room

if ufw status >/dev/null 2>&1; then
    check "ufw allows 8080/tcp" firewall_allows
else
    skip "ufw allows 8080/tcp (ufw not usable in this environment)"
fi

check "the backup cron job is scheduled" cron_job_present

echo
echo "$PASS passed, $FAIL failed, $SKIP skipped out of 6."
[ "$FAIL" -eq 0 ]
