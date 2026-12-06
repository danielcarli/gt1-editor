import QtQuick

Item {
    property color color: "black"
    width: 12; height: 12
    opacity: 0.85
    Rectangle { anchors.fill: parent; radius: 6; color: "transparent"; border.width: 1.5; border.color: parent.color }
    Rectangle { anchors.centerIn: parent; width: 8; height: 1.5; rotation: 35; color: parent.color }
}
