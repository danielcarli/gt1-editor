// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// Stores the preset being edited into a user slot of the GT-1, in three steps:
// pick the slot, confirm (with the name being replaced and where the backup
// goes), then the result. Also restores a backup into the slot it came from.
// Preset patches (P01-P99) are not offered.
Popup {
    id: dlg
    modal: true
    anchors.centerIn: Overlay.overlay
    width: Math.min(540, (Overlay.overlay ? Overlay.overlay.width : 600) - 40)
    height: Math.min(640, (Overlay.overlay ? Overlay.overlay.height : 700) - 40)
    padding: 0
    closePolicy: pedal.busy ? Popup.NoAutoClose : Popup.CloseOnEscape | Popup.CloseOnPressOutside

    property int chosen: -1
    property string stage: "pick" // pick, confirm, working, done
    property string filter: ""
    property bool restoring: false
    property var backup: ({}) // pedal.inspectBackup() of the file being restored
    property url backupUrl
    readonly property var chosenSlot: chosen >= 0 ? pedal.userSlots[chosen] : null
    readonly property string newName: restoring ? (backup.name || "") : patch.name

    // Opens at the first step, or with a slot already chosen.
    function begin(slot, step) {
        search.text = ""
        filter = ""
        restoring = false
        chosen = slot === undefined ? -1 : slot
        stage = step || "pick"
        open()
    }
    // Confirms putting a backup file back into its slot.
    function beginRestore(url) {
        const info = pedal.inspectBackup(url)
        restoring = true
        backup = info
        backupUrl = url
        chosen = info.ok ? info.index : -1
        stage = info.ok ? "confirm" : "invalid"
        open()
    }
    Connections {
        target: pedal
        function onWritten(index, ok) { if (dlg.stage === "working") dlg.stage = "done" }
    }

    background: Rectangle { radius: 22; color: Pal.cream }

    component Button_: Rectangle {
        id: b
        property string label
        property bool primary: false
        property bool danger: false
        signal clicked()
        implicitWidth: t.implicitWidth + 32; implicitHeight: 40; radius: 20
        opacity: enabled ? 1 : 0.4
        color: primary ? (danger ? "#b8432f" : "#1d1c1a") : (h.hovered && enabled ? "#14000000" : "transparent")
        border.color: primary ? "transparent" : "#33000000"
        Text { id: t; anchors.centerIn: parent; text: b.label; color: b.primary ? Pal.cream : Pal.ink; font.family: Pal.ui; font.pixelSize: 14; font.weight: Font.DemiBold }
        HoverHandler { id: h; cursorShape: b.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor }
        TapHandler { enabled: b.enabled; onTapped: b.clicked() }
    }

    contentItem: ColumnLayout {
        spacing: 14
        anchors.fill: parent
        anchors.margins: 24

        Column {
            Layout.fillWidth: true
            spacing: 4
            Text { text: dlg.restoring ? qsTr("Restore a backup") : qsTr("Write to the GT-1"); color: Pal.ink; font.family: Pal.ui; font.weight: Font.Bold; font.pixelSize: 24; font.letterSpacing: -0.5 }
            Text {
                width: parent.width; wrapMode: Text.WordWrap
                text: dlg.stage === "pick" ? qsTr("Choose the user slot that will receive \"%1\".").arg(patch.name) : ""
                visible: text !== ""
                color: Pal.inkMuted; font.family: Pal.ui; font.pixelSize: 14
            }
        }

        // ── 1. Pick a slot ────────────────────────────
        Rectangle {
            visible: dlg.stage === "pick"
            Layout.fillWidth: true; implicitHeight: 38; radius: 19
            color: "#0d000000"; border.color: search.activeFocus ? "#1d1c1a" : "#26000000"
            TextInput {
                id: search
                anchors.fill: parent; anchors.leftMargin: 16; anchors.rightMargin: 16
                verticalAlignment: TextInput.AlignVCenter
                color: Pal.ink; font.family: Pal.ui; font.pixelSize: 14; clip: true
                onTextChanged: dlg.filter = text.trim().toLowerCase()
            }
            Text {
                anchors.fill: search; verticalAlignment: Text.AlignVCenter
                visible: search.text === ""
                text: qsTr("Filter by name or number"); color: Pal.inkMuted; font.family: Pal.ui; font.pixelSize: 14
            }
        }
        ListView {
            id: list
            visible: dlg.stage === "pick"
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 2
            boundsBehavior: Flickable.StopAtBounds
            ScrollBar.vertical: ScrollBar {}
            model: pedal.userSlots.filter(s => !dlg.filter || (s.label + " " + s.name).toLowerCase().indexOf(dlg.filter) >= 0)
            delegate: Rectangle {
                required property var modelData
                readonly property bool current: dlg.chosen === modelData.index
                width: list.width - 10; height: 36; radius: 10
                color: current ? "#1d1c1a" : (rowHover.hovered ? "#12000000" : "transparent")
                Text { x: 12; anchors.verticalCenter: parent.verticalCenter; text: modelData.label; color: parent.current ? Pal.cream : Pal.inkMuted; font.family: Pal.mono; font.pixelSize: 13 }
                Text { x: 60; anchors.verticalCenter: parent.verticalCenter; width: parent.width - 72; elide: Text.ElideRight; text: modelData.name; color: parent.current ? Pal.cream : Pal.ink; font.family: Pal.label; font.weight: Font.DemiBold; font.pixelSize: 14; font.letterSpacing: 1 }
                HoverHandler { id: rowHover; cursorShape: Qt.PointingHandCursor }
                TapHandler { onTapped: dlg.chosen = modelData.index; onDoubleTapped: { dlg.chosen = modelData.index; dlg.stage = "confirm" } }
            }
        }

        // ── 2. Confirm ────────────────────────────────
        ColumnLayout {
            visible: dlg.stage === "confirm"
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 14
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: swap.implicitHeight + 32
                radius: 16; color: "#0d000000"
                GridLayout {
                    id: swap
                    x: 16; y: 16; width: parent.width - 32
                    columns: 2; columnSpacing: 14; rowSpacing: 8
                    Text { text: qsTr("Slot"); color: Pal.inkMuted; font.family: Pal.ui; font.pixelSize: 13 }
                    Text { text: dlg.chosenSlot ? dlg.chosenSlot.label : ""; color: Pal.ink; font.family: Pal.mono; font.pixelSize: 15; font.weight: Font.DemiBold }
                    Text { text: qsTr("Replaces"); color: Pal.inkMuted; font.family: Pal.ui; font.pixelSize: 13 }
                    Text { Layout.fillWidth: true; elide: Text.ElideRight; text: dlg.chosenSlot ? dlg.chosenSlot.name : ""; color: "#b8432f"; font.family: Pal.label; font.pixelSize: 17; font.weight: Font.DemiBold; font.letterSpacing: 1; font.strikeout: true }
                    Text { text: qsTr("With"); color: Pal.inkMuted; font.family: Pal.ui; font.pixelSize: 13 }
                    Text { Layout.fillWidth: true; elide: Text.ElideRight; text: dlg.newName + (dlg.restoring ? "  ·  " + (dlg.backup.file || "") : ""); color: Pal.ink; font.family: Pal.label; font.pixelSize: 17; font.weight: Font.DemiBold; font.letterSpacing: 1 }
                }
            }
            Repeater {
                model: [
                    qsTr("Before writing, the current contents of %1 are saved to a backup file you can open here later.").arg(dlg.chosenSlot ? dlg.chosenSlot.label : ""),
                    dlg.restoring ? qsTr("The backup is written back exactly as it was saved.") : qsTr("The GT-1 starts playing the new preset, and the edit you had on the pedal is replaced."),
                    qsTr("The GT-1 first receives the preset without storing it; what it accepts is then stored and checked byte by byte.")
                ]
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10
                    Rectangle { Layout.alignment: Qt.AlignTop; Layout.topMargin: 7; width: 6; height: 6; radius: 3; color: Pal.inkMuted }
                    Text { Layout.fillWidth: true; wrapMode: Text.WordWrap; text: modelData; color: Pal.ink; font.family: Pal.ui; font.pixelSize: 14; lineHeight: 1.15 }
                }
            }
            Text { Layout.fillWidth: true; wrapMode: Text.WrapAnywhere; text: qsTr("Backups: %1").arg(pedal.backupFolderShown); color: Pal.inkMuted; font.family: Pal.mono; font.pixelSize: 11 }
            Item { Layout.fillHeight: true }
        }

        // ── 3. Working / result ───────────────────────
        ColumnLayout {
            visible: dlg.stage === "working" || dlg.stage === "done" || dlg.stage === "invalid"
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 12
            Item { Layout.fillHeight: true }
            BusyIndicator { visible: pedal.busy && dlg.stage === "working"; running: visible; Layout.alignment: Qt.AlignHCenter }
            Rectangle {
                visible: !pedal.busy || dlg.stage === "invalid"
                Layout.alignment: Qt.AlignHCenter
                width: 56; height: 56; radius: 28
                readonly property bool bad: pedal.failed || dlg.stage === "invalid"
                color: bad ? "#b8432f" : Pal.green
                Text { anchors.centerIn: parent; text: parent.bad ? "!" : "✓"; color: Pal.cream; font.family: Pal.ui; font.pixelSize: 28; font.weight: Font.Bold }
            }
            Text { Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap; text: dlg.stage === "invalid" ? "" : pedal.status; visible: text !== ""; color: Pal.ink; font.family: Pal.ui; font.pixelSize: 16; font.weight: Font.DemiBold }
            Text {
                visible: dlg.stage === "invalid"
                Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap
                text: dlg.backup.error || ""
                color: Pal.ink; font.family: Pal.ui; font.pixelSize: 15
            }
            Column {
                visible: !pedal.busy && pedal.adjusted.length > 0 && dlg.stage === "done"
                Layout.fillWidth: true
                spacing: 4
                Text {
                    width: parent.width; wrapMode: Text.WordWrap
                    text: qsTr("The GT-1 did not take these values as sent and kept its own:")
                    color: Pal.ink; font.family: Pal.ui; font.pixelSize: 13
                }
                Text {
                    width: parent.width; wrapMode: Text.WordWrap; maximumLineCount: 6; elide: Text.ElideRight
                    text: pedal.adjusted.join(" · ")
                    color: Pal.inkMuted; font.family: Pal.mono; font.pixelSize: 11
                }
            }
            Text {
                visible: !pedal.busy && pedal.lastBackup !== "" && dlg.stage === "done"
                Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WrapAnywhere
                text: qsTr("Backup of the old patch:") + "\n" + pedal.lastBackup
                color: Pal.inkMuted; font.family: Pal.mono; font.pixelSize: 11
            }
            Item { Layout.fillHeight: true }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 8
            Item { Layout.fillWidth: true }
            Button_ {
                visible: dlg.stage === "pick" || dlg.stage === "confirm"
                label: dlg.stage === "confirm" && !dlg.restoring ? qsTr("Back") : qsTr("Cancel")
                onClicked: dlg.stage === "confirm" && !dlg.restoring ? dlg.stage = "pick" : dlg.close()
            }
            Button_ {
                visible: dlg.stage === "pick"
                primary: true
                enabled: dlg.chosen >= 0
                label: dlg.chosenSlot ? qsTr("Continue with %1").arg(dlg.chosenSlot.label) : qsTr("Choose a slot")
                onClicked: dlg.stage = "confirm"
            }
            Button_ {
                visible: dlg.stage === "confirm"
                primary: true; danger: true
                enabled: pedal.available && !pedal.busy
                label: dlg.chosenSlot ? qsTr("Replace %1").arg(dlg.chosenSlot.label) : ""
                onClicked: {
                    dlg.stage = "working"
                    if (dlg.restoring) pedal.restore(dlg.backupUrl)
                    else pedal.write(dlg.chosen)
                }
            }
            Button_ {
                // Undo: put back what the slot held before this write.
                visible: dlg.stage === "done" && !pedal.busy && pedal.lastBackup !== "" && !dlg.restoring
                label: qsTr("Undo: restore %1").arg(dlg.chosenSlot ? dlg.chosenSlot.label : "")
                onClicked: dlg.beginRestore("file://" + pedal.lastBackup)
            }
            Button_ {
                visible: dlg.stage === "done" || dlg.stage === "invalid"
                primary: true
                label: qsTr("Close")
                onClicked: dlg.close()
            }
        }
    }
}
