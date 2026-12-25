# VM test plan

Suggested VM: 2 CPU cores, 4 GB RAM, 40 GB disk, 128 MB video memory, VMSVGA and NAT.

1. Boot ISO in legacy BIOS and UEFI.
2. Confirm live desktop, panel, dock, launcher and control center.
3. Test terminal, file manager, browser, networking, audio and Bluetooth where available.
4. Test display resizing at 1280x720 and 1920x1080.
5. Test Calamares using only an empty disposable virtual disk.
6. Detach ISO and boot installed disk.
7. Verify user login, permissions, networking, audio and desktop.
8. Save logs, screenshots, checksum and report.

CI build success is not a substitute for interactive VM testing.
