#!/usr/bin/env bash
# runaway.sh — start/stop the Lab 03 runaway process.
#
# Usage: bash runaway.sh start|stop|status
# start launches `yes` in the background (one whole CPU,
# doing nothing useful) and records its PID in
# ${RUNAWAY_PID_FILE:-/tmp/runaway.pid}. stop kills it.
# The lab's exercise is finding the process with ps/top
# and killing it yourself; this script is the fault
# injector and the reset button, not the answer.
set -u

PID_FILE="${RUNAWAY_PID_FILE:-/tmp/runaway.pid}"

cmd_start() {
    if [ -f "$PID_FILE" ] && kill -0 "$(cat "$PID_FILE")" 2>/dev/null; then
        echo "runaway is already running, PID $(cat "$PID_FILE")"
        exit 0
    fi
    yes >/dev/null 2>&1 &
    echo "$!" > "$PID_FILE"
    echo "runaway process started, PID $!"
}

cmd_stop() {
    if [ ! -f "$PID_FILE" ]; then
        echo "no runaway PID file — nothing to stop"
        exit 0
    fi
    pid="$(cat "$PID_FILE")"
    if kill -0 "$pid" 2>/dev/null; then
        kill -TERM "$pid" 2>/dev/null || true
        sleep 1
        if kill -0 "$pid" 2>/dev/null; then
            kill -KILL "$pid" 2>/dev/null || true
            sleep 1
        fi
    fi
    rm -f "$PID_FILE"
    echo "runaway process stopped"
}

cmd_status() {
    if [ -f "$PID_FILE" ] && kill -0 "$(cat "$PID_FILE")" 2>/dev/null; then
        echo "runaway is running, PID $(cat "$PID_FILE")"
    else
        echo "runaway is not running"
    fi
}

case "${1:-}" in
    start) cmd_start ;;
    stop) cmd_stop ;;
    status) cmd_status ;;
    *) echo "Usage: $0 start|stop|status" >&2; exit 1 ;;
esac
