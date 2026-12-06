// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQuick.Controls

// A small "?" that explains something: hover to read, click to keep it open
// (Esc or a click outside closes it). Shows a GearCard when `entry` is set,
// otherwise `title` and `text`.
Rectangle {
    id: button
    property var entry: null
    property string title: ""
    property string text: ""
    property color ink: Pal.ink
    property color fill: Pal.tile
    property int popupWidth: entry ? 300 : 280

    width: 13; height: 13; radius: width / 2
    color: hover.hovered || popup.opened ? ink : "transparent"
    border.color: ink; border.width: 1.2

    Accessible.role: Accessible.Button
    Accessible.name: qsTr("Help")

    Text {
        anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5
        text: "?"; color: hover.hovered || popup.opened ? button.fill : button.ink
        font.family: Pal.label; font.weight: Font.Bold; font.pixelSize: Math.round(button.width * 0.77)
    }
    HoverHandler {
        id: hover
        onHoveredChanged: hovered ? popup.open() : (!popup.pinned && popup.close())
    }
    MouseArea {
        anchors.fill: parent; anchors.margins: -4; cursorShape: Qt.PointingHandCursor
        onClicked: { popup.pinned = !popup.pinned; popup.pinned ? popup.open() : popup.close() }
    }

    Popup {
        id: popup
        property bool pinned: false
        y: parent.height + 8
        x: Math.round(parent.width / 2 - width / 2)
        width: button.popupWidth
        margins: 8
        padding: 16
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutsideParent
        onClosed: pinned = false
        background: Rectangle { radius: 14; color: Pal.cream; border.color: Pal.cream2 }
        contentItem: Loader {
            sourceComponent: button.entry ? cardC : textC
        }
        Component {
            id: cardC
            GearCard { width: popup.availableWidth; entry: button.entry }
        }
        Component {
            id: textC
            Column {
                width: popup.availableWidth; spacing: 6
                Text { text: button.title; color: Pal.ink; font.family: Pal.ui; font.weight: Font.Bold; font.pixelSize: 16 }
                Text { width: parent.width; wrapMode: Text.WordWrap; lineHeight: 1.2; text: button.text; color: Pal.ink; font.family: Pal.ui; font.pixelSize: 13 }
            }
        }
    }
}
