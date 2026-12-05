import QtQuick
import QtQuick.Layouts

import qs.config

CardRow {
    id: root

    property string icon: ""
    property string label: ""
    property string caption: ""
    property bool iconToggled: false
    property bool iconInteractive: true

    signal activated
    signal iconActivated

    margins: Config.spacingS
    Layout.fillWidth: true
    implicitHeight: rowContent.implicitHeight + margins * 2
    radius: Config.radiusM
    color: capsuleHover.hovered ? Colors.surfaceContainer : Colors.surfaceContainerLow

    IconButton {
        enabled: root.iconInteractive
        implicitWidth: 45
        implicitHeight: 45
        radius: height / 2
        text: root.icon

        color: {
            if (root.iconToggled)
                return hovered ? Colors.secondary : Colors.primary;
            return hovered ? Colors.surfaceContainerHighest : Colors.surfaceContainerHigh;
        }

        textColor: {
            if (root.iconToggled)
                return hovered ? Colors.textOnSecondary : Colors.textOnPrimary;
            return Colors.textOnSurface;
        }

        tapHandler.onTapped: root.iconActivated()
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: -1

        StyledText {
            text: root.label
            font.bold: true
            color: Colors.textOnSurface
            Layout.fillWidth: true
        }

        StyledText {
            visible: root.caption !== ""
            text: root.caption
            font.pixelSize: Config.fontSizeS
            opacity: 0.75
            color: Colors.textOnSurface
            Layout.fillWidth: true
            elide: Text.ElideRight
        }
    }

    HoverHandler {
        id: capsuleHover
        cursorShape: Qt.PointingHandCursor
    }

    TapHandler {
        onTapped: root.activated()
    }
}
