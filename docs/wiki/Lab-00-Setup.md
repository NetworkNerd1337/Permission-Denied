# Lab 00 — Setup

Install Multipass, launch the `labbox` VM (Ubuntu 24.04,
2 CPUs, 4 GB RAM, 20 GB disk), shell into it, and prove
the whole toolchain works before any other lab assumes it
does.

## Install Multipass

Multipass 1.17.2 is the current version (November 2026).

- **Linux:** `sudo snap install multipass`
- **macOS / Windows:** download the installer from
  [multipass.run](https://multipass.run). macOS 14 or
  later; Windows 10/11 with the Virtual Machine
  Platform feature enabled.

```bash
multipass version
```

## Launch the box

```bash
multipass launch 24.04 --name labbox --cpus 2 --memory 4G --disk 20G
multipass list
multipass shell labbox
```

> **Pin 24.04. Do not use the `lts` alias.** The `lts`
> alias is dynamic: it used to point at 24.04, and as of
> late 2026 it points at 26.04 (resolute). Every lab in
> this series was written against 24.04 (noble).

## Get the lab files into the box

Mount the repo into the VM so the scripts are available
inside it:

```bash
multipass mount ~/permission-denied labbox:/home/ubuntu/permission-denied
```

## Prove it works

Back on your laptop, from the repo root:

```bash
bash labs/00-setup/check-env.sh
```

You want `10 passed, 0 failed out of 10.`

Full lab, with every step and the troubleshooting list:
[lab README](../../labs/00-setup).

Next: [Lab 01 — Moving Around](Lab-01-Moving-Around)
