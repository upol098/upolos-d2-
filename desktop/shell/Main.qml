import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ApplicationWindow {
    id: root
    visible: true
    width: 1280
    height: 720
    minimumWidth: 960
    minimumHeight: 600
    visibility: Window.FullScreen
    title: "upolos-d2"
    color: "#080d18"

    Component.onCompleted: showFullScreen()

    property string edition: {
        const e = Qt.application.arguments.find(a => a.startsWith("--edition="))
        return e ? e.split("=")[1] : (Qt.platform.os === "linux" ? "nebula" : "nebula")
    }
    property bool launcherOpen: false
    property bool quickOpen: false

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#101d35" }
            GradientStop { position: 0.52; color: "#080d18" }
            GradientStop { position: 1.0; color: "#17102b" }
        }
    }
    Rectangle {
        width: parent.width * 0.48; height: width
        radius: width / 2
        x: parent.width * 0.52; y: -height * 0.55
        color: "#263f72"; opacity: 0.13
    }

    Rectangle {
        id: topbar
        anchors { top: parent.top; left: parent.left; right: parent.right; margins: 12 }
        height: 46; radius: 15
        color: "#c8172238"; border.color: "#334c6e"; border.width: 1
        RowLayout {
            anchors.fill: parent; anchors.leftMargin: 16; anchors.rightMargin: 16
            spacing: 14
            Label { text: "U"; color: "#8ec5ff"; font.pixelSize: 19; font.bold: true }
            Label { text: "UPOLOS  /  " + root.edition.toUpperCase(); color: "#dceaff"; font.bold: true; font.pixelSize: 11 }
            Item { Layout.fillWidth: true }
            Label { text: systemBridge.networkStatus; color: "#a9bdd8"; font.pixelSize: 11; elide: Text.ElideRight }
            ToolButton {
                text: "◉  Quick settings"; onClicked: root.quickOpen = !root.quickOpen
                palette.buttonText: "#e8f2ff"
            }
            Label {
                text: Qt.formatDateTime(new Date(), "ddd  hh:mm")
                color: "#ffffff"; font.pixelSize: 12; font.bold: true
                Timer { interval: 30000; running: true; repeat: true; onTriggered: parent.text = Qt.formatDateTime(new Date(), "ddd  hh:mm") }
            }
        }
    }

    Column {
        anchors.centerIn: parent
        spacing: 8
        Label { anchors.horizontalCenter: parent.horizontalCenter; text: "WELCOME TO"; color: "#8299b8"; font.pixelSize: 12; font.letterSpacing: 4 }
        Label { anchors.horizontalCenter: parent.horizontalCenter; text: "upolos-d2"; color: "#f0f6ff"; font.pixelSize: 48; font.bold: true }
        Label { anchors.horizontalCenter: parent.horizontalCenter; text: "A desktop built around your workflow."; color: "#9aacc6"; font.pixelSize: 14 }
    }

    Rectangle {
        id: dock
        anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter; bottomMargin: 20 }
        width: dockRow.implicitWidth + 30; height: 68; radius: 22
        color: "#d91a2942"; border.color: "#425a7c"; border.width: 1
        Row {
            id: dockRow; anchors.centerIn: parent; spacing: 8
            Repeater {
                model: [
                    { id: "browser", glyph: "◎", name: "Browser" },
                    { id: "files", glyph: "▣", name: "Files" },
                    { id: "terminal", glyph: ">_", name: "Terminal" },
                    { id: "settings", glyph: "⚙", name: "Settings" }
                ]
                delegate: ToolButton {
                    width: 52; height: 48
                    text: modelData.glyph
                    font.pixelSize: 22
                    palette.buttonText: "#dcecff"
                    ToolTip.visible: hovered; ToolTip.text: modelData.name
                    onClicked: systemBridge.launchApp(modelData.id)
                    background: Rectangle { radius: 14; color: parent.hovered ? "#34547a" : "#172940" }
                }
            }
            ToolButton {
                width: 52; height: 48; text: "⌘"; font.pixelSize: 22
                palette.buttonText: "#dcecff"
                background: Rectangle { radius: 14; color: root.launcherOpen ? "#426b9b" : "#172940" }
                onClicked: root.launcherOpen = !root.launcherOpen
            }
        }
    }

    Rectangle {
        visible: root.launcherOpen
        width: 420; height: 300; radius: 20
        anchors { bottom: dock.top; horizontalCenter: dock.horizontalCenter; bottomMargin: 12 }
        color: "#f0182942"; border.color: "#54749a"
        ColumnLayout {
            anchors.fill: parent; anchors.margins: 20; spacing: 12
            Label { text: "Applications"; color: "#f0f6ff"; font.pixelSize: 22; font.bold: true }
            Label { text: "Choose an installed application"; color: "#a9bdd8" }
            GridLayout {
                columns: 2; Layout.fillWidth: true
                Repeater {
                    model: [
                        { id: "browser", name: "UBrowser" },
                        { id: "files", name: "File manager" },
                        { id: "terminal", name: "Terminal" },
                        { id: "settings", name: "Settings" }
                    ]
                    delegate: Button {
                        text: modelData.name
                        onClicked: { systemBridge.launchApp(modelData.id); root.launcherOpen = false }
                    }
                }
            }
            Item { Layout.fillHeight: true }
        }
    }

    Rectangle {
        visible: root.quickOpen
        width: 320; height: 220; radius: 18
        anchors { top: topbar.bottom; right: topbar.right; topMargin: 8 }
        color: "#f0182942"; border.color: "#54749a"
        ColumnLayout {
            anchors.fill: parent; anchors.margins: 16
            Label { text: "Quick settings"; color: "#f0f6ff"; font.pixelSize: 19; font.bold: true }
            Label { text: systemBridge.networkStatus; color: "#a9bdd8"; wrapMode: Text.Wrap }
            Button { text: "Scan Wi-Fi networks"; onClicked: systemBridge.scanWifi() }
            Repeater {
                model: systemBridge.wifiNetworks
                delegate: Button {
                    Layout.fillWidth: true
                    text: modelData.ssid + "  •  " + modelData.signal + "%"
                    onClicked: wifiDialog.openFor(modelData.ssid, modelData.security)
                }
            }
            Label { text: systemBridge.message; color: "#9dc9ff"; wrapMode: Text.Wrap }
            Button { text: "Refresh status"; onClicked: systemBridge.refreshStatus() }
        }
    }

    Dialog {
        id: wifiDialog
        property string selectedSsid: ""
        title: "Connect to Wi-Fi"
        modal: true
        standardButtons: Dialog.Ok | Dialog.Cancel
        anchors.centerIn: parent
        function openFor(ssid, security) {
            selectedSsid = ssid
            passwordField.visible = security !== "" && security !== "--" && security !== "Open"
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
