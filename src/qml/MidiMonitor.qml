import QtQuick
import QtQuick.Controls

// SysEx traffic in hex, decoded: the main tool for reverse engineering.
Rectangle {
    id: mon
    property bool collapsed: false
    radius: 14
    color: "#101010"
    border.color: Pal.lineSoft
    readonly property bool narrow: width < 640

    component Chip: Rectangle {
        property alias text: t.text
        property bool checked: false
        property bool toggle: false
        signal clicked()
        height: 24; width: t.width + 20; radius: 12
        color: checked ? Qt.rgba(theme.accent.r, theme.accent.g, theme.accent.b, 0.15) : "transparent"
        border.color: checked ? theme.accent : Pal.line
        Text { id: t; anchors.centerIn: parent; color: parent.checked ? theme.accent : Pal.muted; font.family: Pal.ui; font.pixelSize: 12 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: parent.clicked() }
        Press { name: t.text; checkable: parent.toggle; checked: parent.checked; onActivated: parent.clicked() }
    }

    Row {
        id: head
        x: 12; y: 7; spacing: 12
        SectionLabel { text: qsTr("MIDI monitor"); anchors.verticalCenter: parent.verticalCenter }
        Text { text: qsTr("%n messages", "", device.log.count); color: Pal.faint; font.family: Pal.mono; font.pixelSize: 11; anchors.verticalCenter: parent.verticalCenter }
    }
    Row {
        anchors.right: parent.right; anchors.rightMargin: 10; y: 5; spacing: 6
        Chip { text: qsTr("Show polling"); toggle: true; checked: device.log.showBackground; onClicked: device.log.showBackground = !device.log.showBackground }
        Chip { text: qsTr("Clear"); onClicked: device.log.clear() }
        Chip { text: mon.collapsed ? qsTr("Expand") : qsTr("Collapse"); onClicked: mon.collapsed = !mon.collapsed }
    }
    Rectangle { visible: !mon.collapsed; y: 34; width: parent.width; height: 1; color: Pal.lineSoft }

    ListView {
        id: list
        visible: !mon.collapsed
        Accessible.role: Accessible.List
        Accessible.name: qsTr("MIDI monitor")
        anchors.fill: parent; anchors.topMargin: 38; anchors.bottomMargin: 4
        clip: true
        model: device.log
        boundsBehavior: Flickable.StopAtBounds
        ScrollBar.vertical: ScrollBar {}
        property bool stick: true
        onMovementEnded: stick = atYEnd
        onCountChanged: if (stick) positionViewAtEnd()
        delegate: Item {
            width: ListView.view.width; height: 20
            Accessible.role: Accessible.ListItem
            Accessible.name: time + " " + (outgoing ? "OUT" : "IN") + " " + summary
            Row {
                x: 12; spacing: 12; anchors.verticalCenter: parent.verticalCenter
                Text { width: 92; text: time; color: Pal.faint; font.family: Pal.mono; font.pixelSize: 12 }
                Text { width: 50; text: outgoing ? "→ OUT" : "← IN"; color: outgoing ? theme.accent : Pal.green; font.family: Pal.mono; font.pixelSize: 12 }
                Text { width: mon.narrow ? list.width - 200 : 330; elide: Text.ElideRight; text: summary; color: Pal.text; font.family: Pal.mono; font.pixelSize: 12 }
                Text { visible: !mon.narrow; width: list.width - 560; elide: Text.ElideRight; text: hex; color: Pal.muted; font.family: Pal.mono; font.pixelSize: 12 }
            }
        }
    }
}
