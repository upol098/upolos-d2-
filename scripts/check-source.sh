#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
required=(auto/config config/package-lists/upolos-base.list.chroot config/package-lists/upolos-desktop.list.chroot config/package-lists/upolos-system.list.chroot config/package-lists/upolos-installer.list.chroot config/includes.chroot/etc/xdg/labwc/autostart config/includes.chroot/etc/xdg/waybar/config.jsonc config/includes.chroot/usr/bin/upolos-launcher config/includes.chroot/usr/bin/upolos-control-center config/includes.chroot/etc/calamares/settings.conf scripts/build-iso.sh config/hooks/normal/005-upolos-stage-bios.hook.chroot config/hooks/normal/010-upolos-release.hook.chroot config/hooks/normal/020-upolos-live-privileges.hook.chroot)
for f in "${required[@]}"; do test -s "$f" || { echo "Missing: $f"; exit 1; }; done
bash -n scripts/build-iso.sh
sh -n auto/config
sh -n config/hooks/normal/005-upolos-stage-bios.hook.chroot
sh -n config/hooks/normal/010-upolos-release.hook.chroot
sh -n config/hooks/normal/020-upolos-live-privileges.hook.chroot
sh -n config/includes.chroot/usr/bin/upolos-launcher
sh -n config/includes.chroot/usr/bin/upolos-control-center
python3 -m json.tool config/includes.chroot/etc/xdg/waybar/config.jsonc >/dev/null
echo "UPOLOS D2 source validation passed."
