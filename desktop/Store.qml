import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ApplicationWindow {
    id: store
    width: 900; height: 650
    title: "Clover Store E3 — Obsidian"
    color: "#171a23"
    property var catalogue: []
    property string status: "Refresh to load the Clover Store catalogue."
    property bool busy: false
    function refresh() {
        if (busy) return
        busy = true
        status = "Loading catalogue…"
        let request = new XMLHttpRequest()
        request.onreadystatechange = function() {
            if (request.readyState !== XMLHttpRequest.DONE) return
            busy = false
            if (request.status !== 200) {
                status = "Catalogue unavailable. HTTP " + request.status
                return
            }
            try {
                let data = JSON.parse(request.responseText)
                if (!Array.isArray(data)) throw new Error("Invalid catalogue")
                catalogue = data.filter(function(a) { return a && typeof a.name === "string" })
                status = catalogue.length + " applications · compatibility not verified"
            } catch (e) { status = "Unable to read catalogue." }
        }
        request.open("GET", "https://raw.githubusercontent.com/woodsstudiosupport/cloverstoresupports/main/registry.json")
        request.send()
    }
    onVisibleChanged: if (visible && catalogue.length === 0) refresh()
    ColumnLayout {
        anchors.fill: parent; anchors.margins: 24
        RowLayout {
            Label { text: "Clover Store"; font.pixelSize: 30; color: "white"; Layout.fillWidth: true }
            Button { text: "Refresh"; enabled: !store.busy; onClicked: store.refresh() }
        }
        TextField { id: search; placeholderText: "Search applications"; Layout.fillWidth: true }
        Label { text: store.status; color: "#c4cbd9"; Layout.fillWidth: true; wrapMode: Text.WordWrap }
        ListView {
            Layout.fillWidth: true; Layout.fillHeight: true; clip: true; spacing: 8
            model: store.catalogue.filter(function(a) { return (a.name + " " + (a.developer || "")).toLowerCase().includes(search.text.toLowerCase()) })
            delegate: Rectangle {
                required property var modelData
                width: ListView.view.width; height: details.implicitHeight + 24; radius: 12; color: "#252a38"
                ColumnLayout {
                    id: details; anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top; anchors.margins: 12
                    Label { text: modelData.name; textFormat: Text.PlainText; color: "white"; font.pixelSize: 19 }
                    Label { text: (modelData.developer || "Unknown developer") + " · " + (modelData.version || "Unknown version"); textFormat: Text.PlainText; color: "#b8c5df" }
                    Label { Layout.fillWidth: true; text: modelData.description || ""; textFormat: Text.PlainText; wrapMode: Text.WordWrap; color: "#d1d6e0" }
                    Label { text: modelData.downloads && modelData.downloads.linux ? "Linux download listed · not verified for Obsidian" : "No Linux download listed"; color: "#b8c5df" }
                }
            }
            ScrollBar.vertical: ScrollBar {}
        }
        Label { text: "Catalogue preview only. Installation is disabled until package verification is implemented."; color: "#c4cbd9"; Layout.fillWidth: true; wrapMode: Text.WordWrap }
    }
}
