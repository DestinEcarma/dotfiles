import QtQuick
import QtQuick.Layouts

import Quickshell.Services.Pipewire

import qs.config
import qs.components
import qs.services

RowLayout {
    id: root

    required property PwNode node

    property alias slider: slider

    property string icon: ""
    property bool isInput: false
    property bool showMute: false

    property real wheelStep: 0.05
    property int sendInterval: 30

    readonly property Audio.AudioChannel channel: {
        if (node && node === Audio.sink.node)
            return Audio.sink;
        if (node && node === Audio.source.node)
            return Audio.source;
        return ownChannel;
    }

    readonly property var audio: channel.audio
    readonly property bool muted: channel.muted

    readonly property string levelIcon: {
        if (isInput)
            return muted ? "mic_off" : "mic";
        if (muted || slider.value <= 0)
            return "volume_off";
        return slider.value < 50 ? "volume_down" : "volume_up";
    }

    readonly property string muteIcon: isInput ? (muted ? "mic_off" : "mic") : (muted ? "volume_off" : "volume_up")

    spacing: Config.spacingM

    function toggleMute() {
        channel.toggleMute();
    }

    Audio.AudioChannel {
        id: ownChannel
        node: root.node
        sendInterval: root.sendInterval
    }

    StyledSlider {
        id: slider
        Layout.fillWidth: true
        nudgeX: -1
        nudgeY: 1
        text: root.icon !== "" ? root.icon : root.levelIcon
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
            onWheel: event => root.channel.wheel(event.angleDelta.y, root.wheelStep * 100)
        }
    }

    IconButton {
        visible: root.showMute
        enabled: root.channel.ready
        nudgeX: 1
        nudgeY: 1
        implicitHeight: slider.implicitHeight
        text: root.muteIcon
        tapHandler.onTapped: root.toggleMute()
    }
}
