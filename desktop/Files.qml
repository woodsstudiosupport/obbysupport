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
    property url selection: ""
    property url clipboardFile: ""
    property string clipboardAction: ""
    property string action: ""
    property string status: ""
    function perform(kind, src, dest, name) {
        var error = systemBridge.fileAction(kind, src, dest, name)
        status = error || "Completed"
        if (!error) selection = ""
    }
    FolderListModel {
        onFolderChanged: files.selection = ""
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
        RowLayout {
            Button { text: "New folder"; onClicked: { files.action = "folder"; nameDialog.open() } }
            Button { text: "New file"; onClicked: { files.action = "file"; nameDialog.open() } }
            Button { text: "Rename"; enabled: files.selection.toString() !== ""; onClicked: { files.action = "rename"; nameDialog.open() } }
            Button { text: "Copy"; enabled: files.selection.toString() !== ""; onClicked: { files.clipboardFile = files.selection; files.clipboardAction = "copy" } }
            Button { text: "Move"; enabled: files.selection.toString() !== ""; onClicked: { files.clipboardFile = files.selection; files.clipboardAction = "move" } }
            Button { text: "Paste"; enabled: files.clipboardFile.toString() !== ""; onClicked: files.perform(files.clipboardAction, files.clipboardFile, folders.folder, "") }
            Button { text: "Delete"; enabled: files.selection.toString() !== ""; onClicked: deleteDialog.open() }
        }
        RowLayout {
            TextField { Layout.fillWidth: true; placeholderText: "Filter filenames"; onTextChanged: folders.nameFilters = text === "" ? ["*"] : ["*" + text + "*"] }
            ComboBox { model: ["Name","Size","Modified"]; onActivated: folders.sortField = currentIndex === 1 ? FolderListModel.Size : currentIndex === 2 ? FolderListModel.Time : FolderListModel.Name }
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
                    files.selection = fileUrl
                    selected.text = fileUrl.toString()
                }
                onDoubleClicked: {
                    if (fileIsDir) { folders.folder = fileUrl; files.selection = "" }
                }
            }
            ScrollBar.vertical: ScrollBar {}
        }
        Label { text: files.status; color: "#c4cbd9" }
        Label { id: selected; Layout.fillWidth: true; color: "#c4cbd9"; elide: Text.ElideMiddle; text: "Select a file to view its location." }
    }
    Dialog {
        id: nameDialog
        anchors.centerIn: parent; modal: true
        title: files.action === "rename" ? "Rename selection" : "Create " + files.action
        standardButtons: Dialog.Ok | Dialog.Cancel
        onOpened: nameInput.text = ""
        TextField { id: nameInput; placeholderText: "Name" }
        onAccepted: files.perform(files.action, files.action === "rename" ? files.selection : folders.folder, folders.folder, nameInput.text)
    }
    Dialog {
        id: deleteDialog
        anchors.centerIn: parent; modal: true
        title: "Permanently delete?"
        standardButtons: Dialog.Ok | Dialog.Cancel
        Label { text: "This cannot be undone. Only files and empty folders are supported."; wrapMode: Text.Wrap; width: 300 }
        onAccepted: files.perform("delete", files.selection, folders.folder, "")
    }
}
