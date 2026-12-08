import QtQuick
import ".."

// Delay as a tape loop with a record and a play head.
Item {
    id: tape
    // The patch it shows: the edited one, or a preview (help cards).
    property var source: patch
    property var block
    readonly property bool on: { tape.source.revision; return tape.source.isOn(block.id) }
    readonly property int time: { tape.source.revision; return tape.source.value(block.id, "time") }
    readonly property int level: { tape.source.revision; return tape.source.value(block.id, "level") }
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

        // One loop of tape and two heads. REC writes the sound on the tape,
        // PLAY reads it later: the distance between the heads is the delay time.
        // The line that goes back from PLAY to REC is the feedback, and the
        // bursts below are the repeats you hear, one head distance apart.
        Item {
            id: deck
            x: 30; y: 70; width: parent.width - 60; height: 250
            readonly property real recX: 84
            readonly property real playX: recX + 76 + (width - 250) * Math.min(1, tape.time / 2000)
            readonly property real topY: 100
            readonly property real botY: 142

            Canvas {
                renderStrategy: Canvas.Threaded // drawn off the UI thread
                anchors.fill: parent
                property var deps: [tape.time, tape.feedback, tape.level, width]
                onDepsChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d"); ctx.reset()
                    const ink = "#e9e3d6", w = width
                    const top = deck.topY, bot = deck.botY, rad = (bot - top) / 2, cy = (top + bot) / 2
                    const l = 26, r = w - 26, rec = deck.recX, play = deck.playX
                    ctx.lineCap = "round"; ctx.lineJoin = "round"

                    // The tape loop and its two rollers.
                    ctx.strokeStyle = ink; ctx.lineWidth = 1.6
                    ctx.beginPath(); ctx.moveTo(l + rad, top); ctx.lineTo(r - rad, top)
                    ctx.arc(r - rad, cy, rad, -Math.PI / 2, Math.PI / 2)
                    ctx.lineTo(l + rad, bot); ctx.arc(l + rad, cy, rad, Math.PI / 2, Math.PI * 1.5); ctx.stroke()
                    for (const x of [l + rad, r - rad]) {
                        ctx.globalAlpha = 0.45; ctx.lineWidth = 1; ctx.beginPath(); ctx.arc(x, cy, rad - 7, 0, Math.PI * 2); ctx.stroke()
                        ctx.globalAlpha = 1; ctx.fillStyle = ink; ctx.beginPath(); ctx.arc(x, cy, 2.6, 0, Math.PI * 2); ctx.fill()
                    }

                    // What is recorded on the tape between the heads.
                    ctx.strokeStyle = theme.accent; ctx.lineWidth = 3
                    ctx.beginPath(); ctx.moveTo(rec, top); ctx.lineTo(play, top); ctx.stroke()

                    // The heads.
                    ctx.lineWidth = 1.6
                    for (const [x, color] of [[rec, theme.accent], [play, ink]]) {
                        ctx.fillStyle = "#232220"; ctx.strokeStyle = color
                        ctx.fillRect(x - 34, top - 44, 68, 36); ctx.strokeRect(x - 34, top - 44, 68, 36)
                        ctx.beginPath(); ctx.moveTo(x, top - 8); ctx.lineTo(x, top - 1); ctx.stroke()
                    }

                    // Feedback: from PLAY back to REC, stronger with more feedback.
                    const fb = tape.feedback / 100
                    ctx.strokeStyle = ink; ctx.fillStyle = ink
                    ctx.globalAlpha = 0.14 + fb * 0.86; ctx.lineWidth = 1 + fb * 2.2
                    ctx.beginPath(); ctx.moveTo(play, top - 44); ctx.lineTo(play, 34); ctx.arcTo(play, 22, play - 12, 22, 12)
                    ctx.lineTo(rec + 12, 22); ctx.arcTo(rec, 22, rec, 34, 12); ctx.lineTo(rec, top - 52); ctx.stroke()
                    ctx.beginPath(); ctx.moveTo(rec - 6, top - 54); ctx.lineTo(rec + 6, top - 54); ctx.lineTo(rec, top - 45); ctx.closePath(); ctx.fill()
                    ctx.globalAlpha = 1

                    // The repeats: one head distance apart, each one weaker.
                    const mid = 208, gap = play - rec, shape = [0.3, 0.65, 1, 0.65, 0.3]
                    ctx.globalAlpha = 0.16; ctx.lineWidth = 1; ctx.beginPath(); ctx.moveTo(l, mid); ctx.lineTo(r, mid); ctx.stroke()
                    let amp = 1
                    for (let i = 0, x = rec; i < 40 && x < r - 6 && amp > 0.06; i++, x += gap) {
                        ctx.strokeStyle = i === 0 ? theme.accent : ink; ctx.lineWidth = 2.4
                        ctx.globalAlpha = i === 0 ? 1 : 0.35 + tape.level / 120 * 0.65
                        for (let k = 0; k < 5; k++) {
                            const half = Math.max(1, 30 * amp * shape[k])
                            ctx.beginPath(); ctx.moveTo(x + (k - 2) * 5, mid - half); ctx.lineTo(x + (k - 2) * 5, mid + half); ctx.stroke()
                        }
                        amp *= 0.15 + fb * 0.8
                    }
                    ctx.globalAlpha = 1
                }
            }

            Text { x: deck.recX - width / 2; y: deck.topY - 37; text: "REC"; color: theme.accent; font.family: Pal.label; font.weight: Font.DemiBold; font.pixelSize: 18; font.letterSpacing: 1.4 }
            Text { x: deck.playX - width / 2; y: deck.topY - 37; text: "PLAY"; color: "#e9e3d6"; font.family: Pal.label; font.weight: Font.DemiBold; font.pixelSize: 18; font.letterSpacing: 1.4 }
            Text { x: deck.recX + 16; y: -2; text: "FEEDBACK"; color: Pal.muted; font.family: Pal.label; font.weight: Font.DemiBold; font.pixelSize: 15; font.letterSpacing: 1.8 }

            // The sound travelling from one head to the other.
            Rectangle {
                width: 9; height: 9; radius: 4.5; y: deck.topY - 4.5; color: "#e9e3d6"
                visible: tape.on
                NumberAnimation on x {
                    from: deck.recX - 4.5; to: deck.playX - 4.5; loops: Animation.Infinite
                    duration: Math.max(250, tape.time)
                    running: tape.on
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
