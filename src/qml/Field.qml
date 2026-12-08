// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick

// A compact text field in the app's style (search boxes, preset name).
Rectangle {
    id: field
    property alias text: input.text
    property alias input: input
    property string placeholder: ""
    property int pixelSize: 13
    property string family: Pal.ui
    signal edited()

    implicitWidth: 220
    implicitHeight: 34
    radius: height / 2
    color: "#1a1917"
    border.color: input.activeFocus ? theme.accent : Pal.line

    TextInput {
        id: input
        anchors.fill: parent
        anchors.leftMargin: 14; anchors.rightMargin: 14
        verticalAlignment: TextInput.AlignVCenter
        color: Pal.text
        selectionColor: theme.accent
        selectedTextColor: theme.accentForeground
        font.family: field.family; font.pixelSize: field.pixelSize
        clip: true
        activeFocusOnTab: true
        onTextEdited: field.edited()
        Keys.onEscapePressed: focus = false
        Accessible.role: Accessible.EditableText
        Accessible.name: field.placeholder
    }
    Text {
        anchors.fill: input
        verticalAlignment: Text.AlignVCenter
        visible: input.text === "" && !input.activeFocus
        text: field.placeholder; elide: Text.ElideRight
        color: Pal.faint; font.family: Pal.ui; font.pixelSize: field.pixelSize
    }
}
