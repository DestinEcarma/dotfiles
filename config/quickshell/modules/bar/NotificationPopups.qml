import QtQuick
import QtQuick.Layouts

import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Notifications

import qs.config
import qs.components
import qs.services
import qs.modules.bar.components

ColumnLayout {
    id: root

    readonly property int maxPupups: 3
    readonly property int defaultTimeout: 5000

    width: 360
    spacing: Config.spacingS

    ColumnLayout {
        width: 360
        spacing: Config.spacingS

        Repeater {
            model: ScriptModel {
                values: Notifs.popups
            }

            delegate: CardRow {
                id: popup

                required property Notification modelData
                required property int index

                property bool closing: false
                property bool shown: false
                property bool expanded: false

                property real dragX: 0
                property real dragStartX: 0
                readonly property bool held: dragHandler.active || tapHandler.pressed
                readonly property real dismissThreshold: width * 0.4

                readonly property date receivedAt: new Date()
                property date now: new Date()

                function formatAge(): string {
                    const secs = Math.floor((now - receivedAt) / 1000);
                    if (secs < 60)
                        return "now";
                    const mins = Math.floor(secs / 60);
                    if (mins < 60)
                        return mins + "m ago";
                    const hours = Math.floor(mins / 60);
                    if (hours < 24)
                        return hours + "h ago";
                    return Math.floor(hours / 24) + "d ago";
                }

                readonly property bool hasImage: popup.modelData.image !== ""
                readonly property bool overflow: index >= root.maxPupups

                onOverflowChanged: {
                    if (overflow)
                        closing = true;
                }

                clip: true
                visible: implicitHeight > 0
                opacity: shown && !closing ? 1 : 0

                transform: Translate {
                    x: popup.dragX
                }

                implicitHeight: shown && !closing ? rowContent.implicitHeight + margins * 2 : 0
                spacing: Config.spacingS

                Component.onCompleted: shown = true

                onImplicitHeightChanged: {
                    if (closing && implicitHeight === 0)
                        Notifs.hidePopup(popup.modelData);
                }

                Item {
                    width: 40
                    height: 40
                    // Buggy; a single frame jumps to target y
                    // y: (popup.height - height) / 2 - popup.margins
                    Layout.alignment: Qt.AlignTop

                    ClippingRectangle {
                        anchors.fill: parent
                        radius: Config.radiusXS
                        color: "transparent"
                        visible: popup.hasImage

                        Image {
                            anchors.fill: parent
                            source: popup.hasImage ? popup.modelData.image : ""
                            fillMode: Image.PreserveAspectCrop
                            sourceSize: Qt.size(80, 80)
                            asynchronous: true
                        }
                    }

                    Image {
                        anchors.fill: parent
                        visible: !popup.hasImage && popup.modelData.appIcon !== ""
                        source: visible ? Quickshell.iconPath(popup.modelData.appIcon) : ""
                        sourceSize: Qt.size(width, height)
                    }

                    IconText {
                        anchors.centerIn: parent
                        visible: !popup.hasImage && popup.modelData.appIcon === ""
                        text: "notifications"
                        font.pixelSize: Config.iconSizeL
                    }

                    Image {
                        visible: popup.hasImage && popup.modelData.appIcon !== ""
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        anchors.rightMargin: -4
                        anchors.bottomMargin: -4
                        width: 18
                        height: 18
                        source: visible ? Quickshell.iconPath(popup.modelData.appIcon) : ""
                        fillMode: Image.PreserveAspectCrop
                        sourceSize: Qt.size(width, height)
                    }
                }

                ColumnLayout {
                    Layout.alignment: Qt.AlignTop | Qt.AlignLeft
                    Layout.fillWidth: true
                    spacing: 0

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Config.spacingS

                        StyledText {
                            Layout.fillWidth: true
                            text: popup.modelData.summary !== "" ? popup.modelData.summary : popup.modelData.appName
                            font.bold: true
                            elide: Text.ElideRight
                        }

                        StyledText {
                            id: timeLabel
                            Layout.alignment: Qt.AlignRight | Qt.AlignTop
                            opacity: 0.6
                            font.pixelSize: Config.fontSizeS ?? 11
                            text: popup.formatAge()
                        }
                    }

                    StyledText {
                        id: bodyText
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignLeft
                        text: popup.modelData.body
                        wrapMode: Text.Wrap
                        maximumLineCount: popup.expanded ? 3 : 1
                        elide: Text.ElideRight
                    }
                }

                HoverHandler {
                    id: hoverHandler
                    cursorShape: popup.held ? Qt.ClosedHandCursor : Qt.PointingHandCursor
                }

                TapHandler {
                    id: tapHandler
                    onTapped: {
                        if (bodyText.truncated)
                            popup.expanded = !popup.expanded;
                    }
                }

                DragHandler {
                    id: dragHandler
                    enabled: !popup.closing
                    target: null
                    xAxis.enabled: true
                    yAxis.enabled: false

                    onActiveChanged: {
                        if (active) {
                            popup.dragStartX = popup.dragX;
                            return;
                        }

                        if (Math.abs(popup.dragX) > popup.dismissThreshold) {
                            popup.dragX = (popup.dragX > 0 ? 1 : -1) * popup.width;
                            popup.closing = true;
                        } else {
                            popup.dragX = 0;
                        }
                    }

                    onTranslationChanged: {
                        if (active)
                            popup.dragX = popup.dragStartX + translation.x;
                    }
                }

                Timer {
                    running: popup.shown && !popup.closing
                    repeat: true
                    interval: 15000
                    onTriggered: popup.now = new Date()
                }

                Timer {
                    running: !popup.expanded && !popup.held && !popup.closing && !hoverHandler.hovered
                    interval: popup.modelData.expireTimeout > 0 ? popup.modelData.expireTimeout : root.defaultTimeout
                    onTriggered: popup.closing = true
                }

                Behavior on implicitHeight {
                    enabled: !GameMode.enabled
                    Anim {
                        easing: Config.easingStandard
                    }
                }

                Behavior on opacity {
                    enabled: !GameMode.enabled
                    Anim {}
                }

                Behavior on dragX {
                    enabled: !GameMode.enabled
                    Anim {
                        easing: Config.easingStandard
                    }
                }
            }
        }
    }
}
