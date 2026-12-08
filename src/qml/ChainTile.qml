// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick

// One block in the signal chain: number, help, on/off LED, icon, name and the
// current type. Drag sideways to move the block in the chain.
Rectangle {
    id: tile
    property var block
    property int number
    property real step: width + 8 // distance between tiles, for dragging
    readonly property bool selected: patch.selected === block.id
    readonly property bool on: { patch.revision; return patch.isOn(block.id) }

    implicitWidth: 84
    implicitHeight: 100
    radius: 12
    color: on ? (selected ? "#ffffff" : Pal.tile) : (selected ? "#47433e" : "#3a3733")
    border.color: selected ? theme.accent : "transparent"
    border.width: 3
    y: hover.hovered && !drag.active ? -2 : 0
    z: drag.active ? 10 : 0
    Behavior on y { NumberAnimation { duration: 120 } }
    transform: Translate { x: drag.active ? drag.translation.x : 0 }

    readonly property color ink: on ? "#121212" : "#8a8378"

    // What each block is and what it is for, shown by the "?" button.
    readonly property var helpText: ({
        comp: qsTr("Evens out your playing: it lowers the loud notes and raises the soft ones. Use it for longer sustain and a steadier, punchier sound, common in clean and funk parts."),
        od_ds: qsTr("Overdrive or distortion pedal. It clips the signal to add grit, from a light crunch to heavy distortion, and is often used to push the preamp for solos."),
        preamp: qsTr("Simulates the preamp of a guitar amplifier: it sets the gain (how much it distorts) and the tone controls. It is the core of the patch's sound."),
        ns: qsTr("Noise suppressor. It mutes the hiss and hum when you are not playing. Set the threshold just above the noise so it does not cut the end of your notes."),
        fx1: qsTr("Free effect slot. It can hold modulation (chorus, phaser, flanger, tremolo), wah, pitch shifting and other effects, chosen per patch."),
        eq: qsTr("Equalizer. It boosts or cuts frequency ranges (lows, mids and highs) to fine-tune the tone or fit the guitar in the mix."),
        fx2: qsTr("Second free effect slot, with the same choice of effects as FX 1. Put it anywhere in the chain to add a different effect."),
        delay: qsTr("Delay (echo): it repeats what you play after a set time. Time is the gap between repeats and Feedback is how many repeats you hear."),
        reverb: qsTr("Reverb: it adds the sense of a room, hall or spring, giving space and depth. Use a little for ambience and more for atmospheric sounds."),
        fv: qsTr("Foot volume: the volume controlled by the GT-1's expression pedal. Use it for volume swells or to lower the level without touching the guitar."),
        chorus: qsTr("Chorus: it doubles your sound with a slightly detuned, moving copy, for a wide, shimmering clean tone."),
        pedal_fx: qsTr("Wah or pitch bend played with the expression pedal. Rock the pedal to sweep the sound while you play."),
        accel_fx: qsTr("Momentary special effects (bends, laser sounds, feedback) that play while you hold the assigned switch.")
    })

    HoverHandler { id: hover }
    MouseArea {
        anchors.fill: parent; cursorShape: drag.active ? Qt.ClosedHandCursor : Qt.PointingHandCursor
        onClicked: patch.selected = tile.block.id
    }
    Press {
        name: tile.number + ". " + tile.block.title + (tile.block.type ? ", " + tile.block.type : "")
        description: tile.helpText[tile.block.id] || ""
        selected: tile.selected
        ringRadius: tile.radius
        onActivated: patch.selected = tile.block.id
    }
    DragHandler {
        id: drag
        target: null
        xAxis.enabled: true; yAxis.enabled: false
        onActiveChanged: if (!active) {
            const shift = Math.round(translation.x / tile.step)
            if (shift !== 0)
                patch.moveBlock(tile.block.id, tile.number - 1 + shift)
        }
    }

    Rectangle {
        x: 8; y: 7; width: num.width + 8; height: 15; radius: 3
        color: tile.on ? "#121212" : "#8a8378"
        Text { id: num; anchors.centerIn: parent; text: String(tile.number).padStart(2, "0"); color: tile.on ? Pal.tile : "#3a3733"; font.family: Pal.label; font.weight: Font.DemiBold; font.pixelSize: 11 }
    }
    HelpButton {
        x: parent.width - (led.visible ? 34 : 20); y: 8
        ink: tile.ink; fill: tile.on ? Pal.tile : "#3a3733"
        title: tile.block.label
        text: tile.helpText[tile.block.id] || ""
        tabStop: false // the tile's own description reads the same text
    }
    Rectangle {
        id: led
        visible: tile.block.toggles
        x: parent.width - 18; y: 9; width: 10; height: 10; radius: 5
        color: tile.on ? theme.accent : "transparent"
        border.color: tile.on ? theme.accent : "#8a8378"; border.width: 1.5
        MouseArea { anchors.fill: parent; anchors.margins: -6; cursorShape: Qt.PointingHandCursor; onClicked: patch.toggle(tile.block.id) }
        // On or off; T does the same for the selected block.
        Press { anchors.margins: -4; role: Accessible.CheckBox; name: tile.block.title; checkable: true; checked: tile.on; ringRadius: 9; onActivated: patch.toggle(tile.block.id) }
    }
    ChainIcon { anchors.centerIn: parent; anchors.verticalCenterOffset: tile.height < 90 ? 0 : -2; blockId: tile.block.id; ink: tile.ink; width: parent.height < 90 ? 26 : 34; height: width }
    Column {
        anchors.bottom: parent.bottom; anchors.bottomMargin: 6; anchors.horizontalCenter: parent.horizontalCenter
        width: parent.width - 8
        Text {
            width: parent.width; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight
            text: tile.block.title; color: tile.ink
            font.family: Pal.label; font.weight: Font.DemiBold; font.pixelSize: 13; font.letterSpacing: 1
        }
        Text {
            visible: tile.height >= 90 && !!tile.block.type
            width: parent.width; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight
            text: tile.block.type || ""; color: tile.ink; opacity: 0.7
            font.family: Pal.label; font.pixelSize: 10
        }
    }
}
