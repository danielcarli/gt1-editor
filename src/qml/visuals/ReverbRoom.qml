import QtQuick
import ".."

// Reverb as sound waves spreading through a room and fading.
Item {
    id: rev
    // The patch it shows: the edited one, or a preview (help cards).
    property var source: patch
    property var block
    readonly property bool on: { rev.source.revision; return rev.source.isOn(block.id) }
    readonly property int time: { rev.source.revision; return rev.source.value(block.id, "time") }
    readonly property int preDelay: { rev.source.revision; return rev.source.value(block.id, "preDelay") }
    readonly property int highCut: { rev.source.revision; return rev.source.value(block.id, "highCut") }   // 0 (630 Hz) to 14 (flat)
    readonly property int level: { rev.source.revision; return rev.source.value(block.id, "level") }

    implicitWidth: 640
    implicitHeight: 420

    Rectangle {
        id: screen
        width: parent.width; height: 260; radius: 18
        color: Pal.tile
        opacity: rev.on ? 1 : 0.55
        Rectangle {
            x: 18; y: 14; width: badge.width + 24; height: 28; radius: 4; color: "#111111"
            Text { id: badge; anchors.centerIn: parent; text: "REV"; color: Pal.tile; font.family: Pal.label; font.weight: Font.DemiBold; font.pixelSize: 18; font.letterSpacing: 2 }
        }
        Text {
            anchors.right: parent.right; anchors.rightMargin: 18; y: 16
            text: (rev.block.type || "").toUpperCase()
            color: "#111111"; font.family: Pal.label; font.weight: Font.DemiBold; font.pixelSize: 18; font.letterSpacing: 3.6
        }
        // The sound leaves the dot on the left and spreads through the room.
        // Pre delay: the gap before the first wave. Time: how far the waves
        // reach before they fade (the tick below marks the end of the tail).
        // Level: how strong they are drawn. High cut: an open one is thin and
        // sharp, a low one is thick and soft.
        Canvas {
            id: room
            renderStrategy: Canvas.Threaded // drawn off the UI thread
            x: 18; y: 52; width: parent.width - 36; height: parent.height - 70
            property var deps: [rev.time, rev.preDelay, rev.highCut, rev.level]
            onDepsChanged: requestPaint()
            readonly property real reach: 0.18 + rev.time / 100 * 0.8          // of the width
            readonly property real gap: 26 + rev.preDelay / 500 * 110         // px before the first wave
            onPaint: {
                const ctx = getContext("2d"); ctx.reset()
                const base = height - 22, cy = base / 2, cx = 14
                ctx.save()
                ctx.beginPath(); ctx.rect(0, 0, width, base - 4); ctx.clip()
                const end = Math.max(gap + 30, width * reach)
                const step = 15
                const strength = 0.35 + rev.level / 160
                const bright = Math.max(-1, Math.min(1, rev.highCut / 7 - 1))
                for (let r = gap, i = 0; r < width + cy; r += step, i++) {
                    const t = (r - gap) / (end - gap)                         // 0 at the first wave, 1 where the tail ends
                    const a = Math.exp(-3.2 * t) * strength
                    if (a < 0.035) break
                    ctx.beginPath()
                    ctx.arc(cx, cy, r, -Math.PI / 2, Math.PI / 2)
                    ctx.lineWidth = Math.max(1, (i === 0 ? 4 : 2.6) - bright * 1.1)
                    ctx.strokeStyle = Qt.rgba(0.067, 0.067, 0.067, Math.min(1, a * (bright < 0 ? 0.8 : 1)))
                    ctx.stroke()
                }
                // The source.
                ctx.beginPath(); ctx.arc(cx, cy, 7, 0, Math.PI * 2); ctx.fillStyle = "#111111"; ctx.fill()
                ctx.restore()
                // Time axis: the start, and where the tail ends.
                ctx.fillStyle = "#33111111"; ctx.fillRect(0, base, width, 1.5)
                ctx.fillStyle = "#111111"
                ctx.fillRect(cx - 1, base - 5, 2, 11)
                ctx.fillRect(Math.min(width - 2, cx + end) - 1, base - 5, 2, 11)
            }
            Text {
                x: Math.max(0, Math.min(room.width - width, 14 + Math.max(room.gap + 30, room.width * room.reach) - width / 2)); y: room.height - 13
                text: rev.source.format(rev.block.id, "time", rev.time) + " s"
                color: "#111111"; font.family: Pal.mono; font.pixelSize: 11
            }
        }
    }
    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        y: screen.height + 20; spacing: 28
        Repeater {
            model: rev.block.params.filter(p => !p.isEnum)
            Knob { source: rev.source; blockId: rev.block.id; param: modelData; size: 76; body: "cream"; scaleStyle: "arc"; ink: Pal.text }
        }
    }
}
