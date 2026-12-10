// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQuick.Window
import ".."

// Delay or reverb drawn as a piece of gear, the way the preamp is drawn as an
// amp head: a cabinet with a window that shows what the effect does, and a
// panel with the jacks, the knobs and the power switch.
Item {
    id: unit
    // The patch it shows: the edited one, or a preview (help cards).
    property var source: patch
    property var block
    property string kind: "delay"   // "delay" or "reverb"
    readonly property bool on: { unit.source.revision; return unit.source.isOn(block.id) }
    readonly property int time: { unit.source.revision; return unit.source.value(block.id, "time") }
    readonly property int feedback: { unit.source.revision; return unit.source.value(block.id, "feedback") }
    readonly property int level: { unit.source.revision; return unit.source.value(block.id, "level") }
    readonly property int preDelay: { unit.source.revision; return unit.source.value(block.id, "preDelay") }
    readonly property int highCut: { unit.source.revision; return unit.source.value(block.id, "highCut") }
    readonly property var s: kind === "reverb"
        ? { cab: "#5b4737", cab2: "#4a392c", pipe: "#111111", panel: "#161514", panel2: "#0e0e0e", ink: "#f2efe8", knob: "cream" }
        : { cab: "#1e1d1c", cab2: "#171615", pipe: "#6b6355", panel: "#ddd6c6", panel2: "#c9c1ae", ink: "#1a1408", knob: "black" }

    implicitWidth: 820
    implicitHeight: 420
    opacity: on ? 1 : 0.75

    // Handle
    Rectangle {
        width: 180; height: 26; radius: 14
        anchors.horizontalCenter: parent.horizontalCenter
        color: "transparent"; border.color: "#0f0f0f"; border.width: 6
    }

    Rectangle {
        id: cab
        y: 18; width: parent.width; height: 376; radius: 18
        gradient: Gradient { GradientStop { position: 0; color: unit.s.cab } GradientStop { position: 1; color: unit.s.cab2 } }
        border.color: "#66000000"; border.width: 2

        // The window: where the amp has its grille.
        Rectangle {
            id: grille
            x: 16; y: 16; width: parent.width - 32; height: 170; radius: 10
            color: unit.kind === "reverb" ? Pal.tile : "#232220"
            border.color: unit.s.pipe; border.width: 3
            clip: true

            // Reverb: waves spreading through a room.
            Item {
                id: screen
                anchors.fill: parent
                visible: unit.kind === "reverb"
                Rectangle {
                    x: 18; y: 12; width: badge.width + 24; height: 28; radius: 4; color: "#111111"
                    Text { id: badge; anchors.centerIn: parent; text: "REV"; color: Pal.tile; font.family: Pal.label; font.weight: Font.DemiBold; font.pixelSize: 18; font.letterSpacing: 2 }
                }
                Text {
                    anchors.right: parent.right; anchors.rightMargin: 18; y: 14
                    text: (unit.block.type || "").toUpperCase()
                    color: "#111111"; font.family: Pal.label; font.weight: Font.DemiBold; font.pixelSize: 18; font.letterSpacing: 3.6
                }
                Canvas {
                    id: room
                    renderStrategy: Canvas.Threaded // drawn off the UI thread
                    x: 18; y: 46; width: parent.width - 36; height: parent.height - 52
                    property var deps: [unit.time, unit.preDelay, unit.highCut, unit.level]
                    onDepsChanged: requestPaint()
                    readonly property real reach: 0.18 + unit.time / 100 * 0.8          // of the width
                    readonly property real gap: 26 + unit.preDelay / 500 * 110         // px before the first wave
                    onPaint: {
                        const ctx = getContext("2d"); ctx.reset()
                        const base = height - 22, cy = base / 2, cx = 14
                        ctx.save()
                        ctx.beginPath(); ctx.rect(0, 0, width, base - 4); ctx.clip()
                        const end = Math.max(gap + 30, width * reach)
                        const step = 15
                        const strength = 0.35 + unit.level / 160
                        const bright = Math.max(-1, Math.min(1, unit.highCut / 7 - 1))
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
                        text: unit.source.format(unit.block.id, "time", unit.time) + " s"
                        color: "#111111"; font.family: Pal.mono; font.pixelSize: 11
                    }
                }
            }

            // Delay: a tape loop with a record and a play head.
            Item {
                id: deck
                anchors.fill: parent
                visible: unit.kind !== "reverb"
                readonly property real recX: 96
                readonly property real playX: recX + 76 + (width - 330) * Math.min(1, unit.time / 2000)
                readonly property real topY: 76
                readonly property real botY: 106
                Canvas {
                    renderStrategy: Canvas.Threaded // drawn off the UI thread
                    anchors.fill: parent
                    property var deps: [unit.time, unit.feedback, unit.level, width]
                    onDepsChanged: requestPaint()
                    onPaint: {
                        const ctx = getContext("2d"); ctx.reset()
                        const ink = "#e9e3d6", w = width
                        const top = deck.topY, bot = deck.botY, rad = (bot - top) / 2, cy = (top + bot) / 2
                        const l = 22, r = w - 22, rec = deck.recX, play = deck.playX
                        ctx.lineCap = "round"; ctx.lineJoin = "round"
                        ctx.strokeStyle = ink; ctx.lineWidth = 1.6
                        ctx.beginPath(); ctx.moveTo(l + rad, top); ctx.lineTo(r - rad, top)
                        ctx.arc(r - rad, cy, rad, -Math.PI / 2, Math.PI / 2)
                        ctx.lineTo(l + rad, bot); ctx.arc(l + rad, cy, rad, Math.PI / 2, Math.PI * 1.5); ctx.stroke()
                        ctx.fillStyle = ink
                        for (const x of [l + rad, r - rad]) { ctx.beginPath(); ctx.arc(x, cy, 2.6, 0, Math.PI * 2); ctx.fill() }
                        ctx.strokeStyle = theme.accent; ctx.lineWidth = 3
                        ctx.beginPath(); ctx.moveTo(rec, top); ctx.lineTo(play, top); ctx.stroke()
                        ctx.lineWidth = 1.6
                        for (const [x, color] of [[rec, theme.accent], [play, ink]]) {
                            ctx.fillStyle = "#232220"; ctx.strokeStyle = color
                            ctx.fillRect(x - 32, top - 38, 64, 30); ctx.strokeRect(x - 32, top - 38, 64, 30)
                            ctx.beginPath(); ctx.moveTo(x, top - 8); ctx.lineTo(x, top - 1); ctx.stroke()
                        }
                        const fb = unit.feedback / 100
                        ctx.strokeStyle = ink; ctx.fillStyle = ink
                        ctx.globalAlpha = 0.14 + fb * 0.86; ctx.lineWidth = 1 + fb * 2.2
                        ctx.beginPath(); ctx.moveTo(play, top - 38); ctx.arcTo(play, 18, play - 12, 18, 12)
                        ctx.lineTo(rec + 12, 18); ctx.arcTo(rec, 18, rec, 30, 12); ctx.stroke()
                        ctx.beginPath(); ctx.moveTo(rec - 6, 27); ctx.lineTo(rec + 6, 27); ctx.lineTo(rec, 37); ctx.closePath(); ctx.fill()
                        ctx.globalAlpha = 1
                        const mid = 138, gap = play - rec, shape = [0.3, 0.65, 1, 0.65, 0.3]
                        ctx.globalAlpha = 0.16; ctx.lineWidth = 1; ctx.beginPath(); ctx.moveTo(l, mid); ctx.lineTo(r, mid); ctx.stroke()
                        let amp = 1
                        for (let i = 0, x = rec; i < 40 && x < r - 6 && amp > 0.06; i++, x += gap) {
                            ctx.strokeStyle = i === 0 ? theme.accent : ink; ctx.lineWidth = 2.4
                            ctx.globalAlpha = i === 0 ? 1 : 0.35 + unit.level / 120 * 0.65
                            for (let k = 0; k < 5; k++) {
                                const half = Math.max(1, 22 * amp * shape[k])
                                ctx.beginPath(); ctx.moveTo(x + (k - 2) * 5, mid - half); ctx.lineTo(x + (k - 2) * 5, mid + half); ctx.stroke()
                            }
                            amp *= 0.15 + fb * 0.8
                        }
                        ctx.globalAlpha = 1
                    }
                }
                Text { x: deck.recX - width / 2; y: deck.topY - 33; text: "REC"; color: theme.accent; font.family: Pal.label; font.weight: Font.DemiBold; font.pixelSize: 16; font.letterSpacing: 1.4 }
                Text { x: deck.playX - width / 2; y: deck.topY - 33; text: "PLAY"; color: "#e9e3d6"; font.family: Pal.label; font.weight: Font.DemiBold; font.pixelSize: 16; font.letterSpacing: 1.4 }
                Text { x: deck.recX + 16; y: 1; text: "FEEDBACK"; color: Pal.muted; font.family: Pal.label; font.weight: Font.DemiBold; font.pixelSize: 12; font.letterSpacing: 1.8 }
                Row {
                    anchors.right: parent.right; anchors.rightMargin: 18; y: 2; spacing: 5
                    Text { text: unit.source.format(unit.block.id, "time", unit.time); color: Pal.text; font.family: Pal.ui; font.weight: Font.Light; font.pixelSize: 38 }
                    Text { text: "ms"; color: theme.accent; font.family: Pal.label; font.weight: Font.DemiBold; font.pixelSize: 14; anchors.baseline: parent.children[0].baseline }
                }
                // The sound travelling from one head to the other: 12 steps a
                // second, for a few seconds after the delay is shown, switched
                // on or its time changes. A smooth, endless animation made the
                // whole window be drawn again 60 times a second (8.5% of a CPU
                // core for as long as the delay was on the screen). Never in a
                // picture (help cards), nor with the window minimized.
                Rectangle {
                    id: dot
                    property real t: 0        // 0 at REC, 1 at PLAY
                    property int remaining: 0      // ms still to play
                    property real last: 0
                    readonly property int travel: Math.max(250, unit.time)
                    readonly property bool live: unit.on && unit.enabled && deck.visible
                    function play() { if (live) remaining = Math.max(4000, 2 * travel) }
                    width: 9; height: 9; radius: 4.5; y: deck.topY - 4.5; color: "#e9e3d6"
                    x: deck.recX + (deck.playX - deck.recX) * t - 4.5
                    visible: live && remaining > 0
                    onLiveChanged: { t = 0; remaining = 0; play() }
                    onTravelChanged: play()
                    Component.onCompleted: play()
                    Timer {
                        interval: 83; repeat: true
                        running: dot.visible && dot.Window.visibility !== Window.Minimized && dot.Window.visibility !== Window.Hidden
                        onRunningChanged: dot.last = Date.now()
                        onTriggered: {
                            const now = Date.now(), passed = Math.min(250, now - dot.last)
                            dot.last = now
                            dot.t = (dot.t + passed / dot.travel) % 1
                            dot.remaining -= passed
                        }
                    }
                }
            }
        }

        Rectangle {
            id: panel
            x: 16; y: grille.y + grille.height + 14; width: parent.width - 32; height: 160; radius: 10
            gradient: Gradient { GradientStop { position: 0; color: unit.s.panel } GradientStop { position: 1; color: unit.s.panel2 } }

            Column {
                x: 18; anchors.verticalCenter: parent.verticalCenter; spacing: 8
                Jack {}
                Jack {}
                Text { text: "INPUT"; color: unit.s.ink; font.family: Pal.label; font.weight: Font.DemiBold; font.pixelSize: 11; font.letterSpacing: 1.8 }
            }
            Row {
                anchors.centerIn: parent
                anchors.horizontalCenterOffset: -6
                spacing: 6
                Repeater {
                    model: unit.block.params.filter(p => !p.isEnum)
                    Knob {
                        source: unit.source
                        blockId: unit.block.id; param: modelData
                        size: unit.block.params.filter(p => !p.isEnum).length > 6 ? 82 : 92; body: unit.s.knob; scaleStyle: "numbers"; ink: unit.s.ink
                    }
                }
            }
            Column {
                anchors.right: parent.right; anchors.rightMargin: 18; anchors.verticalCenter: parent.verticalCenter
                spacing: 8
                Rectangle {
                    width: 26; height: 26; radius: 13
                    anchors.horizontalCenter: parent.horizontalCenter
                    color: unit.on ? Pal.red : "#4a1d1f"
                    border.color: "#b9b9b6"; border.width: 3
                    Rectangle { x: 6; y: 5; width: 7; height: 6; radius: 3; color: "#ffffff"; opacity: unit.on ? 0.55 : 0.15 }
                }
                Rectangle {
                    width: 26; height: 40; radius: 13
                    anchors.horizontalCenter: parent.horizontalCenter
                    color: "#2a2a28"; border.color: "#888888"; border.width: 2
                    Rectangle {
                        width: 8; height: 18; radius: 4; x: 9
                        y: unit.on ? 6 : 16
                        Behavior on y { NumberAnimation { duration: 120 } }
                        gradient: Gradient { orientation: Gradient.Horizontal; GradientStop { position: 0; color: "#8d8d8a" } GradientStop { position: 0.5; color: "#f2f2ef" } GradientStop { position: 1; color: "#8d8d8a" } }
                    }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: unit.source.toggle(unit.block.id) }
                    Press { tabStop: unit.source === patch; role: Accessible.CheckBox; name: (unit.block.title || "") + " ON"; checkable: true; checked: unit.on; onActivated: unit.source.toggle(unit.block.id) }
                }
                Text { text: "ON"; anchors.horizontalCenter: parent.horizontalCenter; color: unit.s.ink; font.family: Pal.label; font.weight: Font.DemiBold; font.pixelSize: 11; font.letterSpacing: 1.8 }
            }
        }
    }
    Row {
        y: cab.y + cab.height; x: 40; spacing: parent.width - 80 - 92
        Rectangle { width: 46; height: 8; color: "#0b0b0b"; radius: 3 }
        Rectangle { width: 46; height: 8; color: "#0b0b0b"; radius: 3 }
    }
}
