import QtQuick
import QtQuick.Layouts

import qs.config

StyledRect {
    id: root

    property alias rect: root
    property alias rowContent: rowContent
    property alias spacing: rowContent.spacing
    property alias margins: rowContent.anchors.margins

    default property alias trailing: rowContent.data

    Layout.fillWidth: true
    implicitHeight: rowContent.implicitHeight + margins * 2
    radius: Config.radiusM
    color: Colors.surfaceContainerLow

    RowLayout {
        id: rowContent
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: Config.spacingM
        spacing: Config.spacingXS
    }
}
