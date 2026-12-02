import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window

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
    Timer { interval: 1000; running: true; repeat: true; onTriggered: shell.clock = Qt.formatDateTime(new Date(), "hh:mm") }
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0; color: "#141923" }
            GradientStop { position: 0.55; color: "#252c42" }
            GradientStop { position: 1; color: "#101119" }
        }
    }
    Rectangle {
        anchors { top: parent.top; left: parent.left; right: parent.right; margins: 16 }
        height: 48; radius: 16; color: "#dd171a23"
        RowLayout {
            anchors.fill: parent; anchors.margins: 12
            Label { text: "OBSIDIAN"; color: "white"; font.bold: true; font.letterSpacing: 3 }
            Item { Layout.fillWidth: true }
            Label { text: shell.clock; color: "white" }
            Button { text: "System"; onClicked: shell.panel = shell.panel === "System" ? "" : "System" }
        }
    }
    Column {
        anchors.centerIn: parent; spacing: 12
        Label { anchors.horizontalCenter: parent.horizontalCenter; text: "Clover Splash"; color: "#f3f4fa"; font.pixelSize: 48; font.weight: Font.Light }
        Label { anchors.horizontalCenter: parent.horizontalCenter; text: "O B S I D I A N"; color: "#c2c9db"; font.pixelSize: 20 }
        Label { anchors.horizontalCenter: parent.horizontalCenter; text: "Developer Preview · E3 Shell"; color: "#a6aec1" }
    }
    Rectangle {
        visible: shell.panel !== ""
        anchors { right: parent.right; top: parent.top; margins: 24; topMargin: 80 }
        width: Math.min(380, parent.width - 48); height: 320; radius: 22; color: "#f0202430"
        ColumnLayout {
            anchors.fill: parent; anchors.margins: 24
            Label { text: shell.panel; color: "white"; font.pixelSize: 26 }
            Label {
                Layout.fillWidth: true; wrapMode: Text.WordWrap; color: "#c4cbd9"
                text: shell.panel === "System" ? "Obsidian 0.2.0 shell prototype. Hardware controls are not connected yet." : "This application is not integrated yet."
            }
            Item { Layout.fillHeight: true }
            Button { text: "Close"; onClicked: shell.panel = "" }
        }
    }
    Rectangle {
        anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter; bottomMargin: 20 }
        width: Math.min(dock.implicitWidth + 32, parent.width - 32); height: 72; radius: 24; color: "#ee171a23"
        RowLayout {
            id: dock; anchors.centerIn: parent; spacing: 8
            Repeater {
                model: ["Apps", "Files", "Store", "Settings"]
                Button { required property string modelData; text: modelData; onClicked: shell.panel = shell.panel === modelData ? "" : modelData }
            }
        }
    }
    Shortcut { sequence: "Escape"; onActivated: shell.panel = "" }
}
