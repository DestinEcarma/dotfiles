pragma Singleton

import QtQuick

import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    readonly property AudioChannel sink: AudioChannel {
        node: Pipewire.defaultAudioSink
    }

    readonly property AudioChannel source: AudioChannel {
        node: Pipewire.defaultAudioSource
    }

    component AudioChannel: Scope {
        id: audioChannel

        required property PwNode node

        property real wheelStep: 5
        property int sendInterval: 30
        property int settleInterval: 250
        readonly property real maxVolume: 100

        readonly property var audio: node?.audio ?? null
        readonly property bool ready: audio !== null
        readonly property bool muted: audio?.muted ?? false

        property real requested: 0
        property real pending: -1
        readonly property bool settling: settleTimer.running

        readonly property real volume: settling ? requested : (audio?.volume ?? 0) * 100
        readonly property real displayVolume: muted && !settling ? 0 : volume

        onNodeChanged: {
            pending = -1;
            sendTimer.stop();
            settleTimer.stop();
        }

        function clamp(v) {
            return Math.max(0, Math.min(maxVolume, v));
        }

        function setVolume(percent) {
            if (!audio)
                return;

            requested = clamp(percent);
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

            audio.volume = pending / 100;
            pending = -1;
        }

        function commit() {
            flush();
            settleTimer.restart();
        }

        function adjust(deltaPercent) {
            if (!audio)
                return;

            setVolume((settling ? requested : audio.volume * 100) + deltaPercent);
        }

        function wheel(angleDeltaY, step) {
            adjust(angleDeltaY / 120 * (step ?? wheelStep));
        }

        function toggleMute() {
            if (!audio)
                return;

            flush();
            settleTimer.stop();
            audio.muted = !audio.muted;
        }

        Timer {
            id: sendTimer
            interval: audioChannel.sendInterval

            onTriggered: if (audioChannel.pending >= 0) {
                audioChannel.flush();
                sendTimer.start();
            }
        }

        Timer {
            id: settleTimer
            interval: audioChannel.settleInterval
        }

        PwObjectTracker {
            objects: audioChannel.node ? [audioChannel.node] : []
        }
    }
}
