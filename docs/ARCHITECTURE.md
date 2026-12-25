# UPOLOS D2 architecture

## Selected foundation

| Layer | Direction | Source / rationale |
|---|---|---|
| Base OS | Debian 13 trixie, amd64 | Stable Debian package ecosystem |
| Compositor | labwc (Wayland) | Lumo's lightweight wlroots-based desktop |
| Panel / dock | Waybar | One lightweight process for status bar and dock/taskbar |
| Desktop utilities | Lumo tools, adapted and rebranded | Keep upstream licensing and preserve working backends |
| Login | SDDM with QML greeter | Lumo's greeter is the starting point |
| Audio | PipeWire + WirePlumber | Modern audio stack |
| Network | NetworkManager | Standard Linux network management |
| Low memory | zram, bounded journald, conservative services | Lumo's tested low-memory approach |
| Live image | Debian live image / hybrid ISO | Luma live-build configuration is a reference |
| Installer | Calamares | Integrate only after UEFI + BIOS install tests |
| Firmware | Debian non-free-firmware archive | Hardware coverage, with package/license review |

## Integration rules

1. Keep the default desktop lightweight; do not install GNOME as a second full desktop.
2. Adapt Lumo's desktop as a cohesive whole rather than mixing unrelated shells.
3. Rebrand all user-facing names, session IDs, package names, greeter labels, and artwork to UPOLOS only after checking every reference.
4. Use Luma's live-build and Calamares work as a reference, not as an unreviewed bulk copy. Its current GNOME-oriented package selections are not the target desktop.
5. Keep live-session autologin separate from installed-system login. The installed system must create a normal user and must not silently retain a live autologin or passwordless root configuration.
6. Test ISO boot, graphical session, network, audio, display resizing in VirtualBox, and installer in QEMU before publishing a release.
7. Preserve third-party notices and check licenses per file and asset.

## Hardware target

The initial target is x86_64 PCs with 4 GB RAM. This is a design target, not a measured guarantee. Report actual idle RAM and test on both VirtualBox and physical hardware before claiming compatibility.
