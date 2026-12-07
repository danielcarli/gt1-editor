// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick

// A tab page built on demand. After start-up, Main lets the pages build in
// the background one at a time (win.warmed counts how many may): built
// asynchronously, so the window keeps responding. A tab opened before its
// turn builds at once. Screenshots build synchronously, so --dialog hooks
// can reach .item straight away.
Loader {
    id: loader
    property string tabName
    property int order
    readonly property bool wanted: win.tab === tabName
    active: wanted || win.warmed > order || item !== null
    asynchronous: !screenshotMode && !wanted
    // Opening the tab mid-way switches to a synchronous finish.
    onWantedChanged: if (wanted && status === Loader.Loading) asynchronous = false
    onLoaded: if (win.warmed === order + 1) win.warmed = order + 2

    Text {
        anchors.centerIn: parent
        visible: loader.status === Loader.Loading && loader.wanted
        text: qsTr("Loading…")
        color: Pal.muted; font.family: Pal.ui; font.pixelSize: 14
    }
}
