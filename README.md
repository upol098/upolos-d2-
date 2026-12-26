# VEM OS

**A lightweight, polished Debian desktop built for everyday PCs.**

VEM OS is an independent Debian 13 (Trixie) amd64 distribution. Its desktop is built around labwc/Wayland and a custom VEM experience, with a focus on low-resource systems, clear defaults and reliable installation.

## Desktop
- labwc Wayland compositor with XWayland compatibility.
- Waybar top panel and separate left-side application dock.
- Wofi application launcher and VEM Quick Settings.
- Custom SDDM login screen with user/session selection, password authentication and power controls.
- Thunar, Firefox ESR, Foot terminal, Mousepad and mpv.
- NetworkManager, PipeWire/WirePlumber, Bluetooth and polkit.
- Dark translucent surfaces, rounded controls and blue accent styling.

## System
- Debian 13 Trixie, amd64.
- Hybrid live ISO with BIOS and UEFI boot support.
- Calamares installer and GRUB installation.
- Firmware, Mesa/Vulkan, Intel/AMD microcode and VM guest tools.
- zram and conservative system defaults for low-memory machines.

## Build
GitHub Actions builds the ISO from the repository. The build is split into bootstrap, chroot and binary stages so BIOS boot files are verified and staged in the live-build chroot before the ISO bootloader stage.

On a Debian 13 build host:
```sh
sudo apt update
sudo apt install -y live-build isolinux syslinux-common xorriso grub-pc-bin grub-efi-amd64-bin mtools dosfstools squashfs-tools debootstrap
git clone https://github.com/upol098/upolos-d2-.git
cd upolos-d2-
sudo bash scripts/build-iso.sh
```

Output: `dist/VEM-OS-amd64.iso` with SHA256 checksum and build logs.

Run source checks before building:
```sh
bash scripts/check-source.sh
```

The 4 GB RAM target is a design goal, not a measured guarantee. Test the ISO in a VM and on representative hardware before installing it over an existing operating system.

## Upstream references
- Lumo OS: lightweight labwc/Waybar desktop architecture, controls and greeter design.
- Luma OS: Debian live-build, hybrid ISO and Calamares configuration patterns.

See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) for attribution and license details.
