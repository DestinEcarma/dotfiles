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

        StyledSlider {
            id: slider
            width: 200
            nudgeX: -1
            nudgeY: 1
            enabled: Osd.interactive
            text: Osd.icon

            onMoved: Osd.setVolume(value)

            onPressedChanged: Osd.dragging = pressed

            Binding {
                target: slider
                property: "value"
                value: Osd.value
                when: !slider.pressed
                restoreMode: Binding.RestoreNone
            }

            WheelHandler {
                enabled: Osd.interactive
                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                onWheel: event => Osd.wheel(event.angleDelta.y)
            }
        }

        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            text: Math.round(Osd.value)
            font.bold: true
            color: Colors.textOnSurfaceVariant

            WheelHandler {
                enabled: Osd.interactive
                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                onWheel: event => Osd.wheel(event.angleDelta.y)
            }
        }
    }

    HoverHandler {
        onHoveredChanged: Osd.hovered = hovered
    }

    Component.onDestruction: {
        Osd.hovered = false;
        Osd.dragging = false;
    }

    Behavior on opacity {
        enabled: !GameMode.enabled
        Anim {}
    }
}
