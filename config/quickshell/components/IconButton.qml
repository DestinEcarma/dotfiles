import QtQuick

import qs.config

StyledRect {
    id: root

    property int nudgeX: 0
    property int nudgeY: 0
    property real size: textPixelSize + padding * 2
    property alias tapHandler: tapHandler
    property alias hovered: hoverHandler.hovered
    property alias text: iconText.text
    property alias textColor: iconText.color
    property alias textPixelSize: iconText.font.pixelSize
    property alias padding: iconText.padding

    implicitWidth: size
    implicitHeight: size
    radius: height / 2
    color: hovered ? Colors.surfaceContainer : Colors.surfaceContainerLow

    IconText {
        id: iconText
        anchors.centerIn: parent
        anchors.horizontalCenterOffset: root.nudgeX
        anchors.verticalCenterOffset: root.nudgeY
        padding: Config.spacingS
    }

    HoverHandler {
        id: hoverHandler
        cursorShape: Qt.PointingHandCursor
    }

    TapHandler {
        id: tapHandler
        gesturePolicy: TapHandler.ReleaseWithinBounds
    }
}
