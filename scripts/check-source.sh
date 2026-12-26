#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

required=(
  auto/config
  config/package-lists/upolos-base.list.chroot
  config/package-lists/upolos-desktop.list.chroot
  config/package-lists/upolos-system.list.chroot
  config/package-lists/upolos-installer.list.chroot
  config/includes.chroot/etc/xdg/labwc/autostart
  config/includes.chroot/etc/xdg/waybar/config.jsonc
  config/includes.chroot/etc/xdg/waybar/dock.jsonc
  config/includes.chroot/usr/bin/upolos-launcher
  config/includes.chroot/usr/bin/upolos-control-center
  config/includes.chroot/usr/share/sddm/themes/vem/Main.qml
  config/includes.chroot/usr/share/sddm/themes/vem/theme.conf
  config/includes.chroot/usr/share/sddm/themes/vem/metadata.desktop
  config/includes.chroot/etc/calamares/settings.conf
  scripts/build-iso.sh
  config/hooks/normal/005-upolos-stage-bios.hook.chroot
  config/hooks/normal/010-upolos-release.hook.chroot
  config/hooks/normal/020-upolos-live-privileges.hook.chroot
)
for f in "${required[@]}"; do
  test -s "$f" || { echo "Missing required VEM OS file: $f"; exit 1; }
done

bash -n scripts/build-iso.sh
sh -n auto/config
for f in config/hooks/normal/*.chroot config/includes.chroot/usr/bin/* config/includes.chroot/usr/local/sbin/* config/includes.chroot/etc/xdg/labwc/autostart; do
  [ -f "$f" ] || continue
  sh -n "$f"
done

python3 -m json.tool config/includes.chroot/etc/xdg/waybar/config.jsonc >/dev/null
python3 -m json.tool config/includes.chroot/etc/xdg/waybar/dock.jsonc >/dev/null
grep -q 'sddm.login' config/includes.chroot/usr/share/sddm/themes/vem/Main.qml
grep -q 'sddm.powerOff' config/includes.chroot/usr/share/sddm/themes/vem/Main.qml
grep -q 'VEM OS' README.md
echo "VEM OS source validation passed."
