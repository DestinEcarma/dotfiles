pragma Singleton

import QtQuick
import Quickshell

import Quickshell.Services.Pipewire
import Quickshell.Services.Mpris
import Quickshell.Services.Notifications

Singleton {
    id: root

    property bool active: false

    property string type: ""
    property string icon: ""
    property string title: ""
    property string description: ""
    property string artwork: ""

    property real value: 0
    property bool showProgress: false
    property int timeout: 2000

    property bool initialized: false

    function show(options) {
        type = options.type ?? "notification";
        icon = options.icon ?? "notifications";
        title = options.title ?? "";
        description = options.description ?? "";
        artwork = options.artwork ?? "";
        value = options.value ?? 0;
        showProgress = options.showProgress ?? false;
        timeout = options.timeout ?? 2000;

        active = true;
        hideTimer.restart();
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
        interval: 1500
        running: true
        onTriggered: root.initialized = true
    }

    // --------------------------------------------------
    // VOLUME
    // --------------------------------------------------

    Connections {
        target: Pipewire.defaultAudioSink?.audio

        function onVolumeChanged() {
            if (!root.initialized)
                return;

            const sink = Pipewire.defaultAudioSink;
            if (!sink?.audio)
                return;

            root.show({
                type: "volume",
                icon: sink.audio.muted ? "volume_off" : "volume_up",
                value: sink.audio.muted ? 0 : sink.audio.volume * 100,
                showProgress: true
            });
        }

        function onMutedChanged() {
            if (!root.initialized)
                return;

            const sink = Pipewire.defaultAudioSink;
            if (!sink?.audio)
                return;

            root.show({
                type: "volume",
                icon: sink.audio.muted ? "volume_off" : "volume_up",
                value: sink.audio.muted ? 0 : sink.audio.volume * 100,
                showProgress: true
            });
        }
    }

    // --------------------------------------------------
    // MICROPHONE
    // --------------------------------------------------

    Connections {
        target: Pipewire.defaultAudioSource?.audio

        function onMutedChanged() {
            if (!root.initialized)
                return;

            const source = Pipewire.defaultAudioSource;
            if (!source?.audio)
                return;

            root.show({
                type: "microphone",
                icon: source.audio.muted ? "mic_off" : "mic",
                title: "Microphone",
                description: source.audio.muted ? "Muted" : "Active",
                showProgress: false
            });
        }
    }

    // --------------------------------------------------
    // AUDIO OUTPUT DEVICE
    // --------------------------------------------------

    Connections {
        target: Pipewire

        function onDefaultAudioSinkChanged() {
            if (!root.initialized)
                return;

            const sink = Pipewire.defaultAudioSink;

            root.show({
                type: "audio-device",
                icon: "headphones",
                title: "Audio Output",
                description: sink?.description || sink?.name || "No output device",
                showProgress: false
            });
        }
    }

    // --------------------------------------------------
    // MEDIA
    // --------------------------------------------------

    function getPlayer() {
        const list = Mpris.players.values

        for (let i = 0; i < list.length; i++) {
            const player = list[i];
            if (player.isPlaying)
                return player;
        }

        return list.length > 0 ? list[0] : null;
    }

    function showMedia(player) {
        if (!player)
            return;

        show({
            type: "media",
            icon: player.isPlaying ? "music_note" : "pause",
            title: player.trackTitle || player.identity || "Media",
            description: player.trackArtist || player.identity || "",
            artwork: player.trackArtUrl || "",
            showProgress: false,
            timeout: 3500
        });
    }

    Connections {
        target: root.getPlayer()

        function onTrackChanged() {
            root.showMedia(root.getPlayer());
        }

        function onPlaybackStateChanged() {
            root.showMedia(root.getPlayer());
        }
    }

    // --------------------------------------------------
    // NOTIFICATIONS
    // --------------------------------------------------

    NotificationServer {
        id: notificationServer

        onNotification: notification => {
            root.show({
                type: "notification",
                icon: notification.appIcon || "notifications",
                title: notification.summary || notification.appName,
                description: notification.body || "",
                showProgress: false,
                timeout: 3500
            });
        }
    }
}
