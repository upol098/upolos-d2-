#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

test -s README.md
test -s .gitmodules
test -s docs/ARCHITECTURE.md
test -s docs/BUILD_PLAN.md
test -s THIRD_PARTY_NOTICES.md

grep -q 'salom600/lumo-os' .gitmodules
grep -q 'ikarelin/luma-os' .gitmodules
grep -q 'Debian 13' README.md
grep -q 'Calamares' docs/ARCHITECTURE.md

if git submodule status | grep -q '^-'; then
  echo "ERROR: one or more upstream submodules are not initialized"
  exit 1
fi

echo "UPOLOS D2 source foundation checks passed."
