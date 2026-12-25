# UPOLOS D2 upstream integration plan

This branch records the compatibility and licensing decisions before importing upstream code. It intentionally does not replace the existing UPOLOS shell or copy either distribution wholesale.

## Current architecture

- Base: Debian 13 (Trixie), amd64.
- Desktop: existing UPOLOS Qt 6 / QML shell with a Python/PySide6 system bridge.
- Current project target: balanced operation on 4 GB RAM.
- Existing first-boot edition selection and swaylock-based screen-lock work must be preserved.

## Upstream audit

### salom600/lumo-os

- Debian 13; labwc/Wayland session assembled from lightweight components.
- Includes Lumo Tools, Store, Settings, SDDM greeter, Calamares branding, live-session setup and QEMU-oriented CI.
- Original project code/assets are GPL-3.0-or-later.
- Best candidates to study/adapt: package selection, system service integration patterns, hardware fallback, live-session behavior, Calamares configuration, and CI validation.
- Do not import the full Lumo Shell as a second desktop: UPOLOS already has its own Qt/QML shell and running two competing session shells would add complexity and memory use.

### ikarelin/luma-os

- Debian 13; GNOME-based experimental alpha with Calamares, Chromium, Aura Glass styling and live-build configuration.
- Project scripts/configuration/docs/original SVG concepts are MIT unless otherwise noted; prototype raster brand concepts are not final release assets.
- Best candidates to study/adapt: live-build organization, package hooks, installer/bootloader handling, theme ideas and build documentation.
- Do not install GNOME as a second default desktop in the 4 GB UPOLOS baseline.

## Integration decisions

1. Keep UPOLOS D2 as the product identity and retain its Qt 6/QML desktop as the default session.
2. Keep the Debian 13 base and the existing low-memory target.
3. Evaluate Lumo's lightweight system integration and hardware fallback patterns one feature at a time.
4. Evaluate Luma's Calamares/live-build configuration as a reference for a guided installer; do not copy server-specific URLs, credentials, cache paths or build-host assumptions.
5. Prefer one coherent session and one package manager path. Avoid adding GNOME or a second panel/dock stack to the default image.
6. Preserve upstream notices and licenses. Any adapted Lumo-derived code must remain GPL-3.0-or-later-compatible and carry required notices; MIT-derived portions must retain the MIT copyright and permission notice. Audit every imported file and asset individually before distribution.
7. Do not describe the ISO as production-ready until clean builds, package checks, QEMU boot tests, installer tests, and physical hardware tests pass.

## Planned implementation sequence

- [x] Inventory the current UPOLOS build scripts, package lists, live hooks, session files and CI workflow.
- [x] Compare upstream package lists and select only packages required by the UPOLOS session.
- [x] Add CI for the integration branch and emit ISO checksums, package manifest and build metadata (pending a successful Actions run).
- [ ] Add automated QEMU boot smoke tests and capture boot/session logs.
- [ ] Integrate a branded installer only after testing BIOS and UEFI paths in disposable virtual disks.
- [x] Add Wi-Fi, Bluetooth and PipeWire audio controls with missing-service error handling; add zram, journal limits and firmware baseline.
- [ ] Run source checks, shell syntax checks, package dependency checks, QEMU tests and a 4 GB RAM performance test.

## Validation gate

A release candidate must pass:
- clean Debian 13 amd64 ISO build;
- checksum and package-manifest generation;
- BIOS and UEFI boot in QEMU;
- first-boot edition selection and persistence;
- lock/unlock with the live user's configured password;
- launcher, file manager, terminal, network status and core settings smoke tests;
- installer test on an empty disposable virtual disk;
- idle RAM measurement and review of enabled background services.

## Upstream references

- Lumo OS: https://github.com/salom600/lumo-os
- Luma OS: https://github.com/ikarelin/luma-os

## Implemented in the integration branch\n\n- UPOLOS Qt/QML remains the only desktop shell; Lumo's lightweight-system principles are applied through zram, bounded journald storage, VM tuning and firmware selection.\n- The live labwc session now starts the edition selector from its session autostart.\n- Quick settings now expose real Bluetooth power and PipeWire output-volume/mute actions, in addition to NetworkManager Wi-Fi actions.\n- The ISO workflow now runs for `integration/**` branches and is configured to publish checksums, a package manifest and build metadata.\n- The Luma contribution is limited to Debian live-build/hybrid-image design principles; no unverified Calamares configuration or server-specific build assumptions are copied.\n\nThis branch contains source changes, not a verified release. The GitHub Actions build, BIOS/UEFI boot, first-boot flow, audio/Bluetooth hardware, installer and physical-device checks still need to pass before the OS can be called complete or safe for installation.
