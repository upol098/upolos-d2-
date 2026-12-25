#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
if [[ $EUID -ne 0 ]]; then echo "Run: sudo bash scripts/build-iso.sh" >&2; exit 1; fi
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y live-build xorriso grub-pc-bin grub-efi-amd64-bin mtools dosfstools squashfs-tools debootstrap
mkdir -p dist
chmod +x auto/config config/hooks/normal/*.chroot config/includes.chroot/usr/bin/upolos-* config/includes.chroot/usr/local/sbin/upolos-live-cleanup
lb clean --purge || true
lb config
lb build 2>&1 | tee dist/live-build.log
ISO="$(find . -maxdepth 1 -type f -name '*.iso' -print -quit)"
if [[ -z "$ISO" ]]; then echo "ERROR: live-build produced no ISO" >&2; exit 1; fi
mv "$ISO" dist/UPOLOS-D2-amd64.iso
sha256sum dist/UPOLOS-D2-amd64.iso > dist/SHA256SUMS
printf 'Build UTC: %s\n' "$(date -u +%FT%TZ)" > dist/build-info.txt
echo "ISO ready: dist/UPOLOS-D2-amd64.iso"\n# Keep a small manifest beside the image for reproducibility.\nfind config -type f -print | sort > dist/config-file-manifest.txt
