import QtQuick
import ".."

// Noise suppressor as a transfer curve (input level against output).
Item {
    id: gate
    // The patch it shows: the edited one, or a preview (help cards).
    property var source: patch
    property var block
    readonly property bool on: { gate.source.revision; return gate.source.isOn(block.id) }
    readonly property int threshold: { gate.source.revision; return gate.source.value(block.id, "threshold") }
    readonly property int release: { gate.source.revision; return gate.source.value(block.id, "release") }

    implicitWidth: 520
    implicitHeight: 330
    opacity: on ? 1 : 0.55

    Rectangle {
        id: plate
        width: 324; height: 324; radius: 18; color: "#1f1e1c"; border.color: "#10ffffff"
        Canvas {
            renderStrategy: Canvas.Threaded // drawn off the UI thread
            anchors.fill: parent; anchors.margins: 22
            property var deps: [gate.threshold, gate.release]
            onDepsChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d"); ctx.reset()
                const S = width
                ctx.strokeStyle = Pal.muted; ctx.lineWidth = 1
                for (let i = 0; i <= 10; i++) {
                    const p = S / 10 * i, l = i % 5 === 0 ? 10 : 5
                    ctx.beginPath(); ctx.moveTo(p, S); ctx.lineTo(p, S - l); ctx.stroke()
                    ctx.beginPath(); ctx.moveTo(0, p); ctx.lineTo(l, p); ctx.stroke()
                }
                ctx.strokeStyle = "#22ffffff"; ctx.setLineDash([3, 5]); ctx.beginPath(); ctx.moveTo(0, S); ctx.lineTo(S, 0); ctx.stroke(); ctx.setLineDash([])
                const th = gate.threshold / 100, rel = gate.release / 100
                const tx = th * S * 0.8, drop = 10 + (1 - rel) * 40
                ctx.strokeStyle = Pal.text; ctx.lineWidth = 2.5; ctx.lineCap = "round"
                ctx.beginPath(); ctx.moveTo(0, S); ctx.lineTo(Math.max(0, tx - drop), S); ctx.quadraticCurveTo(tx, S, tx, S - tx); ctx.lineTo(S, 0); ctx.stroke()
                ctx.fillStyle = theme.accent; ctx.beginPath(); ctx.arc(tx, S - tx, 6, 0, Math.PI * 2); ctx.fill()
                ctx.font = "600 11px '" + Pal.label + "'"
                ctx.fillText("THRESHOLD " + gate.threshold, Math.min(S - 80, tx + 10), Math.max(16, S - tx + 4))
            }
        }
        Text { anchors.right: parent.right; anchors.rightMargin: 22; anchors.bottom: parent.bottom; anchors.bottomMargin: 4; text: "IN →"; color: Pal.muted; font.family: Pal.label; font.pixelSize: 11; font.letterSpacing: 1.6 }
    }
    Column {
        anchors.left: plate.right; anchors.leftMargin: 40; anchors.verticalCenter: plate.verticalCenter
        spacing: 18
        Repeater {
            model: gate.block.params.filter(p => !p.isEnum)
            Knob { source: gate.source; blockId: gate.block.id; param: modelData; size: 96; body: "black"; scaleStyle: "segments"; ink: theme.accent }
        }
    }
}
