#!/usr/bin/env bash
# verify.sh — check the Lab 02 shared folder is fixed.
#
# Usage: sudo bash verify.sh [ROOT] [GROUP]
# ROOT defaults to /srv, GROUP defaults to team.
# Prints PASS/FAIL for 5 checks, exits non-zero on failure.
set -u

ROOT="${1:-/srv}"
GROUP="${2:-team}"
SHARED="$ROOT/shared"

PASS=0
FAIL=0

check() {
    local name="$1"; shift
    if "$@" >/dev/null 2>&1; then
        echo "PASS: $name"; PASS=$((PASS + 1))
    else
        echo "FAIL: $name"; FAIL=$((FAIL + 1))
    fi
}

dir_exists() { [ -d "$SHARED" ]; }

dir_group_is_team() {
    [ "$(stat -c %G "$SHARED")" = "$GROUP" ]
}

dir_mode_is_2770() {
    [ "$(stat -c %a "$SHARED")" = "2770" ]
}

group_has_members() {
    local members
    members="$(getent group "$GROUP" | cut -d: -f4)"
    [ -n "$members" ]
}

member_can_write() {
    local member probe
    member="$(getent group "$GROUP" | cut -d: -f4 | cut -d, -f1)"
    [ -n "$member" ] || return 1
    probe="$SHARED/.verify-write"
    sudo -u "$member" bash -c "echo verify > '$probe'" && rm -f "$probe"
}

check "$SHARED exists" dir_exists
check "$SHARED group is $GROUP" dir_group_is_team
check "$SHARED mode is 2770" dir_mode_is_2770
check "group $GROUP has members other than root" group_has_members
check "a team member can write to $SHARED" member_can_write

echo
echo "$PASS passed, $FAIL failed out of 5."
[ "$FAIL" -eq 0 ]
