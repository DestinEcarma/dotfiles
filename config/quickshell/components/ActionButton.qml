import QtQuick

import qs.config

StyledRect {
    id: root

    property alias rawText: styledText
    property alias rawIcon: iconText
    property alias text: styledText.text
    property alias icon: iconText.text
    property alias textPixelSize: styledText.font.pixelSize
    property alias iconPixelSize: iconText.font.pixelSize
    property bool primary: false
    property bool destructive: false
    property alias hovered: hoverHandler.hovered
    property alias tapHandler: tapHandler

    property color textColor: {
        if (root.primary)
            return hoverHandler.hovered ? Colors.textOnSecondaryContainer : Colors.textOnSecondary;
        if (root.destructive)
            return Colors.error;
        return Colors.textOnSurface;
    }

    implicitHeight: Math.max(text !== "" ? textPixelSize : 0, icon !== "" ? iconPixelSize : 0) + Config.spacingS * 2
    implicitWidth: styledText.width + Config.spacingM * 2
    radius: height / 2
    opacity: enabled ? 1 : 0.5

    color: {
        if (primary)
            return hoverHandler.hovered ? Colors.secondaryContainer : Colors.secondary;
        return hoverHandler.hovered ? Colors.surfaceContainerHighest : Colors.surfaceContainerHigh;
    }

    StyledText {
        id: styledText
        anchors.centerIn: parent
        visible: root.text !== ""
        text: root.text
        color: root.textColor
    }

    IconText {
        id: iconText
        anchors.centerIn: parent
        visible: root.icon !== ""
        text: root.icon
        font.pixelSize: Config.iconSizeS
        color: root.textColor
    }

    HoverHandler {
        id: hoverHandler
        cursorShape: Qt.PointingHandCursor
    }

    TapHandler {
        id: tapHandler
    }
}
