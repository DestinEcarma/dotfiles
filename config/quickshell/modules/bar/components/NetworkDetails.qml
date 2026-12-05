import QtQuick
import QtQuick.Layouts

import Quickshell.Networking

import qs.config
import qs.components

Item {
    id: root

    property WifiNetwork network: null

    signal closeRequested

    implicitHeight: content.implicitHeight

    readonly property string stateText: {
        switch (network?.state) {
        case ConnectionState.Connecting:
            return "Connecting…";
        case ConnectionState.Connected:
            return "Connected";
        case ConnectionState.Disconnecting:
            return "Disconnecting…";
        }
        return network?.known ? "Saved" : "Not connected";
    }

    readonly property string securityText: {
        switch (network?.security) {
        case WifiSecurityType.Open:
            return "Open";
        case WifiSecurityType.WpaPsk:
            return "WPA Personal";
        case WifiSecurityType.Wpa2Psk:
            return "WPA2 Personal";
        case WifiSecurityType.Sae:
            return "WPA3 Personal";
        case WifiSecurityType.WpaEap:
        case WifiSecurityType.Wpa2Eap:
        case WifiSecurityType.Wpa3SuiteB192:
            return "Enterprise";
        }
        return "Unknown";
    }

    component InfoRow: RowLayout {
        property string label
        property string value

        Layout.fillWidth: true

        StyledText {
            text: parent.label
            color: Colors.textOnSurface
            Layout.fillWidth: true
        }

        StyledText {
            text: parent.value
            opacity: 0.75
            color: Colors.textOnSurface
        }
    }

    ColumnLayout {
        id: content
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: Config.spacingM

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Config.spacingXS

            StyledText {
                text: "Details"
                opacity: 0.75
                color: Colors.textOnSurface
                font.bold: true
                leftPadding: Config.spacingS
            }

            CardColumn {
                InfoRow {
                    id: info
                    label: "Status"
                    value: root.stateText
                }

                Separator {}

                InfoRow {
                    label: "Security"
                    value: root.securityText
                }

                Separator {}

                InfoRow {
                    label: "Signal"
                    value: Math.round((root.network?.signalStrength ?? 0) * 100) + "%"
                }

                Separator {}

                InfoRow {
                    label: "Saved"
                    value: root.network?.known ? "Yes" : "No"
                }
            }
        }

        RowLayout {
            spacing: Config.spacingM

            ActionButton {
                visible: root.network?.connected ?? false
                enabled: !(root.network?.stateChanging ?? false)
                Layout.fillWidth: true
                text: "Disconnect"
                primary: true
                tapHandler.onTapped: {
                    root.network.disconnect();
                    root.closeRequested();
                }
            }

            ActionButton {
                visible: root.network?.known ?? false
                enabled: !(root.network?.stateChanging ?? false)
                Layout.fillWidth: true
                text: "Forget network"
                destructive: true
                tapHandler.onTapped: {
                    root.network.forget();
                    root.closeRequested();
                }
            }
        }
    }
}
