# UStore and desktop applications

UStore has three sections: native Debian applications, Android runtime, and Windows compatibility.

The native list includes Chromium, Thunar, XFCE Terminal, gThumb, MPV, Mousepad, Evince, File Roller, GNOME Calculator, GNOME System Monitor, Flameshot, Blueman and Pavucontrol. The store uses an explicit package allow-list and requests administrator approval through PolicyKit before apt installs a package.

Install UStore from the repository root with `sudo bash packaging/install-desktop-apps.sh`.

The Android page opens Waydroid if installed. It does not download APKs or claim that all Android apps are compatible. The Windows page selects a local EXE/MSI and launches it with Wine; compatibility is not guaranteed. Both runtimes remain optional because they can be resource-intensive on a 4 GB system.
