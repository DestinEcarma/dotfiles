import QtQuick

import qs.config
import qs.services

Item {
    id: root

    property real value: 0.0
    property real lineWidth: 6
    property color trackColor: Colors.background
    property color progressColor: Colors.primary
    property bool rounded: true

    width: 120
    height: 120

    onValueChanged: canvas.requestPaint()
    onLineWidthChanged: canvas.requestPaint()
    onProgressColorChanged: canvas.requestPaint()
    onTrackColorChanged: canvas.requestPaint()
    onRoundedChanged: canvas.requestPaint()

    Canvas {
        id: canvas
        anchors.fill: parent
        antialiasing: true

        onPaint: {
            const ctx = getContext("2d");
            const cx = width / 2;
            const cy = height / 2;
            const radius = Math.min(width, height) / 2 - root.lineWidth / 2;
            const start = -Math.PI / 2;
            const end = start + root.value * Math.PI * 2;

            ctx.reset();
            ctx.lineWidth = root.lineWidth;
            ctx.lineCap = root.rounded ? "round" : "butt";

            ctx.beginPath();
            ctx.arc(cx, cy, radius, 0, Math.PI * 2);
            ctx.strokeStyle = root.trackColor;
            ctx.stroke();

            if (root.value > 0) {
                ctx.beginPath();
                ctx.arc(cx, cy, radius, start, end);
                ctx.strokeStyle = root.progressColor;
                ctx.stroke();
            }
        }
    }

    Behavior on value {
        enabled: !GameMode.enabled
        Anim {}
    }

    Behavior on trackColor {
        enabled: !GameMode.enabled
        CAnim {}
    }

    Behavior on progressColor {
        enabled: !GameMode.enabled
        CAnim {}
    }
}
