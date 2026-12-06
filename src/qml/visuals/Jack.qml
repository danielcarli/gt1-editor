import QtQuick

Rectangle {
    width: 24; height: 24; radius: 12
    gradient: Gradient { GradientStop { position: 0; color: "#c9c9c6" } GradientStop { position: 1; color: "#5a5a57" } }
    Rectangle { anchors.centerIn: parent; width: 12; height: 12; radius: 6; color: "#050505" }
}
