import QtQuick
import QtQuick.Layouts

import Quickshell.Widgets

import qs.config
import qs.services

StyledRect {
    id: root

    property alias rect: root
    property alias clippingRect: clippingRect
    property alias rowContent: rowContent
    property alias spacing: rowContent.spacing
    property alias margins: rowContent.anchors.margins

    default property alias trailing: rowContent.data

    Layout.fillWidth: true
    implicitHeight: rowContent.implicitHeight + margins * 2
    radius: Config.radiusM
    color: Colors.surfaceContainerLow

    ClippingRectangle {
        id: clippingRect
        anchors.fill: parent
        color: "transparent"
        radius: root.radius

        RowLayout {
            id: rowContent
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: Config.spacingM
            spacing: Config.spacingXS
        }
    }

    Behavior on opacity {
        enabled: !GameMode.enabled
        Anim {}
    }
}
