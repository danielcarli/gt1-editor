import QtQuick

// Vertical fader (soft UI kit / Braun), used by EQ and volume.
FocusScope {
    id: fader
    // The patch it shows: the edited one, or a preview (help cards).
    property var source: patch
    property string blockId
    property var param: ({ id: "", label: "", min: 0, max: 100, def: 0, unit: "" })
    property real trackHeight: 170
    property color ink: Pal.text
    property color trackColor: "#2c2a27"

    readonly property int value: { fader.source.revision; return fader.source.value(blockId, param.id) }
    readonly property real norm: (value - param.min) / (param.max - param.min)
    readonly property bool bipolar: param.min < 0
    readonly property real zero: bipolar ? (0 - param.min) / (param.max - param.min) : 0

    width: 60
    height: trackHeight + 46
    activeFocusOnTab: true
    Accessible.role: Accessible.Slider
    Accessible.name: param.label
    Accessible.description: fader.source.format(blockId, param.id, value) + (param.unit ? " " + param.unit : "")
    Accessible.focusable: true
    readonly property int from: param.min
    readonly property int to: param.max
    readonly property int stepSize: 1
    readonly property int minimumValue: from
    readonly property int maximumValue: to

    Rectangle {
        id: track
        width: 8
        height: fader.trackHeight
        radius: 4
        y: 6
        anchors.horizontalCenter: parent.horizontalCenter
        color: fader.trackColor
        Rectangle {
            visible: fader.bipolar
            x: -8; width: parent.width + 16; height: 1
            y: parent.height * (1 - fader.zero)
            color: Pal.faint
        }
        Rectangle {
            width: parent.width
            radius: 4
            color: theme.accent
            y: parent.height * (1 - Math.max(fader.norm, fader.zero))
            height: parent.height * Math.abs(fader.norm - fader.zero)
        }
        Rectangle {
            width: 34; height: 18; radius: 6
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height * (1 - fader.norm) - 9
            gradient: Gradient { GradientStop { position: 0; color: "#f4f1ea" } GradientStop { position: 1; color: "#cfc9bd" } }
            border.color: fader.activeFocus ? theme.accent : "transparent"
            border.width: 2
            Rectangle { x: 6; width: parent.width - 12; height: 2; y: 8; color: theme.accent }
        }
        MouseArea {
            anchors.fill: parent
            anchors.margins: -14
            preventStealing: true
            cursorShape: Qt.SizeVerCursor
            function setFrom(y) {
                const p = Math.min(1, Math.max(0, 1 - (y - 14) / track.height))
                fader.source.setValue(fader.blockId, fader.param.id, Math.round(fader.param.min + p * (fader.param.max - fader.param.min)))
            }
            onPressed: mouse => { fader.forceActiveFocus(); setFrom(mouse.y) }
            onPositionChanged: mouse => { if (pressed) setFrom(mouse.y) }
            onDoubleClicked: fader.source.reset(fader.blockId, fader.param.id)
        }
    }
    Text {
        id: lbl
        anchors.top: track.bottom; anchors.topMargin: 8
        anchors.horizontalCenter: parent.horizontalCenter
        text: fader.param.label
        color: fader.ink
        font.family: Pal.label; font.weight: Font.DemiBold; font.pixelSize: 13
        font.letterSpacing: 1.4; font.capitalization: Font.AllUppercase
    }
    Text {
        anchors.top: lbl.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        text: { const t = fader.source.format(fader.blockId, fader.param.id, fader.value); return isNaN(Number(t)) || !fader.param.unit ? t : t + " " + fader.param.unit }
        color: fader.ink; opacity: 0.7
        font.family: Pal.mono; font.pixelSize: 11
    }
    onActiveFocusChanged: if (activeFocus) fader.source.focus(blockId, param.id)
    Keys.onPressed: event => {
        if (event.key === Qt.Key_Up) fader.source.setValue(blockId, param.id, value + 1)
        else if (event.key === Qt.Key_Down) fader.source.setValue(blockId, param.id, value - 1)
        else return
        event.accepted = true
    }
}
