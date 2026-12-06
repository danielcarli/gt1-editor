// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import "visuals"

// The selected block: its type (with help), settings with named values, and the
// block drawn as hardware at its natural size, scaled to fit.
Rectangle {
    id: stage
    radius: 22
    color: Pal.bg2
    border.color: Pal.lineSoft
    clip: true
    readonly property var block: { patch.revision; return patch.block(patch.selected) }
    readonly property var enums: (block.params || []).filter(p => p.isEnum)
    readonly property var help: block.type ? library.gearFor(block.id, block.type) : library.gearForBlock(block.id)

    // Faint dot grid (HUD reference).
    Canvas {
        anchors.fill: parent
        onPaint: {
            const ctx = getContext("2d"); ctx.reset(); ctx.fillStyle = "#0dffffff"
            for (let y = 9; y < height; y += 18) for (let x = 9; x < width; x += 18) ctx.fillRect(x, y, 1.2, 1.2)
        }
    }

    Row {
        id: header
        x: 18; y: 14; spacing: 16
        Column {
            spacing: 2
            anchors.verticalCenter: parent.verticalCenter
            Row {
                spacing: 8
                Text { text: stage.block.title; color: Pal.text; font.family: Pal.ui; font.weight: Font.Bold; font.pixelSize: stage.height < 360 ? 22 : 28; font.letterSpacing: -1 }
                HelpButton {
                    visible: !stage.block.type && !!stage.help.type
                    anchors.verticalCenter: parent.verticalCenter
                    width: 16; height: 16; ink: Pal.text; fill: Pal.bg2
                    entry: stage.help.type ? stage.help : null
                }
            }
            Text { text: stage.block.label; color: Pal.muted; font.family: Pal.ui; font.pixelSize: 13 }
        }
        TypePicker {
            visible: (stage.block.types || []).length > 0
            anchors.verticalCenter: parent.verticalCenter
            block: stage.block
        }
        HelpButton {
            visible: !!stage.block.type && !!stage.help.type
            anchors.verticalCenter: parent.verticalCenter
            width: 18; height: 18; ink: Pal.text; fill: Pal.bg2
            entry: stage.help.type ? stage.help : null
        }
    }
    Rectangle {
        id: notice
        anchors.right: parent.right; anchors.rightMargin: 16; y: 14
        height: 30; radius: 15
        width: stage.width < 900 ? 30 : noticeRow.width + 24
        color: "#14f4b860"; border.color: "#40f4b860"
        Row {
            id: noticeRow
            anchors.centerIn: parent; spacing: 8
            Rectangle { width: 7; height: 7; radius: 3.5; color: Pal.amber; anchors.verticalCenter: parent.verticalCenter }
            Text { visible: stage.width >= 900; text: qsTr("Edits stay here until you write to the GT-1"); color: Pal.amber; font.family: Pal.ui; font.pixelSize: 12 }
        }
        HoverHandler { id: noticeHover }
        ToolTipText { visible: noticeHover.hovered; text: qsTr("Turning knobs here does not change the pedal. Use Write to GT-1… to store the preset in a user slot.") }
    }

    Flow {
        id: enumRow
        x: 18; y: header.y + header.height + 12
        width: parent.width - 36; spacing: 8
        visible: stage.enums.length > 0
        Repeater {
            model: stage.enums
            EnumPicker { blockId: stage.block.id; param: modelData }
        }
    }

    Item {
        id: body
        anchors.fill: parent
        anchors.topMargin: (enumRow.visible ? enumRow.y + enumRow.height : header.y + header.height) + 10
        anchors.margins: 14
        Loader {
            id: loader
            anchors.centerIn: parent
            readonly property real natW: item ? item.implicitWidth : 1
            readonly property real natH: item ? item.implicitHeight : 1
            scale: Math.max(0.3, Math.min(1, body.width / natW, body.height / natH))
            sourceComponent: ({ amp: ampC, stomp: stompC, tape: tapeC, reverb: revC, eq: eqC, gate: gateC, volume: volC })[stage.block.visual]
        }
    }

    Component { id: ampC; AmpHead { block: stage.block; look: stage.help.illustration || ({}) } }
    Component { id: stompC; Stompbox { block: stage.block; look: stage.help.illustration || ({}) } }
    Component { id: tapeC; TapeEcho { block: stage.block } }
    Component { id: revC; ReverbMatrix { block: stage.block } }
    Component { id: eqC; EqCurve { block: stage.block } }
    Component { id: gateC; GatePlot { block: stage.block } }
    Component { id: volC; VolumeGauge { block: stage.block } }
}
