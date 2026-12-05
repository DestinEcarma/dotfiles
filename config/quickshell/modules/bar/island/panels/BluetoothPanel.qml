import QtQuick
import QtQuick.Layouts

import Quickshell
import Quickshell.Bluetooth

import qs.config
import qs.components
import qs.modules.bar.components

Item {
    id: root

    signal backRequested

    readonly property BluetoothAdapter adapter: Bluetooth.defaultAdapter
    readonly property bool bluetoothAvailable: adapter !== null
    readonly property bool adapterEnabled: adapter?.enabled ?? false
    readonly property bool discovering: adapter?.discovering ?? false
    readonly property bool discoverable: adapter?.discoverable ?? false

    readonly property bool noDevices: !discovering && connectedDevices.length === 0 && pairedDevices.length === 0 && scannedDevices.length === 0

    property int discoverableDuration: 180
    property int discoverableRemaining: 0

    readonly property string statusText: {
        if (!bluetoothAvailable)
            return "No Bluetooth adapter found";
        if (!adapterEnabled)
            return "Bluetooth is turned off";
        return "";
    }

    function byName(a, b) {
        return (a.name || a.address).localeCompare(b.name || b.address, undefined, {
            sensitivity: "base"
        });
    }

    readonly property var partitioned: {
        const connected = [];
        const paired = [];
        const scanned = [];

        for (const device of (Bluetooth.devices?.values ?? [])) {
            if (device.connected)
                connected.push(device);
            else if (device.paired)
                paired.push(device);
            else if (device.name && device.name !== device.address)
                scanned.push(device);
        }

        connected.sort(byName);
        paired.sort(byName);
        scanned.sort(byName);

        return {
            connected,
            paired,
            scanned
        };
    }
    readonly property var connectedDevices: partitioned.connected
    readonly property var pairedDevices: partitioned.paired
    readonly property var scannedDevices: partitioned.scanned

    property BluetoothDevice detailDevice: null
    readonly property string detailTitle: detailDevice ? (detailDevice.name || detailDevice.address || "Device") : "Bluetooth"

    property BluetoothDevice followUpDevice: null

    implicitHeight: columnContent.implicitHeight

    onDiscoverableChanged: {
        if (!discoverable)
            discoverableRemaining = 0;
    }

    onAdapterEnabledChanged: {
        if (!adapterEnabled)
            detailDevice = null;
    }

    function stopDiscovery() {
        if (adapter && adapter.discovering)
            adapter.discovering = false;
    }

    function toggleDiscovery() {
        if (adapter)
            adapter.discovering = !adapter.discovering;
    }

    function setDiscoverable(on) {
        if (!adapter)
            return;

        if (on)
            adapter.discoverableTimeout = discoverableDuration;

        adapter.discoverable = on;
        discoverableRemaining = on ? discoverableDuration : 0;
    }

    function formatRemaining(seconds) {
        return `${Math.floor(seconds / 60)}:${String(seconds % 60).padStart(2, "0")}`;
    }

    onVisibleChanged: {
        if (!visible) {
            stopDiscovery();
            detailDevice = null;
        }
    }

    Component.onDestruction: stopDiscovery()

    Timer {
        interval: 1000
        repeat: true
        running: root.discoverable && root.discoverableRemaining > 0
        onTriggered: root.discoverableRemaining--
    }

    Connections {
        target: root.followUpDevice

        function onPairedChanged() {
            const device = root.followUpDevice;
            if (!device?.paired)
                return;

            followUpTimer.stop();
            root.followUpDevice = null;
            device.trusted = true;
            device.connect();
        }

        function onPairingChanged() {
            if (root.followUpDevice && !root.followUpDevice.pairing)
                followUpTimer.restart();
        }
    }

    Timer {
        id: followUpTimer
        interval: 2000
        onTriggered: {
            if (!root.followUpDevice?.paired)
                root.followUpDevice = null;
        }
    }

    Connections {
        target: Bluetooth.devices

        function onObjectRemovedPre(removed) {
            if (removed === root.detailDevice)
                root.detailDevice = null;
        }
    }

    component DeviceList: ListView {
        id: list

        property var devices: []
        property real maxHeight: 131

        signal pairStarted(BluetoothDevice device)
        signal detailsRequested(BluetoothDevice device)

        Layout.fillWidth: true
        implicitHeight: Math.min(contentHeight, maxHeight)
        interactive: contentHeight > maxHeight
        clip: true
        spacing: Config.spacingXS

        model: ScriptModel {
            values: list.devices
        }

        delegate: BluetoothItem {
            onPairStarted: device => list.pairStarted(device)
            onDetailsRequested: device => list.detailsRequested(device)
        }
    }

    component DeviceSection: ColumnLayout {
        id: section

        property string title
        property var devices: []

        signal pairStarted(BluetoothDevice device)
        signal detailsRequested(BluetoothDevice device)

        Layout.fillWidth: true
        visible: devices.length > 0
        spacing: Config.spacingXS

        StyledText {
            text: section.title
            opacity: 0.75
            color: Colors.textOnSurface
            font.bold: true
            leftPadding: Config.spacingS
        }

        DeviceList {
            devices: section.devices
            onPairStarted: device => section.pairStarted(device)
            onDetailsRequested: device => section.detailsRequested(device)
        }
    }

    ColumnLayout {
        id: columnContent
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: Config.spacingM

        PanelHeader {
            title: root.detailTitle
            onBackRequested: {
                if (root.detailDevice) {
                    root.detailDevice = null;
                    return;
                }

                root.stopDiscovery();
                root.backRequested();
            }

            ToggleSwitch {
                id: toggleSwitch
                visible: root.bluetoothAvailable && root.detailDevice === null
                padding: 0
                checked: root.adapterEnabled
                onToggled: {
                    if (root.adapter)
                        root.adapter.enabled = toggleSwitch.checked;
                }
            }
        }

        StyledText {
            visible: root.statusText !== ""
            text: root.statusText
            font.pixelSize: Config.fontSizeS
            opacity: 0.75
            Layout.alignment: Qt.AlignHCenter
        }

        ColumnLayout {
            Layout.fillWidth: true
            visible: root.adapterEnabled && root.detailDevice === null
            spacing: Config.spacingM

            DeviceSection {
                title: "Connected devices"
                devices: root.connectedDevices
                onDetailsRequested: device => root.detailDevice = device
            }

            DeviceSection {
                title: "Paired devices"
                devices: root.pairedDevices
                onDetailsRequested: device => root.detailDevice = device
            }

            ColumnLayout {
                spacing: Config.spacingXS

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Config.spacingXS

                    StyledText {
                        text: root.discovering ? "Scanning" : "Scan for devices"
                        opacity: 0.75
                        color: Colors.textOnSurface
                        font.bold: true
                        leftPadding: Config.spacingS
                    }

                    Spinner {
                        visible: root.discovering
                        Layout.alignment: Qt.AlignVCenter
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    IconButton {
                        implicitWidth: 24
                        implicitHeight: 24
                        text: root.discovering ? "sensors_off" : "sensors"
                        textPixelSize: Config.iconSizeS
                        tapHandler.onTapped: root.toggleDiscovery()
                    }
                }

                DeviceList {
                    visible: root.discovering || root.scannedDevices.length > 0
                    devices: root.scannedDevices
                    onPairStarted: device => root.followUpDevice = device
                }
            }

            StyledText {
                visible: root.discovering && root.scannedDevices.length === 0
                text: "No devices found yet…"
                font.pixelSize: Config.fontSizeS
                opacity: 0.5
                Layout.alignment: Qt.AlignHCenter
            }

            StyledText {
                visible: root.noDevices
                text: "No devices yet. Scan to look for nearby ones."
                font.pixelSize: Config.fontSizeS
                opacity: 0.5
                Layout.alignment: Qt.AlignHCenter
            }

            CardColumn {
                OptionRow {
                    title: "Discoverable"
                    checked: root.discoverable
                    subtitle: {
                        if (!root.discoverable)
                            return "Let nearby devices find this computer";

                        const name = `Visible as "${root.adapter?.name ?? ""}"`;
                        return root.discoverableRemaining > 0 ? `${name} · ${root.formatRemaining(root.discoverableRemaining)}` : name;
                    }
                    onToggled: value => root.setDiscoverable(value)
                }
            }
        }

        DeviceDetails {
            Layout.fillWidth: true
            visible: root.detailDevice !== null
            device: root.detailDevice
            onCloseRequested: root.detailDevice = null
        }
    }
}
