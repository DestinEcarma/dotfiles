import QtQuick

import Quickshell

import qs.config
import qs.components
import qs.services
import qs.modules.bar.components

StyledRect {
    id: root

    property bool menuOpen: false

    implicitWidth: implicitHeight
    implicitHeight: Config.barHeight
    radius: height / 2
    color: hoverHandler.hovered ? Colors.surfaceContainerHighest : Colors.background

    IconText {
        id: icon
        anchors.centerIn: parent
        anchors.verticalCenterOffset: 1
        text: "power_settings_new"
        font.pixelSize: Config.fontSizeL
        font.bold: true
        color: Colors.textOnSurface
    }

    HoverHandler {
        id: hoverHandler
        cursorShape: Qt.PointingHandCursor
    }

    TapHandler {
        onTapped: powerMenuLoader.active = true
    }

    Shadow {
        anchors.fill: parent
        radius: height / 2
    }

    LazyLoader {
        id: powerMenuLoader

        PowerMenu {
            onCloseRequested: powerMenuLoader.active = false
        }
    }
}
