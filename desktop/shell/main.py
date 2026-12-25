#!/usr/bin/env python3
"""Upolos desktop shell entry point.

This is an experimental Qt 6/QML shell prototype, not a full desktop session manager.
"""
from __future__ import annotations

import os
import sys
from pathlib import Path

# Safe default for low-end GPUs and VirtualBox without 3D acceleration.
os.environ.setdefault("QT_QUICK_BACKEND", "software")

from PySide6.QtCore import QObject, Property, Signal, Slot, QProcess, QUrl, QTimer
from PySide6.QtGui import QGuiApplication
from PySide6.QtQml import QQmlApplicationEngine

try:
    import psutil
except ImportError:
    psutil = None


ROOT = Path(__file__).resolve().parents[2]


class SystemBridge(QObject):
    wifiNetworksChanged = Signal()
    statusChanged = Signal()
    messageChanged = Signal(str)

    def __init__(self) -> None:
        super().__init__()
        self._networks: list[dict[str, str]] = []
        self._status = "Network status unavailable"
        self._message = ""
        self._cpu = 0
        self._memory = 0
        self._bluetooth = "Bluetooth unavailable"
        self._volume = 0.0
        self._muted = False
        self.refreshStatus()
        self.refreshBluetooth()
        self.refreshAudio()
        self.updateMetrics()

    @Property(str, notify=statusChanged)
    def networkStatus(self) -> str:
        return self._status

    @Property(int, notify=statusChanged)
    def cpuUsage(self) -> int:
        return self._cpu

    @Property(int, notify=statusChanged)
    def memoryUsage(self) -> int:
        return self._memory

    @Property(str, notify=statusChanged)
    def bluetoothStatus(self) -> str:
        return self._bluetooth

    @Property(float, notify=statusChanged)
    def volumeLevel(self) -> float:
        return self._volume

    @Property(bool, notify=statusChanged)
    def audioMuted(self) -> bool:
        return self._muted

    @Property(str, notify=messageChanged)
    def message(self) -> str:
        return self._message

    @Property("QVariantList", notify=wifiNetworksChanged)
    def wifiNetworks(self) -> list[dict[str, str]]:
        return self._networks

    def _run(self, args: list[str], timeout_ms: int = 5000) -> tuple[int, str, str]:
        process = QProcess(self)
        process.start(args[0], args[1:])
        if not process.waitForStarted(1500):
            return 127, "", process.errorString()
        if not process.waitForFinished(timeout_ms):
            process.kill()
            process.waitForFinished(1000)
            return 124, "", "Command timed out"
        return (
            process.exitCode(),
            bytes(process.readAllStandardOutput()).decode(errors="replace").strip(),
            bytes(process.readAllStandardError()).decode(errors="replace").strip(),
        )

    @Slot()
    def updateMetrics(self) -> None:
        if psutil is not None:
            self._cpu = int(psutil.cpu_percent(interval=None))
            self._memory = int(psutil.virtual_memory().percent)
            self.statusChanged.emit()

    @Slot()
    def lockScreen(self) -> None:
        if not QProcess.startDetached("swaylock", ["--color", "101827", "--indicator", "--clock", "--timestr", "%H:%M", "--datestr", "%A, %d %B"]):
            self._message = "Screen locker could not start. Check swaylock installation."
            self.messageChanged.emit(self._message)

    @Slot()
    def refreshStatus(self) -> None:
        code, out, err = self._run(["nmcli", "-t", "-f", "STATE,CONNECTIVITY", "general"])
        self._status = out.replace(":", " • ") if code == 0 and out else (err or "NetworkManager unavailable")
        self.statusChanged.emit()

    @Slot()
    def refreshBluetooth(self) -> None:
        code, out, err = self._run(["bluetoothctl", "show"])
        if code == 0:
            powered = next((line.split(":", 1)[1].strip() for line in out.splitlines() if line.strip().startswith("Powered:")), "unknown")
            self._bluetooth = "Bluetooth on" if powered == "yes" else "Bluetooth off"
        else:
            self._bluetooth = err or "Bluetooth service unavailable"
        self.statusChanged.emit()

    @Slot()
    def toggleBluetooth(self) -> None:
        target = "off" if self._bluetooth == "Bluetooth on" else "on"
        code, out, err = self._run(["bluetoothctl", "power", target], 10000)
        self._message = out if code == 0 else (err or "Could not change Bluetooth power")
        self.refreshBluetooth()
        self.messageChanged.emit(self._message)

    @Slot()
    def refreshAudio(self) -> None:
        code, out, err = self._run(["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"])
        if code == 0:
            import re
            match = re.search(r"Volume:\s*([0-9.]+)", out)
            if match:
                self._volume = max(0.0, min(1.0, float(match.group(1))))
            self._muted = "[MUTED]" in out
        else:
            self._message = err or "Audio service unavailable"
            self.messageChanged.emit(self._message)
        self.statusChanged.emit()

    @Slot(float)
    def setVolume(self, level: float) -> None:
        level = max(0.0, min(1.0, float(level)))
        code, out, err = self._run(["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", f"{level:.2f}"])
        if code == 0:
            self._volume = level
        else:
            self._message = err or "Could not change volume"
            self.messageChanged.emit(self._message)
        self.statusChanged.emit()

    @Slot()
    def toggleMute(self) -> None:
        code, out, err = self._run(["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"])
        if code != 0:
            self._message = err or "Could not toggle mute"
            self.messageChanged.emit(self._message)
        self.refreshAudio()

    @Slot()
    def scanWifi(self) -> None:
        code, _, err = self._run(["nmcli", "radio", "wifi", "on"])
        if code != 0:
            self._message = err or "Could not enable Wi-Fi"
            self.messageChanged.emit(self._message)
            return
        code, out, err = self._run([
            "nmcli", "--terse", "--escape", "yes", "--fields", "SSID,SECURITY,SIGNAL,IN-USE",
            "device", "wifi", "list", "--rescan", "yes"
        ])
        if code != 0:
            self._message = err or "Wi-Fi scan failed"
            self.messageChanged.emit(self._message)
            return
        networks = []
        for line in out.splitlines():
            fields = line.split(":")
            if len(fields) >= 4:
                ssid = fields[0].replace(r"\:", ":").replace(r"\\", "\\")
                if ssid:
                    networks.append({
                        "ssid": ssid,
                        "security": fields[1] or "Open",
                        "signal": fields[2] or "0",
                        "active": fields[3] == "*",
                    })
        self._networks = networks
        self.wifiNetworksChanged.emit()
        self._message = f"Found {len(networks)} network(s)"
        self.messageChanged.emit(self._message)

    @Slot(str, str)
    def connectWifi(self, ssid: str, password: str) -> None:
        if not ssid.strip():
            self._message = "Choose a Wi-Fi network first"
        else:
            args = ["nmcli", "device", "wifi", "connect", ssid]
            if password:
                args += ["password", password]
            code, out, err = self._run(args, 30000)
            self._message = out if code == 0 else (err or "Wi-Fi connection failed")
            self.refreshStatus()
        self.messageChanged.emit(self._message)

    @Slot(str)
    def launchApp(self, app_id: str) -> None:
        allowed = {
            "browser": ["chromium", "--user-data-dir=" + str(Path.home() / ".config/upolos/ubrowser")],
            "files": ["thunar", str(Path.home())],
            "terminal": ["xfce4-terminal"],
            "settings": ["lxqt-config"],
            "media": ["mpv"],
            "photos": ["gthumb"],
        }
        command = allowed.get(app_id)
        if not command:
            self._message = "Application is not configured"
            self.messageChanged.emit(self._message)
            return
        if not QProcess.startDetached(command[0], command[1:]):
            self._message = f"Could not start {app_id}; check that it is installed"
            self.messageChanged.emit(self._message)


def main() -> int:
    app = QGuiApplication(sys.argv)
    app.setApplicationName("upolos-d2")
    app.setOrganizationName("Upol")
    engine = QQmlApplicationEngine()
    engine.warnings.connect(lambda warnings: [print(w.toString(), file=sys.stderr) for w in warnings])
    bridge = SystemBridge()
    engine.rootContext().setContextProperty("systemBridge", bridge)
    installed_qml = Path("/usr/lib/upolos-d2/shell/Main.qml")
    qml = installed_qml if installed_qml.is_file() else ROOT / "desktop" / "shell" / "Main.qml"
    metrics_timer = QTimer()
    metrics_timer.timeout.connect(bridge.updateMetrics)
    metrics_timer.start(2500)
    controls_timer = QTimer()
    controls_timer.timeout.connect(bridge.refreshBluetooth)
    controls_timer.timeout.connect(bridge.refreshAudio)
    controls_timer.start(20000)
    engine.load(QUrl.fromLocalFile(str(qml)))
    if not engine.rootObjects():
        return 1
    return app.exec()


if __name__ == "__main__":
    raise SystemExit(main())
