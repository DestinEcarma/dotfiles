import QtQuick
import QtQuick.Layouts

import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Notifications

import qs.config
import qs.components
import qs.services

ClippingCardRow {
    id: root

    component WrapperIconButton: IconButton {
        textPixelSize: Config.iconSizeXS
        color: hovered ? Colors.surfaceContainerHighest : Colors.surfaceContainerHigh
    }

    component NotifIcon: Item {
        id: icon

        required property string image
        required property string appIcon
        required property bool critical

        readonly property bool hasImage: image !== ""

        implicitWidth: 40
        implicitHeight: 40

        ClippingRectangle {
            anchors.fill: parent
            visible: icon.hasImage
            radius: Config.radiusXS
            color: "transparent"

            Image {
                anchors.fill: parent
                source: icon.image
                fillMode: Image.PreserveAspectCrop
                sourceSize: Qt.size(80, 80)
                asynchronous: true
                cache: false
            }
        }

        IconImage {
            anchors.fill: parent
            visible: !icon.hasImage && icon.appIcon !== ""
            source: visible ? Quickshell.iconPath(icon.appIcon) : ""
        }

        IconText {
            anchors.centerIn: parent
            visible: !icon.hasImage && icon.appIcon === ""
            text: icon.critical ? "priority_high" : "notifications"
            font.pixelSize: Config.iconSizeL
            color: Colors.textOnSurface
        }

        IconImage {
            visible: icon.hasImage && icon.appIcon !== ""
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.rightMargin: -4
            anchors.bottomMargin: -4
            width: 18
            height: 18
            source: visible ? Quickshell.iconPath(icon.appIcon) : ""
        }
    }

    component NotifExtras: Item {
        id: extras

        required property var actions
        required property bool hasReply
        required property string replyPlaceholder
        required property string body

        readonly property bool busy: replyInput.activeFocus || replyInput.text !== ""

        signal dismissRequested
        signal actionInvoked(var action)
        signal replySent(string text)

        implicitHeight: column.implicitHeight + column.anchors.topMargin

        function send() {
            const text = replyInput.text.trim();

            if (text === "")
                return;

            replyInput.text = "";
            replySent(text);
        }

        ColumnLayout {
            id: column
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.topMargin: Config.spacingS
            spacing: Config.spacingXS

            CardRow {
                Layout.fillWidth: true
                visible: extras.hasReply
                margins: 0
                implicitHeight: 32
                spacing: Config.spacingXS
                radius: height / 2
                color: replyInput.activeFocus ? Colors.surfaceContainerHighest : Colors.surfaceContainerHigh

                StyledTextField {
                    id: replyInput
                    Layout.fillWidth: true
                    verticalAlignment: TextInput.AlignVCenter
                    color: Colors.textOnSurface
                    clip: true
                    background: null
                    rightPadding: 0
                    placeholderText: extras.replyPlaceholder !== "" ? extras.replyPlaceholder : "Reply"
                    onAccepted: extras.send()
                    Keys.onEscapePressed: focus = false
                    Component.onCompleted: if (extras.hasReply)
                        forceActiveFocus()
                }
            }

            RowLayout {
                Layout.preferredWidth: parent.width

                WrapperIconButton {
                    text: "close"
                    tapHandler.onTapped: extras.dismissRequested()
                }

                Row {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.fillHeight: true
                    spacing: Config.spacingXS

                    Repeater {
                        model: extras.actions

                        delegate: ActionButton {
                            required property var modelData

                            implicitWidth: textPixelSize * 5
                            Layout.fillHeight: true
                            opacity: enabled ? 1 : 0.4
                            text: modelData.text
                            tapHandler.onTapped: extras.actionInvoked(modelData)
                        }
                    }
                }

                Item {
                    Layout.fillWidth: true
                    visible: extras.actions.length === 0
                }

                WrapperIconButton {
                    text: copyTimer.running ? "check" : "content_copy"

                    tapHandler.onTapped: {
                        Quickshell.clipboardText = extras.body;
                        copyTimer.restart();
                    }

                    Timer {
                        id: copyTimer
                        interval: 2000
                    }
                }
            }
        }
    }

    required property Notification modelData
    required property date now

    property bool active: true
    property bool suppressed: false
    property bool stacked: false
    property int hiddenCount: 0
    property bool forceClose: false
    property bool dismissOnInteract: false
    property bool instantAppear: false
    property bool collapseWhen: false
    property int collapsedLines: 2
    property int maxBodyHeight: 160

    property bool expanded: false
    property bool shown: false
    property bool appeared: false
    property bool selfClosing: false
    property bool removeOnClose: false
    property bool finished: false

    readonly property bool flickInteracting: expanded && (flickHoverHanlder.hovered || bodyFlick.dragging || bodyFlick.flicking)

    property bool bodyFull: false
    property real collapsedBodyHeight: 0

    property real dragX: 0
    property real dragStartX: 0

    signal expandStack
    signal swiped
    signal deactivated
    signal closed(bool remove)

    // ───────────────────────── Derived ─────────────────────────
    readonly property bool closing: selfClosing || forceClose
    readonly property bool open: shown && active && !suppressed && !closing

    readonly property bool critical: modelData.urgency === NotificationUrgency.Critical
    readonly property bool low: modelData.urgency === NotificationUrgency.Low
    readonly property color accent: critical ? Colors.error : Colors.textOnSurfaceVariant
    readonly property bool richBody: /<(b|i|u|a)[\s>]/i.test(modelData.body)

    readonly property bool held: dragHandler.active || tapHandler.pressed
    readonly property bool hovered: hoverHandler.hovered
    readonly property real dismissThreshold: width * 0.4

    readonly property bool hasReply: modelData.hasInlineReply
    readonly property bool replying: extrasLoader.item ? extrasLoader.item.busy : false

    readonly property bool busy: expanded || held || hovered || replying

    readonly property var actionSplit: {
        const visible = [];
        let def = null;

        for (const a of modelData.actions) {
            if (a.identifier === "default")
                def = a;
            else
                visible.push(a);
        }

        return {
            visible: visible,
            def: def
        };
    }
    readonly property var visibleActions: actionSplit.visible
    readonly property var defaultAction: actionSplit.def
    readonly property bool hasActions: visibleActions.length > 0

    readonly property bool longBody: bodyText.truncated || bodyText.lineCount > collapsedLines
    readonly property bool expandable: expanded || longBody || hasActions || hasReply
    readonly property bool clickable: stacked || defaultAction !== null || expandable

    readonly property string age: {
        const t = Notifs.timeOf(modelData);

        if (!t)
            return "now";

        const secs = Math.floor((now - t) / 1000);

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

    property real reveal: open ? 1 : 0

    function hide() {
        selfClosing = true;
    }

    function dismiss() {
        removeOnClose = true;
        selfClosing = true;
    }

    function finishInteraction() {
        if (dismissOnInteract)
            dismiss();
        else
            hide();
    }

    function invokeAction(action) {
        finishInteraction();
        action.invoke();
    }

    function maybeFinish() {
        if (!closing || implicitHeight !== 0 || finished)
            return;

        finished = true;
        closed(removeOnClose);
    }

    function settleBody() {
        if (!expanded)
            bodyFull = false;
    }

    Layout.fillWidth: true
    spacing: Config.spacingS

    visible: implicitHeight > 0
    opacity: reveal
    implicitHeight: (rowContent.implicitHeight + margins * 2) * reveal

    transform: Translate {
        x: root.dragX
    }

    Component.onCompleted: {
        shown = true;
        Qt.callLater(() => root.appeared = true);
        maybeFinish();
    }

    onClosingChanged: maybeFinish()

    onImplicitHeightChanged: {
        maybeFinish();

        if (!active && !closing && shown && implicitHeight === 0)
            deactivated();
    }

    onExpandedChanged: {
        if (expanded)
            bodyFull = true;
        else if (GameMode.enabled)
            bodyFull = false;
    }

    onStackedChanged: if (stacked)
        expanded = false
    onActiveChanged: if (!active)
        expanded = false
    onCollapseWhenChanged: if (collapseWhen)
        expanded = false

    Behavior on reveal {
        enabled: !GameMode.enabled && (root.appeared || !root.instantAppear)

        Anim {
            easing: Config.easingStandard
        }
    }

    Behavior on dragX {
        enabled: !GameMode.enabled
        Anim {}
    }

    StyledRect {
        parent: root.clippingRect.contentItem
        visible: root.critical
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.topMargin: 8
        anchors.bottomMargin: 8
        width: 3
        radius: 2
        color: root.accent
    }

    NotifIcon {
        Layout.alignment: Qt.AlignTop
        image: root.modelData.image
        appIcon: root.modelData.appIcon
        critical: root.critical
    }

    ColumnLayout {
        Layout.alignment: Qt.AlignTop
        Layout.fillWidth: true
        spacing: 0

        RowLayout {
            Layout.fillWidth: true
            spacing: Config.spacingS

            StyledText {
                Layout.fillWidth: true
                text: root.modelData.summary !== "" ? root.modelData.summary : root.modelData.appName
                font.bold: !root.low
                elide: Text.ElideRight
                color: Colors.textOnSurface
            }

            Caption {
                Layout.alignment: Qt.AlignRight | Qt.AlignTop
                opacity: 0.6
                text: root.age
            }

            Caption {
                visible: root.stacked
                Layout.alignment: Qt.AlignRight | Qt.AlignTop
                text: "+" + root.hiddenCount
            }

            Item {
                visible: root.expandable && !root.stacked
                Layout.alignment: Qt.AlignRight | Qt.AlignTop
                implicitWidth: 20
                implicitHeight: 20

                IconText {
                    anchors.centerIn: parent
                    text: "expand_more"
                    font.pixelSize: 18
                    opacity: 0.6
                    color: Colors.textOnSurfaceVariant
                    rotation: root.expanded ? 180 : 0

                    Behavior on rotation {
                        enabled: !GameMode.enabled

                        Anim {
                            easing: Config.easingStandard
                        }
                    }
                }
            }
        }

        Flickable {
            id: bodyFlick
            Layout.fillWidth: true
            Layout.preferredHeight: root.expanded ? Math.min(bodyText.implicitHeight, root.maxBodyHeight) : root.bodyFull ? Math.min(bodyText.implicitHeight, root.collapsedBodyHeight) : bodyText.implicitHeight
            clip: true
            contentWidth: width
            contentHeight: bodyText.implicitHeight
            flickableDirection: Flickable.VerticalFlick
            interactive: root.expanded && contentHeight > height
            boundsBehavior: Flickable.StopAtBounds

            onInteractiveChanged: if (!interactive)
                contentY = 0

            Behavior on Layout.preferredHeight {
                enabled: !GameMode.enabled

                Anim {
                    easing: Config.easingStandard
                    onRunningChanged: if (!running)
                        root.settleBody()
                }
            }

            StyledText {
                id: bodyText
                width: parent.width
                color: Colors.textOnSurfaceVariant
                linkColor: Colors.primary
                text: root.modelData.body
                textFormat: root.richBody ? Text.StyledText : Text.PlainText
                wrapMode: Text.Wrap
                maximumLineCount: root.expanded || root.bodyFull ? 2147483647 : root.collapsedLines
                elide: Text.ElideRight

                onImplicitHeightChanged: if (!root.bodyFull)
                    root.collapsedBodyHeight = implicitHeight

                onLinkActivated: link => {
                    Qt.openUrlExternally(link);
                    root.finishInteraction();
                }
            }

            HoverHandler {
                id: flickHoverHanlder
            }
        }

        Loader {
            id: extrasLoader
            Layout.fillWidth: true
            Layout.preferredHeight: root.expanded && item ? item.implicitHeight : 0
            active: root.expanded || opacity > 0
            visible: active
            clip: true
            opacity: root.expanded ? 1 : 0

            sourceComponent: NotifExtras {
                actions: root.visibleActions
                hasReply: root.hasReply
                replyPlaceholder: root.modelData.inlineReplyPlaceholder
                body: root.modelData.body

                onDismissRequested: root.dismiss()
                onActionInvoked: action => root.invokeAction(action)

                onReplySent: text => {
                    root.finishInteraction();
                    root.modelData.sendInlineReply(text);
                }
            }

            Behavior on Layout.preferredHeight {
                enabled: !GameMode.enabled

                Anim {
                    easing: Config.easingStandard
                    onRunningChanged: if (!running)
                        root.settleBody()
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
        parent: root.rect
        cursorShape: root.held ? Qt.ClosedHandCursor : (root.clickable || bodyText.hoveredLink !== "") ? Qt.PointingHandCursor : Qt.ArrowCursor
    }

    TapHandler {
        id: tapHandler
        parent: root.rect

        onTapped: {
            if (bodyText.hoveredLink !== "")
                return;

            if (root.stacked)
                root.expandStack();
            else if (root.defaultAction !== null)
                root.invokeAction(root.defaultAction);
            else if (root.expandable)
                root.expanded = !root.expanded;
        }
    }

    TapHandler {
        parent: root.rect
        acceptedButtons: Qt.MiddleButton
        onTapped: root.swiped()
    }

    DragHandler {
        id: dragHandler
        parent: root.rect
        enabled: !root.closing
        target: null
        xAxis.enabled: true
        yAxis.enabled: false

        onActiveChanged: {
            if (active) {
                root.dragStartX = root.dragX;
                return;
            }

            if (Math.abs(root.dragX) > root.dismissThreshold) {
                root.dragX = (root.dragX > 0 ? 1 : -1) * root.width;
                root.swiped();
            } else
                root.dragX = 0;
        }

        onTranslationChanged: if (active)
            root.dragX = root.dragStartX + translation.x
    }
}
