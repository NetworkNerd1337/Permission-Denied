# Lab 06 — Scripting and Automation

## Objective

Write a small script that does something useful on its
own, make it executable, schedule it with `cron`, and
prove it ran. A backup that nobody has ever tested is
not a backup — it is a hope. This lab is where you stop
hoping.

All work in this lab happens **inside the VM**. Shell in
first:

```bash
multipass shell labbox
```

## Prerequisites

- Lab 02 done: `/srv/shared` exists and is the team's
  folder. The backup script backs it up.

## Steps

### 1. Write the script

Create a `bin` directory in your home folder and write
the backup script there:

```bash
mkdir -p ~/bin ~/backups
cat > ~/bin/backup.sh <<'EOF'
#!/usr/bin/env bash
# backup.sh — back up one directory into a dated tarball.
set -euo pipefail

SRC="${1:-/srv/shared}"
DEST="${2:-$HOME/backups}"

mkdir -p "$DEST"
STAMP="$(date +%Y-%m-%d-%H%M%S)"
ARCHIVE="$DEST/backup-$STAMP.tar.gz"

tar -czf "$ARCHIVE" -C "$(dirname "$SRC")" "$(basename "$SRC")"

# Keep the newest 7 backups, delete older ones.
( ls -t "$DEST"/backup-*.tar.gz 2>/dev/null || true ) \
    | tail -n +8 | xargs -r rm -f

echo "backup done: $ARCHIVE"
EOF
```

A finished copy of the same script is in the repo at
`labs/06-scripting-and-automation/backup.sh` — write
your own first, then compare.

What the script does, line by line:

- `set -euo pipefail` — exit on any error, on an unset
  variable, and on any failure inside a pipeline. This
  is the first line of every script you write from now
  on.
- `SRC` and `DEST` take arguments, with sane defaults.
- `tar -czf` makes a compressed archive. `-C` changes
  directory first, so the archive contains `shared/`
  rather than the full `/srv/shared` path.
- The rotation line keeps the newest 7 backups and
  deletes the rest. Without rotation, a nightly backup
  fills the disk — which is exactly the capstone's
  disk-full fault, caused by a log instead of a backup.

### 2. Make it executable and test it by hand

```bash
chmod +x ~/bin/backup.sh
~/bin/backup.sh
```

Example output:

```
backup done: /home/ubuntu/backups/backup-2026-12-03-235501.tar.gz
```

Check the archive really holds the folder:

```bash
ls -lh ~/backups/
tar -tzf ~/backups/backup-*.tar.gz | head -5
```

Example output:

```
-rw-rw-r-- 1 ubuntu ubuntu 1.2K Dec  3 23:55 backup-2026-12-03-235501.tar.gz
shared/
shared/notes.txt
```

A backup you have never listed the contents of is not
a backup. `tar -tzf` lists without extracting — the
read-only check you run before you ever need the real
thing.

### 3. Prove you can restore it

Restore is the part everyone skips. Do it now, while
nothing is broken:

```bash
mkdir -p /tmp/restore-test
tar -xzf ~/backups/backup-*.tar.gz -C /tmp/restore-test
cat /tmp/restore-test/shared/notes.txt
```

Example output:

```
team notes
hello from alice
```

The notes are there — including alice's line from Lab
02. The backup works. Delete the test copy:

```bash
rm -rf /tmp/restore-test
```

### 4. Schedule it with cron

`cron` runs commands on a schedule. Look at your
current crontab (probably empty):

```bash
crontab -l
```

Example output:

```
no crontab for ubuntu
```

Add the backup job:

```bash
( crontab -l 2>/dev/null; echo "30 2 * * * /home/ubuntu/bin/backup.sh >> /home/ubuntu/backups/backup.log 2>&1" ) | crontab -
crontab -l
```

Example output:

```
30 2 * * * /home/ubuntu/bin/backup.sh >> /home/ubuntu/backups/backup.log 2>&1
```

Read the schedule field by field:

```
30  2  *  *  *
│   │  │  │  │
│   │  │  │  └── day of week (0-7, 0 and 7 are Sunday)
│   │  │  └───── month (1-12)
│   │  └──────── day of month (1-31)
│   └─────────── hour (0-23)
└────────────── minute (0-59)
```

So `30 2 * * *` is 02:30 every day. The `>>` appends
the script's output to `backup.log` — a cron job that
logs nowhere is a cron job you cannot debug. `2>&1`
sends errors to the same log.

### 5. Prove the schedule works — without waiting until 02:30

Add a temporary one-minute job that writes a timestamp
to a file, then watch the file appear:

```bash
( crontab -l 2>/dev/null; echo "* * * * * date >> /tmp/cron-proof.txt" ) | crontab -
sleep 75
cat /tmp/cron-proof.txt
```

Example output:

```
Thu Dec  3 23:56:01 UTC 2026
Thu Dec  3 23:57:01 UTC 2026
```

Two lines, one minute apart — cron fired twice. The
schedule works. Remove the proof job and keep only the
real one:

```bash
crontab -l | grep -v cron-proof | crontab -
crontab -l
```

Example output:

```
30 2 * * * /home/ubuntu/bin/backup.sh >> /home/ubuntu/backups/backup.log 2>&1
```

### 6. Make cron find your script

Two cron gotchas, both worth knowing before the
capstone breaks one of them:

- **Cron runs with a minimal environment.** Your
  interactive `PATH` is not cron's `PATH`. That is why
  the crontab line uses the absolute path
  `/home/ubuntu/bin/backup.sh` instead of `backup.sh`,
  and why the script uses absolute paths inside it.
- **Cron runs as the user who owns the crontab.**
  `crontab -e` as `ubuntu` runs jobs as `ubuntu` — so
  the backup job can read `/srv/shared` only because
  `ubuntu` is in the `team` group (Lab 02). If it were
  not, the backup would fail every night, silently,
  and the log would be the only witness.

## Check your work

- [ ] `~/bin/backup.sh` runs by hand and creates a
      dated `.tar.gz` in `~/backups/`.
- [ ] `tar -tzf` on the newest backup lists
      `shared/notes.txt`.
- [ ] You extracted a backup to `/tmp` and read the
      notes back — the restore works.
- [ ] `crontab -l` shows exactly one line: the 02:30
      backup job.
- [ ] The one-minute proof job fired, and you removed
      it afterwards.
- [ ] You can read `30 2 * * *` out loud as a schedule.

## Troubleshooting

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
- **`tar: Removing leading '/' from member names`:**
  that is a warning, not an error — `tar` strips the
  leading slash so an extract cannot overwrite
  absolute paths. The `-C` in the script avoids it
  entirely.

## Next

[Capstone — The Box Won't Come Back](../capstone)
