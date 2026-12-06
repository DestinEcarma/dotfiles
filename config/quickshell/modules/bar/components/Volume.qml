import QtQuick
import QtQuick.Layouts

import qs.config
import qs.components
import qs.services
import qs.utils

RowLayout {
    id: root

    signal activated

    readonly property Audio.AudioChannel channel: Audio.sink

    spacing: Config.spacingM

    StyledSlider {
        id: slider
        nudgeX: -1
        nudgeY: 1
        text: AudioHelper.getVolumeIcon(value)
        enabled: root.channel.ready

        onMoved: root.channel.setVolume(value)

        onPressedChanged: {
            if (!pressed)
                root.channel.commit();
        }

        Binding {
            target: slider
            property: "value"
            value: root.channel.volume
            when: !slider.pressed
            restoreMode: Binding.RestoreNone
        }

        WheelHandler {
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            onWheel: event => root.channel.wheel(event.angleDelta.y)
        }
    }

    IconButton {
        nudgeX: 1
        nudgeY: 1
        implicitHeight: slider.implicitHeight
        text: "chevron_right"
        tapHandler.onTapped: root.activated()
    }
}
