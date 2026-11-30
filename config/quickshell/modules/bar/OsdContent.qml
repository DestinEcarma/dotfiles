import QtQuick

import qs.config
import qs.components
import qs.services

Item {
    id: root

    readonly property bool active: OsdService.active
    readonly property int maxTextWidth: 300

    implicitWidth: content.implicitWidth + Config.spacingL
    implicitHeight: content.implicitHeight + Config.spacingL

    opacity: active ? 1 : 0
    visible: opacity > 0

    Row {
        id: content

        anchors.centerIn: parent
        spacing: Config.spacingS

        IconText {
            id: iconText

            anchors.verticalCenter: parent.verticalCenter
            text: OsdService.icon
            color: Colors.primary
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: Config.spacingXS

            StyledText {
                id: titleText

                visible: OsdService.title !== ""
                width: Math.min( implicitWidth, root.maxTextWidth)
                text: OsdService.title
                color: Colors.textOnBackground
                font.family: Config.fontFamily
                font.pixelSize: Config.fontSizeM

                elide: Text.ElideRight
                wrapMode: Text.NoWrap
            }

            StyledText {
                id: descriptionText

                visible: OsdService.description !== ""
                width: Math.min( implicitWidth, root.maxTextWidth)
                text: OsdService.description
                color: Colors.textOnSurfaceVariant
                font.family: Config.fontFamily
                font.pixelSize: Config.fontSizeS

                wrapMode: Text.WordWrap
                elide: Text.ElideRight
                maximumLineCount: 2
            }

            Rectangle {
                visible: OsdService.showProgress

                width: 140
                height: 5
                radius: height / 2

                color: Colors.surfaceContainerHighest

                Rectangle {
                    width: parent.width * Math.max(0, Math.min(1, OsdService.value / 100))
                    height: parent.height
                    radius: parent.radius
                    color: Colors.primary

                    Behavior on width {
                        NumberAnimation {
                            duration: Config.animationFast
                        }
                    }
                }
            }
        }

        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            width: 25
            visible: OsdService.showProgress
            text: Math.round(OsdService.value)
            font.bold: true
            color: Colors.textOnSurfaceVariant
        }
    }

    Behavior on opacity {
        NumberAnimation {
            duration: Config.animationNormal
        }
    }
}
