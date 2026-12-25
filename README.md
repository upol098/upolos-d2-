# UPOLOS D2

**A lightweight Debian-based desktop operating system.**

UPOLOS D2 is being rebuilt on a clean foundation using two upstream projects:

- **Lumo OS** supplies the lightweight Wayland desktop foundation: labwc, Waybar, custom desktop tools, SDDM greeter, PipeWire, zram, and its build/test engineering.
- **Luma OS** supplies reference implementations and design patterns for Debian live-build configuration, hybrid ISO production, firmware selection, boot branding, and Calamares installer integration.

This repository intentionally starts with a clean project tree. The previous UPOLOS implementation is preserved in the Git branch
`backup/pre-fresh-rebuild-20261225`.

## Current engineering status

This is a fresh integration foundation, **not yet a finished installable ISO**. The upstream projects are pinned as Git submodules. The next work is to adapt the Lumo desktop identity and packages to UPOLOS, selectively integrate and validate Luma's installer/live-build pieces, and then enable ISO production only after the integrated configuration passes checks.

## Design targets

- Debian 13 (trixie), amd64
- Low-memory desktop suitable for 4 GB RAM systems
- labwc / Wayland desktop, with XWayland compatibility
- SDDM greeter and a real user login flow
- PipeWire audio, NetworkManager, Bluetooth, firmware, zram
- BIOS and UEFI boot support
- Calamares installer, after end-to-end validation
- UPOLOS branding and original assets

## Upstream sources

The exact upstream repositories and pinned commits are recorded in `.gitmodules` and the Git tree:

- [salom600/lumo-os](https://github.com/salom600/lumo-os) — GPL-3.0-or-later
- [ikarelin/luma-os](https://github.com/ikarelin/luma-os) — MIT (subject to the upstream project's notices and asset-specific terms)

Do not copy Luma raster concept assets into release media as final branding without checking its trademark and asset notes. Do not remove upstream copyright or license notices.

## Checkout

```bash
git clone --recurse-submodules https://github.com/upol098/upolos-d2-.git
cd upolos-d2-
```

If already cloned:

```bash
git submodule update --init --recursive
```

## Validation

Run the repository's source checks:

```bash
bash scripts/check-source.sh
```

ISO generation is deliberately not advertised as ready until the integrated UPOLOS build and QEMU boot/installer tests are in place.
