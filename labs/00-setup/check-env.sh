#!/usr/bin/env bash
# check-env.sh — prove your laptop is ready for the labs.
#
# Usage: bash labs/00-setup/check-env.sh
# Run on your LAPTOP (the host), from the repo root.
# Prints PASS/FAIL for exactly 10 checks and exits non-zero
# if any fail. Every later lab assumes these 10 pass.

set -u

PASS=0
FAIL=0

check() {
    local name="$1"; shift
    if "$@" >/dev/null 2>&1; then
        echo "PASS: $name"; PASS=$((PASS + 1))
    else
        echo "FAIL: $name"; FAIL=$((FAIL + 1))
    fi
}

version_ge_1_17() {
    local ver major minor
    ver="$(multipass version 2>/dev/null | awk '/^multipass / {print $2}')"
    [ -n "$ver" ] || return 1
    major="${ver%%.*}"
    minor="${ver#*.}"; minor="${minor%%.*}"
    [ "$major" -gt 1 ] || { [ "$major" -eq 1 ] && [ "$minor" -ge 17 ]; }
}

vm_exists() {
    multipass list 2>/dev/null | awk 'NR > 1 {print $1}' | grep -qx labbox
}

vm_running() {
    multipass list 2>/dev/null | awk '$1 == "labbox" {print $2}' | grep -qx Running
}

vm_is_2404() {
    [ "$(multipass exec labbox -- lsb_release -rs 2>/dev/null)" = "24.04" ]
}

vm_has_2_cpus() {
    [ "$(multipass exec labbox -- nproc 2>/dev/null)" -ge 2 ]
}

vm_has_4g_ram() {
    local mem
    mem="$(multipass exec labbox -- free -m 2>/dev/null | awk '/^Mem:/ {print $2}')"
    [ -n "$mem" ] && [ "$mem" -ge 3500 ]
}

vm_exec_works() {
    multipass exec labbox -- true
}

vm_has_ipv4() {
    multipass info labbox 2>/dev/null | grep -qE 'IPv4: +[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+'
}

labs_mounted() {
    multipass exec labbox -- test -d /home/ubuntu/permission-denied/labs/00-setup
}

# 1. Multipass is installed.
check "Multipass is installed (multipass version)" multipass version

# 2. Multipass is 1.17 or newer.
check "Multipass is 1.17 or newer" version_ge_1_17

# 3. The labbox VM exists.
check "VM labbox exists" vm_exists

# 4. The labbox VM is running.
check "VM labbox is Running" vm_running

# 5. The VM is Ubuntu 24.04.
check "VM is Ubuntu 24.04" vm_is_2404

# 6. The VM has 2 CPUs.
check "VM has 2 CPUs" vm_has_2_cpus

# 7. The VM has at least 4 GB of RAM.
check "VM has at least 4 GB of RAM" vm_has_4g_ram

# 8. Commands run inside the VM.
check "Can run a command in the VM (multipass exec)" vm_exec_works

# 9. The VM has an IPv4 address.
check "VM has an IPv4 address" vm_has_ipv4

# 10. The lab files are mounted in the VM.
check "Lab files are mounted in the VM" labs_mounted

echo
echo "$PASS passed, $FAIL failed out of 10."
[ "$FAIL" -eq 0 ]
