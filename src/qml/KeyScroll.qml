// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick

// Lets the keyboard scroll a Flickable that only holds text (credits, a help
// page, a detail panel): Tab stops on it, then the arrows, Page Up/Down, Home
// and End scroll. Put it beside the Flickable, filling the same area.
Item {
    id: keys
    property Flickable target
    property string name
    anchors.fill: target
    // Nothing to scroll: nothing to stop on.
    activeFocusOnTab: target && target.contentHeight > target.height + 1
    Accessible.role: Accessible.Pane
    Accessible.name: name
    Accessible.focusable: true

    function scrollBy(dy) {
        target.contentY = Math.max(0, Math.min(Math.max(0, target.contentHeight - target.height), target.contentY + dy))
    }
    Keys.onPressed: event => {
        const k = event.key
        if (k === Qt.Key_Down) scrollBy(48)
        else if (k === Qt.Key_Up) scrollBy(-48)
        else if (k === Qt.Key_PageDown || k === Qt.Key_Space) scrollBy(target.height * 0.9)
        else if (k === Qt.Key_PageUp) scrollBy(-target.height * 0.9)
        else if (k === Qt.Key_Home) scrollBy(-target.contentHeight)
        else if (k === Qt.Key_End) scrollBy(target.contentHeight)
        else return
        event.accepted = true
    }
    Rectangle {
        anchors.fill: parent; anchors.margins: 3
        visible: keys.activeFocus
        radius: 18
        color: "transparent"
        border.color: theme.accent; border.width: 2
    }
}
