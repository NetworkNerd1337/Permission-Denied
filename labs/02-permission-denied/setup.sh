#!/usr/bin/env bash
# setup.sh — break the Lab 02 shared folder.
#
# Usage: sudo bash setup.sh [ROOT]
# ROOT defaults to /srv.
# Creates ROOT/shared owned by root:root, mode 700, with
# a notes file inside — a folder nobody but root can use.
# Safe to re-run: it wipes and recreates the folder. It
# does NOT create users or groups; the lab does that.
set -euo pipefail

ROOT="${1:-/srv}"

rm -rf "$ROOT/shared"
mkdir -p "$ROOT/shared"
printf 'team notes\n' > "$ROOT/shared/notes.txt"
chown root:root "$ROOT/shared" "$ROOT/shared/notes.txt"
chmod 700 "$ROOT/shared"
chmod 644 "$ROOT/shared/notes.txt"

echo "created $ROOT/shared (owner root, mode 700) with notes.txt inside (owner root, mode 644)"
