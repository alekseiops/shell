import QtQuick
import Caelestia.Config
import qs.services

StyledText {
    required property string code

    text: KeyboardLayouts.flag(code) || code.toUpperCase()
    font.family: KeyboardLayouts.flag(code) ? "Noto Color Emoji" : Tokens.font.body.small.family
    font.pointSize: Tokens.font.icon.small.pointSize
    verticalAlignment: Text.AlignVCenter
    horizontalAlignment: Text.AlignHCenter
}
