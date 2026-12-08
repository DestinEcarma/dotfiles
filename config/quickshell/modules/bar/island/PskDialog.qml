import QtQuick
import QtQuick.Layouts

import Quickshell.Networking

import qs.config
import qs.components
import qs.services
import qs.modules.bar.components

CardColumn {
    id: root

    property string errorText: ""

    property WifiNetwork network: WifiPrompt.network
    property WifiDevice wifiDevice: WifiPrompt.wifiDevice
    readonly property bool connecting: network?.state === ConnectionState.Connecting
    readonly property int minPskLength: network?.security === WifiSecurityType.Sae ? 1 : 8
    readonly property bool validPsk: pskField.text.length >= minPskLength && pskField.text.length <= 63

    function submit() {
        if (!network || connecting || !validPsk)
            return;

        errorText = "";
        errorTimer.stop();
        network.connectWithPsk(pskField.text);
    }

    function focusInput() {
        pskField.forceActiveFocus();
    }

    width: 300
    margins: Config.spacingS

    onNetworkChanged: {
        if (!network)
            return;
        pskField.clear();
        errorText = "";
        errorTimer.stop();
        Qt.callLater(focusInput);
    }

    Binding {
        target: root
        property: "network"
        value: WifiPrompt.network
        when: WifiPrompt.network !== null
        restoreMode: Binding.RestoreNone
    }

    Binding {
        target: root
        property: "wifiDevice"
        value: WifiPrompt.wifiDevice
        when: WifiPrompt.network !== null
        restoreMode: Binding.RestoreNone
    }

    Connections {
        target: root.network

        function onConnectedChanged() {
            if (root.network.connected)
                WifiPrompt.close();
        }

        function onConnectionFailed(reason) {
            if (reason === ConnectionFailReason.WifiNetworkLost)
                return WifiPrompt.close();

            root.errorText = reason === ConnectionFailReason.NoSecrets ? `Incorrect password for "${root.network.name}"` : "Couldn't connect to this network";
            errorTimer.restart();
        }
    }

    Connections {
        target: root.wifiDevice?.networks ?? null

        function onObjectRemovedPre(removed) {
            if (removed === root.network)
                WifiPrompt.close();
        }
    }

    Timer {
        id: errorTimer
        interval: 5000
        onTriggered: root.errorText = ""
    }

    PromptActions {
        closeEnabled: !root.connecting
        acceptEnabled: root.validPsk && !root.connecting
        onCloseRequested: WifiPrompt.close()
        onAcceptRequested: root.submit()
    }

    PromptHeading {
        title: !root.network ? "Password" : root.connecting ? "Joining..." : `Join "${root.network.name}"`
        message: "Enter the password to join this Wi-Fi network."
    }

    StyledTextField {
        id: pskField
        Layout.fillWidth: true
        echoMode: TextInput.Password
        color: Colors.textOnSurface
        font.pixelSize: Config.fontSizeXS
        onAccepted: root.submit()
        Keys.onEscapePressed: WifiPrompt.close()
    }

    StyledText {
        Layout.fillWidth: true
        visible: root.errorText !== ""
        text: root.errorText
        wrapMode: Text.WordWrap
        font.pixelSize: Config.fontSizeS
        color: Colors.error
    }
}
