# UPOLOS D2

A lightweight, custom Debian 13 desktop OS. UPOLOS is its own implementation, taking selected ideas from Lumo OS (labwc/Waybar desktop, launcher, controls, low-memory tuning) and Luma OS (live-build, hybrid ISO, installer and boot validation). Upstream repositories are references only; no upstream submodules or complete file trees are shipped.

## Planned features
- Debian 13 trixie, amd64
- labwc Wayland, Waybar panel/dock, Wofi launcher and UPOLOS control center
- SDDM login, Calamares installer, GRUB BIOS/UEFI boot
- NetworkManager, PipeWire, Bluetooth, firmware, zram and VM guest tools

## Status
Fresh implementation in progress. Source validation and ISO build are not yet confirmed. Do not install over an existing OS until BIOS, UEFI, installer and installed-boot tests pass.

## Build
On Debian 13:
```bash
sudo apt update
sudo apt install -y live-build xorriso grub-pc-bin grub-efi-amd64-bin mtools dosfstools squashfs-tools debootstrap
git clone https://github.com/upol098/upolos-d2-.git
cd upolos-d2-
sudo ./scripts/build-iso.sh
```
ISO output: `dist/UPOLOS-D2-amd64.iso`.

See `docs/ARCHITECTURE.md`, `docs/VM-TEST-PLAN.md` and `THIRD_PARTY_NOTICES.md`.
