import QtQuick

import Quickshell.Services.SystemTray

import qs.config
import qs.components
import qs.services
import qs.modules.bar.components

Loader {
    id: root

    property int maxMenuHeight: 320
    readonly property int iconSize: Config.barHeight - Config.spacingXS * 2

    readonly property bool hasTrayItems: SystemTray.items.values.length > 0

    property SystemTrayItem selectedTrayItem: null
    readonly property bool menuOpen: selectedTrayItem !== null && selectedTrayItem.hasMenu

    active: hasTrayItems

    function toggleMenu(item) {
        selectedTrayItem = selectedTrayItem === item ? null : item;
    }

    onHasTrayItemsChanged: {
        if (!hasTrayItems)
            selectedTrayItem = null;
    }

    sourceComponent: StyledRect {
        id: tray

        readonly property real menuHeight: Math.min(menuList.implicitHeight, root.maxMenuHeight)

        readonly property real targetWidth: Math.max(Config.barHeight, Math.max(contentRow.implicitWidth, root.menuOpen ? menuView.implicitWidth : 0) + Config.spacingXS * 2)
        readonly property real targetHeight: Config.barHeight + (root.menuOpen ? tray.menuHeight + Config.spacingS : 0)

        property bool growingW: true
        property bool growingH: true

        onTargetWidthChanged: {
            if (!GameMode.enabled)
                growingW = targetWidth > implicitWidth;

            implicitWidth = targetWidth;
        }

        onTargetHeightChanged: {
            if (!GameMode.enabled)
                growingH = targetHeight > implicitHeight;

            implicitHeight = targetHeight;
        }

        implicitWidth: targetWidth
        implicitHeight: targetHeight
        radius: Config.barHeight / 2

        Row {
            id: contentRow
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.margins: Config.spacingXS
            spacing: Config.spacingS

            Repeater {
                model: SystemTray.items

                delegate: Item {
                    id: trayItem

                    required property SystemTrayItem modelData

                    readonly property bool selected: root.selectedTrayItem === modelData

                    implicitWidth: root.iconSize
                    implicitHeight: root.iconSize

                    Image {
                        id: icon
                        anchors.fill: parent
                        source: trayItem.modelData.icon
                        sourceSize: Qt.size(width, height)
                        fillMode: Image.PreserveAspectFit
                        asynchronous: true
                    }

                    IconText {
                        anchors.centerIn: parent
                        visible: trayItem.modelData.icon === "" || icon.status === Image.Error
                        text: "apps"
                        opacity: 0.75
                    }

                    MouseArea {
                        id: mouseArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton

                        onClicked: event => {
                            const item = trayItem.modelData;

                            switch (event.button) {
                            case Qt.LeftButton:
                                if (item.onlyMenu && item.hasMenu)
                                    root.toggleMenu(item);
                                else
                                    item.activate();
                                break;
                            case Qt.RightButton:
                                if (item.hasMenu)
                                    root.toggleMenu(item);
                                else
                                    item.secondaryActivate();
                                break;
                            default:
                                item.secondaryActivate();
                            }
                        }
                    }
                }
            }
        }

        Flickable {
            id: menuView
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.topMargin: Config.barHeight
            anchors.leftMargin: Config.spacingS
            anchors.rightMargin: Config.spacingS
            anchors.bottomMargin: Config.spacingS
            implicitWidth: 240
            contentHeight: menuList.implicitHeight
            clip: true
            interactive: contentHeight > height
            boundsBehavior: Flickable.StopAtBounds
            visible: root.menuOpen

            TrayMenuList {
                id: menuList
                width: menuView.implicitWidth - Config.spacingS * 2
                menu: root.menuOpen ? root.selectedTrayItem.menu : null
                onItemTriggered: root.selectedTrayItem = null
            }
        }

        HoverHandler {
            id: hoverHandler
        }

        Timer {
            interval: Config.closeDelay
            running: root.selectedTrayItem !== null && !hoverHandler.hovered
            onTriggered: root.selectedTrayItem = null
        }

        Shadow {
            anchors.fill: parent
            radius: parent.radius
        }

        Behavior on implicitWidth {
            enabled: !GameMode.enabled

            Anim {
                easing: tray.growingW ? Config.easingEmphasized : Config.easingStandard
            }
        }

        Behavior on implicitHeight {
            enabled: !GameMode.enabled

            Anim {
                easing: tray.growingH ? Config.easingEmphasized : Config.easingStandard
            }
        }
    }
}
