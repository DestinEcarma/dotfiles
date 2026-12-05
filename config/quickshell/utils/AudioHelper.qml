pragma Singleton

import Quickshell

Singleton {
    function getVolumeIcon(value, muted) {
        if (muted || value <= 0)
            return "volume_off";
        return value < 50 ? "volume_down" : "volume_up";
    }

    function deviceLabel(node) {
        if (!node)
            return "";
        return node.description || node.nickname || node.name || "Unknown device";
    }

    function appLabel(node) {
        if (!node)
            return "";
        const props = node.properties ?? {};
        return props["application.name"] || node.nickname || node.description || node.name || "Unknown app";
    }

    function mediaLabel(node) {
        if (!node)
            return "";
        const props = node.properties ?? {};
        const media = props["media.name"] || "";
        return media !== appLabel(node) ? media : "";
    }

    function deviceIcon(node, isInput) {
        const text = `${node?.name ?? ""} ${node?.description ?? ""}`.toLowerCase();

        if (/hdmi|displayport/.test(text))
            return "tv";
        if (/bluez|bluetooth|headset|headphone/.test(text))
            return isInput ? "headset_mic" : "headphones";
        if (/usb/.test(text))
            return "usb";

        return isInput ? "mic" : "speaker";
    }
}
