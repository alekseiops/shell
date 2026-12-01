pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Caelestia.Config
import Caelestia.I18n
import qs.components
import qs.services

ColumnLayout {
    id: root

    signal chosen

    readonly property real rowWidth: Math.max(0, ...KeyboardLayouts.layouts.map(layout => labelMetrics.advanceWidth(layout.name) + flagMetrics.advanceWidth(KeyboardLayouts.flag(layout.code) || layout.code.toUpperCase()) + checkMetrics.advanceWidth("check") + Tokens.spacing.small * 2 + Tokens.padding.small * 2))

    spacing: Tokens.spacing.small
    implicitWidth: Math.ceil(Math.max(Tokens.sizes.bar.kbLayoutWidth, heading.implicitWidth, rowWidth))
    width: implicitWidth

    FontMetrics {
        id: labelMetrics
        font: Tokens.font.body.small
    }

    FontMetrics {
        id: flagMetrics
        font.family: "Noto Color Emoji"
        font.pointSize: Tokens.font.icon.small.pointSize
    }

    FontMetrics {
        id: checkMetrics
        font: Tokens.font.icon.small
    }

    StyledText {
        id: heading

        Layout.bottomMargin: Tokens.spacing.small
        text: Tr.tr("Keyboard layouts")
        font: Tokens.font.body.builders.medium.weight(Font.Medium).build()
    }

    Repeater {
        model: KeyboardLayouts.layouts

        Item {
            id: entry

            required property var modelData
            readonly property bool selected: modelData.index === KeyboardLayouts.activeIndex

            Layout.fillWidth: true
            implicitHeight: row.implicitHeight + Tokens.padding.small * 2

            StateLayer {
                radius: Tokens.rounding.full
                color: Colours.palette.m3primary
                onClicked: {
                    KeyboardLayouts.switchTo(entry.modelData.index);
                    root.chosen();
                }
            }

            RowLayout {
                id: row

                anchors.fill: parent
                anchors.leftMargin: Tokens.padding.small
                anchors.rightMargin: Tokens.padding.small
                spacing: Tokens.spacing.small

                KeyboardFlag {
                    Layout.alignment: Qt.AlignVCenter
                    code: entry.modelData.code
                }

                StyledText {
                    Layout.fillWidth: true
                    Layout.minimumWidth: labelMetrics.advanceWidth(entry.modelData.name)
                    Layout.alignment: Qt.AlignVCenter
                    text: entry.modelData.name
                    elide: Text.ElideNone
                    color: entry.selected ? Colours.palette.m3primary : Colours.palette.m3onSurface
                }

                MaterialIcon {
                    Layout.alignment: Qt.AlignVCenter
                    text: "check"
                    color: Colours.palette.m3primary
                    opacity: entry.selected ? 1 : 0
                }
            }
        }
    }
}
