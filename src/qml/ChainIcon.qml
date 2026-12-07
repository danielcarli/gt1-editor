import QtQuick

// Monochrome tile icons on a 44x44 grid (OP-1 display reference).
Canvas {
    id: icon
    renderStrategy: Canvas.Threaded // drawn off the UI thread
    property string blockId
    property color ink: "#121212"
    width: 38; height: 38
    onInkChanged: requestPaint()
    onPaint: {
        const ctx = getContext("2d"); ctx.reset()
        ctx.scale(width / 44, height / 44)
        ctx.strokeStyle = ink; ctx.fillStyle = ink
        ctx.lineWidth = 2.2; ctx.lineCap = "round"; ctx.lineJoin = "round"
        const P = (pts, close) => { ctx.beginPath(); ctx.moveTo(pts[0], pts[1]); for (let i = 2; i < pts.length; i += 2) ctx.lineTo(pts[i], pts[i + 1]); if (close) ctx.closePath(); ctx.stroke() }
        const dot = (x, y, r) => { ctx.beginPath(); ctx.arc(x, y, r, 0, Math.PI * 2); ctx.fill() }
        switch (blockId) {
        case "comp":
            ctx.beginPath(); ctx.arc(22, 32, 16, Math.PI, 2 * Math.PI); ctx.stroke()
            P([22, 32, 31, 17]); dot(22, 32, 2.5); break
        case "od_ds":
            P([4, 22, 8, 12, 12, 10, 14, 12, 20, 12, 22, 22, 24, 32, 30, 32, 32, 34, 36, 34, 40, 22]); break
        case "preamp":
            ctx.strokeRect(5, 9, 34, 27); P([16, 9, 16, 6, 28, 6, 28, 9])
            for (let x = 10; x <= 34; x += 4) for (let y = 14; y <= 22; y += 4) dot(x, y, 0.9)
            for (const x of [12, 19, 26, 33]) dot(x, 30, 2); break
        case "ns":
            P([4, 34, 16, 34, 16, 12, 40, 12]); break
        case "fx1": case "fx2":
            ctx.beginPath(); ctx.moveTo(4, 22)
            ctx.bezierCurveTo(9, 6, 13, 6, 17, 22); ctx.bezierCurveTo(21, 38, 25, 38, 29, 22); ctx.bezierCurveTo(33, 6, 37, 6, 40, 22)
            ctx.stroke(); break
        case "eq":
            ctx.beginPath(); ctx.moveTo(4, 28)
            ctx.bezierCurveTo(10, 28, 10, 14, 16, 14); ctx.bezierCurveTo(22, 14, 22, 30, 28, 30); ctx.bezierCurveTo(34, 30, 34, 18, 40, 18)
            ctx.stroke(); dot(16, 14, 2.6); dot(28, 30, 2.6); dot(40, 18, 2.6); break
        case "delay":
            for (const cx of [13, 31]) { ctx.beginPath(); ctx.arc(cx, 19, 8, 0, Math.PI * 2); ctx.stroke(); dot(cx, 19, 2) }
            P([5, 19, 5, 34, 39, 34, 39, 19]); break
        case "reverb":
            ctx.lineWidth = 2.4
            for (let i = 0; i < 9; i++) P([6 + i * 4, 38, 6 + i * 4, 38 - Math.max(2, 30 * Math.exp(-i / 3))]); break
        case "chorus":
            for (const dy of [-5, 5]) {
                ctx.beginPath(); ctx.moveTo(4, 22 + dy)
                ctx.bezierCurveTo(12, 12 + dy, 18, 32 + dy, 24, 22 + dy); ctx.bezierCurveTo(30, 12 + dy, 36, 32 + dy, 40, 22 + dy)
                ctx.stroke()
            }
            break
        case "pedal_fx":
            P([8, 36, 36, 36]); P([10, 34, 34, 16]); dot(34, 16, 2.6)
            ctx.beginPath(); ctx.arc(14, 30, 3, 0, Math.PI * 2); ctx.stroke(); break
        case "accel_fx":
            P([24, 4, 12, 24, 22, 24, 18, 40, 32, 18, 22, 18, 26, 4], true); break
        case "fv":
            P([6, 36, 38, 8, 38, 36], true)
            ctx.beginPath(); ctx.moveTo(6, 36); ctx.lineTo(26, 18); ctx.lineTo(26, 36); ctx.closePath(); ctx.fill(); break
        }
    }
}
