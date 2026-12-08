import QtQuick

// Big value of the focused parameter and a slider for every parameter of the
// selected block (rounded info blocks reference).
Column {
    id: readout
    spacing: 10
    readonly property var block: { patch.revision; return patch.block(patch.focusBlock) }
    readonly property var param: {
        const ps = block.params || []
        for (const p of ps) if (p.id === patch.focusParam) return p
        return ps.length ? ps[0] : ({ label: "", min: 0, max: 1, unit: "" })
    }
    readonly property int value: { patch.revision; return patch.value(patch.focusBlock, param.id) }
    // The sliders' list changes only with the block or its type: rebuilt on
    // every value change, a slider would be destroyed in the middle of a drag.
    property var rows: []
    property string rowsKey: ""
    function refreshRows() {
        const ps = patch.block(patch.selected).params || []
        const key = patch.selected + "|" + ps.map(p => p.id + ":" + p.min + ":" + p.max + ":" + p.label).join(",")
        if (key === rowsKey) return
        rowsKey = key
        rows = ps
    }
    Connections {
        target: patch
        function onRevisionChanged() { readout.refreshRows() }
        function onSelectedChanged() { readout.refreshRows() }
    }
    Component.onCompleted: refreshRows()

    Rectangle {
        width: parent.width; height: big.height + 52; radius: 22; color: Pal.cream
        Text {
            x: 18; y: 16
            text: (readout.block.title + " · " + readout.param.label).toUpperCase()
            color: Pal.inkMuted; font.family: Pal.label; font.weight: Font.DemiBold; font.pixelSize: 12; font.letterSpacing: 1.7
            width: parent.width - 36; elide: Text.ElideRight
        }
        Row {
            x: 16; y: 36; spacing: 6
            Text { id: big; width: Math.min(implicitWidth, readout.width - 60); fontSizeMode: Text.HorizontalFit; minimumPixelSize: 22; text: patch.format(patch.focusBlock, readout.param.id, readout.value); color: Pal.ink; font.family: Pal.ui; font.weight: Font.DemiBold; font.pixelSize: readout.width < 230 ? 60 : 80; font.letterSpacing: isNaN(Number(text)) ? -1 : -4 }
            Text { text: readout.param.unit || ""; color: theme.accent; font.family: Pal.ui; font.weight: Font.DemiBold; font.pixelSize: 18; anchors.baseline: big.baseline }
        }
    }
    Rectangle {
        width: parent.width; height: readout.height - y; radius: 22; color: Pal.panel; border.color: Pal.lineSoft
        clip: true
        Flickable {
            anchors.fill: parent
            contentHeight: paramCol.height + 28
            boundsBehavior: Flickable.StopAtBounds
        Column {
            id: paramCol
            x: 16; y: 14; width: parent.width - 32; spacing: 2
            SectionLabel { text: qsTr("Parameters"); bottomPadding: 6 }
            Repeater {
                model: readout.rows
                // One parameter: a slider with a handle to drag. Click or drag
                // the bar to set it; it then takes the keyboard, and the arrows
                // work as on the knobs (Shift: x10, Home/End: ends). Double
                // click: back to the default.
                Item {
                    id: row
                    width: parent.width; height: readout.height < 340 ? 24 : 28
                    readonly property int v: { patch.revision; return patch.value(patch.selected, modelData.id) }
                    readonly property real norm: modelData.max > modelData.min ? (v - modelData.min) / (modelData.max - modelData.min) : 0
                    readonly property bool focused: patch.focusBlock === patch.selected && patch.focusParam === modelData.id
                    readonly property bool dragging: slideArea.pressed
                    activeFocusOnTab: true
                    Accessible.role: Accessible.Slider
                    Accessible.name: modelData.label
                    Accessible.description: patch.format(patch.selected, modelData.id, row.v)
                    Accessible.focusable: true
                    // Read as the control's value and range.
                    readonly property int value: v
                    readonly property int from: modelData.min
                    readonly property int to: modelData.max
                    readonly property int stepSize: 1
                    readonly property int minimumValue: from
                    readonly property int maximumValue: to
                    function setTo(raw) { patch.setValue(patch.selected, modelData.id, Math.max(modelData.min, Math.min(modelData.max, raw))) }
                    function step(n) { setTo(v + n) }
                    onActiveFocusChanged: if (activeFocus) patch.focus(patch.selected, modelData.id)
                    Keys.onPressed: event => {
                        const s = Math.max(1, Math.round((modelData.max - modelData.min) / 100)) * ((event.modifiers & Qt.ShiftModifier) ? 10 : 1)
                        if (event.key === Qt.Key_Up || event.key === Qt.Key_Right) row.step(s)
                        else if (event.key === Qt.Key_Down || event.key === Qt.Key_Left) row.step(-s)
                        else if (event.key === Qt.Key_Home) row.setTo(modelData.min)
                        else if (event.key === Qt.Key_End) row.setTo(modelData.max)
                        else return
                        event.accepted = true
                    }

                    MouseArea { anchors.fill: parent; onClicked: { row.forceActiveFocus(); patch.focus(patch.selected, modelData.id) } }
                    Text { width: 76; anchors.verticalCenter: parent.verticalCenter; text: modelData.label.toUpperCase(); elide: Text.ElideRight; color: row.focused ? Pal.text : Pal.muted; font.family: Pal.label; font.weight: Font.DemiBold; font.pixelSize: 13; font.letterSpacing: 0.8 }
                    Rectangle {
                        id: track
                        x: 84; width: parent.width - 84 - 50; height: 6; radius: 3; anchors.verticalCenter: parent.verticalCenter; color: "#12ffffff"
                        Rectangle { width: Math.max(height, parent.width * row.norm); height: parent.height; radius: 3; color: row.focused ? theme.accent : Pal.taupe }
                        // The handle.
                        Rectangle {
                            readonly property real size: row.dragging ? 16 : (slideArea.containsMouse || row.activeFocus ? 14 : 12)
                            width: size; height: size; radius: size / 2
                            x: track.width * row.norm - size / 2
                            anchors.verticalCenter: parent.verticalCenter
                            color: row.focused ? Pal.cream : Pal.taupe
                            border.width: row.activeFocus || row.dragging ? 2 : 0
                            border.color: theme.accent
                            Behavior on width { NumberAnimation { duration: 90 } }
                        }
                        MouseArea {
                            id: slideArea
                            anchors.fill: parent
                            anchors.topMargin: -9; anchors.bottomMargin: -9; anchors.leftMargin: -8; anchors.rightMargin: -8
                            hoverEnabled: true
                            preventStealing: true // the list scrolls; a drag here moves the handle
                            cursorShape: pressed ? Qt.ClosedHandCursor : Qt.PointingHandCursor
                            function setFrom(mx) {
                                const p = Math.min(1, Math.max(0, (mx - 8) / track.width))
                                row.setTo(Math.round(modelData.min + p * (modelData.max - modelData.min)))
                            }
                            onPressed: mouse => { row.forceActiveFocus(); setFrom(mouse.x) }
                            onPositionChanged: mouse => { if (pressed) setFrom(mouse.x) }
                            onDoubleClicked: patch.reset(patch.selected, modelData.id)
                        }
                    }
                    Text { anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; text: patch.format(patch.selected, modelData.id, row.v); color: row.focused ? Pal.text : Pal.muted; font.family: Pal.mono; font.pixelSize: 12 }
                }
            }
        }
    }
    }
}
