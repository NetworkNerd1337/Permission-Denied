# Lab 02 — Permission Denied

## Objective

Fix a shared folder nobody can read or write. By the end
you will know how Unix permissions actually work — owner,
group, and others; `chmod`, `chown`, and `chgrp`;
`umask`; users and groups; and `sudo` — because you will
have diagnosed each piece by breaking it first.

All work in this lab happens **inside the VM**. Shell in
first:

```bash
multipass shell labbox
```

## Prerequisites

- Lab 00 done: `labbox` is running and the repo is
  mounted at `~/permission-denied`.
- Lab 01 done: you can read an `ls -l` line.

## Steps

### 1. Set up the broken folder

```bash
sudo bash ~/permission-denied/labs/02-permission-denied/setup.sh
```

Example output:

```
created /srv/shared (owner root, mode 700) with notes.txt inside (owner root, mode 644)
```

That is the whole fault, in one line: a shared folder
owned by `root`, readable only by `root`. Nobody else on
the box can use it — which is exactly the ticket you are
about to get: *"I can't open the team folder."*

### 2. Read the permissions

```bash
ls -ld /srv/shared
ls -l /srv/shared
id
```

Example output:

```
drwx------ 2 root root 4096 Dec  3 23:50 /srv/shared
-rw-r--r-- 1 root root 11 Dec  3 23:50 /srv/shared/notes.txt
uid=1000(ubuntu) gid=1000(ubuntu) groups=1000(ubuntu),27(sudo)
```

Read the first column of `ls -ld` left to right:

```
d rwx --- ---
^  ^   ^   ^
|  |   |   └── others: no permissions at all
|  |   └────── group: no permissions at all
|  └────────── owner (root): read, write, execute
└───────────── d = directory
```

You are `ubuntu`. You are not `root`, and you are not in
the `root` group. For you, this directory is a locked
door. Confirm it:

```bash
cat /srv/shared/notes.txt
```

Example output:

```
cat: /srv/shared/notes.txt: Permission denied
```

That error is the name of this whole series. Get used to
it — you are about to fix it about ten different ways.

### 3. See the whole path

Before you fix the folder, check the path leading to it:

```bash
namei -l /srv/shared/notes.txt
```

Example output:

```
f: /srv/shared/notes.txt
drwxr-xr-x root root /
drwxr-xr-x root root srv
drwx------ root root shared
-rw-r--r-- 1 root root notes.txt
```

`namei -l` shows every component of the path. A folder
can have perfect permissions and still be unreachable if
one of its parents does not allow traversal — that is the
most common "but I fixed the permissions!" mistake there
is. Here the parents are fine; the fault is the folder
itself.

### 4. Create the team

The folder is supposed to belong to a team, not to one
person. Create the group and two users for it:

```bash
sudo groupadd team
sudo useradd -m -s /bin/bash alice
sudo useradd -m -s /bin/bash bob
```

(`-m` creates the home directory; `-s` sets the shell.
No passwords are set — these are lab accounts, and they
log in with `sudo -u` below, not with passwords.)

Check what you made:

```bash
getent group team
getent passwd alice bob
```

Example output:

```
team:x:1001:
alice:x:1001:1001::/home/alice:/bin/bash
bob:x:1002:1002::/home/bob:/bin/bash
```

### 5. Give the folder to the team

Three commands — the group for the folder and the notes
file, the mode for the folder, the mode for the file:

```bash
sudo chgrp team /srv/shared /srv/shared/notes.txt
sudo chmod 2770 /srv/shared
sudo chmod 664 /srv/shared/notes.txt
```

`2770` means: owner `rwx`, group `rwx`, others nothing
— and the leading `2` is the setgid bit, which makes
every new file in the folder inherit the folder's group
instead of the creator's group. Without it, alice's files
would come out owned by group `alice`, and bob could not
edit them even though the folder is shared. The file gets
`664` for the same reason the folder gets a group: the
notes file is the team's file, and a shared folder with
a notes file nobody on the team can write to is still
broken — fixing only the folder is the most common
half-fix in this lab.

Verify:

```bash
ls -ld /srv/shared
```

Example output:

```
drwxrws--- 2 root team 4096 Dec  3 23:50 /srv/shared
```

Note the `s` in the group's execute position — that is
the setgid bit showing up.

### 6. Add the users to the group

```bash
sudo usermod -aG team alice
sudo usermod -aG team bob
id alice
```

Example output:

```
uid=1001(alice) gid=1001(alice) groups=1001(alice),1001(team)
```

