import QtQuick
import QtQuick.Layouts

import qs.config
import qs.components

ColumnLayout {
    id: root

    property string label: ""
    property string icon: ""
    property color primary: Colors.primary

    signal activated

    spacing: Config.spacingS

    StyledRect {
        Layout.preferredWidth: 150
        Layout.preferredHeight: 150
        radius: Config.radiusL
        color: hoverHandler.hovered ? Colors.surfaceContainerHighest : Colors.surfaceContainer

        IconText {
            anchors.centerIn: parent
            text: root.icon
            font.pixelSize: Config.iconSizeXXXL
            color: Colors.textOnSurface
        }
    }

    HoverHandler {
        id: hoverHandler
        cursorShape: Qt.PointingHandCursor
    }

    TapHandler {
        onTapped: root.activated()
    }

    StyledText {
        Layout.alignment: Qt.AlignHCenter
        text: root.label
        font.pixelSize: Config.fontSizeS
        color: Colors.textOnSurface
        opacity: 0.75
    }
}
