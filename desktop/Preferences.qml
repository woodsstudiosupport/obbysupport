import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ApplicationWindow {
    id: win
    title: "Obsidian Preferences"
    width: 860; height: 620
    minimumWidth: 480; minimumHeight: 400
    color: "#141720"
    property var preferences
    property var stats: ({})
    property var interfaces: []
    property string category: "About"
    function refresh() { stats = systemBridge.snapshot(); interfaces = systemBridge.networks() }
    onVisibleChanged: if (visible) refresh()
    Timer { interval: 3000; running: win.visible; repeat: true; onTriggered: win.refresh() }
    RowLayout {
        anchors.fill: parent; anchors.margins: 16; spacing: 16
        Rectangle {
            Layout.preferredWidth: 190; Layout.fillHeight: true
            color: "#202532"; radius: 16
            ListView {
                anchors.fill: parent; anchors.margins: 8; clip: true
                model: ["About","System","Display","Appearance","Audio","Connectivity","Power","Privacy & Security","Updates"]
                delegate: ItemDelegate {
                    required property string modelData
                    width: ListView.view.width; text: modelData
                    highlighted: win.category === modelData
                    icon.source: ["About","System","Display"].indexOf(modelData) >= 0 ? "file:///usr/share/obsidian/icons/com.woodsstudio.clover.preferences." + modelData + "Icon.png" : ""
                    icon.color: "transparent"
                    onClicked: win.category = modelData
                }
            }
        }
        ScrollView {
            Layout.fillWidth: true; Layout.fillHeight: true
            contentWidth: availableWidth
            ColumnLayout {
                width: parent.width; spacing: 16
                Label { text: win.category; color: "white"; font.pixelSize: 30 }
                Label {
                    Layout.fillWidth: true; wrapMode: Text.Wrap; color: "#d0d6e4"; textFormat: Text.PlainText
                    text: {
                        var s = win.stats
                        switch(win.category) {
                        case "About": return "Clover Splash Obsidian 0.9.0\nDeveloper Preview · Experience 3\nWoods Studio\nKernel: " + (s.kernel || "Unavailable") + "\nArchitecture: " + (s.architecture || "Unavailable")
                        case "System": return "Host: " + (s.hostname || "Unavailable") + "\nMemory available: " + (s.MemAvailable >= 0 ? (s.MemAvailable / 1073741824).toFixed(2) + " GiB" : "Unavailable") + "\n" + (s.volumes || []).map(v => v.path + ": " + (v.available / 1073741824).toFixed(2) + " GiB free").join("\n")
                        case "Display": return ((s.displays || []).map(d => d.name + ": " + d.width + " × " + d.height + " @ " + d.refresh.toFixed(1) + " Hz").join("\n") || "No displays detected") + "\nDisplay mode changes are not yet supported."
                        case "Audio": return ((s.audioCards || []).map(a => a.name + ": " + a.id).join("\n") || "No sound cards detected") + "\nVolume control is not yet supported."
                        case "Connectivity": return (win.interfaces.map(n => n.name + ": " + (n.running ? "Active link" : "Inactive") + "\n" + (n.addresses || []).join(", ")).join("\n") || "No interfaces detected") + "\nNetwork configuration is not yet supported."
                        case "Power": return ((s.batteries || []).map(b => b.name + ": " + (b.capacity < 0 ? "Unknown" : b.capacity + "%") + " " + b.status).join("\n") || "No battery detected") + "\nKernel sleep modes: " + (s.sleepModes || "Unavailable") + "\nPower actions are not yet supported."
                        case "Privacy & Security": return "Clover Protect is under development. Signed update verification exists as a separate tool; enforcement is not active."
                        case "Updates": return "Developer Preview 0.9.0\nAutomatic updates and rollback are not yet available."
                        default: return "Customise your Obsidian desktop."
                        }
                    }
                }
                Switch { visible: win.category === "Appearance"; text: "Compact dock"; checked: win.preferences ? win.preferences.compactDock : false; onToggled: if (win.preferences) win.preferences.compactDock = checked }
                Switch { visible: win.category === "Appearance"; text: "Deep dark wallpaper"; checked: win.preferences ? win.preferences.deepDark : false; onToggled: if (win.preferences) win.preferences.deepDark = checked }
                Label { visible: win.category === "Appearance"; text: "Files icon colour"; color: "white" }
                ComboBox {
                    visible: win.category === "Appearance"
                    model: ["default","blue","orange","purple","red","yellow"]
                    currentIndex: win.preferences ? Math.max(0, model.indexOf(win.preferences.filesColour)) : 0
                    onActivated: if (win.preferences) win.preferences.filesColour = currentText
                }
                Image {
                    visible: win.category === "Appearance"
                    Layout.preferredWidth: 96; Layout.preferredHeight: 96
                    fillMode: Image.PreserveAspectFit
                    source: "file:///usr/share/obsidian/icons/com.woodsstudio.clover.files" + (!win.preferences || win.preferences.filesColour === "default" ? "" : "." + win.preferences.filesColour + "colour") + ".png"
                }
            }
        }
    }
}
