// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick

// The drawing of a block (amp head, stompbox, delay and reverb units, EQ, gate,
// volume), the same in the editor and in the help cards. `source` is the patch
// it reads: the edited one, or a preview PatchModel.
Loader {
    id: visual
    property var source: patch
    property var block: ({})
    property var look: ({})   // illustration spec of the type (src/data/gear.json)
    readonly property real naturalWidth: item ? item.implicitWidth : 1
    readonly property real naturalHeight: item ? item.implicitHeight : 1

    sourceComponent: ({ amp: ampC, stomp: stompC, tape: tapeC, reverb: revC, eq: eqC, gate: gateC, volume: volC })[block.visual] || null

    Component { id: ampC; AmpHead { source: visual.source; block: visual.block; look: visual.look || ({}) } }
    Component { id: stompC; Stompbox { source: visual.source; block: visual.block; look: visual.look || ({}) } }
    Component { id: tapeC; EffectUnit { kind: "delay"; source: visual.source; block: visual.block } }
    Component { id: revC; EffectUnit { kind: "reverb"; source: visual.source; block: visual.block } }
    Component { id: eqC; EqCurve { source: visual.source; block: visual.block } }
    Component { id: gateC; GatePlot { source: visual.source; block: visual.block } }
    Component { id: volC; VolumeGauge { source: visual.source; block: visual.block } }
}
