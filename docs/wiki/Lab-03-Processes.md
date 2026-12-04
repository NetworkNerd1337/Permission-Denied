# Lab 03 — Processes

Learn to see what is running on a Linux box, and to stop
what should not be. You will find a runaway process with
`ps` and `top`, stop it with `kill`, and learn the
difference between asking a process to stop and forcing
it.

All work happens **inside the VM** (`multipass shell
labbox`).

## Start the runaway

```bash
bash ~/permission-denied/labs/03-processes/runaway.sh start
```

That starts `yes` in the background — one whole CPU,
doing nothing useful.

## Find it

```bash
ps aux --sort=-%cpu | head -5
pgrep -a yes
top -b -n 1 | head -15
```

The `yes` line sits near 100% CPU, state `R` (running).
`pgrep` prints matching PIDs; `top -b -n 1` is one
snapshot of the live view.

## Stop it

```bash
kill 1843
pgrep -a yes || echo "runaway is gone"
```

`kill` with no flag sends `SIGTERM` (15): a polite
request — "please shut down cleanly." Try that first,
always.

## When polite does not work

| Signal | Number | What it means |
| --- | --- | --- |
| `SIGTERM` | 15 | Please stop cleanly (default `kill`) |
| `SIGKILL` | 9 | Stop now, no cleanup (last resort) |
| `SIGINT` | 2 | What Ctrl+C sends |
| `SIGHUP` | 1 | Terminal closed — many daemons reload config on it |

`SIGKILL` cannot be caught or ignored. Use it when
`SIGTERM` fails, never as the first try, and never on a
process you do not understand.

## Jobs

```bash
sleep 300 &
jobs
kill %1
```

`&` starts a job in the background. `kill %1` kills job
number 1 — `%1` is a job, `1` is a PID, and confusing
the two is a rite of passage. `fg` brings a job to the
foreground, Ctrl+Z suspends it, `bg` resumes it in the
background.

Full lab, with the escalation ladder and the
troubleshooting list:
[lab README](../../labs/03-processes).

Next: [Lab 04 — Services](Lab-04-Services)
