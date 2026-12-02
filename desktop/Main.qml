import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window
import QtCore

ApplicationWindow {
    id: shell
    visible: true
    width: 1280
    height: 800
    visibility: Window.FullScreen
    title: "Clover Splash Obsidian"
    color: "#101219"
    property string clock: Qt.formatDateTime(new Date(), "hh:mm")
    property string panel: ""
    property bool launcherOpen: false
    property bool controlsOpen: false
    ControlCentre {
        anchors { top: parent.top; right: parent.right; topMargin: 76; rightMargin: 16 }
        width: Math.min(420, shell.width - 32)
        height: Math.min(620, shell.height - 160)
        visible: shell.controlsOpen
        z: 21
        stats: shell.stats
        interfaces: shell.interfaces
        preferences: desktopPreferences
        notices: desktopNotices
        onDismissed: shell.controlsOpen = false
        onSettingsRequested: { shell.controlsOpen = false; shell.openNative("Preferences") }
        onMonitorRequested: { shell.controlsOpen = false; shell.panel = "Monitor" }
        onClearRequested: desktopNotices.clear()
    }
    function openNative(name) {
        launcherOpen = false
        panel = ""
        if (name === "Files") { nativeFiles.show(); nativeFiles.raise() }
        else if (name === "Store") { nativeStore.show(); nativeStore.raise() }
        else if (name === "Preferences") { nativePreferences.show(); nativePreferences.raise() }
        else if (["Clock","Contacts","Gadgets"].indexOf(name) >= 0) nativeSuite.openApp(name)
        else if (["Maps","Wellbeing","Keys","Screenshots"].indexOf(name) >= 0) nativeUtilities.openApp(name)
        else launchApp(name.toLowerCase())
    }
    Launcher {
        id: launcher
        anchors.centerIn: parent
        width: Math.min(720, shell.width - 32)
        height: Math.min(540, shell.height - 150)
        visible: shell.launcherOpen
        z: 20
        onChosen: name => shell.openNative(name)
        onDismissed: shell.launcherOpen = false
    }
    Settings { id: desktopPreferences; property bool compactDock: false; property bool onboardingComplete: false; property string filesColour: "default"; property bool deepDark: false }
    Files { id: nativeFiles; visible: false }
    Store { id: nativeStore; visible: false }
    AppSuite { id: nativeSuite; visible: false }
    Utilities { id: nativeUtilities; visible: false }
    Preferences { id: nativePreferences; visible: false; preferences: desktopPreferences }
    property var stats: ({})
    property var interfaces: []
    property string launchStatus: ""
    ListModel { id: desktopNotices }
    function notify(message) {
        desktopNotices.insert(0, {message: message, stamp: Qt.formatDateTime(new Date(), "hh:mm")})
        if (desktopNotices.count > 50) desktopNotices.remove(50)
    }
    function launchApp(id) {
        launchStatus = systemBridge.launch(id) ? id + " launched" : "No supported " + id + " installed"
        notify(launchStatus)
    }
    function fraction(total, available) {
        return total > 0 && available >= 0 ? Math.max(0, Math.min(1, (total - available) / total)) : 0
    }
    function refresh() { stats = systemBridge.snapshot(); interfaces = systemBridge.networks() }
    Component.onCompleted: { refresh(); if (!desktopPreferences.onboardingComplete) welcome.open() }
    Timer { interval: 3000; running: true; repeat: true; onTriggered: shell.refresh() }
    function gib(value) { return value === undefined || value < 0 ? "Unavailable" : (value / 1073741824).toFixed(1) + " GiB" }
    Timer { interval: 1000; running: true; repeat: true; onTriggered: shell.clock = Qt.formatDateTime(new Date(), "hh:mm") }
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0; color: "#141923" }
            GradientStop { position: 0.55; color: desktopPreferences.deepDark ? "#101010" : "#252c42" }
            GradientStop { position: 1; color: "#101119" }
        }
    }
    Rectangle {
        anchors { top: parent.top; left: parent.left; right: parent.right; margins: 16 }
        height: 48; radius: 16; color: "#dd171a23"
        RowLayout {
            anchors.fill: parent; anchors.margins: 12
            Image { source: "file:///usr/share/obsidian/icons/com.woodsstudio.clover.splash.png"; Layout.preferredWidth: 28; Layout.preferredHeight: 28; fillMode: Image.PreserveAspectFit }
            Label { text: "OBSIDIAN"; color: "white"; font.bold: true; font.letterSpacing: 3 }
            Item { Layout.fillWidth: true }
            Label { text: shell.clock; color: "white" }
            Button { text: "Notifications (" + desktopNotices.count + ")"; onClicked: shell.panel = shell.panel === "Notifications" ? "" : "Notifications" }
            Button { text: "Control Centre"; onClicked: { shell.controlsOpen = !shell.controlsOpen; shell.panel = ""; shell.launcherOpen = false } }
        }
    }
    Column {
        anchors.centerIn: parent; spacing: 12
        Label { anchors.horizontalCenter: parent.horizontalCenter; text: "Clover Splash"; color: "#f3f4fa"; font.pixelSize: 48; font.weight: Font.Light }
        Label { anchors.horizontalCenter: parent.horizontalCenter; text: "O B S I D I A N"; color: "#c2c9db"; font.pixelSize: 20 }
        Label { anchors.horizontalCenter: parent.horizontalCenter; text: "Developer Preview 0.9.0 · E3 Shell"; color: "#a6aec1" }
    }
    Rectangle {
        visible: shell.panel !== ""
        anchors { right: parent.right; top: parent.top; margins: 24; topMargin: 80 }
        width: Math.min(380, parent.width - 48); height: Math.min(420, parent.height - 180); radius: 22; color: "#f0202430"
        ColumnLayout {
            anchors.fill: parent; anchors.margins: 24
            Label { text: shell.panel; color: "white"; font.pixelSize: 26 }
            Label {
                visible: shell.panel !== "Notifications" && shell.panel !== "Monitor" && shell.panel !== "Hardware" && shell.panel !== "Services"
                Layout.fillWidth: true; wrapMode: Text.WordWrap; color: "#c4cbd9"
                text: shell.panel === "System" || shell.panel === "Settings" ? "Host: " + (shell.stats.hostname || "Unavailable") + "\nKernel: " + (shell.stats.kernel || "Unavailable") + "\nMemory available: " + shell.gib(shell.stats.MemAvailable) + " / " + shell.gib(shell.stats.MemTotal) + "\nRoot storage free: " + shell.gib(shell.stats.diskAvailable) + " / " + shell.gib(shell.stats.diskTotal) + "\nNetwork interfaces: " + shell.interfaces.map(function(n) { return n.name + (n.running ? " (running)" : " (inactive)") }).join(", ") : shell.panel === "Store" ? "Browse the live Clover Store catalogue." : shell.launchStatus
            }
            Button { visible: shell.panel === "Apps"; text: "Terminal"; onClicked: shell.launchApp("terminal") }
            Button { visible: shell.panel === "Apps"; text: "Browser"; onClicked: shell.launchApp("browser") }
            Button { visible: shell.panel === "Files"; text: "Open Obsidian Files"; onClicked: { nativeFiles.show(); nativeFiles.raise(); shell.panel = "" } }
            Button { visible: shell.panel === "Store"; text: "Open Clover Store"; onClicked: { nativeStore.show(); nativeStore.raise(); shell.panel = "" } }
            Switch { visible: shell.panel === "Settings"; text: "Compact dock"; checked: desktopPreferences.compactDock; onToggled: desktopPreferences.compactDock = checked }
            Button { visible: shell.panel === "System" || shell.panel === "Apps"; text: "System Monitor"; onClicked: shell.panel = "Monitor" }
            Button { visible: shell.panel === "System" || shell.panel === "Settings"; text: "Hardware"; onClicked: shell.panel = "Hardware" }
            Button { visible: shell.panel === "Settings" || shell.panel === "System"; text: "Desktop services"; onClicked: shell.panel = "Services" }
            Switch { visible: shell.panel === "Settings"; text: "Deep dark wallpaper"; checked: desktopPreferences.deepDark; onToggled: desktopPreferences.deepDark = checked }
            ComboBox {
                visible: shell.panel === "Settings"
                model: ["default","blue","orange","purple","red","yellow"]
                currentIndex: Math.max(0, model.indexOf(desktopPreferences.filesColour))
                onActivated: desktopPreferences.filesColour = currentText
            }
            ScrollView {
                visible: shell.panel === "Services"
                Layout.fillWidth: true; Layout.fillHeight: true
                Label {
                    width: parent.width; wrapMode: Text.Wrap; color: "#d1d6e0"; textFormat: Text.PlainText
                    text: "AUDIO DEVICES\n" + ((shell.stats.audioCards || []).map(a => a.name + ": " + a.id).join("\n") || "None detected") + "\n\nCONNECTIVITY\n" + (shell.interfaces.map(n => n.name + ": " + (n.running ? "Link active" : "Inactive") + "\n" + (n.addresses || []).join(", ") + "\nMTU: " + n.mtu).join("\n") || "None detected") + "\n\nKERNEL SLEEP MODES\n" + (shell.stats.sleepModes || "Unavailable")
                }
            }
            ScrollView {
                visible: shell.panel === "Hardware"
                Layout.fillWidth: true; Layout.fillHeight: true
                Label {
                    width: parent.width; wrapMode: Text.Wrap; color: "#d1d6e0"; textFormat: Text.PlainText
                    text: "BATTERIES\n" + ((shell.stats.batteries || []).map(b => b.name + ": " + (b.capacity < 0 ? "Unknown" : b.capacity + "%") + " " + b.status).join("\n") || "None detected") + "\n\nTHERMAL SENSORS\n" + ((shell.stats.temperatures || []).map(t => t.name + ": " + t.celsius.toFixed(1) + " °C").join("\n") || "None detected") + "\n\nDISPLAYS\n" + ((shell.stats.displays || []).map(d => d.name + ": " + d.width + " × " + d.height + " @ " + d.refresh.toFixed(1) + " Hz").join("\n") || "None detected") + "\n\nMOUNTED FILESYSTEMS\n" + ((shell.stats.volumes || []).map(v => v.path + ": " + shell.gib(v.available) + " free").join("\n") || "None detected")
                }
            }
            ColumnLayout {
                visible: shell.panel === "Monitor"
                Layout.fillWidth: true
                Label { text: "Memory used"; color: "white" }
                ProgressBar { Layout.fillWidth: true; value: shell.fraction(shell.stats.MemTotal, shell.stats.MemAvailable) }
                Label { text: shell.gib(shell.stats.MemAvailable) + " available"; color: "#c4cbd9" }
                Label { text: "Root filesystem used"; color: "white" }
                ProgressBar { Layout.fillWidth: true; value: shell.fraction(shell.stats.diskTotal, shell.stats.diskAvailable) }
                Label { text: shell.gib(shell.stats.diskAvailable) + " available"; color: "#c4cbd9" }
            }
            Label { visible: shell.panel === "Notifications" && desktopNotices.count === 0; text: "No notifications"; color: "#c4cbd9" }
            ListView {
                visible: shell.panel === "Notifications"
                Layout.fillWidth: true; Layout.fillHeight: true
                clip: true; model: desktopNotices
                delegate: ItemDelegate {
                    required property string message
                    required property string stamp
                    width: ListView.view.width
                    text: stamp + "  " + message
                }
                ScrollBar.vertical: ScrollBar {}
            }
            Button { visible: shell.panel === "Notifications" && desktopNotices.count > 0; text: "Clear all"; onClicked: desktopNotices.clear() }
            Item { visible: shell.panel !== "Notifications" && shell.panel !== "Hardware" && shell.panel !== "Services"; Layout.fillHeight: true }
            Button { text: "Close"; onClicked: shell.panel = "" }
        }
    }
    Rectangle {
        anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter; bottomMargin: 20 }
        width: Math.min(dock.implicitWidth + 32, parent.width - 32); height: desktopPreferences.compactDock ? 54 : 72; radius: 24; color: "#ee171a23"
        RowLayout {
            id: dock; anchors.centerIn: parent; spacing: 8
            Repeater {
                model: ["Apps", "Files", "Store", "Settings"]
                Button { required property string modelData; text: modelData
                    icon.source: modelData === "Files" ? "file:///usr/share/obsidian/icons/com.woodsstudio.clover.files" + (desktopPreferences.filesColour === "default" ? "" : "." + desktopPreferences.filesColour + "colour") + ".png" : modelData === "Settings" ? "file:///usr/share/obsidian/icons/com.woodsstudio.clover.desktopPreferences.png" : modelData === "Apps" ? "file:///usr/share/obsidian/icons/com.woodsstudio.clover.dashboard.dock.png" : ""
                    icon.width: 32; icon.height: 32
                    icon.color: "transparent"
                    onClicked: { if (modelData === "Apps") { shell.launcherOpen = !shell.launcherOpen; shell.panel = "" } else if (modelData === "Settings") { nativePreferences.show(); nativePreferences.raise(); shell.panel = "" } else shell.panel = shell.panel === modelData ? "" : modelData } }
            }
        }
    }
    Dialog {
        id: welcome
        anchors.centerIn: parent
        modal: true
        closePolicy: Popup.NoAutoClose
        title: "Welcome to Obsidian"
        width: Math.min(480, shell.width - 32)
        standardButtons: Dialog.Ok
        onAccepted: desktopPreferences.onboardingComplete = true
        ColumnLayout {
            width: parent.width
            Label { Layout.fillWidth: true; wrapMode: Text.WordWrap; text: "Clover Splash Obsidian 0.9.0 is a developer preview. Explore Files, Clover Store and system settings. Installation and security enforcement are not ready." }
            Switch { text: "Use compact dock"; checked: desktopPreferences.compactDock; onToggled: desktopPreferences.compactDock = checked }
        }
    }
    Shortcut { sequence: "Ctrl+Space"; onActivated: { shell.launcherOpen = !shell.launcherOpen; shell.panel = "" } }
    Shortcut { sequence: "Escape"; onActivated: { shell.panel = ""; shell.launcherOpen = false; shell.controlsOpen = false } }
}
