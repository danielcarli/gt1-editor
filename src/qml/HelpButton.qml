// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQuick.Controls

// A small "?" that explains something: hover to read (the card stays open
// while the mouse is on it), click to keep it open (Esc or a click outside
// closes it). Shows a GearCard when `entry` is set,
// otherwise `title` and `text`.
Rectangle {
    id: button
    property var entry: null
    property string title: ""
    property string text: ""
    property color ink: Pal.ink
    property color fill: Pal.tile
    property int popupWidth: entry ? 300 : 280
    // Built the first time it is needed: a window has dozens of these, and
    // each card is a whole GearCard, so building them all up front froze
    // the window at start-up (worst on Windows).
    property Popup popup: null
    readonly property bool popupOpen: popup !== null && popup.opened
    function ensurePopup() {
        if (!popup)
            popup = popupC.createObject(button)
        return popup
    }

    width: 13; height: 13; radius: width / 2
    color: hover.hovered || popupOpen ? ink : "transparent"
    border.color: ink; border.width: 1.2

    // False where the same text is already read some other way.
    property bool tabStop: true
    Press {
        anchors.margins: -3
        tabStop: button.tabStop
        name: qsTr("Help") + (button.entry ? ": " + (button.entry.type || "") : button.title ? ": " + button.title : "")
        description: button.entry ? [button.entry.inspiredBy || "", button.entry.summary || ""].filter(t => t !== "").join(". ") : button.text
        ringColor: button.ink
        onActivated: { const p = button.ensurePopup(); p.pinned = !p.pinned; p.pinned ? p.open() : p.close() }
        onOtherKey: event => { if (event.key === Qt.Key_Escape && button.popupOpen) { button.popup.close(); event.accepted = true } }
    }

    Text {
        anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5
        text: "?"; color: hover.hovered || popupOpen ? button.fill : button.ink
        font.family: Pal.label; font.weight: Font.Bold; font.pixelSize: Math.round(button.width * 0.77)
    }
    // Hovering the "?" or the card keeps it open; it closes a moment after
    // the mouse leaves both. Closing as soon as the "?" lost the hover made it
    // flicker whenever the card was placed over the button.
    HoverHandler {
        id: hover
        onHoveredChanged: {
            if (hovered) {
                closeTimer.stop()
                ensurePopup().open()
            } else {
                closeTimer.restart()
            }
        }
    }
    Timer {
        id: closeTimer
        interval: 250
        onTriggered: if (popup && !hover.hovered && !popup.cardHovered && !popup.pinned) popup.close()
    }
    MouseArea {
        anchors.fill: parent; anchors.margins: -4; cursorShape: Qt.PointingHandCursor
        onClicked: { const p = ensurePopup(); p.pinned = !p.pinned; p.pinned ? p.open() : p.close() }
    }

    Component {
        id: popupC
        Popup {
            id: pop
            property bool pinned: false
            readonly property bool cardHovered: cardHover.hovered
            // Below the "?", above it, or beside it when the card is too tall for
            // either (the gear cards with art often are): never over the button.
            property string place: "below" // below, above, side
            property real sideX: 0
            property real sideY: 0
            y: place === "below" ? parent.height + 8 : place === "above" ? -height - 8 : sideY
            x: place === "side" ? sideX : Math.round(parent.width / 2 - width / 2)
            onAboutToShow: {
                const overlay = Overlay.overlay
                if (!overlay) return
                const pos = button.mapToItem(overlay, 0, 0)
                const h = implicitHeight
                const below = overlay.height - (pos.y + button.height + 8) - 8
                const above = pos.y - 8 - 8
                if (h <= below) { place = "below"; return }
                if (h <= above) { place = "above"; return }
                place = "side"
                const right = overlay.width - (pos.x + button.width + 8) - 8
                sideX = right >= width ? button.width + 8 : -width - 8
                const top = Math.max(8, Math.min(pos.y + button.height / 2 - h / 2, overlay.height - h - 8))
                sideY = top - pos.y
            }
            width: button.popupWidth
            margins: 8
            padding: 16
            closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutsideParent
            onClosed: pinned = false
            background: Rectangle {
                radius: 14; color: Pal.cream; border.color: Pal.cream2
                HoverHandler {
                    id: cardHover
                    onHoveredChanged: hovered ? closeTimer.stop() : closeTimer.restart()
                }
            }
            contentItem: Loader {
                sourceComponent: button.entry ? cardC : textC
            }
            Component {
                id: cardC
                GearCard { width: pop.availableWidth; entry: button.entry }
            }
            Component {
                id: textC
                Column {
                    width: pop.availableWidth; spacing: 6
                    Text { Accessible.role: Accessible.StaticText; Accessible.name: text; text: button.title; color: Pal.ink; font.family: Pal.ui; font.weight: Font.Bold; font.pixelSize: 16 }
                    Text { Accessible.role: Accessible.StaticText; Accessible.name: text; width: parent.width; wrapMode: Text.WordWrap; lineHeight: 1.2; text: button.text; color: Pal.ink; font.family: Pal.ui; font.pixelSize: 13 }
                }
            }
        }
    }
}
