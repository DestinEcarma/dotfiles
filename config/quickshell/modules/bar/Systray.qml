import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import Quickshell
import Quickshell.Services.SystemTray

import qs.config
import qs.components
import qs.services

Item {
    id: root

    readonly property bool hasTrayItems: SystemTray.items.values.length > 0
    property SystemTrayItem selectedTrayItem: null

    Connections {
        target: FocusService.grab

        function onActiveChanged() {
            if (!FocusService.grab.active)
                root.selectedTrayItem = null;
        }
    }

    Connections {
        target: SystemTray.items
        function onValuesChanged() {
            if (root.selectedTrayItem && !SystemTray.items.values.includes(root.selectedTrayItem))
                root.selectedTrayItem = null;
        }
    }

    implicitWidth: trayLoader.implicitWidth
    implicitHeight: trayLoader.implicitHeight

    Loader {
        id: trayLoader

        active: root.hasTrayItems
        asynchronous: true

        sourceComponent: Component {
            Item {
                implicitWidth: tray.implicitWidth
                implicitHeight: tray.implicitHeight

                Rectangle {
                    id: tray

                    readonly property int rawWidth: Math.max(30, (root.selectedTrayItem ? Math.max(contentRow.implicitWidth, trayMenu.implicitWidth) : contentRow.implicitWidth) + Config.spacingXS * 2)

                    implicitWidth: rawWidth
                    implicitHeight: root.selectedTrayItem ? 30 + trayMenu.implicitHeight : 30
                    radius: 15
                    color: Colors.background
                    clip: true

                    Item {
                        anchors.top: parent.top
                        anchors.left: parent.left
                        anchors.right: parent.right
                        implicitWidth: contentRow.implicitWidth + Config.spacingXS * 2
                        implicitHeight: 30

                        RowLayout {
                            id: contentRow

                            anchors.fill: parent
                            anchors.margins: Config.spacingXS
                            spacing: Config.spacingS

                            Repeater {
                                model: SystemTray.items

                                delegate: Item {
                                    id: trayItem

                                    required property SystemTrayItem modelData

                                    Layout.fillHeight: true
                                    Layout.preferredWidth: height

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton

                                        function toggleMenu() {
                                            if (root.selectedTrayItem === trayItem.modelData) {
                                                FocusService.releaseFocus();
                                                root.selectedTrayItem = null;
                                            } else {
                                                FocusService.requestFocus();
                                                root.selectedTrayItem = trayItem.modelData;
                                            }
                                        }

                                        onClicked: event => {
                                            const it = trayItem.modelData;

                                            if (event.button === Qt.LeftButton) {
                                                if (it.onlyMenu && it.hasMenu)
                                                    toggleMenu();
                                                else
                                                    it.activate();
                                            } else if (event.button === Qt.RightButton) {
                                                if (it.hasMenu)
                                                    toggleMenu();
                                                else
                                                    it.secondaryActivate();
                                            } else {
                                                it.secondaryActivate();
                                            }
                                        }
                                    }

                                    Image {
                                        anchors.fill: parent
                                        source: trayItem.modelData.icon
                                        sourceSize: Qt.size(width, height)
                                        fillMode: Image.PreserveAspectFit
                                    }
                                }
                            }
                        }
                    }

                    Item {
                        id: trayMenu
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.topMargin: 30
                        implicitWidth: 240
                        implicitHeight: menuColumn.implicitHeight + Config.spacingS
                        visible: root.selectedTrayItem !== null && root.selectedTrayItem.hasMenu

                        QsMenuOpener {
                            id: menuOpener
                            menu: root.selectedTrayItem?.menu ?? null
                        }

                        ColumnLayout {
                            id: menuColumn
                            anchors.fill: parent
                            anchors.leftMargin: Config.spacingS
                            anchors.rightMargin: Config.spacingS
                            anchors.bottomMargin: Config.spacingS
                            spacing: 0

                            Repeater {
                                model: menuOpener.children
                                delegate: ItemDelegate {
                                    id: menuItem
                                    required property QsMenuEntry modelData
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: modelData.isSeparator ? 1 : Config.fontSizeM + Config.spacingM
                                    leftPadding: Config.spacingS
                                    rightPadding: Config.spacingS
                                    topPadding: 0
                                    bottomPadding: 0
                                    enabled: modelData.enabled

                                    background: Rectangle {
                                        radius: Config.radiusXS
                                        color: menuItem.modelData.isSeparator || menuItem.hovered ? Colors.surfaceContainerHighest : "transparent"
                                    }

                                    contentItem: RowLayout {
                                        spacing: Config.spacingS
                                        visible: !menuItem.modelData.isSeparator

                                        Image {
                                            Layout.preferredWidth: 20
                                            Layout.preferredHeight: 20
                                            source: menuItem.modelData.icon
                                            visible: menuItem.modelData.icon !== ""
                                        }

                                        StyledText {
                                            Layout.fillWidth: true
                                            text: menuItem.modelData.text
                                            font.pixelSize: Config.fontSizeS
                                            color: menuItem.enabled ? Colors.textOnBackground : Colors.textOnSurfaceVariant
                                            elide: Text.ElideRight
                                        }
                                    }

                                    onClicked: {
                                        // TODO: implement for sub-menus
                                        if (modelData.hasChildren)
                                            return;
                                        FocusService.releaseFocus();
                                        menuItem.modelData.triggered();
                                    }
                                }
                            }
                        }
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
                }

                Shadow {
                    anchors.fill: tray
                    radius: tray.radius
                }
            }
        }
    }
}
