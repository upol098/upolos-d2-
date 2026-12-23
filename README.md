# upolos-d2

A Debian-based, x86_64 desktop OS project by Upol. The current hardware target is 4 GB RAM with balanced performance.

 > Development status: experimental. ISO builds and source checks do not prove runtime compatibility; VirtualBox and physical hardware validation are still required.

## Current implementation in this branch

- A Qt 6 / QML experimental desktop shell with a fullscreen panel, dock, app launcher, quick settings, settings overview and live CPU/RAM cards.
- A swaylock-based screen-lock action (Meta+L or the power icon) using the Linux account's PAM authentication; it requires a valid password on the live user.
- Plymouth splash packages and the standard spinner theme support the kernel's `quiet splash` boot path; this is not yet a custom Windows-style branded animation.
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

Select an initial edition with `UPOLOS_EDITION=nebula|pulse|stealth|nova`. The first-boot edition lock is implemented in the live session. A guided disk installer, graphical login experience, complete settings controls and hardware validation are not yet implemented.

Run source checks with:

```bash
bash tests/source-check.sh
```

## Planned work

Bootable live image and installer, first-boot edition lock, full settings controls, notifications, audio/Bluetooth/display controls, Chromium packaging, advanced animations, runtime integration testing, accessibility, security review and physical-hardware validation remain future work.
