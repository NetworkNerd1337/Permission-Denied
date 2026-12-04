# Reading Order

The labs build on each other. Go in order the first time
through — each lab assumes the box is in the state the
previous lab left it in.

1. [The Reference Box](The-Reference-Box) — the one VM
   every lab uses, and what runs on it.
2. [Lab 00 — Setup](Lab-00-Setup) — install Multipass,
   launch `labbox`, prove it works.
3. [Lab 01 — Moving Around](Lab-01-Moving-Around) — the
   filesystem, pipes, `find`, `df`/`du`.
4. [Lab 02 — Permission Denied](Lab-02-Permission-Denied)
   — permissions, users, groups, `umask`, `sudo`.
5. [Lab 03 — Processes](Lab-03-Processes) — `ps`, `top`,
   `kill`, jobs, signals.
6. [Lab 04 — Services](Lab-04-Services) — systemd,
   `systemctl`, `journalctl`.
7. [Lab 05 — Networking](Lab-05-Networking) — diagnose
   by layer: `ip`, `ss`, `curl`, DNS, `ufw`.
8. [Lab 06 — Scripting and Automation](Lab-06-Scripting-and-Automation)
   — a backup script and a cron job.
9. [Capstone — The Box Won't Come Back](Capstone) — five
   faults at once, no step-by-step instructions.

After the capstone, the reference pages stand alone:

- [Glossary](Glossary) — every term, defined once.
- [Troubleshooting](Troubleshooting) — real failure
  modes and what to do about them.
- [Roadmap](Roadmap) — planned follow-ups.

If you already know the basics, you can start at Lab 02
and use Lab 00 and Lab 01 as reference — but do not
skip Lab 00's `check-env.sh`. Every later lab assumes
those ten checks pass.

Next: [The Reference Box](The-Reference-Box)
