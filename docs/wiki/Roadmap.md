# Roadmap

Planned follow-ups for Permission Denied. These are
ideas, not promises — nothing here is built yet, and
nothing here is a commitment to a date.

## Planned

- **A second VM for Lab 05.** Two `labbox` instances
  talking to each other, so the networking lab can cover
  host-to-host reachability instead of only loopback vs.
  external address on one box.
- **SSH hardening lab.** Key-only login, `sshd_config`
  changes, `fail2ban` — the natural next step after Lab 02
  (permissions) and Lab 05 (networking).
- **LVM / disk lab.** Grow a disk, extend a logical
  volume, move `/var` — the full disk story that Lab 01
  and the capstone only touch on.
- **Log rotation lab.** `logrotate` configuration and a
  runaway log that fills the disk slowly, tying Lab 04
  (services) to the capstone's disk-full fault.
- **A `systemd` timers lab.** Replacing the Lab 06 cron
  job with a timer unit, and comparing the two.

## Not planned

- **A Docker-based version of the labs.** The whole point
  of this series is a real VM with real systemd. Docker
  cannot provide that.
- **A cloud-hosted version.** The labs are $0 on a laptop
  by design.
- **Advanced kernel topics** (cgroups, namespaces, eBPF).
  Out of scope for a beginner-to-intermediate series.

Full roadmap:
[ROADMAP.md](https://github.com/NetworkNerd1337/Permission-Denied/blob/main/ROADMAP.md).

Next: [Maintaining This Wiki](Maintaining-This-Wiki)
