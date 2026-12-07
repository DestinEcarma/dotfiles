import QtQuick
import QtQuick.Layouts

import Quickshell
import Quickshell.Widgets

import qs.config
import qs.components
import qs.services
import qs.modules.bar.island
import qs.modules.bar.components

StyledRect {
    id: root

    property var activeKeys: []
    property bool growingW: false
    property bool growingH: false

    readonly property bool open: activeKeys.length > 0
    readonly property bool pairingActive: BluetoothAgent.request !== null
    readonly property bool hasPopups: Notifs.popups.length > 0

    readonly property IslandSlot base: {
        let best = null;

        for (const key of activeKeys) {
            const s = slotFor(key);

            if (s && !s.modal && (!best || s.priority > best.priority))
                best = s;
        }

        return best;
    }

    readonly property IslandSlot modalSlot: slots.find(s => s.modal && has(s.key)) ?? null

    readonly property var slots: [notifSlot, ccSlot, osdSlot, pairingSlot, launcherSlot]

    readonly property real maxContentWidth: maxOf(item => item.implicitWidth)
    readonly property real maxContentHeight: maxOf(item => item.implicitHeight)

    readonly property real targetWidth: open ? expandedContent.implicitWidth : idleContent.implicitWidth
    readonly property real targetHeight: open ? expandedContent.implicitHeight : idleContent.implicitHeight

    width: implicitWidth
    height: implicitHeight
    radius: open ? Config.radiusL : idleContent.implicitHeight / 2

    function syncNotifications() {
        if (hasPopups)
            request("notification");
        else
            release("notification");
    }

    function slotFor(key) {
        return slots.find(s => s.key === key) ?? null;
    }

    function has(key) {
        return activeKeys.includes(key);
    }

    function request(key) {
        const slot = slotFor(key);

        if (!slot || has(key))
            return;

        let next = activeKeys;

        if (slot.modal)
            next = next.filter(k => slotFor(k).allowsModal);
        else {
            if (modalSlot && !slot.allowsModal)
                return;
            if (slot.temporary && base && base.priority > slot.priority)
                return;

            next = next.filter(k => {
                const o = slotFor(k);

                if (o.modal)
                    return true;
                if (slot.temporary)
                    return !o.temporary;

                return false;
            });
        }

        activeKeys = next.concat([key]);
    }

    function release(key) {
        if (has(key))
            activeKeys = activeKeys.filter(k => k !== key);
    }
    function maxOf(getter) {
        let max = 0;

        for (const key of activeKeys) {
            const item = slotFor(key)?.item;

            if (item)
                max = Math.max(max, getter(item));
        }

        return max;
    }

    onTargetWidthChanged: {
        if (open && maxContentWidth === 0)
            return;

        if (!GameMode.enabled)
            growingW = targetWidth > implicitWidth;

        implicitWidth = targetWidth;
    }

    onTargetHeightChanged: {
        if (open && maxContentHeight === 0)
            return;

        if (!GameMode.enabled)
            growingH = targetHeight > implicitHeight;

        implicitHeight = targetHeight;
    }

    onHasPopupsChanged: syncNotifications()

    onActiveKeysChanged: {
        if (hasPopups && !has("notification"))
            Qt.callLater(syncNotifications);
    }

    onPairingActiveChanged: pairingActive ? request("pairing") : release("pairing")

    Component.onCompleted: {
        implicitWidth = targetWidth;
        implicitHeight = targetHeight;

        if (pairingActive)
            request("pairing");

        syncNotifications();
    }

    IslandSlot {
        id: notifSlot
        key: "notification"
        priority: 30
        temporary: true
        allowsModal: false

        content: Component {
            NotificationPopups {}
        }
    }

    IslandSlot {
        id: ccSlot
        key: "controlCenter"
        priority: 50
        hoverKeepsOpen: true

        content: Component {
            ControlCenterContent {}
        }
    }

    IslandSlot {
        id: osdSlot
        key: "osd"
        priority: 10
        temporary: true
        allowsModal: false

        content: Component {
            OsdContent {}
        }
    }

    IslandSlot {
        id: pairingSlot
        key: "pairing"
        modal: true

        content: Component {
            PairingDialog {
                backdrop: root.base !== null
                z: 1000
            }
        }
    }

    IslandSlot {
        id: launcherSlot
        key: "launcher"
        priority: 60
        allowsModal: true

        content: Component {
            LauncherContent {}
        }
    }

    Connections {
        target: Launcher

        function onOpened() {
            root.request("launcher");
        }

        function onClosed() {
            root.release("launcher");
        }
    }

    IdleContent {
        id: idleContent
        anchors.horizontalCenter: parent.horizontalCenter
    }

    ClippingRectangle {
        id: expandedContent
        anchors.fill: parent
        anchors.topMargin: Config.barHeight
        anchors.margins: Config.spacingM
        implicitWidth: root.maxContentWidth + Config.spacingM * 2
        implicitHeight: root.maxContentHeight + Config.barHeight + Config.spacingM
        visible: root.height > Config.barHeight
        radius: Config.radiusM
        color: "transparent"

        Item {
            anchors.top: parent.top
            anchors.horizontalCenter: parent.horizontalCenter
            implicitWidth: root.maxContentWidth
            implicitHeight: root.maxContentHeight

            Repeater {
                model: root.slots

                delegate: Loader {
                    required property IslandSlot modelData

                    anchors.horizontalCenter: parent.horizontalCenter
                    z: modelData.modal ? 1000 : 0
                    active: root.has(modelData.key) || modelData.warm || opacity > 0
                    sourceComponent: modelData.content
                    opacity: root.has(modelData.key) ? 1 : 0
                    visible: opacity > 0
                    Component.onCompleted: modelData.item = this

                    Behavior on opacity {
                        enabled: !GameMode.enabled
                        Anim {}
                    }
                }
            }
        }
    }

    Shadow {
        anchors.fill: parent
        radius: parent.radius
    }

    HoverHandler {
        id: hoverHandler

        onHoveredChanged: if (hovered)
            ccSlot.warm = true
    }

    TapHandler {
        property bool wasOpen: false
        property bool wasTemporary: false

        onPressedChanged: if (pressed) {
            wasOpen = root.open;
            wasTemporary = !!root.base?.temporary;
        }

        onTapped: if (!wasOpen || !wasTemporary)
            root.request("controlCenter")
    }

    Timer {
        interval: Config.closeDelay
        running: !!root.base?.hoverKeepsOpen && !hoverHandler.hovered

        onTriggered: if (root.base)
            root.release(root.base.key)
    }

    Connections {
        target: Osd

        function onActivated() {
            if (Osd.active && !root.open)
                root.request("osd");
        }

        function onActiveChanged() {
            if (!Osd.active)
                root.release("osd");
        }
    }

    Behavior on width {
        enabled: !GameMode.enabled

        Anim {
            easing: root.growingW ? Config.easingEmphasized : Config.easingStandard

            onRunningChanged: if (!running)
                root.growingW = false
        }
    }

    Behavior on height {
        enabled: !GameMode.enabled

        Anim {
            easing: root.growingH && !root.has("notification") ? Config.easingEmphasized : Config.easingStandard

            onRunningChanged: if (!running)
                root.growingH = false
        }
    }

    Behavior on radius {
        enabled: !GameMode.enabled
        Anim {}
    }
}
