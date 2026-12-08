// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQuick.Controls

// Saves the patch being edited into the owner's presets (the "My presets"
// area of the Presets tab), with a name and notes. When the patch came from
// one of them it can replace it or go in as a new one. Also edits the name and
// notes of a saved preset (editOnly), without touching its sound.
Popup {
    id: dlg
    signal saved(string id)

    property bool editOnly: false
    property string presetId: ""
    // The saved preset this patch came from, if it still exists.
    readonly property var existing: {
        userPresets.presets // re-read when the library changes
        return presetId !== "" && userPresets.contains(presetId) ? userPresets.find(presetId) : null
    }
    property bool asNew: false
    // Accepted once per opening. The dialog still takes clicks and Enter while
    // it fades out: without this, each one saved the patch again as a new preset.
    property bool accepted: false

    // From the editor: the patch being edited.
    function begin() {
        if (visible) return
        accepted = false
        editOnly = false
        presetId = patch.userPresetId
        asNew = existing === null
        nameInput.text = existing ? existing.title : patch.name.trim()
        notesInput.text = existing ? (existing.notes || "") : ""
        open()
    }
    // From the library: name and notes of a saved preset.
    function beginEdit(id) {
        if (visible) return
        accepted = false
        editOnly = true
        presetId = id
        asNew = false
        nameInput.text = existing ? existing.title : ""
        notesInput.text = existing ? (existing.notes || "") : ""
        open()
    }
    function accept() {
        if (accepted || !visible) return
        const name = nameInput.text.trim()
        if (name === "") return
        let id = ""
        if (editOnly) {
            if (userPresets.rename(presetId, name, notesInput.text)) id = presetId
        } else if (!asNew && existing) {
            if (userPresets.updateFromCurrent(presetId, name, notesInput.text)) id = presetId
        } else {
            id = userPresets.saveCurrent(name, notesInput.text)
        }
        if (id === "") return
        accepted = true
        close()
        saved(id)
    }

    modal: true
    focus: true
    anchors.centerIn: Overlay.overlay
    width: Math.min(480, (Overlay.overlay ? Overlay.overlay.width : 520) - 40)
    padding: 24
    closePolicy: Popup.CloseOnEscape
    onOpened: { nameInput.forceActiveFocus(); nameInput.selectAll() }

    background: Rectangle { radius: 22; color: Pal.cream }

    component Btn: Rectangle {
        id: b
        property string label
        property bool primary: false
        signal clicked()
        implicitWidth: t.implicitWidth + 32; implicitHeight: 40; radius: 20
        opacity: enabled ? 1 : 0.4
        color: primary ? "#1d1c1a" : (h.hovered ? "#14000000" : "transparent")
        border.color: primary ? "transparent" : "#33000000"
        Text { id: t; anchors.centerIn: parent; text: b.label; color: b.primary ? Pal.cream : Pal.ink; font.family: Pal.ui; font.pixelSize: 14; font.weight: Font.DemiBold }
        HoverHandler { id: h; cursorShape: b.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor }
        TapHandler { enabled: b.enabled; onTapped: b.clicked() }
        Press { name: b.label; ringColor: Pal.ink; onActivated: b.clicked() }
    }
    // Replace the preset it came from, or save a new one.
    component Choice: Rectangle {
        id: c
        property string label
        property bool current: false
        signal picked()
        width: parent.width; height: 40; radius: 12
        color: current ? "#14000000" : (ch.hovered ? "#0a000000" : "transparent")
        border.color: current ? Pal.ink : "#26000000"
        Rectangle {
            x: 12; anchors.verticalCenter: parent.verticalCenter
            width: 16; height: 16; radius: 8; color: "transparent"; border.color: Pal.ink; border.width: 1.5
            Rectangle { anchors.centerIn: parent; width: 8; height: 8; radius: 4; color: Pal.ink; visible: c.current }
        }
        Text {
            x: 38; width: parent.width - 50; anchors.verticalCenter: parent.verticalCenter; elide: Text.ElideRight
            text: c.label; color: Pal.ink; font.family: Pal.ui; font.pixelSize: 14
        }
        HoverHandler { id: ch; cursorShape: Qt.PointingHandCursor }
        TapHandler { onTapped: c.picked() }
        Press { role: Accessible.RadioButton; name: c.label; checkable: true; checked: c.current; ringColor: Pal.ink; onActivated: c.picked() }
    }

    contentItem: Column {
        spacing: 14
        Text {
            Accessible.role: Accessible.StaticText; Accessible.name: text
            width: parent.width; wrapMode: Text.WordWrap
            text: dlg.editOnly ? qsTr("Edit name and notes") : qsTr("Save to My presets")
            color: Pal.ink; font.family: Pal.ui; font.weight: Font.Bold; font.pixelSize: 20
        }
        Text {
            Accessible.role: Accessible.StaticText; Accessible.name: text
            width: parent.width; wrapMode: Text.WordWrap; lineHeight: 1.15
            visible: !dlg.editOnly
            text: qsTr("The whole patch is kept on this computer, every block and value. Find it in the My presets tab.")
            color: Pal.inkMuted; font.family: Pal.ui; font.pixelSize: 13
        }

        Column {
            width: parent.width; spacing: 6
            visible: !dlg.editOnly && dlg.existing !== null
            Choice {
                label: qsTr("Replace \"%1\"").arg(dlg.existing ? dlg.existing.title : "")
                current: !dlg.asNew
                onPicked: { dlg.asNew = false; nameInput.text = dlg.existing ? dlg.existing.title : nameInput.text; notesInput.text = dlg.existing ? (dlg.existing.notes || "") : notesInput.text }
            }
            Choice { label: qsTr("Save as a new preset"); current: dlg.asNew; onPicked: dlg.asNew = true }
        }

        Column {
            width: parent.width; spacing: 6
            SectionLabel { text: qsTr("Name"); color: Pal.inkMuted }
            Rectangle {
                width: parent.width; height: 40; radius: 12
                color: "#0f000000"; border.color: nameInput.activeFocus ? Pal.ink : "#33000000"
                TextInput {
                    id: nameInput
                    anchors.fill: parent; anchors.leftMargin: 14; anchors.rightMargin: 14
                    verticalAlignment: TextInput.AlignVCenter
                    maximumLength: 60
                    activeFocusOnTab: true
                    Accessible.role: Accessible.EditableText
                    color: Pal.ink; selectionColor: Pal.ink; selectedTextColor: Pal.cream
                    font.family: Pal.ui; font.pixelSize: 15
                    clip: true
                    Accessible.name: qsTr("Name")
                    onAccepted: dlg.accept()
                }
                Text {
                    Accessible.role: Accessible.StaticText; Accessible.name: text
                    anchors.fill: nameInput; verticalAlignment: Text.AlignVCenter
                    visible: nameInput.text === "" && !nameInput.activeFocus
                    text: qsTr("e.g. Clean for the verses"); color: "#80000000"
                    font.family: Pal.ui; font.pixelSize: 15
                }
            }
            // The name on the pedal's display is the PRESET field in the editor.
            Row {
                visible: !dlg.editOnly
                spacing: 8
                Text { Accessible.role: Accessible.StaticText; Accessible.name: text; anchors.verticalCenter: parent.verticalCenter; text: qsTr("On the GT-1"); color: Pal.inkMuted; font.family: Pal.ui; font.pixelSize: 12 }
                Rectangle {
                    width: gtName.implicitWidth + 16; height: 24; radius: 6; color: "#1d1c1a"
                    Text { Accessible.role: Accessible.StaticText; Accessible.name: text; id: gtName; anchors.centerIn: parent; text: patch.name || "—"; color: "#9fe0a0"; font.family: Pal.mono; font.pixelSize: 13 }
                }
            }
        }

        Column {
            width: parent.width; spacing: 6
            SectionLabel { text: qsTr("Notes"); color: Pal.inkMuted }
            Rectangle {
                width: parent.width; height: 96; radius: 12
                color: "#0f000000"; border.color: notesInput.activeFocus ? Pal.ink : "#33000000"
                Flickable {
                    id: notesFlick
                    anchors.fill: parent; anchors.margins: 12
                    contentHeight: notesInput.contentHeight
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    TextEdit {
                        id: notesInput
                        width: notesFlick.width
                        wrapMode: TextEdit.Wrap
                        color: Pal.ink; selectionColor: Pal.ink; selectedTextColor: Pal.cream
                        font.family: Pal.ui; font.pixelSize: 13
                        Accessible.name: qsTr("Notes")
                        Accessible.role: Accessible.EditableText
                        Accessible.multiLine: true
                        activeFocusOnTab: true
                        // Tab leaves the notes instead of typing a tab.
                        Keys.onTabPressed: nextItemInFocusChain(true).forceActiveFocus(Qt.TabFocusReason)
                        Keys.onBacktabPressed: nextItemInFocusChain(false).forceActiveFocus(Qt.BacktabFocusReason)
                        onCursorRectangleChanged: {
                            if (cursorRectangle.y < notesFlick.contentY) notesFlick.contentY = cursorRectangle.y
                            else if (cursorRectangle.y + cursorRectangle.height > notesFlick.contentY + notesFlick.height)
                                notesFlick.contentY = cursorRectangle.y + cursorRectangle.height - notesFlick.height
                        }
                    }
                }
                Text {
                    Accessible.role: Accessible.StaticText; Accessible.name: text
                    x: 12; y: 12; width: parent.width - 24; wrapMode: Text.WordWrap
                    visible: notesInput.text === "" && !notesInput.activeFocus
                    text: qsTr("Song, guitar, where to use it…"); color: "#80000000"
                    font.family: Pal.ui; font.pixelSize: 13
                }
            }
        }

        Row {
            anchors.right: parent.right
            spacing: 8
            Btn { label: qsTr("Cancel"); onClicked: dlg.close() }
            Btn {
                primary: true
                enabled: nameInput.text.trim() !== "" && !dlg.accepted
                label: dlg.editOnly || dlg.asNew || dlg.existing === null ? qsTr("Save") : qsTr("Replace")
                onClicked: dlg.accept()
            }
        }
    }
}
