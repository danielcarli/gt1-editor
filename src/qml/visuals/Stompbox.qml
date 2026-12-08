import QtQuick
import ".."

// Stompbox: cream enclosure, coloured knobs, faint schematic (MS-20 filter and
// boutique pedal references).
Item {
    id: stomp
    // The patch it shows: the edited one, or a preview (help cards).
    property var source: patch
    property var block
    property var look: ({})  // illustration spec of the current type (src/data/gear.json)
    readonly property bool on: { stomp.source.revision; return stomp.source.isOn(block.id) }
    readonly property var knobs: block.params.filter(p => !p.isEnum)
    function hex(v) { return v && /^#[0-9a-fA-F]{6}$/.test(v) ? v : "" }
    // c is a QML color (components 0..1).
    function light(c) { return 0.299 * c.r + 0.587 * c.g + 0.114 * c.b > 0.55 }
    readonly property color bodyColor: hex(look.body) || "#ece6d8"
    readonly property color ink: light(bodyColor) ? "#2a2622" : "#f1ece2"
    readonly property color accent: hex(look.accent) && hex(look.accent) !== hex(look.body) ? look.accent
        : (({ comp: "#3d6fd6", od_ds: "#e8642c", fx1: "#7b3fd1", fx2: "#1f9d6b", chorus: "#2f8fd0", pedal_fx: "#c0392b", accel_fx: "#d4a017" })[block.id] || theme.accent)

    implicitWidth: knobs.length > 6 ? 430 : 330
    implicitHeight: knobs.length > 4 ? 560 : 470

    Rectangle { x: -9; y: parent.height * 0.54; width: 10; height: 46; radius: 4; color: "#1a1918" }
    Rectangle { x: parent.width - 1; y: parent.height * 0.54; width: 10; height: 46; radius: 4; color: "#1a1918" }
    Rectangle { x: parent.width / 2 - 24; y: -8; width: 48; height: 9; radius: 4; color: "#1a1918" }

    Rectangle {
        anchors.fill: parent; radius: 18
        gradient: Gradient { GradientStop { position: 0; color: Qt.lighter(stomp.bodyColor, 1.06) } GradientStop { position: 1; color: Qt.darker(stomp.bodyColor, 1.06) } }

        Canvas {
            renderStrategy: Canvas.Threaded // drawn off the UI thread
            anchors.fill: parent
            onPaint: {
                const ctx = getContext("2d"); ctx.reset()
                ctx.strokeStyle = "#222a2622"; ctx.fillStyle = "#222a2622"; ctx.lineWidth = 1
                const sx = width / 300, sy = height / 420
                const path = pts => { ctx.beginPath(); ctx.moveTo(pts[0] * sx, pts[1] * sy); for (let i = 2; i < pts.length; i += 2) ctx.lineTo(pts[i] * sx, pts[i + 1] * sy); ctx.stroke() }
                path([40, 120, 40, 200, 120, 200, 120, 240, 200, 240, 200, 180, 260, 180, 260, 300])
                path([150, 260, 150, 330, 90, 330, 90, 360])
                path([200, 300, 230, 300, 230, 350, 170, 350])
                path([120, 270, 125, 264, 130, 276, 135, 264, 140, 276, 145, 264, 150, 270])
                path([190, 310, 190, 346, 220, 328, 190, 310])
                path([60, 300, 100, 300]); path([60, 300, 60, 340]); path([54, 340, 66, 340]); path([57, 344, 63, 344])
                for (const p of [[120, 240], [200, 300], [150, 260], [40, 200]]) { ctx.beginPath(); ctx.arc(p[0] * sx, p[1] * sy, 2.2, 0, Math.PI * 2); ctx.fill() }
            }
        }

        Grid {
            id: knobs
            anchors.horizontalCenter: parent.horizontalCenter
            y: 26
            columns: stomp.knobs.length <= 3 ? Math.max(1, stomp.knobs.length) : stomp.knobs.length === 4 ? 2 : stomp.knobs.length <= 6 ? 3 : 4
            columnSpacing: columns >= 3 ? 4 : 22
            rowSpacing: 6
            Repeater {
                model: stomp.knobs
                Knob { source: stomp.source; blockId: stomp.block.id; param: modelData; size: stomp.knobs.length > 6 ? 70 : 78; body: "accent"; scaleStyle: "ticks"; accentColor: stomp.accent; ink: stomp.ink }
            }
        }

        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: led.top; anchors.bottomMargin: 16
            spacing: 2
            Text { anchors.horizontalCenter: parent.horizontalCenter; text: stomp.block.type || stomp.block.title; color: stomp.ink; font.family: Pal.ui; font.weight: Font.Bold; font.pixelSize: (stomp.block.type || "").length > 10 ? 26 : 34; font.letterSpacing: -1 }
            Text { anchors.horizontalCenter: parent.horizontalCenter; text: (stomp.block.type ? stomp.block.title : stomp.block.label).toUpperCase(); color: stomp.accent; font.family: Pal.label; font.weight: Font.DemiBold; font.pixelSize: 11; font.letterSpacing: 2 }
        }
        Row {
            id: led
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: foot.top; anchors.bottomMargin: 12
            spacing: 8
            Rectangle { width: 10; height: 10; radius: 5; color: stomp.on ? Pal.red : "#5a1c1c"; anchors.verticalCenter: parent.verticalCenter }
            Text { text: "ON"; color: stomp.ink; font.family: Pal.label; font.pixelSize: 11; font.letterSpacing: 1.6 }
        }
        Rectangle {
            id: foot
            width: 82; height: 82; radius: 41
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom; anchors.bottomMargin: 22
            color: "#d9d6cf"
            Rectangle {
                anchors.centerIn: parent; width: 48; height: 48; radius: 24
                scale: footArea.pressed ? 0.95 : 1
                gradient: Gradient { GradientStop { position: 0; color: "#ffffff" } GradientStop { position: 0.5; color: "#bdbcb8" } GradientStop { position: 1; color: "#6d6c68" } }
                border.color: "#8a8985"; border.width: 2
            }
            MouseArea { id: footArea; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: stomp.source.toggle(stomp.block.id) }
            Press { tabStop: stomp.source === patch; role: Accessible.CheckBox; name: (stomp.block.title || "") + " ON"; checkable: true; checked: stomp.source.isOn(stomp.block.id); ringRadius: 10; onActivated: stomp.source.toggle(stomp.block.id) }
        }
    }
}
