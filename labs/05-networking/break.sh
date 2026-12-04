#!/usr/bin/env bash
# break.sh — break the Lab 05 network path (two faults).
#
# Usage: sudo bash break.sh
# Run INSIDE the VM, after Lab 04. Faults:
#   1. hello.service is rebound to 127.0.0.1 (loopback
#      only), so it answers locally but not on the VM's
#      real address.
#   2. ufw explicitly denies 8080/tcp.
# The Lab 04 fixed unit file and `ufw allow` undo this.
# ufw steps are guarded: if the firewall backend is not
# available in the environment, they print a note and
# the script still breaks fault 1.
set -euo pipefail

cat > /etc/systemd/system/hello.service <<'EOF'
[Unit]
Description=Labbox hello web service
After=network.target

[Service]
Type=simple
ExecStart=/usr/bin/python3 /usr/local/bin/hello.py /srv/www 8080 127.0.0.1
Restart=on-failure
RestartSec=2

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl restart hello.service

if ufw --force enable >/dev/null 2>&1; then
    ufw deny 8080/tcp >/dev/null 2>&1 || echo "note: ufw deny rule could not be added"
else
    echo "note: ufw could not be enabled here — firewall fault skipped"
fi

echo "broken: hello.service is bound to 127.0.0.1 and ufw denies 8080/tcp"
