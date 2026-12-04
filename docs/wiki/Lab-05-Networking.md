# Lab 05 — Networking

Learn to diagnose a network problem by layer. The
service is running — Lab 04 proved it — but from your
laptop you cannot reach it. Something between "the
process is up" and "the page loads" is lying.

## Break it

Inside the VM:

```bash
sudo bash ~/permission-denied/labs/05-networking/break.sh
```

Two faults at once, on purpose: the service is bound to
loopback only, and the firewall denies the port.

## The layer checklist

Work down this list in order and stop at the first layer
that fails:

1. **Process** — `systemctl is-active hello.service` /
   `pgrep -af hello.py`. Is it running at all?
2. **Listen** — `sudo ss -tlnp | grep 8080`. Is it
   listening, and on which address? `127.0.0.1:8080`
   answers only on the same machine; `0.0.0.0:8080`
   answers on every interface.
3. **Local** — `curl http://127.0.0.1:8080/`. Does it
   answer itself? (200 here, `000` on the VM's real
   address, confirms the bind fault.)
4. **Remote** — `curl http://<vm-ip>:8080/` from your
   laptop. Does it answer on its real address?
5. **Firewall** — `sudo ufw status`. Is something
   denying the port? (`8080/tcp DENY Anywhere` is the
   second fault.)
6. **DNS** — `getent hosts hello.labbox`. Does the name
   resolve? (Only if you are using a name. When a name
   fails and the IP works, the fault is DNS, not the
   service.)

Run the whole checklist at once, read-only:

```bash
sudo bash ~/permission-denied/labs/05-networking/check-layers.sh
```

## Fix both faults

```bash
sudo cp ~/permission-denied/labs/04-services/hello.service.fixed /etc/systemd/system/hello.service
sudo systemctl daemon-reload
sudo systemctl restart hello.service
sudo ufw delete deny 8080/tcp
sudo ufw allow 8080/tcp
```

Then prove it from your laptop:

```bash
curl -s -o /dev/null -w "%{http_code}\n" --max-time 3 http://<vm-ip>:8080/
```

You want `200`.

Full lab, with the `ss` line read field by field and the
troubleshooting list:
[lab README](../../labs/05-networking).

Next: [Lab 06 — Scripting and Automation](Lab-06-Scripting-and-Automation)
