// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQuick.Controls

// The preset being edited: name (16 characters, as on the GT-1 display), an
// unsaved-changes dot, and New / Open / Save / Save as, plus saving into the
// owner's own presets (the "My presets" area of the Presets tab).
Rectangle {
    id: bar
    signal newRequested()
    signal openRequested()
    signal saveRequested()
    signal saveAsRequested()
    signal writeRequested()
    signal userPresetRequested()
    signal userPresetsShown()

    // A short note after saving into My presets.
    function showSaved(title) {
        savedNote.title = title
        savedNote.visible = true
        savedTimer.restart()
    }
    Timer { id: savedTimer; interval: 5000; onTriggered: savedNote.visible = false }

    implicitHeight: 52
    radius: 16
    color: Pal.panel
    border.color: Pal.lineSoft

    component BarButton: Rectangle {
        id: btn
        property string label
        property bool primary: false
        property bool active: true
        property string tip // read by a screen reader after the label
        signal clicked()
        opacity: active ? 1 : 0.4
        width: btnText.implicitWidth + 26; height: 32; radius: 16
        color: primary ? (btnHover.hovered ? Qt.lighter(theme.accent, 1.1) : theme.accent) : (btnHover.hovered ? "#2e2b28" : "transparent")
        border.color: primary ? "transparent" : Pal.line
        Text { id: btnText; anchors.centerIn: parent; text: btn.label; color: btn.primary ? theme.accentForeground : Pal.text; font.family: Pal.ui; font.pixelSize: 13; font.weight: btn.primary ? Font.DemiBold : Font.Normal }
        HoverHandler { id: btnHover }
        MouseArea { anchors.fill: parent; enabled: btn.active; cursorShape: Qt.PointingHandCursor; onClicked: btn.clicked() }
        Press { name: btn.label; description: btn.tip; enabled: btn.active; onActivated: btn.clicked() }
    }

    Row {
        id: nameRow
        anchors.verticalCenter: parent.verticalCenter
        x: 16; spacing: 10
        Text {
            Accessible.role: Accessible.StaticText; Accessible.name: text
            anchors.verticalCenter: parent.verticalCenter
            text: qsTr("PRESET"); color: Pal.muted
            font.family: Pal.label; font.weight: Font.DemiBold; font.pixelSize: 12; font.letterSpacing: 1.8
        }
        Field {
            id: nameField
            anchors.verticalCenter: parent.verticalCenter
            // Shrinks before it runs into the buttons.
            width: Math.max(110, Math.min(240, bar.width - buttonRow.width - 150))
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
            Accessible.role: Accessible.Indicator
            Accessible.name: qsTr("Unsaved changes")
            HoverHandler { id: dirtyHover }
            ToolTip.visible: dirtyHover.hovered
            ToolTip.text: qsTr("Unsaved changes")
        }
        Text {
            Accessible.role: Accessible.StaticText; Accessible.name: text
            visible: patch.fileUrl.toString() !== "" && !savedNote.visible && bar.width - buttonRow.width > 520
            anchors.verticalCenter: parent.verticalCenter
            text: decodeURIComponent(patch.fileUrl.toString().split("/").pop())
            color: Pal.muted; font.family: Pal.mono; font.pixelSize: 11
        }
        // "Saved in My presets · Show"
        Row {
            id: savedNote
            property string title
            visible: false
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6
            Text {
                Accessible.role: Accessible.StaticText; Accessible.name: text
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(implicitWidth, Math.max(0, bar.width - buttonRow.width - nameField.width - 200))
                elide: Text.ElideRight
                text: qsTr("Saved in My presets")
                color: Pal.green; font.family: Pal.ui; font.pixelSize: 12
            }
            Text {
                Accessible.role: Accessible.StaticText; Accessible.name: text
                anchors.verticalCenter: parent.verticalCenter
                visible: bar.width - buttonRow.width - nameField.width > 330
                text: qsTr("Show"); color: theme.accent; font.family: Pal.ui; font.pixelSize: 12; font.underline: showHover.hovered
                HoverHandler { id: showHover; cursorShape: Qt.PointingHandCursor }
                TapHandler { onTapped: { savedNote.visible = false; bar.userPresetsShown() } }
                Press { role: Accessible.Link; name: qsTr("Saved in My presets") + ": " + qsTr("Show"); onActivated: { savedNote.visible = false; bar.userPresetsShown() } }
            }
        }
    }
    Row {
        id: buttonRow
        anchors.verticalCenter: parent.verticalCenter
        anchors.right: parent.right; anchors.rightMargin: 10
        spacing: 6
        Text {
            Accessible.role: Accessible.StaticText; Accessible.name: text
            visible: patch.lastError !== ""
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, 260); elide: Text.ElideRight
            text: patch.lastError; color: Pal.red; font.family: Pal.ui; font.pixelSize: 12
        }
        BarButton { label: qsTr("New"); onClicked: bar.newRequested() }
        BarButton { label: qsTr("Open…"); onClicked: bar.openRequested() }
        BarButton { visible: bar.width > 960; label: qsTr("Save as…"); onClicked: bar.saveAsRequested() }
        BarButton { label: qsTr("Save"); onClicked: bar.saveRequested() }
        // Into the owner's library (the My presets tab).
        BarButton {
            label: bar.width > 1000 ? qsTr("Save to My presets…") : qsTr("My presets +")
            onClicked: bar.userPresetRequested()
            tip: qsTr("Keep this patch in your own preset library (the My presets tab)")
            HoverHandler { id: userHover }
            ToolTip.visible: userHover.hovered
            ToolTip.delay: 500
            ToolTip.text: qsTr("Keep this patch in your own preset library (the My presets tab)")
        }
        BarButton {
            label: qsTr("Write to GT-1…"); primary: true
            active: pedal.available && !pedal.busy
            onClicked: bar.writeRequested()
            tip: active ? "" : (device.state === "connected" ? qsTr("Reading the patch names…") : qsTr("Connect the GT-1 to write"))
            HoverHandler { id: writeHover }
            ToolTip.visible: writeHover.hovered && !active
            ToolTip.text: device.state === "connected" ? qsTr("Reading the patch names…") : qsTr("Connect the GT-1 to write")
        }
    }
}
