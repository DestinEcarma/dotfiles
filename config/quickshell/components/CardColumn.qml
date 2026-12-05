import QtQuick.Layouts

import qs.config

StyledRect {
    id: root

    property alias rect: root
    property alias columnContent: columnContent
    property alias spacing: columnContent.spacing
    property alias margins: columnContent.anchors.margins
    default property alias trailing: columnContent.data

    Layout.fillWidth: true
    implicitHeight: columnContent.implicitHeight + margins * 2
    radius: Config.radiusM
    color: Colors.surfaceContainerLow

    ColumnLayout {
        id: columnContent
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: Config.spacingM
        spacing: Config.spacingXS
    }
}
