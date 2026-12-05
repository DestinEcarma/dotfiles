pragma Singleton

import Quickshell

Singleton {
    // qmlformat off
    readonly property var iconRules: [
        [["headset", "headphones"], "headphones"],
        [["audio", "speaker"], "speaker"],
        [["phone"], "smartphone"],
        [["mouse"], "mouse"],
        [["keyboard"], "keyboard"],
        [["gaming"], "sports_esports"],
        [["printer"], "print"],
        [["camera"], "photo_camera"],
        [["watch"], "watch"],
        [["display", "monitor"], "monitor"],
        [["computer"], "computer"],
        [["network", "wan"], "wifi"]
    ];
    // qmlformat on

    function deviceIcon(icon) {
        if (!icon)
            return "bluetooth";

        for (const [keys, name] of iconRules) {
            if (keys.some(key => icon.includes(key)))
                return name;
        }

        return "bluetooth";
    }

    function isInputDevice(icon) {
        return !!icon && icon.startsWith("input-");
    }

    function batteryIcon(level) {
        if (level >= 1.0)
            return "battery_android_full";

        const step = Math.floor(level * 7);
        return `battery_android_${Math.max(0, Math.min(6, step))}`;
    }
}
