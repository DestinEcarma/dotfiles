import QtQuick

import qs.config

StyledRect {
    id: root

    property int nudgeX: 0
    property int nudgeY: 0
    property alias tapHandler: tapHandler
    property alias hovered: hoverHandler.hovered
    property alias text: iconText.text
    property alias textColor: iconText.color
    property alias textPixelSize: iconText.font.pixelSize

    implicitWidth: implicitHeight
    implicitHeight: 36
    radius: height / 2
    color: hovered ? Colors.surfaceContainer : Colors.surfaceContainerLow

    IconText {
        id: iconText
        anchors.centerIn: parent
        anchors.horizontalCenterOffset: root.nudgeX
        anchors.verticalCenterOffset: root.nudgeY
    }

    HoverHandler {
        id: hoverHandler
        cursorShape: Qt.PointingHandCursor
    }

    TapHandler {
        id: tapHandler
    }
}
