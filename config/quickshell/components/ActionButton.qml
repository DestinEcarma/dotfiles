import QtQuick

import qs.config

StyledRect {
    id: root

    property string text
    property bool primary: false
    property bool destructive: false
    property alias tapHandler: tapHandler

    implicitHeight: 36
    radius: Config.radiusM
    opacity: enabled ? 1 : 0.5

    color: {
        if (primary)
            return hoverHandler.hovered ? Colors.secondaryContainer : Colors.secondary;
        return hoverHandler.hovered ? Colors.surfaceContainerHighest : Colors.surfaceContainerHigh;
    }

    StyledText {
        anchors.centerIn: parent
        text: root.text

        color: {
            if (root.destructive)
                return Colors.error;
            if (root.primary)
                return hoverHandler.hovered ? Colors.textOnSecondaryContainer : Colors.textOnSecondary;
            return Colors.textOnSurface;
        }
    }

    HoverHandler {
        id: hoverHandler
        cursorShape: Qt.PointingHandCursor
    }

    TapHandler {
        id: tapHandler
    }
}
