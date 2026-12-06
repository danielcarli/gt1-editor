import QtQuick
import ".."

// Foot volume as a tall level gauge (Navigator "energy level" reference).
Item {
    id: vol
    // The patch it shows: the edited one, or a preview (help cards).
    property var source: patch
    property var block
    readonly property var volumeParam: block.params[0]
    readonly property int value: { vol.source.revision; return vol.source.value(block.id, volumeParam.id) }

    implicitWidth: 420
    implicitHeight: 360

    Rectangle {
        anchors.fill: parent; radius: 22; color: Pal.cream
        Row {
            anchors.centerIn: parent; spacing: 36
            Column {
                anchors.verticalCenter: parent.verticalCenter; spacing: 4
                Repeater {
                    model: 24
                    Rectangle {
                        width: 36; height: 7; radius: 2
                        readonly property bool lit: 24 - index <= Math.round(vol.value / vol.volumeParam.max * 24)
                        color: !lit ? "#d3cbb9" : index < 4 ? theme.accent : Pal.ink
                    }
                }
            }
            Fader { source: vol.source; blockId: vol.block.id; param: vol.volumeParam; trackHeight: 240; ink: Pal.ink; trackColor: "#cfc7b5"; anchors.verticalCenter: parent.verticalCenter }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                width: 150; horizontalAlignment: Text.AlignRight
                text: vol.value; color: Pal.ink
                font.family: Pal.ui; font.weight: Font.Light; font.pixelSize: 96; font.letterSpacing: -4
            }
        }
    }
}
