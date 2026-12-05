import QtQml
import QtQuick
import QtQuick.Layouts

import Quickshell
import Quickshell.Networking

import qs.config
import qs.components
import qs.services
import qs.modules.bar.components

Item {
    id: root

    signal backRequested

    readonly property WifiDevice wifiDevice: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property bool wifiDeviceAvailable: wifiDevice !== null
    readonly property bool wifiActive: wifiDeviceAvailable && Networking.wifiEnabled

    property WifiNetwork detailNetwork: null

    readonly property var partitioned: {
        const known = [];
        const available = [];
        for (const network of (wifiDevice?.networks.values ?? []))
            (network.known ? known : available).push(network);

        const bySignal = (a, b) => b.signalStrength - a.signalStrength;
        known.sort((a, b) => (b.connected - a.connected) || bySignal(a, b));
        available.sort(bySignal);

        return {
            known,
            available
        };
    }

    readonly property var knownNetworks: partitioned.known
    readonly property var availableNetworks: partitioned.available

    property bool scannerRequested: false
    readonly property bool scanning: wifiDevice?.scannerEnabled ?? false

    readonly property bool noNetworks: !scanning && knownNetworks.length === 0 && availableNetworks.length === 0

    Binding {
        target: root.wifiDevice
        property: "scannerEnabled"
        value: root.scannerRequested && Networking.wifiEnabled && root.visible
        when: root.wifiDeviceAvailable
    }

    readonly property string statusText: {
        if (!wifiDeviceAvailable)
            return "No Wi-Fi device found";
        if (!Networking.wifiHardwareEnabled)
            return "Wi-Fi is blocked by a hardware switch";
        if (!Networking.wifiEnabled)
            return "Wi-Fi is turned off";
        return "";
    }

    onWifiActiveChanged: {
        if (!wifiActive)
            detailNetwork = null;
    }

    implicitHeight: columnContent.implicitHeight

    Connections {
        target: root.detailNetwork ? (root.wifiDevice?.networks ?? null) : null

        function onObjectRemovedPre(removed) {
            if (removed === root.detailNetwork)
                root.detailNetwork = null;
        }
    }

    component NetworkList: ListView {
        id: list

        property var networks: []
        property int visibleRows: 3
        property real rowHeight: 44
        readonly property real maxHeight: visibleRows * rowHeight + Math.max(0, visibleRows - 1) * spacing

        readonly property bool busy: networks.some(n => n.stateChanging)

        signal secretRequested(WifiNetwork network)
        signal infoRequested(WifiNetwork network)

        Layout.fillWidth: true
        implicitHeight: Math.min(contentHeight, maxHeight)
        interactive: contentHeight > maxHeight
        clip: true
        spacing: Config.spacingXS

        model: ScriptModel {
            values: list.networks
        }

        add: Transition {
            enabled: !GameMode.enabled
            NumberAnimation {
                property: "opacity"
                from: 0
                to: 1
                duration: 150
            }
        }
        remove: Transition {
            enabled: !GameMode.enabled
            NumberAnimation {
                property: "opacity"
                to: 0
                duration: 100
            }
        }
        displaced: Transition {
            enabled: !GameMode.enabled
            NumberAnimation {
                property: "y"
                duration: 150
                easing.type: Easing.OutCubic
            }
        }

        delegate: NetworkItem {
            height: list.rowHeight
            busy: list.busy
            onSecretRequested: network => list.secretRequested(network)
            onInfoRequested: network => list.infoRequested(network)
        }
    }

    ColumnLayout {
        id: columnContent
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: Config.spacingM

        PanelHeader {
            title: root.detailNetwork ? (root.detailNetwork.name || "Hidden network") : "Wi-Fi"
            onBackRequested: {
                if (root.detailNetwork)
                    root.detailNetwork = null;
                else
                    root.backRequested();
            }

            ToggleSwitch {
                id: toggleSwitch
                visible: root.wifiDeviceAvailable && !root.detailNetwork
                padding: 0
                checked: Networking.wifiEnabled
                onToggled: Networking.wifiEnabled = toggleSwitch.checked
            }
        }

        StyledText {
            visible: root.statusText !== ""
            text: root.statusText
            font.pixelSize: Config.fontSizeS
            opacity: 0.75
            Layout.alignment: Qt.AlignHCenter
        }

        NetworkDetails {
            Layout.fillWidth: true
            visible: root.wifiActive && root.detailNetwork !== null
            network: root.detailNetwork
            onCloseRequested: root.detailNetwork = null
        }

        ColumnLayout {
            visible: root.wifiActive && root.detailNetwork === null
            spacing: Config.spacingM

            ColumnLayout {
                visible: root.knownNetworks.length > 0
                spacing: Config.spacingXS

                StyledText {
                    text: "Known networks"
                    opacity: 0.75
                    color: Colors.textOnSurface
                    font.bold: true
                    leftPadding: Config.spacingS
                }

                NetworkList {
                    networks: root.knownNetworks
                    visibleRows: 3
                    onSecretRequested: network => pskDialog.open(network)
                    onInfoRequested: network => root.detailNetwork = network
                }
            }

            ColumnLayout {
                spacing: Config.spacingXS

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Config.spacingXS

                    StyledText {
                        text: root.scanning ? "Scanning" : "Scan available networks"
                        opacity: 0.75
                        color: Colors.textOnSurface
                        font.bold: true
                        leftPadding: Config.spacingS
                    }

                    Spinner {
                        visible: root.scanning
                        Layout.alignment: Qt.AlignVCenter
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    IconButton {
                        implicitWidth: 24
                        implicitHeight: 24
                        text: root.scanning ? "sensors_off" : "sensors"
                        textPixelSize: Config.iconSizeS
                        tapHandler.onTapped: root.scannerRequested = !root.scannerRequested
                    }
                }

                NetworkList {
                    visible: root.scannerRequested || root.availableNetworks.length > 0
                    networks: root.availableNetworks
                    visibleRows: 5
                    onSecretRequested: network => pskDialog.open(network)
                    onInfoRequested: network => root.detailNetwork = network
                }
            }

            StyledText {
                visible: root.scannerRequested && root.availableNetworks.length === 0
                text: "No networks found yet…"
                font.pixelSize: Config.fontSizeS
                opacity: 0.5
                Layout.alignment: Qt.AlignHCenter
            }

            StyledText {
                visible: root.noNetworks
                text: "No networks found. Scan to look for nearby Wi‑Fi networks."
                font.pixelSize: Config.fontSizeS
                opacity: 0.5
                Layout.alignment: Qt.AlignHCenter
            }
        }
    }

    PskDialog {
        id: pskDialog
        anchors.fill: parent
        z: 1000
        wifiDevice: root.wifiDevice
    }
}
