#!/usr/bin/env bash
# backup.sh — back up one directory into a dated tarball.
#
# Usage: backup.sh [SRC] [DEST]
# SRC defaults to /srv/shared, DEST to $HOME/backups.
# Creates DEST/backup-YYYY-MM-DD-HHMMSS.tar.gz and keeps
# only the newest 7 backups. Lab 06 walks through
# writing this script from scratch; this file is the
# finished reference copy.
set -euo pipefail

SRC="${1:-/srv/shared}"
DEST="${2:-$HOME/backups}"

mkdir -p "$DEST"
STAMP="$(date +%Y-%m-%d-%H%M%S)"
ARCHIVE="$DEST/backup-$STAMP.tar.gz"

tar -czf "$ARCHIVE" -C "$(dirname "$SRC")" "$(basename "$SRC")"

# Keep the newest 7 backups, delete older ones.
( ls -t "$DEST"/backup-*.tar.gz 2>/dev/null || true ) \
    | tail -n +8 | xargs -r rm -f

echo "backup done: $ARCHIVE"
