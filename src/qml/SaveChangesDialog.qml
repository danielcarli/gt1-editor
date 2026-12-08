// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQuick.Controls

// Asked before something replaces a preset with unsaved changes: opening a
// file, a suggested preset, a slot, or the patch the GT-1 just switched to.
Popup {
    id: dlg
    property bool fromPedal: false
    signal saveChosen()
    signal discardChosen()
    signal cancelChosen()

    modal: true
    focus: true
    onOpened: saveButton.press.forceActiveFocus(Qt.TabFocusReason)
    anchors.centerIn: Overlay.overlay
    width: Math.min(440, (Overlay.overlay ? Overlay.overlay.width : 480) - 40)
    padding: 24
    closePolicy: Popup.CloseOnEscape
    onClosed: if (!chosen) cancelChosen()
    onAboutToShow: chosen = false
    property bool chosen: false
    function choose(f) { chosen = true; close(); f() }

    background: Rectangle { radius: 22; color: Pal.cream }

    component Btn: Rectangle {
        id: b
        property string label
        property bool primary: false
        signal clicked()
        implicitWidth: t.implicitWidth + 32; implicitHeight: 40; radius: 20
        color: primary ? "#1d1c1a" : (h.hovered ? "#14000000" : "transparent")
        border.color: primary ? "transparent" : "#33000000"
        Text { id: t; anchors.centerIn: parent; text: b.label; color: b.primary ? Pal.cream : Pal.ink; font.family: Pal.ui; font.pixelSize: 14; font.weight: Font.DemiBold }
        HoverHandler { id: h; cursorShape: Qt.PointingHandCursor }
        TapHandler { onTapped: b.clicked() }
        property alias press: bPress
        Press { id: bPress; name: b.label; ringColor: Pal.ink; onActivated: b.clicked() }
    }

    contentItem: Column {
        spacing: 14
        Text {
            Accessible.role: Accessible.StaticText; Accessible.name: text
            width: parent.width; wrapMode: Text.WordWrap
            text: dlg.fromPedal ? qsTr("Load the patch from the GT-1?") : qsTr("Save changes?")
            color: Pal.ink; font.family: Pal.ui; font.weight: Font.Bold; font.pixelSize: 20
        }
        Text {
            Accessible.role: Accessible.StaticText; Accessible.name: text
            width: parent.width; wrapMode: Text.WordWrap; lineHeight: 1.15
            text: (dlg.fromPedal && device.patchName ? qsTr("The GT-1 switched to \"%1\".").arg(device.patchName) + " " : "")
                  + qsTr("The preset \"%1\" has unsaved changes. Save them first?").arg(patch.name)
            color: Pal.ink; font.family: Pal.ui; font.pixelSize: 14
        }
        Row {
            anchors.right: parent.right
            spacing: 8
            Btn { label: qsTr("Cancel"); onClicked: dlg.choose(() => dlg.cancelChosen()) }
            Btn { label: qsTr("Don't save"); onClicked: dlg.choose(() => dlg.discardChosen()) }
            Btn { id: saveButton; label: qsTr("Save"); primary: true; onClicked: dlg.choose(() => dlg.saveChosen()) }
        }
    }
}
