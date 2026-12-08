// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQuick.Controls

// Who made the editor, why it exists, what it is built with and its license.
Item {
    Rectangle {
        anchors.fill: parent
        anchors.margins: 18
        radius: 22; color: Pal.cream
        KeyScroll { target: creditsFlick; name: qsTr("Credits") }
        Flickable {
            id: creditsFlick
            anchors.fill: parent
            contentHeight: credits.height + 48
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            ScrollBar.vertical: ScrollBar {}
            Column {
                id: credits
                width: Math.min(760, parent.width - 56); x: (parent.width - width) / 2; y: 32; spacing: 14
                Text { Accessible.role: Accessible.StaticText; Accessible.name: text; text: qsTr("Credits"); color: Pal.ink; font.family: Pal.ui; font.weight: Font.Bold; font.pixelSize: 24; font.letterSpacing: -0.5 }

                SectionLabel { text: qsTr("Created by"); color: Pal.inkMuted; topPadding: 4 }
                Column {
                    width: credits.width; spacing: 2
                    Text { Accessible.role: Accessible.StaticText; Accessible.name: text; width: parent.width; wrapMode: Text.WordWrap; text: "Daniel Michelon De Carli"; color: Pal.ink; font.family: Pal.ui; font.weight: Font.Bold; font.pixelSize: 20 }
                    Text { Accessible.role: Accessible.StaticText; Accessible.name: text; width: parent.width; wrapMode: Text.WordWrap; text: qsTr("Guitarist, designer, architect and computer scientist"); color: Pal.inkMuted; font.family: Pal.ui; font.pixelSize: 15 }
                }

                SectionLabel { text: qsTr("Why this editor exists"); color: Pal.inkMuted; topPadding: 10 }
                Repeater {
                    model: [
                        qsTr("GT-1 Editor started as a personal need. The GT-1 is a great pedal: small, with real sound and plenty of features. The software that comes with it falls behind. In my experience it only ran on Windows, it was slow and its interface was confusing, so editing a tone became a chore."),
                        qsTr("So I brought what I do together: design for a clear interface, guitar to know what matters when you play, and computer science to make it all work well on any system."),
                        qsTr("Something else was missing too: knowing how to build the tone of a song. That is why the editor comes with a song library that shows, block by block, how to set up the signal chain to get close to the original sound."),
                        qsTr("The goal is to give guitarists a modern, good-looking and easy editor for BOSS pedals, on any system. The GT-1 is the first. Other BOSS models can follow, but each one has to be tested on the real hardware first.")
                    ]
                    Text { Accessible.role: Accessible.StaticText; Accessible.name: text; width: credits.width; wrapMode: Text.WordWrap; text: modelData; color: Pal.ink; font.family: Pal.ui; font.pixelSize: 15; lineHeight: 1.2 }
                }

                SectionLabel { text: qsTr("Built with"); color: Pal.inkMuted; topPadding: 10 }
                Repeater {
                    model: [
                        qsTr("Qt (Qt Quick and C++), by The Qt Company and contributors"),
                        qsTr("RtMidi, by Gary P. Scavone (MIT license)"),
                        qsTr("Space Grotesk, Barlow Condensed and IBM Plex Mono fonts (SIL Open Font License)"),
                        qsTr("Theme and translation classes from Omacut and Monologue, by David Heinemeier Hansson (MIT license)"),
                        qsTr("Protocol facts checked against FxFloorBoard and other open projects, cited in the source code")
                    ]
                    Text { width: credits.width; wrapMode: Text.WordWrap; text: "·  " + modelData; color: Pal.ink; font.family: Pal.ui; font.pixelSize: 14; lineHeight: 1.15 }
                }

                SectionLabel { text: qsTr("License"); color: Pal.inkMuted; topPadding: 10 }
                Text {
                    Accessible.role: Accessible.StaticText; Accessible.name: text
                    width: credits.width; wrapMode: Text.WordWrap; lineHeight: 1.15
                    text: qsTr("Free software under the GNU GPL 3.0 or later. An independent, unofficial project, not affiliated with BOSS or Roland. BOSS and GT-1 are trademarks of Roland Corporation.")
                    color: Pal.ink; font.family: Pal.ui; font.pixelSize: 14
                }
                Text {
                    Accessible.role: Accessible.StaticText; Accessible.name: text
                    text: qsTr("Source code on GitHub") + "  ↗"
                    color: Qt.darker(theme.accent, 1.35); font.family: Pal.ui; font.pixelSize: 14; font.weight: Font.DemiBold
                    font.underline: sourceHover.hovered
                    HoverHandler { id: sourceHover; cursorShape: Qt.PointingHandCursor }
                    TapHandler { onTapped: Qt.openUrlExternally("https://github.com/danielcarli/gt1-editor") }
                    Press { role: Accessible.Link; name: qsTr("Source code on GitHub"); ringColor: Pal.ink; onActivated: Qt.openUrlExternally("https://github.com/danielcarli/gt1-editor") }
                }
                Text { Accessible.role: Accessible.StaticText; Accessible.name: text; text: "GT-1 Editor " + Qt.application.version; color: Pal.inkMuted; font.family: Pal.mono; font.pixelSize: 12; topPadding: 6 }
            }
        }
    }
}
