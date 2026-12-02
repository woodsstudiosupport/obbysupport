import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtCore

ApplicationWindow {
    id: suite
    width: 640; height: 520
    color: "#171a23"
    property string app: "Clock"
    title: "Obsidian " + app
    property date now: new Date()
    property double started: 0
    property double elapsed: 0
    property var stats: ({})
    property var contacts: []
    Settings { id: saved; property string contactsJson: "[]" }
    Component.onCompleted: { try { contacts = JSON.parse(saved.contactsJson) } catch(e) { contacts = [] } }
    function saveContacts(items) { contacts = items; saved.contactsJson = JSON.stringify(items) }
    function openApp(name) { app = name; stats = systemBridge.snapshot(); show(); raise() }
    Timer { interval: 200; repeat: true; running: suite.visible; onTriggered: suite.now = new Date() }
    Timer { interval: 3000; repeat: true; running: suite.visible && suite.app === "Gadgets"; onTriggered: suite.stats = systemBridge.snapshot() }
    ColumnLayout {
        anchors.fill: parent; anchors.margins: 20; spacing: 12
        RowLayout {
            Image { source: "file:///usr/share/obsidian/icons/com.woodsstudio.clover." + suite.app.toLowerCase() + ".png"; Layout.preferredWidth: 48; Layout.preferredHeight: 48; fillMode: Image.PreserveAspectFit }
            Label { text: suite.app; font.pixelSize: 28; color: "white" }
        }
        ColumnLayout {
            visible: suite.app === "Clock"; Layout.fillWidth: true
            Label { text: Qt.formatDateTime(suite.now, "hh:mm:ss"); font.pixelSize: 54; color: "white" }
            Label { text: Qt.formatDateTime(suite.now, "dddd, d MMMM yyyy"); color: "white" }
            Label { text: "Stopwatch: " + ((suite.elapsed + (suite.started ? Math.max(0, suite.now.getTime()-suite.started) : 0))/1000).toFixed(1) + " s"; color: "white" }
            RowLayout {
                Button { text: suite.started ? "Stop" : "Start"; onClicked: { if (suite.started) { suite.elapsed += Math.max(0, Date.now()-suite.started); suite.started = 0 } else suite.started = Date.now() } }
                Button { text: "Reset"; onClicked: { suite.elapsed = 0; suite.started = 0 } }
            }
        }
        ColumnLayout {
            visible: suite.app === "Contacts"; Layout.fillWidth: true; Layout.fillHeight: true
            TextField { id: person; placeholderText: "Name"; Layout.fillWidth: true }
            TextField { id: detail; placeholderText: "Phone or email"; Layout.fillWidth: true }
            Button { text: "Add contact"; enabled: person.text.trim().length > 0; onClicked: { suite.saveContacts(suite.contacts.concat([{name:person.text.trim(),detail:detail.text.trim()}])); person.clear(); detail.clear() } }
            ListView {
                Layout.fillWidth: true; Layout.fillHeight: true; clip: true; model: suite.contacts
                delegate: RowLayout {
                    required property var modelData
                    required property int index
                    width: ListView.view.width
                    Label { Layout.fillWidth: true; textFormat: Text.PlainText; color: "white"; text: modelData.name + " — " + modelData.detail; elide: Text.ElideRight }
                    Button { text: "Remove"; onClicked: { var items = suite.contacts.slice(); items.splice(index,1); suite.saveContacts(items) } }
                }
            }
        }
        ColumnLayout {
            visible: suite.app === "Gadgets"; Layout.fillWidth: true
            Label { color: "white"; text: "Memory available: " + (suite.stats.MemAvailable >= 0 ? (suite.stats.MemAvailable/1073741824).toFixed(2)+" GiB" : "Unavailable") }
            ProgressBar { Layout.fillWidth: true; value: suite.stats.MemTotal > 0 && suite.stats.MemAvailable >= 0 ? Math.max(0,Math.min(1,1-suite.stats.MemAvailable/suite.stats.MemTotal)) : 0 }
            Label { color: "white"; text: "Storage free: " + (suite.stats.diskAvailable >= 0 ? (suite.stats.diskAvailable/1073741824).toFixed(2)+" GiB" : "Unavailable") }
            Label { color: "white"; text: (suite.stats.batteries || []).map(b => b.name + ": " + (b.capacity < 0 ? "Unknown" : b.capacity+"%")).join("\n") || "No battery detected" }
        }
        Item { Layout.fillHeight: true; visible: suite.app !== "Contacts" }
    }
}
