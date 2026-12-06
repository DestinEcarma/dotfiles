import QtQuick
import Quickshell.Widgets

import Quickshell.Hyprland

import qs.config
import qs.components
import qs.services

StyledRect {
    id: root

    readonly property int workspaceSize: Config.barHeight - Config.spacingXS * 2
    readonly property real targetWidth: Math.max(contentRow.implicitWidth + Config.spacingXS * 2, Config.barHeight)

    property real lastTarget: targetWidth
    property bool growingW: true

    onTargetWidthChanged: {
        growingW = targetWidth > lastTarget;
        lastTarget = targetWidth;
    }

    implicitWidth: Math.max(contentRow.implicitWidth + Config.spacingXS * 2, Config.barHeight)
    implicitHeight: Config.barHeight
    radius: height / 2

    ClippingRectangle {
        anchors.fill: parent
        anchors.margins: Config.spacingXS
        radius: height / 2
        color: "transparent"

        Row {
            id: contentRow
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            spacing: Config.spacingS

            Repeater {
                model: Hyprland.workspaces

                delegate: StyledRect {
                    id: wsDot

                    required property HyprlandWorkspace modelData
                    readonly property bool isVisible: modelData.id > 0 && (modelData.toplevels.values.length > 0 || modelData.active)
                    readonly property bool isActive: modelData.active

                    visible: isVisible
                    implicitWidth: root.workspaceSize
                    implicitHeight: root.workspaceSize
                    radius: height / 2

                    color: {
                        if (hoverHandler.hovered && !isActive)
                            return Colors.primaryContainer;

                        return isActive ? Colors.primary : Colors.surfaceContainerHighest;
                    }

                    StyledText {
                        opacity: wsDot.isActive || hoverHandler.hovered ? 1 : 0
                        anchors.centerIn: parent
                        text: modelData.name || modelData.id.toString()
                        font.bold: true
                        color: hoverHandler.hovered && !wsDot.isActive ? Colors.textOnPrimaryContainer : Colors.textOnPrimary

                        Behavior on opacity {
                            enabled: !GameMode.enabled
                            Anim {}
                        }
                    }

                    HoverHandler {
                        id: hoverHandler
                        cursorShape: Qt.PointingHandCursor
                    }

                    TapHandler {
                        onTapped: modelData.activate()
                    }
                }
            }
        }
    }

    Behavior on implicitWidth {
        enabled: !GameMode.enabled

        Anim {
            easing: root.growingW ? Config.easingEmphasized : Config.easingStandard
        }
    }

    Shadow {
        anchors.fill: parent
        radius: parent.radius
    }
}
