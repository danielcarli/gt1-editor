import QtQuick

Rectangle {
    property alias text: label.text
    z: 100
    anchors.top: parent.bottom; anchors.topMargin: 6
    anchors.right: parent.right
    width: label.implicitWidth + 20; height: label.implicitHeight + 12; radius: 8
    color: "#0e0e0d"; border.color: Pal.line
    Text { id: label; anchors.centerIn: parent; color: Pal.text; font.family: Pal.ui; font.pixelSize: 12 }
}
