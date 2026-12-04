# Capstone — The Box Won't Come Back

Monday morning. The team cannot open the shared folder,
the hello page is down, and nobody's backup ran last
night. One fault would be a bad morning. This is five
at once — and they are all faults you have already fixed,
one at a time, in Labs 01–06.

## Break the box

```bash
sudo bash ~/permission-denied/labs/capstone/break-it.sh
```

Five faults:

1. `/srv/shared` is root-only again (mode 700).
2. `hello.service` points at a missing file (service
   down).
3. A 2 GB junk log is filling the disk.
4. `ufw` denies 8080/tcp.
5. The backup cron job is gone.

## Diagnose, fix, prove

No step-by-step instructions this time. Start from the
symptoms and work the problem the way the labs taught
you:

- The folder: `ls -ld /srv/shared` (Lab 02).
- The page: process running? (Lab 03.) Journal?
  (Lab 04.) Which layer is lying? (Lab 05.)
- The disk: `df -h`, then `du` (Lab 01). Fix the disk
  first — a full disk makes everything else lie.
- The backup: `crontab -l` (Lab 06).

Write down each fault as you find it, with the command
that proved it. That list becomes the incident report.

If you get stuck, `fix-it.sh` is the answer key. Try it
yourself first — the point is the diagnosing, not the
typing.

## Verify everything

```bash
sudo bash ~/permission-denied/labs/capstone/verify.sh
```

You want `6 passed, 0 failed out of 6.` A `SKIP` on the
firewall line means `ufw` is not usable in the
environment you are running in — on the real VM it will
be a PASS or a FAIL, never a SKIP.

## Write the incident report

Fill in
`labs/capstone/incident-report-template.md`: the
symptoms, the timeline, one root cause per fault, the
fix for each, and what would stop it happening again.

Full capstone, with the check-your-work list:
[lab README](../../labs/capstone).

Next: [Glossary](Glossary)
