import QtQuick

import Quickshell

import qs.config
import qs.components
import qs.services

Item {
    id: root

    property bool expanded: false

    implicitWidth: island.implicitWidth
    implicitHeight: island.implicitHeight

    Connections {
        target: FocusService.grab

        function onActiveChanged() {
            if (FocusService.grab.active === false)
                root.expanded = false;
        }
    }

    Rectangle {
        id: island
        implicitWidth: root.expanded ? expandedContent.implicitWidth + Config.spacingL * 2 : (osdContent.visible ? osdContent.implicitWidth : collapsedContent.implicitWidth)
        implicitHeight: root.expanded ? expandedContent.implicitHeight + Config.spacingL * 2 : (osdContent.visible ? osdContent.implicitHeight : collapsedContent.implicitHeight)
        radius: root.expanded ? Config.radiusL : (osdContent.visible ? Config.radiusL : height / 2)

        clip: true

        color: Colors.background

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: root.expanded ? Qt.ArrowCursor : Qt.PointingHandCursor
            onClicked: {
                if (expandedContent.active === false)
                    expandedContent.active = true;

                root.expanded = true;
                FocusService.requestFocus();
            }
        }

        CollapsedContent {
            id: collapsedContent
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            visible: !root.expanded && !osdContent.visible
            opacity: root.expanded ? 0 : 1

            Behavior on opacity {
                enabled: !Config.gaming
                NumberAnimation {
                    duration: Config.animationNormal
                }
            }
        }

        ExpandedContent {
            id: expandedContent
            active: false
            anchors.fill: parent
            anchors.margins: Config.spacingL
            visible: opacity > 0
            opacity: root.expanded ? 1 : 0

            Behavior on opacity {
                enabled: !Config.gaming
                NumberAnimation {
                    duration: Config.animationNormal
                }
            }
        }

        OsdContent {
            id: osdContent
            anchors.centerIn: parent
            visible: !root.expanded && OsdService.active
        }

        Behavior on implicitWidth {
            enabled: !Config.gaming
            NumberAnimation {
                duration: Config.animationNormal
                easing.type: Config.easingStandard
            }
        }
        Behavior on implicitHeight {
            enabled: !Config.gaming
            NumberAnimation {
                duration: Config.animationNormal
                easing.type: Config.easingStandard
            }
        }
        Behavior on radius {
            enabled: !Config.gaming
            NumberAnimation {
                duration: Config.animationNormal
            }
        }
    }

    Shadow {
        anchors.fill: island
        radius: island.radius
    }
}
