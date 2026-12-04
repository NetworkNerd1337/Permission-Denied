# Lab 05 — Networking

## Objective

Learn to diagnose a network problem by layer. The
service is running — Lab 04 proved it — but from your
laptop you cannot reach it. Something between "the
process is up" and "the page loads" is lying. Your job
is to find which layer, using `ip`, `ss`, `curl`, DNS,
and `ufw`, before you change anything.

All work in this lab happens **inside the VM** for the
diagnosis, and on your **laptop** for the "can I reach
it" test. Shell into the VM first:

```bash
multipass shell labbox
```

## Prerequisites

- Lab 04 done: `hello.service` is running and answers
  on `http://127.0.0.1:8080/` inside the VM.

## Steps

### 1. Break it

Run the fault injector:

```bash
sudo bash ~/permission-denied/labs/05-networking/break.sh
```

Example output:

```
broken: hello.service is bound to 127.0.0.1 and ufw denies 8080/tcp
```

Two faults at once, on purpose: the service is bound
to loopback only, and the firewall denies the port.
One of them would be enough to break remote access.
You have to find both.

### 2. The symptom

From your laptop (not in the VM), try the page:

```bash
curl -s -o /dev/null -w "%{http_code}\n" --max-time 3 http://<vm-ip>:8080/
```

Use the VM's IPv4 address from `multipass list`. You
will get `000` — no answer at all. (If you get `200`,
the break did not take — re-run `break.sh`.)

`000` is `curl`'s way of saying "I never got a
response." It does not tell you why. Guessing why is
how you waste an afternoon. Instead, diagnose by layer,
from the bottom up.

### 3. Layer 1 — is the process running?

Inside the VM:

```bash
systemctl is-active hello.service
pgrep -af hello.py
```

Example output:

```
active
8123 /usr/bin/python3 /usr/local/bin/hello.py /srv/www 8080 127.0.0.1
```

The service is up. So the fault is not "the service
is down" — Lab 04's problem. Move up a layer.

### 4. Layer 2 — is it listening, and on what address?

```bash
sudo ss -tlnp | grep 8080
```

Example output:

```
LISTEN 0 5 127.0.0.1:8080 0.0.0.0:* users:(("python3",pid=8123,fd=3))
```

Read this line carefully:

- `LISTEN` — the process is accepting connections on
  this port.
- `127.0.0.1:8080` — **only on loopback.** This is the
  first fault. A service bound to `127.0.0.1` answers
  only connections from the same machine. Connections
  from your laptop arrive on the VM's real address
  (10.160.44.12, or whatever yours is), and nothing is
  listening there.
- If it said `0.0.0.0:8080`, it would answer on every
  interface — which is what the fixed unit file in Lab
  04 does.

`ss` is the modern replacement for `netstat`. The flags:
`-t` TCP, `-l` listening, `-n` numeric (no name
lookups), `-p` show the process. Learn this one command
— it answers "is anything listening on this port" in
one line.

### 5. Layer 3 — does it answer locally?

```bash
curl -s -o /dev/null -w "127.0.0.1:8080 -> HTTP %{http_code}\n" http://127.0.0.1:8080/
curl -s -o /dev/null -w "<vm-ip>:8080 -> HTTP %{http_code}\n" --max-time 3 http://<vm-ip>:8080/
```

(Replace `<vm-ip>` with the VM's address from
`multipass list`.)

Example output:

```
127.0.0.1:8080 -> HTTP 200
10.160.44.12:8080 -> HTTP 000
```

Local: 200. On the VM's own address: nothing. That
confirms the bind fault — the service works, but only
for itself. This is the single most common "it works on
the box but not from my laptop" cause there is.

### 6. Layer 4 — what does the firewall say?

Even with the bind fixed, the firewall could still
block you. Check it:

```bash
sudo ufw status verbose
```

Example output:

```
Status: active
Logging: on (low)
Default: deny (incoming), allow (outgoing), deny (routed)
New profiles: skip

To                         Action      From
--                         ------      ----
8080/tcp                   DENY        Anywhere
```

