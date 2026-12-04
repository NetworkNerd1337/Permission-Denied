# Capstone — The Box Won't Come Back

## The scenario

Monday morning. The team cannot open the shared folder,
the hello page is down, and nobody's backup ran last
night. One fault would be a bad morning. This is five
at once — and they are all faults you have already fixed,
one at a time, in Labs 01–06.

Your job: diagnose every fault, fix every fault, prove
every fix, and write it up. No step-by-step instructions
this time. The labs are your reference.

## Prerequisites

- Labs 00–06 done, in order. The capstone assumes the
  fixed state from each lab: `/srv/shared` shared with
  the `team` group, `hello.service` running and enabled,
  port 8080 reachable from your laptop, and a 02:30
  backup job in the crontab.

## Steps

### 1. Break the box

```bash
sudo bash ~/permission-denied/labs/capstone/break-it.sh
```

Example output:

```
broken: 5 faults injected
  1. /srv/shared is root-only again (mode 700)
  2. hello.service points at a missing file (service down)
  3. a 2 GB junk log is filling the disk
  4. ufw denies 8080/tcp
  5. the backup cron job is gone
```

Five faults, five labs. The order above is the order
they were injected, not the order you should fix them
in — and not the order you will find them in.

### 2. Diagnose, one symptom at a time

Start from the symptoms, not the script. Work the
problem the way the labs taught you:

- **The team cannot open the folder.** What does
  `ls -ld /srv/shared` say? What changed since Lab 02?
- **The page is down.** Is the process running
  (Lab 03)? What does the journal say (Lab 04)? And
  if the process is running, which layer is lying
  (Lab 05)?
- **The disk is full.** `df -h` first, then `du`
  (Lab 01). What is the hog, and is it safe to delete?
- **The backup never ran.** `crontab -l`. Is the job
  there at all (Lab 06)? If it is there, did it log
  anything?

Write down each fault as you find it, with the command
that proved it. That list becomes the incident report.

### 3. Fix, then prove

Fix the faults in whatever order makes sense. Two
suggestions from experience:

- Fix the disk first. A full disk makes everything
  else behave strangely — services fail to write logs,
  backups fail to create archives — and a half-fixed
  box on a full disk will lie to you about the rest.
- Prove each fix as you go, with the same command
  that proved the fault. "I think I fixed it" is not
  a fix; a command that prints the right answer is.

If you get stuck, `fix-it.sh` is the answer key — it
applies the five fixes. Try it yourself first; the
point of the capstone is the diagnosing, not the
typing.

### 4. Verify everything

```bash
sudo bash ~/permission-denied/labs/capstone/verify.sh
```

Example output:

```
PASS: /srv/shared group is team and mode is 2770
PASS: hello.service is active and answers 200 locally
PASS: no file larger than 100 MB in /var/log/labbox
PASS: / has at least 1 GB free
PASS: ufw allows 8080/tcp
PASS: the backup cron job is scheduled
6 passed, 0 failed out of 6.
```

A `SKIP` on the firewall line means `ufw` is not
usable in the environment you are running in — on the
real VM it will be a PASS or a FAIL, never a SKIP.

### 5. Write the incident report

Fill in
`labs/capstone/incident-report-template.md` with what
actually happened: the symptoms, the timeline, one root
cause per fault, the fix for each, and what would stop
it happening again. A short, honest report beats a long
one that hides the mistakes.

## Check your work

- [ ] `verify.sh` prints `6 passed, 0 failed`.
- [ ] `curl` from your laptop to `http://<vm-ip>:8080/`
      returns `200`.
- [ ] `sudo -u alice cat /srv/shared/notes.txt` works.
- [ ] `crontab -l` shows the 02:30 backup job.
- [ ] The incident report is filled in — all five
      faults, each with a cause and a fix.
- [ ] You can explain, without notes, how you found
      each fault: which command, what it showed.

## What you have learned

If you can do this capstone, you can do the job the
whole series was building toward: sit down at a Linux
box that is broken in several ways at once, work out
what is wrong by looking instead of guessing, fix it,
and prove it. Permissions, processes, services,
networking, disk, and automation — that is most of what
a broken Linux box ever is.

## Next

You are done with the labs. What comes next is in the
[Roadmap](../../ROADMAP.md) — and, more importantly, in
whatever box breaks next at work.
