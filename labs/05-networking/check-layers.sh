#!/usr/bin/env bash
# check-layers.sh — diagnose hello.service by layer.
#
# Usage: sudo bash check-layers.sh
# Read-only: prints what it finds at each layer and
# changes nothing. The layers match the Lab 05 README:
#   1. process, 2. listen, 3. local, 4. remote,
#   5. firewall, 6. DNS.
set -u

PORT=8080
HOST_IP="$(hostname -I 2>/dev/null | awk '{print $1}')"

echo "== Layer 1: is the process running?"
systemctl is-active hello.service || true
pgrep -af "hello.py" || echo "no hello.py process"

echo
echo "== Layer 2: is it listening? (and on what address?)"
ss -tlnp 2>/dev/null | grep ":$PORT " || echo "nothing listening on $PORT"

echo
echo "== Layer 3: does it answer locally?"
curl -s -o /dev/null -w "127.0.0.1:$PORT -> HTTP %{http_code}\n" --max-time 3 "http://127.0.0.1:$PORT/" || true

echo
echo "== Layer 4: does it answer on the VM address ($HOST_IP)?"
curl -s -o /dev/null -w "$HOST_IP:$PORT -> HTTP %{http_code}\n" --max-time 3 "http://$HOST_IP:$PORT/" || true

echo
echo "== Layer 5: what does the firewall say?"
ufw status 2>/dev/null | grep -E "8080|Status" || echo "ufw not available, or no 8080 rule"

echo
echo "== Layer 6: does the name resolve?"
getent hosts hello.labbox || echo "hello.labbox: no DNS record"
