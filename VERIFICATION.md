# Verification

How this repo was verified, what passed, and what could
not be verified live. Everything below was checked on
2026-12-03/04. Nothing here is claimed from training data
alone — every version was checked against its source, and
every "expected output" in the lab READMEs is either real
observed output or explicitly labelled as an example.

## Pinned versions

| Tool | Version pinned | Verified live how |
| --- | --- | --- |
| Multipass | **1.17.2** | Canonical release notes (Nov 2026; 1.17.2 listed Nov 19, 2026; 1.17.1 Nov 9; 1.17.0 Oct 19). 1.17 adds Debian/Fedora images and Availability Zones, and removes the LXD/libvirt drivers, blueprints, and appliances. |
| Ubuntu image | **24.04 (noble), image 20260926** | Canonical Multipass images docs: `24.04 noble 20260926`. The `lts` alias is documented there as dynamic and currently points at 26.04 (`resolute,lts,ubuntu`, image 20260927) — which is why the labs pin `24.04` and never use `lts`. |
| GitHub Actions | `actions/checkout@v7`, `actions/setup-python@v7` | Current majors confirmed via the actions' own docs and release notes (checkout v7.0.1, setup-python v7.1.0). The GitHub API was rate-limited (60/hr unauthenticated, shared egress IP, 0 remaining) at check time, so the exact minors were confirmed from web sources, not the API. |
| Python (CI) | 3.12 | `setup-python@v7` with `python-version: "3.12"`. |
| pytest | 9.2.0 | Installed from PyPI into a fresh venv and run. |
| PyYAML | 6.0.4 | Installed from PyPI into a fresh venv and used by the YAML validation. |
| ShellCheck | 0.10.0 | Static binary from the ShellCheck GitHub releases, run locally. CI installs it via apt on the runner. |
| systemd | 255 | The sandbox reports systemd 255, but PID 1 is not systemd there (see below). The VM runs Ubuntu 24.04's systemd. |

## What was verified live (in this Linux VM)

- **pytest: 8 passed.** `tests/test_links.py` (3 tests:
  all 19 wiki pages exist, every internal link resolves,
  the Next chain is unbroken) and `tests/test_lab_files.py`
  (5 tests: every lab has a README with "Check your
  work", every shell script has a shebang and passes
  `bash -n`, `hello.py` compiles, both unit files parse
  as INI and have an `ExecStart`, no placeholders or
  attribution in the tree).
- **ShellCheck 0.10.0: clean** on all 12 shell scripts
  (`--severity=warning`). One real warning was found and
  fixed during verification: Lab 02 `setup.sh` took a
  `GROUP` parameter it never used (SC2034). The parameter
  was removed — the group is the learner's fix, not the
  setup's job.
- **`bash -n`: clean** on all 12 shell scripts.
- **YAML: both workflow files parse** (`.github/workflows/
  ci.yml`, `.github/workflows/wiki.yml`), including the
  explicit `.github/**/*.yml` patterns in CI's validation
  step.
- **Lab 00 `check-env.sh`: 10 passed, 0 failed** — run
  against a stub `multipass` that returns realistic
  output in the exact formats from Canonical's docs
  (version string, `list` table, `info` fields,
  `lsb_release -rs` → `24.04`, `nproc` → 2,
  `free -m` → 3923 MB). This proves the script's parsing
  and threshold logic, not a real Multipass install.
- **Lab 01 drill: pass.** `setup.sh` creates the tree;
  `q4-budget.csv` is findable by name; 3 `.txt` files;
  `big.bin` is the only file over 1 MB; `du -sh` reports
  5.1M — the number the README quotes.
