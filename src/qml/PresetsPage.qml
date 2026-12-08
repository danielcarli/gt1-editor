// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Dialogs
import QtCore
import "visuals"

// A preset library. The window has two of these pages, each in its own tab
// (`source`):
// - Suggested presets: classic tones and the best-known guitar songs of the
//   world, Brazil, France, Germany, Spain and Italy, the gear each guitarist
//   used, and a GT-1 signal chain to start from (src/data/presets.json).
//   Filtered by country and genre.
// - My presets: the owner's own, saved from the editor (UserPresets), with a
//   name and notes; renamed or deleted here. They come in and go out as
//   BOSS TONE STUDIO .tsl files, the GT-1's own format (one patch or a live
//   set per file).
// Both load into the editor and go into the set list.
Item {
    id: page
    signal loadRequested(var recipe)

    // "suggested" or "mine"
    property string source: "suggested"
    readonly property bool mine: source === "mine"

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

    // The owner's presets, searched by name, notes and name on the GT-1.
    readonly property var mineAll: userPresets.presets
    readonly property var mineShown: {
        const q = query.trim().toLowerCase()
        return mineAll.filter(p => !q || [p.title, p.notes, p.patchName].join(" ").toLowerCase().indexOf(q) >= 0)
    }
    property string selectedMineId: ""
    readonly property var selectedMine: mineShown.find(p => p.id === selectedMineId) || (mineShown.length ? mineShown[0] : null)
    // What the grid and the detail panel show.
    readonly property var current: mine ? selectedMine : selected
    // What the last import or export did, shown above the list.
    property string notice: ""
    property bool noticeFailed: false
    function say(text, failed) { notice = text; noticeFailed = !!failed; noticeTimer.restart(); Accessible.announce(text) }
    Timer { id: noticeTimer; interval: 8000; onTriggered: page.notice = "" }
    function importFiles(urls) {
        let added = [], failed = ""
        for (const url of urls) {
            const ids = userPresets.importFile(url)
            if (ids.length) added = added.concat(ids)
            else failed = userPresets.error
        }
        if (added.length) { search.text = ""; selectedMineId = added[0] }
        if (failed) say(failed, true)
        else say(qsTr("%n presets imported", "", added.length))
    }
    // A file name from a preset's name.
    function fileName(text) { return (text || "preset").replace(/[\\/:*?"<>|]+/g, " ").trim() || "preset" }
    function askExport(id, name) {
        exportDialog.presetId = id
        const folder = exportDialog.currentFolder.toString() || StandardPaths.writableLocation(StandardPaths.DocumentsLocation).toString()
        exportDialog.selectedFile = folder + "/" + encodeURIComponent(fileName(name)) + ".tsl"
        exportDialog.open()
    }
    FileDialog {
        id: importDialog
        title: qsTr("Import presets")
        fileMode: FileDialog.OpenFiles
        nameFilters: [qsTr("GT-1 presets (*.tsl)"), qsTr("All files (*)")]
        onAccepted: page.importFiles(selectedFiles)
    }
    FileDialog {
        id: exportDialog
        // The preset to write; empty writes all of them as one live set.
        property string presetId: ""
        title: presetId ? qsTr("Export preset") : qsTr("Export all presets")
        fileMode: FileDialog.SaveFile
        defaultSuffix: "tsl"
        nameFilters: [qsTr("GT-1 presets (*.tsl)")]
        onAccepted: {
            const ok = presetId ? userPresets.exportFile(presetId, selectedFile) : userPresets.exportAll(selectedFile)
            if (!ok) page.say(userPresets.error, true)
            else page.say(presetId ? qsTr("Exported to %1").arg(decodeURIComponent(selectedFile.toString().split("/").pop()))
                                   : qsTr("%n presets exported", "", userPresets.count))
        }
    }
    function dateText(iso) {
        if (!iso) return ""
        return new Date(iso).toLocaleDateString(Qt.locale(translator.language), Locale.ShortFormat)
    }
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
                    Text { Accessible.role: Accessible.StaticText; Accessible.name: text; Layout.fillWidth: true; Layout.minimumWidth: 0; elide: Text.ElideRight; text: page.mine ? qsTr("My presets") : qsTr("Suggested presets"); color: Pal.text; font.family: Pal.ui; font.weight: Font.Bold; font.pixelSize: 24; font.letterSpacing: -0.5 }
                    Text {
                        Accessible.role: Accessible.StaticText; Accessible.name: text
                        Layout.fillWidth: true; Layout.minimumWidth: 0; wrapMode: Text.WordWrap; maximumLineCount: 2; elide: Text.ElideRight
                        text: page.mine ? qsTr("Your own patches, saved from the editor with every block and value. Import and export them as BOSS TONE STUDIO files (.tsl).") : qsTr("Classic tones, the gear behind them and a GT-1 chain to start from.")
                        color: Pal.muted; font.family: Pal.ui; font.pixelSize: 13
                    }
                }
                // My presets: .tsl files in and out.
                component HeadButton: Rectangle {
                    id: hb
                    property string label
                    property string tip
                    signal clicked()
                    visible: page.mine
                    implicitWidth: hbText.implicitWidth + 24; implicitHeight: 30; radius: 15
                    opacity: enabled ? 1 : 0.4
                    color: hbHover.hovered ? "#2e2b28" : "transparent"; border.color: Pal.line
                    Text { id: hbText; anchors.centerIn: parent; text: hb.label; color: Pal.text; font.family: Pal.ui; font.pixelSize: 13 }
                    HoverHandler { id: hbHover; cursorShape: Qt.PointingHandCursor }
                    TapHandler { onTapped: hb.clicked() }
                    Press { name: hb.label; description: hb.tip; onActivated: hb.clicked() }
                    ToolTip.visible: hbHover.hovered && hb.tip !== ""
                    ToolTip.delay: 500
                    ToolTip.text: hb.tip
                }
                Field {
                    id: search
                    Layout.preferredWidth: Math.min(260, page.width * 0.25)
                    placeholder: page.mine ? qsTr("Search name or notes") : qsTr("Search song, artist, guitarist")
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
                Press { role: Accessible.RadioButton; checkable: true; checked: chip.current; name: chip.label + (chip.count >= 0 ? " " + chip.count : ""); onActivated: chip.picked() }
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
                visible: !page.mine
                label: qsTr("Country")
                Repeater {
                    model: page.regions
                    Chip { label: modelData[1]; count: page.regionCount(modelData[0]); current: page.region === modelData[0]; onPicked: page.region = modelData[0] }
                }
            }
            FilterRow {
                visible: !page.mine
                label: qsTr("Genre")
                Repeater {
                    model: page.families
                    Chip { label: modelData.label; count: page.familyCount(modelData.id); current: page.family === modelData.id; onPicked: { page.family = modelData.id; page.genre = "" } }
                }
            }
            // The genres of the chosen family.
            FilterRow {
                visible: !page.mine && page.familyGenres.length > 1
                Repeater {
                    model: [""].concat(page.familyGenres.filter(g => page.genreCount(g) > 0 || page.genre === g))
                    Chip { small: true; label: modelData === "" ? qsTr("All") : (page.genreNames[modelData] || modelData); count: page.genreCount(modelData); current: page.genre === modelData; onPicked: page.genre = modelData }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Text { Accessible.role: Accessible.StaticText; Accessible.name: text; text: qsTr("%n presets", "", page.mine ? page.mineShown.length : page.shown.length); color: Pal.muted; font.family: Pal.ui; font.pixelSize: 12 }
                Text {
                    Accessible.role: Accessible.StaticText; Accessible.name: text
                    visible: page.mine ? page.query.trim() !== "" : (page.region !== "" || page.family !== "" || page.query.trim() !== "")
                    text: qsTr("Clear filters"); color: theme.accent; font.family: Pal.ui; font.pixelSize: 12; font.underline: clearHover.hovered
                    HoverHandler { id: clearHover; cursorShape: Qt.PointingHandCursor }
                    TapHandler { onTapped: { page.region = ""; page.family = ""; page.genre = ""; search.text = "" } }
                    Press { role: Accessible.Link; name: qsTr("Clear filters"); onActivated: { page.region = ""; page.family = ""; page.genre = ""; search.text = "" } }
                }
                Item { Layout.fillWidth: true }
                Text {
                    Accessible.role: Accessible.StaticText; Accessible.name: text
                    visible: page.notice !== ""
                    Layout.maximumWidth: page.width * 0.25; elide: Text.ElideRight
                    text: page.notice; color: page.noticeFailed ? Pal.red : Pal.green; font.family: Pal.ui; font.pixelSize: 12
                }
                HeadButton { label: qsTr("Import…"); tip: qsTr("Add the patches of a BOSS TONE STUDIO file (.tsl) to My presets"); onClicked: importDialog.open() }
                HeadButton { label: qsTr("Export all…"); tip: qsTr("Save every preset in one BOSS TONE STUDIO file (.tsl)"); enabled: page.mineAll.length > 0; onClicked: page.askExport("", qsTr("My presets")) }
            }

            GridView {
                id: grid
                property int focusIndex: 0 // the row that takes Tab (see Press)
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                cellWidth: Math.floor(width / Math.max(1, Math.floor(width / 250)))
                cellHeight: 132
                model: page.mine ? page.mineShown : page.shown
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: ScrollBar {}
                Accessible.role: Accessible.List
                Accessible.name: page.mine ? qsTr("My presets") : qsTr("Suggested presets")
                // One Tab stop: the arrows walk the cards and show each one
                // in the panel; Enter loads it into the editor.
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
                            name: cell.modelData.song + ", " + (cell.modelData.user ? cell.modelData.patchName : cell.modelData.artist + " " + cell.modelData.year)
                            description: cell.modelData.user ? (cell.modelData.notes || "") : (cell.modelData.tone || "")
                            selected: parent.current
                            onEntered: cell.modelData.user ? page.selectedMineId = cell.modelData.id : page.selected = cell.modelData
                            onActivated: page.loadRequested(cell.modelData)
                        }
                        readonly property bool current: page.current && page.current.id === modelData.id
                        color: current ? Pal.cream : (cardHover.hovered ? "#262421" : Pal.panel)
                        border.color: current ? Pal.cream : Pal.lineSoft
                        HoverHandler { id: cardHover }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: modelData.user ? page.selectedMineId = modelData.id : page.selected = modelData; onDoubleClicked: page.loadRequested(modelData) }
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
                            // Mine: the notes' first line (or the date) and the name on the GT-1.
                            Text {
                                width: parent.width; elide: Text.ElideRight
                                text: modelData.user ? ((modelData.notes || "").split("\n")[0] || qsTr("Saved %1").arg(page.dateText(modelData.updated))) : modelData.artist + " · " + modelData.year
                                color: parent.sub; font.family: Pal.ui; font.pixelSize: 12
                            }
                            Text {
                                width: parent.width; elide: Text.ElideRight
                                text: modelData.user ? modelData.patchName : modelData.guitarist
                                color: parent.sub; font.family: modelData.user ? Pal.mono : Pal.ui; font.pixelSize: 12
                            }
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
                    visible: page.mine ? page.mineAll.length > 0 && page.mineShown.length === 0 : page.shown.length === 0
                    text: qsTr("No preset matches."); color: Pal.muted; font.family: Pal.ui; font.pixelSize: 14
                }
                // My presets, still empty: how to make one.
                Column {
                    anchors.centerIn: parent
                    width: Math.min(420, parent.width - 40)
                    spacing: 14
                    visible: page.mine && page.mineAll.length === 0
                    Text { Accessible.role: Accessible.StaticText; Accessible.name: text; width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap; text: qsTr("No presets of your own yet"); color: Pal.text; font.family: Pal.ui; font.weight: Font.Bold; font.pixelSize: 18 }
                    Text {
                        Accessible.role: Accessible.StaticText; Accessible.name: text
                        width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap; lineHeight: 1.15
                        text: qsTr("Build a sound in the editor, then use \"Save to My presets\" (Ctrl+B). It is kept here with its name and notes, ready to load or to go into the set list.")
                        color: Pal.muted; font.family: Pal.ui; font.pixelSize: 13
                    }
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: goText.implicitWidth + 32; height: 40; radius: 20
                        color: goHover.hovered ? Qt.lighter(theme.accent, 1.1) : theme.accent
                        Text { id: goText; anchors.centerIn: parent; text: qsTr("Go to the editor"); color: theme.accentForeground; font.family: Pal.ui; font.weight: Font.DemiBold; font.pixelSize: 14 }
                        HoverHandler { id: goHover; cursorShape: Qt.PointingHandCursor }
                        TapHandler { onTapped: win.tab = "editor" }
                        Press { name: qsTr("Go to the editor"); onActivated: win.tab = "editor" }
                    }
                }
            }
        }

        // Detail of the selected preset.
        Rectangle {
            Layout.preferredWidth: Math.min(440, page.width * 0.42)
            Layout.fillHeight: true
            radius: 22
            color: Pal.cream
            visible: page.current !== null

            KeyScroll { target: detailFlick; name: detail.p.song || "" }
            Flickable {
                id: detailFlick
                anchors.fill: parent
                anchors.bottomMargin: page.mine ? 118 : 72
                contentHeight: detail.height + 32
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: ScrollBar {}

                Column {
                    id: detail
                    x: 22; y: 20; width: parent.width - 44; spacing: 14
                    readonly property var p: page.current || ({ chain: [], gear: { effects: [] }, sources: [] })
                    readonly property bool user: !!p.user

                    Column {
                        width: parent.width; spacing: 2
                        Text { Accessible.role: Accessible.StaticText; Accessible.name: text; width: parent.width; wrapMode: Text.WordWrap; text: detail.p.song || ""; color: Pal.ink; font.family: Pal.ui; font.weight: Font.Bold; font.pixelSize: 26; font.letterSpacing: -0.5 }
                        Text {
                            Accessible.role: Accessible.StaticText; Accessible.name: text
                            width: parent.width; wrapMode: Text.WordWrap
                            text: detail.user
                                  ? (detail.p.created && detail.p.created !== detail.p.updated
                                     ? qsTr("Saved %1 · changed %2").arg(page.dateText(detail.p.created)).arg(page.dateText(detail.p.updated))
                                     : qsTr("Saved %1").arg(page.dateText(detail.p.updated)))
                                  : (detail.p.artist || "") + " · " + (detail.p.year || "")
                            color: Pal.inkMuted; font.family: Pal.ui; font.pixelSize: 14
                        }
                        // The name exactly as the GT-1 display will show it.
                        Row {
                            topPadding: 6; spacing: 8
                            Text { Accessible.role: Accessible.StaticText; Accessible.name: text; anchors.verticalCenter: parent.verticalCenter; text: qsTr("On the GT-1"); color: Pal.inkMuted; font.family: Pal.ui; font.pixelSize: 12 }
                            Rectangle {
                                width: gtName.implicitWidth + 16; height: 24; radius: 6; color: "#1d1c1a"
                                Text { Accessible.role: Accessible.StaticText; Accessible.name: text; id: gtName; anchors.centerIn: parent; text: detail.p.patchName || ""; color: "#9fe0a0"; font.family: Pal.mono; font.pixelSize: 13 }
                            }
                        }
                    }
                    Text { Accessible.role: Accessible.StaticText; Accessible.name: text; width: parent.width; visible: !detail.user; wrapMode: Text.WordWrap; text: detail.p.tone || ""; color: Pal.ink; font.family: Pal.ui; font.pixelSize: 14; lineHeight: 1.15 }

                    Column {
                        width: parent.width; spacing: 4
                        visible: detail.user
                        SectionLabel { text: qsTr("Notes"); color: Pal.inkMuted }
                        Text {
                            Accessible.role: Accessible.StaticText; Accessible.name: text
                            width: parent.width; wrapMode: Text.WordWrap; lineHeight: 1.15
                            text: detail.p.notes || qsTr("No notes.")
                            color: detail.p.notes ? Pal.ink : Pal.inkMuted; font.family: Pal.ui; font.pixelSize: 14
                        }
                    }

                    Column {
                        width: parent.width; spacing: 6
                        visible: !detail.user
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
                                Text { Accessible.role: Accessible.StaticText; Accessible.name: text; width: 96; elide: Text.ElideRight; text: modelData[0]; color: Pal.inkMuted; font.family: Pal.ui; font.pixelSize: 12; font.weight: Font.DemiBold }
                                Text { Accessible.role: Accessible.StaticText; Accessible.name: text; width: parent.width - 106; wrapMode: Text.WordWrap; text: modelData[1] || ""; color: Pal.ink; font.family: Pal.ui; font.pixelSize: 13 }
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
                                        Accessible.role: Accessible.StaticText; Accessible.name: text
                                        width: parent.width; elide: Text.ElideRight
                                        text: (step.index + 1) + ". " + (page.blockTitles[step.modelData.block] || step.modelData.block) + (step.modelData.type ? "  ·  " + step.modelData.type : "")
                                        color: Pal.ink; font.family: Pal.ui; font.weight: Font.DemiBold; font.pixelSize: 13
                                    }
                                    Text {
                                        Accessible.role: Accessible.StaticText; Accessible.name: text
                                        width: parent.width; elide: Text.ElideRight
                                        // My presets bring the text, in the block's order.
                                        text: step.modelData.summary || Object.keys(step.modelData.params || {}).map(k => k.replace(/_/g, " ") + " " + step.modelData.params[k]).join(" · ")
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
                        Text { Accessible.role: Accessible.StaticText; Accessible.name: text; width: parent.width; wrapMode: Text.WordWrap; text: detail.p.tips || ""; color: Pal.ink; font.family: Pal.ui; font.pixelSize: 13 }
                    }
                    Column {
                        width: parent.width; spacing: 3
                        visible: !detail.user
                        SectionLabel { text: qsTr("Sources"); color: Pal.inkMuted }
                        Repeater {
                            model: detail.p.sources || []
                            Text {
                                Accessible.role: Accessible.StaticText; Accessible.name: text
                                width: detail.width; elide: Text.ElideMiddle
                                text: modelData; color: "#2f6fb0"; font.family: Pal.ui; font.pixelSize: 11; font.underline: srcHover.hovered
                                HoverHandler { id: srcHover; cursorShape: Qt.PointingHandCursor }
                                TapHandler { onTapped: Qt.openUrlExternally(modelData) }
                                Press { role: Accessible.Link; name: modelData; ringColor: Pal.ink; onActivated: Qt.openUrlExternally(modelData) }
                            }
                        }
                        Text { Accessible.role: Accessible.StaticText; Accessible.name: text; width: parent.width; wrapMode: Text.WordWrap; text: qsTr("A starting point, not an exact copy: adjust gain and EQ to your guitar and amp."); color: Pal.inkMuted; font.family: Pal.ui; font.pixelSize: 11; topPadding: 6 }
                    }
                }
            }
            // My presets: name and notes, or delete.
            Row {
                visible: page.mine
                anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: setListButton.top
                anchors.leftMargin: 14; anchors.rightMargin: 14; anchors.bottomMargin: 8
                spacing: 8
                component SmallButton: Rectangle {
                    id: sb
                    property string label
                    property bool danger: false
                    signal clicked()
                    height: 38; radius: 19
                    color: sbHover.hovered ? (danger ? "#22e5484d" : "#14000000") : "transparent"
                    border.color: danger ? "#66b3261e" : "#33000000"
                    Text { id: sbText; anchors.centerIn: parent; width: parent.width - 20; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; text: sb.label; color: sb.danger ? "#b3261e" : Pal.ink; font.family: Pal.ui; font.weight: Font.DemiBold; font.pixelSize: 13 }
                    HoverHandler { id: sbHover; cursorShape: Qt.PointingHandCursor }
                    TapHandler { onTapped: sb.clicked() }
                    Press { name: sb.label; ringColor: Pal.ink; onActivated: sb.clicked() }
                }
                SmallButton { width: parent.width - exportButton.width - deleteButton.width - 16; label: qsTr("Edit name and notes"); onClicked: userPresetDialog.beginEdit(page.current.id) }
                SmallButton { id: exportButton; width: exportMetrics.width + 32; label: qsTr("Export…"); onClicked: page.askExport(page.current.id, page.current.title) }
                SmallButton { id: deleteButton; width: deleteMetrics.width + 32; label: qsTr("Delete…"); danger: true; onClicked: deleteConfirm.open() }
                TextMetrics { id: exportMetrics; text: qsTr("Export…"); font.family: Pal.ui; font.weight: Font.DemiBold; font.pixelSize: 13 }
                TextMetrics { id: deleteMetrics; text: qsTr("Delete…"); font.family: Pal.ui; font.weight: Font.DemiBold; font.pixelSize: 13 }
            }
            Rectangle {
                id: setListButton
                readonly property bool inList: page.current !== null && setList.ids.indexOf(page.current.id) >= 0
                readonly property bool canAdd: inList || setList.count < setList.room
                anchors.right: parent.right; anchors.bottom: parent.bottom; anchors.margins: 14
                width: setListText.implicitWidth + 32; height: 46; radius: 23
                opacity: canAdd ? 1 : 0.4
                color: setListHover.hovered && canAdd ? "#14000000" : "transparent"; border.color: "#33000000"
                Text {
                    id: setListText; anchors.centerIn: parent
                    text: setListButton.inList ? qsTr("In set list · %1").arg(setList.slotLabel(setList.ids.indexOf(page.current.id))) : qsTr("Add to set list")
                    color: Pal.ink; font.family: Pal.ui; font.weight: Font.DemiBold; font.pixelSize: 14
                }
                HoverHandler { id: setListHover; cursorShape: setListButton.canAdd ? Qt.PointingHandCursor : Qt.ArrowCursor }
                MouseArea { anchors.fill: parent; enabled: setListButton.canAdd && pedal.batchTotal === 0; onClicked: setList.toggle(page.current.id) }
                Press { name: setListText.text; checkable: true; checked: setListButton.inList; enabled: setListButton.canAdd && pedal.batchTotal === 0; ringColor: Pal.ink; onActivated: setList.toggle(page.current.id) }
            }
            Rectangle {
                anchors.left: parent.left; anchors.right: setListButton.left; anchors.bottom: parent.bottom; anchors.margins: 14
                height: 46; radius: 23; color: loadHover.hovered ? Qt.lighter(theme.accent, 1.1) : theme.accent
                Text { anchors.centerIn: parent; text: qsTr("Load into the editor"); color: theme.accentForeground; font.family: Pal.ui; font.weight: Font.DemiBold; font.pixelSize: 15 }
                HoverHandler { id: loadHover }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: page.loadRequested(page.current) }
                Press { name: qsTr("Load into the editor"); ringColor: Pal.ink; onActivated: page.loadRequested(page.current) }
            }
        }
    }
    // ── Deleting one of My presets ────────────────────────────────
    Popup {
        id: deleteConfirm
        modal: true
        focus: true
        onOpened: keepPress.forceActiveFocus(Qt.TabFocusReason)
        anchors.centerIn: Overlay.overlay
        width: Math.min(440, (Overlay.overlay ? Overlay.overlay.width : 480) - 40)
        padding: 24
        readonly property var target: page.mine ? page.current : null
        readonly property bool inList: target !== null && setList.ids.indexOf(target.id) >= 0
        background: Rectangle { radius: 22; color: Pal.cream }
        contentItem: Column {
            spacing: 14
            Text { Accessible.role: Accessible.StaticText; Accessible.name: text; width: parent.width; wrapMode: Text.WordWrap; text: qsTr("Delete \"%1\"?").arg(deleteConfirm.target ? deleteConfirm.target.title : ""); color: Pal.ink; font.family: Pal.ui; font.weight: Font.Bold; font.pixelSize: 20 }
            Text {
                Accessible.role: Accessible.StaticText; Accessible.name: text
                width: parent.width; wrapMode: Text.WordWrap; lineHeight: 1.15
                text: qsTr("It is removed from My presets on this computer. Patches already written to the GT-1 stay there.")
                      + (deleteConfirm.inList ? " " + qsTr("It also leaves the set list.") : "")
                color: Pal.inkMuted; font.family: Pal.ui; font.pixelSize: 14
            }
            Row {
                anchors.right: parent.right; spacing: 10
                Rectangle {
                    width: keepText.implicitWidth + 32; height: 40; radius: 20; color: keepHover.hovered ? "#14000000" : "transparent"; border.color: "#33000000"
                    Text { id: keepText; anchors.centerIn: parent; text: qsTr("Cancel"); color: Pal.ink; font.family: Pal.ui; font.pixelSize: 14; font.weight: Font.DemiBold }
                    HoverHandler { id: keepHover; cursorShape: Qt.PointingHandCursor }
                    TapHandler { onTapped: deleteConfirm.close() }
                    Press { id: keepPress; name: qsTr("Cancel"); ringColor: Pal.ink; onActivated: deleteConfirm.close() }
                }
                Rectangle {
                    width: delText.implicitWidth + 32; height: 40; radius: 20; color: "#b3261e"
                    Text { id: delText; anchors.centerIn: parent; text: qsTr("Delete"); color: "#ffffff"; font.family: Pal.ui; font.pixelSize: 14; font.weight: Font.DemiBold }
                    HoverHandler { cursorShape: Qt.PointingHandCursor }
                    function confirmed() {
                        if (pedal.batchTotal) return
                        const id = deleteConfirm.target ? deleteConfirm.target.id : ""
                        deleteConfirm.close()
                        if (!id) return
                        setList.remove(id)
                        userPresets.remove(id)
                    }
                    TapHandler { onTapped: parent.confirmed() }
                    Press { name: qsTr("Delete"); ringColor: Pal.ink; onActivated: parent.confirmed() }
                }
            }
        }
    }
}
