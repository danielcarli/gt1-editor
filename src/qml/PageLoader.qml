// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick

// A tab page. Every page is built at start-up, behind the splash, before the
// window first shows: building them in the background after the window was
// up froze it for seconds (worst on Windows). Start-up takes a little longer,
// but the window never stalls afterwards.
//
// Asynchronous only so main.cpp can build it in slices while the splash
// animates; the window still shows only when every page is built.
Loader {
    id: loader
    property string tabName
    property int order
    active: true
    asynchronous: true
}
