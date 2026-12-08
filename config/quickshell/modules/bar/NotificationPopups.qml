import QtQuick
import QtQuick.Layouts

import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Notifications

import qs.config
import qs.components
import qs.services

ColumnLayout {
    id: root

    readonly property int maxPopups: 3
    readonly property int defaultTimeout: 5000
    readonly property int lowTimeout: 3000
    readonly property int expandedBodyLines: 4
    readonly property bool actionOnClick: true

    property int replyFieldCount: 0
    readonly property bool wantsKeyboard: replyFieldCount > 0

    width: 360
    spacing: Config.spacingS

    component WrapperActionButton: ActionButton {
        Layout.fillWidth: text !== ""
        implicitHeight: 28
        implicitWidth: text !== "" ? 64 : 28
        radius: height / 2
        opacity: enabled ? 1 : 0.4
        iconPixelSize: Config.iconSizeXS
    }

    Repeater {
        model: ScriptModel {
            values: Notifs.popups
        }

        delegate: ClippingCardRow {
            id: popup

            required property Notification modelData
            required property int index

            property bool closing: false
            property bool shown: false
            property bool expanded: false
            property bool dismissOnClose: false

            property real dragX: 0
            property real dragStartX: 0
            readonly property bool held: dragHandler.active || tapHandler.pressed
            readonly property real dismissThreshold: width * 0.4

            readonly property date receivedAt: new Date()
            property date now: new Date()

            function formatAge() {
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

            readonly property bool critical: modelData.urgency === NotificationUrgency.Critical
            readonly property bool low: modelData.urgency === NotificationUrgency.Low

            readonly property color accent: critical ? Colors.error : Colors.textOnSurfaceVariant

            readonly property int timeoutMs: {
                if (critical)
                    return 0;

                const t = modelData.expireTimeout * 1000;

                if (t > 0)
                    return t;
                return low ? root.lowTimeout : root.defaultTimeout;
            }

            property real elapsed: 0
            property double lastTick: 0
            readonly property real progress: timeoutMs > 0 ? Math.max(0, 1 - elapsed / timeoutMs) : 1
            readonly property bool pauseTimeout: expanded || held || hoverHandler.hovered || replyInput.activeFocus || replyInput.text !== ""

            readonly property var visibleActions: {
                const out = [];
                const all = modelData.actions;

                for (let i = 0; i < all.length; i++)
                    if (all[i].identifier !== "default")
                        out.push(all[i]);

                return out;
            }

            readonly property var defaultAction: {
                const all = modelData.actions;

                for (let i = 0; i < all.length; i++)
                    if (all[i].identifier === "default")
                        return all[i];

                return null;
            }

            readonly property bool hasActions: visibleActions.length > 0
            readonly property bool hasReply: modelData.hasInlineReply

            readonly property bool expandable: expanded || bodyText.truncated || hasActions || hasReply
            readonly property bool clickable: (root.actionOnClick && defaultAction !== null) || expandable

            readonly property bool replyVisible: expanded && hasReply && !closing
            onReplyVisibleChanged: root.replyFieldCount += replyVisible ? 1 : -1

            function hide() {
                closing = true;
            }

            function dismiss() {
                dismissOnClose = true;
                closing = true;
            }

            function invokeAction(action) {
                hide();
                action.invoke();
            }

            function sendReply() {
                const text = replyInput.text.trim();

                if (text === "")
                    return;

                replyInput.text = "";
                hide();
                modelData.sendInlineReply(text);
            }

            readonly property bool hasImage: popup.modelData.image !== ""
            readonly property bool overflow: index >= root.maxPopups

            visible: !overflow && implicitHeight > 0
            opacity: shown && !closing && !overflow ? 1 : 0

            transform: Translate {
                x: popup.dragX
            }

            implicitHeight: !overflow && shown && !closing ? rowContent.implicitHeight + margins * 2 : 0
            spacing: Config.spacingS

            Component.onCompleted: shown = true
            Component.onDestruction: if (replyVisible)
                root.replyFieldCount--

            onImplicitHeightChanged: {
                if (!closing || implicitHeight !== 0)
                    return;

                const n = popup.modelData;
                const full = popup.dismissOnClose;
                Notifs.hidePopup(n);

                if (full)
                    n.dismiss();
            }

            Timer {
                id: timeoutTimer
                interval: 33
                repeat: true
                running: popup.shown && !popup.closing && !popup.overflow && popup.timeoutMs > 0 && !popup.pauseTimeout

                onRunningChanged: popup.lastTick = running ? Date.now() : 0

                onTriggered: {
                    const t = Date.now();
                    popup.elapsed += t - popup.lastTick;
                    popup.lastTick = t;

                    if (popup.elapsed >= popup.timeoutMs)
                        popup.closing = true;
                }
            }

            StyledRect {
                parent: popup.clippingRect.contentItem
                visible: popup.critical
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.topMargin: 8
                anchors.bottomMargin: 8
                width: 3
                radius: 2
                color: popup.accent
            }

            StyledRect {
                parent: popup.clippingRect.contentItem
                visible: popup.timeoutMs > 0 && !popup.closing && !popup.overflow
                anchors.left: parent.left
                anchors.bottom: parent.bottom
                height: 3
                radius: 2
                width: parent.width * popup.progress
                color: popup.accent
                opacity: popup.pauseTimeout ? 0.5 : 1

                Behavior on opacity {
                    enabled: !GameMode.enabled
                    Anim {}
                }

                Behavior on width {
                    enabled: !GameMode.enabled

                    Anim {
                        easing: Config.easingStandard
                    }
                }
            }

            Item {
                width: 40
                height: 40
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

                IconImage {
                    anchors.fill: parent
                    visible: !popup.hasImage && popup.modelData.appIcon !== ""
                    source: visible ? Quickshell.iconPath(popup.modelData.appIcon) : ""
                }

                IconText {
                    anchors.centerIn: parent
                    visible: !popup.hasImage && popup.modelData.appIcon === ""
                    text: popup.critical ? "priority_high" : "notifications"
                    font.pixelSize: Config.iconSizeL
                    color: Colors.textOnSurface
                }

                IconImage {
                    visible: popup.hasImage && popup.modelData.appIcon !== ""
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.rightMargin: -4
                    anchors.bottomMargin: -4
                    width: 18
                    height: 18
                    source: visible ? Quickshell.iconPath(popup.modelData.appIcon) : ""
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
                        font.bold: !popup.low
                        elide: Text.ElideRight
                        color: Colors.textOnSurface
                    }

                    StyledText {
                        id: timeLabel
                        Layout.alignment: Qt.AlignRight | Qt.AlignTop
                        opacity: 0.6
                        font.pixelSize: Config.fontSizeS
                        text: popup.formatAge()
                        color: Colors.textOnSurfaceVariant
                    }

                    Item {
                        id: chevron
                        visible: popup.expandable
                        Layout.alignment: Qt.AlignRight | Qt.AlignTop
                        implicitWidth: 20
                        implicitHeight: 20

                        IconText {
                            anchors.centerIn: parent
                            text: "expand_more"
                            font.pixelSize: 18
                            opacity: 0.6
                            color: Colors.textOnSurfaceVariant
                            rotation: popup.expanded ? 180 : 0

                            Behavior on rotation {
                                enabled: !GameMode.enabled

                                Anim {
                                    easing: Config.easingStandard
                                }
                            }
                        }
                    }
                }

                StyledText {
                    id: bodyText
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignLeft
                    color: Colors.textOnSurfaceVariant
                    linkColor: Colors.primary
                    text: popup.modelData.body
                    textFormat: /<(b|i|u|a)[\s>]/i.test(popup.modelData.body) ? Text.StyledText : Text.PlainText
                    wrapMode: Text.Wrap
                    maximumLineCount: popup.expanded ? root.expandedBodyLines : 1
                    elide: Text.ElideRight

                    onLinkActivated: link => {
                        Qt.openUrlExternally(link);
                        popup.hide();
                    }
                }

                ColumnLayout {
                    id: extras
                    Layout.fillWidth: true
                    Layout.topMargin: Config.spacingS
                    spacing: Config.spacingXS
                    visible: popup.expanded
                    opacity: popup.expanded ? 1 : 0

                    CardRow {
                        id: replyRow
                        visible: popup.hasReply
                        margins: 0
                        implicitHeight: 32
                        spacing: Config.spacingXS
                        radius: height / 2
                        color: replyInput.focus ? Colors.surfaceContainerHighest : Colors.surfaceContainerHigh

                        StyledTextField {
                            id: replyInput
                            Layout.fillWidth: true
                            verticalAlignment: TextInput.AlignVCenter
                            color: Colors.textOnSurface
                            clip: true
                            onAccepted: popup.sendReply()
                            Keys.onEscapePressed: focus = false
                            placeholderText: popup.modelData.inlineReplyPlaceholder !== "" ? popup.modelData.inlineReplyPlaceholder : "Reply"
                            background: null
                            rightPadding: 0
                        }

                        WrapperActionButton {
                            icon: "send"
                            color: "transparent"
                            enabled: replyInput.text.trim() !== ""
                            tapHandler.onTapped: popup.sendReply()
                        }
                    }

                    RowLayout {
                        id: actionsRow
                        Layout.fillWidth: true
                        spacing: Config.spacingXS

                        WrapperActionButton {
                            icon: "close"
                            tapHandler.onTapped: popup.dismiss()
                        }

                        Repeater {
                            model: popup.visibleActions

                            delegate: WrapperActionButton {
                                required property var modelData

                                text: modelData.text
                                tapHandler.onTapped: popup.invokeAction(modelData)
                            }
                        }

                        Item {
                            Layout.fillWidth: !popup.hasActions
                            visible: !popup.hasActions
                        }

                        WrapperActionButton {
                            icon: copyTimer.running ? "check" : "content_copy"

                            tapHandler.onTapped: {
                                Quickshell.clipboardText = popup.modelData.body;
                                copyTimer.restart();
                            }

                            Timer {
                                id: copyTimer
                                interval: 2000
                            }
                        }
                    }

                    Behavior on opacity {
                        enabled: !GameMode.enabled
                        Anim {}
                    }
                }
            }

            HoverHandler {
                id: hoverHandler
                parent: popup.rect
                cursorShape: popup.held ? Qt.ClosedHandCursor : bodyText.hoveredLink !== "" ? Qt.PointingHandCursor : popup.clickable ? Qt.PointingHandCursor : Qt.ArrowCursor
            }

            TapHandler {
                id: tapHandler
                parent: popup.rect

                onTapped: {
                    if (bodyText.hoveredLink !== "")
                        return;
                    if (root.actionOnClick && popup.defaultAction !== null)
                        popup.invokeAction(popup.defaultAction);
                    else if (popup.expandable)
                        popup.expanded = !popup.expanded;
                }
            }

            TapHandler {
                parent: popup.rect
                acceptedButtons: Qt.MiddleButton
                onTapped: popup.dismiss()
            }

            DragHandler {
                id: dragHandler
                parent: popup.rect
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
                        popup.dismiss();
                    } else
                        popup.dragX = 0;
                }

                onTranslationChanged: if (active)
                    popup.dragX = popup.dragStartX + translation.x
            }

            Timer {
                running: popup.shown && !popup.closing
                repeat: true
                interval: 15000
                onTriggered: popup.now = new Date()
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
                Anim {}
            }
        }
    }
}
