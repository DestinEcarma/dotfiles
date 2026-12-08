pragma Singleton

import QtQuick

import Quickshell
import Quickshell.Services.Mpris

Singleton {
    id: root

    readonly property list<MprisPlayer> list: Mpris.players.values

    function getArtUrl(player) {
        if (!player)
            return "";
        if (player.trackArtUrl)
            return player.trackArtUrl;

        const url = player.metadata["xesam:url"] ?? "";

        if (url.startsWith("https://www.youtube.com/watch")) {
            const id = url.match(/[?&]v=([\w-]{11})/)?.[1];
            return id ? `https://img.youtube.com/vi/${id}/hqdefault.jpg` : "";
        }

        return "";
    }

    function formatTime(sec) {
        if (!isFinite(sec) || sec < 0)
            return "0:00";

        const s = Math.floor(sec);

        return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0");
    }
}
