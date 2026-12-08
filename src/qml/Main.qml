import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Layouts
import QtQuick.Dialogs

ApplicationWindow {
    id: win
    width: 1342
    height: 760
    minimumWidth: 560
    minimumHeight: 520
    visible: true
    title: "gt1-editor"
    color: Pal.bg

    Material.theme: Material.Dark
    Material.accent: theme.accent

    readonly property bool narrow: width < 960
    readonly property bool short_: height < 800
    property bool helpVisible: false
    // The set list from the patches on the GT-1. On a computer with no set
    // list yet (another computer, a new install), this happens by itself the
    // first time the patch names are read.
    function readSetListFromUnit() {
        // The owner's presets first: their names win over a suggestion's.
        const matched = setList.readFrom(device.userNames, userPresets.presets.concat(library.presets))
        win.setListNotice = qsTr("Set list read from the GT-1: %1 of the editor's presets, %2 custom.").arg(matched).arg(setList.count - matched)
    }
    property string setListNotice: ""
    property bool setListChecked: false
    Connections {
        target: pedal
        function onSlotsChanged() {
            if (win.setListChecked || !pedal.available || screenshotMode) return
            win.setListChecked = true
            if (setList.count === 0) win.readSetListFromUnit()
        }
    }

    property string tab: "editor" // one of tabIds
    readonly property var tabIds: ["editor", "mine", "presets", "setlist", "help", "credits"]
    // Tabs by keyboard, as in a web browser.
    function stepTab(delta) { tab = tabIds[(tabIds.indexOf(tab) + delta + tabIds.length) % tabIds.length] }
    // Single-key shortcuts must not fire while typing a name or a search.
    readonly property bool typing: activeFocusItem !== null && activeFocusItem.hasOwnProperty("cursorPosition")

    // Runs `action` now, or after the user agrees to drop unsaved changes.
    // Runs an action that replaces the edited preset; with unsaved changes it
    // first asks to save them. `fromPedal`: the GT-1 switched patch.
    property var pendingAction: null
    property bool pendingFromPedal: false
    property var afterSave: null
    function guarded(action, fromPedal) {
        if (!patch.dirty) { action(); return }
        pendingAction = action
        pendingFromPedal = !!fromPedal
        if (!discardDialog.opened) discardDialog.open()
    }
    function runPending() {
        const a = pendingAction; pendingAction = null
        if (a) a()
    }
    // Saves where the patch came from: its file and/or the owner's preset it
    // was loaded from (My presets). With neither, asks for a file.
    function savePatch(then) {
        afterSave = then || null
        const mine = patch.userPresetId !== "" && userPresets.contains(patch.userPresetId)
        if (mine) {
            const p = userPresets.find(patch.userPresetId)
            userPresets.updateFromCurrent(p.id, p.title, p.notes || "")
            presetBar.showSaved(p.title)
        }
        if (patch.fileUrl.toString() !== "") {
            if (patch.saveFile(patch.fileUrl) && afterSave) afterSave()
            afterSave = null
        } else if (mine) {
            if (afterSave) afterSave()
            afterSave = null
        } else {
            saveDialog.open()
        }
    }
    // Shows the My presets tab, on a given preset.
    function showUserPresets(id) {
        win.tab = "mine"
        if (id) mineLoader.item.selectedMineId = id
    }
    property string lastUserPreset: ""
    // Switching patch on the GT-1 loads it into the editor.
    Connections {
        target: device
        function onPatchSelected() {
            if (pedal.busy || saveDialog.visible) return
            win.guarded(() => pedal.openCurrent(), true)
        }
    }

    readonly property var stateText: ({
        searching: qsTr("Looking for the GT-1"),
        connecting: qsTr("Connecting"),
        connected: qsTr("Connected"),
        error: qsTr("Error")
    })
    function errorText(e) {
        if (!e) return ""
        if (/busy|EBUSY/i.test(e)) return qsTr("MIDI port in use by another program")
        return e
    }

    // Keyboard first: arrows or numbers pick a block, T toggles it, ? shows help.
    function selectOffset(delta) {
        const ids = patch.blocks.map(b => b.id)
        const i = ids.indexOf(patch.selected)
        patch.selected = ids[(i + delta + ids.length) % ids.length]
    }
    Shortcut { sequence: "?"; context: Qt.ApplicationShortcut; enabled: !win.typing; onActivated: win.helpVisible = !win.helpVisible }
    Shortcut { sequence: "Esc"; context: Qt.ApplicationShortcut; enabled: win.helpVisible; onActivated: win.helpVisible = false }
    Shortcut { sequence: "Q"; context: Qt.ApplicationShortcut; enabled: !win.typing; onActivated: Qt.quit() }
    Shortcut { sequence: "]"; context: Qt.ApplicationShortcut; enabled: !win.typing; onActivated: win.selectOffset(1) }
    Shortcut { sequence: "["; context: Qt.ApplicationShortcut; enabled: !win.typing; onActivated: win.selectOffset(-1) }
    Shortcut { sequence: "T"; context: Qt.ApplicationShortcut; enabled: !win.typing; onActivated: patch.toggle(patch.selected) }
    Shortcut { sequence: "R"; context: Qt.ApplicationShortcut; enabled: !win.typing; onActivated: device.refreshPatch() }
    Shortcut { sequence: "M"; context: Qt.ApplicationShortcut; enabled: !win.typing; onActivated: monitor.collapsed = !monitor.collapsed }
    Repeater {
        model: 10
        Item { Shortcut { sequence: String((index + 1) % 10); context: Qt.ApplicationShortcut; enabled: !win.typing; onActivated: patch.selected = patch.blocks[index].id } }
    }
    Shortcut { sequence: "{"; context: Qt.ApplicationShortcut; enabled: !win.typing; onActivated: win.moveSelected(-1) }
    Shortcut { sequence: "}"; context: Qt.ApplicationShortcut; enabled: !win.typing; onActivated: win.moveSelected(1) }
    Shortcut { sequences: [StandardKey.New]; context: Qt.ApplicationShortcut; onActivated: win.guarded(() => patch.newPatch()) }
    Shortcut { sequences: [StandardKey.Open]; context: Qt.ApplicationShortcut; onActivated: win.guarded(() => openDialog.open()) }
    Shortcut { sequences: [StandardKey.Save]; context: Qt.ApplicationShortcut; onActivated: win.savePatch() }
    Shortcut { sequences: [StandardKey.SaveAs]; context: Qt.ApplicationShortcut; onActivated: saveDialog.open() }
    Shortcut { sequence: "Ctrl+B"; context: Qt.ApplicationShortcut; autoRepeat: false; onActivated: userPresetDialog.begin() }
    Shortcut { sequences: ["Ctrl+Tab", "Ctrl+PgDown"]; context: Qt.ApplicationShortcut; onActivated: win.stepTab(1) }
    Shortcut { sequences: ["Ctrl+Shift+Tab", "Ctrl+Shift+Backtab", "Ctrl+PgUp"]; context: Qt.ApplicationShortcut; onActivated: win.stepTab(-1) }
    // Ctrl+1 … Ctrl+8: that tab; Ctrl+9: the last one.
    Repeater {
        model: 9
        Item { Shortcut { sequence: "Ctrl+" + (index + 1); context: Qt.ApplicationShortcut; enabled: index === 8 || index < win.tabIds.length; onActivated: win.tab = win.tabIds[index === 8 ? win.tabIds.length - 1 : index] } }
    }
    Shortcut { sequence: "F1"; context: Qt.ApplicationShortcut; onActivated: win.tab = "help" }
    function moveSelected(delta) {
        const ids = patch.blocks.map(b => b.id)
        patch.moveBlock(patch.selected, ids.indexOf(patch.selected) + delta)
    }

    FileDialog {
        id: openDialog
        title: qsTr("Open preset")
        nameFilters: [qsTr("GT-1 presets (*.tsl)"), qsTr("All files (*)")]
        onAccepted: { if (patch.openFile(selectedFile)) win.tab = "editor" }
    }
    FileDialog {
        id: saveDialog
        title: qsTr("Save preset")
        fileMode: FileDialog.SaveFile
        defaultSuffix: "tsl"
        currentFile: patch.fileUrl.toString() !== "" ? patch.fileUrl : ""
        nameFilters: [qsTr("GT-1 presets (*.tsl)")]
        onAccepted: { if (patch.saveFile(selectedFile) && win.afterSave) win.afterSave(); win.afterSave = null }
        onRejected: win.afterSave = null
    }
    UpdatePopup {
        id: updatePopup
        parent: Overlay.overlay
        x: parent ? parent.width - width - 12 : 0
        y: parent ? parent.height - height - 34 : 0
    }
    WriteDialog { id: writeDialog }
    UserPresetDialog {
        id: userPresetDialog
        onSaved: id => {
            win.lastUserPreset = id
            if (!userPresetDialog.editOnly) presetBar.showSaved(userPresets.find(id).title)
        }
    }
    FileDialog {
        id: backupDialog
        title: qsTr("Restore a backup")
        currentFolder: pedal.backupFolderUrl
        nameFilters: [qsTr("GT-1 slot backups (*.bin *.tsl)")]
        onAccepted: writeDialog.beginRestore(selectedFile)
    }
    // Screenshot mode (--dialog write) opens a dialog to check its layout.
    property string dialog: ""
    onDialogChanged: {
        if (dialog === "write") writeDialog.begin()
        if (dialog === "confirm") writeDialog.begin(1, "confirm")
        if (dialog === "setlist") { win.tab = "setlist"; setListLoader.item.openWrite() }
        // filter:<country>,<genre family>, e.g. filter:br,rock or filter:,metal
        if (dialog.startsWith("filter:")) { const f = dialog.slice(7).split(","); win.tab = "presets"; presetsLoader.item.region = f[0] || ""; presetsLoader.item.family = f[1] || "" }
        if (dialog === "names") { win.tab = "help"; helpLoader.item.category = "names" }
        if (dialog === "update") updatePopup.open()
        // The owner's presets: a few made up here (kept in memory in screenshots).
        if (dialog === "mypresets") win.screenshotUserPresets(3)
        if (dialog === "saveuserpreset") win.screenshotUserPresets(0)
        if (dialog === "mypresets") win.showUserPresets(userPresets.presets.length ? userPresets.presets[userPresets.presets.length - 1].id : "")
        if (dialog === "saveuserpreset") userPresetDialog.begin()
        // import:<file.tsl>, a path with forward slashes
        if (dialog.startsWith("import:")) { win.tab = "mine"; mineLoader.item.importFiles(["file:///" + dialog.slice(7).replace(/^\//, "")]) }
        if (dialog === "pedalswitch") { patch.setValue("preamp", "gain", 80); win.guarded(() => pedal.openCurrent(), true) }
        if (dialog.startsWith("help:")) {
            const h = dialog.slice(5).split(","); win.tab = "help"; const help = helpLoader.item; help.category = h[0]
            if (h[1]) Qt.callLater(() => help.selected = help.shown.find(e => e.type === h[1]) || help.selected)
        }
        if (dialog.startsWith("restore:")) writeDialog.beginRestore("file://" + dialog.slice(8))
    }
    function screenshotUserPresets(count) {
        if (userPresets.count > 0) return
        const made = [
            [qsTr("Clean for the verses"), qsTr("Neck pickup, light compression. Chorus only in the bridge."), "satisfaction"],
            [qsTr("Lead with delay"), qsTr("Push the guitar volume to the top for the solo."), ""],
            [qsTr("Rhythm crunch"), "", ""]
        ]
        for (const m of made.slice(0, count)) {
            const suggested = library.presets.find(p => p.id === (m[2] || "")) || library.presets[made.indexOf(m) * 7]
            patch.loadRecipe(suggested)
            patch.name = m[0].toUpperCase()
            userPresets.saveCurrent(m[0], m[1])
        }
    }
    SaveChangesDialog {
        id: discardDialog
        fromPedal: win.pendingFromPedal
        onSaveChosen: win.savePatch(() => win.runPending())
        onDiscardChosen: win.runPending()
        onCancelChosen: win.pendingAction = null
    }

    Item {
        anchors.fill: parent
        LayoutMirroring.enabled: Qt.application.layoutDirection === Qt.RightToLeft
        LayoutMirroring.childrenInherit: true

        ColumnLayout {
            anchors.fill: parent
            spacing: 0

            // Title bar
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: win.short_ ? 48 : 56
                color: Pal.bg
                RowLayout {
                    anchors.fill: parent; anchors.leftMargin: 18; anchors.rightMargin: 14; spacing: 12
                    Row {
                        spacing: 3
                        Rectangle { width: 7; height: 18; radius: 4; color: Pal.cream }
                        Rectangle { width: 7; height: 12; radius: 4; color: theme.accent; y: 6 }
                        Rectangle { width: 7; height: 15; radius: 4; color: Pal.taupe; y: 1.5 }
                    }
                    Text { Accessible.role: Accessible.StaticText; Accessible.name: text; text: "gt1"; color: Pal.text; font.family: Pal.ui; font.weight: Font.Bold; font.pixelSize: 20 }
                    Text { Accessible.role: Accessible.StaticText; Accessible.name: text; text: "editor"; color: Pal.muted; font.family: Pal.ui; font.pixelSize: 15; Layout.leftMargin: -6 }
                    Rectangle {
                        Layout.leftMargin: 14
                        implicitWidth: tabRow.width + 8; implicitHeight: 34; radius: 17; color: Pal.panel; border.color: Pal.line
                        Row {
                            id: tabRow; anchors.centerIn: parent; spacing: 2
                            Repeater {
                                model: [["editor", qsTr("Editor")], ["mine", userPresets.count ? qsTr("My presets") + " · " + userPresets.count : qsTr("My presets")], ["presets", qsTr("Presets")], ["setlist", setList.count ? qsTr("Set list") + " · " + setList.count : qsTr("Set list")], ["help", qsTr("Help")], ["credits", qsTr("Credits")]]
                                Rectangle {
                                    readonly property bool current: win.tab === modelData[0]
                                    width: tabText.implicitWidth + 26; height: 28; radius: 14
                                    color: current ? Pal.cream : (tabHover.hovered ? "#2e2b28" : "transparent")
                                    Text { id: tabText; anchors.centerIn: parent; text: modelData[1]; color: parent.current ? Pal.ink : Pal.text; font.family: Pal.ui; font.weight: parent.current ? Font.DemiBold : Font.Normal; font.pixelSize: 13 }
                                    HoverHandler { id: tabHover }
                                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.tab = modelData[0] }
                                    // A radio button: Windows only reports a tab as selected while it has the focus.
                                    Press { role: Accessible.RadioButton; name: modelData[1]; checkable: true; checked: parent.current; onActivated: win.tab = modelData[0] }
                                }
                            }
                        }
                    }
                    Rectangle {
                        visible: false
                        Layout.maximumWidth: 220
                        implicitWidth: tbPatch.implicitWidth + 24; implicitHeight: 26; radius: 13; color: Pal.cream
                        Text { id: tbPatch; anchors.centerIn: parent; width: Math.min(implicitWidth, 196); elide: Text.ElideRight; text: device.patchName; color: Pal.ink; font.family: Pal.ui; font.weight: Font.Bold; font.pixelSize: 14 }
                    }
                    Item { Layout.fillWidth: true }
                    Rectangle {
                        implicitWidth: pillRow.width + 26; implicitHeight: 32; radius: 16
                        color: Pal.panel; border.color: Pal.line
                        Row {
                            id: pillRow; anchors.centerIn: parent; spacing: 9
                            Rectangle {
                                width: 9; height: 9; radius: 4.5; anchors.verticalCenter: parent.verticalCenter
                                color: ({ connected: Pal.green, error: Pal.red })[device.state] || Pal.amber
                                SequentialAnimation on opacity { running: device.state === "searching" || device.state === "connecting"; loops: Animation.Infinite; NumberAnimation { to: 0.25; duration: 600 } NumberAnimation { to: 1; duration: 600 } }
                            }
                            Text {
                                Accessible.role: Accessible.StaticText; Accessible.name: text
                                width: Math.min(implicitWidth, win.narrow ? 120 : 360); elide: Text.ElideRight
                                text: device.state === "connected" ? "GT-1" : win.stateText[device.state]
                                color: Pal.text; font.family: Pal.label; font.weight: Font.DemiBold; font.pixelSize: 13; font.letterSpacing: 1.2; font.capitalization: Font.AllUppercase
                            }
                        }
                    }
                    Rectangle {
                        implicitWidth: rc.width + 28; implicitHeight: 32; radius: 16; color: "transparent"; border.color: Pal.line
                        Text { id: rc; anchors.centerIn: parent; text: qsTr("Reconnect"); color: Pal.text; font.family: Pal.ui; font.pixelSize: 13 }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: device.reconnect() }
                        Press { name: qsTr("Reconnect"); onActivated: device.reconnect() }
                    }
                }
                Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: Pal.lineSoft }
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 0

                Sidebar {
                    visible: !win.narrow && win.tab === "editor"
                    onOpenSlot: index => win.guarded(() => pedal.open(index))
                    onRestoreRequested: backupDialog.open()
                    Layout.preferredWidth: win.width < 1280 ? 250 : 300
                    Layout.fillHeight: true
                }
                Rectangle { visible: !win.narrow && win.tab === "editor"; Layout.fillHeight: true; width: 1; color: Pal.lineSoft }

                StackLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    currentIndex: win.tabIds.indexOf(win.tab)

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.margins: win.short_ ? 12 : 18
                    spacing: win.short_ ? 8 : 12

                    PresetBar {
                        id: presetBar
                        Layout.fillWidth: true
                        onUserPresetRequested: userPresetDialog.begin()
                        onUserPresetsShown: win.showUserPresets(win.lastUserPreset)
                        onNewRequested: win.guarded(() => patch.newPatch())
                        onOpenRequested: win.guarded(() => openDialog.open())
                        onSaveRequested: win.savePatch()
                        onSaveAsRequested: saveDialog.open()
                        onWriteRequested: writeDialog.begin()
                    }

                    SectionLabel { text: qsTr("Signal chain") + "  ·  " + qsTr("drag a block to move it") }
                    Flickable {
                        Layout.fillWidth: true
                        Layout.preferredHeight: (win.short_ ? 80 : 100) + 8
                        contentWidth: chainRow.width
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds
                        flickableDirection: Flickable.HorizontalFlick
                        interactive: false // dragging moves blocks; scroll with the bar
                        ScrollBar.horizontal: ScrollBar { policy: chainRow.width > parent.width ? ScrollBar.AsNeeded : ScrollBar.AlwaysOff }
                        Row {
                            id: chainRow
                            y: 4
                            spacing: 0
                            readonly property real tileW: Math.max(62, Math.min(92, (parent.parent.width - 110) / patch.blocks.length - 8))
                            Rectangle { width: 40; height: 24; radius: 12; color: "transparent"; border.color: Pal.line; anchors.verticalCenter: parent.verticalCenter
                                Text { anchors.centerIn: parent; text: "IN"; color: Pal.muted; font.family: Pal.label; font.weight: Font.DemiBold; font.pixelSize: 12; font.letterSpacing: 1.6 } }
                            Repeater {
                                model: patch.blocks
                                Row {
                                    anchors.verticalCenter: parent.verticalCenter
                                    Rectangle { width: 8; height: 2; color: Pal.line; anchors.verticalCenter: parent.verticalCenter }
                                    ChainTile { block: modelData; number: index + 1; width: chainRow.tileW; height: win.short_ ? 80 : 100; step: chainRow.tileW + 8 }
                                }
                            }
                            Rectangle { width: 8; height: 2; color: Pal.line; anchors.verticalCenter: parent.verticalCenter }
                            Rectangle { width: 48; height: 24; radius: 12; color: "transparent"; border.color: Pal.line; anchors.verticalCenter: parent.verticalCenter
                                Text { anchors.centerIn: parent; text: "OUT"; color: Pal.muted; font.family: Pal.label; font.weight: Font.DemiBold; font.pixelSize: 12; font.letterSpacing: 1.6 } }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: 14
                        Stage { Layout.fillWidth: true; Layout.fillHeight: true }
                        Readout {
                            visible: !win.narrow
                            Layout.preferredWidth: win.width < 1280 ? 220 : 250
                            Layout.fillHeight: true
                        }
                    }

                    MidiMonitor {
                        id: monitor
                        Layout.fillWidth: true
                        Layout.preferredHeight: collapsed ? 36 : (win.short_ ? 124 : 160)
                    }
                }

                // Built at start-up, behind the splash (see PageLoader).
                PageLoader {
                    id: mineLoader
                    tabName: "mine"; order: 0
                    sourceComponent: PresetsPage {
                        source: "mine"
                        onLoadRequested: recipe => win.guarded(() => { patch.loadRecipe(recipe); win.tab = "editor" })
                    }
                }
                PageLoader {
                    id: presetsLoader
                    tabName: "presets"; order: 1
                    sourceComponent: PresetsPage {
                        onLoadRequested: recipe => win.guarded(() => { patch.loadRecipe(recipe); win.tab = "editor" })
                    }
                }
                PageLoader { id: setListLoader; tabName: "setlist"; order: 2; sourceComponent: SetListPage {} }
                PageLoader { id: helpLoader; tabName: "help"; order: 3; sourceComponent: HelpPage {} }
                PageLoader { id: creditsLoader; tabName: "credits"; order: 4; sourceComponent: CreditsPage {} }
                }
            }

            // Status bar
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 26
                color: "#0e0e0d"
                Rectangle { width: parent.width; height: 1; color: Pal.lineSoft }
                Row {
                    anchors.verticalCenter: parent.verticalCenter; x: 16; spacing: 18
                    Text {
                        Accessible.role: Accessible.StaticText; Accessible.name: text
                        // The connection, read out when it changes.
                        onTextChanged: () => Accessible.announce(text)
                        text: win.stateText[device.state] + (device.error ? ": " + win.errorText(device.error) : "")
                        color: device.state === "connected" ? Pal.green : Pal.muted; font.family: Pal.ui; font.pixelSize: 12
                    }
                    Text { Accessible.role: Accessible.StaticText; Accessible.name: text; visible: !win.narrow; text: device.portName ? qsTr("Port %1").arg(device.portName) : qsTr("No port"); color: Pal.muted; font.family: Pal.ui; font.pixelSize: 12 }
                    Text { Accessible.role: Accessible.StaticText; Accessible.name: text
                           onTextChanged: () => { if (text !== "") Accessible.announce(text) }
                           visible: pedal.status !== ""; text: pedal.status; color: pedal.failed ? Pal.red : Pal.amber; font.family: Pal.ui; font.pixelSize: 12 }
                }
                Row {
                    anchors.right: parent.right; anchors.rightMargin: 16; anchors.verticalCenter: parent.verticalCenter
                    spacing: 0
                    Text { Accessible.role: Accessible.StaticText; Accessible.name: text; visible: !win.narrow; text: qsTr("Unofficial editor · "); color: Pal.muted; font.family: Pal.ui; font.pixelSize: 12 }
                    // The version: click to look for an update.
                    Text {
                        id: versionLink
                        text: "v" + Qt.application.version + (updater.state === "available" ? "  ·  " + qsTr("update to %1").arg(updater.latest) : "")
                        color: updater.state === "available" ? Pal.amber : (versionHover.hovered ? Pal.text : Pal.muted)
                        font.family: Pal.ui; font.pixelSize: 12; font.underline: versionHover.hovered
                        HoverHandler { id: versionHover; cursorShape: Qt.PointingHandCursor }
                        TapHandler { onTapped: updatePopup.opened ? updatePopup.close() : updatePopup.open() }
                        Press { name: qsTr("Check for updates") + ", " + versionLink.text; ringRadius: 4; onActivated: updatePopup.opened ? updatePopup.close() : updatePopup.open() }
                        ToolTip.visible: versionHover.hovered && !updatePopup.opened
                        ToolTip.delay: 500
                        ToolTip.text: qsTr("Check for updates")
                    }
                    Text { visible: !win.narrow; text: "  ·  "; color: Pal.muted; font.family: Pal.ui; font.pixelSize: 12 }
                    Text {
                        visible: !win.narrow
                        text: qsTr("Credits")
                        color: creditsHover.hovered ? Pal.text : Pal.muted
                        font.family: Pal.ui; font.pixelSize: 12; font.underline: creditsHover.hovered
                        HoverHandler { id: creditsHover; cursorShape: Qt.PointingHandCursor }
                        TapHandler { onTapped: win.tab = "credits" }
                        Press { role: Accessible.Link; name: qsTr("Credits"); ringRadius: 4; onActivated: win.tab = "credits" }
                    }
                    Text { Accessible.role: Accessible.StaticText; Accessible.name: text; visible: !win.narrow; text: qsTr("  ·  ? shortcuts"); color: Pal.muted; font.family: Pal.ui; font.pixelSize: 12 }
                }
            }
        }

        // Shortcut overlay
        Rectangle {
            anchors.fill: parent
            visible: win.helpVisible
            color: "#aa000000"
            Accessible.role: Accessible.Dialog
            Accessible.name: qsTr("Shortcuts")
            MouseArea { anchors.fill: parent; onClicked: win.helpVisible = false }
            Rectangle {
                anchors.centerIn: parent
                width: 480; height: helpCol.height + 40; radius: 22; color: Pal.cream
                Column {
                    id: helpCol; x: 24; y: 20; width: parent.width - 48; spacing: 8
                    Text { Accessible.role: Accessible.StaticText; Accessible.name: text; text: qsTr("Shortcuts"); color: Pal.ink; font.family: Pal.ui; font.weight: Font.Bold; font.pixelSize: 24 }
                    Repeater {
                        model: [
                            ["1 … 0", qsTr("Select a block")],
                            ["[  ]", qsTr("Previous / next block")],
                            ["{  }", qsTr("Move the selected block left / right")],
                            ["T", qsTr("Turn the selected block on or off")],
                            ["↑ ↓", qsTr("Change the focused knob (Shift: ×10)")],
                            ["R", qsTr("Reread the patch name")],
                            ["M", qsTr("Show or hide the MIDI monitor")],
                            ["Ctrl+N", qsTr("New preset")],
                            ["Ctrl+O", qsTr("Open a preset")],
                            ["Ctrl+S", qsTr("Save the preset")],
                            ["Ctrl+B", qsTr("Save to My presets")],
                            ["Tab", qsTr("Next control (Enter or Space: press it)")],
                            ["← ↑ ↓ →", qsTr("Move in a list (Alt+↑ ↓: move a song)")],
                            ["Ctrl+Tab", qsTr("Next tab (with Shift: previous)")],
                            ["Ctrl+1…9", qsTr("Go to a tab (9: the last one)")],
                            ["F1", qsTr("Help: every amp and effect")],
                            ["?", qsTr("Show or hide this help")],
                            ["Q", qsTr("Quit")]
                        ]
                        Row {
                            spacing: 14
                            Accessible.role: Accessible.StaticText
                            Accessible.name: modelData[0] + ": " + modelData[1]
                            Rectangle { width: 76; height: 24; radius: 6; color: Pal.ink
                                Text { anchors.centerIn: parent; text: modelData[0]; color: Pal.cream; font.family: Pal.mono; font.pixelSize: 12 } }
                            Text { text: modelData[1]; color: Pal.ink; font.family: Pal.ui; font.pixelSize: 14; anchors.verticalCenter: parent.verticalCenter }
                        }
                    }
                }
            }
        }
    }
}
