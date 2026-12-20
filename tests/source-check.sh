#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
python3 -m py_compile "$ROOT/desktop/shell/main.py"
bash -n "$ROOT/compatibility/windows/setup.sh"
bash -n "$ROOT/compatibility/android/setup.sh"
grep -q 'ApplicationWindow' "$ROOT/desktop/shell/Main.qml"
grep -q 'connectWifi' "$ROOT/desktop/shell/main.py"
grep -q 'x86_64' "$ROOT/README.md"
grep -q 'ldlinux.c32' "$ROOT/bootstrap.sh"
grep -q 'libcom32.c32' "$ROOT/bootstrap.sh"
grep -q 'libutil.c32' "$ROOT/bootstrap.sh"
echo "Source checks passed. These checks do not validate a bootable ISO or hardware compatibility."
