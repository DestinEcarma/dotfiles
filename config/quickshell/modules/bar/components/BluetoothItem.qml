import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import Quickshell.Bluetooth

import qs.config
import qs.components
import qs.utils

ItemDelegate {
    id: root

    required property BluetoothDevice modelData

    signal pairStarted(BluetoothDevice device)
    signal detailsRequested(BluetoothDevice device)

    readonly property bool connected: modelData?.connected ?? false
    readonly property bool pairing: modelData?.pairing ?? false
    readonly property bool connecting: modelData?.state === BluetoothDeviceState.Connecting
    readonly property bool busy: pairing || connecting || modelData?.state === BluetoothDeviceState.Disconnecting
    readonly property bool batteryVisible: connected && (modelData?.batteryAvailable ?? false)
    readonly property bool canManage: modelData?.paired ?? false

    property string errorText: ""
    property bool wasConnecting: false
    property bool wasPairing: false
    property bool cancelRequested: false

    width: ListView.view.width
    leftPadding: Config.spacingS
    rightPadding: Config.spacingS
    hoverEnabled: true

    function showError(text) {
        errorText = text;
        errorTimer.restart();
    }

    function clearError() {
        errorText = "";
        errorTimer.stop();
    }

    function cancelPairing() {
        if (!modelData || !pairing)
            return;

        cancelRequested = true;
        modelData.cancelPair();
    }

    onClicked: {
        if (!modelData || busy)
            return;

        clearError();

        if (modelData.connected) {
            root.detailsRequested(root.modelData);
        } else if (modelData.paired) {
            modelData.connect();
        } else {
            modelData.pair();
            pairStarted(modelData);
        }
    }

    Component.onCompleted: {
        wasConnecting = connecting;
        wasPairing = pairing;
    }

    Connections {
        target: root.modelData

        function onStateChanged() {
            const state = root.modelData.state;

            if (state === BluetoothDeviceState.Connecting) {
                root.wasConnecting = true;
            } else if (state === BluetoothDeviceState.Connected) {
                root.wasConnecting = false;
            } else if (state === BluetoothDeviceState.Disconnected && root.wasConnecting) {
                root.wasConnecting = false;
                root.showError("Couldn't connect");
            }
        }

        function onPairingChanged() {
            if (root.modelData.pairing) {
                root.wasPairing = true;
            } else if (root.wasPairing) {
                root.wasPairing = false;
                pairCheck.restart();
            }
        }
    }

    Timer {
        id: pairCheck
        interval: 800
        onTriggered: {
            if (root.modelData && !root.modelData.paired && !root.cancelRequested)
                root.showError("Pairing failed");

            root.cancelRequested = false;
        }
    }

    Timer {
        id: errorTimer
        interval: 5000
        onTriggered: root.errorText = ""
    }

    HoverHandler {
        cursorShape: Qt.PointingHandCursor
    }

    contentItem: ColumnLayout {
        spacing: Config.spacingXXS

        RowLayout {
            Layout.fillWidth: true
            spacing: Config.spacingM

            IconText {
                text: BluetoothIcons.deviceIcon(root.modelData?.icon)
                color: root.connected ? Colors.primary : Colors.textOnSurface
            }

            StyledText {
                Layout.fillWidth: true
                text: root.modelData?.name || root.modelData?.address || "Unknown"
                elide: Text.ElideRight
                color: Colors.textOnSurface
            }

            RowLayout {
                spacing: Config.spacingXXS

                IconText {
                    visible: root.batteryVisible
                    text: BluetoothIcons.batteryIcon(root.modelData?.battery ?? 0)
                    font.pixelSize: Config.iconSizeS
                    opacity: 0.75
                }

                Spinner {
                    visible: root.busy && !root.pairing
                }

                IconButton {
                    visible: root.pairing
                    text: "close"
                    implicitWidth: 24
                    implicitHeight: 24
                    textPixelSize: Config.iconSizeS
                    tapHandler.onTapped: root.cancelPairing()
                }

                IconButton {
                    visible: root.modelData?.paired ?? false
                    implicitWidth: 24
                    implicitHeight: 24
                    text: "chevron_right"
                    textPixelSize: Config.iconSizeS
                    opacity: 0.6
                    enabled: !root.modelData?.connected ?? false
                    color: enabled && hovered ? Colors.surfaceContainerHighest : (root.hovered ? Colors.surfaceContainer : Colors.surfaceContainerLow)
                    tapHandler.onTapped: root.detailsRequested(root.modelData)
                }
            }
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

    background: StyledRect {
        radius: Config.radiusM
        color: root.hovered ? Colors.surfaceContainer : Colors.surfaceContainerLow
    }
}
