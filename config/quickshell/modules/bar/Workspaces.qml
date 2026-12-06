import QtQuick
import Quickshell.Widgets
import Quickshell.Hyprland

import qs.config
import qs.components
import qs.services

StyledRect {
    id: root

    readonly property int dotSize: Config.barHeight - Config.spacingS * 2
    readonly property int slotSize: Config.barHeight - Config.spacingXS * 2   // active indicator size
    readonly property real targetWidth: Math.max(contentRow.implicitWidth + Config.spacingXS * 2, Config.barHeight)

    property real lastTarget: targetWidth
    property bool growingW: true

    onTargetWidthChanged: {
        growingW = targetWidth > lastTarget;
        lastTarget = targetWidth;
    }

    property Item activeSlot: null
    readonly property real targetLeft: activeSlot ? activeSlot.x : 0

    property real indLeft: 0
    property real indRight: slotSize
    property bool movingRight: true

    onTargetLeftChanged: {
        const newRight = targetLeft + slotSize;
        movingRight = targetLeft > indLeft;
        indLeft = targetLeft;
        indRight = newRight;
    }

    implicitWidth: targetWidth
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
            spacing: Config.spacingXS

            Repeater {
                model: Hyprland.workspaces

                delegate: Item {
                    id: slot

                    required property HyprlandWorkspace modelData
                    readonly property bool isVisible: modelData.id > 0 && (modelData.toplevels.values.length > 0 || modelData.active)
                    readonly property bool isActive: modelData.active
                    readonly property string label: modelData.name || modelData.id.toString()

                    visible: isVisible
                    width: root.slotSize
                    height: parent.height

                    onIsActiveChanged: if (isActive)
                        root.activeSlot = slot
                    Component.onCompleted: if (isActive)
                        root.activeSlot = slot

                    StyledRect {
                        anchors.centerIn: parent
                        width: root.dotSize
                        height: root.dotSize
                        radius: height / 2
                        color: hoverHandler.hovered && !slot.isActive ? Colors.primaryContainer : Colors.surfaceContainerHighest

                        Behavior on color {
                            enabled: !GameMode.enabled
                            ColorAnimation {
                                duration: 150
                            }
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

        StyledRect {
            id: indicator

            x: root.indLeft
            width: root.indRight - root.indLeft
            height: root.slotSize
            y: parent.height / 2 - height / 2
            radius: height / 2
            color: Colors.primary
            visible: root.activeSlot !== null

            StyledText {
                anchors.centerIn: parent
                text: root.activeSlot ? root.activeSlot.label : ""
                font.bold: true
                color: Colors.textOnPrimary
            }
        }
    }

    Behavior on indRight {
        enabled: !GameMode.enabled
        NumberAnimation {
            duration: root.movingRight ? Config.animationFast : Config.animationSlow
            easing: Config.easingStandard
        }
    }

    Behavior on indLeft {
        enabled: !GameMode.enabled
        NumberAnimation {
            duration: root.movingRight ? Config.animationSlow : Config.animationFast
            easing: Config.easingStandard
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
