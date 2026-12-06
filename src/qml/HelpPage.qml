// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "visuals"

// Everything the GT-1 offers, in plain words: every amp, cabinet, drive and
// effect type with a drawing, the real gear behind it, what it is for and how
// it sounds (src/data/gear.json).
Item {
    id: page
    property string category: "preamp"
    property string query: ""
    property var selected: null

    readonly property var categories: [
        ["preamp", qsTr("Amps")],
        ["sp_type", qsTr("Cabinets")],
        ["od_ds", qsTr("Overdrive & distortion")],
        ["comp", qsTr("Compressors")],
        ["pedal_fx", qsTr("Wah & pedal")],
        ["fx", qsTr("Effects (FX 1 / FX 2)")],
        ["delay", qsTr("Delay")],
        ["reverb", qsTr("Reverb")],
        ["chorus", qsTr("Chorus")],
        ["accel_fx", qsTr("Accel FX")],
        ["other", qsTr("Other blocks")],
        ["names", qsTr("Names on the GT-1")],
        ["credits", qsTr("Credits")]
    ]
    readonly property bool namesPage: category === "names" && !query
    readonly property bool creditsPage: category === "credits" && !query
    // A page of text instead of the grid of types.
    readonly property bool infoPage: namesPage || creditsPage
    readonly property var shown: library.gear.filter(e => {
        const q = query.trim().toLowerCase()
        if (q) return [e.type, e.inspiredBy || "", e.summary || ""].join(" ").toLowerCase().indexOf(q) >= 0
        if (category === "other") return ["ns", "eq", "fv", "send_return"].indexOf(e.block) >= 0
        return e.block === category
    })
    function count(cat) {
        if (cat === "names" || cat === "credits") return ""
        if (cat === "other") return library.gear.filter(e => ["ns", "eq", "fv", "send_return"].indexOf(e.block) >= 0).length
        return library.gear.filter(e => e.block === cat).length
    }

    function same(a, b) { return !!a && !!b && a.block === b.block && a.type === b.type }
    onShownChanged: if (!shown.some(e => same(e, selected))) selected = shown.length ? shown[0] : null
    Component.onCompleted: selected = shown.length ? shown[0] : null

    RowLayout {
        anchors.fill: parent
        anchors.margins: 18
        spacing: 16

        // Categories
        Column {
            Layout.preferredWidth: 210
            Layout.fillHeight: true
            spacing: 4
            Text { text: qsTr("Help"); color: Pal.text; font.family: Pal.ui; font.weight: Font.Bold; font.pixelSize: 24; font.letterSpacing: -0.5; bottomPadding: 4 }
            Field {
                width: parent.width
                placeholder: qsTr("Search all types")
                onTextChanged: page.query = text
            }
            Item { width: 1; height: 6 }
            Repeater {
                model: page.categories
                Rectangle {
                    readonly property bool current: !page.query && page.category === modelData[0]
                    width: parent.width; height: 34; radius: 10
                    color: current ? Pal.cream : (catHover.hovered ? "#262421" : "transparent")
                    Text { x: 12; anchors.verticalCenter: parent.verticalCenter; width: parent.width - 50; elide: Text.ElideRight; text: modelData[1]; color: parent.current ? Pal.ink : Pal.text; font.family: Pal.ui; font.pixelSize: 13; font.weight: parent.current ? Font.DemiBold : Font.Normal }
                    Text { anchors.right: parent.right; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter; text: page.count(modelData[0]); color: parent.current ? Pal.inkMuted : Pal.faint; font.family: Pal.mono; font.pixelSize: 11 }
                    HoverHandler { id: catHover }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: page.category = modelData[0] }
                }
            }
        }

        // Cards
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 10
            Text {
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                visible: !page.infoPage
                text: qsTr("The GT-1 runs your guitar through a chain of blocks, left to right. Each block can be switched on or off, and most have types: different amps, pedals or effects. Pick a type to see what it is, what it is for and the real gear it is modelled on.")
                color: Pal.muted; font.family: Pal.ui; font.pixelSize: 13; lineHeight: 1.15
            }
            Rectangle {
                visible: page.namesPage
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 22; color: Pal.cream
                Flickable {
                    anchors.fill: parent
                    contentHeight: names.height + 48
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    ScrollBar.vertical: ScrollBar {}
                    Column {
                        id: names
                        x: 28; y: 24; width: parent.width - 56; spacing: 14
                        Text { text: qsTr("Names on the GT-1"); color: Pal.ink; font.family: Pal.ui; font.weight: Font.Bold; font.pixelSize: 24; font.letterSpacing: -0.5 }
                        Repeater {
                            model: [
                                qsTr("The GT-1 display shows patch names with up to 16 characters: plain letters, numbers and common symbols. It has no accents."),
                                qsTr("So the editor always shows a name the way the pedal will: an accented letter becomes the plain letter, and a character the pedal cannot show becomes \"?\". Upper and lower case both work."),
                                qsTr("Amp, effect and parameter names stay in English, exactly as on the pedal, whatever the language of the editor.")
                            ]
                            Text { width: names.width; wrapMode: Text.WordWrap; text: modelData; color: Pal.ink; font.family: Pal.ui; font.pixelSize: 15; lineHeight: 1.2 }
                        }
                        SectionLabel { text: qsTr("Examples"); color: Pal.inkMuted; topPadding: 6 }
                        Repeater {
                            model: ["Ação", "Ñandú", "Sonífera Ilha", "Coração Pirata", "Straße", "Café ☕", "Uma música muito comprida"]
                            Row {
                                spacing: 14
                                Text { width: 220; elide: Text.ElideRight; text: modelData; color: Pal.inkMuted; font.family: Pal.ui; font.pixelSize: 15; anchors.verticalCenter: parent.verticalCenter }
                                Text { text: "→"; color: Pal.inkMuted; font.pixelSize: 15; anchors.verticalCenter: parent.verticalCenter }
                                Rectangle {
                                    width: shown.implicitWidth + 16; height: 28; radius: 6; color: "#1d1c1a"
                                    Text { id: shown; anchors.centerIn: parent; text: patch.displayName(modelData); color: "#9fe0a0"; font.family: Pal.mono; font.pixelSize: 14 }
                                }
                            }
                        }
                        SectionLabel { text: qsTr("Symbols the pedal shows"); color: Pal.inkMuted; topPadding: 6 }
                        Text { width: names.width; wrapMode: Text.WrapAnywhere; text: "! \" # $ % & ' ( ) * + , - . / : ; < = > ? @ [ \\ ] ^ _ ` { | }"; color: Pal.ink; font.family: Pal.mono; font.pixelSize: 15 }
                    }
                }
            }
            Rectangle {
                visible: page.creditsPage
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 22; color: Pal.cream
                Flickable {
                    anchors.fill: parent
                    contentHeight: credits.height + 48
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    ScrollBar.vertical: ScrollBar {}
                    Column {
                        id: credits
                        x: 28; y: 24; width: parent.width - 56; spacing: 14
                        Text { text: qsTr("Credits"); color: Pal.ink; font.family: Pal.ui; font.weight: Font.Bold; font.pixelSize: 24; font.letterSpacing: -0.5 }

                        SectionLabel { text: qsTr("Created by"); color: Pal.inkMuted; topPadding: 4 }
                        Column {
                            width: credits.width; spacing: 2
                            Text { width: parent.width; wrapMode: Text.WordWrap; text: "Daniel Michelon De Carli"; color: Pal.ink; font.family: Pal.ui; font.weight: Font.Bold; font.pixelSize: 20 }
                            Text { width: parent.width; wrapMode: Text.WordWrap; text: qsTr("Guitarist, designer, architect and computer scientist"); color: Pal.inkMuted; font.family: Pal.ui; font.pixelSize: 15 }
                        }

                        SectionLabel { text: qsTr("Why this editor exists"); color: Pal.inkMuted; topPadding: 10 }
                        Repeater {
                            model: [
                                qsTr("GT-1 Editor started as a personal need. The GT-1 is a great pedal: small, with real sound and plenty of features. The software that comes with it falls behind. In my experience it only ran on Windows, it was slow and its interface was confusing, so editing a tone became a chore."),
                                qsTr("So I brought what I do together: design for a clear interface, guitar to know what matters when you play, and computer science to make it all work well on any system."),
                                qsTr("Something else was missing too: knowing how to build the tone of a song. That is why the editor comes with a song library that shows, block by block, how to set up the signal chain to get close to the original sound."),
                                qsTr("The goal is to give guitarists a modern, good-looking and easy editor for BOSS pedals, on any system. The GT-1 is the first. Other BOSS models can follow, but each one has to be tested on the real hardware first.")
                            ]
                            Text { width: credits.width; wrapMode: Text.WordWrap; text: modelData; color: Pal.ink; font.family: Pal.ui; font.pixelSize: 15; lineHeight: 1.2 }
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
                            width: credits.width; wrapMode: Text.WordWrap; lineHeight: 1.15
                            text: qsTr("Free software under the GNU GPL 3.0 or later. An independent, unofficial project, not affiliated with BOSS or Roland. BOSS and GT-1 are trademarks of Roland Corporation.")
                            color: Pal.ink; font.family: Pal.ui; font.pixelSize: 14
                        }
                        Text {
                            text: qsTr("Source code on GitHub") + "  ↗"
                            color: Qt.darker(theme.accent, 1.35); font.family: Pal.ui; font.pixelSize: 14; font.weight: Font.DemiBold
                            font.underline: sourceHover.hovered
                            HoverHandler { id: sourceHover; cursorShape: Qt.PointingHandCursor }
                            TapHandler { onTapped: Qt.openUrlExternally("https://github.com/danielcarli/gt1-editor") }
                        }
                        Text { text: "GT-1 Editor " + Qt.application.version; color: Pal.inkMuted; font.family: Pal.mono; font.pixelSize: 12; topPadding: 6 }
                    }
                }
            }
            GridView {
                id: grid
                visible: !page.infoPage
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                cellWidth: Math.floor(width / Math.max(1, Math.floor(width / 210)))
                cellHeight: 196
                model: page.shown
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: ScrollBar {}
                delegate: Item {
                    required property var modelData
                    width: grid.cellWidth; height: grid.cellHeight
                    Rectangle {
                        anchors.fill: parent; anchors.margins: 5
                        radius: 16
                        readonly property bool current: page.same(page.selected, modelData)
                        color: current ? Pal.cream : (cardHover.hovered ? "#262421" : Pal.panel)
                        border.color: current ? Pal.cream : Pal.lineSoft
                        HoverHandler { id: cardHover }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: page.selected = modelData }
                        GearPicture {
                            x: 10; y: 10; width: parent.width - 20; height: 100
                            entry: modelData
                        }
                        Column {
                            x: 14; y: 116; width: parent.width - 28; spacing: 2
                            readonly property bool current: parent.current
                            Text { width: parent.width; elide: Text.ElideRight; text: modelData.type; color: parent.current ? Pal.ink : Pal.text; font.family: Pal.ui; font.weight: Font.Bold; font.pixelSize: 14 }
                            Text { width: parent.width; elide: Text.ElideRight; text: modelData.inspiredBy || qsTr("BOSS original design"); color: parent.current ? Pal.inkMuted : Pal.muted; font.family: Pal.ui; font.pixelSize: 11 }
                            Text { width: parent.width; maximumLineCount: 2; wrapMode: Text.WordWrap; elide: Text.ElideRight; text: modelData.summary || ""; color: parent.current ? Pal.ink : Pal.muted; font.family: Pal.ui; font.pixelSize: 11 }
                        }
                    }
                }
            }
        }

        // Detail
        Rectangle {
            Layout.preferredWidth: Math.min(380, page.width * 0.34)
            Layout.fillHeight: true
            radius: 22
            color: Pal.cream
            visible: page.selected !== null && !page.infoPage
            Flickable {
                anchors.fill: parent
                contentHeight: card.height + 40
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: ScrollBar {}
                GearCard {
                    id: card
                    x: 22; y: 20; width: parent.width - 44
                    entry: page.selected || ({})
                }
            }
        }
    }
}
