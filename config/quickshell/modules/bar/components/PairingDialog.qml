import QtQuick
import QtQuick.Layouts

import qs.config
import qs.components
import qs.services

Item {
    id: root

    required property Item rootItem

    readonly property bool opened: BluetoothAgent.request !== null

    property var req: null
    property string deviceName: ""

    Binding {
        target: root
        property: "req"
        value: BluetoothAgent.request
        when: BluetoothAgent.request !== null
        restoreMode: Binding.RestoreNone
    }

    Binding {
        target: root
        property: "deviceName"
        value: BluetoothAgent.requestDeviceName
        when: BluetoothAgent.request !== null
        restoreMode: Binding.RestoreNone
    }

    property real fade: 0
    Component.onCompleted: fade = Qt.binding(() => root.opened ? 1 : 0)

    Behavior on fade {
        enabled: !GameMode.enabled
        Anim {}
    }

    readonly property bool fading: fade > 0

    readonly property string kind: req?.kind ?? ""

    readonly property bool isEntry: kind === "pin" || kind === "passkey"
    readonly property bool isDisplay: kind === "display"

    readonly property string code: {
        if (!req)
            return "";
        if (req.pin !== undefined)
            return req.pin;
        if (req.passkey !== undefined) {
            const digits = String(req.passkey).padStart(6, "0");
            return digits.slice(0, 3) + " " + digits.slice(3);
        }

        return "";
    }

    readonly property bool validEntry: kind === "passkey" ? /^\d{1,6}$/.test(entryField.text) : entryField.text.length >= 1 && entryField.text.length <= 16
    readonly property bool canAccept: opened && (isDisplay ? false : (isEntry ? validEntry : true))

    readonly property string title: {
        const name = `"${deviceName}"`;
        switch (kind) {
        case "confirm":
            return `Pair with ${name}?`;
        case "authorize":
            return req?.uuid ? `Allow ${name} to connect?` : `Allow ${name} to pair?`;
        case "display":
            return `Pairing with ${name}`;
        case "pin":
        case "passkey":
            return `Pair with ${name}`;
        }
        return "";
    }

    readonly property string message: {
        switch (kind) {
        case "confirm":
            return "Make sure this code matches the one shown on the device.";
        case "authorize":
            return req?.uuid ? "This device wants to use a service on this computer." : "This device wants to pair with this computer.";
        case "display":
            return "Enter this code on the device.";
        case "pin":
            return "Enter the PIN for this device.";
        case "passkey":
            return "Enter the passkey (up to 6 digits) shown on the device.";
        }
        return "";
    }

    property bool backdrop: true

    function accept() {
        if (!opened || !canAccept)
            return;

        if (kind === "pin")
            BluetoothAgent.respond(true, entryField.text);
        else if (kind === "passkey")
            BluetoothAgent.respond(true, parseInt(entryField.text, 10));
        else
            BluetoothAgent.respond(true);
    }

    function reject() {
        if (!opened)
            return;

        if (isDisplay)
            BluetoothAgent.requestDevice?.cancelPair();

        BluetoothAgent.respond(false);
    }

    function focusInput() {
        if (!opened)
            return;

        if (isEntry)
            entryField.forceActiveFocus();
        else
            root.forceActiveFocus();
    }

    onReqChanged: {
        entryField.clear();
        Qt.callLater(focusInput);
    }

    implicitWidth: prompt.width
    implicitHeight: prompt.height

    Keys.onEscapePressed: root.reject()
    Keys.onReturnPressed: root.accept()
    Keys.onEnterPressed: root.accept()

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        enabled: root.opened
    }

    StyledRect {
        anchors.fill: parent
        color: "#000000"
        opacity: root.backdrop ? 0.5 * root.fade : 0
        radius: Config.radiusL
        visible: root.fade > 0
        parent: root.rootItem
        z: 1

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            enabled: root.opened
        }
    }

    StyledRect {
        id: prompt
        x: parent.width / 2 - (width / 2)
        y: root.y
        width: 300
        height: content.implicitHeight + Config.spacingS * 2
        color: Colors.surfaceContainerLow
        radius: Config.radiusM
        opacity: root.fade
        visible: root.fade > 0
        enabled: root.opened
        parent: root.rootItem
        z: 2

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
                    color: hovered ? Colors.surfaceContainerHighest : Colors.surfaceContainerHigh
                    tapHandler.onTapped: root.reject()
                }

                Item {
                    Layout.fillWidth: true
                }

                IconButton {
                    visible: !root.isDisplay
                    text: "check"
                    implicitWidth: 30
                    implicitHeight: 30
                    nudgeY: 1
                    enabled: root.canAccept
                    color: enabled ? (hovered ? Colors.secondaryContainer : Colors.secondary) : Colors.surfaceContainerLowest
                    textColor: {
                        if (!enabled)
                            return Colors.textOnSurfaceVariant;
                        return hovered ? Colors.textOnSecondaryContainer : Colors.textOnSecondary;
                    }
                    tapHandler.onTapped: root.accept()
                }
            }

            StyledText {
                Layout.fillWidth: true
                text: root.title
                wrapMode: Text.WordWrap
                font.bold: true
                color: Colors.textOnSurface
            }

            StyledText {
                Layout.fillWidth: true
                text: root.message
                wrapMode: Text.WordWrap
                font.pixelSize: Config.fontSizeS
                opacity: 0.75
                color: Colors.textOnSurface
            }

            StyledText {
                visible: root.code !== ""
                Layout.alignment: Qt.AlignHCenter
                text: root.code
                font.bold: true
                font.pixelSize: Math.round(Config.fontSizeS * 2.2)
                font.letterSpacing: 2
                color: Colors.primary
            }

            StyledTextField {
                id: entryField
                visible: root.isEntry
                Layout.fillWidth: true
                maximumLength: root.kind === "passkey" ? 6 : 16
                inputMethodHints: root.kind === "passkey" ? Qt.ImhDigitsOnly : Qt.ImhNone
                color: Colors.textOnSurface
                font.pixelSize: Config.fontSizeXS

                background: Rectangle {
                    color: Colors.surfaceContainerHigh
                    radius: Config.radiusM
                }

                onAccepted: root.accept()
                Keys.onEscapePressed: root.reject()
            }
        }

        Shadow {
            anchors.fill: parent
            radius: parent.radius
        }

        Behavior on height {
            enabled: !GameMode.enabled
            NumberAnimation {
                duration: Config.animationFast
            }
        }
    }
}
