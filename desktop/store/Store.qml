import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
ApplicationWindow {
 id: root
 visible: true
 width: 1020; height: 700; minimumWidth: 760; minimumHeight: 540
 title: "UStore · upolos-d2"; color: "#080d18"
 property int page: 0
 Rectangle { anchors.fill: parent; gradient: Gradient {
  GradientStop { position: 0; color: "#101d35" }
  GradientStop { position: 0.55; color: "#080d18" }
  GradientStop { position: 1; color: "#17102b" }
 }}
 ColumnLayout { anchors.fill: parent; anchors.margins: 24; spacing: 16
  RowLayout { Layout.fillWidth: true
   ColumnLayout { spacing: 2
    Label { text: "UStore"; color: "#f0f6ff"; font.pixelSize: 32; font.bold: true }
    Label { text: "APPLICATION CENTER  /  UPOLOS-D2"; color: "#79bfe9"; font.pixelSize: 10; font.letterSpacing: 2 }
   }
   Item { Layout.fillWidth: true }
   Label { text: "UPOL"; color: "#a9bdd8"; font.bold: true }
  }
  RowLayout { Layout.fillWidth: true; spacing: 8
   Repeater { model: ["Desktop apps","Android","Windows"]
    delegate: Button { text: modelData; checkable: true; checked: root.page===index; onClicked: root.page=index
     palette.buttonText: checked ? "#ffffff" : "#a9bdd8"
     background: Rectangle { radius: 11; color: parent.checked ? "#285b87" : "#182940"; border.color: "#385778" }
    }
   }
  }
  Rectangle { Layout.fillWidth: true; Layout.fillHeight: true; radius: 18; color: "#c8172238"; border.color: "#344e70"
   StackLayout { anchors.fill: parent; anchors.margins: 16; currentIndex: root.page
    ScrollView { clip: true
     ColumnLayout { width: parent.width; spacing: 9
      Label { text: "Essential desktop applications"; color: "#eaf4ff"; font.pixelSize: 21; font.bold: true }
      Label { text: "Install optional apps from configured Debian repositories. Administrator approval is required."; color: "#9db2ce"; wrapMode: Text.Wrap }
      Repeater { model: storeBridge.nativeApps()
       delegate: Rectangle { Layout.fillWidth: true; height: 78; radius: 12; color: "#172940"; border.color: "#304b6b"
        RowLayout { anchors.fill: parent; anchors.margins: 11; spacing: 12
         Rectangle { width: 40; height: 40; radius: 11; color: "#24476a"
          Label { anchors.centerIn: parent; text: modelData.name.substring(0,1); color: "#a8d9ff"; font.bold: true; font.pixelSize: 19 }
         }
         ColumnLayout { Layout.fillWidth: true; spacing: 2
          Label { text: modelData.name; color: "#edf5ff"; font.bold: true }
          Label { text: modelData.description; color: "#9db2ce"; font.pixelSize: 11; wrapMode: Text.Wrap }
         }
         Label { text: modelData.installed ? "Installed" : "Available"; color: modelData.installed ? "#82d8b0" : "#9db2ce"; font.pixelSize: 11 }
         Button { text: modelData.installed ? "Open" : "Install"; onClicked: modelData.installed ? storeBridge.launch(modelData.id) : storeBridge.install(modelData.id) }
        }
       }
      }
     }
    }
    ScrollView { clip: true
     ColumnLayout { width: parent.width; spacing: 13
      Label { text: "Android apps"; color: "#eaf4ff"; font.pixelSize: 22; font.bold: true }
      Label { text: "UStore connects to the Android environment. It does not bundle APKs or pretend every app is available."; color: "#9db2ce"; wrapMode: Text.Wrap }
      Repeater { model: [
       {name:"Waydroid runtime",detail:"Android container. Requires compatible kernel Binder support and graphics drivers."},
       {name:"Installed Android apps",detail:"Apps installed in Waydroid are managed and launched from the Android environment."},
       {name:"Compatibility",detail:"Some apps need Google services, DRM, ARM translation or device features and may not work."}
      ]
       delegate: Rectangle { Layout.fillWidth: true; height: 90; radius: 12; color: "#172940"; border.color: "#304b6b"
        ColumnLayout { anchors.fill: parent; anchors.margins: 13
         Label { text: modelData.name; color: "#edf5ff"; font.bold: true }
         Label { text: modelData.detail; color: "#9db2ce"; wrapMode: Text.Wrap; Layout.fillWidth: true }
        }
       }
      }
      Button { text: "Open Android environment"; onClicked: storeBridge.openAndroid() }
     }
    }
    ScrollView { clip: true
     ColumnLayout { width: parent.width; spacing: 13
      Label { text: "Windows apps"; color: "#eaf4ff"; font.pixelSize: 22; font.bold: true }
      Label { text: "Launch compatible Windows installers through Wine. Not every app, driver, game, anti-cheat or DRM system is supported."; color: "#9db2ce"; wrapMode: Text.Wrap }
      Repeater { model: [
       {name:"Wine compatibility layer",detail:"Optional runtime for compatible Windows applications; it is not a copy of Windows."},
       {name:"Choose an installer",detail:"Select an existing .exe or .msi file on this PC and launch it with Wine."},
       {name:"Proton games",detail:"Proton is optional and normally managed through a supported game launcher."}
      ]
       delegate: Rectangle { Layout.fillWidth: true; height: 90; radius: 12; color: "#172940"; border.color: "#304b6b"
        ColumnLayout { anchors.fill: parent; anchors.margins: 13
         Label { text: modelData.name; color: "#edf5ff"; font.bold: true }
         Label { text: modelData.detail; color: "#9db2ce"; wrapMode: Text.Wrap; Layout.fillWidth: true }
        }
       }
      }
      Button { text: "Choose Windows installer"; onClicked: storeBridge.runWindowsInstaller() }
     }
    }
   }
  }
  Label { Layout.fillWidth: true; text: storeBridge.status(); color: "#8fc9f4"; wrapMode: Text.Wrap }
  Label { text: "UPOL  ·  EXPERIMENTAL BUILD"; color: "#607895"; font.pixelSize: 9; font.letterSpacing: 1.3 }
 }
}
