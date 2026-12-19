#!/usr/bin/env bash
set -euo pipefail

# Waydroid is optional and depends on kernel Binder support and graphics drivers.
if [[ "$(dpkg --print-architecture)" != "amd64" ]]; then
  echo "upolos-d2 Android integration currently targets x86_64/amd64." >&2
  exit 1
fi

if ! command -v waydroid >/dev/null 2>&1; then
  echo "Waydroid is not installed. Install it from a trusted, supported repository for this Debian release." >&2
  echo "This script intentionally does not add third-party repositories or keys automatically."
  exit 2
fi

echo "Waydroid is present. Initialize it using the official Waydroid instructions for your distribution."
echo "Do not initialize Android services automatically on 4 GB systems."
