#!/usr/bin/env bash
set -euo pipefail

# Optional Windows compatibility setup. This does not make every Windows app compatible.
if [[ "$(dpkg --print-architecture)" != "amd64" ]]; then
  echo "upolos-d2 Windows compatibility currently targets x86_64/amd64 only." >&2
  exit 1
fi

sudo dpkg --add-architecture i386
sudo apt-get update
sudo apt-get install -y wine wine64 wine32:i386 winetricks
echo "Wine installed. Reboot or log out/in if your desktop session needs refreshing."
echo "Proton is optional and is normally managed through a supported game launcher."
