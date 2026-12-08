import QtQuick
import QtQuick.Layouts

// Current patch card and device facts (rounded info blocks reference).
Flickable {
    id: side
    contentHeight: col.height + 24
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    readonly property bool connected: device.state === "connected"
    signal openSlot(int index)
    signal restoreRequested()

    component Fact: Rectangle {
        property string label
        property string value
        property color tone: Pal.taupe
        Layout.fillWidth: true
        implicitHeight: 54
        radius: 14
        color: tone
        Column {
            x: 12; anchors.verticalCenter: parent.verticalCenter; width: parent.width - 24; spacing: 1
            Text { Accessible.role: Accessible.StaticText; Accessible.name: text; text: label; color: Pal.ink; opacity: 0.75; font.family: Pal.ui; font.pixelSize: 12; font.weight: Font.Medium }
            Text { Accessible.role: Accessible.StaticText; Accessible.name: text; text: value || "—"; width: parent.width; elide: Text.ElideRight; color: Pal.ink; font.family: Pal.ui; font.pixelSize: 16; font.weight: Font.DemiBold }
        }
    }

    Column {
        id: col
        x: 14; y: 14; width: side.width - 28; spacing: 12

        Rectangle {
            id: card
            width: parent.width; height: 232; radius: 22; color: Pal.cream
            Text { Accessible.role: Accessible.StaticText; Accessible.name: text; x: 18; y: 16; text: qsTr("ON THE GT-1 NOW"); color: Pal.inkMuted; font.family: Pal.label; font.weight: Font.DemiBold; font.pixelSize: 12; font.letterSpacing: 1.9 }
            Rectangle {
                anchors.right: parent.right; anchors.rightMargin: 14; y: 12
                width: liveRow.width + 18; height: 22; radius: 11
                color: side.connected ? theme.accent : Pal.cream2
                Row {
                    id: liveRow; anchors.centerIn: parent; spacing: 6
                    Rectangle { width: 6; height: 6; radius: 3; anchors.verticalCenter: parent.verticalCenter; color: side.connected ? theme.accentForeground : "#8a8274"
                        SequentialAnimation on opacity { running: side.connected; loops: Animation.Infinite; NumberAnimation { to: 0.2; duration: 700 } NumberAnimation { to: 1; duration: 700 } } }
                    Text { Accessible.role: Accessible.StaticText; Accessible.name: text; text: qsTr("LIVE"); color: side.connected ? theme.accentForeground : "#8a8274"; font.family: Pal.label; font.weight: Font.DemiBold; font.pixelSize: 11; font.letterSpacing: 1.5 }
                }
            }
            // Slot, name in large type, then the whole name: the large one
            // may be cut. GT-1 names are at most 16 characters.
            Column {
                x: 18; y: 44; width: parent.width - 36; spacing: 2
                readonly property int big: side.width < 260 ? 28 : 34
                Text {
                    Accessible.role: Accessible.StaticText; Accessible.name: text
                    visible: device.patchName !== "" && device.patchSlot !== ""
                    text: device.patchSlot
                    color: theme.accent
                    font.family: Pal.ui; font.weight: Font.Bold; font.pixelSize: parent.big; font.letterSpacing: -1
                }
                Text {
                    Accessible.role: Accessible.StaticText; Accessible.name: text
                    width: parent.width
                    text: device.patchName || (device.state === "searching" ? qsTr("Looking for the GT-1…") : "—")
                    elide: Text.ElideRight; maximumLineCount: 1
                    color: device.patchName ? Pal.ink : "#8a8274"
                    font.family: Pal.ui; font.weight: device.patchName ? Font.Bold : Font.Medium
                    font.pixelSize: device.patchName ? parent.big : 20; font.letterSpacing: -1
                }
                Text {
                    Accessible.role: Accessible.StaticText; Accessible.name: text
                    visible: device.patchName !== ""
                    width: parent.width; topPadding: 4
                    text: device.patchName
                    elide: Text.ElideRight
                    color: Pal.ink; font.family: Pal.mono; font.pixelSize: side.width < 260 ? 13 : 15; font.weight: Font.DemiBold
                }
            }
            Text { Accessible.role: Accessible.StaticText; Accessible.name: text; x: 18; anchors.bottom: parent.bottom; anchors.bottomMargin: 22; text: "TEMP · " + device.patchAddress; color: Pal.inkMuted; font.family: Pal.mono; font.pixelSize: 11 }
            Rectangle {
                anchors.right: parent.right; anchors.rightMargin: 14; anchors.bottom: parent.bottom; anchors.bottomMargin: 14
                width: reread.width + 28; height: 32; radius: 16
                color: side.connected ? Pal.ink : "#22000000"
                Text { id: reread; anchors.centerIn: parent; text: qsTr("Reread"); color: Pal.cream; font.family: Pal.ui; font.pixelSize: 13 }
                MouseArea { anchors.fill: parent; enabled: side.connected; cursorShape: Qt.PointingHandCursor; onClicked: device.refreshPatch() }
                Press { name: qsTr("Reread"); enabled: side.connected; onActivated: device.refreshPatch() }
            }
            SequentialAnimation {
                id: flash
                ColorAnimation { target: card; property: "border.color"; to: theme.accent; duration: 0 }
                PropertyAction { target: card; property: "border.width"; value: 4 }
                PauseAnimation { duration: 120 }
                NumberAnimation { target: card; property: "border.width"; to: 0; duration: 600 }
            }
            Connections { target: device; property string last: ""; function onChanged() { if (device.patchName && last && device.patchName !== last) flash.restart(); last = device.patchName } }
        }

        SectionLabel { text: qsTr("Device") }
        GridLayout {
            width: parent.width; columns: 2; columnSpacing: 6; rowSpacing: 6
            Fact { Layout.columnSpan: 2; label: qsTr("Model ID"); value: device.modelId; tone: Pal.cream2 }
            Fact { label: qsTr("Device ID"); value: device.deviceId }
            Fact { label: qsTr("Family"); value: device.family }
            Fact { Layout.columnSpan: 2; label: qsTr("Port"); value: device.portName; tone: Pal.amber }
            Fact { Layout.columnSpan: 2; label: qsTr("Firmware"); value: device.firmware }
        }

        Item {
            width: parent.width; height: usrLabel.height
            SectionLabel { id: usrLabel; text: qsTr("User patches") }
            Text {
                Accessible.role: Accessible.StaticText; Accessible.name: text
                visible: pedal.available
                anchors.right: parent.right; anchors.verticalCenter: usrLabel.verticalCenter
                text: qsTr("Restore a backup…"); color: theme.accent
                font.family: Pal.ui; font.pixelSize: 12; font.underline: restoreHover.hovered
                HoverHandler { id: restoreHover; cursorShape: Qt.PointingHandCursor }
                TapHandler { enabled: !pedal.busy; onTapped: side.restoreRequested() }
                Press { name: qsTr("Restore a backup…"); enabled: pedal.available && !pedal.busy; onActivated: side.restoreRequested() }
            }
        }
        Text {
            Accessible.role: Accessible.StaticText; Accessible.name: text
            visible: !side.connected
            width: parent.width; wrapMode: Text.Wrap
            text: qsTr("Connect the GT-1 to see its patches.")
            color: Pal.muted; font.family: Pal.ui; font.pixelSize: 13
        }
        Text {
            Accessible.role: Accessible.StaticText; Accessible.name: text
            visible: side.connected
            width: parent.width; wrapMode: Text.Wrap
            text: pedal.available ? qsTr("Click a patch to open it in the editor and play it on the GT-1.") : qsTr("Reading the patch names…")
            color: Pal.muted; font.family: Pal.ui; font.pixelSize: 12
        }
        Column {
            id: slotList
            // One Tab stop; the arrows move between the patches (see Press).
            property int focusIndex: 0
            readonly property int count: pedal.userSlots.length
            visible: side.connected
            width: parent.width
            spacing: 1
            Accessible.role: Accessible.List
            Accessible.name: qsTr("User patches")
            Repeater {
                model: pedal.userSlots
                Rectangle {
                    id: slotRow
                    required property var modelData
                    required property int index
                    property alias press: slotPress
                    width: col.width; height: 30; radius: 8
                    color: slotHover.hovered && pedal.available ? "#262421" : "transparent"
                    Text { x: 10; anchors.verticalCenter: parent.verticalCenter; text: modelData.label; color: Pal.faint; font.family: Pal.mono; font.pixelSize: 11 }
                    Text {
                        Accessible.role: Accessible.StaticText; Accessible.name: text
                        x: 48; anchors.verticalCenter: parent.verticalCenter; width: parent.width - 56; elide: Text.ElideRight
                        text: modelData.name || "…"
                        color: modelData.name === device.patchName && modelData.name !== "" ? theme.accent : Pal.text
                        font.family: Pal.label; font.weight: Font.DemiBold; font.pixelSize: 13; font.letterSpacing: 0.8
                    }
                    HoverHandler { id: slotHover; cursorShape: pedal.available ? Qt.PointingHandCursor : Qt.ArrowCursor }
                    TapHandler { enabled: pedal.available && !pedal.busy; onTapped: side.openSlot(modelData.index) }
                    Press {
                        id: slotPress
                        container: slotList; index: slotRow.index
                        role: Accessible.ListItem
                        name: slotRow.modelData.label + " " + (slotRow.modelData.name || "")
                        selected: slotRow.modelData.name === device.patchName && slotRow.modelData.name !== ""
                        onActivated: if (pedal.available && !pedal.busy) side.openSlot(slotRow.modelData.index)
                    }
                }
            }
        }
    }
}
