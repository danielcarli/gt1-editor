import QtQuick

// Big value of the focused parameter and bars for every parameter of the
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
                model: { patch.revision; return patch.block(patch.selected).params }
                Item {
                    width: parent.width; height: readout.height < 340 ? 24 : 28
                    readonly property int v: { patch.revision; return patch.value(patch.selected, modelData.id) }
                    readonly property bool focused: patch.focusBlock === patch.selected && patch.focusParam === modelData.id
                    Text { width: 76; anchors.verticalCenter: parent.verticalCenter; text: modelData.label.toUpperCase(); elide: Text.ElideRight; color: focused ? Pal.text : Pal.muted; font.family: Pal.label; font.weight: Font.DemiBold; font.pixelSize: 13; font.letterSpacing: 0.8 }
                    Rectangle {
                        x: 84; width: parent.width - 84 - 44; height: 6; radius: 3; anchors.verticalCenter: parent.verticalCenter; color: "#12ffffff"
                        Rectangle { width: parent.width * (v - modelData.min) / (modelData.max - modelData.min); height: parent.height; radius: 3; color: focused ? theme.accent : Pal.taupe }
                    }
                    Text { anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; text: patch.format(patch.selected, modelData.id, v); color: focused ? Pal.text : Pal.muted; font.family: Pal.mono; font.pixelSize: 12 }
                    MouseArea { anchors.fill: parent; onClicked: patch.focus(patch.selected, modelData.id) }
                }
            }
        }
    }
    }
}
