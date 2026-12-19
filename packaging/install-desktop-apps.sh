#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
install -d /usr/lib/upolos-d2/store /usr/bin /usr/share/applications
install -m 0644 "$ROOT/desktop/store/store.py" /usr/lib/upolos-d2/store/store.py
install -m 0644 "$ROOT/desktop/store/Store.qml" /usr/lib/upolos-d2/store/Store.qml
install -m 0755 "$ROOT/desktop/store/upolos-store" /usr/bin/upolos-store
install -m 0644 "$ROOT/desktop/store/upolos-store.desktop" /usr/share/applications/upolos-store.desktop
echo "UStore installed. Launch it from the application menu or run upolos-store."
