# Lab 01 — Moving Around

## Objective

Learn to move around a Linux filesystem with confidence:
where you are, what is in a directory, how to create,
copy, move and delete files, how to chain commands with
pipes, and how to find a file you have lost. You will also
learn how to see where the disk went — the skill the
capstone's disk-full fault depends on.

All work in this lab happens **inside the VM**. Shell in
first:

```bash
multipass shell labbox
```

## Prerequisites

- Lab 00 done: `labbox` is running and the repo is
  mounted at `~/permission-denied`.

## Steps

### 1. Set up the mess

Every lab starts from a known mess. Create this one:

```bash
bash ~/permission-denied/labs/01-moving-around/setup.sh
```

(`setup.sh` takes an optional parent directory — it
creates `field-notes/` inside it. With no argument it
uses your home directory, so the tree lands at
`~/field-notes`.)

Example output:

```
created ~/field-notes/2026/december/report.txt
created ~/field-notes/2026/november/summary.txt
created ~/field-notes/old/temp.log
created ~/field-notes/old/big.bin (5 MB)
created ~/field-notes/2026/december/q4-budget.csv
created ~/field-notes/notes.txt
```

You now have a small tree of field notes, including one
file you will have to find later (`q4-budget.csv`).

### 2. Where am I, what's here

```bash
pwd
ls
ls -l
ls -la
```

Example output (yours will differ in dates and sizes):

```
ubuntu@labbox:~$ pwd
/home/ubuntu
ubuntu@labbox:~$ ls
field-notes  permission-denied
ubuntu@labbox:~$ ls -l field-notes
total 12
drwxr-xr-x 3 ubuntu ubuntu 4096 Dec  3 23:50 2026
-rw-rw-r-- 1 ubuntu ubuntu   42 Dec  3 23:50  notes.txt
drwxr-xr-x 2 ubuntu ubuntu 4096 Dec  3 23:50  old
```

Read a `ls -l` line right to left: permissions, link
count, owner, group, size, date, name. You will use
every column in later labs — Lab 02 lives in the first
column.

`ls -la` adds the hidden files (names starting with
`.`). Your home directory has several: `.bashrc`,
`.profile`, `.ssh`. Do not delete them.

### 3. Move around

```bash
cd field-notes
pwd
cd 2026/december
pwd
cd ../..
pwd
cd ~
pwd
```

`cd` with no argument takes you home. `cd -` takes you
back to where you just were. `cd ..` goes up one level.
There is no "back" button in a terminal — these three
are it.

### 4. Create, copy, move, delete

```bash
cd ~/field-notes
mkdir archive
cp notes.txt archive/notes-copy.txt
mv archive/notes-copy.txt archive/notes-2026.txt
ls archive
rm archive/notes-2026.txt
rmdir archive
```

Notes:

- `cp` and `mv` take a source and a destination. The
  destination can be a new name (rename) or a directory.
- `rm` deletes immediately. There is no trash can in a
  terminal. `rm -rf` deletes a directory and everything
  in it — read the path twice before you press Enter.
- `rmdir` only removes an *empty* directory. That is a
  safety feature, not a limitation.

### 5. Pipes and redirection

```bash
cat notes.txt
cat notes.txt | wc -l
ls -l | grep Dec
echo "one more line" >> notes.txt
cat notes.txt
echo "oops" > notes.txt
cat notes.txt
```

What happened:

- `|` sends the output of one command into the next.
  `ls -l | grep Dec` shows only December files.
- `>>` appends to a file. `>` *replaces* the file.
  The last two commands just destroyed the notes — that
  is the lesson. (Recreate it with `echo "field notes"
  > notes.txt`, or re-run `setup.sh`.)
- `2>` redirects errors instead of output:
  `ls /nope 2> errors.txt` puts the error message in
  the file and prints nothing.

### 6. Read the manual

```bash
man ls
man find
```

`man` is the built-in documentation. Inside it, `/`
searches, `n` goes to the next match, `q` quits. When
you forget a flag in a later lab, `man` is where you
look first — not a search engine.

### 7. Find the lost file

Somewhere in `~/field-notes` is `q4-budget.csv`. Find it
by name:

```bash
find ~/field-notes -name "q4-budget.csv"
```

Example output:

```
field-notes/2026/december/q4-budget.csv
```

Find all text files, and count them:

```bash
find ~/field-notes -name "*.txt" | wc -l
```

### 8. Where did the disk go

```bash
df -h
du -sh ~/field-notes
du -h ~/field-notes/* | sort -h
```

Example output (sizes will match the setup script):

```
Filesystem      Size  Used Avail Use% Mounted on
/dev/sda1        20G  2.1G   18G  11% /
5.1M    /home/ubuntu/field-notes
4.0K    /home/ubuntu/field-notes/2026
5.1M    /home/ubuntu/field-notes/old
```

- `df -h` shows whole filesystems: size, used, free.
  The VM's root disk is 20 GB.
- `du -sh` shows how big one directory is.
- `du -h ... | sort -h` ranks subdirectories by size.
  `old` is the hog here — it holds `big.bin`, a 5 MB
  file. In the capstone, a runaway log does the same
  thing at a much bigger scale, and this is how you
  find it.

Find every file bigger than 1 MB:

```bash
find ~/field-notes -type f -size +1M
```

Example output:

```
field-notes/old/big.bin
```

## Check your work

- [ ] You can get from `/` to `~/field-notes/2026/december`
      and back home using only `cd`, `cd ..`, and `cd ~`.
- [ ] `find ~/field-notes -name "q4-budget.csv"` prints
      the file's path.
- [ ] `du -sh ~/field-notes` reports about 5.1 MB, and
      you can name the file responsible for most of it.
- [ ] `df -h` shows `/` at well under 50% used.
- [ ] You can explain the difference between `>` and
      `>>` — and you have now felt it at least once.

## Troubleshooting

- **`find` prints nothing:** check the spelling and the
  starting directory. `find ~ -name "q4-budget.csv"`
  searches your whole home directory.
- **`du` says a directory is 4.0K but you know it has
  files:** `du` without `-h` prints blocks, and an empty
  directory really is 4 KB. The files are inside it —
  use `du -sh dir/*` to see them.
- **You deleted something you wanted:** re-run
  `setup.sh`. It recreates the whole tree. (In real life
  there is no setup script — that is what Lab 06 is
  for.)

## Next

[Lab 02 — Permission Denied](../02-permission-denied)
