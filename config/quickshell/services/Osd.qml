pragma Singleton

import QtQuick

import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire

import qs.utils

Singleton {
    id: root

    property bool active: false
    property bool initialized: false

    property string icon: "question_mark"
    property real value: 0
    property int timeout: 2000

    signal activated

    function show(options) {
        if (icon === options.icon && options.value === value) {
            return;
        }

        icon = options.icon ?? "question_mark";
        value = options.value ?? 0;
        timeout = options.timeout ?? 2000;

        active = true;
        hideTimer.restart();
        activated();
    }

    function hide() {
        active = false;
        hideTimer.stop();
    }

    Timer {
        id: hideTimer
        interval: root.timeout
        onTriggered: root.active = false
    }

    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink, Pipewire.defaultAudioSource]
    }

    Timer {
        interval: 1000
        running: true
        onTriggered: root.initialized = true
    }

    // --------------------------------------------------
    // VOLUME
    // --------------------------------------------------

    function showVolume() {
        if (!root.initialized)
            return;

        const sink = Pipewire.defaultAudioSink;
        if (!sink?.audio)
            return;

        const value = sink.audio.muted ? 0 : sink.audio.volume * 100;

        root.show({
            type: "volume",
            icon: AudioHelper.getVolumeIcon(value, sink.audio.muted),
            value
        });
    }

    // --------------------------------------------------
    // MICROPHONE
    // --------------------------------------------------

    function showMicrophone() {
        if (!root.initialized)
            return;

        const source = Pipewire.defaultAudioSource;
        if (!source?.audio)
            return;

        root.show({
            icon: source.audio.muted ? "mic_off" : "mic",
            value: source.audio.muted ? 0 : source.audio.volume * 100
        });
    }

    // --------------------------------------------------
    // KEYBIND-TRIGGERED AUDIO ACTIONS
    // --------------------------------------------------

    IpcHandler {
        target: "osd"

        function volumeUp() {
            Quickshell.execDetached(["wpctl", "set-volume", "-l", "1.0", "@DEFAULT_AUDIO_SINK@", "5%+"]);
            root.showVolume();
        }

        function volumeDown() {
            Quickshell.execDetached(["wpctl", "set-volume", "-l", "1.0", "@DEFAULT_AUDIO_SINK@", "5%-"]);
            root.showVolume();
        }

        function toggleMute() {
            Quickshell.execDetached(["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"]);
            root.showVolume();
        }

        function toggleMicMute() {
            Quickshell.execDetached(["wpctl", "set-mute", "@DEFAULT_AUDIO_SOURCE@", "toggle"]);
            root.showMicrophone();
        }
    }
}
