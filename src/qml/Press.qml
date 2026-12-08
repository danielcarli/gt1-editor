// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick

// Makes the drawn control it sits in (a pill button, a chip, a tab, a list
// row…) work without a mouse and tells a screen reader what it is:
// - Tab stops on it, with a ring around the control;
// - Enter or Space does what a click does (activated());
// - a screen reader gets its role, name and state, and can press it.
// It fills its parent and draws only the ring, so the parent keeps its own
// mouse handling and look.
//
// In a list or grid (`container` and `index`) only one row takes Tab; the
// arrow keys, Home and End move between the rows, as in a list box. The
// container is a ListView or GridView, or any item whose children are the
// rows; it declares `property int focusIndex: 0` (the row that takes Tab;
// the views' own currentIndex would move the focus to the delegate) and, if
// it is not a view, `count`. Each row exposes its Press
// as a `press` property.
Item {
    id: press
    property string name
    property string description
    property int role: Accessible.Button
    property bool checkable: false
    property bool checked: false
    property bool selected: false
    // False: reachable by a screen reader, but Tab skips it.
    property bool tabStop: true
    property real ringRadius: parent && parent.radius !== undefined ? parent.radius : 6
    property color ringColor: theme.accent

    property Item container: null
    property int index: -1
    property int columns: 1

    signal activated()
    // Took the keyboard focus (a list row: the place to select it).
    signal entered()
    // A key Press does not use itself; accept the event to keep it.
    signal otherKey(var event)

    readonly property bool inView: container instanceof ListView || container instanceof GridView
    readonly property int count: container ? container.count : 0
    readonly property bool rowStop: {
        if (!container) return true
        const cur = container.focusIndex
        return index === (cur >= 0 && cur < count ? cur : 0)
    }

    anchors.fill: parent
    activeFocusOnTab: tabStop && rowStop

    Accessible.role: role
    Accessible.name: name
    Accessible.description: description
    Accessible.focusable: true
    Accessible.checkable: checkable
    Accessible.checked: checked
    Accessible.selectable: container !== null
    Accessible.selected: selected
    Accessible.onPressAction: if (enabled) activated()
    Accessible.onToggleAction: if (enabled) activated()

    // The row at `to` takes the focus.
    function go(to) {
        to = Math.max(0, Math.min(count - 1, to))
        if (to === index || !container) return
        // The focus moves first: the row that takes it becomes the current one
        // (a focused item cannot stop being a Tab stop).
        let item = null
        if (inView) {
            container.positionViewAtIndex(to, container instanceof GridView ? GridView.Contain : ListView.Contain)
            item = container.itemAtIndex(to)
        } else {
            for (const child of container.children)
                if (child.press && child.press.index === to) { item = child; break }
        }
        if (item && item.press) item.press.forceActiveFocus(Qt.TabFocusReason)
        else container.focusIndex = to
    }
    // Scrolls the Flickable it is in, if any, until the control shows.
    function reveal() {
        for (let p = parent; p; p = p.parent) {
            if (!(p instanceof Flickable)) continue
            if (p instanceof ListView || p instanceof GridView) return // go() placed it
            const at = press.mapToItem(p.contentItem, 0, 0)
            if (at.y < p.contentY) p.contentY = Math.max(0, at.y - 12)
            else if (at.y + height > p.contentY + p.height) p.contentY = at.y + height - p.height + 12
            if (p.contentWidth > p.width) {
                if (at.x < p.contentX) p.contentX = Math.max(0, at.x - 12)
                else if (at.x + width > p.contentX + p.width) p.contentX = at.x + width - p.width + 12
            }
            return
        }
    }
    onActiveFocusChanged: {
        if (!activeFocus) return
        if (container && container.focusIndex !== index) container.focusIndex = index
        reveal()
        entered()
    }

    Keys.onPressed: event => {
        const k = event.key
        if (k === Qt.Key_Return || k === Qt.Key_Enter || k === Qt.Key_Space) {
            activated()
            event.accepted = true
            return
        }
        if (container && !(event.modifiers & (Qt.AltModifier | Qt.ControlModifier))) {
            let to = -1
            if (k === Qt.Key_Down) to = index + columns < count ? index + columns : (columns > 1 ? index : count - 1)
            else if (k === Qt.Key_Up) to = index - columns >= 0 ? index - columns : (columns > 1 ? index : 0)
            else if (k === Qt.Key_Right && columns > 1) to = index + 1
            else if (k === Qt.Key_Left && columns > 1) to = index - 1
            else if (k === Qt.Key_Home) to = 0
            else if (k === Qt.Key_End) to = count - 1
            if (to !== -1) {
                go(to)
                event.accepted = true
                return
            }
        }
        otherKey(event)
    }

    Rectangle {
        anchors.fill: parent; anchors.margins: -4
        visible: press.activeFocus
        radius: press.ringRadius + 4
        color: "transparent"
        border.color: press.ringColor; border.width: 2
    }
}
