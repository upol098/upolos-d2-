# UPOLOS D2 architecture

- Base: Debian 13 trixie amd64, systemd, live-boot and live-config.
- Display: labwc Wayland, SDDM, XWayland.
- Desktop: Waybar panel/dock, Wofi launcher, UPOLOS control menu, mako, swaylock and swayidle.
- Services: NetworkManager, PipeWire/WirePlumber, BlueZ, polkit, AccountsService.
- Low-memory: zram-tools, bounded journald and conservative sysctl.
- Installer: Calamares, GRUB for BIOS/UEFI.
- Image: Debian live-build hybrid ISO, firmware and VM guest tools.

Live autologin/passwordless sudo must be limited to live media and removed from installed systems. Installed users must be created by the installer. Keep labwc as the only default desktop. Controls must call real system tools.

4 GB RAM is a design target, not a measured guarantee. Measure before advertising compatibility.
