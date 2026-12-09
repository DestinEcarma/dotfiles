pragma Singleton

import QtQuick

import Quickshell
import Quickshell.Hyprland

Singleton {
    id: root

    property string mode: "apps"
    property string query: ""
    property bool active: false

    signal opened
    signal closed

    function open(m = "apps") {
        query = "";
        mode = m;
        active = true;
        root.opened();
    }

    function close() {
        if (!active)
            return;

        active = false;
        closed();
    }

    function toggle(m = "apps") {
        if (active && mode === m)
            close();
        else
            open(m);
    }

    GlobalShortcut {
        name: "appLauncher"
        description: "Toggle app launcher"
        onPressed: root.toggle("apps")
    }

    GlobalShortcut {
        name: "calculator"
        description: "Toggle calculator"
        onPressed: root.toggle("calc")
    }

    GlobalShortcut {
        name: "clipboard"
        description: "Toggle clipboard history"
        onPressed: root.toggle("clipboard")
    }

    GlobalShortcut {
        name: "wallpaper"
        description: "Toggle wallpaper picker"
        onPressed: root.toggle("wallpaper")
    }
}
