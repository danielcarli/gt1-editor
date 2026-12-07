import QtQuick
import ".."

// Reverb tail as a dot-matrix decay plot (OP-1 "REV" tile reference).
Item {
    id: rev
    // The patch it shows: the edited one, or a preview (help cards).
    property var source: patch
    property var block
    readonly property bool on: { rev.source.revision; return rev.source.isOn(block.id) }
    readonly property int time: { rev.source.revision; return rev.source.value(block.id, "time") }
    readonly property int preDelay: { rev.source.revision; return rev.source.value(block.id, "preDelay") }
    readonly property int tone: { rev.source.revision; return rev.source.value(block.id, "tone") }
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
        Canvas {
            renderStrategy: Canvas.Threaded // drawn off the UI thread
            x: 18; y: 52; width: parent.width - 36; height: parent.height - 70
            property var deps: [rev.time, rev.preDelay, rev.tone, rev.level]
            onDepsChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d"); ctx.reset()
                const cols = 48, rows = 16, cw = width / cols, ch = height / rows
                const start = Math.round(rev.preDelay / 500 * 10)
                const decay = 2 + rev.time / 100 * 40
                for (let x = 0; x < cols; x++) {
                    const t = x - start
                    const jitter = ((x * 7919) % 13) / 13 - 0.5
                    const env = t < 0 ? 0 : Math.exp(-t / decay) * (0.35 + rev.level / 160) * (1 + jitter * 0.25)
                    const lit = Math.round(env * rows)
                    for (let y = 0; y < rows; y++) {
                        const on = rows - y <= lit
                        const bright = rev.tone > 0 ? y < rows / 2 : true
                        ctx.fillStyle = on ? (bright ? "#111111" : "#6d6a64") : "#1f111111"
                        ctx.fillRect(x * cw + cw * 0.2, y * ch + ch * 0.2, cw * 0.6, ch * 0.6)
                    }
                }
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
