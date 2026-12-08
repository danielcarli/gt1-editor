import QtQuick

// Rotary control in the style of the reference panels: tick scales (eurorack,
// Braun), arc fill (soft UI kit), segmented ring (Ginko). Drag vertically,
// scroll, or use the arrow keys; double-click resets.
FocusScope {
    id: knob
    // The patch it shows: the edited one, or a preview (help cards).
    property var source: patch

    property string blockId
    property var param: ({ id: "", label: "", min: 0, max: 100, def: 0, unit: "" })
    property real size: 84
    property string body: "black"        // black, cream, chrome, accent, pointer
    property string scaleStyle: "ticks"  // ticks, numbers, arc, segments
    property color ink: Pal.text
    property color accentColor: theme.accent
    property bool showValue: true

    readonly property int value: { knob.source.revision; return knob.source.value(blockId, param.id) }
    readonly property real norm: param.max === param.min ? 0 : (value - param.min) / (param.max - param.min)
    readonly property real sweep: 135
    readonly property real angle: -sweep + norm * sweep * 2

    width: size
    height: size + (showValue ? 34 : 20)
    activeFocusOnTab: true

    Accessible.role: Accessible.Slider // a dial reads as "custom" on Windows
    Accessible.name: param.label
    // The value as shown, read after the name.
    Accessible.description: knob.source.format(blockId, param.id, value) + (param.unit ? " " + param.unit : "")
    Accessible.focusable: true
    // Read as the control's value and range.
    readonly property int from: param.min
    readonly property int to: param.max
    readonly property int stepSize: 1
    readonly property int minimumValue: from
    readonly property int maximumValue: to

    function step(delta) { knob.source.setValue(blockId, param.id, value + delta) }

    Canvas {
        id: scaleCanvas
        renderStrategy: Canvas.Threaded // drawn off the UI thread
        width: knob.size
        height: knob.size
        antialiasing: true
        readonly property real c: width / 2
        readonly property real r: width * 0.47
        onPaint: {
            const ctx = getContext("2d")
            ctx.reset()
            const rad = d => (d - 90) * Math.PI / 180
            ctx.strokeStyle = knob.ink
            ctx.lineCap = "round"
            if (knob.scaleStyle === "ticks" || knob.scaleStyle === "numbers") {
                for (let i = 0; i <= 20; i++) {
                    const a = rad(-knob.sweep + i / 20 * knob.sweep * 2)
                    const major = i % 2 === 0
                    const len = major ? width * 0.07 : width * 0.035
                    ctx.globalAlpha = major ? 0.9 : 0.5
                    ctx.lineWidth = major ? 1.3 : 0.8
                    ctx.beginPath()
                    ctx.moveTo(c + r * Math.cos(a), c + r * Math.sin(a))
                    ctx.lineTo(c + (r - len) * Math.cos(a), c + (r - len) * Math.sin(a))
                    ctx.stroke()
                }
                if (knob.scaleStyle === "numbers") {
                    ctx.globalAlpha = 1
                    ctx.fillStyle = knob.ink
                    ctx.font = "600 9px '" + Pal.label + "'"
                    ctx.textAlign = "center"
                    const a0 = rad(-knob.sweep - 14), a1 = rad(knob.sweep + 14)
                    ctx.fillText("0", c + (r + 1) * Math.cos(a0), c + (r + 1) * Math.sin(a0) + 3)
                    ctx.fillText("10", c + (r + 1) * Math.cos(a1), c + (r + 1) * Math.sin(a1) + 3)
                }
            } else if (knob.scaleStyle === "arc") {
                const rr = r - width * 0.03
                ctx.lineWidth = width * 0.045
                ctx.globalAlpha = 0.18
                ctx.beginPath(); ctx.arc(c, c, rr, rad(-knob.sweep), rad(knob.sweep)); ctx.stroke()
                ctx.globalAlpha = 1
                ctx.strokeStyle = knob.accentColor
                ctx.beginPath(); ctx.arc(c, c, rr, rad(-knob.sweep), rad(Math.max(-knob.sweep + 0.5, knob.angle))); ctx.stroke()
            } else if (knob.scaleStyle === "segments") {
                const n = 16, gap = 3, lit = Math.round(knob.norm * n)
                ctx.lineWidth = width * 0.08
                ctx.lineCap = "butt"
                for (let i = 0; i < n; i++) {
                    ctx.globalAlpha = i < lit ? 1 : 0.15
                    ctx.beginPath()
                    ctx.arc(c, c, r - width * 0.05, rad(-knob.sweep + i / n * knob.sweep * 2 + gap / 2),
                            rad(-knob.sweep + (i + 1) / n * knob.sweep * 2 - gap / 2))
                    ctx.stroke()
                }
            }
        }
        Connections {
            target: knob
            function onNormChanged() { if (knob.scaleStyle === "arc" || knob.scaleStyle === "segments") scaleCanvas.requestPaint() }
            function onInkChanged() { scaleCanvas.requestPaint() }
            function onAccentColorChanged() { scaleCanvas.requestPaint() }
        }
    }

    // The body is painted once and rotated, so dragging is cheap.
    Canvas {
        id: rotor
        renderStrategy: Canvas.Threaded // drawn off the UI thread
        width: knob.size
        height: knob.size
        antialiasing: true
        rotation: knob.angle
        onPaint: {
            const ctx = getContext("2d")
            ctx.reset()
            const c = width / 2
            const rb = width * (knob.scaleStyle === "none" ? 0.46 : 0.33)
            const disc = (r, fill) => { ctx.fillStyle = fill; ctx.beginPath(); ctx.arc(c, c, r, 0, Math.PI * 2); ctx.fill() }
            const line = (y1, y2, color, w) => {
                ctx.strokeStyle = color; ctx.lineWidth = w; ctx.lineCap = "round"
                ctx.beginPath(); ctx.moveTo(c, c - y1); ctx.lineTo(c, c - y2); ctx.stroke()
            }
            if (knob.body === "black") {
                disc(rb + 2.5, "#0b0b0a")
                const g = ctx.createRadialGradient(c - rb * 0.3, c - rb * 0.4, 1, c, c, rb * 1.2)
                g.addColorStop(0, "#3a3936"); g.addColorStop(1, "#0d0d0c")
                disc(rb, g)
                line(rb * 0.92, rb * 0.25, "#f3efe6", width * 0.045)
            } else if (knob.body === "chrome") {
                disc(rb + 3, "#1a1a19")
                const g = ctx.createRadialGradient(c - rb * 0.3, c - rb * 0.4, 1, c, c, rb * 1.3)
                g.addColorStop(0, "#ffffff"); g.addColorStop(0.45, "#c9c9c6"); g.addColorStop(1, "#7d7c78")
                disc(rb, g)
                disc(rb * 0.55, "#262624")
                line(rb * 0.92, rb * 0.6, "#111111", 2)
            } else if (knob.body === "cream") {
                disc(rb, "#2a2724")
                disc(rb - 1.6, "#efe9dc")
                line(rb * 0.85, rb * 0.1, "#2a2724", width * 0.05)
            } else if (knob.body === "accent") {
                disc(rb + 2.5, Qt.darker(knob.accentColor, 1.35))
                disc(rb, knob.accentColor)
                line(rb * 0.92, rb * 0.35, "#ffffff", width * 0.04)
            } else {
                // Vintage chicken-head pointer.
                disc(rb * 0.72, "#2b211b")
                ctx.fillStyle = "#2b211b"
                ctx.beginPath()
                ctx.moveTo(c, c - rb * 1.08)
                ctx.lineTo(c + rb * 0.34, c + rb * 0.2)
                ctx.quadraticCurveTo(c, c + rb * 0.62, c - rb * 0.34, c + rb * 0.2)
                ctx.closePath()
                ctx.fill()
                line(rb * 0.95, rb * 0.35, "#efe4cf", 1.6)
            }
        }
        Connections {
            target: knob
            function onBodyChanged() { rotor.requestPaint() }
            function onAccentColorChanged() { rotor.requestPaint() }
        }
    }

    Rectangle {
        anchors.fill: scaleCanvas
        anchors.margins: -2
        radius: width / 2
        color: "transparent"
        border.color: theme.accent
        border.width: 2
        visible: knob.activeFocus
    }

    Text {
        id: labelText
        anchors.top: scaleCanvas.bottom
        anchors.topMargin: 1
        anchors.horizontalCenter: parent.horizontalCenter
        text: knob.param.label
        color: knob.ink
        font.family: Pal.label
        font.weight: Font.DemiBold
        font.pixelSize: 13
        font.letterSpacing: 1.4
        font.capitalization: Font.AllUppercase
    }
    Text {
        anchors.top: labelText.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        visible: knob.showValue
        text: { const t = knob.source.format(knob.blockId, knob.param.id, knob.value); return isNaN(Number(t)) || !knob.param.unit || knob.param.unit === "dB" ? t : t + " " + knob.param.unit }
        color: knob.ink
        opacity: dragArea.pressed || dragArea.containsMouse || knob.activeFocus ? 1 : 0.6
        font.family: Pal.mono
        font.pixelSize: 11
    }

    MouseArea {
        id: dragArea
        anchors.fill: scaleCanvas
        hoverEnabled: true
        preventStealing: true
        cursorShape: Qt.SizeVerCursor
        property real startY
        property int startValue
        onPressed: mouse => {
            startY = mouse.y
            startValue = knob.value
            knob.forceActiveFocus()
            knob.source.focus(knob.blockId, knob.param.id)
        }
        onPositionChanged: mouse => {
            if (!pressed) return
            const px = (mouse.modifiers & Qt.ShiftModifier) ? 800 : 220
            knob.source.setValue(knob.blockId, knob.param.id, Math.round(startValue + (startY - mouse.y) / px * (knob.param.max - knob.param.min)))
        }
        onDoubleClicked: knob.source.reset(knob.blockId, knob.param.id)
        onWheel: wheel => {
            const s = Math.max(1, Math.round((knob.param.max - knob.param.min) / 100)) * ((wheel.modifiers & Qt.ShiftModifier) ? 1 : 2)
            knob.step(wheel.angleDelta.y > 0 ? s : -s)
        }
    }

    onActiveFocusChanged: if (activeFocus) knob.source.focus(blockId, param.id)
    Keys.onPressed: event => {
        const s = Math.max(1, Math.round((param.max - param.min) / 100)) * ((event.modifiers & Qt.ShiftModifier) ? 10 : 1)
        if (event.key === Qt.Key_Up || event.key === Qt.Key_Right) step(s)
        else if (event.key === Qt.Key_Down || event.key === Qt.Key_Left) step(-s)
        else if (event.key === Qt.Key_Home) knob.source.setValue(blockId, param.id, param.min)
        else if (event.key === Qt.Key_End) knob.source.setValue(blockId, param.id, param.max)
        else return
        event.accepted = true
    }
}
