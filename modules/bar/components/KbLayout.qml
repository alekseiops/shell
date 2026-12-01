import QtQuick
import Caelestia.Config
import qs.components
import qs.services

Item {
    id: root

    property bool isHorizontal: false
    signal clicked

    implicitWidth: root.isHorizontal ? flag.implicitWidth + Tokens.padding.extraSmall * 2 : Tokens.sizes.bar.innerWidth
    implicitHeight: Tokens.sizes.bar.innerWidth

    KeyboardFlag {
        id: flag

        anchors.centerIn: parent
        code: KeyboardLayouts.activeCode
    }

    StateLayer {
        radius: Tokens.rounding.full
        onClicked: root.clicked()
    }
}
