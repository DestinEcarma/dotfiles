import QtQuick

import Quickshell.Bluetooth

import qs.components

Capsule {
    readonly property int connectedDeviceCount: Bluetooth.devices.values.filter(device => device.connected).length
    readonly property bool bluetoothAvailable: Bluetooth.defaultAdapter !== null

    icon: {
        if (!bluetoothAvailable)
            return "bluetooth_disabled";
        if (connectedDeviceCount > 0)
            return "bluetooth_connected";
        return "bluetooth";
    }

    label: "Bluetooth"
    caption: connectedDeviceCount === 0 ? "" : `${connectedDeviceCount} ${connectedDeviceCount === 1 ? "device" : "devices"}`
    iconToggled: Bluetooth.defaultAdapter?.enabled ?? false
    iconInteractive: bluetoothAvailable

    onIconActivated: {
        const adapter = Bluetooth.defaultAdapter;
        if (adapter)
            adapter.enabled = !adapter.enabled;
    }
}
