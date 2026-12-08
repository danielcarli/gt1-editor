import QtQuick

Text {
    // Read by a screen reader as a heading of what follows.
    Accessible.role: Accessible.Heading
    Accessible.name: text
    color: Pal.muted
    font.family: Pal.label
    font.weight: Font.DemiBold
    font.pixelSize: 12
    font.letterSpacing: 1.9
    font.capitalization: Font.AllUppercase
}
