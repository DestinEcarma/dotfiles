pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Networking

Singleton {
    id: root

    property WifiNetwork network: null

    readonly property WifiDevice wifiDevice: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null

    function open(n: WifiNetwork) {
        network = n;
    }

    function close() {
        network = null;
    }
}
