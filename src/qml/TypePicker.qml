// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQuick.Controls
import "visuals"

// Chooses the type of a block (which amp, which drive, which effect). Each row
// shows a small drawing, the real gear behind it and a "?" with the details.
Rectangle {
    id: picker
    property var block: ({})
    readonly property var current: library.gearFor(block.id || "", block.type || "")

    width: Math.min(360, row.implicitWidth + 28); height: 44; radius: 22
    color: area.containsMouse || list.opened ? "#2e2b28" : Pal.panel
    border.color: list.opened ? theme.accent : Pal.line

    Row {
        id: row
        anchors.verticalCenter: parent.verticalCenter; x: 14; spacing: 10
        GearArt { width: 40; height: 28; spec: picker.current.illustration || ({}); anchors.verticalCenter: parent.verticalCenter }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            Text { text: picker.block.type || ""; color: Pal.text; font.family: Pal.ui; font.weight: Font.DemiBold; font.pixelSize: 15 }
            Text { visible: text !== ""; text: picker.current.inspiredBy || ""; width: Math.min(implicitWidth, 230); elide: Text.ElideRight; color: Pal.muted; font.family: Pal.ui; font.pixelSize: 11 }
        }
        Text { text: "▾"; color: Pal.muted; font.pixelSize: 13; anchors.verticalCenter: parent.verticalCenter }
    }
    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: list.open() }

    Popup {
        id: list
        y: parent.height + 6
        width: 380
        height: Math.min(view.contentHeight + 16, 460)
        padding: 8
        background: Rectangle { radius: 16; color: "#1f1d1b"; border.color: Pal.line }
        contentItem: ListView {
            id: view
            clip: true
            spacing: 2
            model: picker.block.types || []
            currentIndex: (picker.block.types || []).indexOf(picker.block.type)
            Component.onCompleted: positionViewAtIndex(currentIndex, ListView.Center)
            ScrollBar.vertical: ScrollBar {}
            delegate: Rectangle {
                id: rowItem
                required property int index
                required property string modelData
                readonly property var entry: library.gearFor(picker.block.id, modelData)
                readonly property bool current: index === view.currentIndex
                width: view.width - 10; height: 50; radius: 10
                color: current ? "#3a352f" : (hov.containsMouse ? "#2a2724" : "transparent")
                border.color: current ? theme.accent : "transparent"
                MouseArea {
                    id: hov; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    onClicked: { patch.setType(picker.block.id, rowItem.modelData); list.close() }
                }
                GearArt { x: 8; anchors.verticalCenter: parent.verticalCenter; width: 54; height: 38; spec: rowItem.entry.illustration || ({}) }
                Column {
                    x: 72; anchors.verticalCenter: parent.verticalCenter; width: parent.width - 72 - 40
                    Text { text: rowItem.modelData; color: Pal.text; font.family: Pal.ui; font.weight: Font.DemiBold; font.pixelSize: 14 }
                    Text {
                        width: parent.width; elide: Text.ElideRight
                        text: rowItem.entry.inspiredBy || rowItem.entry.summary || ""
                        color: Pal.muted; font.family: Pal.ui; font.pixelSize: 11
                    }
                }
                HelpButton {
                    anchors.right: parent.right; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter
                    width: 18; height: 18
                    visible: !!rowItem.entry.type
                    ink: Pal.text; fill: "#1f1d1b"
                    entry: rowItem.entry.type ? rowItem.entry : null
                }
            }
        }
    }
}
