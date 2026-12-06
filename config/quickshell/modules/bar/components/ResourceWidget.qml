import QtQuick

import Quickshell.Widgets

import qs.config
import qs.components
import qs.services

Item {
    id: root

    property bool showDetails: false
    property alias value: progress.value
    property string icon: ""
    property string detailText: ""

    implicitWidth: rowContent.implicitWidth
    implicitHeight: Config.barHeight

    ClippingRectangle {
        id: rect

        anchors.fill: parent
        radius: height / 2
        color: Colors.background

        Row {
            id: rowContent
            spacing: Config.spacingM

            CircularProgress {
                id: progress
                width: root.implicitHeight
                height: root.implicitHeight
                lineWidth: 3
                progressColor: Qt.tint(Colors.primary, Qt.alpha(Colors.error, value))

                IconText {
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: 1
                    text: root.icon
                    font.pixelSize: Config.iconSizeS
                    font.bold: true
                }
            }

            StyledText {
                visible: root.showDetails
                anchors.verticalCenter: parent.verticalCenter
                text: root.detailText
                font.pixelSize: Config.fontSizeS
                rightPadding: Config.spacingM
            }

            Timer {
                interval: Config.closeDelay
                running: !hoverHandler.hovered
                onTriggered: root.showDetails = false
            }

            HoverHandler {
                id: hoverHandler
                onHoveredChanged: if (hovered)
                    root.showDetails = true
            }
        }

        Behavior on color {
            enabled: !GameMode.enabled
            CAnim {}
        }
    }

    Shadow {
        anchors.fill: parent
        radius: rect.radius
    }

    Behavior on implicitWidth {
        enabled: !GameMode.enabled

        Anim {
            easing: root.showDetails ? Config.easingEmphasized : Config.easingStandard
        }
    }
}
