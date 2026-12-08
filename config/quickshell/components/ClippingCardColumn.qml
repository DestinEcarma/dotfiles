import QtQuick
import QtQuick.Layouts

import Quickshell.Widgets

import qs.config
import qs.services

StyledRect {
    id: root

    property alias rect: root
    property alias clippingRect: clippingRect
    property alias columnContent: columnContent
    property alias spacing: columnContent.spacing
    property alias margins: columnContent.anchors.margins

    default property alias trailing: columnContent.data

    Layout.fillWidth: true
    implicitHeight: columnContent.implicitHeight + margins * 2
    radius: Config.radiusM
    color: Colors.surfaceContainerLow

    ClippingRectangle {
        id: clippingRect
        anchors.fill: parent
        color: "transparent"
        radius: root.radius

        ColumnLayout {
            id: columnContent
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
