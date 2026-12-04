#!/usr/bin/env bash
# break-it.sh — break the capstone box (five faults).
#
# Usage: sudo bash break-it.sh [ROOT]
# ROOT defaults to "" (the real filesystem). In CI the
# drill uses a scratch root instead. Faults:
#   1. /srv/shared back to root-only, mode 700.
#   2. hello.service points at a missing file.
#   3. a junk log fills the disk (JUNK_SIZE_MB, default
#      2048; set lower for small scratch disks).
#   4. ufw denies 8080/tcp.
#   5. the backup cron job is removed.
# The ufw and cron steps are guarded: if the tool is not
# usable in the environment they print a note and the
# script continues with the other faults.
set -u

ROOT="${1:-}"
JUNK_SIZE_MB="${JUNK_SIZE_MB:-2048}"
SHARED="${ROOT}/srv/shared"
LOGDIR="${ROOT}/var/log/labbox"
HELLO_UNIT="/etc/systemd/system/hello.service"
# The backup job belongs to the user who ran this script
# (SUDO_USER when run under sudo), not to root.
CRON_USER="${SUDO_USER:-${USER:-root}}"

# Fault 1: shared folder locked down again.
if [ -d "$SHARED" ]; then
    chown root:root "$SHARED"
    chmod 700 "$SHARED"
else
    echo "note: $SHARED does not exist here — permissions fault skipped"
fi

# Fault 2: service points at a file that does not exist.
if [ -f "$HELLO_UNIT" ]; then
    cat > "$HELLO_UNIT" <<'EOF'
[Unit]
Description=Labbox hello web service
After=network.target

[Service]
Type=simple
ExecStart=/usr/bin/python3 /srv/www/hello.py /srv/www 8080

[Install]
WantedBy=multi-user.target
EOF
    systemctl daemon-reload 2>/dev/null || true
    systemctl restart hello.service 2>/dev/null || true
else
    echo "note: no hello.service unit here — service fault skipped"
fi

# Fault 3: a runaway log fills the disk.
mkdir -p "$LOGDIR"
fallocate -l "${JUNK_SIZE_MB}M" "$LOGDIR/junk.log" 2>/dev/null \
    || echo "note: could not allocate ${JUNK_SIZE_MB}M junk log here"

# Fault 4: firewall denies the port.
if ufw --force enable >/dev/null 2>&1; then
    ufw deny 8080/tcp >/dev/null 2>&1 || echo "note: ufw deny rule could not be added"
else
    echo "note: ufw could not be enabled here — firewall fault skipped"
fi

# Fault 5: the backup cron job is gone.
if crontab -u "$CRON_USER" -l >/dev/null 2>&1; then
    crontab -u "$CRON_USER" -l 2>/dev/null | grep -v backup.sh | crontab -u "$CRON_USER" - 2>/dev/null \
        || echo "note: crontab could not be updated here"
else
    echo "note: no crontab for $CRON_USER here — cron fault skipped"
fi

echo "broken: 5 faults injected"
echo "  1. $SHARED is root-only again (mode 700)"
echo "  2. hello.service points at a missing file (service down)"
echo "  3. a ${JUNK_SIZE_MB} MB junk log is filling the disk"
echo "  4. ufw denies 8080/tcp"
echo "  5. the backup cron job is gone"
