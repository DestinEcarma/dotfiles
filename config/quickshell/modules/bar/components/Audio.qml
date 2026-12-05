import QtQuick
import QtQuick.Layouts

import Quickshell.Services.Pipewire

import qs.config
import qs.components
import qs.utils

RowLayout {
    id: root

    property PwNode sink: Pipewire.defaultAudioSink

    property real wheelStep: 0.05
    property int sendInterval: 30

    signal activated

    readonly property var audio: sink?.audio ?? null
    readonly property bool muted: audio?.muted ?? false

    property real requested: 0
    property real pending: -1

    spacing: Config.spacingM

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
        objects: root.sink ? [root.sink] : []
    }

    StyledSlider {
        id: slider
        nudgeX: -1
        nudgeY: 1
        text: AudioHelper.getVolumeIcon(value)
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
        nudgeX: 1
        nudgeY: 1
        implicitHeight: slider.implicitHeight
        text: "chevron_right"
        tapHandler.onTapped: root.activated()
    }
}
