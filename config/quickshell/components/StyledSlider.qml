import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import qs.config
import qs.services

Slider {
    id: root

    property alias color: sliderBar.color
    property alias sliderColor: slider.color
    property alias nudgeX: iconText.anchors.horizontalCenterOffset
    property alias nudgeY: iconText.anchors.verticalCenterOffset
    property alias text: iconText.text
    property alias textColor: iconText.color
    property alias textPixelSize: iconText.font.pixelSize
    property alias textPadding: iconText.padding

    Layout.fillWidth: true
    implicitHeight: textPixelSize + textPadding * 2

    from: 0
    to: 100

    background: StyledRect {
        id: sliderBar
        x: root.leftPadding
        y: root.topPadding + root.availableHeight / 2 - height / 2
        width: root.availableWidth
        height: parent.implicitHeight
        radius: height / 2
        color: Colors.surfaceContainerLow

        StyledRect {
            id: slider

            property bool animation: false

            width: Math.max(parent.radius * 2, root.visualPosition * (parent.width - handle.width) + handle.width)
            height: parent.height
            radius: parent.radius
            color: root.hovered ? Colors.secondary : Colors.primary

            Behavior on width {
                enabled: !GameMode.enabled

                Anim {
                    easing: Config.easingStandard
                }
            }
        }

        Item {
            visible: iconText.text !== ""
            implicitWidth: implicitHeight
            implicitHeight: parent.height

            IconText {
                id: iconText
                anchors.centerIn: parent
                color: Colors.textOnPrimary
                padding: Config.spacingXS
            }
        }

        HoverHandler {
            cursorShape: Qt.PointingHandCursor
        }
    }

    handle: Rectangle {
        id: handle
        width: root.height
        height: root.height
        opacity: 0
    }
}
