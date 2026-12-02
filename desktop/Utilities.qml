import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtCore
ApplicationWindow {
    id: tools
    width: 620; height: 500
    color: "#171a23"
    property string app: "Maps"
    title: "Clover " + app
    property var places: []
    Settings { id: saved; property string placesJson: "[]"; property int breakMinutes: 20 }
    property int remaining: 0
    property double deadline: 0
    Component.onCompleted: { try { places = JSON.parse(saved.placesJson) } catch(e) { places = [] } }
    function openApp(name) { app = name; show(); raise() }
    Timer {
        interval: 500; repeat: true; running: tools.deadline > 0
        onTriggered: {
            tools.remaining = Math.max(0, Math.ceil((tools.deadline-Date.now())/1000))
            if (tools.remaining === 0) { tools.deadline = 0; reminder.open() }
        }
    }
    Dialog { id: reminder; title: "Time for a break"; standardButtons: Dialog.Ok; anchors.centerIn: parent; Label { text: "Take a moment away from your screen." } }
    ColumnLayout {
        anchors.fill: parent; anchors.margins: 20
        RowLayout {
            Image { Layout.preferredWidth: 48; Layout.preferredHeight: 48; fillMode: Image.PreserveAspectFit; source: "file:///usr/share/obsidian/icons/com.woodsstudio.clover." + (tools.app === "Screenshots" ? "dashboard.screenshot" : tools.app.toLowerCase()) + ".png" }
            Label { text: tools.app; color: "white"; font.pixelSize: 28 }
        }
        ColumnLayout {
            visible: tools.app === "Maps"; Layout.fillWidth: true; Layout.fillHeight: true
            Label { text: "Saved places · Offline coordinates"; color: "white" }
            TextField { id: place; placeholderText: "Place name"; Layout.fillWidth: true }
            TextField { id: lat; placeholderText: "Latitude"; Layout.fillWidth: true; validator: DoubleValidator { bottom: -90; top: 90; locale: "C" } }
            TextField { id: lon; placeholderText: "Longitude"; Layout.fillWidth: true; validator: DoubleValidator { bottom: -180; top: 180; locale: "C" } }
            Button { text: "Save place"; enabled: place.text.trim() !== "" && lat.acceptableInput && lon.acceptableInput; onClicked: { tools.places = tools.places.concat([{name:place.text.trim(),lat:Number(lat.text),lon:Number(lon.text)}]); saved.placesJson = JSON.stringify(tools.places); place.clear(); lat.clear(); lon.clear() } }
            ListView {
                Layout.fillWidth: true; Layout.fillHeight: true; model: tools.places; clip: true
                delegate: RowLayout {
                    required property var modelData
                    required property int index
                    width: ListView.view.width
                    Label { Layout.fillWidth: true; color: "white"; textFormat: Text.PlainText; text: modelData.name + ": " + modelData.lat + ", " + modelData.lon }
                    Button { text: "Open map"; onClicked: Qt.openUrlExternally("https://www.openstreetmap.org/?mlat="+modelData.lat+"&mlon="+modelData.lon+"#map=15/"+modelData.lat+"/"+modelData.lon) }
                    Button { text: "Remove"; onClicked: { var p=tools.places.slice(); p.splice(index,1); tools.places=p; saved.placesJson=JSON.stringify(p) } }
                }
            }
        }
        ColumnLayout {
            visible: tools.app === "Wellbeing"; Layout.fillWidth: true
            Label { color: "white"; text: "Optional screen break reminder" }
            SpinBox { from: 1; to: 120; value: saved.breakMinutes; onValueModified: saved.breakMinutes = value }
            Label { color: "white"; text: Math.floor(tools.remaining/60)+":"+String(tools.remaining%60).padStart(2,"0") }
            Button { text: "Start reminder"; onClicked: { tools.remaining=saved.breakMinutes*60; tools.deadline=Date.now()+tools.remaining*1000 } }
            Button { text: "Cancel"; onClicked: { tools.deadline=0; tools.remaining=0 } }
        }
        Label { visible: tools.app === "Keys"; Layout.fillWidth: true; wrapMode: Text.Wrap; color: "white"; text: "Credential vault unavailable. An encrypted secret service and unlock mechanism must be integrated before passwords can be stored." }
        Label { visible: tools.app === "Screenshots"; Layout.fillWidth: true; wrapMode: Text.Wrap; color: "white"; text: "Screen capture unavailable until a compositor-authorised capture service is integrated. No unrestricted screen access is requested." }
        Item { Layout.fillHeight: true; visible: tools.app !== "Maps" }
    }
}
