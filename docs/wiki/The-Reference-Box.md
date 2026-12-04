# The Reference Box

One virtual machine for the whole series. Every lab runs
against the same box, and every lab leaves it in a known
state for the next one.

## The box

| Item | Value |
| --- | --- |
| Name | `labbox` |
| OS | Ubuntu 24.04 LTS (noble) |
| Hypervisor | Multipass 1.17.2 |
| CPUs | 2 |
| RAM | 4 GB |
| Disk | 20 GB |
| User | `ubuntu` (passwordless `sudo`) |
| Lab files | `~/permission-denied` (mounted from the repo) |

Launch it exactly like this (Lab 00 has the full steps):

```bash
multipass launch 24.04 --name labbox --cpus 2 --memory 4G --disk 20G
```

Pin `24.04` explicitly. Do not use the `lts` alias — as
of late 2026 it resolves to Ubuntu 26.04, which is not
what the labs were written against.

## What runs on the box

```mermaid
flowchart TB
    classDef box fill:#1A1A1A,stroke:#4ADE80,color:#F5F1E8
    classDef svc fill:#1B2A4A,stroke:#38BDF8,color:#F5F1E8
    classDef warn fill:#1A1A1A,stroke:#C9A86A,color:#F5F1E8
    L[labbox<br/>Ubuntu 24.04]:::box
    L --> H[hello.service<br/>python3 /usr/local/bin/hello.py<br/>serves /srv/www on port 8080]:::svc
    L --> S[/srv/shared<br/>group team, mode 2770]:::svc
    L --> B[backup cron<br/>30 2 * * * ~/bin/backup.sh]:::svc
    L --> U[users: ubuntu, alice, bob<br/>group: team]:::warn
```

- **`hello.service`** — a tiny static web server on port
  8080, serving `/srv/www`. Lab 04 breaks it and fixes
  it; Lab 05 makes it unreachable and finds why.
- **`/srv/shared`** — the team folder, owned by group
  `team`, mode `2770` with the setgid bit. Lab 02
  builds it; the capstone breaks it.
- **Backup cron job** — `30 2 * * *` runs
  `~/bin/backup.sh`, which tars `/srv/shared` into
  `~/backups/` and keeps the newest 7. Lab 06 builds
  it; the capstone removes it.
- **Users** — `ubuntu` (you), `alice` and `bob` (the
  team, created in Lab 02), all in group `team`.

## Key paths

| Path | What it is |
| --- | --- |
| `/home/ubuntu/permission-denied` | The repo, mounted from your laptop |
| `/srv/shared` | The team folder |
| `/srv/www` | The web content `hello.service` serves |
| `/usr/local/bin/hello.py` | The web server script |
| `/etc/systemd/system/hello.service` | The service unit file |
| `/home/ubuntu/bin/backup.sh` | The backup script |
| `/home/ubuntu/backups/` | The backup archives |
| `/var/log/labbox/` | Where the capstone's junk log lands |

## Resetting the box

If the box gets into a state you cannot recover, rebuild
it from scratch (on your laptop, not in the VM):

```bash
bash tools/reset-box.sh
```

Then re-run `labs/00-setup/check-env.sh`. All lab
progress inside the VM is lost — that is the point of a
reset.

Next: [Lab 00 — Setup](Lab-00-Setup)
