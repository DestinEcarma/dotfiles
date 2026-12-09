import QtQuick

import Quickshell
import Quickshell.Io

import qs.config
import qs.services

Row {
    id: root

    property color color: Colors.primary
    property int bars: 32
    property real barSpacing: Config.spacingXS
    property var values: []

    spacing: barSpacing

    Process {
        id: cava
        running: !GameMode.enabled && root.enabled
        command: ["bash", "-c", 'exec cava -p <(printf "[general]\\nbars = %s\\n" "$1"; cat "$2")', "_", String(root.bars), Quickshell.shellPath("config/cava.conf")]

        stdout: SplitParser {
            onRead: data => {
                const parts = data.split(";");
                const out = new Array(root.bars).fill(0);

                for (let i = 0; i < root.bars && i < parts.length; i++) {
                    if (parts[i] !== "")
                        out[i] = Number(parts[i]) / 100;
                }

                root.values = out;
            }
        }

        onRunningChanged: if (!running)
            root.values = []
    }

    Repeater {
        model: root.bars

        Item {
            required property int index

            width: (root.width - root.barSpacing * (root.bars - 1)) / root.bars
            height: root.height

            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                radius: width / 2
                color: root.color
                height: Math.max(2, (root.values[parent.index] ?? 0) * root.height)

                Behavior on height {
                    NumberAnimation {
                        duration: 50
                        easing: Easing.OutCubic
                    }
                }
            }
        }
    }
}
