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
        ["names", qsTr("Names on the GT-1")]
    ]
    readonly property bool namesPage: category === "names" && !query
    // A page of text instead of the grid of types.
    readonly property bool infoPage: namesPage
    // Read once: each read of library.gear converts the whole list again.
    readonly property var all: library.gear
    readonly property var shown: all.filter(e => {
        const q = query.trim().toLowerCase()
        if (q) return [e.type, e.inspiredBy || "", e.summary || ""].join(" ").toLowerCase().indexOf(q) >= 0
        if (category === "other") return ["ns", "eq", "fv", "send_return"].indexOf(e.block) >= 0
        return e.block === category
    })
    function count(cat) {
        if (cat === "names") return ""
        if (cat === "other") return all.filter(e => ["ns", "eq", "fv", "send_return"].indexOf(e.block) >= 0).length
        return all.filter(e => e.block === cat).length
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
            Text { Accessible.role: Accessible.StaticText; Accessible.name: text; text: qsTr("Help"); color: Pal.text; font.family: Pal.ui; font.weight: Font.Bold; font.pixelSize: 24; font.letterSpacing: -0.5; bottomPadding: 4 }
            Field {
                width: parent.width
                placeholder: qsTr("Search all types")
                onTextChanged: page.query = text
            }
            Item { width: 1; height: 6 }
            Repeater {
                model: page.categories
                Rectangle {
                    Press { role: Accessible.RadioButton; checkable: true; checked: parent.current; name: modelData[1]; onActivated: page.category = modelData[0] }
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
                Accessible.role: Accessible.StaticText; Accessible.name: text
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
                KeyScroll { target: namesFlick; name: qsTr("Names on the GT-1") }
                Flickable {
                    id: namesFlick
                    anchors.fill: parent
                    contentHeight: names.height + 48
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    ScrollBar.vertical: ScrollBar {}
                    Column {
                        id: names
                        x: 28; y: 24; width: parent.width - 56; spacing: 14
                        Text { Accessible.role: Accessible.StaticText; Accessible.name: text; text: qsTr("Names on the GT-1"); color: Pal.ink; font.family: Pal.ui; font.weight: Font.Bold; font.pixelSize: 24; font.letterSpacing: -0.5 }
                        Repeater {
                            model: [
                                qsTr("The GT-1 display shows patch names with up to 16 characters: plain letters, numbers and common symbols. It has no accents."),
                                qsTr("So the editor always shows a name the way the pedal will: an accented letter becomes the plain letter, and a character the pedal cannot show becomes \"?\". Upper and lower case both work."),
                                qsTr("Amp, effect and parameter names stay in English, exactly as on the pedal, whatever the language of the editor.")
                            ]
                            Text { Accessible.role: Accessible.StaticText; Accessible.name: text; width: names.width; wrapMode: Text.WordWrap; text: modelData; color: Pal.ink; font.family: Pal.ui; font.pixelSize: 15; lineHeight: 1.2 }
                        }
                        SectionLabel { text: qsTr("Examples"); color: Pal.inkMuted; topPadding: 6 }
                        Repeater {
                            model: ["Ação", "Ñandú", "Sonífera Ilha", "Coração Pirata", "Straße", "Café ☕", "Uma música muito comprida"]
                            Row {
                                spacing: 14
                                Text { Accessible.role: Accessible.StaticText; Accessible.name: text; width: 220; elide: Text.ElideRight; text: modelData; color: Pal.inkMuted; font.family: Pal.ui; font.pixelSize: 15; anchors.verticalCenter: parent.verticalCenter }
                                Text { text: "→"; color: Pal.inkMuted; font.pixelSize: 15; anchors.verticalCenter: parent.verticalCenter }
                                Rectangle {
                                    width: shown.implicitWidth + 16; height: 28; radius: 6; color: "#1d1c1a"
                                    Text { Accessible.role: Accessible.StaticText; Accessible.name: text; id: shown; anchors.centerIn: parent; text: patch.displayName(modelData); color: "#9fe0a0"; font.family: Pal.mono; font.pixelSize: 14 }
                                }
                            }
                        }
                        SectionLabel { text: qsTr("Symbols the pedal shows"); color: Pal.inkMuted; topPadding: 6 }
                        Text { width: names.width; wrapMode: Text.WrapAnywhere; text: "! \" # $ % & ' ( ) * + , - . / : ; < = > ? @ [ \\ ] ^ _ ` { | }"; color: Pal.ink; font.family: Pal.mono; font.pixelSize: 15 }
                    }
                }
            }
            GridView {
                id: grid
                property int focusIndex: 0 // the row that takes Tab (see Press)
                visible: !page.infoPage
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                cellWidth: Math.floor(width / Math.max(1, Math.floor(width / 210)))
                cellHeight: 196
                model: page.shown
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: ScrollBar {}
                Accessible.role: Accessible.List
                Accessible.name: qsTr("Help")
                // One Tab stop: the arrows walk the cards and show each one
                // in the panel.
                delegate: Item {
                    id: cell
                    required property var modelData
                    required property int index
                    property alias press: cardPress
                    width: grid.cellWidth; height: grid.cellHeight
                    Rectangle {
                        anchors.fill: parent; anchors.margins: 5
                        radius: 16
                        Press {
                            id: cardPress
                            container: grid; index: cell.index
                            columns: Math.max(1, Math.floor(grid.width / grid.cellWidth))
                            role: Accessible.ListItem
                            name: cell.modelData.type + ", " + (cell.modelData.inspiredBy || qsTr("BOSS original design"))
                            description: cell.modelData.summary || ""
                            selected: parent.current
                            onEntered: page.selected = cell.modelData
                            onActivated: page.selected = cell.modelData
                        }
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
            KeyScroll { target: cardFlick; name: page.selected ? page.selected.type : "" }
            Flickable {
                id: cardFlick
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
