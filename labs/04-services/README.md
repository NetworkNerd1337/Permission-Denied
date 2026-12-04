# Lab 04 — Services

## Objective

Learn how Linux runs things in the background with
systemd: read a service's status, find why it will not
start, fix it, and make it survive a reboot. The service
in this lab is broken in the most common way a service
breaks — it points at a file that is not there — and the
whole lab is learning where to look for that fact.

All work in this lab happens **inside the VM**. Shell in
first:

```bash
multipass shell labbox
```

## Prerequisites

- Lab 00 done: `labbox` is running.
- Lab 03 done: you can find a process and read its
  state.

## Steps

### 1. Meet the service

The box has a tiny demo web service: `hello.service`,
a static page served on port 8080. Its unit file is
already on the box? No — it is in the repo. Copy it
into place and try to start it:

```bash
sudo cp ~/permission-denied/labs/04-services/hello.service /etc/systemd/system/hello.service
sudo systemctl daemon-reload
sudo systemctl start hello.service
sleep 2
sudo systemctl status hello.service --no-pager
```

Example output:

```
× hello.service - Labbox hello web service
     Loaded: loaded (/etc/systemd/system/hello.service; disabled; preset: enabled)
     Active: failed (Result: exit-code) since Thu 2026-12-03 23:45:44 UTC; 1s ago
   Duration: 41ms
    Process: 7962 ExecStart=/usr/bin/python3 /srv/www/hello.py /srv/www 8080 (code=exited, status=2)
   Main PID: 7962 (code=exited, status=2)
        CPU: 31ms
```

Read it carefully:

- `Active: failed (Result: exit-code)` — the service
  is down, and it exited with an error code.
- `code=exited, status=2` — the process exited with
  status 2, which for Python means "I could not even
  start" (a missing file, a bad argument).
- `Duration: 41ms` — it died almost immediately. A
  service that dies in milliseconds did not fail under
  load; it failed to start at all.

Note the `sleep 2` before checking: `systemctl start`
returns as soon as the start is *requested*, and the
service's state settles a beat later. Checking
instantly can show you a stale state.

### 2. Find the cause in the journal

`systemctl status` tells you it failed. `journalctl`
tells you why:

```bash
sudo journalctl -u hello.service --no-pager -n 20
```

Example output:

```
Dec 03 23:45:44 labbox systemd[1]: Started hello.service - Labbox hello web service.
Dec 03 23:45:44 labbox python3[7962]: /usr/bin/python3: can't open file '/srv/www/hello.py': [Errno 2] No such file or directory
Dec 03 23:45:44 labbox systemd[1]: hello.service: Main process exited, code=exited, status=2/INVALIDARGUMENT
Dec 03 23:45:44 labbox systemd[1]: hello.service: Failed with result 'exit-code'.
```

There it is: `can't open file '/srv/www/hello.py'`.
The unit file tells systemd to run a script that does
not exist at that path. Confirm for yourself:

```bash
ls -l /srv/www/hello.py
```

Example output:

```
ls: cannot access '/srv/www/hello.py': No such file or directory
```

### 3. Look at the unit file

```bash
cat /etc/systemd/system/hello.service
```

Example output:

```
[Unit]
Description=Labbox hello web service
After=network.target

[Service]
Type=simple
ExecStart=/usr/bin/python3 /srv/www/hello.py /srv/www 8080

[Install]
WantedBy=multi-user.target
```

A unit file has three sections:

- `[Unit]` — what it is, and what it starts after.
- `[Service]` — how to run it. `ExecStart` is the
  command. `Type=simple` means "the process you start
  *is* the service."
- `[Install]` — `WantedBy=multi-user.target` means
  "start this at boot, once the system reaches
  multi-user mode" — but only once it is *enabled*.

The fault is the `ExecStart` path. The script lives in
the repo, not at `/srv/www/hello.py`. It was never
installed there.

### 4. Fix it properly

Installing the script is a real sysadmin task, not a
workaround: put the script where services live, put the
web content where web content lives, and point the unit
at both:

```bash
sudo cp ~/permission-denied/labs/04-services/hello.py /usr/local/bin/hello.py
sudo chmod +x /usr/local/bin/hello.py
sudo mkdir -p /srv/www
printf '<h1>hello from labbox</h1>\n' | sudo tee /srv/www/index.html
```

Now replace the unit file with the fixed one from the
repo, which also adds a restart policy:

```bash
sudo cp ~/permission-denied/labs/04-services/hello.service.fixed /etc/systemd/system/hello.service
cat /etc/systemd/system/hello.service
```

Example output:

```
[Unit]
Description=Labbox hello web service
After=network.target

[Service]
Type=simple
ExecStart=/usr/bin/python3 /usr/local/bin/hello.py /srv/www 8080 0.0.0.0
Restart=on-failure
RestartSec=2

[Install]
WantedBy=multi-user.target
```

Two changes from the broken version: the `ExecStart`
path now points at the installed script, and
`Restart=on-failure` tells systemd to try again if the
process dies later. (The `0.0.0.0` at the end is the
bind address — what it means is Lab 05's whole lesson.
For now: it makes the service answer on the VM's real
address, not only on loopback.)

### 5. Reload, start, enable

```bash
sudo systemctl daemon-reload
sudo systemctl start hello.service
sleep 1
sudo systemctl status hello.service --no-pager
```

Example output:

```
● hello.service - Labbox hello web service
     Loaded: loaded (/etc/systemd/system/hello.service; disabled; preset: enabled)
     Active: active (running) since Thu 2026-12-03 23:46:01 UTC; 1s ago
   Main PID: 8123 (python3)
        CPU: 12ms
```

(Note the `Loaded` line still says `disabled` — the
service is running now, but it would not start at boot
yet. `enable` is the next command.)

`daemon-reload` is mandatory after editing a unit file:
systemd reads unit files once and caches them. Editing
the file without reloading changes nothing — a classic
"but I fixed it!" mistake.

Now make it survive a reboot:

```bash
sudo systemctl enable hello.service
```

Example output:

```
Created symlink /etc/systemd/system/multi-user.target.wants/hello.service → /etc/systemd/system/hello.service.
```

`enable` does not start anything. It creates a symlink
so the service starts at boot. `start` starts it now.
You almost always want both. Confirm the page answers:

```bash
curl -s http://127.0.0.1:8080/
```

Example output:

```
<h1>hello from labbox</h1>
```

### 6. The commands you will use forever

| Command | What it does |
| --- | --- |
| `systemctl status NAME` | Is it running, and what happened last |
| `systemctl start/stop/restart NAME` | Control it now |
| `systemctl enable/disable NAME` | Control it at boot |
| `systemctl is-active NAME` | One-word state: `active`, `failed`, `inactive` |
| `journalctl -u NAME -n 50` | Its recent log lines |
| `journalctl -u NAME -f` | Follow its log live (Ctrl+C to quit) |
| `systemctl daemon-reload` | Re-read unit files after editing |

## Check your work

- [ ] `systemctl is-active hello.service` prints
      `active`.
- [ ] `curl -s http://127.0.0.1:8080/` prints the
      hello page.
- [ ] `systemctl is-enabled hello.service` prints
      `enabled`.
- [ ] You can explain, from the journal, why the
      original unit failed — in one sentence.
- [ ] You know the difference between `start` and
      `enable`, and when to run `daemon-reload`.

## Troubleshooting

- **Still `failed` after the fix:** did you run
  `daemon-reload`? Did you copy the *fixed* unit file
  over the broken one? `systemctl status` shows the
  loaded path — check it matches.
- **`curl` says connection refused:** the service is
  not listening. `systemctl status` first, then
  `journalctl -u hello.service -n 20`. The answer is
  almost always in the last five lines of the journal.
- **`systemctl enable` says "Created symlink" but the
  service is not running:** enable is for boot, not
  now. Run `systemctl start` too.
- **You want the broken state back:** copy the broken
  unit file over the fixed one, `daemon-reload`, and
  `systemctl restart hello.service`. It will fail again
  the same way.

## Next

[Lab 05 — Networking](../05-networking)
