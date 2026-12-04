# Troubleshooting

Real failure modes, and what to do about them. Every
entry here is something a learner actually hit, or a
fault the labs deliberately create.

## Setup

- **`snap install multipass` says snapd is missing**
  (non-Ubuntu Linux): install `snapd` first — see the
  Snap Store docs for your distribution — then retry.
- **`multipass launch` fails with a virtualization
  error:** on Windows, enable Virtual Machine Platform
  and reboot. On macOS, you need macOS 14 or later. On
  Linux, your CPU needs virtualization extensions
  (Intel VT-x / AMD-V) enabled in the BIOS.
- **`multipass shell` hangs:** the VM is probably still
  booting. Wait a few seconds and retry. `multipass
  info labbox` shows the state.
- **Out of disk:** the VM takes 20 GB. Free space on
  the host, or delete the VM (`multipass delete labbox`
  then `multipass purge`) and relaunch with a smaller
  `--disk`.

## Permissions

- **Still "Permission denied" after the fix:** did the
  user's session start before they joined the group?
  Group membership applies at login. Use a fresh
  `sudo -u alice` (new login) or `newgrp team`.
- **`chgrp: changing group ... Operation not
  permitted`:** you forgot `sudo`. Only root (or the
  file's owner, for a group change, and only to a group
  you belong to) can change a file's group.
- **`usermod -G team alice` removed alice from `sudo`:**
  that is the `-a` lesson. Re-add with
  `sudo usermod -aG sudo alice`.

## Processes

- **`kill` says "No such process":** the PID is already
  gone — maybe you killed it, or it exited. Run
  `pgrep -a yes` again to see what is actually there.
- **`pgrep` finds `yes` but `kill` does nothing:** you
  may be killing the wrong PID. `pgrep -a` shows the
  full command line; make sure it is the runaway.
- **The runaway keeps coming back:** you are starting
  it again with `runaway.sh start` and forgetting.
  `runaway.sh stop` cleans it up.

## Services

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

## Networking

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

## Scripting and cron

- **`crontab -l` says "no crontab for ubuntu":** that
  is normal before you add your first job. The
  `( crontab -l 2>/dev/null; echo ... ) | crontab -`
  pattern handles it.
- **The backup job never runs:** check the log at
  `~/backups/backup.log` first. Then check the cron
  daemon is running: `systemctl status cron`. Then
  check the path in the crontab line — a relative path
  is the usual cause.
- **The proof job never fires:** cron runs on minute
  boundaries. `sleep 75` covers one boundary, but if
  you started just after a boundary, you may need up
  to 60 more seconds. Wait and check again.

## The nuclear option

If the box is in a state you cannot recover, rebuild it:

```bash
bash tools/reset-box.sh
```

Then re-run `labs/00-setup/check-env.sh` and redo the
lab you were on. The box is disposable; your notes are
not.

Next: [Contributing](Contributing)
