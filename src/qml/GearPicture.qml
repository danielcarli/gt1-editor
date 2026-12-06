// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Gt1Editor 1.0
import "visuals"

// The picture of a gear entry (library.gear): the same drawing the editor
// shows for that type, on a preview patch, so a type looks alike everywhere.
// Speaker types and send/return have no block drawing and keep GearArt.
Item {
    id: pic
    property var entry: ({})
    clip: true

    // gear.json's "fx" types live in FX 1 (and FX 2). A function, not a
    // binding: onEntryChanged may run before a binding on entry is updated.
    function blockFor(e) {
        const b = e && e.block ? e.block : ""
        return b === "fx" ? "fx1" : (["sp_type", "send_return"].indexOf(b) >= 0 ? "" : b)
    }
    property var previewBlock: null
    PatchModel { id: preview }
    function update() {
        const id = blockFor(entry)
        if (!id || !entry.type) { previewBlock = null; return }
        preview.setType(id, entry.type)
        if (!preview.isOn(id)) preview.toggle(id)
        previewBlock = preview.block(id)
    }
    onEntryChanged: update()
    Component.onCompleted: update()

    BlockVisual {
        visible: pic.previewBlock !== null
        anchors.centerIn: parent
        enabled: false   // a picture: its knobs do not turn
        source: preview
        block: pic.previewBlock || ({})
        look: pic.entry && pic.entry.illustration ? pic.entry.illustration : ({})
        scale: Math.min(pic.width / naturalWidth, pic.height / naturalHeight)
    }
    GearArt {
        visible: pic.previewBlock === null
        anchors.fill: parent
        spec: pic.entry && pic.entry.illustration ? pic.entry.illustration : ({})
        caption: pic.entry && pic.entry.type ? pic.entry.type : ""
        speakers: { const m = /(\d)x\d/.exec(pic.entry && pic.entry.type || ""); return m ? Number(m[1]) : 0 }
    }
}
