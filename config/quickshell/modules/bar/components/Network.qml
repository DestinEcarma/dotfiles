import QtQuick

import Quickshell.Networking

import qs.components

Capsule {
    id: root

    readonly property var devices: Networking.devices.values

    readonly property NetworkDevice connectedDevice: {
        const wired = devices.find(device => device.type === DeviceType.Wired && device.networks.values.some(network => network.connected));
        return wired ?? devices.find(device => device.type === DeviceType.Wifi && device.networks.values.some(network => network.connected)) ?? null;
    }

    readonly property Network connectedNetwork: connectedDevice?.networks.values.find(network => network.connected) ?? null

    readonly property bool connected: connectedNetwork !== null
    readonly property bool isWifi: connectedDevice?.type === DeviceType.Wifi
    readonly property bool isWired: connectedDevice?.type === DeviceType.Wired

    icon: isWired ? "cable" : "wifi"
    label: isWired ? "Ethernet" : "Wi-Fi"
    caption: isWifi ? (connectedNetwork?.name ?? "") : ""
    iconToggled: isWired || Networking.wifiEnabled
    iconInteractive: isWifi
    onIconActivated: Networking.wifiEnabled = !Networking.wifiEnabled
}
