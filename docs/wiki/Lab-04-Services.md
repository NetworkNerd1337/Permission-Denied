# Lab 04 — Services

Learn how Linux runs things in the background with
systemd: read a service's status, find why it will not
start, fix it, and make it survive a reboot.

All work happens **inside the VM** (`multipass shell
labbox`).

## The broken service

```bash
sudo cp ~/permission-denied/labs/04-services/hello.service /etc/systemd/system/hello.service
sudo systemctl daemon-reload
sudo systemctl start hello.service
sleep 2
sudo systemctl status hello.service --no-pager
```

`Active: failed (Result: exit-code)`, `status=2`,
`Duration: 41ms` — it died almost immediately, which
means it failed to start at all, not under load.

## Find the cause

```bash
sudo journalctl -u hello.service --no-pager -n 20
```

```
Dec 03 23:45:44 labbox python3[7962]: /usr/bin/python3: can't open file '/srv/www/hello.py': [Errno 2] No such file or directory
```

The unit file tells systemd to run a script that does
not exist at that path. `systemctl status` tells you it
failed; `journalctl` tells you why.

## Fix it

Install the script where services live, put the web
content where web content lives, and point the unit at
both:

```bash
sudo cp ~/permission-denied/labs/04-services/hello.py /usr/local/bin/hello.py
sudo chmod +x /usr/local/bin/hello.py
sudo mkdir -p /srv/www
printf '<h1>hello from labbox</h1>\n' | sudo tee /srv/www/index.html
sudo cp ~/permission-denied/labs/04-services/hello.service.fixed /etc/systemd/system/hello.service
sudo systemctl daemon-reload
sudo systemctl start hello.service
sudo systemctl enable hello.service
curl -s http://127.0.0.1:8080/
```

The fixed unit also adds `Restart=on-failure`, and binds
`0.0.0.0` — what that means is Lab 05's whole lesson.

## The commands you will use forever

| Command | What it does |
| --- | --- |
| `systemctl status NAME` | Is it running, and what happened last |
| `systemctl start/stop/restart NAME` | Control it now |
| `systemctl enable/disable NAME` | Control it at boot |
| `systemctl is-active NAME` | One-word state |
| `journalctl -u NAME -n 50` | Its recent log lines |
| `journalctl -u NAME -f` | Follow its log live |
| `systemctl daemon-reload` | Re-read unit files after editing |

`daemon-reload` is mandatory after editing a unit file:
systemd reads unit files once and caches them. Editing
the file without reloading changes nothing.

Full lab, with the unit file explained section by
section:
[lab README](../../labs/04-services).

Next: [Lab 05 — Networking](Lab-05-Networking)
