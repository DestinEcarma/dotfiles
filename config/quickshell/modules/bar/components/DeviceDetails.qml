import QtQuick
import QtQuick.Layouts

import Quickshell.Bluetooth

import qs.config
import qs.components
import qs.utils

ColumnLayout {
    id: root

    property BluetoothDevice device: null
    property bool confirmingForget: false

    readonly property bool isInput: BluetoothIcons.isInputDevice(device?.icon)
    readonly property bool nameChanged: nameField.text.trim() !== (device?.name ?? "")

    signal closeRequested

    spacing: Config.spacingM

    onDeviceChanged: {
        nameField.text = device?.name ?? "";
        confirmingForget = false;
        confirmTimer.stop();
    }

    function saveName() {
        if (!device || !nameChanged)
            return;

        device.name = nameField.text.trim();
        nameField.focus = false;
    }

    function forget() {
        if (!device)
            return;

        if (!confirmingForget) {
            confirmingForget = true;
            confirmTimer.restart();
            return;
        }

        confirmTimer.stop();
        confirmingForget = false;
        device.forget();
        closeRequested();
    }

    Timer {
        id: confirmTimer
        interval: 3000
        onTriggered: root.confirmingForget = false
    }

    Connections {
        target: root.device

        function onPairedChanged() {
            if (root.device && !root.device.paired)
                root.closeRequested();
        }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: Config.spacingS

        StyledTextField {
            id: nameField
            Layout.fillWidth: true
            placeholderText: root.device?.deviceName ?? "Name"
            color: Colors.textOnSurface

            background: Rectangle {
                color: Colors.surfaceContainerHigh
                radius: Config.radiusM
            }

            onAccepted: root.saveName()
        }

        IconButton {
            text: "check"
            implicitWidth: 30
            implicitHeight: 30
            nudgeY: 1
            enabled: root.nameChanged
            color: enabled ? (hovered ? Colors.secondaryContainer : Colors.secondary) : Colors.surfaceContainerLowest

            textColor: {
                if (!enabled)
                    return Colors.textOnSurfaceVariant;
                return hovered ? Colors.textOnSecondaryContainer : Colors.textOnSecondary;
            }

            tapHandler.onTapped: root.saveName()
        }
    }

    CardColumn {
        OptionRow {
            title: "Trusted"
            subtitle: "Let this device reconnect on its own"
            checked: root.device?.trusted ?? false
            onToggled: value => {
                if (root.device)
                    root.device.trusted = value;
            }
        }

        Separator {}

        OptionRow {
            visible: root.isInput
            title: "Wake from sleep"
            subtitle: "Let this device wake the computer"
            checked: root.device?.wakeAllowed ?? false
            onToggled: value => {
                if (root.device)
                    root.device.wakeAllowed = value;
            }
        }

        Separator {
            visible: root.isInput
        }

        OptionRow {
            title: "Blocked"
            subtitle: "Reject all connection attempts"
            checked: root.device?.blocked ?? false
            onToggled: value => {
                if (root.device)
                    root.device.blocked = value;
            }
        }
    }

    RowLayout {
        spacing: Config.spacingM

        ActionButton {
            visible: root.device?.connected ?? false
            Layout.fillWidth: true
            primary: true
            text: "Disconnect"
            tapHandler.onTapped: root.device?.disconnect()
        }

        ActionButton {
            Layout.fillWidth: true
            destructive: true
            text: root.confirmingForget ? "Tap again to forget" : "Forget device"
            tapHandler.onTapped: root.forget()
        }
    }
}
