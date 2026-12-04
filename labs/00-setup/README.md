# Lab 00 — Setup

## Objective

Install Multipass, launch the `labbox` VM (Ubuntu 24.04,
2 CPUs, 4 GB RAM, 20 GB disk), shell into it, and prove
the whole toolchain works before any other lab assumes it
does.

## Prerequisites

- A laptop running macOS 14 Sonoma or later, Windows 10
  or 11, or Linux.
- About 20 GB of free disk and an internet connection for
  the one-time downloads (the Ubuntu image is roughly
  500 MB).
- Nothing else. No cloud account, no prior Linux admin
  experience.

## Steps

### 1. Install Multipass

Multipass 1.17.2 is the current version (November 2026).
Install it for your host OS:

**Linux** — Multipass ships as a snap, and `snapd` is
included in Ubuntu by default:

```bash
sudo snap install multipass
```

**macOS** — download the `.pkg` installer from
[multipass.run](https://multipass.run) and run it. You
need an administrator account. macOS 14 Sonoma or later,
Intel or Apple Silicon.

**Windows** — download the `.msi` installer from
[multipass.run](https://multipass.run) and run it. You
need Windows 10 or 11 with the **Virtual Machine
Platform** feature enabled (Settings → Apps → Optional
features, or `dism.exe /Online /Enable-Feature /FeatureName:VirtualMachinePlatform /All`).

Check the install on any OS:

```bash
multipass version
```

Example output:

```
multipass  1.17.2
multipassd 1.17.2
```

### 2. See what you can launch

```bash
multipass find
```

You will see a table like this (image versions change
over time — the release names are what matter):

```
Image             Aliases                     Version          Description
22.04             jammy                       20261004         Ubuntu 22.04 LTS
24.04             noble                       20260926         Ubuntu 24.04 LTS
26.04             resolute,lts,ubuntu         20260927         Ubuntu 26.04 LTS
```

> **Pin 24.04. Do not use the `lts` alias.** The `lts`
> alias is dynamic: it used to point at 24.04, and as of
> late 2026 it points at 26.04 (resolute). Every lab in
> this series was written and tested against 24.04
> (noble). `multipass launch lts` today would give you a
> different Ubuntu than the labs expect.

### 3. Launch the box

One command, from your laptop (not inside any VM):

```bash
multipass launch 24.04 --name labbox --cpus 2 --memory 4G --disk 20G
```

Example output:

```
Launched: labbox
```

The first launch downloads the image, so it takes a
minute or two. Later launches reuse the cached image.

Check the box is running:

```bash
multipass list
```

Example output:

```
Name                    State             IPv4             Image
labbox                  Running           10.160.44.12     Ubuntu 24.04 LTS
```

Your IPv4 address will be different — that is expected.
Note it down; Lab 05 uses it.

### 4. Shell into the box

```bash
multipass shell labbox
```

You land as the `ubuntu` user, in `/home/ubuntu`. That
user has passwordless `sudo`, which the labs use. Confirm
where you are:

```bash
whoami; lsb_release -ds; nproc; free -m | head -2
```

Example output:

```
ubuntu
Ubuntu 24.04 LTS
2
Mem:            3923        214        3709
```

(`free` numbers will differ on your box — the shape is
what matters: about 4 GB of RAM, 2 CPUs.)

### 5. Get the lab files into the box

The labs live in this repo on your laptop. Mount the repo
into the VM so the scripts are available inside it:

```bash
multipass mount ~/permission-denied labbox:/home/ubuntu/permission-denied
```

(Adjust `~/permission-denied` to wherever you cloned the
repo. On Windows, use the full path, e.g.
`C:\Users\you\permission-denied`.)

Inside the VM, check the mount:

```bash
ls ~/permission-denied/labs/
```

Example output:

```
00-setup  01-moving-around  02-permission-denied  03-processes
04-services  05-networking  06-scripting-and-automation  capstone
```

You can also copy single files with `multipass transfer`,
for example:

```bash
multipass transfer labs/04-services/hello.py labbox:/tmp/hello.py
```

The mount is the main path — the labs assume it.

### 6. Prove it works

Back on your laptop (exit the VM shell first with
`exit`, or open a second terminal), run the check script
from the repo root:

```bash
bash labs/00-setup/check-env.sh
```

Example output:

```
PASS: Multipass is installed (multipass version)
PASS: Multipass is 1.17 or newer
PASS: VM labbox exists
PASS: VM labbox is Running
PASS: VM is Ubuntu 24.04
PASS: VM has 2 CPUs
PASS: VM has at least 4 GB of RAM
PASS: Can run a command in the VM (multipass exec)
PASS: VM has an IPv4 address
PASS: Lab files are mounted in the VM
10 passed, 0 failed out of 10.
```

## Check your work

- [ ] `multipass version` prints 1.17.2 (or newer).
- [ ] `multipass list` shows `labbox` in state `Running`
      on image `Ubuntu 24.04 LTS`.
- [ ] `multipass exec labbox -- lsb_release -rs`
      prints `24.04`.
- [ ] `check-env.sh` prints `10 passed, 0 failed`.

## Troubleshooting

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
- **Out of disk:** the VM takes 20 GB. Free space on the
  host, or delete the VM (`multipass delete labbox`
  then `multipass purge`) and relaunch with a smaller
  `--disk`.

## Next

[Lab 01 — Moving Around](../01-moving-around)
