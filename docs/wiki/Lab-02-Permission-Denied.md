# Lab 02 — Permission Denied

Fix a shared folder nobody can read or write. By the end
you will know how Unix permissions actually work —
owner, group, and others; `chmod`, `chown`, and `chgrp`;
`umask`; users and groups; and `sudo`.

All work happens **inside the VM** (`multipass shell
labbox`).

## The broken folder

```bash
sudo bash ~/permission-denied/labs/02-permission-denied/setup.sh
ls -ld /srv/shared
```

```
drwx------ 2 root root 4096 Dec  3 23:50 /srv/shared
```

`rwx` for root, nothing for anyone else — and you are
not root. `cat /srv/shared/notes.txt` answers
`Permission denied`.

## The fix

```bash
sudo groupadd team
sudo useradd -m -s /bin/bash alice
sudo useradd -m -s /bin/bash bob
sudo chgrp team /srv/shared
sudo chmod 2770 /srv/shared
sudo usermod -aG team alice
sudo usermod -aG team bob
```

- `2770` is owner `rwx`, group `rwx`, others nothing —
  and the leading `2` is the setgid bit, so new files in
  the folder inherit the folder's group instead of the
  creator's group.
- `usermod -aG` **appends** to the group list. Without
  `-a`, `usermod -G` *replaces* it — a classic way to
  lock someone out of every group they were in.
- Group membership is picked up at login. A fresh
  `sudo -u alice` works right away; an already-open
  shell needs `newgrp team` or a re-login.

## Prove it

```bash
sudo -u alice bash -c 'echo "hello from alice" >> /srv/shared/notes.txt'
sudo -u bob cat /srv/shared/notes.txt
sudo bash ~/permission-denied/labs/02-permission-denied/verify.sh
```

You want `5 passed, 0 failed out of 5.`

## `umask`

Ubuntu's default `umask` is `0002`: new files come out
`664`, new directories `775`. `umask 022` gives `644`;
`umask 027` gives `640`; `umask 077` gives `600`. A new
file starts at `666` and the `umask` bits are removed.

Full lab, with `namei -l`, the `sudo -l` discussion,
and the troubleshooting list:
[lab README](../../labs/02-permission-denied).

Next: [Lab 03 — Processes](Lab-03-Processes)
