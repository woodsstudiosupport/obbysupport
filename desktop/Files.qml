import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt.labs.folderlistmodel
import QtCore

ApplicationWindow {
    id: files
    width: 850; height: 560
    title: "Obsidian Files"
    color: "#171a23"
    property url home: StandardPaths.writableLocation(StandardPaths.HomeLocation)
    FolderListModel {
        id: folders
        folder: files.home
        showDirsFirst: true
        showDotAndDotDot: false
    }
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        RowLayout {
            Button { text: "Home"; onClicked: folders.folder = files.home }
            Button { text: "Up"; enabled: folders.parentFolder.toString() !== ""; onClicked: folders.folder = folders.parentFolder }
            Label { Layout.fillWidth: true; text: folders.folder.toString(); color: "#eeeeee"; elide: Text.ElideMiddle }
        }
        ListView {
            Layout.fillWidth: true; Layout.fillHeight: true
            clip: true
            model: folders
            delegate: ItemDelegate {
                required property string fileName
                required property url fileUrl
                required property bool fileIsDir
                width: ListView.view.width
                text: (fileIsDir ? "Folder   " : "File       ") + fileName
                onClicked: {
                    if (fileIsDir) folders.folder = fileUrl
                    else selected.text = fileUrl.toString()
                }
            }
            ScrollBar.vertical: ScrollBar {}
        }
        Label { id: selected; Layout.fillWidth: true; color: "#c4cbd9"; elide: Text.ElideMiddle; text: "Select a file to view its location." }
    }
}
