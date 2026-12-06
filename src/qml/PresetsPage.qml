// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "visuals"

// Suggested presets: classic tones and the best-known guitar songs of the world,
// Brazil, France, Germany, Spain and Italy, the gear each guitarist used, and a
// GT-1 signal chain to start from (src/data/presets.json). Filtered by country
// and genre; songs can go into the set list.
Item {
    id: page
    signal loadRequested(var recipe)

    property string query: ""
    // Two filters: the country a song comes from, and its genre, picked by
    // family first (then, optionally, one genre of the family).
    property string region: ""
    property string family: ""
    property string genre: ""
    readonly property var regions: [["", qsTr("All")], ["world", qsTr("International")], ["br", qsTr("Brazil")], ["fr", qsTr("France")], ["de", qsTr("Germany")], ["es", qsTr("Spain")], ["it", qsTr("Italy")]]
    readonly property var families: [
        { id: "", label: qsTr("All"), genres: [] },
        { id: "rock", label: qsTr("Rock"), genres: ["rock", "hard rock", "brazilian rock", "soft rock", "psychedelic", "progressive rock", "folk rock", "latin rock", "surf rock", "krautrock"] },
        { id: "metal", label: qsTr("Metal"), genres: ["metal", "power metal", "folk metal", "industrial metal"] },
        { id: "alt", label: qsTr("Alternative & punk"), genres: ["alternative", "grunge", "indie", "punk", "new wave"] },
        { id: "pop", label: qsTr("Pop, soul & MPB"), genres: ["pop rock", "pop", "mpb", "funk", "soul"] },
        { id: "blues", label: qsTr("Blues & jazz"), genres: ["blues rock", "blues", "gypsy jazz"] },
        { id: "other", label: qsTr("Acoustic & other"), genres: ["flamenco", "film score"] }
    ]
    readonly property var familyGenres: (families.find(f => f.id === family) || families[0]).genres
    property var selected: null
    // library.presets converts every preset from C++ on each read: read it once.
    readonly property var all: library.presets
    function matches(p, r, f, g) {
        if (r && p.region !== r) return false
        if (f) {
            const fam = families.find(x => x.id === f)
            if (!fam || fam.genres.indexOf(p.genre) < 0) return false
        }
        if (g && p.genre !== g) return false
        const q = query.trim().toLowerCase()
        return !q || [p.song, p.artist, p.guitarist, String(p.year)].join(" ").toLowerCase().indexOf(q) >= 0
    }
    readonly property var shown: all.filter(p => matches(p, region, family, genre))
    // How many a chip would show, keeping the other filters.
    function regionCount(r) { return all.filter(p => matches(p, r, family, genre)).length }
    function familyCount(f) { return all.filter(p => matches(p, region, f, "")).length }
    function genreCount(g) { return all.filter(p => matches(p, region, family, g)).length }
    readonly property var genreNames: ({
        "rock": qsTr("rock"), "hard rock": qsTr("hard rock"), "metal": qsTr("metal"), "grunge": qsTr("grunge"),
        "alternative": qsTr("alternative"), "blues rock": qsTr("blues rock"), "psychedelic": qsTr("psychedelic"),
        "pop": qsTr("pop"), "pop rock": qsTr("pop rock"), "funk": qsTr("funk"), "soul": qsTr("soul"),
        "new wave": qsTr("new wave"), "soft rock": qsTr("soft rock"), "indie": qsTr("indie"),
        "mpb": qsTr("MPB"), "brazilian rock": qsTr("Brazilian rock"), "punk": qsTr("punk"), "blues": qsTr("blues"), "latin rock": qsTr("latin rock"), "surf rock": qsTr("surf rock"),
        "film score": qsTr("film score"), "flamenco": qsTr("flamenco"), "folk metal": qsTr("folk metal"), "folk rock": qsTr("folk rock"), "gypsy jazz": qsTr("gypsy jazz"), "industrial metal": qsTr("industrial metal"), "krautrock": qsTr("krautrock"), "power metal": qsTr("power metal"), "progressive rock": qsTr("progressive rock")
    })
    readonly property var blockTitles: ({ comp: "COMP", od_ds: "OD/DS", preamp: "PREAMP", ns: "NS", fx1: "FX 1", fx2: "FX 2", eq: "EQ", delay: "DELAY", chorus: "CHORUS", reverb: "REVERB", pedal_fx: "WAH", fv: "VOLUME", accel_fx: "ACCEL" })

    // Keep the detail panel on a preset that is still listed.
    onShownChanged: if (!selected || shown.every(p => p.id !== selected.id)) selected = shown.length ? shown[0] : null
    Component.onCompleted: selected = shown.length ? shown[0] : null
    Connections {
        target: library
        function onChanged() { if (page.selected) page.selected = page.all.find(p => p.id === page.selected.id) || null }
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: 18
        spacing: 16

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 12

            RowLayout {
                Layout.fillWidth: true
                spacing: 10
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    spacing: 0
                    Text { Layout.fillWidth: true; Layout.minimumWidth: 0; elide: Text.ElideRight; text: qsTr("Suggested presets"); color: Pal.text; font.family: Pal.ui; font.weight: Font.Bold; font.pixelSize: 24; font.letterSpacing: -0.5 }
                    Text { Layout.fillWidth: true; Layout.minimumWidth: 0; wrapMode: Text.WordWrap; maximumLineCount: 2; elide: Text.ElideRight; text: qsTr("Classic tones, the gear behind them and a GT-1 chain to start from."); color: Pal.muted; font.family: Pal.ui; font.pixelSize: 13 }
                }
                Field {
                    id: search
                    Layout.preferredWidth: Math.min(260, page.width * 0.25)
                    placeholder: qsTr("Search song, artist, guitarist")
                    onTextChanged: page.query = text
                }
            }
            component Chip: Rectangle {
                id: chip
                property string label
                property int count: -1
                property bool current: false
                property bool small: false
                signal picked()
                width: chipRow.implicitWidth + (small ? 18 : 24); height: small ? 26 : 30; radius: height / 2
                opacity: count === 0 && !current ? 0.4 : 1
                color: current ? (small ? theme.accent : Pal.cream) : (chipHover.hovered ? "#2e2b28" : "transparent")
                border.color: current ? (small ? theme.accent : Pal.cream) : Pal.line
                Row {
                    id: chipRow; anchors.centerIn: parent; spacing: 6
                    Text { text: chip.label; color: chip.current ? (chip.small ? theme.accentForeground : Pal.ink) : Pal.text; font.family: Pal.ui; font.pixelSize: chip.small ? 12 : 13; font.weight: chip.current ? Font.DemiBold : Font.Normal; font.capitalization: chip.small ? Font.Capitalize : Font.MixedCase }
                    Text { visible: chip.count >= 0; anchors.verticalCenter: parent.verticalCenter; text: chip.count; color: chip.current ? (chip.small ? theme.accentForeground : Pal.inkMuted) : Pal.faint; font.family: Pal.mono; font.pixelSize: 11 }
                }
                HoverHandler { id: chipHover; cursorShape: Qt.PointingHandCursor }
                TapHandler { onTapped: chip.picked() }
            }

            // Label on the left, chips wrapping on the right. Plain items: a
            // Flow inside a GridLayout keeps re-laying itself out.
            component FilterRow: Item {
                id: filterRow
                property string label
                default property alias chips: rowFlow.data
                Layout.fillWidth: true
                implicitHeight: rowFlow.height
                SectionLabel { y: 8; width: 70; text: filterRow.label }
                Flow { id: rowFlow; x: 78; width: filterRow.width - 78; spacing: 6 }
            }

            FilterRow {
                label: qsTr("Country")
                Repeater {
                    model: page.regions
                    Chip { label: modelData[1]; count: page.regionCount(modelData[0]); current: page.region === modelData[0]; onPicked: page.region = modelData[0] }
                }
            }
            FilterRow {
                label: qsTr("Genre")
                Repeater {
                    model: page.families
                    Chip { label: modelData.label; count: page.familyCount(modelData.id); current: page.family === modelData.id; onPicked: { page.family = modelData.id; page.genre = "" } }
                }
            }
            // The genres of the chosen family.
            FilterRow {
                visible: page.familyGenres.length > 1
                Repeater {
                    model: [""].concat(page.familyGenres.filter(g => page.genreCount(g) > 0 || page.genre === g))
                    Chip { small: true; label: modelData === "" ? qsTr("All") : (page.genreNames[modelData] || modelData); count: page.genreCount(modelData); current: page.genre === modelData; onPicked: page.genre = modelData }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Text { text: qsTr("%n presets", "", page.shown.length); color: Pal.muted; font.family: Pal.ui; font.pixelSize: 12 }
                Text {
                    visible: page.region !== "" || page.family !== "" || page.query.trim() !== ""
                    text: qsTr("Clear filters"); color: theme.accent; font.family: Pal.ui; font.pixelSize: 12; font.underline: clearHover.hovered
                    HoverHandler { id: clearHover; cursorShape: Qt.PointingHandCursor }
                    TapHandler { onTapped: { page.region = ""; page.family = ""; page.genre = ""; search.text = "" } }
                }
                Item { Layout.fillWidth: true }
            }

            GridView {
                id: grid
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                cellWidth: Math.floor(width / Math.max(1, Math.floor(width / 250)))
                cellHeight: 132
                model: page.shown
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: ScrollBar {}
                delegate: Item {
                    required property var modelData
                    width: grid.cellWidth; height: grid.cellHeight
                    Rectangle {
                        anchors.fill: parent; anchors.margins: 5
                        radius: 16
                        readonly property bool current: page.selected && page.selected.id === modelData.id
                        color: current ? Pal.cream : (cardHover.hovered ? "#262421" : Pal.panel)
                        border.color: current ? Pal.cream : Pal.lineSoft
                        HoverHandler { id: cardHover }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: page.selected = modelData; onDoubleClicked: page.loadRequested(modelData) }
                        Rectangle {
                            visible: setList.ids.indexOf(modelData.id) >= 0
                            anchors.right: parent.right; anchors.top: parent.top; anchors.margins: 10
                            width: slotBadge.implicitWidth + 12; height: 20; radius: 6; color: "#1d1c1a"
                            Text { id: slotBadge; anchors.centerIn: parent; text: setList.slotLabel(setList.ids.indexOf(modelData.id)); color: "#9fe0a0"; font.family: Pal.mono; font.pixelSize: 11 }
                        }
                        Column {
                            x: 14; y: 12; width: parent.width - 28 - 50; spacing: 3
                            readonly property color ink: parent.current ? Pal.ink : Pal.text
                            readonly property color sub: parent.current ? Pal.inkMuted : Pal.muted
                            Text { width: parent.width; elide: Text.ElideRight; text: modelData.song; color: parent.ink; font.family: Pal.ui; font.weight: Font.Bold; font.pixelSize: 16 }
                            Text { width: parent.width; elide: Text.ElideRight; text: modelData.artist + " · " + modelData.year; color: parent.sub; font.family: Pal.ui; font.pixelSize: 12 }
                            Text { width: parent.width; elide: Text.ElideRight; text: modelData.guitarist; color: parent.sub; font.family: Pal.ui; font.pixelSize: 12 }
                            Item { width: 1; height: 6 }
                            Row {
                                spacing: 4
                                Repeater {
                                    model: modelData.chain.slice(0, 5)
                                    Rectangle {
                                        width: stepText.implicitWidth + 10; height: 18; radius: 4
                                        color: "transparent"; border.color: Pal.line
                                        Text { id: stepText; anchors.centerIn: parent; text: page.blockTitles[modelData.block] || modelData.block; color: Pal.muted; font.family: Pal.label; font.weight: Font.DemiBold; font.pixelSize: 10; font.letterSpacing: 0.6 }
                                    }
                                }
                            }
                        }
                    }
                }
                Text {
                    anchors.centerIn: parent
                    visible: page.shown.length === 0
                    text: qsTr("No preset matches."); color: Pal.muted; font.family: Pal.ui; font.pixelSize: 14
                }
            }
        }

        // Detail of the selected preset.
        Rectangle {
            Layout.preferredWidth: Math.min(440, page.width * 0.42)
            Layout.fillHeight: true
            radius: 22
            color: Pal.cream
            visible: page.selected !== null

            Flickable {
                anchors.fill: parent
                anchors.bottomMargin: 72
                contentHeight: detail.height + 32
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: ScrollBar {}

                Column {
                    id: detail
                    x: 22; y: 20; width: parent.width - 44; spacing: 14
                    readonly property var p: page.selected || ({ chain: [], gear: { effects: [] }, sources: [] })

                    Column {
                        width: parent.width; spacing: 2
                        Text { width: parent.width; wrapMode: Text.WordWrap; text: detail.p.song || ""; color: Pal.ink; font.family: Pal.ui; font.weight: Font.Bold; font.pixelSize: 26; font.letterSpacing: -0.5 }
                        Text { width: parent.width; wrapMode: Text.WordWrap; text: (detail.p.artist || "") + " · " + (detail.p.year || ""); color: Pal.inkMuted; font.family: Pal.ui; font.pixelSize: 14 }
                        // The name exactly as the GT-1 display will show it.
                        Row {
                            topPadding: 6; spacing: 8
                            Text { anchors.verticalCenter: parent.verticalCenter; text: qsTr("On the GT-1"); color: Pal.inkMuted; font.family: Pal.ui; font.pixelSize: 12 }
                            Rectangle {
                                width: gtName.implicitWidth + 16; height: 24; radius: 6; color: "#1d1c1a"
                                Text { id: gtName; anchors.centerIn: parent; text: detail.p.patchName || ""; color: "#9fe0a0"; font.family: Pal.mono; font.pixelSize: 13 }
                            }
                        }
                    }
                    Text { width: parent.width; wrapMode: Text.WordWrap; text: detail.p.tone || ""; color: Pal.ink; font.family: Pal.ui; font.pixelSize: 14; lineHeight: 1.15 }

                    Column {
                        width: parent.width; spacing: 6
                        SectionLabel { text: qsTr("Original gear") + " · " + (detail.p.guitarist || ""); color: Pal.inkMuted }
                        Repeater {
                            model: [
                                [qsTr("Guitar"), detail.p.gear ? detail.p.gear.guitar : ""],
                                [qsTr("Amp"), detail.p.gear ? detail.p.gear.amp : ""],
                                [qsTr("Effects"), detail.p.gear && detail.p.gear.effects ? detail.p.gear.effects.join(", ") : ""]
                            ]
                            Row {
                                width: detail.width; spacing: 10
                                visible: !!modelData[1]
                                Text { width: 96; elide: Text.ElideRight; text: modelData[0]; color: Pal.inkMuted; font.family: Pal.ui; font.pixelSize: 12; font.weight: Font.DemiBold }
                                Text { width: parent.width - 106; wrapMode: Text.WordWrap; text: modelData[1] || ""; color: Pal.ink; font.family: Pal.ui; font.pixelSize: 13 }
                            }
                        }
                    }

                    Column {
                        width: parent.width; spacing: 6
                        SectionLabel { text: qsTr("GT-1 signal chain"); color: Pal.inkMuted }
                        Repeater {
                            model: detail.p.chain
                            Rectangle {
                                id: step
                                required property var modelData
                                required property int index
                                readonly property var entry: modelData.type ? library.gearFor(modelData.block, modelData.type) : library.gearForBlock(modelData.block)
                                width: detail.width; height: 58; radius: 12
                                color: "#14000000"
                                GearArt { x: 8; anchors.verticalCenter: parent.verticalCenter; width: 58; height: 42; spec: step.entry.illustration || ({}) }
                                Column {
                                    x: 74; anchors.verticalCenter: parent.verticalCenter; width: parent.width - 74 - 34
                                    Text {
                                        width: parent.width; elide: Text.ElideRight
                                        text: (step.index + 1) + ". " + (page.blockTitles[step.modelData.block] || step.modelData.block) + (step.modelData.type ? "  ·  " + step.modelData.type : "")
                                        color: Pal.ink; font.family: Pal.ui; font.weight: Font.DemiBold; font.pixelSize: 13
                                    }
                                    Text {
                                        width: parent.width; elide: Text.ElideRight
                                        text: Object.keys(step.modelData.params || {}).map(k => k.replace(/_/g, " ") + " " + step.modelData.params[k]).join(" · ")
                                        color: Pal.inkMuted; font.family: Pal.mono; font.pixelSize: 10
                                    }
                                }
                                HelpButton {
                                    anchors.right: parent.right; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter
                                    width: 18; height: 18
                                    visible: !!step.entry.type
                                    entry: step.entry.type ? step.entry : null
                                }
                            }
                        }
                    }

                    Column {
                        width: parent.width; spacing: 4
                        visible: !!detail.p.tips
                        SectionLabel { text: qsTr("Tip"); color: Pal.inkMuted }
                        Text { width: parent.width; wrapMode: Text.WordWrap; text: detail.p.tips || ""; color: Pal.ink; font.family: Pal.ui; font.pixelSize: 13 }
                    }
                    Column {
                        width: parent.width; spacing: 3
                        SectionLabel { text: qsTr("Sources"); color: Pal.inkMuted }
                        Repeater {
                            model: detail.p.sources || []
                            Text {
                                width: detail.width; elide: Text.ElideMiddle
                                text: modelData; color: "#2f6fb0"; font.family: Pal.ui; font.pixelSize: 11; font.underline: srcHover.hovered
                                HoverHandler { id: srcHover; cursorShape: Qt.PointingHandCursor }
                                TapHandler { onTapped: Qt.openUrlExternally(modelData) }
                            }
                        }
                        Text { width: parent.width; wrapMode: Text.WordWrap; text: qsTr("A starting point, not an exact copy: adjust gain and EQ to your guitar and amp."); color: Pal.inkMuted; font.family: Pal.ui; font.pixelSize: 11; topPadding: 6 }
                    }
                }
            }
            Rectangle {
                id: setListButton
                readonly property bool inList: page.selected !== null && setList.ids.indexOf(page.selected.id) >= 0
                readonly property bool canAdd: inList || setList.count < setList.room
                anchors.right: parent.right; anchors.bottom: parent.bottom; anchors.margins: 14
                width: setListText.implicitWidth + 32; height: 46; radius: 23
                opacity: canAdd ? 1 : 0.4
                color: setListHover.hovered && canAdd ? "#14000000" : "transparent"; border.color: "#33000000"
                Text {
                    id: setListText; anchors.centerIn: parent
                    text: setListButton.inList ? qsTr("In set list · %1").arg(setList.slotLabel(setList.ids.indexOf(page.selected.id))) : qsTr("Add to set list")
                    color: Pal.ink; font.family: Pal.ui; font.weight: Font.DemiBold; font.pixelSize: 14
                }
                HoverHandler { id: setListHover; cursorShape: setListButton.canAdd ? Qt.PointingHandCursor : Qt.ArrowCursor }
                MouseArea { anchors.fill: parent; enabled: setListButton.canAdd && pedal.batchTotal === 0; onClicked: setList.toggle(page.selected.id) }
            }
            Rectangle {
                anchors.left: parent.left; anchors.right: setListButton.left; anchors.bottom: parent.bottom; anchors.margins: 14
                height: 46; radius: 23; color: loadHover.hovered ? Qt.lighter(theme.accent, 1.1) : theme.accent
                Text { anchors.centerIn: parent; text: qsTr("Load into the editor"); color: theme.accentForeground; font.family: Pal.ui; font.weight: Font.DemiBold; font.pixelSize: 15 }
                HoverHandler { id: loadHover }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: page.loadRequested(page.selected) }
            }
        }
    }
}
