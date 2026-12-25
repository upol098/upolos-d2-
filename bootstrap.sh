#!/usr/bin/env bash
# upolos-d2 source tree generator — created by Upol
set -Eeuo pipefail
mkdir -p auto config/package-lists config/archives config/bootloaders/isolinux config/includes.chroot/etc/skel/.config/{openbox,picom,conky,tint2,rofi} config/includes.chroot/usr/local/bin config/includes.chroot/usr/local/sbin config/includes.chroot/etc/xdg/autostart config/includes.chroot/usr/share/backgrounds config/includes.chroot/etc/sudoers.d config/hooks/normal config/includes.chroot/etc/sddm.conf.d .github/workflows scripts

# Debian Trixie's librsvg2-bin provides rsvg-convert; live-build's Syslinux
# stage still invokes the legacy "rsvg" command name.
mkdir -p config/includes.chroot/usr/bin
cat > config/includes.chroot/usr/bin/rsvg <<'RSVG'
#!/bin/bash
# Compatibility with live-build's legacy: rsvg [options] input.svg output.png
if (( $# >= 2 )); then
    output="${!#}"
    set -- "${@:1:$(($# - 1))}" -o "$output"
fi
exec /usr/bin/rsvg-convert "$@"
RSVG
chmod 0755 config/includes.chroot/usr/bin/rsvg

# ISOLINUX needs an explicit configuration file at /isolinux/isolinux.cfg.
# Without it, the bootloader drops to the "boot:" prompt with
# "No configuration file found".
cat > config/bootloaders/isolinux/isolinux.cfg <<'EOF'
UI vesamenu.c32
DEFAULT live
PROMPT 0
TIMEOUT 100
ONTIMEOUT live
NOESCAPE 1
MENU TITLE UPOLOS / D2
MENU CLEAR

LABEL live
  MENU LABEL UPOLOS D2 - Live
  KERNEL /live/vmlinuz
  APPEND initrd=/live/initrd.img boot=live components quiet splash username=user hostname=upolos-d2

LABEL live-safe
  MENU LABEL UPOLOS D2 - Live (safe graphics)
  KERNEL /live/vmlinuz
  APPEND initrd=/live/initrd.img boot=live components nomodeset username=user hostname=upolos-d2
EOF
cat > auto/config <<'EOF'
#!/bin/sh
set -e
lb config noauto --mode debian --distribution trixie --security false --architectures amd64 --archive-areas "main contrib non-free-firmware" --apt-recommends false --initsystem systemd --binary-images iso-hybrid --debian-installer false --memtest none --bootappend-live "boot=live components quiet splash" --iso-application "upolos-d2" --iso-volume "UPOLOS_D2" "${@}"
EOF
# Explicitly pin the live-config backend to systemd. If this file is absent,
# live-build may generate a sysvinit package list and conflict with systemd-sysv.
cat > config/package-lists/live.list.chroot <<'EOF'
live-boot
live-config
live-config-systemd
user-setup
EOF
cat > config/archives/upolos-security.list.chroot <<'EOF'
deb http://security.debian.org/debian-security trixie-security main contrib non-free-firmware
EOF
cat > config/package-lists/upolos.list.chroot <<'EOF'
ca-certificates
syslinux-utils
live-boot
live-config
live-config-systemd
systemd-sysv
sddm
labwc
xwayland
qt6-wayland
qml6-module-qtquick
qml6-module-qtquick-controls
qml6-module-qtquick-layouts
qml6-module-qtquick-effects
qml6-module-qtquick-window
qml6-module-qtquick-templates
qml6-module-qtqml-workerscript
qml6-module-qtqml-models
python3
python3-gi
gir1.2-gtk-3.0
python3-pyside6.qtcore
python3-pyside6.qtgui
python3-pyside6.qtqml
python3-pyside6.qtquick
python3-pyside6.qtwidgets
python3-gi
gir1.2-gtk-3.0
pkexec
python3-psutil
xdg-utils
desktop-file-utils
fonts-inter
fonts-dejavu
locales
lxqt-config
fonts-noto-core
fonts-noto-color-emoji
network-manager
network-manager-gnome
firmware-linux-free
firmware-misc-nonfree
firmware-iwlwifi
firmware-realtek
firmware-amd-graphics
firmware-intel-graphics
mesa-vulkan-drivers
zram-tools
wpasupplicant
bluez
blueman
pipewire
pipewire-bin
wireplumber
libspa-0.2-bluetooth
pipewire-audio
pipewire-pulse
pavucontrol
udisks2
polkitd
lxqt-policykit
upower
gvfs
gvfs-backends
chromium
thunar
mousepad
xfce4-terminal
gthumb
mpv
ffmpeg
evince
file-roller
gnome-calculator
gnome-system-monitor
flameshot
swaylock
plymouth
plymouth-themes
EOF
# UPOLOS keeps a single labwc session. Start the edition selector from the
# actual labwc session autostart rather than relying on a desktop environment.
mkdir -p config/includes.chroot/etc/skel/.config/labwc
cat > config/includes.chroot/etc/skel/.config/labwc/autostart <<'EOF'
#!/bin/sh
upolos-profile &
EOF
chmod 0755 config/includes.chroot/etc/skel/.config/labwc/autostart

# Lightweight tuning adapted from Lumo OS principles: zram first, bounded
# journal growth, and conservative cache/writeback settings for 4 GB systems.
mkdir -p config/includes.chroot/etc/default \
  config/includes.chroot/etc/systemd/journald.conf.d \
  config/includes.chroot/etc/sysctl.d \
  config/hooks/normal
cat > config/includes.chroot/etc/default/zramswap <<'EOF'
ALGO=zstd
PERCENT=50
PRIORITY=100
EOF
cat > config/includes.chroot/etc/systemd/journald.conf.d/10-upolos-limits.conf <<'EOF'
[Journal]
SystemMaxUse=100M
RuntimeMaxUse=50M
SystemMaxFileSize=20M
EOF
cat > config/includes.chroot/etc/sysctl.d/90-upolos-low-memory.conf <<'EOF'
vm.swappiness=100
vm.vfs_cache_pressure=75
vm.dirty_background_ratio=5
vm.dirty_ratio=15
EOF
cat > config/hooks/normal/0200-upolos-low-memory.hook.chroot <<'EOF'
#!/bin/sh
set -eu
systemctl enable zramswap.service 2>/dev/null || true
EOF
chmod 0755 config/hooks/normal/0200-upolos-low-memory.hook.chroot

cat > config/includes.chroot/etc/skel/.config/openbox/autostart <<'EOF'
nitrogen --restore &
picom --config "$HOME/.config/picom/picom.conf" &
tint2 &
conky -c "$HOME/.config/conky/conky.conf" &
EOF
cat > config/includes.chroot/etc/skel/.config/openbox/rc.xml <<'EOF'
<?xml version="1.0"?>
<openbox_config xmlns="http://openbox.org/3.4/rc">
 <keyboard>
  <keybind key="W-Return"><action name="Execute"><command>xfce4-terminal</command></action></keybind>
  <keybind key="W-d"><action name="Execute"><command>rofi -show drun</command></action></keybind>
  <keybind key="W-e"><action name="Execute"><command>thunar</command></action></keybind>
  <keybind key="W-f"><action name="Execute"><command>firefox-esr</command></action></keybind>
 </keyboard>
 <theme><name>Arc-Dark</name><titleLayout>NLIMC</titleLayout></theme>
 <desktops><number>1</number><names><name>UPOLOS / D2</name></names></desktops>
</openbox_config>
EOF
cat > config/includes.chroot/etc/skel/.config/picom/picom.conf <<'EOF'
backend = "xrender";
vsync = false;
shadow = true;
shadow-radius = 10;
shadow-opacity = 0.20;
fading = true;
fade-delta = 5;
inactive-opacity = 0.96;
blur-method = "none";
EOF
cat > config/includes.chroot/etc/skel/.config/conky/conky.conf <<'EOF'
conky.config = { alignment='top_right', background=false, double_buffer=true, update_interval=2, own_window=true, own_window_type='desktop', own_window_argb_visual=true, own_window_argb_value=125, minimum_width=220, use_xft=true, font='DejaVu Sans:size=9', default_color='E8F1FF', draw_shades=false };
conky.text = [[
${font DejaVu Sans:bold:size=13}UPOLOS / D2${font}
${color #66D9EF}SYSTEM STATUS${color}
Host: ${nodename}
Kernel: ${kernel}
Uptime: ${uptime}
CPU: ${cpu}% ${cpubar 5}
RAM: ${mem} / ${memmax}
${membar 5}
Root: ${fs_used /} / ${fs_size /}
${fs_bar 5 /}
]];
EOF
cat > config/includes.chroot/etc/skel/.config/tint2/tint2rc <<'EOF'
panel_items = LTSC
panel_position = bottom center horizontal
panel_size = 92% 38
panel_margin = 0 12
panel_padding = 8 4 8
panel_layer = top
taskbar_mode = single_desktop
task_icon = 1
task_text = 1
time1_format = %H:%M
time2_format = %A, %d %B
clock_font = DejaVu Sans 10
EOF
cat > config/includes.chroot/etc/skel/.config/rofi/config.rasi <<'EOF'
configuration { modi: "drun,run,window"; show-icons: true; font: "Noto Sans 11"; width: 42%; lines: 8; border-radius: 12px; }
* { bg: #101725ee; fg: #e8f1ff; accent: #66d9ef; background-color: @bg; text-color: @fg; }
window { border: 1px; border-color: @accent; padding: 18px; }
EOF
cat > config/includes.chroot/usr/share/backgrounds/upolos-d2.svg <<'EOF'
<svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080"><defs><linearGradient id="g" x2="1" y2="1"><stop stop-color="#070d19"/><stop offset=".6" stop-color="#102746"/><stop offset="1" stop-color="#080d18"/></linearGradient></defs><rect width="1920" height="1080" fill="url(#g)"/><g fill="none" stroke="#4cc9e8" stroke-opacity=".2"><circle cx="1430" cy="340" r="250"/><circle cx="1430" cy="340" r="390"/><path d="M0 900L700 160 1300 1000 1920 300"/></g><text x="110" y="470" fill="#eaf6ff" font-family="sans-serif" font-size="86" letter-spacing="12">UPOLOS</text><text x="118" y="535" fill="#66d9ef" font-family="sans-serif" font-size="25" letter-spacing="9">D E S K T O P   S Y S T E M</text></svg>
EOF
cat > config/includes.chroot/usr/local/sbin/upolos-lock-profile <<'EOF'
#!/bin/sh
set -eu
case "${1:-}" in Nebula|Pulse|Stealth|Nova) p="$1";; *) exit 2;; esac
install -d -m 0755 /etc/upolos-d2
[ ! -e /etc/upolos-d2/profile ] || exit 1
printf '%s\n' "$p" > /etc/upolos-d2/profile
chmod 0444 /etc/upolos-d2/profile
EOF
# Allow the live user to run only the validated profile-lock helper without
# an interactive root-password prompt. This does not grant general root access.
mkdir -p config/includes.chroot/etc/polkit-1/rules.d
cat > config/includes.chroot/etc/polkit-1/rules.d/00-upolos-profile-lock.rules <<'POLKIT'
polkit.addRule(function(action, subject) {
    if (action.id === "org.freedesktop.policykit.exec" &&
        subject.user === "user" &&
        action.lookup("program") === "/usr/local/sbin/upolos-lock-profile") {
        return polkit.Result.YES;
    }
});
POLKIT
chmod 0644 config/includes.chroot/etc/polkit-1/rules.d/00-upolos-profile-lock.rules

# Install the Qt/QML desktop shell into the live filesystem.
install -D -m 0644 desktop/shell/main.py config/includes.chroot/usr/lib/upolos-d2/shell/main.py
install -D -m 0644 desktop/shell/Main.qml config/includes.chroot/usr/lib/upolos-d2/shell/Main.qml

cat > config/includes.chroot/usr/local/bin/upolos-profile <<'EOF'
#!/usr/bin/env python3
import os, subprocess, time
from pathlib import Path

LOCK = Path("/etc/upolos-d2/profile")
PROFILES = {
    "Nebula": "Deep-space blue • balanced effects",
    "Pulse": "Cyan highlights • lively accents",
    "Stealth": "Minimal dark • low visual overhead",
    "Nova": "Aurora • luminous accents",
}

def launch_shell(edition):
    if edition not in PROFILES:
        raise RuntimeError("Invalid locked edition: " + edition)
    log_dir = Path.home() / ".local/state/upolos"
    log_dir.mkdir(parents=True, exist_ok=True)
    log_path = log_dir / "desktop-shell.log"
    env = os.environ.copy()
    env.setdefault("QT_QUICK_BACKEND", "software")
    with log_path.open("w") as log:
        proc = subprocess.Popen(
            ["/usr/bin/python3", "/usr/lib/upolos-d2/shell/main.py",
             "--edition=" + edition.lower()],
            stdout=log, stderr=subprocess.STDOUT, env=env,
            start_new_session=True
        )
    time.sleep(2)
    if proc.poll() is not None:
        details = log_path.read_text(errors="replace")[-2500:]
        raise RuntimeError("UPOLOS Desktop Shell failed to start. Log: "
                           + str(log_path) + "\\n" + details)
    return proc

# A locked edition must launch automatically on every subsequent login.
if LOCK.is_file():
    try:
        launch_shell(LOCK.read_text().strip())
    except Exception as exc:
        raise SystemExit(str(exc))
    raise SystemExit(0)

import gi
gi.require_version("Gtk", "3.0")
from gi.repository import Gtk

w = Gtk.Window(title="Welcome to upolos-d2")
w.set_border_width(24)
w.set_default_size(460, 300)
box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=14)
w.add(box)
box.pack_start(Gtk.Label(label="UPOLOS / D2"), False, False, 0)
box.pack_start(Gtk.Label(
    label="Choose once. Changing edition later requires reinstalling."
), False, False, 0)
choice = Gtk.ComboBoxText()
for name in PROFILES:
    choice.append_text(name)
choice.set_active(0)
box.pack_start(choice, False, False, 0)
description = Gtk.Label(label=PROFILES["Nebula"])
box.pack_start(description, False, False, 0)
choice.connect("changed", lambda widget: description.set_text(
    PROFILES[widget.get_active_text()]
))

def confirm(_button):
    edition = choice.get_active_text()
    dialog = Gtk.MessageDialog(
        transient_for=w, flags=0, message_type=Gtk.MessageType.WARNING,
        buttons=Gtk.ButtonsType.OK_CANCEL, text="Lock " + edition + " edition?"
    )
    if dialog.run() == Gtk.ResponseType.OK:
        try:
            subprocess.run(
                ["pkexec", "/usr/local/sbin/upolos-lock-profile", edition],
                check=True, capture_output=True, text=True, timeout=30
            )
            launch_shell(edition)
            w.destroy()
        except Exception as exc:
            error = Gtk.MessageDialog(
                transient_for=w, flags=0, message_type=Gtk.MessageType.ERROR,
                buttons=Gtk.ButtonsType.CLOSE, text="UPOLOS startup failed"
            )
            error.format_secondary_text(str(exc))
            error.run()
            error.destroy()
    dialog.destroy()

button = Gtk.Button(label="Confirm edition")
button.connect("clicked", confirm)
box.pack_end(button, False, False, 0)
w.connect("destroy", Gtk.main_quit)
w.show_all()
Gtk.main()
EOF
mkdir -p config/includes.chroot/etc/default
cat > config/includes.chroot/etc/default/locale <<'EOF'
LANG=C.UTF-8
EOF
cat > config/includes.chroot/etc/sddm.conf.d/upolos.conf <<'EOF'
[Autologin]
User=user
Session=labwc
Relogin=false
EOF
cat > config/hooks/normal/0100-upolos-live-user.hook.chroot <<'EOF'
#!/bin/sh
# The live user must be created by live-config at boot, not during image build.
# Pre-creating it here prevents live-config from initializing its credentials.
exit 0
EOF
chmod 0755 config/hooks/normal/0100-upolos-live-user.hook.chroot
cat > config/includes.chroot/etc/xdg/autostart/upolos-firstboot.desktop <<'EOF'
[Desktop Entry]
Type=Application
Name=upolos-d2 First Boot Setup
Exec=/usr/local/bin/upolos-profile
X-GNOME-Autostart-enabled=true
EOF
cat > scripts/build-iso.sh <<'EOF'
#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "$0")/.."
[[ $EUID -eq 0 ]] || { echo "Run with sudo: sudo $0"; exit 1; }
command -v lb >/dev/null || { echo "Install live-build first"; exit 1; }
chmod +x auto/config
lb clean --purge || true
lb config

# Create the Debian base filesystem before entering the chroot.
lb bootstrap
test -x chroot/usr/bin/env
test -d chroot/etc

# Use the complete Debian live-build bootloader template tree.
# A partial config/bootloaders directory is treated as a full replacement
# theme, which can omit required ISOLINUX files and leave the boot: prompt.
test -d /usr/share/live/build/bootloaders || { echo "Missing live-build bootloader templates"; exit 1; }
install -d -m 0755 config/bootloaders
cp -a /usr/share/live/build/bootloaders/. config/bootloaders/

# Ubuntu ships the ISOLINUX boot sector and BIOS COM32 modules separately
# from live-build's templates; install those package-owned files explicitly.
install -D -m 0644 /usr/lib/ISOLINUX/isolinux.bin config/bootloaders/isolinux/isolinux.bin
install -D -m 0644 /usr/lib/syslinux/modules/bios/ldlinux.c32 config/bootloaders/isolinux/ldlinux.c32
install -D -m 0644 /usr/lib/syslinux/modules/bios/libcom32.c32 config/bootloaders/syslinux_common/libcom32.c32
install -D -m 0644 /usr/lib/syslinux/modules/bios/libutil.c32 config/bootloaders/syslinux_common/libutil.c32
install -D -m 0644 /usr/lib/syslinux/modules/bios/vesamenu.c32 config/bootloaders/syslinux_common/vesamenu.c32

# live-build's ISOLINUX template uses links that resolve through /root/isolinux.
# Replace those links with real files so the binary stage can copy them reliably.
for module in isolinux.bin ldlinux.c32 libcom32.c32 libutil.c32 vesamenu.c32; do
  rm -f "config/bootloaders/isolinux/$module"
done
install -D -m 0644 /usr/lib/ISOLINUX/isolinux.bin config/bootloaders/isolinux/isolinux.bin
for module in ldlinux.c32 libcom32.c32 libutil.c32 vesamenu.c32; do
  install -D -m 0644 "/usr/lib/syslinux/modules/bios/$module" "config/bootloaders/isolinux/$module"
done

# Debian-mode live-build still unconditionally unpacks and repacks this
# legacy gfxboot archive, but only Ubuntu mode creates it automatically.
# Supply a valid empty newc archive; our own isolinux.cfg does not use gfxboot.
command -v cpio >/dev/null || { echo "Missing cpio utility"; exit 1; }
(cd config/bootloaders/isolinux && printf '' | cpio -o -H newc > bootlogo)
test -s config/bootloaders/isolinux/bootlogo

# Keep the distribution's matching ISOLINUX and Syslinux COM32 modules,
# but use a simple, explicit live entry for UPOLOS D2.
test -s config/bootloaders/isolinux/isolinux.bin
test -s config/bootloaders/isolinux/ldlinux.c32
test -s config/bootloaders/syslinux_common/libcom32.c32
test -s config/bootloaders/syslinux_common/libutil.c32
test -s config/bootloaders/syslinux_common/vesamenu.c32
cat > config/bootloaders/isolinux/isolinux.cfg <<'ISOCFG'
UI vesamenu.c32
DEFAULT live
PROMPT 0
TIMEOUT 100
ONTIMEOUT live
NOESCAPE 1
MENU TITLE UPOLOS / D2
MENU CLEAR

LABEL live
  MENU LABEL UPOLOS D2 - Live
  KERNEL /live/vmlinuz
  APPEND initrd=/live/initrd.img boot=live components quiet splash username=user hostname=upolos-d2

LABEL live-safe
  MENU LABEL UPOLOS D2 - Live (safe graphics)
  KERNEL /live/vmlinuz
  APPEND initrd=/live/initrd.img boot=live components nomodeset username=user hostname=upolos-d2
ISOCFG
echo "Verified complete Debian bootloader templates and UPOLOS ISOLINUX configuration."


lb chroot
lb binary

# Fail the build if the generated ISO does not contain its BIOS boot config,
# Syslinux modules, and live kernel/initrd payload.
test -s binary/isolinux/isolinux.cfg
for required in ldlinux.c32 libcom32.c32 libutil.c32 vesamenu.c32; do
  test -s "binary/isolinux/$required" || { echo "ISO missing boot module: $required"; exit 1; }
done
test -s binary/live/vmlinuz
test -s binary/live/initrd.img
ISO="$(find . -maxdepth 1 -type f -name '*.iso' -print -quit)"
test -n "$ISO"
xorriso -indev "$ISO" -ls /isolinux | grep -Fq isolinux.cfg
echo "ISO boot files verified: $ISO"

# Publish reproducibility metadata beside the image for every CI build.
sha256sum "$ISO" > SHA256SUMS
if [[ -s chroot/var/lib/dpkg/status ]]; then
  awk '/^Package: / { package=$2 } /^Version: / { printf "%s\\t%s\\n", package, $2 }' chroot/var/lib/dpkg/status | sort > PACKAGE-MANIFEST.txt
else
  echo "Package database not found in chroot" >&2
  exit 1
fi
{
  echo "Project: UPOLOS D2"
  echo "Base: Debian 13 (Trixie)"
  echo "Architecture: amd64"
  echo "Source revision: $(git rev-parse HEAD 2>/dev/null || echo unknown)"
  echo "Build time (UTC): $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  echo "ISO: $(basename "$ISO")"
} > BUILD-INFO.txt
test -s SHA256SUMS
test -s PACKAGE-MANIFEST.txt
test -s BUILD-INFO.txt
EOF
# The tracked .github/workflows/build-iso.yml is the single source of truth.
chmod +x auto/config scripts/build-iso.sh config/includes.chroot/usr/local/bin/upolos-profile config/includes.chroot/usr/local/sbin/upolos-lock-profile
echo "Generated upolos-d2 source tree. Review README before building."
