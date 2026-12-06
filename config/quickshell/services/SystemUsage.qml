pragma Singleton

import QtQuick

import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property real memTotalKb: 0
    property real memAvailKb: 0
    readonly property real memUsedKb: memTotalKb - memAvailKb
    readonly property real memPerc: memTotalKb > 0 ? memUsedKb / memTotalKb : 0

    property real cpuPerc: 0
    property real _lastTotal: 0
    property real _lastIdle: 0

    property real cpuTemp: 0

    function kbToGb(kb) {
        return (kb / 1048576).toFixed(1);
    }

    Timer {
        interval: 5000
        running: true
        repeat: true
        triggeredOnStart: true

        onTriggered: {
            meminfo.reload();
            stat.reload();
            temp.reload();
        }
    }

    FileView {
        id: meminfo
        path: "/proc/meminfo"

        onLoaded: {
            const t = text();

            root.memTotalKb = parseInt(t.match(/MemTotal:\s+(\d+)/)[1]);
            root.memAvailKb = parseInt(t.match(/MemAvailable:\s+(\d+)/)[1]);
        }
    }

    FileView {
        id: stat
        path: "/proc/stat"

        onLoaded: {
            const p = text().split("\n")[0].trim().split(/\s+/).slice(1).map(Number);
            const idle = p[3] + p[4];
            const total = p.reduce((a, b) => a + b, 0);
            const dTotal = total - root._lastTotal;

            if (dTotal > 0)
                root.cpuPerc = 1 - (idle - root._lastIdle) / dTotal;

            root._lastTotal = total;
            root._lastIdle = idle;
        }
    }

    Process {
        running: true
        command: ["sh", "-c", "for h in /sys/class/hwmon/hwmon*; do " + "case \"$(cat $h/name)\" in k10temp|coretemp|zenpower) echo $h/temp1_input; break;; esac; " + "done"]

        stdout: StdioCollector {
            onStreamFinished: temp.path = text.trim()
        }
    }

    FileView {
        id: temp
        onLoaded: root.cpuTemp = parseInt(text()) / 1000
    }
}
