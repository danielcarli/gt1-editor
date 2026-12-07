// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick

// Our own drawing of a piece of gear, from an illustration spec in
// src/data/gear.json: {kind, body, panel, grille, accent, knobs, knobStyle}.
// Colours and layout only: no logos or brand names. Drawn on a 240x160 box,
// scaled to fit.
Canvas {
    id: art
    renderStrategy: Canvas.Threaded // drawn off the UI thread
    property var spec: ({})
    property string caption: ""   // short text on the label plate (type name)
    property int speakers: 0       // cabinets: cones to draw (from "4x12")

    readonly property string kind: spec && spec.kind ? spec.kind : "stomp"
    implicitWidth: 240
    implicitHeight: 160
    antialiasing: true

    onSpecChanged: requestPaint()
    onCaptionChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    function c(v, fallback) { return v && /^#[0-9a-fA-F]{6}$/.test(v) ? v : fallback }
    function luma(hex) {
        const n = parseInt(hex.slice(1), 16)
        return (0.299 * (n >> 16) + 0.587 * ((n >> 8) & 255) + 0.114 * (n & 255)) / 255
    }
    function shade(hex, f) {
        const n = parseInt(hex.slice(1), 16)
        const ch = s => Math.max(0, Math.min(255, Math.round(((n >> s) & 255) * f)))
        return "rgb(" + ch(16) + "," + ch(8) + "," + ch(0) + ")"
    }

    onPaint: {
        const ctx = getContext("2d")
        ctx.reset()
        const s = Math.min(width / 240, height / 160)
        ctx.translate((width - 240 * s) / 2, (height - 160 * s) / 2)
        ctx.scale(s, s)

        const body = c(spec.body, "#2a2a2a"), panel = c(spec.panel, "#3a3a3a")
        const grille = c(spec.grille, "#4a4038"), accent = c(spec.accent, "#d8d2c4")
        const knobs = Math.max(0, Math.min(12, spec.knobs === undefined ? 3 : spec.knobs))
        const ink = luma(panel) > 0.55 ? "#1b1917" : "#f1ece2"

        const rr = (x, y, w, h, r) => {
            ctx.beginPath(); ctx.moveTo(x + r, y); ctx.arcTo(x + w, y, x + w, y + h, r); ctx.arcTo(x + w, y + h, x, y + h, r)
            ctx.arcTo(x, y + h, x, y, r); ctx.arcTo(x, y, x + w, y, r); ctx.closePath()
        }
        const box = (x, y, w, h, r, fill, stroke) => {
            rr(x, y, w, h, r)
            const g = ctx.createLinearGradient(0, y, 0, y + h)
            g.addColorStop(0, fill); g.addColorStop(1, shade(fill, 0.78))
            ctx.fillStyle = g; ctx.fill()
            ctx.lineWidth = 1.4; ctx.strokeStyle = stroke || "rgba(0,0,0,0.45)"; ctx.stroke()
        }
        const knob = (x, y, r) => {
            const style = spec.knobStyle || "black"
            const fill = { black: "#151515", "chicken-head": "#121212", chrome: "#c9c9c4", cream: "#efe6cf", white: "#f4f4f0", "gold-cap": "#d4b25a" }[style] || "#151515"
            ctx.beginPath(); ctx.arc(x, y + 1, r, 0, Math.PI * 2); ctx.fillStyle = "rgba(0,0,0,0.35)"; ctx.fill()
            const g = ctx.createRadialGradient(x - r / 3, y - r / 3, 1, x, y, r)
            g.addColorStop(0, shade(fill, 1.35)); g.addColorStop(1, fill)
            ctx.beginPath(); ctx.arc(x, y, r, 0, Math.PI * 2); ctx.fillStyle = g; ctx.fill()
            ctx.strokeStyle = luma(fill) > 0.5 ? "#222" : "#eee"; ctx.lineWidth = style === "chicken-head" ? 2 : 1.3
            const a = -2.2
            ctx.beginPath(); ctx.moveTo(x, y); ctx.lineTo(x + Math.cos(a) * r * (style === "chicken-head" ? 1.4 : 0.85), y + Math.sin(a) * r * (style === "chicken-head" ? 1.4 : 0.85)); ctx.stroke()
        }
        const knobRow = (x, y, w, n, r) => {
            if (n <= 0) return
            const step = w / n
            for (let i = 0; i < n; i++) knob(x + step * (i + 0.5), y, r)
        }
        const cloth = (x, y, w, h, col, weave) => {
            rr(x, y, w, h, 4); ctx.fillStyle = col; ctx.fill()
            ctx.save(); rr(x, y, w, h, 4); ctx.clip()
            ctx.strokeStyle = luma(col) > 0.4 ? "rgba(0,0,0,0.13)" : "rgba(255,255,255,0.07)"; ctx.lineWidth = 1
            for (let i = -h; i < w; i += weave) { ctx.beginPath(); ctx.moveTo(x + i, y + h); ctx.lineTo(x + i + h, y); ctx.stroke() }
            ctx.restore()
        }
        const plate = (cx, cy, w) => {
            if (!art.caption) return
            ctx.font = "600 9px 'Barlow Condensed'"
            const tw = Math.min(w, ctx.measureText(art.caption.toUpperCase()).width + 12)
            rr(cx - tw / 2, cy - 7, tw, 14, 3); ctx.fillStyle = shade(body, 0.55); ctx.fill()
            ctx.fillStyle = accent; ctx.textAlign = "center"; ctx.textBaseline = "middle"
            ctx.fillText(art.caption.toUpperCase(), cx, cy + 0.5, tw - 6)
        }
        const handle = (cx, y, w) => {
            ctx.lineWidth = 5; ctx.strokeStyle = "#141414"; ctx.lineCap = "round"
            ctx.beginPath(); ctx.moveTo(cx - w / 2, y + 6); ctx.lineTo(cx - w / 2 + 6, y); ctx.lineTo(cx + w / 2 - 6, y); ctx.lineTo(cx + w / 2, y + 6); ctx.stroke()
        }
        const cones = (x, y, w, h, n) => {
            const cols = n >= 4 ? 2 : n, rows = n >= 4 ? Math.ceil(n / 2) : 1
            const r = Math.min(w / cols, h / rows) * 0.36
            ctx.strokeStyle = "rgba(255,255,255,0.12)"; ctx.lineWidth = 1.2
            for (let i = 0; i < Math.min(n, cols * rows); i++) {
                const cx = x + w / cols * (i % cols + 0.5), cy = y + h / rows * (Math.floor(i / cols) + 0.5)
                ctx.beginPath(); ctx.arc(cx, cy, r, 0, Math.PI * 2); ctx.stroke()
                ctx.beginPath(); ctx.arc(cx, cy, r * 0.3, 0, Math.PI * 2); ctx.stroke()
            }
        }
        const feet = (x1, x2, y) => { ctx.fillStyle = "#0b0b0b"; ctx.fillRect(x1, y, 16, 4); ctx.fillRect(x2 - 16, y, 16, 4) }

        switch (art.kind) {
        case "head": {
            handle(120, 22, 60)
            box(20, 28, 200, 98, 8, body)
            if (spec.grille) cloth(28, 36, 184, 36, grille, 5)
            box(28, spec.grille ? 78 : 40, 184, spec.grille ? 40 : 78, 5, panel)
            knobRow(40, spec.grille ? 99 : 88, 160, Math.min(knobs, 10), 6)
            plate(120, spec.grille ? 54 : 56, 120)
            feet(30, 210, 126)
            break
        }
        case "combo": {
            handle(120, 12, 56)
            box(30, 18, 180, 130, 9, body)
            box(38, 26, 164, 30, 5, panel)
            knobRow(48, 41, 144, Math.min(knobs, 10), 5.5)
            cloth(38, 62, 164, 78, grille, 5)
            cones(38, 62, 164, 78, 2)
            plate(120, 128, 90)
            break
        }
        case "stack": {
            box(40, 8, 160, 44, 6, body)
            box(46, 14, 148, 18, 3, panel)
            knobRow(54, 23, 132, Math.min(knobs, 10), 4.5)
            plate(120, 41, 90)
            box(40, 56, 160, 98, 6, body)
            cloth(48, 64, 144, 82, grille, 5)
            cones(48, 64, 144, 82, 4)
            break
        }
        case "cab": {
            box(48, 14, 144, 136, 8, body)
            cloth(56, 22, 128, 120, grille, 5)
            cones(56, 22, 128, 120, Math.max(1, art.speakers || 2))
            plate(120, 132, 80)
            break
        }
        case "wah": case "pedal": {
            const w = art.kind === "wah" ? 86 : 74
            box(120 - w / 2, 10, w, 142, 10, body)
            rr(120 - w / 2 + 9, 18, w - 18, 118, 8); ctx.fillStyle = "#1c1c1c"; ctx.fill()
            ctx.strokeStyle = "rgba(255,255,255,0.09)"; ctx.lineWidth = 2
            for (let y = 26; y < 132; y += 7) { ctx.beginPath(); ctx.moveTo(120 - w / 2 + 16, y); ctx.lineTo(120 + w / 2 - 16, y); ctx.stroke() }
            ctx.beginPath(); ctx.arc(120 + w / 2 + 2, 120, 4, 0, Math.PI * 2); ctx.fillStyle = accent; ctx.fill()
            plate(120, 144, w - 10)
            break
        }
        case "rack": {
            box(10, 48, 220, 64, 4, panel)
            for (const x of [16, 224]) for (const y of [58, 102]) { ctx.beginPath(); ctx.arc(x, y, 2.6, 0, Math.PI * 2); ctx.fillStyle = "#0e0e0e"; ctx.fill() }
            rr(32, 60, 50, 22, 3); ctx.fillStyle = "#101820"; ctx.fill()
            ctx.fillStyle = accent; ctx.font = "600 9px 'IBM Plex Mono'"; ctx.textAlign = "center"; ctx.textBaseline = "middle"; ctx.fillText("-12dB", 57, 71)
            knobRow(92, 78, 128, Math.min(knobs, 6), 7)
            plate(57, 98, 60)
            break
        }
        case "tape": {
            box(24, 34, 192, 106, 8, body)
            rr(34, 42, 120, 50, 5); ctx.fillStyle = "#111"; ctx.fill()
            for (const x of [64, 124]) {
                ctx.beginPath(); ctx.arc(x, 67, 19, 0, Math.PI * 2); ctx.fillStyle = "#2b2b2b"; ctx.fill()
                ctx.beginPath(); ctx.arc(x, 67, 5, 0, Math.PI * 2); ctx.fillStyle = "#bbb"; ctx.fill()
            }
            ctx.strokeStyle = "#5b3a24"; ctx.lineWidth = 2; ctx.beginPath(); ctx.moveTo(64, 86); ctx.lineTo(124, 86); ctx.stroke()
            box(34, 100, 172, 32, 4, panel)
            knobRow(40, 116, 160, Math.min(knobs, 8), 6)
            ctx.beginPath(); ctx.arc(184, 66, 9, 0, Math.PI * 2); ctx.fillStyle = accent; ctx.fill()
            break
        }
        case "rotary": {
            box(62, 6, 116, 148, 6, body)
            ctx.strokeStyle = "rgba(0,0,0,0.35)"; ctx.lineWidth = 3
            for (let y = 18; y < 58; y += 7) { ctx.beginPath(); ctx.moveTo(72, y); ctx.lineTo(168, y); ctx.stroke() }
            for (let y = 104; y < 146; y += 7) { ctx.beginPath(); ctx.moveTo(72, y); ctx.lineTo(168, y); ctx.stroke() }
            rr(72, 64, 96, 32, 3); ctx.fillStyle = grille; ctx.fill()
            plate(120, 80, 80)
            break
        }
        case "spring": {
            box(12, 54, 216, 56, 5, body)
            ctx.strokeStyle = accent; ctx.lineWidth = 1.4
            for (const y of [70, 82, 94]) {
                ctx.beginPath(); ctx.moveTo(34, y)
                for (let x = 34; x <= 206; x += 4) ctx.lineTo(x, y + ((x / 4) % 2 ? -3 : 3))
                ctx.stroke()
            }
            for (const x of [26, 214]) { ctx.fillStyle = panel; ctx.fillRect(x - 6, 62, 12, 40) }
            plate(120, 120, 90)
            break
        }
        case "studio": {
            box(14, 40, 212, 80, 6, body)
            rr(26, 52, 110, 56, 4); ctx.fillStyle = "#0e1114"; ctx.fill()
            ctx.fillStyle = accent
            for (let i = 0; i < 16; i++) { const h = 44 * Math.exp(-i / 5); ctx.fillRect(30 + i * 6.6, 104 - h, 4, h) }
            knobRow(144, 70, 74, Math.min(knobs, 3), 7)
            box(150, 92, 62, 18, 3, panel)
            plate(181, 101, 56)
            break
        }
        default: { // stomp
            box(72, 8, 96, 146, 10, body)
            const n = Math.min(knobs, 6)
            if (n > 3) { knobRow(78, 26, 84, Math.ceil(n / 2), 8); knobRow(78, 48, 84, Math.floor(n / 2), 8) }
            else knobRow(78, 32, 84, n, n === 1 ? 11 : 9)
            box(80, n > 3 ? 64 : 54, 80, n > 3 ? 28 : 38, 4, panel)
            ctx.beginPath(); ctx.arc(120, n > 3 ? 102 : 100, 3, 0, Math.PI * 2); ctx.fillStyle = "#e5484d"; ctx.fill()
            const sw = ctx.createRadialGradient(117, 124, 2, 120, 128, 13)
            sw.addColorStop(0, "#fafafa"); sw.addColorStop(1, "#7a7a76")
            ctx.beginPath(); ctx.arc(120, 128, 12, 0, Math.PI * 2); ctx.fillStyle = sw; ctx.fill()
            ctx.fillStyle = ink; ctx.font = "600 9px 'Barlow Condensed'"; ctx.textAlign = "center"; ctx.textBaseline = "middle"
            if (art.caption) ctx.fillText(art.caption.toUpperCase(), 120, n > 3 ? 78 : 73, 74)
            break
        }
        }
    }
}
