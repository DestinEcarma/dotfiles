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
    readonly property bool pskActive: WifiPrompt.network !== null
    readonly property bool polkitActive: PolkitAgent.active
    readonly property bool pinenetryActive: Pinentry.active
    readonly property bool hasPopups: Notifs.popups.length > 0
    readonly property bool exclusive: has("launcher") || has("pinentry") || has("polkit") || has("pairing") || has("psk")

    readonly property list<IslandSlot> allSlots: [calendarSlot, pinentrySlot, polkitSlot, notifSlot, ccSlot, osdSlot, launcherSlot, pairingSlot, pskSlot]
    readonly property list<IslandSlot> slots: allSlots.filter(s => !s.modal)
    readonly property list<IslandSlot> modalSlots: allSlots.filter(s => s.modal)

    readonly property IslandSlot modalSlot: modalSlots.find(s => has(s.key)) ?? null
    readonly property IslandSlot base: {
        let best = null;

        for (const key of activeKeys) {
            const s = slotFor(key);

            if (s && !s.modal && (!best || s.priority > best.priority))
                best = s;
        }

        return best;
    }

    readonly property real maxContentWidth: maxOf(item => item.implicitWidth)
    readonly property real maxContentHeight: maxOf(item => item.implicitHeight)
    readonly property real targetWidth: open ? expandedContent.implicitWidth : idleContent.implicitWidth
    readonly property real targetHeight: open ? expandedContent.implicitHeight : idleContent.implicitHeight

    function slotFor(key) {
        return allSlots.find(s => s.key === key) ?? null;
    }

    function has(key) {
        return activeKeys.includes(key);
    }

    function canRequest(slot) {
        if (slot.modal)
            return true;
        if (modalSlot && !slot.allowsModal)
            return false;
        if (slot.temporary && base && base.priority > slot.priority)
            return false;
        return true;
    }

    function survives(slot, other) {
        if (slot.modal)
            return other.allowsModal;
        if (other.modal)
            return true;
        return slot.temporary && !other.temporary;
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

    function request(key) {
        const slot = slotFor(key);
        if (!slot || has(key) || !canRequest(slot))
            return;

        activeKeys = activeKeys.filter(k => survives(slot, slotFor(k))).concat([key]);
    }

    function release(key) {
        if (has(key))
            activeKeys = activeKeys.filter(k => k !== key);
    }

    function setActive(key, on) {
        if (on)
            request(key);
        else
            release(key);
    }

    function syncNotifications() {
        if (hasPopups)
            request("notification");
        else
            release("notification");
    }

    function restoreFocus() {
        if (modalSlot) {
            modalSlot.item?.item?.focusInput();
        } else if (has("launcher")) {
            launcherSlot.item?.item?.focusInput();
        }
    }

    width: implicitWidth
    height: implicitHeight
    radius: open || hoverHandler.hovered ? Config.radiusL : idleContent.implicitHeight / 2

    Component.onCompleted: {
        implicitWidth = targetWidth;
        implicitHeight = targetHeight;

        setActive("pairing", pairingActive);
        setActive("psk", pskActive);
        setActive("notification", hasPopups);
        setActive("polkit", polkitActive);
        setActive("pinentry", pinenetryActive);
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

    onActiveKeysChanged: {
        IslandState.controlCenterOpen = has("controlCenter");

        if (hasPopups && !has("notification"))
            Qt.callLater(syncNotifications);

        if (exclusive)
            Qt.callLater(restoreFocus);
    }

    onHasPopupsChanged: setActive("notification", hasPopups)
    onPairingActiveChanged: setActive("pairing", pairingActive)
    onPskActiveChanged: setActive("psk", pskActive)
    onPolkitActiveChanged: setActive("polkit", polkitActive)
    onPinenetryActiveChanged: setActive("pinentry", pinenetryActive)

    IslandSlot {
        id: calendarSlot
        key: "calendar"
        priority: 0
        temporary: true
        allowsModal: false

        content: Component {
            Calendar {}
        }
    }

    IslandSlot {
        id: notifSlot
        key: "notification"
        priority: 30
        temporary: true
        allowsModal: false

        content: Component {
            NotifPopups {}
        }
    }

    IslandSlot {
        id: ccSlot
        key: "controlCenter"
        priority: 50
        hoverKeepsOpen: true

        content: Component {
            ControlCenterContent {
                Timer {
                    running: !root.has("controlCenter") && ccSlot.warm && !hoverHandler.hovered
                    interval: 300000
                    onTriggered: ccSlot.warm = false
                }
            }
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
        id: launcherSlot
        key: "launcher"
        priority: 60

        content: Component {
            LauncherContent {}
        }
    }

    IslandSlot {
        id: pairingSlot
        key: "pairing"
        modal: true

        content: Component {
            PairingDialog {
                z: 1000
            }
        }
    }

    IslandSlot {
        id: pskSlot
        key: "psk"
        modal: true

        content: Component {
            PskDialog {
                z: 1000
            }
        }
    }

    IslandSlot {
        id: polkitSlot
        key: "polkit"
        modal: true

        content: Component {
            PolkitDialog {
                z: 1000
            }
        }
    }

    IslandSlot {
        id: pinentrySlot
        key: "pinentry"
        modal: true

        content: Component {
            PinentryDialog {
                z: 1000
            }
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

                delegate: SlotLoader {
                    required property IslandSlot modelData

                    slot: modelData
                    shown: root.has(modelData.key)
                    enabled: root.modalSlot === null
                }
            }
        }
    }

    Item {
        anchors.fill: parent
        visible: opacity > 0
        opacity: root.modalSlot !== null ? 1 : 0
        enabled: root.modalSlot !== null

        Behavior on opacity {
            enabled: !GameMode.enabled
            Anim {}
        }

        StyledRect {
            anchors.fill: parent
            radius: root.radius
            opacity: 0.5
        }

        ClippingRectangle {
            anchors.fill: parent
            anchors.margins: Config.spacingM
            anchors.topMargin: Config.barHeight
            radius: Config.radiusM
            color: "transparent"

            Repeater {
                model: root.modalSlots

                delegate: SlotLoader {
                    required property IslandSlot modelData

                    slot: modelData
                    shown: root.has(modelData.key)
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

        onHoveredChanged: if (hovered) {
            ccSlot.warm = true;

            if (!root.open)
                root.request("calendar");
        } else {
            root.release("calendar");
            root.release("controlCenter");
        }
    }

    TapHandler {
        onTapped: if (!root.open || root.has("calendar")) {
            root.release("calendar");
            root.request("controlCenter");
        }
    }

    Timer {
        interval: Config.closeDelay
        running: !!root.base?.hoverKeepsOpen && !hoverHandler.hovered

        onTriggered: if (!root.open)
            root.release(root.base.key)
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