`-aG` means append to the group list. Without `-a`,
`usermod -G` *replaces* the whole list — a classic way
to lock someone out of every group they were in,
including `sudo`.

> **Group membership is picked up at login.** If alice
> already had a shell open, she would need to log out
> and back in (or run `newgrp team`) before the new
> membership applies. `su - alice` starts a fresh login,
> so it works right away.

### 7. Prove it works

```bash
sudo -u alice cat /srv/shared/notes.txt
sudo -u alice bash -c 'echo "hello from alice" >> /srv/shared/notes.txt'
sudo -u bob cat /srv/shared/notes.txt
```

Example output:

```
team notes
team notes
hello from alice
```

Alice can read and write; bob can read what alice wrote.
The folder is shared now. Confirm the new file kept the
group:

```bash
ls -l /srv/shared/
```

Example output:

```
-rw-rw-r-- 1 root team 28 Dec  3 23:50 notes.txt
```

(The `notes.txt` line is the file alice appended to —
11 bytes of seed text plus her 17-byte line. New files
alice creates here will show group `team`, thanks to the
setgid bit — check with
`sudo -u alice touch /srv/shared/alice-file` and
`ls -l`.)

### 8. Understand `umask`

`umask` is the default permission mask for new files.
See yours:

```bash
umask
```

Example output:

```
0002
```

Ubuntu's default `umask` is `0002`: new files come out
`664` (`rw-rw-r--`), new directories `775`
(`rwxrwxr-x`). Watch what happens when it changes:

```bash
umask 022; touch /tmp/f022; ls -l /tmp/f022
umask 027; touch /tmp/f027; ls -l /tmp/f027
umask 077; touch /tmp/f077; ls -l /tmp/f077
rm /tmp/f022 /tmp/f027 /tmp/f077
umask 0002
```

Example output:

```
-rw-r--r-- 1 ubuntu ubuntu 0 Dec  3 23:50 /tmp/f022
-rw-r----- 1 ubuntu ubuntu 0 Dec  3 23:50 /tmp/f027
-rw------- 1 ubuntu ubuntu 0 Dec  3 23:50 /tmp/f077
```

The rule: a new file starts at `666` and the `umask`
bits are *removed*. `umask 022` removes group-write and
other-write, so `644`. `umask 077` removes everything
except owner, so `600`. A `umask` of `027` is the usual
choice for a shared machine: group can read, others get
nothing.

### 9. `sudo`, and when not to use it

You have been using `sudo` all lab. It runs one command
as root. Check what you are allowed to do:

```bash
sudo -l
```

Example output:

```
User ubuntu may run the following commands on labbox:
    (ALL : ALL) ALL
```

That is full `sudo` — the Multipass default. It is
convenient and dangerous in equal measure: `sudo rm -rf
/srv/shared` would have deleted the folder you just
fixed, no questions asked. The rule for the rest of the
series: use `sudo` for the one command that needs it,
and never run a whole shell as root (`sudo -i`, `sudo
su`) unless a lab tells you to.

## Check your work

Run the checker:

```bash
sudo bash ~/permission-denied/labs/02-permission-denied/verify.sh
```

Example output:

```
PASS: /srv/shared exists
PASS: /srv/shared group is team
PASS: /srv/shared mode is 2770
PASS: group team has members other than root
PASS: a team member can write to /srv/shared
5 passed, 0 failed out of 5.
```

- [ ] `ls -ld /srv/shared` shows `drwxrws---` and group
      `team`.
- [ ] `id alice` and `id bob` both list `team`.
- [ ] `sudo -u alice` can read and write the folder.
- [ ] You can explain what the `2` in `2770` does, and
      what `umask 027` does to a new file.

## Troubleshooting

- **Still "Permission denied" after the fix:** did
  alice's session start before she joined the group?
  Group membership applies at login. Use a fresh
  `sudo -u alice` (new login) or `newgrp team`.
- **`chgrp: changing group ... Operation not permitted`:**
  you forgot `sudo`. Only root (or the file's owner,
  for the group change, and only to a group you belong
  to) can change a file's group.
- **`usermod -G team alice` removed alice from `sudo`:**
  that is the `-a` lesson. Re-add with
  `sudo usermod -aG sudo alice` — and note that you
  needed `sudo` to fix a `sudo` mistake, which is only
  possible because you still had it.
- **You want to start over:** re-run `setup.sh`. It
  recreates the broken folder. (It does not delete the
  users or the group — remove those yourself with
  `sudo userdel -r alice` and `sudo groupdel team` if
  you want a fully clean slate.)

## Next

[Lab 03 — Processes](../03-processes)
