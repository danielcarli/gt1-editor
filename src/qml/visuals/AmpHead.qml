import QtQuick
import ".."

// Preamp drawn as an amp head, in the colours of the amp the type is modelled
// on (`look`: illustration spec from src/data/gear.json).
Item {
    id: amp
    // The patch it shows: the edited one, or a preview (help cards).
    property var source: patch
    property var block
    property var look: ({})
    readonly property string name: block.type || "GT-1"
    readonly property string skin: {
        const n = name.toUpperCase()
        if (/TWEED|DELUXE|PRO CRUNCH/.test(n)) return "tweed"
        if (/MS-1959|STACK|HIGAIN|T-AMP|SLDN|5150|R-FIER|BG |POWER|EXTREME|CORE/.test(n)) return "stack"
        return "black"
    }
    function hex(v) { return v && /^#[0-9a-fA-F]{6}$/.test(v) ? v : "" }
    function light(v) { const n = parseInt(v.slice(1), 16); return (0.299 * (n >> 16) + 0.587 * ((n >> 8) & 255) + 0.114 * (n & 255)) / 255 > 0.55 }
    readonly property bool on: { amp.source.revision; return amp.source.isOn(block.id) }
    readonly property var skins: ({
        tweed: { cab: "#c3a674", cab2: "#b39561", grille: "#4d2e22", dot: "#b5835a", pipe: "#3a2a1f", panel: "#e7ddc7", panel2: "#d9ccb0", ink: "#2a2118", plate: "#f0e6cf", plateInk: "#3b2417", knob: "pointer" },
        black: { cab: "#1e1d1c", cab2: "#191817", grille: "#2b2d30", dot: "#9aa0a6", pipe: "#8d8d8d", panel: "#141414", panel2: "#0e0e0e", ink: "#f2efe8", plate: "#1a1918", plateInk: "#f1ece2", knob: "chrome" },
        stack: { cab: "#151515", cab2: "#101010", grille: "#1b1b1b", dot: "#6b6355", pipe: "#c9a24a", panel: "#d7b25e", panel2: "#b38e3e", ink: "#1a1408", plate: "#0e0e0e", plateInk: "#d7b25e", knob: "black" }
    })
    // The skin gives texture and knob style; the researched colours win.
    readonly property var s: {
        const base = Object.assign({}, skins[skin])
        if (hex(look.body)) { base.cab = look.body; base.cab2 = Qt.darker(look.body, 1.15) }
        if (hex(look.grille)) base.grille = look.grille
        if (hex(look.panel)) { base.panel = look.panel; base.panel2 = Qt.darker(look.panel, 1.12); base.ink = light(look.panel) ? "#1a1408" : "#f2efe8" }
        if (hex(look.accent)) { base.pipe = look.accent; base.plateInk = look.accent; base.dot = Qt.darker(look.accent, 1.6) }
        const knob = ({ "chicken-head": "pointer", black: "black", chrome: "chrome", cream: "cream", "gold-cap": "chrome", white: "cream" })[look.knobStyle]
        if (knob) base.knob = knob
        return base
    }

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
        gradient: Gradient { GradientStop { position: 0; color: amp.s.cab } GradientStop { position: 1; color: amp.s.cab2 } }
        border.color: "#66000000"; border.width: 2

        // Tweed weave: diagonal stripes.
        Canvas {
            renderStrategy: Canvas.Threaded // drawn off the UI thread
            anchors.fill: parent
            visible: amp.skin === "tweed"
            onPaint: {
                const ctx = getContext("2d"); ctx.reset()
                ctx.strokeStyle = "#18000000"; ctx.lineWidth = 2
                for (let x = -height; x < width; x += 6) { ctx.beginPath(); ctx.moveTo(x, height); ctx.lineTo(x + height, 0); ctx.stroke() }
            }
        }

        Rectangle {
            id: grille
            x: 16; y: 16; width: parent.width - 32; height: 170; radius: 10
            color: amp.s.grille
            border.color: amp.s.pipe; border.width: 3
            clip: true
            Canvas {
                renderStrategy: Canvas.Threaded // drawn off the UI thread
                anchors.fill: parent; anchors.margins: 4
                property color dot: amp.s.dot
                onDotChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d"); ctx.reset(); ctx.fillStyle = dot
                    for (let y = 4; y < height; y += 9) for (let x = 4; x < width; x += 9) { ctx.beginPath(); ctx.arc(x, y, 1.3, 0, Math.PI * 2); ctx.fill() }
                }
            }
            Rectangle {
                anchors.centerIn: parent
                width: plateRow.width + 28; height: 48; radius: 10
                color: amp.s.plate
                border.color: amp.s.plateInk; border.width: 2
                Row {
                    id: plateRow
                    anchors.centerIn: parent
                    spacing: 14
                    Screw { color: amp.s.plateInk }
                    Text {
                        text: amp.name.toUpperCase()
                        color: amp.s.plateInk
                        font.family: Pal.label; font.weight: Font.DemiBold; font.pixelSize: 24; font.letterSpacing: 5
                    }
                    Screw { color: amp.s.plateInk }
                }
            }
        }

        Rectangle {
            id: panel
            x: 16; y: grille.y + grille.height + 14; width: parent.width - 32; height: 160; radius: 10
            gradient: Gradient { GradientStop { position: 0; color: amp.s.panel } GradientStop { position: 1; color: amp.s.panel2 } }

            Column {
                x: 18; anchors.verticalCenter: parent.verticalCenter; spacing: 8
                Jack {}
                Jack {}
                Text { text: "INPUT"; color: amp.s.ink; font.family: Pal.label; font.weight: Font.DemiBold; font.pixelSize: 11; font.letterSpacing: 1.8 }
            }
            Row {
                anchors.centerIn: parent
                anchors.horizontalCenterOffset: -6
                spacing: 6
                Repeater {
                    model: amp.block.params.filter(p => !p.isEnum)
                    Knob {
                        source: amp.source
                        blockId: amp.block.id; param: modelData
                        size: amp.block.params.filter(p => !p.isEnum).length > 6 ? 82 : 92; body: amp.s.knob; scaleStyle: "numbers"; ink: amp.s.ink
                    }
                }
            }
            Column {
                anchors.right: parent.right; anchors.rightMargin: 18; anchors.verticalCenter: parent.verticalCenter
                spacing: 8
                Rectangle {
                    width: 26; height: 26; radius: 13
                    anchors.horizontalCenter: parent.horizontalCenter
                    color: amp.on ? Pal.red : "#4a1d1f"
                    border.color: "#b9b9b6"; border.width: 3
                    Rectangle { x: 6; y: 5; width: 7; height: 6; radius: 3; color: "#ffffff"; opacity: amp.on ? 0.55 : 0.15 }
                }
                Rectangle {
                    width: 26; height: 40; radius: 13
                    anchors.horizontalCenter: parent.horizontalCenter
                    color: "#2a2a28"; border.color: "#888888"; border.width: 2
                    Rectangle {
                        width: 8; height: 18; radius: 4; x: 9
                        y: amp.on ? 6 : 16
                        Behavior on y { NumberAnimation { duration: 120 } }
                        gradient: Gradient { orientation: Gradient.Horizontal; GradientStop { position: 0; color: "#8d8d8a" } GradientStop { position: 0.5; color: "#f2f2ef" } GradientStop { position: 1; color: "#8d8d8a" } }
                    }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: amp.source.toggle(amp.block.id) }
                    Press { tabStop: amp.source === patch; role: Accessible.CheckBox; name: (amp.block.title || "") + " ON"; checkable: true; checked: amp.on; onActivated: amp.source.toggle(amp.block.id) }
                }
                Text { text: "ON"; anchors.horizontalCenter: parent.horizontalCenter; color: amp.s.ink; font.family: Pal.label; font.weight: Font.DemiBold; font.pixelSize: 11; font.letterSpacing: 1.8 }
            }
        }
    }
    Row {
        y: cab.y + cab.height; x: 40; spacing: parent.width - 80 - 92
        Rectangle { width: 46; height: 8; color: "#0b0b0b"; radius: 3 }
        Rectangle { width: 46; height: 8; color: "#0b0b0b"; radius: 3 }
    }
}
