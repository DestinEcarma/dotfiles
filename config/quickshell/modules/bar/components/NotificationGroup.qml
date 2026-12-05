import QtQuick
import QtQuick.Layouts

import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Notifications

import qs.config
import qs.components
import qs.services
import qs.modules.bar.components

CardColumn {
    id: content

    required property var group

    readonly property Notification latest: group?.items[0] ?? null
    readonly property int count: group?.items.length ?? 0
    property bool expanded: false

    implicitWidth: 360
    implicitHeight: 0

    Component.onCompleted: implicitHeight = column.implicitHeight + Config.spacingM * 2

    onLatestChanged: {
        expiry.restart();
        if (count <= 1)
            expanded = false;
    }

    Timer {
        id: expiry
        interval: content.latest?.expireTimeout > 0 ? content.latest.expireTimeout * 1000 : 5000
        running: content.latest !== null && content.latest.urgency !== 2 && !hover.hovered && !content.expanded
        onTriggered: Notifs.hideGroup(content.group)
    }

    ColumnLayout {
        id: column
        width: parent.width
        spacing: Config.spacingS

        RowLayout {
            Layout.fillWidth: true

            Image {
                source: content.group?.appIcon ? Quickshell.iconPath(content.group.appIcon, true) : ""
                sourceSize: Qt.size(16, 16)
                visible: source != ""
            }

            Text {
                text: content.group?.appName ?? ""
                color: "white"
                opacity: 0.7
                Layout.fillWidth: true
            }

            Text {
                visible: content.count > 1
                text: content.expanded ? "Collapse" : "+" + (content.count - 1) + " more"
                color: "white"
                TapHandler {
                    onTapped: content.expanded = !content.expanded
                }
            }
        }

        NotificationRow {
            notif: content.latest
            Layout.fillWidth: true
        }

        ClippingRectangle {
            implicitHeight: content.expanded ? expandedContent.implicitHeight : 0
            Layout.fillWidth: true
            color: "transparent"

            ColumnLayout {
                id: expandedContent
                width: parent.width
                visible: opacity > 0
                opacity: content.expanded ? 1 : 0

                Repeater {
                    model: expandedContent.opacity > 0 ? content.group.items.slice(1, 6) : []

                    delegate: NotificationRow {
                        required property var modelData
                        notif: modelData
                        Layout.fillWidth: true
                        compact: true
                    }
                }

                Behavior on opacity {
                    enabled: !GameMode.enabled
                    Anim {}
                }
            }

            Behavior on implicitHeight {
                enabled: !GameMode.enabled
                Anim {}
            }
        }
    }

    HoverHandler {
        id: hover
    }

    Behavior on implicitHeight {
        enabled: !GameMode.enabled
        Anim {}
    }
}
