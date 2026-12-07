# Permission Denied

A learning lab for teaching Linux fundamentals, by breaking a
real Linux box on purpose, and fixing it.

> **Permission Denied** is about the machine itself instead of
> what runs on it. You learn Linux the way you
> learn anything that matters: inside a real system, with
> real breakage, where the wrong command has consequences
> you can see, and undo.

[![Labs](https://img.shields.io/badge/labs-8-brightgreen)](https://github.com/NetworkNerd1337/Permission-Denied)
[![Cost](https://img.shields.io/badge/cost-%240-blue)](https://github.com/NetworkNerd1337/Permission-Denied)
[![License](https://img.shields.io/badge/license-Apache--2.0-blue)](LICENSE)
[![CI](https://github.com/NetworkNerd1337/Permission-Denied/actions/workflows/ci.yml/badge.svg)](https://github.com/NetworkNerd1337/Permission-Denied/actions/workflows/ci.yml)

## Who this is for

Novice to intermediate learners. You have typed commands
into a terminal before, or you have never really lived in
one, either way, no prior Linux administration experience
is assumed. Lab 01 starts from nothing, and the capstone
expects you to have done the labs in order.

## The reference box

One virtual machine for the whole series: **labbox**, a
real Ubuntu 24.04 LTS VM running under Multipass on your
laptop. Two CPUs, 4 GB of RAM, a 20 GB disk. One box,
progressively broken and fixed.

Why a VM and not a container: the labs need real systemd,
real services, and real kernel behaviour. A service that
will not start, a firewall rule, a disk that fills up.
Docker fakes or blocks all of that. A VM does not.

The box runs a tiny demo web service (`hello.service`,
a static page on port 8080), a shared team folder
(`/srv/shared`), and a nightly backup job. Every lab
breaks something on that box and makes you fix it.

## The labs

| Lab | Title | What you learn |
| --- | --- | --- |
| [00](labs/00-setup) | Setup | Multipass, launching the VM, proving it works |
| [01](labs/01-moving-around) | Moving Around | Bash, the filesystem, pipes, `df`/`du`, `find` |
| [02](labs/02-permission-denied) | Permission Denied | Permissions, users, groups, `umask`, `sudo` |
| [03](labs/03-processes) | Processes | `ps`, `top`, `kill`, jobs, signals |
| [04](labs/04-services) | Services | systemd, `systemctl`, `journalctl`, logs |
| [05](labs/05-networking) | Networking | `ip`, `ss`, `curl`, DNS, `ufw`, diagnose by layer |
| [06](labs/06-scripting-and-automation) | Scripting & Automation | Bash scripting, `cron`, backups that prove they ran |
| [Capstone](labs/capstone) | The Box Won't Come Back | Five faults at once, a verify script, an incident report |

Each lab README has an objective, prerequisites, steps,
expected output, and a "Check your work" list. Every lab is
functional, you run real commands against a real machine,
not read about them.

## Prerequisites

| Tool | Version | Notes |
| --- | --- | --- |
| Multipass | 1.17.2 | `snap install multipass` (Linux), installer from multipass.run (macOS/Windows) |
| Ubuntu image | `24.04` (noble) | Pinned explicitly, do NOT use the `lts` alias, which now points at Ubuntu 26.04 |
| Host OS | macOS 14+, Windows 10/11, or Linux | Multipass runs on all three |
| Host resources | 2 CPUs, 4 GB RAM, 20 GB disk free | For the one VM; your laptop keeps the rest |
| Python | 3.12 | Only for the repo's own tests |
| pytest | 9.2.0 | `pip install -r requirements.txt` |
| git | any recent | Cloning and Lab 00's checks |

Cost: **$0**. Everything runs on your laptop. No cloud
account, no server, nothing to pay for.

## Quick start

```bash
git clone https://github.com/NetworkNerd1337/Permission-Denied.git
cd Permission-Denied
multipass launch 24.04 --name labbox --cpus 2 --memory 4G --disk 20G
multipass shell labbox
```

Then open [Lab 00](labs/00-setup) and work through the
labs in order. The wiki (same content, arranged as a
reading path) is at
[github.com/NetworkNerd1337/Permission-Denied/wiki](https://github.com/NetworkNerd1337/Permission-Denied/wiki).

## Answers

**Spoiler warning.** `labs/capstone/fix-it.sh` is the capstone answer key: it applies the fixes for all five faults that `break-it.sh` injects. Lab 04 also ships `labs/04-services/hello.service.fixed`, the repaired unit file the lab has you install.

Nothing else has an answer script. `tools/reset-box.sh` only puts the box back to its starting state, so it is safe to run. Each lab's README walks through its own steps, so reading ahead in a lab can give those away too.

Try each lab on your own first. Using these when you are truly stuck is fine.

## The series

This is one of six labs in the Infrastructure Fundamentals Series. Same formula every time: one thing, built up lab by lab, on your laptop, for $0. Pick any of them, start at Lab 00, and go in order inside that repo. You don't need to have done the others first.

- **Permission Denied** (this repo): Linux fundamentals on a real Ubuntu VM
- [It's Always DNS](https://github.com/NetworkNerd1337/Its-Always-DNS): DNS and networking with BIND and Unbound
- [Blind Spot](https://github.com/NetworkNerd1337/Blind-Spot): observability with Prometheus, Grafana, Loki and Tempo
- [SELECT \* FROM Chaos](https://github.com/NetworkNerd1337/Select-Star-From-Chaos): databases and SQL, with PostgreSQL in Docker
- [Merge Conflict](https://github.com/NetworkNerd1337/Merge-Conflict): Git and GitHub, untangling a real repo
- [Works On My Machine](https://github.com/NetworkNerd1337/Works-On-My-Machine): self hosting with Docker Compose

More series live on the [Learning Labs](https://ryanthomashuff.com/learning-labs/) page.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). The short version:
keep the labs functional, keep the outputs real, and do not
add a lab that is reading-only.

## License

Apache 2.0, see [LICENSE](LICENSE). Free, and not for sale.

Copyright 2026 Ryan Thomas Huff
