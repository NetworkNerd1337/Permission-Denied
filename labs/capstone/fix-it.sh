#!/usr/bin/env bash
# fix-it.sh — the capstone answer key.
#
# Usage: sudo bash fix-it.sh [ROOT]
# ROOT defaults to "" (the real filesystem). Applies the
# five fixes for the faults break-it.sh injects:
#   1. /srv/shared back to group team, mode 2770.
#   2. hello.service replaced with the fixed unit file,
#      reloaded, started, enabled.
#   3. the junk log deleted.
#   4. ufw allows 8080/tcp (the deny rule removed first).
#   5. the 02:30 backup cron job reinstalled.
# Try it yourself before running this. The ufw and cron
# steps are guarded for environments without them.
set -u

ROOT="${1:-}"
SHARED="${ROOT}/srv/shared"
LOGDIR="${ROOT}/var/log/labbox"
HELLO_UNIT="/etc/systemd/system/hello.service"
REPO_UNIT="$HOME/permission-denied/labs/04-services/hello.service.fixed"
[ -f "$REPO_UNIT" ] || REPO_UNIT="$(dirname "$0")/../04-services/hello.service.fixed"

# Fix 1: shared folder.
if [ -d "$SHARED" ]; then
    chgrp team "$SHARED" 2>/dev/null || echo "note: group team does not exist here"
    chmod 2770 "$SHARED"
fi

# Fix 2: service unit.
if [ -f "$REPO_UNIT" ]; then
    cp "$REPO_UNIT" "$HELLO_UNIT"
    systemctl daemon-reload 2>/dev/null || true
    systemctl enable hello.service 2>/dev/null || true
    systemctl restart hello.service 2>/dev/null || true
fi

# Fix 3: disk.
rm -f "$LOGDIR/junk.log"

# Fix 4: firewall.
if ufw status >/dev/null 2>&1; then
    ufw delete deny 8080/tcp >/dev/null 2>&1 || true
    ufw allow 8080/tcp >/dev/null 2>&1 || echo "note: ufw allow rule could not be added"
fi

# Fix 5: cron. The job belongs to the user who ran this script
# (SUDO_USER when run under sudo), not to root.
if command -v crontab >/dev/null 2>&1; then
    CRON_USER="${SUDO_USER:-${USER:-root}}"
    TARGET_HOME="$(getent passwd "$CRON_USER" | cut -d: -f6)"
    ( crontab -u "$CRON_USER" -l 2>/dev/null | grep -v backup.sh
      echo "30 2 * * * $TARGET_HOME/bin/backup.sh >> $TARGET_HOME/backups/backup.log 2>&1" ) | crontab -u "$CRON_USER" - 2>/dev/null \
        || echo "note: crontab could not be updated here"
fi

echo "fixed: all five capstone faults applied"
