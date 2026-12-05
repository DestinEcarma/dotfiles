import QtQuick
import QtQuick.Layouts

import Quickshell.Networking

import qs.config
import qs.components
import qs.services

Item {
    id: root

    property WifiDevice wifiDevice: null
    property WifiNetwork network: null
    property bool opened: false
    property string errorText: ""

    readonly property bool connecting: network?.state === ConnectionState.Connecting
    readonly property int minPskLength: network?.security === WifiSecurityType.Sae ? 1 : 8
    readonly property bool validPsk: passwordField.text.length >= minPskLength && passwordField.text.length <= 63

    visible: opacity > 0
    opacity: opened ? 1 : 0

    function open(target) {
        if (!target)
            return;

        network = target;
        errorText = "";
        errorTimer.stop();
        passwordField.clear();
        opened = true;
        passwordField.forceActiveFocus();
    }

    function close() {
        if (!opened)
            return;

        opened = false;
        errorTimer.stop();
        errorText = "";
        passwordField.clear();
    }

    function submit() {
        if (!network || connecting || !validPsk)
            return;

        errorText = "";
        errorTimer.stop();
        network.connectWithPsk(passwordField.text);
    }

    Connections {
        target: root.opened ? root.network : null

        function onConnectedChanged() {
            if (root.network.connected)
                root.close();
        }

        function onConnectionFailed(reason) {
            if (reason === ConnectionFailReason.WifiNetworkLost) {
                root.close();
                return;
            }

            root.errorText = reason === ConnectionFailReason.NoSecrets ? `Incorrect password for "${root.network.name}"` : "Couldn't connect to this network";
            errorTimer.restart();
        }
    }

    Connections {
        target: root.opened ? (root.wifiDevice?.networks ?? null) : null

        function onObjectRemovedPre(removed) {
            if (removed === root.network)
                root.close();
        }
    }

    Timer {
        id: errorTimer
        interval: 5000
        onTriggered: root.errorText = ""
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
    }

    StyledRect {
        anchors.fill: parent
        anchors.margins: -Config.spacingL
        color: "#000000"
        opacity: 0.25
        radius: Config.radiusL
    }

    StyledRect {
        anchors.horizontalCenter: parent.horizontalCenter
        width: 300
        height: content.implicitHeight + Config.spacingS * 2
        color: Colors.surfaceContainerLow
        radius: Config.radiusM

        ColumnLayout {
            id: content
            anchors.fill: parent
            anchors.margins: Config.spacingS

            RowLayout {
                Layout.fillWidth: true

                IconButton {
                    text: "close"
                    implicitWidth: 30
                    implicitHeight: 30
                    nudgeY: 1
                    enabled: !root.connecting
                    color: hovered ? Colors.surfaceContainerHighest : Colors.surfaceContainerHigh
                    tapHandler.onTapped: root.close()
                }

                Item {
                    Layout.fillWidth: true
                }

                IconButton {
                    text: "check"
                    implicitWidth: 30
                    implicitHeight: 30
                    nudgeY: 1
                    enabled: root.validPsk && !root.connecting
                    color: enabled ? (hovered ? Colors.secondaryContainer : Colors.secondary) : Colors.surfaceContainerLowest
                    textColor: {
                        if (!enabled)
                            return Colors.textOnSurfaceVariant;
                        return hovered ? Colors.textOnSecondaryContainer : Colors.textOnSecondary;
                    }
                    tapHandler.onTapped: root.submit()
                }
            }

            StyledText {
                text: {
                    if (!root.network)
                        return "Password";
                    return root.connecting ? "Joining..." : `Join "${root.network.name}"`;
                }
                font.bold: true
                color: Colors.textOnSurface
            }

            StyledText {
                text: "Enter the password to join this Wi-Fi network."
                font.pixelSize: Config.fontSizeS
                opacity: 0.75
                color: Colors.textOnSurface
            }

            StyledTextField {
                id: passwordField
                Layout.fillWidth: true
                echoMode: TextInput.Password
                color: Colors.textOnSurface
                font.pixelSize: Config.fontSizeXS

                background: Rectangle {
                    color: Colors.surfaceContainerHigh
                    radius: Config.radiusM
                }

                onAccepted: root.submit()
                Keys.onEscapePressed: root.close()
            }

            StyledText {
                Layout.fillWidth: true
                visible: root.errorText !== ""
                text: root.errorText
                wrapMode: Text.WordWrap
                font.pixelSize: Config.fontSizeS
                opacity: 0.75
                color: Colors.error
            }
        }

        Behavior on height {
            enabled: !GameMode.enabled
            Anim {}
        }
    }

    Behavior on opacity {
        enabled: !GameMode.enabled
        Anim {}
    }
}
