// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick

// What a type is, in plain words: illustration, the real gear behind it, what
// it is for and how it sounds, and similar gear. `entry` comes from
// library.gearFor() or library.gear.
Column {
    id: card
    property var entry: ({})
    property bool showArt: true
    property color ink: Pal.ink
    property color muted: Pal.inkMuted
    spacing: 8

    readonly property string origin: {
        if (!entry || !entry.type) return ""
        if (entry.inspiredBy) return entry.inspiredBy
        return qsTr("BOSS original design")
    }
    readonly property string confidenceText: ({
        official: qsTr("Named by BOSS"),
        "widely reported": qsTr("Widely reported"),
        original: qsTr("BOSS original")
    })[entry && entry.confidence] || ""

    GearPicture {
        visible: card.showArt
        width: card.width; height: Math.round(card.width * 0.62)
        entry: card.entry
    }
    Text {
        Accessible.role: Accessible.StaticText; Accessible.name: text
        width: card.width; wrapMode: Text.WordWrap
        text: card.entry && card.entry.type ? card.entry.type : ""
        color: card.ink; font.family: Pal.ui; font.weight: Font.Bold; font.pixelSize: 18
    }
    Row {
        spacing: 8; width: card.width
        visible: card.origin !== ""
        Text {
            Accessible.role: Accessible.StaticText; Accessible.name: text
            width: Math.min(implicitWidth, card.width - badge.width - 8); elide: Text.ElideRight
            anchors.verticalCenter: parent.verticalCenter
            text: card.origin; color: card.ink; font.family: Pal.ui; font.pixelSize: 13; font.weight: Font.DemiBold
        }
        Rectangle {
            id: badge
            visible: card.confidenceText !== ""
            anchors.verticalCenter: parent.verticalCenter
            width: badgeText.implicitWidth + 12; height: 18; radius: 9
            color: card.entry && card.entry.confidence === "official" ? "#3345d483" : card.entry && card.entry.confidence === "original" ? "#22a69b8a" : "#33f4b860"
            Text { Accessible.role: Accessible.StaticText; Accessible.name: text; id: badgeText; anchors.centerIn: parent; text: card.confidenceText; color: card.ink; font.family: Pal.label; font.weight: Font.DemiBold; font.pixelSize: 11; font.letterSpacing: 0.6 }
        }
    }
    Repeater {
        model: [
            [qsTr("What it is"), card.entry ? card.entry.summary : ""],
            [qsTr("When to use it"), card.entry ? card.entry.use : ""],
            [qsTr("How it sounds"), card.entry ? card.entry.character : ""]
        ]
        Column {
            width: card.width; spacing: 1
            visible: !!modelData[1]
            Text { Accessible.role: Accessible.StaticText; Accessible.name: text; text: modelData[0].toUpperCase(); color: card.muted; font.family: Pal.label; font.weight: Font.DemiBold; font.pixelSize: 11; font.letterSpacing: 1.4 }
            Text { Accessible.role: Accessible.StaticText; Accessible.name: text; width: card.width; wrapMode: Text.WordWrap; text: modelData[1] || ""; color: card.ink; font.family: Pal.ui; font.pixelSize: 13; lineHeight: 1.15 }
        }
    }
    Column {
        width: card.width; spacing: 4
        visible: card.entry && card.entry.similarGear && card.entry.similarGear.length > 0
        Text { Accessible.role: Accessible.StaticText; Accessible.name: text; text: qsTr("Similar gear").toUpperCase(); color: card.muted; font.family: Pal.label; font.weight: Font.DemiBold; font.pixelSize: 11; font.letterSpacing: 1.4 }
        Flow {
            width: card.width; spacing: 5
            Repeater {
                model: card.entry && card.entry.similarGear ? card.entry.similarGear : []
                Rectangle {
                    width: chip.implicitWidth + 14; height: 22; radius: 11
                    color: "transparent"; border.color: card.muted; border.width: 1
                    Text { id: chip; anchors.centerIn: parent; text: modelData; color: card.ink; font.family: Pal.ui; font.pixelSize: 12 }
                }
            }
        }
    }
}
