import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ApplicationWindow {
    id: root
    visible: true
    width: 1366
    height: 768
    minimumWidth: 1024
    minimumHeight: 640
    visibility: Window.FullScreen
    title: "UPOLOS D2"
    color: "#080d18"
    property string edition: {
        const a = Qt.application.arguments.find(v => v.startsWith("--edition="))
        return a ? a.split("=")[1] : "nebula"
    }
    property bool launcherOpen: false
    property bool quickOpen: false
    property bool settingsOpen: false
    property string activePage: "Overview"
    property color accent: edition === "pulse" ? "#53e4e8" :
                           edition === "nova" ? "#a78bfa" :
                           edition === "stealth" ? "#9aa8bd" : "#72b8ff"

    Shortcut { sequence: "Meta+L"; onActivated: systemBridge.lockScreen() }
    Shortcut { sequence: "Escape"; onActivated: { root.launcherOpen = false; root.quickOpen = false; root.settingsOpen = false } }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0; color: root.edition === "nova" ? "#15152f" : "#071321" }
            GradientStop { position: 0.52; color: "#09101e" }
            GradientStop { position: 1; color: "#17102a" }
        }
    }
    Repeater {
        model: 42
        delegate: Rectangle {
            property real px: (index * 173 + 31) % Math.max(1, root.width)
            property real py: (index * 97 + 17) % Math.max(1, root.height)
            x: px; y: py; width: index % 5 === 0 ? 3 : 2; height: width
            radius: width / 2; color: "#a9cfff"; opacity: 0.12 + (index % 4) * 0.04
        }
    }
    Rectangle {
        width: Math.min(parent.width * 0.55, 760); height: width
        radius: width / 2; x: parent.width * 0.56; y: -height * 0.55
        color: root.accent; opacity: 0.075
        Behavior on opacity { NumberAnimation { duration: 600 } }
    }
    Rectangle {
        width: Math.min(parent.width * 0.42, 580); height: width
        radius: width / 2; x: -width * 0.25; y: parent.height * 0.58
        color: "#8758d8"; opacity: 0.07
    }

    // Top system panel
    Rectangle {
        id: panel
        anchors { top: parent.top; left: parent.left; right: parent.right; margins: 16 }
        height: 54; radius: 18
        color: "#c9142033"; border.color: "#354963"; border.width: 1
        RowLayout {
            anchors.fill: parent; anchors.leftMargin: 18; anchors.rightMargin: 18; spacing: 16
            Label { text: "◈"; color: root.accent; font.pixelSize: 23; font.bold: true }
            Label { text: "UPOLOS"; color: "#f0f6ff"; font.pixelSize: 13; font.bold: true; font.letterSpacing: 2 }
            Rectangle { width: 1; height: 23; color: "#43546c" }
            Label { text: root.edition.toUpperCase(); color: root.accent; font.pixelSize: 10; font.bold: true; font.letterSpacing: 1.5 }
            Item { Layout.fillWidth: true }
            Label { text: systemBridge.networkStatus; color: "#b7c7dc"; font.pixelSize: 11; elide: Text.ElideRight; Layout.maximumWidth: 220 }
            ToolButton {
                text: "⌁"; font.pixelSize: 20; palette.buttonText: "#eaf3ff"
                ToolTip.visible: hovered; ToolTip.text: "Quick settings"
                onClicked: { root.quickOpen = !root.quickOpen; root.settingsOpen = false }
            }
            ToolButton {
                text: "⚙"; font.pixelSize: 18; palette.buttonText: "#eaf3ff"
                ToolTip.visible: hovered; ToolTip.text: "Settings"
                onClicked: { root.settingsOpen = !root.settingsOpen; root.quickOpen = false }
            }
            Label {
                text: Qt.formatDateTime(new Date(), "ddd, dd MMM  •  hh:mm")
                color: "#f4f7ff"; font.pixelSize: 12; font.bold: true
                Timer { interval: 15000; running: true; repeat: true; onTriggered: parent.text = Qt.formatDateTime(new Date(), "ddd, dd MMM  •  hh:mm") }
            }
            ToolButton {
                text: "⏻"; font.pixelSize: 18; palette.buttonText: "#ffb6bd"
                ToolTip.visible: hovered; ToolTip.text: "Lock screen"
                onClicked: systemBridge.lockScreen()
            }
        }
    }

    // Desktop greeting and live system cards
    ColumnLayout {
        anchors { left: parent.left; top: panel.bottom; right: parent.right; bottom: dock.top }
        anchors.margins: 42; spacing: 22
        Item { Layout.fillHeight: true }
        Label { text: "YOUR SPACE. YOUR FLOW."; color: root.accent; font.pixelSize: 11; font.letterSpacing: 4; font.bold: true }
        Label { text: "Welcome back."; color: "#f4f7ff"; font.pixelSize: Math.max(34, Math.min(58, root.width / 24)); font.bold: true }
        Label { text: "A calmer, more personal desktop."; color: "#a8b8ce"; font.pixelSize: 15 }
        GridLayout {
            Layout.fillWidth: true; columns: root.width < 1100 ? 2 : 3; columnSpacing: 14; rowSpacing: 14
            Rectangle {
                Layout.fillWidth: true; Layout.preferredHeight: 112; radius: 18
                color: "#b8172a43"; border.color: "#354963"
                Column { anchors.fill: parent; anchors.margins: 17; spacing: 7
                    Label { text: "PROCESSOR"; color: "#91a7c4"; font.pixelSize: 10; font.letterSpacing: 2 }
                    Label { text: systemBridge.cpuUsage + "%"; color: "#f1f6ff"; font.pixelSize: 27; font.bold: true }
                    Rectangle { width: parent.width; height: 4; radius: 2; color: "#293c55"
                        Rectangle { width: parent.width * systemBridge.cpuUsage / 100; height: parent.height; radius: 2; color: root.accent }
                    }
                }
            }
            Rectangle {
                Layout.fillWidth: true; Layout.preferredHeight: 112; radius: 18
                color: "#b8172a43"; border.color: "#354963"
                Column { anchors.fill: parent; anchors.margins: 17; spacing: 7
                    Label { text: "MEMORY"; color: "#91a7c4"; font.pixelSize: 10; font.letterSpacing: 2 }
                    Label { text: systemBridge.memoryUsage + "%"; color: "#f1f6ff"; font.pixelSize: 27; font.bold: true }
                    Rectangle { width: parent.width; height: 4; radius: 2; color: "#293c55"
                        Rectangle { width: parent.width * systemBridge.memoryUsage / 100; height: parent.height; radius: 2; color: "#a78bfa" }
                    }
                }
            }
            Rectangle {
                Layout.fillWidth: true; Layout.preferredHeight: 112; radius: 18
                color: "#b8172a43"; border.color: "#354963"
                Column { anchors.fill: parent; anchors.margins: 17; spacing: 7
                    Label { text: "EDITION"; color: "#91a7c4"; font.pixelSize: 10; font.letterSpacing: 2 }
                    Label { text: root.edition.toUpperCase(); color: root.accent; font.pixelSize: 24; font.bold: true }
                    Label { text: "Your selected workspace"; color: "#a8b8ce"; font.pixelSize: 11 }
                }
            }
        }
        Item { Layout.fillHeight: true }
    }

    // Bottom floating application dock
    Rectangle {
        id: dock
        anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter; bottomMargin: 22 }
        width: dockRow.implicitWidth + 34; height: 76; radius: 24
        color: "#dc14243a"; border.color: "#506783"; border.width: 1
        Row {
            id: dockRow; anchors.centerIn: parent; spacing: 9
            Repeater {
                model: [
                    { id: "browser", glyph: "◎", name: "Browser" },
                    { id: "files", glyph: "▣", name: "Files" },
                    { id: "terminal", glyph: ">_", name: "Terminal" },
                    { id: "settings", glyph: "⚙", name: "Settings" }
                ]
                delegate: ToolButton {
                    width: 56; height: 54; text: modelData.glyph; font.pixelSize: 23
                    palette.buttonText: "#e7f2ff"
                    ToolTip.visible: hovered; ToolTip.text: modelData.name
                    onClicked: systemBridge.launchApp(modelData.id)
                    background: Rectangle {
                        radius: 16; color: parent.hovered ? "#405c7e" : "#202f48"
                        Behavior on color { ColorAnimation { duration: 130 } }
                    }
                }
            }
            Rectangle { width: 1; height: 36; color: "#52647c"; anchors.verticalCenter: parent.verticalCenter }
            ToolButton {
                width: 56; height: 54; text: "▦"; font.pixelSize: 23
                palette.buttonText: root.accent
                ToolTip.visible: hovered; ToolTip.text: "Applications"
                onClicked: { root.launcherOpen = !root.launcherOpen; root.quickOpen = false; root.settingsOpen = false }
                background: Rectangle { radius: 16; color: root.launcherOpen ? "#405c7e" : "#202f48" }
            }
        }
    }

    // Application launcher
    Rectangle {
        id: launcher
        visible: root.launcherOpen
        width: Math.min(480, root.width - 40); height: 360; radius: 24
        anchors { bottom: dock.top; horizontalCenter: dock.horizontalCenter; bottomMargin: 14 }
        color: "#f0182942"; border.color: "#526d8d"; border.width: 1
        ColumnLayout {
            anchors.fill: parent; anchors.margins: 22; spacing: 14
            Label { text: "Applications"; color: "#f2f6ff"; font.pixelSize: 24; font.bold: true }
            Label { text: "Everything you need, in one place."; color: "#a8b8ce"; font.pixelSize: 12 }
            GridLayout {
                columns: 2; Layout.fillWidth: true; columnSpacing: 10; rowSpacing: 10
                Repeater {
                    model: [
                        { id: "browser", name: "Web Browser", icon: "◎" },
                        { id: "files", name: "File Manager", icon: "▣" },
                        { id: "terminal", name: "Terminal", icon: ">_" },
                        { id: "settings", name: "System Settings", icon: "⚙" },
                        { id: "media", name: "Media Player", icon: "♫" },
                        { id: "photos", name: "Photos", icon: "▧" }
                    ]
                    delegate: Button {
                        Layout.fillWidth: true; Layout.preferredHeight: 66
                        text: modelData.icon + "     " + modelData.name
                        onClicked: { systemBridge.launchApp(modelData.id); root.launcherOpen = false }
                    }
                }
            }
            Item { Layout.fillHeight: true }
            Label { text: "UPOL  •  UPOLOS D2"; color: "#7187a5"; font.pixelSize: 10; font.letterSpacing: 2 }
        }
    }

    // Quick settings flyout
    Rectangle {
        id: quick
        visible: root.quickOpen
        width: 360; height: 370; radius: 22
        anchors { top: panel.bottom; right: panel.right; topMargin: 12 }
        color: "#f0182942"; border.color: "#526d8d"
        ColumnLayout {
            anchors.fill: parent; anchors.margins: 20; spacing: 12
            Label { text: "Quick settings"; color: "#f2f6ff"; font.pixelSize: 21; font.bold: true }
            Label { text: systemBridge.networkStatus; color: "#b8c8dc"; wrapMode: Text.Wrap; Layout.fillWidth: true }
            RowLayout {
                Layout.fillWidth: true
                Button { text: systemBridge.bluetoothStatus; Layout.fillWidth: true; onClicked: systemBridge.toggleBluetooth() }
                Button { text: systemBridge.audioMuted ? "Unmute" : "Mute"; onClicked: systemBridge.toggleMute() }
            }
            Label { text: "Output volume  " + Math.round(systemBridge.volumeLevel * 100) + "%"; color: "#b8c8dc" }
            Slider { Layout.fillWidth: true; from: 0; to: 1; value: systemBridge.volumeLevel; onMoved: systemBridge.setVolume(value) }
            Button { text: "Scan Wi-Fi networks"; Layout.fillWidth: true; onClicked: systemBridge.scanWifi() }
            Repeater {
                model: systemBridge.wifiNetworks
                delegate: Button {
                    Layout.fillWidth: true; text: modelData.ssid + "  •  " + modelData.signal + "%"
                    onClicked: wifiDialog.openFor(modelData.ssid, modelData.security)
                }
            }
            Label { text: systemBridge.message; color: root.accent; wrapMode: Text.Wrap; Layout.fillWidth: true }
            Button { text: "Refresh system controls"; Layout.fillWidth: true; onClicked: { systemBridge.refreshStatus(); systemBridge.refreshBluetooth(); systemBridge.refreshAudio() } }
        }
    }

    // Settings center
    Rectangle {
        id: settings
        visible: root.settingsOpen
        width: Math.min(620, root.width - 36); height: Math.min(500, root.height - 130)
        anchors { top: panel.bottom; right: panel.right; topMargin: 12 }
        radius: 24; color: "#f0152238"; border.color: "#526d8d"
        ColumnLayout {
            anchors.fill: parent; anchors.margins: 22; spacing: 14
            RowLayout {
                Label { text: "Settings"; color: "#f2f6ff"; font.pixelSize: 25; font.bold: true }
                Item { Layout.fillWidth: true }
                ToolButton { text: "×"; onClicked: root.settingsOpen = false }
            }
            RowLayout {
                spacing: 8
                Repeater {
                    model: ["Overview", "Appearance", "Network", "About"]
                    delegate: Button {
                        text: modelData; highlighted: root.activePage === modelData
                        onClicked: root.activePage = modelData
                    }
                }
            }
            Rectangle { Layout.fillWidth: true; height: 1; color: "#40536d" }
            Label {
                Layout.fillWidth: true; wrapMode: Text.WordWrap
                color: "#d9e6f6"; font.pixelSize: 14
                text: root.activePage === "Overview" ? "Welcome to UPOLOS D2. This desktop is an experimental build." :
                      root.activePage === "Appearance" ? "Edition: " + root.edition.toUpperCase() + ". Your first-boot edition selection is locked." :
                      root.activePage === "Network" ? "Network status: " + systemBridge.networkStatus :
                      "UPOLOS D2 • Debian 13 base • Created by UPOL"
            }
            Item { Layout.fillHeight: true }
            Label { text: "Some advanced controls are still under development."; color: "#8498b4"; font.pixelSize: 11 }
        }
    }

    Dialog {
        id: wifiDialog
        property string selectedSsid: ""
        title: "Connect to Wi-Fi"; modal: true
        standardButtons: Dialog.Ok | Dialog.Cancel
        anchors.centerIn: parent
        function openFor(ssid, security) {
            selectedSsid = ssid
            passwordField.visible = security !== "" && security !== "--" && security !== "Open"
            passwordField.text = ""
            open()
        }
        contentItem: ColumnLayout {
            Label { text: "Network: " + wifiDialog.selectedSsid }
            TextField { id: passwordField; placeholderText: "Wi-Fi password"; echoMode: TextInput.Password; Layout.fillWidth: true }
        }
        onAccepted: systemBridge.connectWifi(selectedSsid, passwordField.visible ? passwordField.text : "")
    }

    Label {
        anchors { left: parent.left; bottom: parent.bottom; margins: 18 }
        text: "UPOL  •  EXPERIMENTAL DESKTOP BUILD"
        color: "#607895"; font.pixelSize: 9; font.letterSpacing: 1.4
    }
}
