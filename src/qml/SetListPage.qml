// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// Set list: suggested presets and the owner's own (My presets) in the order
// they go into the GT-1's user patches (U01-U99). Pick songs on the right, order them on the left, then
// write them all; every slot is backed up before it is replaced.
Item {
    id: page

    property string query: ""
    property string region: ""
    // library.presets converts every preset from C++ on each read: read it once.
    // The owner's presets come first.
    readonly property var all: userPresets.presets.concat(library.presets)
    readonly property var byId: {
        const map = {}
        for (const p of all) map[p.id] = p
        return map
    }
    // Presets, and slots kept as they are on the GT-1 (custom patches).
    readonly property var entries: setList.ids.map(id => setList.isCustom(id)
        ? ({ id: id, custom: true, patchName: setList.customName(id) })
        : page.byId[id]).filter(p => !!p)
    readonly property int toWrite: entries.filter(e => !e.custom).length
    readonly property var regions: [["", qsTr("All")], ["mine", qsTr("My presets")], ["world", qsTr("International")], ["br", qsTr("Brazil")], ["fr", qsTr("France")], ["de", qsTr("Germany")], ["es", qsTr("Spain")], ["it", qsTr("Italy")]]
    readonly property var choices: all.filter(p => {
        if (region === "mine") { if (!p.user) return false }
        else if (region && p.region !== region) return false
        const q = query.trim().toLowerCase()
        return !q || [p.song, p.artist, p.guitarist, p.patchName, p.notes].join(" ").toLowerCase().indexOf(q) >= 0
    })
    readonly property bool connected: pedal.available
    readonly property bool working: pedal.batchTotal > 0

    // Opens the write confirmation (also used by --dialog setlist).
    function openWrite() { writeList.begin() }
    // Builds the list from the patches on the GT-1, asking first if that
    // replaces a list made here.
    function readFromUnit() {
        if (setList.count > 0) readConfirm.open()
        else win.readSetListFromUnit()
    }

    // The tag on each entry: one of the editor's presets, one of the owner's
    // (My presets), or another patch.
    component Tag: Rectangle {
        property bool custom: false
        property bool user: false
        implicitWidth: tagText.implicitWidth + 14; implicitHeight: 18; radius: 9
        color: custom ? "transparent" : user ? "#2a9fe0a0" : "#2a" + theme.accent.toString().slice(1)
        border.color: custom ? Pal.line : "transparent"
        Text {
            id: tagText; anchors.centerIn: parent
            text: parent.custom ? qsTr("Custom") : parent.user ? qsTr("My preset") : qsTr("gt1-editor preset")
            color: parent.custom ? Pal.muted : parent.user ? "#9fe0a0" : Qt.lighter(theme.accent, 1.3)
            font.family: Pal.ui; font.pixelSize: 10; font.weight: Font.DemiBold
        }
    }

    function slotName(position) {
        const s = pedal.userSlots[setList.firstSlot + position]
        return s ? s.name : ""
    }

    component Pill: Rectangle {
        id: pill
        property string label
        property bool primary: false
        property bool current: false
        // What a screen reader says, when the label is only a sign.
        property string spoken
        property bool choice: false // one of a set: says whether it is the chosen one
        signal clicked()
        implicitWidth: pillText.implicitWidth + 28; implicitHeight: 34; radius: 17
        opacity: enabled ? 1 : 0.4
        color: primary ? (pillHover.hovered && enabled ? Qt.lighter(theme.accent, 1.1) : theme.accent)
                       : current ? Pal.cream : (pillHover.hovered && enabled ? "#2e2b28" : "transparent")
        border.color: primary ? "transparent" : (current ? Pal.cream : Pal.line)
        Text { id: pillText; anchors.centerIn: parent; text: pill.label; color: pill.primary ? theme.accentForeground : (pill.current ? Pal.ink : Pal.text); font.family: Pal.ui; font.pixelSize: 13; font.weight: pill.primary ? Font.DemiBold : Font.Normal }
        HoverHandler { id: pillHover; cursorShape: pill.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor }
        TapHandler { enabled: pill.enabled; onTapped: pill.clicked() }
        Press { name: pill.spoken || pill.label; role: pill.choice ? Accessible.RadioButton : Accessible.Button; checkable: pill.choice; checked: pill.current; onActivated: pill.clicked() }
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: 18
        spacing: 16

        // ── The set list, in slot order ─────────────────────────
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
                    Text { Accessible.role: Accessible.StaticText; Accessible.name: text; Layout.fillWidth: true; elide: Text.ElideRight; text: qsTr("Set list"); color: Pal.text; font.family: Pal.ui; font.weight: Font.Bold; font.pixelSize: 24; font.letterSpacing: -0.5 }
                    Text {
                        Accessible.role: Accessible.StaticText; Accessible.name: text
                        Layout.fillWidth: true; wrapMode: Text.WordWrap; maximumLineCount: 2; elide: Text.ElideRight
                        text: qsTr("%1 of %2 slots · %3 to %4").arg(setList.count).arg(setList.room).arg(setList.slotLabel(0)).arg(setList.count ? setList.slotLabel(setList.count - 1) : setList.slotLabel(0))
                        color: Pal.muted; font.family: Pal.ui; font.pixelSize: 13
                    }
                }
                // First slot: where the list starts on the GT-1.
                Row {
                    spacing: 6
                    Text { Accessible.role: Accessible.StaticText; Accessible.name: text; anchors.verticalCenter: parent.verticalCenter; text: qsTr("Start at"); color: Pal.muted; font.family: Pal.ui; font.pixelSize: 12 }
                    Pill { label: "−"; spoken: qsTr("Start one slot earlier"); enabled: !page.working && setList.firstSlot > 0; onClicked: setList.firstSlot = setList.firstSlot - 1 }
                    Rectangle {
                        width: 52; height: 34; radius: 8; color: "#1d1c1a"
                        Text { anchors.centerIn: parent; text: setList.slotLabel(0); color: "#9fe0a0"; font.family: Pal.mono; font.pixelSize: 14 }
                        Accessible.role: Accessible.StaticText
                        Accessible.name: qsTr("Start at") + " " + setList.slotLabel(0)
                    }
                    Pill { label: "+"; spoken: qsTr("Start one slot later"); enabled: !page.working && setList.firstSlot < setList.capacity - 1; onClicked: setList.firstSlot = setList.firstSlot + 1 }
                }
                Pill { label: qsTr("Read from the GT-1"); enabled: page.connected && !page.working; onClicked: page.readFromUnit() }
                Pill { label: qsTr("Clear"); enabled: !page.working && setList.count > 0; onClicked: setList.clear() }
                Pill {
                    primary: true
                    label: qsTr("Write to the GT-1")
                    enabled: page.connected && !pedal.busy && !page.working && page.toWrite > 0
                    onClicked: writeList.begin()
                }
            }
            Text {
                Accessible.role: Accessible.StaticText; Accessible.name: text
                Layout.fillWidth: true; wrapMode: Text.WordWrap
                visible: !page.connected
                text: device.state === "connected" ? qsTr("Reading the patch names…") : qsTr("Connect the GT-1 to write the set list. You can build and order it now.")
                color: Pal.muted; font.family: Pal.ui; font.pixelSize: 12
            }

            Text {
                Accessible.role: Accessible.StaticText; Accessible.name: text
                Layout.fillWidth: true; wrapMode: Text.WordWrap
                visible: win.setListNotice !== ""
                text: win.setListNotice
                color: Pal.muted; font.family: Pal.ui; font.pixelSize: 12
            }
            ListView {
                id: list
                property int focusIndex: 0 // the row that takes Tab (see Press)
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                spacing: 4
                model: page.entries
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: ScrollBar {}
                move: Transition { NumberAnimation { properties: "y"; duration: 120 } }
                Accessible.role: Accessible.List
                Accessible.name: qsTr("Set list")
                // After a move or a removal by keyboard the rows are rebuilt:
                // the focus goes back to the song at `to`, or to its button
                // `button` (0 up, 1 down) when that was what moved it.
                function refocus(to, button) {
                    Qt.callLater(() => {
                        if (count === 0) return
                        focusIndex = Math.max(0, Math.min(count - 1, to))
                        positionViewAtIndex(focusIndex, ListView.Contain)
                        const item = itemAtIndex(focusIndex)
                        if (!item) return
                        const b = button === undefined ? null : item.buttonPress(button)
                        if (b && b.enabled) b.forceActiveFocus(Qt.TabFocusReason)
                        else item.press.forceActiveFocus(Qt.TabFocusReason)
                    })
                }

                delegate: Rectangle {
                    id: row
                    required property var modelData
                    required property int index
                    readonly property string replaced: page.slotName(index)
                    property alias press: rowPress
                    width: list.width - 10; height: 56; radius: 14
                    function buttonPress(i) {
                        const b = buttonRepeater.itemAt(i)
                        return b ? b.press : null
                    }
                    function shift(delta, button) {
                        const to = index + delta
                        if (page.working || to < 0 || to >= page.entries.length) return
                        const view = list // this row is gone once the list changes
                        setList.move(index, to)
                        view.refocus(to, button)
                    }
                    function drop() {
                        if (page.working) return
                        const at = index, view = list
                        setList.removeAt(at)
                        view.refocus(at)
                    }
                    // Arrows walk the list; Alt+Up / Alt+Down move the song to
                    // another slot; Delete takes it out. Tab goes on to this
                    // row's own buttons (up, down, remove), then leaves the list.
                    Press {
                        id: rowPress
                        container: list; index: row.index
                        role: Accessible.ListItem
                        name: setList.slotLabel(row.index) + " " + rowTitle.text + ", " + rowSub.text
                        description: replacedText.visible ? replacedText.text : ""
                        onOtherKey: event => {
                            const alt = event.modifiers & (Qt.AltModifier | Qt.ControlModifier)
                            if (alt && event.key === Qt.Key_Up) row.shift(-1)
                            else if (alt && event.key === Qt.Key_Down) row.shift(1)
                            else if (event.key === Qt.Key_Delete || event.key === Qt.Key_Backspace) row.drop()
                            else return
                            event.accepted = true
                        }
                    }
                    color: dragArea.drag.active ? "#33302c" : (rowHover.hovered ? "#262421" : Pal.panel)
                    border.color: dragArea.drag.active ? theme.accent : Pal.lineSoft
                    z: dragArea.drag.active ? 2 : 1
                    HoverHandler { id: rowHover }

                    // Drag the grip to move the song to another slot.
                    Text {
                        id: grip
                        x: 10; anchors.verticalCenter: parent.verticalCenter
                        text: "⋮⋮"; color: Pal.faint; font.pixelSize: 16
                        MouseArea {
                            id: dragArea
                            anchors.fill: parent; anchors.margins: -8
                            enabled: !page.working
                            cursorShape: Qt.SizeVerCursor
                            property int from: -1
                            drag.target: row
                            drag.axis: Drag.YAxis
                            onPressed: from = row.index
                            onReleased: {
                                const to = Math.max(0, Math.min(page.entries.length - 1, Math.round((row.y) / (row.height + list.spacing))))
                                if (from >= 0 && to !== from) setList.move(from, to)
                                else list.forceLayout()
                                from = -1
                            }
                        }
                    }
                    Rectangle {
                        x: 32; anchors.verticalCenter: parent.verticalCenter
                        width: 46; height: 26; radius: 6; color: "#1d1c1a"
                        Text { anchors.centerIn: parent; text: setList.slotLabel(row.index); color: "#9fe0a0"; font.family: Pal.mono; font.pixelSize: 12 }
                    }
                    readonly property bool custom: !!modelData.custom
                    // Already in its slot: writing would change nothing visible.
                    readonly property bool inPlace: !custom && replaced !== "" && patch.displayName(modelData.patchName).trim().toUpperCase() === replaced.trim().toUpperCase()
                    Column {
                        x: 90; anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 90 - 250
                        spacing: 1
                        Row {
                            width: parent.width; spacing: 8
                            Text {
                                id: rowTitle
                                width: Math.min(implicitWidth, parent.width - rowTag.width - 8); elide: Text.ElideRight
                                // A custom slot shows what the GT-1 holds there now.
                                text: row.custom ? (page.connected && row.replaced ? row.replaced : row.modelData.patchName) || "—" : row.modelData.song
                                color: Pal.text; font.family: row.custom ? Pal.mono : Pal.ui; font.weight: Font.DemiBold; font.pixelSize: 14
                            }
                            Tag { id: rowTag; custom: row.custom; user: !!row.modelData.user; anchors.verticalCenter: parent.verticalCenter }
                        }
                        Text {
                            id: rowSub
                            width: parent.width; elide: Text.ElideRight
                            text: row.custom ? qsTr("Kept as it is on the GT-1") : (row.modelData.user ? qsTr("My preset") : row.modelData.artist) + "  ·  " + row.modelData.patchName
                            color: Pal.muted; font.family: Pal.ui; font.pixelSize: 11
                        }
                    }
                    // What is in that slot now and will be replaced.
                    Text {
                        id: replacedText
                        anchors.right: buttons.left; anchors.rightMargin: 10; anchors.verticalCenter: parent.verticalCenter
                        width: 140; elide: Text.ElideRight; horizontalAlignment: Text.AlignRight
                        visible: page.connected && !row.custom
                        text: row.inPlace ? qsTr("on the GT-1") : row.replaced ? qsTr("replaces %1").arg(row.replaced) : ""
                        color: row.inPlace ? "#7fbf86" : Pal.faint; font.family: Pal.ui; font.pixelSize: 11
                    }
                    Row {
                        id: buttons
                        anchors.right: parent.right; anchors.rightMargin: 8; anchors.verticalCenter: parent.verticalCenter
                        spacing: 2
                        Repeater {
                            id: buttonRepeater
                            model: [["↑", -1], ["↓", 1], ["×", 0]]
                            Rectangle {
                                required property var modelData
                                required property int index
                                property alias press: buttonPress
                                width: 28; height: 28; radius: 14
                                readonly property bool ok: !page.working && (modelData[1] === 0 || (row.index + modelData[1] >= 0 && row.index + modelData[1] < page.entries.length))
                                opacity: ok ? 1 : 0.3
                                color: btnHover.hovered && ok ? "#3a3733" : "transparent"
                                Text { anchors.centerIn: parent; text: modelData[0]; color: Pal.text; font.pixelSize: 14 }
                                HoverHandler { id: btnHover; cursorShape: parent.ok ? Qt.PointingHandCursor : Qt.ArrowCursor }
                                TapHandler {
                                    enabled: parent.ok
                                    onTapped: modelData[1] === 0 ? setList.removeAt(row.index) : setList.move(row.index, row.index + modelData[1])
                                }
                                // Tab stops only in the row that has the focus:
                                // 97 rows of three buttons would be too many.
                                Press {
                                    id: buttonPress
                                    tabStop: list.focusIndex === row.index; enabled: parent.ok
                                    name: [qsTr("Move up"), qsTr("Remove"), qsTr("Move down")][modelData[1] + 1] + ": " + rowTitle.text
                                    onActivated: modelData[1] === 0 ? row.drop() : row.shift(modelData[1], parent.index)
                                }
                            }
                        }
                    }
                }
                Text {
                    anchors.centerIn: parent; width: parent.width * 0.7
                    horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap
                    visible: page.entries.length === 0
                    text: qsTr("Empty. Add songs from the list on the right: they go into the GT-1 in this order, one per user slot. Or read the patches already on the GT-1.")
                    color: Pal.muted; font.family: Pal.ui; font.pixelSize: 14
                }
            }
        }

        // ── Songs to add ─────────────────────────────────────────
        Rectangle {
            Layout.preferredWidth: Math.min(420, page.width * 0.4)
            Layout.fillHeight: true
            radius: 22
            color: Pal.panel
            border.color: Pal.lineSoft

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 10

                Text { Accessible.role: Accessible.StaticText; Accessible.name: text; text: qsTr("Add songs"); color: Pal.text; font.family: Pal.ui; font.weight: Font.Bold; font.pixelSize: 18 }
                Field {
                    Layout.fillWidth: true
                    placeholder: qsTr("Search song, artist, guitarist")
                    onTextChanged: page.query = text
                }
                Flow {
                    Layout.fillWidth: true
                    spacing: 6
                    Repeater {
                        model: page.regions
                        Pill { implicitHeight: 28; choice: true; label: modelData[1]; current: page.region === modelData[0]; onClicked: page.region = modelData[0] }
                    }
                }
                ListView {
                    id: choiceList
                    property int focusIndex: 0 // the row that takes Tab (see Press)
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    model: page.choices
                    boundsBehavior: Flickable.StopAtBounds
                    ScrollBar.vertical: ScrollBar {}
                    Accessible.role: Accessible.List
                    Accessible.name: qsTr("Add songs")
                    delegate: Rectangle {
                        id: choice
                        required property var modelData
                        required property int index
                        property alias press: choicePress
                        readonly property bool inList: setList.ids.indexOf(modelData.id) >= 0
                        readonly property bool canAdd: inList || setList.count < setList.room
                        width: choiceList.width - 10; height: 46; radius: 10
                        color: choiceHover.hovered ? "#2e2b28" : "transparent"
                        opacity: canAdd ? 1 : 0.45
                        Rectangle {
                            x: 8; anchors.verticalCenter: parent.verticalCenter
                            width: 20; height: 20; radius: 5
                            color: choice.inList ? theme.accent : "transparent"
                            border.color: choice.inList ? theme.accent : Pal.line
                            Text { anchors.centerIn: parent; visible: choice.inList; text: "✓"; color: theme.accentForeground; font.pixelSize: 13; font.weight: Font.Bold }
                        }
                        Column {
                            x: 38; anchors.verticalCenter: parent.verticalCenter; width: parent.width - 46
                            Text { width: parent.width; elide: Text.ElideRight; text: choice.modelData.song; color: Pal.text; font.family: Pal.ui; font.pixelSize: 13; font.weight: Font.DemiBold }
                            Text {
                                width: parent.width; elide: Text.ElideRight
                                text: choice.modelData.user ? qsTr("My preset") + " · " + choice.modelData.patchName : choice.modelData.artist + (choice.modelData.year ? " · " + choice.modelData.year : "")
                                color: choice.modelData.user ? "#9fe0a0" : Pal.muted; font.family: Pal.ui; font.pixelSize: 11
                            }
                        }
                        HoverHandler { id: choiceHover; cursorShape: choice.canAdd && !page.working ? Qt.PointingHandCursor : Qt.ArrowCursor }
                        TapHandler { enabled: choice.canAdd && !page.working; onTapped: setList.toggle(choice.modelData.id) }
                        Press {
                            id: choicePress
                            container: choiceList; index: choice.index
                            role: Accessible.CheckBox; checkable: true; checked: choice.inList
                            name: choice.modelData.song + ", " + (choice.modelData.user ? qsTr("My preset") : choice.modelData.artist)
                            onActivated: if (choice.canAdd && !page.working) setList.toggle(choice.modelData.id)
                        }
                    }
                }
                Text {
                    Accessible.role: Accessible.StaticText; Accessible.name: text
                    Layout.fillWidth: true; wrapMode: Text.WordWrap
                    text: setList.count >= setList.room
                          ? qsTr("The list is full: the GT-1 has %1 user slots from %2 to U99.").arg(setList.room).arg(setList.slotLabel(0))
                          : qsTr("%1 songs listed · click to add or remove").arg(page.choices.length)
                    color: setList.count >= setList.room ? Pal.amber : Pal.muted; font.family: Pal.ui; font.pixelSize: 11
                }
            }
        }
    }

    // ── Replacing this list with the GT-1's patches ─────────────
    Popup {
        id: readConfirm
        modal: true
        focus: true
        onOpened: readCancel.forceActiveFocus(Qt.TabFocusReason)
        anchors.centerIn: Overlay.overlay
        width: Math.min(460, (Overlay.overlay ? Overlay.overlay.width : 500) - 40)
        padding: 24
        background: Rectangle { radius: 22; color: Pal.cream }
        contentItem: Column {
            spacing: 14
            Text { Accessible.role: Accessible.StaticText; Accessible.name: text; width: parent.width; wrapMode: Text.WordWrap; text: qsTr("Read the set list from the GT-1?"); color: Pal.ink; font.family: Pal.ui; font.weight: Font.Bold; font.pixelSize: 20 }
            Text {
                Accessible.role: Accessible.StaticText; Accessible.name: text
                width: parent.width; wrapMode: Text.WordWrap
                text: qsTr("The list here is replaced by the 99 patches on the GT-1, U01 to U99. Nothing is written to the pedal.")
                color: Pal.inkMuted; font.family: Pal.ui; font.pixelSize: 14
            }
            Row {
                anchors.right: parent.right; spacing: 10
                Rectangle {
                    width: cancelText.implicitWidth + 32; height: 40; radius: 20; color: cancelHover.hovered ? "#14000000" : "transparent"; border.color: "#33000000"
                    Text { id: cancelText; anchors.centerIn: parent; text: qsTr("Cancel"); color: Pal.ink; font.family: Pal.ui; font.pixelSize: 14; font.weight: Font.DemiBold }
                    HoverHandler { id: cancelHover; cursorShape: Qt.PointingHandCursor }
                    TapHandler { onTapped: readConfirm.close() }
                    Press { id: readCancel; name: qsTr("Cancel"); ringColor: Pal.ink; onActivated: readConfirm.close() }
                }
                Rectangle {
                    width: readText.implicitWidth + 32; height: 40; radius: 20; color: "#1d1c1a"
                    Text { id: readText; anchors.centerIn: parent; text: qsTr("Read from the GT-1"); color: Pal.cream; font.family: Pal.ui; font.pixelSize: 14; font.weight: Font.DemiBold }
                    HoverHandler { cursorShape: Qt.PointingHandCursor }
                    TapHandler { onTapped: { readConfirm.close(); win.readSetListFromUnit() } }
                    Press { name: qsTr("Read from the GT-1"); ringColor: Pal.ink; onActivated: { readConfirm.close(); win.readSetListFromUnit() } }
                }
            }
        }
    }

    // ── Writing the whole list ───────────────────────────────────
    Popup {
        id: writeList
        modal: true
        focus: true
        // The keyboard starts on "I understand"; then on the button left.
        function focusStep() {
            if (!opened) return
            if (stage === "confirm") understoodPress.forceActiveFocus(Qt.TabFocusReason)
            else if (stage === "working") stopButton.press.forceActiveFocus(Qt.TabFocusReason)
            else closeButton.press.forceActiveFocus(Qt.TabFocusReason)
        }
        onOpened: focusStep()
        onStageChanged: Qt.callLater(focusStep)
        anchors.centerIn: Overlay.overlay
        width: Math.min(560, (Overlay.overlay ? Overlay.overlay.width : 600) - 40)
        height: Math.min(620, (Overlay.overlay ? Overlay.overlay.height : 700) - 40)
        padding: 0
        closePolicy: page.working ? Popup.NoAutoClose : Popup.CloseOnEscape | Popup.CloseOnPressOutside
        property string stage: "confirm" // confirm, working, done
        property bool understood: false
        property bool ok: false
        property int done: 0

        function begin() {
            understood = false
            stage = "confirm"
            open()
        }
        function start() {
            // A custom slot goes as an empty recipe: kept as it is.
            if (pedal.writeRecipes(setList.firstSlot, page.entries.map(e => e.custom ? ({}) : e)))
                stage = "working"
        }
        Connections {
            target: pedal
            function onBatchFinished(ok, done) {
                if (writeList.stage !== "working") return
                writeList.ok = ok
                writeList.done = done
                writeList.stage = "done"
            }
        }

        background: Rectangle { radius: 22; color: Pal.cream }

        component DlgButton: Rectangle {
            id: db
            property string label
            property bool primary: false
            signal clicked()
            implicitWidth: dbText.implicitWidth + 32; implicitHeight: 40; radius: 20
            opacity: enabled ? 1 : 0.4
            color: primary ? "#b8432f" : (dbHover.hovered && enabled ? "#14000000" : "transparent")
            border.color: primary ? "transparent" : "#33000000"
            Text { id: dbText; anchors.centerIn: parent; text: db.label; color: db.primary ? Pal.cream : Pal.ink; font.family: Pal.ui; font.pixelSize: 14; font.weight: Font.DemiBold }
            HoverHandler { id: dbHover; cursorShape: db.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor }
            TapHandler { enabled: db.enabled; onTapped: db.clicked() }
            property alias press: dbPress
            Press { id: dbPress; name: db.label; ringColor: Pal.ink; onActivated: db.clicked() }
        }

        contentItem: ColumnLayout {
            anchors.fill: parent
            anchors.margins: 24
            spacing: 12

            Text { Accessible.role: Accessible.StaticText; Accessible.name: text; text: qsTr("Write the set list"); color: Pal.ink; font.family: Pal.ui; font.weight: Font.Bold; font.pixelSize: 24; font.letterSpacing: -0.5 }
            Text {
                Accessible.role: Accessible.StaticText; Accessible.name: text
                Layout.fillWidth: true; wrapMode: Text.WordWrap
                text: writeList.stage === "confirm"
                      ? qsTr("%n user slots will be replaced, from %1 to %2. Each one is backed up before it is written.", "", page.toWrite)
                            .arg(setList.slotLabel(0)).arg(setList.slotLabel(Math.max(0, page.entries.length - 1)))
                        + (page.toWrite < page.entries.length ? " " + qsTr("Custom slots stay as they are.") : "")
                      : writeList.stage === "working"
                      ? qsTr("Writing %1 of %2… Keep the GT-1 connected.").arg(Math.min(pedal.batchDone + 1, pedal.batchTotal)).arg(pedal.batchTotal)
                      : pedal.status
                color: writeList.stage === "done" && !writeList.ok && pedal.failed ? "#b8432f" : Pal.inkMuted
                font.family: Pal.ui; font.pixelSize: 14
            }

            // Progress
            Rectangle {
                Layout.fillWidth: true
                visible: writeList.stage !== "confirm"
                height: 8; radius: 4; color: "#22000000"
                Rectangle {
                    height: parent.height; radius: 4; color: theme.accent
                    width: parent.width * (writeList.stage === "done" ? writeList.done / Math.max(1, page.entries.length) : pedal.batchDone / Math.max(1, pedal.batchTotal))
                    Behavior on width { NumberAnimation { duration: 200 } }
                }
            }

            // Slot by slot: what goes in, what comes out.
            ListView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                model: page.entries
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: ScrollBar {}
                delegate: Item {
                    required property var modelData
                    required property int index
                    readonly property bool written: writeList.stage === "done" ? index < writeList.done : (writeList.stage === "working" && index < pedal.batchDone)
                    width: ListView.view.width - 10; height: 30
                    Text { Accessible.role: Accessible.StaticText; Accessible.name: text; x: 0; anchors.verticalCenter: parent.verticalCenter; text: setList.slotLabel(parent.index); color: Pal.inkMuted; font.family: Pal.mono; font.pixelSize: 12 }
                    Text {
                        Accessible.role: Accessible.StaticText; Accessible.name: text
                        x: 48; anchors.verticalCenter: parent.verticalCenter; width: parent.width - 48 - 24; elide: Text.ElideRight
                        text: parent.modelData.custom
                              ? (page.slotName(parent.index) || parent.modelData.patchName || "—") + "  ·  " + qsTr("kept")
                              : (page.slotName(parent.index) || "—") + "  →  " + parent.modelData.patchName
                        color: parent.modelData.custom ? Pal.inkMuted : Pal.ink; font.family: Pal.mono; font.pixelSize: 12
                    }
                    Text { anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; visible: parent.written; text: "✓"; color: "#2f7d3a"; font.pixelSize: 14; font.weight: Font.Bold }
                }
            }

            Text {
                Accessible.role: Accessible.StaticText; Accessible.name: text
                Layout.fillWidth: true; wrapMode: Text.WordWrap
                visible: writeList.stage === "done" && pedal.adjusted.length > 0
                text: qsTr("The GT-1 adjusted: %1").arg(pedal.adjusted.join(", "))
                color: Pal.inkMuted; font.family: Pal.ui; font.pixelSize: 12; maximumLineCount: 4; elide: Text.ElideRight
            }
            Text {
                Accessible.role: Accessible.StaticText; Accessible.name: text
                Layout.fillWidth: true; wrapMode: Text.WordWrap
                visible: writeList.stage !== "working"
                text: qsTr("Backups go to %1. Restore any slot with \"Restore a backup…\" in the editor.").arg(pedal.backupFolderShown)
                color: Pal.inkMuted; font.family: Pal.ui; font.pixelSize: 12
            }
            Row {
                visible: writeList.stage === "confirm"
                spacing: 10
                Rectangle {
                    width: 22; height: 22; radius: 5; anchors.verticalCenter: parent.verticalCenter
                    color: writeList.understood ? "#1d1c1a" : "transparent"; border.color: "#55000000"
                    Text { anchors.centerIn: parent; visible: writeList.understood; text: "✓"; color: Pal.cream; font.pixelSize: 13 }
                    TapHandler { onTapped: writeList.understood = !writeList.understood }
                    Press { id: understoodPress; role: Accessible.CheckBox; checkable: true; checked: writeList.understood; name: qsTr("I understand that these slots will be replaced."); ringColor: Pal.ink; onActivated: writeList.understood = !writeList.understood }
                }
                Text {
                    Accessible.role: Accessible.StaticText; Accessible.name: text
                    anchors.verticalCenter: parent.verticalCenter; width: writeList.width - 100; wrapMode: Text.WordWrap
                    text: qsTr("I understand that these slots will be replaced.")
                    color: Pal.ink; font.family: Pal.ui; font.pixelSize: 13
                    TapHandler { onTapped: writeList.understood = !writeList.understood }
                }
            }
            RowLayout {
                Layout.fillWidth: true
                spacing: 10
                Item { Layout.fillWidth: true }
                DlgButton {
                    id: stopButton
                    visible: writeList.stage === "working"
                    label: qsTr("Stop after this slot")
                    onClicked: pedal.cancelBatch()
                }
                DlgButton {
                    id: closeButton
                    visible: writeList.stage !== "working"
                    label: writeList.stage === "done" ? qsTr("Close") : qsTr("Cancel")
                    onClicked: writeList.close()
                }
                DlgButton {
                    visible: writeList.stage === "confirm"
                    primary: true
                    enabled: writeList.understood && page.connected && !pedal.busy
                    label: qsTr("Write %n slots", "", page.toWrite)
                    onClicked: writeList.start()
                }
            }
        }
    }
}
