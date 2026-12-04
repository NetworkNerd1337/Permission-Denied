# Lab 01 — Moving Around

Learn to move around a Linux filesystem with confidence:
where you are, what is in a directory, how to create,
copy, move and delete files, how to chain commands with
pipes, and how to find a file you have lost. You will
also learn how to see where the disk went.

All work happens **inside the VM** (`multipass shell
labbox`).

## Set up the mess

```bash
bash ~/permission-denied/labs/01-moving-around/setup.sh
```

That creates `~/field-notes` — a small tree with a lost
file (`q4-budget.csv`) and a 5 MB disk hog (`old/big.bin`).

## The commands

```bash
pwd; ls; ls -l; ls -la          # where am I, what's here
cd field-notes; cd 2026/december; cd ../..; cd ~   # move around
mkdir archive; cp notes.txt archive/; mv archive/notes.txt archive/notes-2026.txt
rm archive/notes-2026.txt; rmdir archive            # create, copy, move, delete
cat notes.txt | wc -l                                # pipes
echo "one more line" >> notes.txt                    # append
echo "oops" > notes.txt                              # replace (destructive!)
ls /nope 2> errors.txt                               # stderr goes to a file
man ls                                               # the manual: / searches, q quits
find ~/field-notes -name "q4-budget.csv"             # find the lost file
df -h; du -sh ~/field-notes                          # where did the disk go
find ~/field-notes -type f -size +1M                 # files bigger than 1 MB
```

## The lesson

- `>` replaces a file. `>>` appends. You will feel the
  difference exactly once, and then never forget it.
- `rm` has no trash can. Read the path twice.
- `du -h ... | sort -h` ranks directories by size — how
  you find a disk hog. The capstone's disk-full fault
  depends on this.

Full lab, with expected output for every step:
[lab README](../../labs/01-moving-around).

Next: [Lab 02 — Permission Denied](Lab-02-Permission-Denied)
