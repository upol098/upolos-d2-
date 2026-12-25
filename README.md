# UPOLOS D2

**UPOLOS D2** is Upol's experimental Debian 13 (Trixie) x86_64 desktop OS, built around a custom Qt 6 / QML desktop and a lightweight Wayland session.

> Status: active development / experimental. A successful source check or ISO build is not proof of reliable installation or hardware compatibility.

## Desktop experience

- Custom fullscreen Qt 6 / QML desktop with top panel, floating dock, app launcher, quick settings and settings overview.
- Four first-boot editions: Nebula, Pulse, Stealth and Nova. The selected edition is stored once; changing it requires reinstalling.
- Lock screen shortcut: Meta+L or the power icon. Authentication uses the live account's PAM password.
- Live CPU and memory indicators.
- App launchers for Chromium, Thunar, terminal, settings, media player and photos.
- Wi-Fi scanning and connection through NetworkManager.
- Bluetooth power control through BlueZ and audio volume/mute through PipeWire when those services and devices are available.
- Software-rendering fallback for low-end GPUs and virtual machines.

## Lightweight and hardware integration

UPOLOS keeps one desktop session instead of installing two competing shells. It selectively applies ideas from the upstream Lumo OS project:

- zram-based memory compression for low-memory systems;
- bounded system journal usage and conservative VM settings;
- Debian firmware packages for common wireless and graphics devices;
- PipeWire / WirePlumber audio and BlueZ Bluetooth integration.

The base target is 4 GB RAM, but actual performance depends on the CPU, GPU, storage and running applications. Firmware packages can increase ISO size.

## Build and test

On Debian 13, install the packages in `packaging/apt/upolos-desktop.list`, then run:

```bash
bash bootstrap.sh
sudo bash scripts/build-iso.sh
```

Run source checks:

```bash
bash tests/source-check.sh
```

GitHub Actions builds on `main` and `integration/**` pushes. The artifact is intended to include the ISO, SHA256 checksum, package manifest and build metadata.

## Upstream integration

- Lumo OS (GPL-3.0-or-later): lightweight session and system-integration ideas.
- Luma OS (MIT, subject to per-file notices): Debian live-build and installer/bootloader design ideas.

UPOLOS does not copy either complete distribution, does not ship GNOME as a second desktop, and does not reuse upstream branding. Adapted code and assets must retain their applicable notices and license terms.

See [docs/UPSTREAM-INTEGRATION.md](docs/UPSTREAM-INTEGRATION.md) for the integration record.

## Known limitations

- No validated guided disk installer yet; do not replace an existing OS or format a disk based on this experimental build.
- SDDM / labwc startup, edition persistence, lock/unlock and the new Bluetooth/audio controls still require QEMU and physical-hardware validation.
- Settings pages are not yet a complete system control center.
- Windows compatibility (Wine/Proton) and Android compatibility (Waydroid) are optional, hardware-dependent add-ons and are not part of the base image.
- BIOS and UEFI boot, networking, sound, graphics, suspend/resume and installation must be tested on real target hardware before any stable release.

Created by **UPOL**.
