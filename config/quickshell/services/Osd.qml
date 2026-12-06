pragma Singleton

import QtQuick

import Quickshell
import Quickshell.Io

import qs.utils

Singleton {
    id: root

    property bool active: false
    property bool initialized: false
    property int timeout: 2000

    property string type: "volume"
    property string customIcon: "question_mark"
    property real customValue: 0

    property bool hovered: false
    property bool dragging: false
    readonly property bool pinned: hovered || dragging

    signal activated

    readonly property Audio.AudioChannel channel: type === "volume" ? Audio.sink : type === "microphone" ? Audio.source : null

    readonly property bool interactive: channel?.ready ?? false
    readonly property bool muted: channel?.muted ?? false
    readonly property real value: channel ? channel.displayVolume : customValue

    readonly property string icon: {
        if (type === "volume")
            return AudioHelper.getVolumeIcon(value, muted);
        if (type === "microphone")
            return muted ? "mic_off" : "mic";
        return customIcon;
    }

    function show(options) {
        type = options.type ?? "custom";

        if (type !== "volume" && type !== "microphone") {
            customIcon = options.icon ?? "question_mark";
            customValue = options.value ?? 0;
        }

        timeout = options.timeout ?? 2000;
        active = true;

        if (!pinned)
            hideTimer.restart();

        activated();
    }

    function hide() {
        active = false;
        hovered = false;
        dragging = false;
        hideTimer.stop();
    }

    onPinnedChanged: {
        if (pinned)
            hideTimer.stop();
        else if (active)
            hideTimer.restart();
    }

    onDraggingChanged: {
        if (!dragging)
            channel?.commit();
    }

    Timer {
        id: hideTimer
        interval: root.timeout
        onTriggered: root.hide()
    }

    function setVolume(percent) {
        channel?.setVolume(percent);
    }

    function adjust(deltaPercent) {
        channel?.adjust(deltaPercent);
    }

    function wheel(angleDeltaY) {
        channel?.wheel(angleDeltaY);
    }

    function keyAdjust(t, delta) {
        type = t;
        channel?.adjust(delta);

        if (initialized)
            show({
                type: t
            });
    }

    function keyToggleMute(t) {
        type = t;
        channel?.toggleMute();

        if (initialized)
            show({
                type: t
            });
    }

    Timer {
        interval: 1000
        running: true
        onTriggered: root.initialized = true
    }

    IpcHandler {
        target: "osd"

        function volumeUp() {
            root.keyAdjust("volume", 5);
        }

        function volumeDown() {
            root.keyAdjust("volume", -5);
        }

        function toggleMute() {
            root.keyToggleMute("volume");
        }

        function toggleMicMute() {
            root.keyToggleMute("microphone");
        }
    }
}
