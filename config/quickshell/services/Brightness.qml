pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string deviceClass: "backlight"

    property bool available: false
    property int percent: 0
    property int currentValue: 0
    property int maxValue: 0

    function refresh() {
        currentProc.exec(["brightnessctl", "-c", root.deviceClass, "get"]);
        maxProc.exec(["brightnessctl", "-c", root.deviceClass, "max"]);
    }

    function setPercent(value) {
        if (!root.available)
            return;

        const clamped = Math.round(Math.max(0, Math.min(100, value)));
        root.percent = clamped;

        setProc.exec(["brightnessctl", "-c", root.deviceClass, "set", `${clamped}%`]);
    }

    function updatePercent() {
        if (root.maxValue > 0)
            root.percent = Math.round((root.currentValue / root.maxValue) * 100);
    }

    property Process currentProc: Process {
        stdout: StdioCollector {
            onStreamFinished: {
                root.currentValue = parseInt(text.trim()) || 0;
                root.updatePercent();
            }
        }
    }

    property Process maxProc: Process {
        stdout: StdioCollector {
            onStreamFinished: {
                root.maxValue = parseInt(text.trim()) || 0;
                root.available = root.maxValue > 0;
                root.updatePercent();
            }
        }
    }

    property Process setProc: Process {
        stdout: StdioCollector {
            onStreamFinished: root.refresh()
        }
    }

    Component.onCompleted: root.refresh()
}
