import QtQuick
import QtQuick.Layouts

import Quickshell.Services.Pipewire

import qs.config
import qs.components

RowLayout {
    id: root

    property alias slider: slider

    property PwNode node: null

    property string icon: ""
    property bool isInput: false
    property bool showMute: false

    property real wheelStep: 0.05
    property int sendInterval: 30

    readonly property var audio: node?.audio ?? null
    readonly property bool muted: audio?.muted ?? false

    property real requested: 0
    property real pending: -1

    readonly property string levelIcon: {
        if (isInput)
            return muted ? "mic_off" : "mic";
        if (muted || slider.value <= 0)
            return "volume_off";
        return slider.value < 50 ? "volume_down" : "volume_up";
    }

    readonly property string muteIcon: isInput ? (muted ? "mic_off" : "mic") : (muted ? "volume_off" : "volume_up")

    spacing: Config.spacingM

    onNodeChanged: {
        pending = -1;
        settleTimer.stop();
    }

    function clamp(v) {
        return Math.max(0, Math.min(1, v));
    }

    function setVolume(v) {
        if (!audio)
            return;

        requested = clamp(v);
        pending = requested;
        settleTimer.restart();

        if (!sendTimer.running) {
            flush();
            sendTimer.start();
        }
    }

    function flush() {
        if (pending < 0 || !audio)
            return;

        if (audio.muted && pending > 0)
            audio.muted = false;

        audio.volume = pending;
        pending = -1;
    }

    function toggleMute() {
        if (audio)
            audio.muted = !audio.muted;
    }

    Timer {
        id: sendTimer
        interval: root.sendInterval

        onTriggered: {
            if (root.pending >= 0) {
                root.flush();
                sendTimer.start();
            }
        }
    }

    Timer {
        id: settleTimer
        interval: 250
    }

    PwObjectTracker {
        objects: root.node ? [root.node] : []
    }

    StyledSlider {
        id: slider
        Layout.fillWidth: true
        nudgeX: -1
        nudgeY: 1
        text: root.icon !== "" ? root.icon : root.levelIcon
        enabled: root.audio !== null

        onMoved: root.setVolume(value / 100)

        onPressedChanged: {
            if (!pressed) {
                root.flush();
                settleTimer.restart();
            }
        }

        Binding {
            target: slider
            property: "value"
            value: (root.audio?.volume ?? 0) * 100
            when: !slider.pressed && !settleTimer.running
            restoreMode: Binding.RestoreNone
        }

        WheelHandler {
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad

            onWheel: event => {
                if (!root.audio)
                    return;

                const base = settleTimer.running ? root.requested : root.audio.volume;
                const volume = root.clamp(base + event.angleDelta.y / 120 * root.wheelStep);

                root.setVolume(volume);
                slider.value = volume * 100;
            }
        }
    }

    IconButton {
        visible: root.showMute
        enabled: root.audio !== null
        nudgeX: 1
        nudgeY: 1
        implicitHeight: slider.implicitHeight
        text: root.muteIcon
        tapHandler.onTapped: root.toggleMute()
    }
}
