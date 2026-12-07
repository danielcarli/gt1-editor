import QtQuick
import ".."

// EQ as a response curve over faders (OP-1 EQ tile and soft UI faders).
Item {
    id: eq
    // The patch it shows: the edited one, or a preview (help cards).
    property var source: patch
    property var block
    readonly property bool on: { eq.source.revision; return eq.source.isOn(block.id) }

    implicitWidth: 720
    implicitHeight: 460
    opacity: on ? 1 : 0.55

    Rectangle {
        id: screen
        width: parent.width; height: 204; radius: 18; color: "#121110"
        border.color: "#12ffffff"
        Canvas {
            renderStrategy: Canvas.Threaded // drawn off the UI thread
            anchors.fill: parent; anchors.margins: 12
            property int rev: eq.source.revision
            onRevChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d"); ctx.reset()
                const W = width, H = height
                ctx.strokeStyle = "#0cffffff"; ctx.lineWidth = 1
                for (let i = 1; i < 8; i++) { ctx.beginPath(); ctx.moveTo(W / 8 * i, 0); ctx.lineTo(W / 8 * i, H); ctx.stroke() }
                ctx.strokeStyle = "#30ffffff"; ctx.setLineDash([3, 4]); ctx.beginPath(); ctx.moveTo(0, H / 2); ctx.lineTo(W, H / 2); ctx.stroke(); ctx.setLineDash([])
                const bands = [["low", 0.12], ["lowMid", 0.38], ["highMid", 0.64], ["high", 0.88]].map(b => ({ x: b[1], g: eq.source.display(eq.block.id, b[0]) }))
                const lvl = eq.source.display(eq.block.id, "level")
                const yOf = g => Math.max(4, Math.min(H - 4, H / 2 - g / 30 * (H / 2 - 12)))
                const pts = []
                for (let i = 0; i <= 112; i++) {
                    const x = i / 112
                    let g = lvl * 0.5
                    for (const b of bands) g += b.g * Math.exp(-((x - b.x) ** 2) / 0.012)
                    pts.push([x * W, yOf(g)])
                }
                ctx.fillStyle = Qt.rgba(theme.accent.r, theme.accent.g, theme.accent.b, 0.14)
                ctx.beginPath(); ctx.moveTo(0, H / 2); for (const p of pts) ctx.lineTo(p[0], p[1]); ctx.lineTo(W, H / 2); ctx.closePath(); ctx.fill()
                ctx.strokeStyle = theme.accent; ctx.lineWidth = 2.5
                ctx.beginPath(); ctx.moveTo(pts[0][0], pts[0][1]); for (const p of pts) ctx.lineTo(p[0], p[1]); ctx.stroke()
                ctx.fillStyle = Pal.bg; ctx.strokeStyle = Pal.text; ctx.lineWidth = 2
                for (const b of bands) { ctx.beginPath(); ctx.arc(b.x * W, yOf(b.g + lvl * 0.5), 5, 0, Math.PI * 2); ctx.fill(); ctx.stroke() }
            }
        }
    }
    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        y: screen.height + 18; spacing: 64
        Repeater {
            model: eq.block.params.filter(p => !p.isEnum)
            Fader { source: eq.source; blockId: eq.block.id; param: modelData; trackHeight: 170 }
        }
    }
}
