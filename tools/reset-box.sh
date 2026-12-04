#!/usr/bin/env bash
# reset-box.sh — delete labbox and rebuild it from scratch.
#
# Usage: bash tools/reset-box.sh
# Run on your LAPTOP (the host), from anywhere in this repo.
# Deletes the labbox VM and launches a fresh one exactly as
# Lab 00 does, then remounts this repo into it. All lab
# progress inside the VM is lost — that is the point.
set -euo pipefail

REPO="$(cd "$(dirname "$0")/.." && pwd)"

multipass delete --purge labbox 2>/dev/null || true
multipass launch 24.04 --name labbox --cpus 2 --memory 4G --disk 20G
multipass mount "$REPO" labbox:/home/ubuntu/permission-denied

echo "labbox rebuilt. Run: bash labs/00-setup/check-env.sh"
