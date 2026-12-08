// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQuick.Controls

// Opened from the version in the status bar: checks GitHub for a newer
// release and installs it from here (see Updater).
Popup {
    id: pop
    width: 340
    padding: 20
    focus: true
    closePolicy: busy ? Popup.NoAutoClose : Popup.CloseOnEscape | Popup.CloseOnPressOutside
    readonly property string st: updater.state
    readonly property bool busy: st === "checking" || st === "downloading" || st === "installing"
    onOpened: if (st === "idle" || st === "current" || st === "none" || st === "error") updater.check()
    onClosed: updater.reset()

    background: Rectangle { radius: 18; color: Pal.cream; border.color: Pal.cream2 }

    component Btn: Rectangle {
        id: b
        property string label
        property bool primary: false
        signal clicked()
        implicitWidth: t.implicitWidth + 28; implicitHeight: 36; radius: 18
        color: primary ? "#1d1c1a" : (h.hovered ? "#14000000" : "transparent")
        border.color: primary ? "transparent" : "#33000000"
        Text { id: t; anchors.centerIn: parent; text: b.label; color: b.primary ? Pal.cream : Pal.ink; font.family: Pal.ui; font.pixelSize: 13; font.weight: Font.DemiBold }
        HoverHandler { id: h; cursorShape: Qt.PointingHandCursor }
        TapHandler { onTapped: b.clicked() }
        Press { name: b.label; ringColor: Pal.ink; onActivated: b.clicked() }
    }

    contentItem: Column {
        spacing: 12
        Text {
            Accessible.role: Accessible.StaticText; Accessible.name: text
            text: qsTr("GT-1 Editor %1").arg(Qt.application.version)
            color: Pal.ink; font.family: Pal.ui; font.weight: Font.Bold; font.pixelSize: 17
        }
        Text {
            Accessible.role: Accessible.StaticText; Accessible.name: text
            width: parent.width; wrapMode: Text.WordWrap; lineHeight: 1.15
            color: pop.st === "error" ? "#b8432f" : Pal.ink; font.family: Pal.ui; font.pixelSize: 13
            // Read out as the check and the download go on.
            onTextChanged: () => { if (pop.opened && text !== "") Accessible.announce(text) }
            text: ({
                idle: "",
                checking: qsTr("Looking for a new version…"),
                current: qsTr("You have the latest version."),
                none: qsTr("No version has been published yet."),
                available: updater.canInstall ? qsTr("Version %1 is available.").arg(updater.latest)
                                              : qsTr("Version %1 is available. Download it from the release page.").arg(updater.latest),
                downloading: qsTr("Downloading version %1…").arg(updater.latest),
                installing: updater.kind === "windows" ? qsTr("The installer is running. The editor will open again when it finishes.")
                                                       : qsTr("Installing. Type your password if the system asks for it."),
                installed: qsTr("Version %1 is installed. Restart the editor to use it.").arg(updater.latest),
                opened: qsTr("The disk image is open: drag GT-1 Editor to Applications, replacing the old one, and open it again."),
                error: qsTr("Could not update: %1").arg(updater.error)
            })[pop.st] || ""
        }
        // Download progress
        Rectangle {
            visible: pop.st === "downloading"
            width: parent.width; height: 6; radius: 3; color: "#22000000"
            Rectangle { width: parent.width * updater.progress; height: parent.height; radius: 3; color: "#1d1c1a" }
        }
        // If installing failed on Linux, the same thing by hand.
        Text {
            Accessible.role: Accessible.StaticText; Accessible.name: text
            visible: pop.st === "error" && updater.command !== ""
            width: parent.width; wrapMode: Text.WrapAnywhere
            text: qsTr("In a terminal:") + "\n" + updater.command
            color: Pal.inkMuted; font.family: Pal.mono; font.pixelSize: 11
        }
        Row {
            anchors.right: parent.right
            spacing: 8
            Btn {
                visible: pop.st === "available" || pop.st === "error" || pop.st === "current"
                label: qsTr("Release notes")
                onClicked: updater.openReleasePage()
            }
            Btn {
                visible: pop.st === "downloading"
                label: qsTr("Cancel")
                onClicked: updater.cancel()
            }
            Btn {
                visible: pop.st === "available" || (pop.st === "error" && updater.latest !== "")
                primary: true
                label: updater.canInstall ? qsTr("Update") : qsTr("Download")
                onClicked: updater.update()
            }
            Btn {
                visible: pop.st === "installed"
                primary: true
                label: qsTr("Restart")
                onClicked: updater.restart()
            }
            Btn {
                visible: pop.st === "none" || pop.st === "error" && updater.latest === ""
                label: qsTr("Try again")
                onClicked: updater.check()
            }
        }
    }
}
