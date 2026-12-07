# Permission Denied

A learning lab for teaching Linux fundamentals, from your
first commands in a terminal to diagnosing a box that is
broken in five ways at once.

[![Labs](https://img.shields.io/badge/labs-8-brightgreen)](https://github.com/NetworkNerd1337/Permission-Denied)
[![Cost](https://img.shields.io/badge/cost-%240-blue)](https://github.com/NetworkNerd1337/Permission-Denied)
[![License](https://img.shields.io/badge/license-Apache--2.0-blue)](https://github.com/NetworkNerd1337/Permission-Denied/blob/main/LICENSE)
[![CI](https://github.com/NetworkNerd1337/Permission-Denied/actions/workflows/ci.yml/badge.svg)](https://github.com/NetworkNerd1337/Permission-Denied/actions/workflows/ci.yml)

## Pick a path

| If you… | Start here |
| --- | --- |
| Have never really lived in a terminal | [Lab 00: Setup](Lab-00-Setup), then go in order |
| Can run commands but have never fixed a broken box | [Lab 02: Permission Denied](Lab-02-Permission-Denied) |
| Want to see the whole box at once | [The Reference Box](The-Reference-Box) |
| Are stuck on something | [Troubleshooting](Troubleshooting) |
| Want the terms defined | [Glossary](Glossary) |

## The labs

| Lab | Title | What you will do |
| --- | --- | --- |
| 00 | [Setup](Lab-00-Setup) | Install Multipass, launch `labbox`, prove it works |
| 01 | [Moving Around](Lab-01-Moving-Around) | Navigate, copy/move files, pipes, `find`, `df`/`du` |
| 02 | [Permission Denied](Lab-02-Permission-Denied) | Fix a shared folder: `chmod`, `chown`, `umask`, users/groups, `sudo` |
| 03 | [Processes](Lab-03-Processes) | Find and stop a runaway process, signals, jobs |
| 04 | [Services](Lab-04-Services) | A service that will not start: `journalctl`, fix its unit, enable it |
| 05 | [Networking](Lab-05-Networking) | A service that is up but unreachable: `ip`, `ss`, `curl`, DNS, `ufw` |
| 06 | [Scripting and Automation](Lab-06-Scripting-and-Automation) | Write a backup script, schedule it with cron, prove it ran |
| Capstone | [The Box Won't Come Back](Capstone) | Five faults at once: diagnose, fix, prove, write it up |

## The reference box

One VM for the whole series: `labbox`, Ubuntu 24.04 LTS
under Multipass: 2 CPUs, 4 GB RAM, 20 GB disk. A VM,
not a container, because the labs need real systemd,
real services, and real kernel behaviour.

```mermaid
flowchart LR
    classDef box fill:#1A1A1A,stroke:#4ADE80,color:#F5F1E8
    classDef svc fill:#1B2A4A,stroke:#38BDF8,color:#F5F1E8
    A[Your laptop] --> B[Multipass] --> C[labbox<br/>Ubuntu 24.04]
    C --> D[hello.service<br/>port 8080]:::svc
    C --> E[/srv/shared<br/>team folder]:::svc
    C --> F[backup cron<br/>02:30 daily]:::svc
    class A,B,C box
```

## Current state

| Item | State |
| --- | --- |
| Labs | 8 (00 to 06 + capstone) |
| Reference box | Ubuntu 24.04, Multipass 1.17.2 |
| Cost | $0, everything runs on your laptop |
| License | Apache 2.0 |

## Where this wiki comes from

These pages live in the repository under `docs/wiki/`
and are published here automatically on every push to
`main`. To change a page, edit the file in the repo and
open a pull request, never edit pages directly in the
wiki editor, because the next publish overwrites them.
See [Maintaining This Wiki](Maintaining-This-Wiki).

## Why this is free and not for sale

The whole series is $0 and runs on a laptop. Multipass
is free, Ubuntu is free, and there is nothing to buy.
The labs are here to teach, not to sell.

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

Next: [The Reference Box](The-Reference-Box)