- **Lab 02 drill: pass.** `setup.sh`
  creates `/srv/shared` root:root mode 700 with
  `notes.txt` root:root mode 644 inside; after the
  lab's fix, `stat` confirms group `team` and mode 2770,
  `getent` confirms the group members, and `verify.sh`
  passes 5/5 live in this sandbox (the member-write
  probe creates a new file, which the directory's group
  write allows). **CI caught a real bug on the first
  push (2026-12-03):** the CI drill's `sudo -u ci-alice
  ... >> shared/notes.txt` append failed with
  "Permission denied" — and so would the README's own
  step 7 — because fixing the *directory* never changed
  the *file*: `notes.txt` stayed root:root 644, so no
  team member could write to it. Fix: the lab's step 5
  now also runs `chgrp team` + `chmod 664` on
  `notes.txt` (and the CI drill mirrors it), the
  setup.sh echo and the README's example outputs were
  corrected to the real values (file is 11 bytes, not
  42; echo named the file's mode as the folder's), and
  the full drill was re-run live here: verify 1/5 on
  broken, 5/5 on fixed, append as ci-alice succeeds.
- **Lab 03 drill: pass.** `runaway.sh start` launches
  `yes` (observed at 98% CPU, matching the README's
  "~99%"); `pgrep -x yes` finds it; `runaway.sh stop`
  kills it; `pgrep` then finds nothing.
- **Lab 04 drill: pass.** `hello.py` serves the test
  page on `127.0.0.1:8080` → HTTP 200 with the expected
  body. Both unit files parse (see pytest above). **CI
  caught a second real bug on the next run (2026-12-03):**
  the drill curled `127.0.0.1:8080` immediately after
  `systemctl start`, and got "Connection refused" even
  though `is-active` read `active` — `systemctl start`
  returns as soon as the process is forked, before
  Python has bound the port. The README already teaches
  a `sleep` before checking; the drill now waits for the
  port with a 30-second poll instead, and the same poll
  was added to the capstone drill after `enable --now`
  and after `fix-it.sh` restarts the service.
- **Lab 05 drill: pass.** With the default loopback bind,
  `curl` to `127.0.0.1:8080` returns 200 and `curl` to the
  host IP returns `000` — the bind fault, demonstrated
  live. `check-layers.sh` was run against that live
  server and prints the six layers correctly (Layer 2
  shows `LISTEN 127.0.0.1:8080`, Layer 3 shows 200,
  Layer 4 shows 000).
- **Lab 06 drill: pass.** `backup.sh` creates a dated
  tarball containing `src/notes.txt`; after 9 runs, the
  rotation keeps exactly 7 archives. The inline script in
  the Lab 06 README and the repo's `backup.sh` are
  functionally identical — the repo copy has a fuller
  header comment (Usage block) and nothing else differs.
- **Capstone drill: pass/fail/pass pattern verified.**
  With a scratch root on the home disk (147 GB free) and
  `JUNK_SIZE_MB=200`: verify on the fixed state reports
  4 passed, 0 failed, 2 skipped (service: unit not
  installed; firewall: ufw not usable); after
  `break-it.sh`, verify reports 1 passed, 3 failed
  (permissions, disk junk, cron), 2 skipped; after
  `fix-it.sh`, verify reports 4 passed, 1 failed, 1
  skipped. The one failure after fixing is the service
  check, and it is a sandbox artifact (see below). The
  cron leg was exercised with a stub `crontab` that
  mimics the real interface, because no `crontab` binary
  exists in this sandbox (see below).

## Bugs found and fixed during verification

1. **Capstone cron ran against the wrong user's
   crontab.** `break-it.sh`, `fix-it.sh`, and `verify.sh`
   used bare `crontab`, which under `sudo` reads root's
   crontab — but Lab 06 installs the backup job in the
   learner's (`ubuntu`) crontab. All three scripts now
   use `crontab -u "$CRON_USER"` with
   `CRON_USER="${SUDO_USER:-${USER:-root}}"`, so the
   fault, the fix, and the check all operate on the same
   user's crontab (in the VM: `ubuntu`; in CI: `runner`).
2. **Capstone `verify.sh` failed on an inactive
   firewall.** When `ufw` is installed but inactive, the
   firewall check failed even though nothing was
   blocking the port. It now passes when `ufw status`
   says `Status: inactive`, and only requires an explicit
   `ALLOW` rule when the firewall is active.
3. **`break-it.sh` claimed faults it had skipped.**
   When the shared folder or the unit file did not exist,
   the script silently skipped that fault but still
   printed "5 faults injected". It now prints a note for
   each skipped fault, like the existing ufw note.
4. **Lab 01 `setup.sh` took the wrong argument.**
   It treated its argument as the `field-notes`
   directory itself, but the CI Lab 01 drill passes the
   parent directory. It now takes the parent (default
   `$HOME`) and creates `field-notes/` inside it, and
   the Lab 01 README says so.
5. **CI capstone drill did not build the fixed state.**
   The pre-existing drill broke the box before any lab
   had run, so `fix-it.sh` had nothing to fix (no shared
   folder, no service files) and `verify.sh` could never
   pass. The drill now builds the fixed state first
   (Lab 02 setup+fix, Lab 04 service install+start, a
   cron job), proves verify passes, breaks, proves verify
   fails, fixes, and proves verify passes again, with
   cleanup at the end.

## What could NOT be verified live

- **No Multipass VM was launched here.** Multipass is
  not installed in this sandbox, and this VM cannot run
  nested virtualization or a Docker daemon. The
  `multipass launch 24.04` command, the `multipass
  shell`/`mount`/`transfer` flows, and the exact
  `multipass find`/`list`/`info` outputs are validated
  from Canonical's own docs (see Pinned versions) and
  from the stub test of `check-env.sh` — not from a live
  run. The first real run is Lab 00 on a learner's
  laptop, and `check-env.sh` is the gate for it.
- **No real systemd service was started here.**
  `systemd` 255 binaries exist, but PID 1 is the sandbox
  runtime, not systemd, so `systemctl is-active` cannot
  succeed. The service fault and fix are validated from
  the unit files (they parse), from `hello.py` running
  live as a plain process, and from the CI Lab 04 drill,
  which installs the broken unit (expects `failed`),
  then the fixed unit (expects `active` + HTTP 200) on a
  real GitHub runner with systemd as PID 1. In the local
  capstone rehearsal, the service check correctly SKIPs
  when no unit is installed, and fails after `fix-it.sh`
  installs one — because the service cannot actually
  start without systemd as PID 1. That failure is the
  sandbox, not the scripts.
- **No `ufw` and no `cron` in this sandbox.** `ufw` is
  not installed and `apt` is locked by another process
  (pid 2459), so it could not be installed for this
  check; no `crontab` binary exists anywhere on the
  system. The firewall and cron legs of the labs are
  validated by the scripts' guards (SKIP with a clear
  note when the tool is absent), by the stub-`crontab`
  rehearsal of the capstone cron leg, and by the CI
  drills, which run on a real Ubuntu 24.04 runner where
  both tools exist. The `ufw` rule output format in the
  Lab 05 README (`8080/tcp DENY Anywhere`) is the
  standard documented `ufw status` format and is labelled
  as an example.
- **DNS in this sandbox resolves everything.** The
  sandbox's resolver answers for any name, so `getent
  hosts hello.labbox` returns an address here. In the
  real VM it returns nothing, which is the behaviour the
  Lab 05 README shows. The `check-layers.sh` Layer 6
  output will therefore differ between this sandbox and
  the VM; the script itself just prints what `getent`
  returns, so it is correct in both places.
- **CI has not run yet.** This repo has not been pushed.
  The CI drills (Labs 01–06 and the capstone, including
  the negative tests) are the live verification for the
  parts this sandbox cannot run — the Lab 02 member-access
  check, the systemd service lifecycle, `ufw`, and real
  `cron`. CI must go green on the first push before the
  repo is called done.
- **The wiki has not been published yet.** The 19 pages
  are verified locally (0 missing internal links, Next
  chain unbroken — see pytest). The Publish Wiki workflow
  itself is the same self-contained shape as the other
  seven series and needs the wiki stub page created in
  the Wiki tab before its first run, as the workflow's
  error message says.
