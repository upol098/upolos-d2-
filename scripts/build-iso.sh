#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

if [[ $EUID -ne 0 ]]; then
  echo "Run: sudo bash scripts/build-iso.sh" >&2
  exit 1
fi

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y live-build isolinux syslinux-common xorriso grub-pc-bin grub-efi-amd64-bin mtools dosfstools squashfs-tools debootstrap

mkdir -p dist
chmod +x auto/config config/hooks/normal/*.chroot config/includes.chroot/usr/bin/* config/includes.chroot/usr/local/sbin/*

# Start from a clean live-build state. BIOS files must be staged inside
# live-build's chroot because the syslinux binary stage reads them there.
lb clean --purge || true
lb config

{
  echo "=== VEM OS: Debian bootstrap ==="
  lb bootstrap

  echo "=== VEM OS: chroot package and hook configuration ==="
  lb chroot

  CHROOT="$ROOT/chroot"
  test -d "$CHROOT"
  ISOLINUX_BIN="$(find "$CHROOT/usr/lib" -type f -iname isolinux.bin -print -quit)"
  VESAMENU_BIN="$(find "$CHROOT/usr/lib" -type f -name vesamenu.c32 -print -quit)"

  if [[ -z "$ISOLINUX_BIN" || ! -s "$ISOLINUX_BIN" ]]; then
    echo "ERROR: isolinux.bin was not installed in the live-build chroot." >&2
    exit 1
  fi
  if [[ -z "$VESAMENU_BIN" || ! -s "$VESAMENU_BIN" ]]; then
    echo "ERROR: vesamenu.c32 was not installed in the live-build chroot." >&2
    exit 1
  fi

  install -d -m 0755 "$CHROOT/root/isolinux"
  install -m 0644 "$ISOLINUX_BIN" "$CHROOT/root/isolinux/isolinux.bin"
  install -m 0644 "$VESAMENU_BIN" "$CHROOT/root/isolinux/vesamenu.c32"
  test -s "$CHROOT/root/isolinux/isolinux.bin"
  test -s "$CHROOT/root/isolinux/vesamenu.c32"
  echo "Verified BIOS boot files inside the chroot."

  echo "=== VEM OS: ISO binary stage ==="
  lb binary
} 2>&1 | tee dist/live-build.log

ISO="$(find . -maxdepth 1 -type f -name '*.iso' -print -quit)"
if [[ -z "$ISO" ]]; then
  echo "ERROR: live-build produced no ISO" >&2
  exit 1
fi

mv "$ISO" dist/VEM-OS-amd64.iso
sha256sum dist/VEM-OS-amd64.iso > dist/SHA256SUMS
printf 'VEM OS build UTC: %s\n' "$(date -u +%FT%TZ)" > dist/build-info.txt
find config -type f -print | sort > dist/config-file-manifest.txt
echo "ISO ready: dist/VEM-OS-amd64.iso"
