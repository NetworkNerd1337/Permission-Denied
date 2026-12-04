#!/usr/bin/env bash
# setup.sh — build the Lab 01 practice tree.
#
# Usage: bash setup.sh [PARENT]
# PARENT defaults to $HOME. Creates a small, deliberately
# messy directory tree at PARENT/field-notes for the
# navigation, find, du and df exercises. Safe to re-run:
# it wipes the tree first.
set -euo pipefail

PARENT="${1:-$HOME}"
TARGET="$PARENT/field-notes"

rm -rf "$TARGET"
mkdir -p "$TARGET/2026/december" "$TARGET/2026/november" "$TARGET/old"

printf 'field notes, december\n' > "$TARGET/2026/december/report.txt"
printf 'field notes, november\n' > "$TARGET/2026/november/summary.txt"
printf 'old temp log\n' > "$TARGET/old/temp.log"
fallocate -l 5M "$TARGET/old/big.bin"
printf 'q4,budget,2026\n' > "$TARGET/2026/december/q4-budget.csv"
printf 'field notes\n' > "$TARGET/notes.txt"

echo "created $TARGET/2026/december/report.txt"
echo "created $TARGET/2026/november/summary.txt"
echo "created $TARGET/old/temp.log"
echo "created $TARGET/old/big.bin (5 MB)"
echo "created $TARGET/2026/december/q4-budget.csv"
echo "created $TARGET/notes.txt"
