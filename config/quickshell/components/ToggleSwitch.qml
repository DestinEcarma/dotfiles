import QtQuick
import QtQuick.Controls

import qs.config
import qs.services

Switch {
    id: control

    Timer {
        id: animationDelay
        running: true
        interval: 1000
    }

    indicator: StyledRect {
        id: switchBar
        implicitWidth: 40
        implicitHeight: 24
        radius: height / 2
        color: control.checked ? Colors.secondary : Colors.surfaceContainerHigh

        StyledRect {
            x: control.checked ? parent.width - width - 2 : 2
            anchors.verticalCenter: parent.verticalCenter
            width: 20
            height: 20
            radius: 10
            color: control.checked ? Colors.textOnSecondary : Colors.textOnSurface

            Behavior on x {
                enabled: !GameMode.enabled && !animationDelay.running
                Anim {}
            }

            Behavior on color {
                enabled: !GameMode.enabled && !animationDelay.running
                CAnim {}
            }
        }

        HoverHandler {
            id: hoverHandler
            cursorShape: Qt.PointingHandCursor
        }

        Shadow {
            anchors.fill: switchBar
            radius: switchBar.radius
            enabled: hoverHandler.hovered
        }

        Behavior on color {
            enabled: !GameMode.enabled && !animationDelay.running
            CAnim {}
        }
    }

    background: StyledRect {
        implicitWidth: 40
        implicitHeight: 24
        radius: height / 2
        color: "transparent"
    }
}
