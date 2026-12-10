// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQuick.Window

// A slow blink for a status dot: bind the dot's opacity to `level`.
//
// Two steps a second, not a smooth pulse: anything that moves makes the whole
// window be drawn again, and a smooth one did that 60 times a second (8 to 10%
// of a CPU core with the editor idle). Stops while the window is minimized or
// hidden, and never runs in a screenshot (the same picture every time).
Timer {
    id: blink
    property Item dot              // the item that blinks, to find its window
    property bool active: false
    property real low: 0.25
    property bool dim: false
    readonly property real level: active && dim ? low : 1

    interval: 500
    repeat: true
    running: active && dot !== null && !screenshotMode
             && dot.Window.visibility !== Window.Minimized && dot.Window.visibility !== Window.Hidden
    onTriggered: dim = !dim
    onActiveChanged: dim = false
}
