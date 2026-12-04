# Contributing to Permission Denied

Thanks for wanting to help. This is a teaching repo: every
change should make a learner's hands-on time better.

## The rules that matter

1. **Labs stay functional.** A lab where the learner only
   reads is not a lab. Every lab must have the learner run
   real commands against the real VM and check real output.
2. **Keep the numbers real.** Expected output in a lab
   README must be output someone actually observed, or be
   labelled as an example. Do not invent output.
3. **One box.** All labs run against the same `labbox`
   Multipass VM (Ubuntu 24.04, 2 CPUs, 4 GB RAM, 20 GB
   disk). Do not add a second environment.
4. **No new paid dependencies.** Everything must run on a
   learner's laptop for $0.
5. **Keep it beginner to intermediate.** If a step needs
   knowledge the earlier labs have not taught yet, either
   teach it in the step or move the lab later.
6. **Pin versions.** Multipass, the Ubuntu image, and any
   tool version a lab depends on must be pinned and dated
   in the README and in `VERIFICATION.md`.

## How to propose a change

- Open an issue describing the lab (or fix) and what the
  learner will do differently. Small, concrete proposals
  beat grand redesigns.
- Keep pull requests to one lab or one fix. Include the
  output you observed when you ran the changed steps.
- Update the wiki page for the lab you changed
  (`docs/wiki/`), and keep the Next chain unbroken.

## Repo layout

- `labs/00-setup` … `labs/06-scripting-and-automation`,
  `labs/capstone` — one directory per lab, each with a
  README and the scripts that lab uses.
- `tools/` — helpers for resetting the box and checking a
  lab from the host.
- `tests/` — pytest checks (wiki links, lab structure).
- `docs/wiki/` — the wiki source of truth, published to
  the GitHub wiki on every push to `main`.

## Style

- Write like a person explaining something to a colleague,
  not like a manual. Short sentences. Commands in code
  blocks, with the expected output right after them.
- When a command can destroy data (`rm -rf`, `chmod`,
  `ufw`, `kill`), say so before the command, and show how
  to check first.
- Never present output as observed when it was not.
  Label examples as examples.
