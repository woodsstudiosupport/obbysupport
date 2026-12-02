import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
Rectangle {
    id: root
    radius: 24; color: "#f0202430"
    signal chosen(string name)
    signal dismissed()
    property var apps: ["Files","Store","Preferences","Clock","Contacts","Gadgets","Maps","Wellbeing","Keys","Screenshots","Terminal","Browser"]
    function iconFor(name) {
        if (["Store","Terminal","Browser"].indexOf(name) >= 0) return ""
        return "file:///usr/share/obsidian/icons/com.woodsstudio.clover." + (name === "Screenshots" ? "dashboard.screenshot" : name.toLowerCase()) + ".png"
    }
    onVisibleChanged: if (visible) { search.clear(); search.forceActiveFocus() }
    ColumnLayout {
        anchors.fill: parent; anchors.margins: 20; spacing: 12
        RowLayout {
            Label { text: "Applications"; color: "white"; font.pixelSize: 26; Layout.fillWidth: true }
            Button { text: "Close"; onClicked: root.dismissed() }
        }
        TextField { id: search; Layout.fillWidth: true; placeholderText: "Search applications" }
        GridView {
            id: tiles
            Layout.fillWidth: true; Layout.fillHeight: true; clip: true
            cellWidth: width / Math.max(1, Math.floor(width / 120))
            cellHeight: 112
            model: root.apps.filter(a => a.toLowerCase().indexOf(search.text.toLowerCase()) >= 0)
            delegate: Button {
                required property string modelData
                width: tiles.cellWidth - 8; height: tiles.cellHeight - 8
                text: modelData; icon.source: root.iconFor(modelData); icon.color: "transparent"
                icon.width: 48; icon.height: 48
                display: AbstractButton.TextUnderIcon
                onClicked: root.chosen(modelData)
            }
            ScrollBar.vertical: ScrollBar {}
        }
        Label { visible: tiles.count === 0; text: "No matching applications"; color: "white" }
    }
}
