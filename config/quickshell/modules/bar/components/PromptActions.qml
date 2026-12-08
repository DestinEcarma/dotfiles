import QtQuick
import QtQuick.Layouts

import qs.config
import qs.components

RowLayout {
    id: root

    property bool closeEnabled: true
    property bool showAccept: true
    property bool acceptEnabled: true

    signal closeRequested
    signal acceptRequested

    Layout.fillWidth: true

    IconButton {
        text: "close"
        implicitWidth: 30
        implicitHeight: 30
        nudgeY: 1
        enabled: root.closeEnabled
        color: hovered ? Colors.surfaceContainerHighest : Colors.surfaceContainerHigh
        tapHandler.onTapped: root.closeRequested()
    }

    Item {
        Layout.fillWidth: true
    }

    IconButton {
        visible: root.showAccept
        text: "check"
        implicitWidth: 30
        implicitHeight: 30
        nudgeY: 1
        enabled: root.acceptEnabled
        color: enabled ? (hovered ? Colors.secondaryContainer : Colors.secondary) : Colors.surfaceContainerLowest
        textColor: {
            if (!enabled)
                return Colors.textOnSurfaceVariant;
            return hovered ? Colors.textOnSecondaryContainer : Colors.textOnSecondary;
        }
        tapHandler.onTapped: root.acceptRequested()
    }
}
