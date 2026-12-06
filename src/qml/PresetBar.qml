// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQuick.Controls

// The preset being edited: name (16 characters, as on the GT-1 display), an
// unsaved-changes dot, and New / Open / Save / Save as.
Rectangle {
    id: bar
    signal newRequested()
    signal openRequested()
    signal saveRequested()
    signal saveAsRequested()
    signal writeRequested()

    implicitHeight: 52
    radius: 16
    color: Pal.panel
    border.color: Pal.lineSoft

    component BarButton: Rectangle {
        id: btn
        property string label
        property bool primary: false
        property bool active: true
        signal clicked()
        opacity: active ? 1 : 0.4
        width: btnText.implicitWidth + 26; height: 32; radius: 16
        color: primary ? (btnHover.hovered ? Qt.lighter(theme.accent, 1.1) : theme.accent) : (btnHover.hovered ? "#2e2b28" : "transparent")
        border.color: primary ? "transparent" : Pal.line
        Text { id: btnText; anchors.centerIn: parent; text: btn.label; color: btn.primary ? theme.accentForeground : Pal.text; font.family: Pal.ui; font.pixelSize: 13; font.weight: btn.primary ? Font.DemiBold : Font.Normal }
        HoverHandler { id: btnHover }
        MouseArea { anchors.fill: parent; enabled: btn.active; cursorShape: Qt.PointingHandCursor; onClicked: btn.clicked() }
    }

    Row {
        anchors.verticalCenter: parent.verticalCenter
        x: 16; spacing: 10
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: qsTr("PRESET"); color: Pal.muted
            font.family: Pal.label; font.weight: Font.DemiBold; font.pixelSize: 12; font.letterSpacing: 1.8
        }
        Field {
            id: nameField
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(240, bar.width * 0.24)
            text: patch.name
            placeholder: qsTr("Preset name")
            family: Pal.label; pixelSize: 17
            input.maximumLength: 16
            input.font.weight: Font.DemiBold
            input.font.letterSpacing: 1.5
            // Shown as the GT-1 will show it: accents become the plain letter
            // while typing ("á" -> "a", "ç" -> "c"), other characters "?".
            onEdited: {
                const at = input.cursorPosition
                patch.name = text
                if (text !== patch.name) {
                    text = patch.name
                    input.cursorPosition = Math.min(at, text.length)
                }
            }
            // Typing breaks the binding; follow New, Open and loaded presets.
            Connections {
                target: patch
                function onRevisionChanged() { if (!nameField.input.activeFocus) nameField.text = patch.name }
            }
        }
        Rectangle {
            visible: patch.dirty
            anchors.verticalCenter: parent.verticalCenter
            width: 8; height: 8; radius: 4; color: Pal.amber
            HoverHandler { id: dirtyHover }
            ToolTip.visible: dirtyHover.hovered
            ToolTip.text: qsTr("Unsaved changes")
        }
        Text {
            visible: patch.fileUrl.toString() !== "" && bar.width > 820
            anchors.verticalCenter: parent.verticalCenter
            text: decodeURIComponent(patch.fileUrl.toString().split("/").pop())
            color: Pal.muted; font.family: Pal.mono; font.pixelSize: 11
        }
    }
    Row {
        anchors.verticalCenter: parent.verticalCenter
        anchors.right: parent.right; anchors.rightMargin: 10
        spacing: 6
        Text {
            visible: patch.lastError !== ""
            anchors.verticalCenter: parent.verticalCenter
            text: patch.lastError; color: Pal.red; font.family: Pal.ui; font.pixelSize: 12
        }
        BarButton { label: qsTr("New"); onClicked: bar.newRequested() }
        BarButton { label: qsTr("Open…"); onClicked: bar.openRequested() }
        BarButton { visible: bar.width > 960; label: qsTr("Save as…"); onClicked: bar.saveAsRequested() }
        BarButton { label: qsTr("Save"); onClicked: bar.saveRequested() }
        BarButton {
            label: qsTr("Write to GT-1…"); primary: true
            active: pedal.available && !pedal.busy
            onClicked: bar.writeRequested()
            HoverHandler { id: writeHover }
            ToolTip.visible: writeHover.hovered && !active
            ToolTip.text: device.state === "connected" ? qsTr("Reading the patch names…") : qsTr("Connect the GT-1 to write")
        }
    }
}
