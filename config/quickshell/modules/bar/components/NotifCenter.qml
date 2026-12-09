import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import Quickshell
import Quickshell.Services.Notifications

import qs.config
import qs.components
import qs.services

ColumnLayout {
    id: root

    readonly property int peek: 8
    readonly property int maxGhosts: 2
    readonly property bool opened: IslandState.controlCenterOpen

    readonly property var sorted: Notifs.history.slice().reverse()

    readonly property var grouped: {
        const names = [];
        const map = {};

        for (const n of sorted) {
            const key = n.appName;

            if (!(key in map)) {
                map[key] = [];
                names.push(key);
            }

            map[key].push(n);
        }

        return {
            names: names,
            map: map
        };
    }

    property date now: new Date()

    onOpenedChanged: if (opened)
        now = new Date()

    Layout.fillWidth: true
    spacing: Config.spacingM

    Timer {
        running: root.opened && root.sorted.length > 0
        repeat: true
        interval: 15000
        onTriggered: root.now = new Date()
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: Config.spacingS

        StyledText {
            Layout.fillWidth: true
            text: "Notifications"
            font.bold: true
            color: Colors.textOnSurface
        }

        IconButton {
            visible: root.sorted.length > 0
            text: "clear_all"
            textPixelSize: Config.iconSizeS
            color: hovered ? Colors.surfaceContainer : Colors.surfaceContainerLow
            tapHandler.onTapped: Notifs.dismissAll()
        }

        IconButton {
            text: Notifs.doNotDisturb ? "do_not_disturb_off" : "do_not_disturb_on_total_silence"
            color: hovered ? Colors.surfaceContainer : Colors.surfaceContainerLow
            tapHandler.onTapped: Notifs.doNotDisturb = !Notifs.doNotDisturb
            textPixelSize: Config.iconSizeS
        }
    }

    Flickable {
        id: notifsFlick

        property bool childScrolling: false

        Layout.fillWidth: true
        Layout.preferredHeight: Math.min(columnContent.implicitHeight, 360)
        implicitHeight: Layout.preferredHeight
        contentWidth: width
        contentHeight: columnContent.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        interactive: !childScrolling && contentHeight > height

        ColumnLayout {
            id: columnContent
            width: parent.width

            StyledText {
                visible: root.sorted.length === 0
                Layout.fillWidth: true
                Layout.bottomMargin: Config.spacingL
                text: "No notifications"
                horizontalAlignment: Text.AlignHCenter
                color: Colors.textOnSurfaceVariant
                opacity: 0.6
            }

            Repeater {
                model: ScriptModel {
                    values: root.grouped.names
                }

                delegate: ColumnLayout {
                    id: group

                    required property string modelData

                    readonly property var items: root.grouped.map[modelData] ?? []
                    readonly property int count: items.length
                    readonly property int ghostCount: Math.min(count - 1, root.maxGhosts)

                    property bool expanded: false
                    property bool clearing: false
                    property bool cleared: false
                    property real stackDragX: 0

                    readonly property var visibleItems: expanded ? items : items.slice(0, 1)

                    Layout.fillWidth: true
                    spacing: Config.spacingXS

                    onCountChanged: if (count <= 1)
                        expanded = false

                    function clearAll() {
                        if (cleared)
                            return;

                        cleared = true;

                        for (const n of items)
                            n.dismiss();
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.leftMargin: Config.spacingS
                        spacing: Config.spacingS
                        visible: group.expanded && group.count > 1
                        opacity: visible ? 1 : 0

                        StyledText {
                            Layout.fillWidth: true
                            text: group.modelData !== "" ? group.modelData : "Notifications"
                            font.bold: true
                            color: Colors.textOnSurfaceVariant
                            elide: Text.ElideRight
                        }

                        ActionButton {
                            text: "Show less"
                            implicitHeight: parent.height
                            tapHandler.onTapped: group.expanded = false
                            color: hovered ? Colors.surfaceContainer : Colors.surfaceContainerLow
                        }

                        IconButton {
                            text: "close"
                            textPixelSize: Config.iconSizeXS
                            tapHandler.onTapped: group.clearing = true
                        }

                        Behavior on opacity {
                            enabled: !GameMode.enabled
                            Anim {}
                        }
                    }

                    Repeater {
                        model: ScriptModel {
                            values: group.visibleItems
                        }

                        delegate: NotifBase {
                            id: notifCard

                            now: root.now
                            stacked: !group.expanded && group.count > 1
                            hiddenCount: group.count - 1
                            forceClose: group.clearing
                            dismissOnInteract: true
                            instantAppear: !root.opened
                            collapseWhen: !root.opened

                            onExpandStack: group.expanded = true

                            Binding {
                                target: notifsFlick
                                property: "childScrolling"
                                value: notifCard.flickInteracting
                            }

                            onClosed: {
                                if (group.clearing)
                                    group.clearAll();
                                else
                                    modelData.dismiss();
                            }

                            onSwiped: {
                                if (stacked)
                                    group.clearing = true;
                                else
                                    dismiss();
                            }

                            Binding {
                                target: group
                                property: "stackDragX"
                                value: notifCard.dragX
                                when: notifCard.stacked
                            }
                        }
                    }

                    Item {
                        z: -1
                        Layout.fillWidth: true
                        Layout.topMargin: -group.spacing
                        implicitHeight: visible ? group.ghostCount * root.peek : 0
                        visible: !group.expanded && group.ghostCount > 0 && !group.clearing

                        Repeater {
                            model: group.ghostCount

                            delegate: StyledRect {
                                required property int index
                                readonly property int level: group.ghostCount - index

                                y: level * root.peek - height
                                height: 40
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.leftMargin: level * 10
                                anchors.rightMargin: level * 10
                                z: -level
                                radius: Config.radiusM
                                color: Qt.darker(Colors.surfaceContainer, level * 0.2 + 1)

                                transform: Translate {
                                    x: group.stackDragX
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
