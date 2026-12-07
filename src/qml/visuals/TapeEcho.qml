import QtQuick
import ".."

// Delay as a tape machine (tape panel and Braun reel references).
Item {
    id: tape
    // The patch it shows: the edited one, or a preview (help cards).
    property var source: patch
    property var block
    readonly property bool on: { tape.source.revision; return tape.source.isOn(block.id) }
    readonly property int time: { tape.source.revision; return tape.source.value(block.id, "time") }
    readonly property int feedback: { tape.source.revision; return tape.source.value(block.id, "feedback") }

    implicitWidth: 760
    implicitHeight: 470
    opacity: on ? 1 : 0.6

    Rectangle {
        anchors.fill: parent; radius: 20; color: "#232220"
        border.color: "#10ffffff"

        Text { x: 26; y: 26; text: "TAPE ECHO"; color: Pal.muted; font.family: Pal.label; font.weight: Font.DemiBold; font.pixelSize: 13; font.letterSpacing: 2.6 }
        Row {
            anchors.right: parent.right; anchors.rightMargin: 26; y: 14; spacing: 6
            Text { text: tape.source.format(tape.block.id, "time", tape.time); color: Pal.text; font.family: Pal.ui; font.weight: Font.Light; font.pixelSize: 54 }
            Text { text: "ms"; color: theme.accent; font.family: Pal.label; font.weight: Font.DemiBold; font.pixelSize: 16; anchors.baseline: parent.children[0].baseline }
        }

        Item {
            id: deck
            x: 30; y: 70; width: parent.width - 60; height: 250
            Repeater {
                model: [0.25, 0.75]
                Item {
                    x: deck.width * modelData - 82; y: 28; width: 164; height: 164
                    Canvas {
                        id: reel
                        renderStrategy: Canvas.Threaded // drawn off the UI thread
                        anchors.fill: parent
                        onPaint: {
                            const ctx = getContext("2d"); ctx.reset()
                            const c = width / 2, r = width / 2 - 2
                            ctx.strokeStyle = "#e9e3d6"; ctx.fillStyle = "#e9e3d6"; ctx.lineCap = "round"
                            ctx.lineWidth = 2.2; ctx.beginPath(); ctx.arc(c, c, r, 0, Math.PI * 2); ctx.stroke()
                            ctx.globalAlpha = 0.35; ctx.lineWidth = 0.8; ctx.beginPath(); ctx.arc(c, c, r * 0.78, 0, Math.PI * 2); ctx.stroke()
                            ctx.globalAlpha = 1; ctx.lineWidth = 2; ctx.beginPath(); ctx.arc(c, c, r * 0.2, 0, Math.PI * 2); ctx.stroke()
                            ctx.beginPath(); ctx.arc(c, c, r * 0.07, 0, Math.PI * 2); ctx.fill()
                            ctx.lineWidth = 2.2
                            for (let i = 0; i < 3; i++) {
                                const a = i * 2 * Math.PI / 3
                                ctx.beginPath(); ctx.moveTo(c + Math.cos(a) * r * 0.3, c + Math.sin(a) * r * 0.3)
                                ctx.lineTo(c + Math.cos(a) * r * 0.66, c + Math.sin(a) * r * 0.66); ctx.stroke()
                            }
                        }
                        RotationAnimator on rotation {
                            from: 0; to: 360; loops: Animation.Infinite
                            duration: Math.max(600, tape.time * 6)
                            running: tape.on
                        }
                    }
                }
            }
            Canvas {
                id: path
                renderStrategy: Canvas.Threaded // drawn off the UI thread
                anchors.fill: parent
                property int fb: tape.feedback
                property int t: tape.time
                onFbChanged: requestPaint()
                onTChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d"); ctx.reset()
                    const w = width, sx = w / 560
                    ctx.strokeStyle = "#e9e3d6"; ctx.lineWidth = 1.4
                    const pts = [[70, 150], [70, 205], [210, 215], [280, 205], [350, 215], [490, 205], [490, 150]]
                    ctx.beginPath(); ctx.moveTo(pts[0][0] * sx, pts[0][1]); for (const p of pts.slice(1)) ctx.lineTo(p[0] * sx, p[1]); ctx.stroke()
                    ctx.fillStyle = "#232220"; ctx.lineWidth = 1.6
                    for (const p of [[70, 205], [210, 215], [350, 215], [490, 205]]) { ctx.beginPath(); ctx.arc(p[0] * sx, p[1], 6, 0, Math.PI * 2); ctx.fill(); ctx.stroke() }
                    ctx.fillRect(266 * sx, 196, 28, 22); ctx.strokeRect(266 * sx, 196, 28, 22)
                    // Echo ticks: spacing follows time, height decays with feedback.
                    let amp = 1, x = 40 * sx
                    const spacing = (16 + t / 2000 * 120) * sx
                    for (let i = 0; i < 30 && x < w - 10 && amp > 0.06; i++, x += spacing) {
                        ctx.strokeStyle = i === 0 ? theme.accent : "#e9e3d6"; ctx.lineWidth = 2; ctx.lineCap = "round"
                        ctx.beginPath(); ctx.moveTo(x, 245); ctx.lineTo(x, 245 - 26 * amp); ctx.stroke()
                        amp *= 0.15 + fb / 100 * 0.8
                    }
                }
            }
        }

        Rectangle { x: 26; width: parent.width - 52; y: 330; height: 1; color: "#14ffffff" }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 344; spacing: 46
            Repeater {
                model: tape.block.params.filter(p => !p.isEnum)
                Knob { source: tape.source; blockId: tape.block.id; param: modelData; size: 76; body: "black"; scaleStyle: "numbers"; ink: "#d8d2c4" }
            }
        }
    }
}
