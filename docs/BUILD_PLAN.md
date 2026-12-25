# Fresh rebuild plan

## Phase 1 — source foundation
- Pin Lumo OS and Luma OS as submodules.
- Preserve their upstream commit identities and notices.
- Run source and metadata checks.

## Phase 2 — UPOLOS desktop integration
- Adapt Lumo's session, panel, dock, launcher, quick settings, greeter, defaults, and package metadata.
- Ensure the live user has a documented administrator path and that installed users are created by the installer.
- Add original UPOLOS branding; do not ship Luma concept raster assets as finished brand assets.

## Phase 3 — image and installer
- Create a clean Debian 13 amd64 image configuration.
- Include firmware, NetworkManager, PipeWire, zram, graphics drivers, and VirtualBox guest support.
- Integrate Calamares only after module ordering, partitioning, bootloader, user creation, and post-install cleanup are verified.

## Phase 4 — validation
- Static checks and shell lint.
- Build ISO on GitHub Actions.
- QEMU BIOS boot and UEFI boot.
- QEMU graphical session smoke test and installer test.
- VirtualBox test: display auto-resize, audio, network, reboot, installed boot.
- Publish ISO, SHA256, package manifest, build log, and test report only when all required jobs pass.

## Release gate
Until Phase 4 passes, mark the image experimental and do not recommend replacing an existing operating system or formatting a real disk.
