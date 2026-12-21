# upolos-d2

A Debian-based, x86_64 desktop OS project by Upol. The current hardware target is 4 GB RAM with balanced performance.

> Development status: experimental foundation. This repository is not yet a complete OS image and has not been validated on physical hardware.

## Current implementation in this branch

- A Qt 6 / QML desktop-shell prototype with a panel, app launcher, dock, quick settings and profile-aware visual identity.
- A Python/PySide6 system bridge for launching installed desktop applications and controlling Wi-Fi through NetworkManager's `nmcli`.
- A Chromium launcher using a dedicated Upolos browser profile.
- Runtime setup/check scripts for Wine/Proton and Waydroid. They are optional and are not started automatically.
- A Debian 13 (Trixie) package baseline and developer checks.

## Hardware and compatibility targets

- x86_64 only; 4 GB RAM minimum target.
- Linux applications run natively.
- Windows applications use Wine; Proton is optional for compatible games. Not every Windows application or game is supported.
- Android applications use Waydroid where the kernel, graphics stack and device support it. Google Play services and every Android app are not guaranteed.
- Windows virtual machines are optional and are not part of the 4 GB baseline.

## Development

On Debian 13, install the packages listed in `packaging/apt/upolos-desktop.list`, then run:

```bash
python3 desktop/shell/main.py
```

The shell expects a Wayland session and a running NetworkManager service for Wi-Fi controls. It can still display the desktop when NetworkManager is unavailable; network actions will report an error rather than pretending to connect.

Select an initial edition with `UPOLOS_EDITION=nebula|pulse|stealth|nova`. The first-boot edition lock and installer integration are not implemented in this branch yet.

Run source checks with:

```bash
bash tests/source-check.sh
```

## Planned work

Bootable live image and installer, first-boot edition lock, full system settings, file manager, notifications, audio/Bluetooth/display controls, Chromium packaging, polished shell animations, runtime integration testing, accessibility, security review and physical-hardware validation remain future work.
