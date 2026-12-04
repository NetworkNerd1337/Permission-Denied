# Glossary

Every term the labs use, defined once.

- **Bind address** — the address a service listens on.
  `127.0.0.1` means "only this machine";
  `0.0.0.0` means "every interface on this machine."
- **Cron** — the scheduler that runs commands on a
  timetable. A crontab line is five time fields, then
  the command: `30 2 * * *` is 02:30 every day.
- **Daemon** — a program that runs in the background,
  usually started at boot. `hello.service` runs a
  daemon.
- **DNS** — the system that turns names (`hello.labbox`)
  into addresses. When a name fails and the IP works,
  the fault is DNS.
- **Firewall (`ufw`)** — Ubuntu's frontend for the
  kernel firewall. `ufw status` shows the rules;
  `ufw allow 8080/tcp` opens a port.
- **Group** — a set of users. Files have a group as
  well as an owner; group permissions apply to every
  member of that group.
- **Journal (`journalctl`)** — systemd's log. `journalctl
  -u NAME` shows one service's log lines.
- **Loopback (`127.0.0.1`)** — the address a machine
  uses to talk to itself. Nothing outside the machine
  can reach it.
- **Multipass** — the tool that runs the `labbox` VM on
  your laptop. `multipass shell labbox` opens a shell
  inside it.
- **Permissions** — the `rwx` triple for owner, group,
  and others on every file and directory. `chmod 2770`
  sets them; the leading `2` is the setgid bit.
- **PID** — a process's ID number. `kill` takes a PID;
  `pgrep` finds PIDs by name.
- **Pipe (`|`)** — sends one command's output into the
  next command's input. `ls -l | grep Dec` shows only
  December files.
- **Redirection (`>`, `>>`, `2>`)** — sends a command's
  output (or errors, with `2>`) into a file. `>` replaces
  the file; `>>` appends.
- **Setgid bit** — on a directory, makes new files in it
  inherit the directory's group instead of the
  creator's group. Shows as `s` in the group's execute
  position: `drwxrws---`.
- **Signal** — a message to a process. `SIGTERM` (15)
  asks it to stop cleanly; `SIGKILL` (9) ends it
  immediately.
- **SSH** — the protocol for a remote shell. Multipass
  uses it under the hood for `multipass shell`.
- **systemd** — the system that starts and manages
  services. `systemctl` controls it; a **unit file**
  (like `hello.service`) describes one service.
- **Umask** — the default permission mask for new files.
  Ubuntu's default `0002` gives new files `664` and new
  directories `775`.
- **Unit file** — a text file describing a service to
  systemd: `[Unit]`, `[Service]` (with `ExecStart`),
  `[Install]`.
- **VM (virtual machine)** — a whole computer simulated
  in software. `labbox` is a VM; the labs need a real
  one because containers fake systemd and the kernel.

Next: [Troubleshooting](Troubleshooting)
