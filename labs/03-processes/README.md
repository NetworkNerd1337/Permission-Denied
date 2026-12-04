# Lab 03 — Processes

## Objective

Learn to see what is running on a Linux box, and to stop
what should not be. You will find a runaway process with
`ps` and `top`, stop it with `kill`, and learn the
difference between asking a process to stop and forcing
it — because the difference matters the first time you
kill the wrong thing.

All work in this lab happens **inside the VM**. Shell in
first:

```bash
multipass shell labbox
```

## Prerequisites

- Lab 00 done: `labbox` is running.
- Lab 01 done: you can move around the filesystem.

## Steps

### 1. Start the runaway

A process on the box has gone wrong: it is burning CPU
and doing nothing useful. Start it with the lab script:

```bash
bash ~/permission-denied/labs/03-processes/runaway.sh start
```

Example output:

```
runaway process started, PID 1843
```

The script starts `yes` in the background, throwing its
output away. `yes` prints `y` forever — the simplest
possible runaway. It is doing no harm except eating one
whole CPU. Your job is to find it and stop it.

(If you get stuck, `runaway.sh stop` resets the lab. Try
to find it yourself first.)

### 2. See it with `ps`

```bash
ps aux --sort=-%cpu | head -5
```

Example output:

```
USER         PID %CPU %MEM    VSZ   RSS TTY      STAT START   TIME COMMAND
ubuntu      1843 99.1  0.0   2716  1588 ?        R    12:03   0:01 yes
root           1  0.0  0.1  23108  9980 ?        Ss   12:01   0:00 /sbin/init
```

(The second line is whatever else is running on your
box — the numbers will differ. The `yes` line is the one
that matters: ~99% CPU, state `R` for running.)

Read the columns: user, PID, CPU %, memory %, state.
`STAT` `R` means running right now; `S` means sleeping
(waiting for something); `D` means stuck in disk I/O —
the state you never want to see for long.

Find it by name instead:

```bash
pgrep -a yes
ps aux | grep yes | grep -v grep
```

Example output:

```
1843 yes
```

`pgrep` prints matching PIDs. The `grep -v grep`
removes the `grep` command itself from the results — a
small classic you will use constantly.

### 3. See it with `top`

```bash
top -b -n 1 | head -15
```

`-b` is batch mode (one snapshot, no interactive
screen), `-n 1` is one iteration. The runaway `yes`
sits at the top, near 100% CPU.

Interactive `top` (just `top`, no flags) is the live
version: it refreshes every few seconds, `q` quits, `k`
kills the highlighted process (it will ask for a PID).
Use the batch form in scripts and the interactive form
when you are looking.

### 4. Ask it to stop

```bash
kill 1843
sleep 1
pgrep -a yes || echo "runaway is gone"
```

Example output:

```
runaway is gone
```

`kill` with no flag sends `SIGTERM` (signal 15): a
polite request — "please shut down cleanly." A
well-behaved process catches it, saves its work, and
exits. `yes` just dies. Most of the time, `SIGTERM` is
all you need, and it is what you should try first.

### 5. When polite does not work

Start the runaway again, and this time try the
escalation ladder:

```bash
bash ~/permission-denied/labs/03-processes/runaway.sh start
RUNAWAY=$(pgrep -x yes | head -1)
kill -TERM $RUNAWAY
sleep 1
pgrep -x yes >/dev/null && echo "still running"
kill -KILL $RUNAWAY
sleep 1
pgrep -x yes >/dev/null && echo "STILL running" || echo "runaway is gone"
```

`SIGKILL` (signal 9) cannot be caught or ignored. The
kernel ends the process immediately, no cleanup, no
goodbye. It is the last resort: use it when `SIGTERM`
fails, never as the first try, and never on a process
you do not understand — killing the wrong PID with
`-KILL` is how you take down a database mid-write.

The signals you will actually use:

| Signal | Number | What it means |
| --- | --- | --- |
| `SIGTERM` | 15 | Please stop cleanly (default `kill`) |
| `SIGKILL` | 9 | Stop now, no cleanup (last resort) |
| `SIGINT` | 2 | What Ctrl+C sends |
| `SIGHUP` | 1 | Terminal closed — many daemons reload config on it |

### 6. Jobs: processes you started

```bash
sleep 300 &
jobs
kill %1
jobs
```

Example output:

```
[1]+  Running                 sleep 300 &
[1]+  Terminated              sleep 300 &
```

`&` starts a job in the background. `jobs` lists your
shell's jobs. `kill %1` kills job number 1 (not PID 1
— `%1` is a job, `1` is a PID; confusing the two is a
rite of passage). `fg` brings a job to the foreground,
Ctrl+Z suspends the foreground job, `bg` resumes it in
the background.

## Check your work

- [ ] You found the runaway with `ps` and named its PID
      before killing it.
- [ ] `pgrep -x yes` prints nothing after your kill.
- [ ] You can explain the difference between `SIGTERM`
      and `SIGKILL`, and when to use each.
- [ ] `jobs` shows no leftover background jobs.
- [ ] The box is back to idle: `top -b -n 1 | head -5`
      shows no process near 100% CPU.

## Troubleshooting

- **`kill` says "No such process":** the PID is already
  gone — maybe you killed it, or it exited. Run
  `pgrep -a yes` again to see what is actually there.
- **`pgrep` finds `yes` but `kill` does nothing:** you
  may be killing the wrong PID. `pgrep -a` shows the
  full command line; make sure it is the runaway, not
  something else that happens to contain "yes".
- **The runaway keeps coming back:** you are starting
  it again with `runaway.sh start` and forgetting.
  `runaway.sh stop` cleans it up.
- **You killed something important:** that is what this
  lab is for learning, on a disposable VM. `multipass
  restart labbox` brings the box back.

## Next

[Lab 04 — Services](../04-services)
