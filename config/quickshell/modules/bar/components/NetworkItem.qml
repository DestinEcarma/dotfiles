import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import Quickshell.Networking

import qs.config
import qs.components
import qs.services

ItemDelegate {
    id: root

    required property WifiNetwork modelData

    property bool busy: false

    signal secretRequested(WifiNetwork network)
    signal infoRequested(WifiNetwork network)

    readonly property real strength: modelData?.signalStrength ?? 0
    readonly property int security: modelData?.security ?? WifiSecurityType.Unknown

    readonly property bool needsSecret: security === WifiSecurityType.WpaPsk || security === WifiSecurityType.Wpa2Psk || security === WifiSecurityType.Sae
    readonly property bool isEnterprise: security === WifiSecurityType.WpaEap || security === WifiSecurityType.Wpa2Eap || security === WifiSecurityType.Wpa3SuiteB192
    readonly property bool isOpen: security === WifiSecurityType.Open
    readonly property bool unsupported: isEnterprise && !(modelData?.known ?? false)

    readonly property string securityLabel: {
        if (isOpen)
            return "Open";
        if (isEnterprise)
            return "Enterprise";
        if (security === WifiSecurityType.Sae)
            return "WPA3";
        if (security === WifiSecurityType.Wpa2Psk)
            return "WPA2";
        if (security === WifiSecurityType.WpaPsk)
            return "WPA";
        return "Secured";
    }

    readonly property string subtitle: {
        if (!modelData)
            return "";

        switch (modelData.state) {
        case ConnectionState.Connecting:
            return "Connecting…";
        case ConnectionState.Disconnecting:
            return "Disconnecting…";
        case ConnectionState.Connected:
            return "Connected";
        }

        if (unsupported)
            return "Enterprise (not supported)";
        if (modelData.known)
            return "Saved";
        return securityLabel;
    }

    readonly property string signalIcon: {
        if (!modelData)
            return "wifi_off";
        if (strength >= 0.66)
            return "wifi";
        if (strength >= 0.33)
            return "wifi_2_bar";
        return "wifi_1_bar";
    }

    property bool connectPending: false

    width: ListView.view.width
    leftPadding: Config.spacingS
    rightPadding: Config.spacingS
    hoverEnabled: true
    enabled: !unsupported && (!busy || (modelData?.stateChanging ?? false))
    opacity: enabled ? 1 : 0.5

    onClicked: {
        if (!modelData || modelData.stateChanging)
            return;

        if (modelData.connected) {
            infoRequested(modelData);
            return;
        }

        if (!modelData.known && needsSecret) {
            secretRequested(modelData);
            return;
        }

        connectPending = true;
        modelData.connect();
    }

    Connections {
        target: root.connectPending ? root.modelData : null

        function onConnectedChanged() {
            root.connectPending = false;
        }

        function onStateChangingChanged() {
            if (!root.modelData.stateChanging)
                root.connectPending = false;
        }

        function onConnectionFailed(reason) {
            root.connectPending = false;
            if (reason === ConnectionFailReason.NoSecrets)
                root.secretRequested(root.modelData);
        }
    }

    contentItem: RowLayout {
        spacing: Config.spacingM

        Item {
            implicitWidth: signalIcon.implicitWidth
            implicitHeight: signalIcon.implicitHeight

            IconText {
                anchors.centerIn: parent
                visible: root.modelData && root.strength < 0.66
                text: "wifi"
                color: Colors.textOnSurfaceVariant
                opacity: 0.25
            }

            IconText {
                id: signalIcon
                anchors.centerIn: parent
                text: root.signalIcon
                color: root.modelData?.connected ? Colors.primary : Colors.textOnSurfaceVariant
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0

            StyledText {
                Layout.fillWidth: true
                text: root.modelData?.name || "Hidden network"
                elide: Text.ElideRight
                color: Colors.textOnSurface
            }

            StyledText {
                Layout.fillWidth: true
                text: root.subtitle
                elide: Text.ElideRight
                font.pixelSize: Config.fontSizeXS
                color: root.modelData?.connected ? Colors.primary : Colors.textOnSurfaceVariant
                opacity: 0.8
            }
        }

        Row {
            spacing: Config.spacingXS

            Spinner {
                visible: root.modelData?.stateChanging ?? false
            }

            IconText {
                visible: (root.needsSecret || root.isEnterprise) && !(root.modelData?.known ?? false)
                text: "lock"
                font.pixelSize: Config.iconSizeXS
            }

            IconButton {
                id: forgetButton
                visible: root.modelData?.known ?? false
                implicitWidth: 24
                implicitHeight: 24
                text: "delete"
                textColor: Colors.textOnSurfaceVariant
                textPixelSize: Config.iconSizeS
                opacity: (root.hovered || forgetButton.hovered) ? 1 : 0
                enabled: opacity > 0 && !(root.modelData?.stateChanging ?? false)
                color: "transparent"
                tapHandler.onTapped: root.modelData.forget()

                Behavior on opacity {
                    enabled: !GameMode.enabled
                    Anim {}
                }
            }

            IconText {
                visible: root.modelData?.connected ?? false
                text: "chevron_right"
                font.pixelSize: Config.iconSizeS
                color: Colors.textOnSurfaceVariant
                opacity: 0.6
            }
        }
    }

    background: StyledRect {
        radius: Config.radiusM
        color: root.hovered ? Colors.surfaceContainer : Colors.surfaceContainerLow
    }

    HoverHandler {
        cursorShape: Qt.PointingHandCursor
    }
}
