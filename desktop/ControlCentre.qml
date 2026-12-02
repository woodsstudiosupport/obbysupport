import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
Rectangle {
    id: root
    radius: 22; color: "#f0202430"
    property var stats: ({})
    property var interfaces: []
    property var preferences
    property var notices
    signal dismissed()
    signal settingsRequested()
    signal monitorRequested()
    signal clearRequested()
    ScrollView {
        anchors.fill: parent; anchors.margins: 18
        contentWidth: availableWidth
        ColumnLayout {
            width: root.width - 36; spacing: 12
            RowLayout {
                Layout.fillWidth: true
                Label { text: "Control Centre"; font.pixelSize: 24; color: "white"; Layout.fillWidth: true }
                Button { text: "Close"; onClicked: root.dismissed() }
            }
            Label { text: "Connectivity"; color: "white"; font.bold: true }
            Label { Layout.fillWidth: true; wrapMode: Text.Wrap; color: "#c4cbd9"; textFormat: Text.PlainText; text: root.interfaces.map(n => n.name + ": " + (n.running ? "Link active" : "Inactive")).join("\n") || "No interfaces detected" }
            Label { text: "Battery"; color: "white"; font.bold: true }
            Repeater {
                model: root.stats.batteries || []
                delegate: ColumnLayout {
                    required property var modelData
                    Layout.fillWidth: true
                    Label { color: "white"; text: modelData.name + ": " + (modelData.capacity < 0 ? "Unknown" : modelData.capacity + "%") + " " + modelData.status }
                    ProgressBar { Layout.fillWidth: true; visible: modelData.capacity >= 0; value: Math.max(0,modelData.capacity)/100 }
                }
            }
            Label { visible: !(root.stats.batteries || []).length; text: "No battery detected"; color: "#c4cbd9" }
            Switch { text: "Compact dock"; checked: root.preferences ? root.preferences.compactDock : false; onToggled: if(root.preferences) root.preferences.compactDock = checked }
            Switch { text: "Deep dark appearance"; checked: root.preferences ? root.preferences.deepDark : false; onToggled: if(root.preferences) root.preferences.deepDark = checked }
            RowLayout {
                Button { text: "Preferences"; onClicked: root.settingsRequested() }
                Button { text: "System Monitor"; onClicked: root.monitorRequested() }
            }
            RowLayout {
                Label { text: "Notifications"; color: "white"; font.bold: true; Layout.fillWidth: true }
                Button { text: "Clear"; enabled: root.notices && root.notices.count > 0; onClicked: root.clearRequested() }
            }
            Label { visible: !root.notices || root.notices.count === 0; text: "No notifications"; color: "#c4cbd9" }
            Repeater {
                model: root.notices
                delegate: Label {
                    required property string message
                    required property string stamp
                    Layout.fillWidth: true; wrapMode: Text.Wrap; color: "#c4cbd9"; textFormat: Text.PlainText
                    text: stamp + "  " + message
                }
            }
        }
    }
}