There is the second fault: an explicit `DENY` on
`8080/tcp`. `ufw` (Uncomplicated Firewall) is Ubuntu's
frontend for the kernel firewall. Its default here is
`deny (incoming)` — nothing gets in unless a rule
allows it — and on top of that, this box has an
explicit deny for the port.

Check the whole picture at once with the lab's layer
checker:

```bash
sudo bash ~/permission-denied/labs/05-networking/check-layers.sh
```

It prints the same six layers you just worked through,
in order, and changes nothing.

### 7. Layer 5 — does the name resolve?

One more layer, and the one people blame first and
check last:

```bash
getent hosts hello.labbox
ping -c 1 -W 2 hello.labbox
```

Example output:

```
ping: hello.labbox: Name or service not known
```

`hello.labbox` is not a real hostname — there is no DNS
record for it, and no entry in `/etc/hosts`. That is a
red herring for this lab: you reached the box fine by
IP address, so DNS is not the fault here. But note the
pattern: when a *name* fails and the *IP* works, the
fault is DNS, not the service. `getent hosts <name>`
is the test — it asks the system's name resolver
directly, without `curl` or a browser in the way.

### 8. Fix both faults

**Fix the bind.** The fixed unit file from Lab 04 binds
`0.0.0.0`:

```bash
sudo cp ~/permission-denied/labs/04-services/hello.service.fixed /etc/systemd/system/hello.service
sudo systemctl daemon-reload
sudo systemctl restart hello.service
```

**Fix the firewall.** Remove the deny rule and allow
the port:

```bash
sudo ufw delete deny 8080/tcp
sudo ufw allow 8080/tcp
```

### 9. Prove it — from the laptop

```bash
sudo ss -tlnp | grep 8080
```

Example output:

```
LISTEN 0 5 0.0.0.0:8080 0.0.0.0:* users:(("python3",pid=8123,fd=3))
```

`0.0.0.0:8080` — listening on every interface now.
From your laptop:

```bash
curl -s -o /dev/null -w "%{http_code}\n" --max-time 3 http://<vm-ip>:8080/
```

Example output:

```
200
```

The page loads from outside the VM. Both faults are
fixed.

## The layer checklist

When "I can't reach it" happens again, work down this
list in order and stop at the first layer that fails:

1. **Process** — `systemctl is-active` / `pgrep`.
   Is it running at all?
2. **Listen** — `ss -tlnp`. Is it listening, and on
   which address? (`127.0.0.1` vs `0.0.0.0`.)
3. **Local** — `curl http://127.0.0.1:PORT/`. Does it
   answer itself?
4. **Remote** — `curl http://<vm-ip>:PORT/`. Does it
   answer on its real address?
5. **Firewall** — `sudo ufw status`. Is something
   denying the port?
6. **DNS** — `getent hosts <name>`. Does the name
   resolve? (Only if you are using a name.)

## Check your work

- [ ] `ss -tlnp | grep 8080` shows `0.0.0.0:8080`.
- [ ] `curl` from your laptop to `http://<vm-ip>:8080/`
      returns `200`.
- [ ] `sudo ufw status` shows `8080/tcp` as `ALLOW`,
      not `DENY`.
- [ ] You can explain, without looking, why `curl` to
      `127.0.0.1` worked while `curl` to the VM's IP
      returned `000` before the fix.
- [ ] You know which layer to check first the next
      time a service is unreachable.

## Troubleshooting

- **Still `000` from the laptop after the fix:** did
  you `daemon-reload` and `restart`? `ss` shows the
  truth — if it still says `127.0.0.1:8080`, the old
  unit is still loaded.
- **`ufw delete deny 8080/tcp` says the rule does not
  exist:** the rule may be numbered, or already
  removed. `sudo ufw status numbered` shows rules with
  numbers; `sudo ufw delete 1` removes by number.
- **`curl` to the VM IP works from the VM but not from
  the laptop:** that is a host-side firewall or
  Multipass networking issue, not the VM's. Check the
  VM's address with `multipass list` — Multipass
  assigns a new address if the VM restarts.
- **You want the broken state back:** re-run
  `break.sh`.

## Next

[Lab 06 — Scripting and Automation](../06-scripting-and-automation)
