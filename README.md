# upolos-d2

**A lightweight Debian-based futuristic desktop OS project by Upol.**

This repository contains a source-tree generator. Run `bash bootstrap.sh` in a clean Debian 12 amd64 environment to generate the live-build project files, then inspect them before building.

## Build
```bash
sudo apt update
sudo apt install -y live-build debootstrap xorriso squashfs-tools
bash bootstrap.sh
sudo ./scripts/build-iso.sh
```

The target desktop uses Openbox, Tint2, Rofi, Picom, Conky and GTK. The first-login wizard offers Nebula, Pulse, Stealth and Nova editions; the selected profile is locked and changing it is documented as reinstall-only.

**Important:** This is an experimental starter, not a validated OS release. The ISO build and first-boot flow need testing in a virtual machine and on target hardware. Do not install over an existing operating system without a backup. Hardware compatibility and a bootable ISO are not guaranteed.

Creator credit: **Upol**.
