import QtQuick

import qs.config
import qs.components
import qs.services

Item {
    id: root

    visible: opacity > 0
    opacity: Osd.active ? 1 : 0
    implicitWidth: content.implicitWidth + Config.spacingM * 2
    implicitHeight: content.implicitHeight + Config.spacingM * 2

    Row {
        id: content
        anchors.centerIn: parent
        spacing: Config.spacingS

        IconText {
            id: iconText
            text: Osd.icon
            color: Colors.primary
            font.pixelSize: Config.iconSizeS
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: Config.spacingXS

            Rectangle {
                width: 140
                height: 5
                radius: height / 2

                color: Colors.surfaceContainerHighest

                Rectangle {
                    width: parent.width * Math.max(0, Math.min(1, Osd.value / 100))
                    height: parent.height
                    radius: parent.radius
                    color: Colors.primary

                    Behavior on width {
                        enabled: !GameMode.enabled
                        Anim {}
                    }
                }
            }
        }

        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            text: Math.round(Osd.value)
            font.bold: true
            color: Colors.textOnSurfaceVariant
        }
    }

    Behavior on opacity {
        enabled: !GameMode.enabled
        Anim {}
    }
}
