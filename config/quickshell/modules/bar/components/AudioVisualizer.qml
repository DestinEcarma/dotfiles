import QtQuick

import Quickshell
import Quickshell.Io

import qs.config
import qs.services

Row {
    id: root

    property bool active: true

    property color color: Colors.primary
    property int bars: 32
    property real barSpacing: Config.spacingXS
    property var values: []

    Process {
        id: cava
        running: !GameMode.enabled && root.active
        command: ["cava", "-p", Quickshell.shellPath("config/cava.conf")]

        stdout: SplitParser {
            onRead: data => {
                const parts = data.split(";");
                const out = [];

                for (let i = 0; i < parts.length; i++) {
                    if (parts[i] !== "")
                        out.push(Number(parts[i]) / 100);
                }

                root.values = out;
            }
        }

        onRunningChanged: if (!running)
            root.values = []
    }

    anchors.fill: parent
    spacing: root.barSpacing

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
                        duration: Config.animationFast
                    }
                }
            }
        }
    }
}
