# Lab 06 — Scripting and Automation

Write a small script that does something useful on its
own, make it executable, schedule it with `cron`, and
prove it ran. A backup that nobody has ever tested is
not a backup — it is a hope.

All work happens **inside the VM** (`multipass shell
labbox`).

## Write the script

`~/bin/backup.sh` backs up `/srv/shared` into a dated
tarball in `~/backups/` and keeps the newest 7:

```bash
mkdir -p ~/bin ~/backups
cat > ~/bin/backup.sh <<'EOF'
#!/usr/bin/env bash
set -euo pipefail

SRC="${1:-/srv/shared}"
DEST="${2:-$HOME/backups}"

mkdir -p "$DEST"
STAMP="$(date +%Y-%m-%d-%H%M%S)"
ARCHIVE="$DEST/backup-$STAMP.tar.gz"

tar -czf "$ARCHIVE" -C "$(dirname "$SRC")" "$(basename "$SRC")"

( ls -t "$DEST"/backup-*.tar.gz 2>/dev/null || true ) \
    | tail -n +8 | xargs -r rm -f

echo "backup done: $ARCHIVE"
EOF
chmod +x ~/bin/backup.sh
~/bin/backup.sh
```

`set -euo pipefail` is the first line of every script
you write from now on: exit on any error, on an unset
variable, and on any failure inside a pipeline.

A finished copy is in the repo at
`labs/06-scripting-and-automation/backup.sh` — write
your own first, then compare.

## Prove you can restore it

```bash
mkdir -p /tmp/restore-test
tar -xzf ~/backups/backup-*.tar.gz -C /tmp/restore-test
cat /tmp/restore-test/shared/notes.txt
rm -rf /tmp/restore-test
```

A backup you have never listed or restored is not a
backup. `tar -tzf` lists without extracting.

## Schedule it

```bash
( crontab -l 2>/dev/null; echo "30 2 * * * /home/ubuntu/bin/backup.sh >> /home/ubuntu/backups/backup.log 2>&1" ) | crontab -
crontab -l
```

`30 2 * * *` is 02:30 every day. The `>>` appends the
script's output to `backup.log` — a cron job that logs
nowhere is a cron job you cannot debug.

Prove the schedule works without waiting until 02:30:
add a temporary one-minute job (`* * * * * date >>
/tmp/cron-proof.txt`), watch two lines appear a minute
apart, then remove it.

## Two cron gotchas

- **Cron runs with a minimal environment.** Use
  absolute paths everywhere — in the crontab line and
  inside the script.
- **Cron runs as the user who owns the crontab.** The
  backup job runs as `ubuntu`, so it can read
  `/srv/shared` only because `ubuntu` is in the `team`
  group (Lab 02).

Full lab, with the script explained line by line:
[lab README](../../labs/06-scripting-and-automation).

Next: [Capstone](Capstone)
