// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQuick.Controls

// A parameter with named values (speaker, frequency, mode…): label and the
// current value; click to pick from the list.
Rectangle {
    id: picker
    property string blockId
    property var param: ({ id: "", label: "", options: [], min: 0 })
    readonly property int value: { patch.revision; return patch.value(blockId, param.id) }

    width: row.width + 24; height: 34; radius: 17
    color: area.containsMouse || list.opened ? "#2e2b28" : Pal.panel
    border.color: Pal.line

    Row {
        id: row
        anchors.centerIn: parent; spacing: 8
        Text { text: picker.param.label.toUpperCase(); color: Pal.muted; font.family: Pal.label; font.weight: Font.DemiBold; font.pixelSize: 12; font.letterSpacing: 1; anchors.verticalCenter: parent.verticalCenter }
        Text { text: patch.format(picker.blockId, picker.param.id, picker.value); color: Pal.text; font.family: Pal.ui; font.pixelSize: 13; anchors.verticalCenter: parent.verticalCenter }
        Text { text: "▾"; color: Pal.muted; font.pixelSize: 11; anchors.verticalCenter: parent.verticalCenter }
    }
    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: list.open() }
    Press {
        id: opener
        role: Accessible.ComboBox
        name: picker.param.label + ": " + patch.format(picker.blockId, picker.param.id, picker.value)
        onActivated: list.open()
    }

    Popup {
        id: list
        y: parent.height + 4
        width: Math.max(picker.width, 180)
        height: Math.min(view.contentHeight + 12, 320)
        padding: 6
        focus: true
        // The keyboard starts on the value in use; arrows move, Enter picks.
        onOpened: {
            view.focusIndex = picker.value - picker.param.min
            view.positionViewAtIndex(view.focusIndex, ListView.Center)
            const item = view.itemAtIndex(view.focusIndex)
            if (item) item.press.forceActiveFocus(Qt.TabFocusReason)
        }
        onClosed: opener.forceActiveFocus(Qt.TabFocusReason)
        background: Rectangle { radius: 12; color: "#1f1d1b"; border.color: Pal.line }
        contentItem: ListView {
            id: view
            property int focusIndex: 0 // the row that takes Tab (see Press)
            clip: true
            model: picker.param.options || []
            delegate: Rectangle {
                id: option
                required property int index
                required property string modelData
                property alias press: optionPress
                width: view.width; height: 28; radius: 6
                readonly property bool current: index === picker.value - picker.param.min
                color: current ? theme.accent : (hov.containsMouse ? "#2e2b28" : "transparent")
                Text { x: 10; anchors.verticalCenter: parent.verticalCenter; text: modelData; color: current ? theme.accentForeground : Pal.text; font.family: Pal.ui; font.pixelSize: 13 }
                MouseArea {
                    id: hov; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    onClicked: { patch.setValue(picker.blockId, picker.param.id, picker.param.min + index); list.close() }
                }
                Press {
                    id: optionPress
                    container: view; index: option.index
                    role: Accessible.ListItem; name: option.modelData; selected: option.current
                    ringColor: Pal.text
                    onActivated: { patch.setValue(picker.blockId, picker.param.id, picker.param.min + option.index); list.close() }
                }
            }
        }
    }
}
