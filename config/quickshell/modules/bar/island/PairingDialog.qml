import QtQuick
import QtQuick.Layouts

import qs.config
import qs.components
import qs.services
import qs.modules.bar.components

CardColumn {
    id: root

    property var req: null
    property string deviceName: ""

    readonly property string kind: req?.kind ?? ""
    readonly property bool isEntry: kind === "pin" || kind === "passkey"
    readonly property bool isDisplay: kind === "display"

    readonly property string code: formatCode(req)

    readonly property bool validEntry: kind === "passkey" ? /^\d{1,6}$/.test(entryField.text) : entryField.text.length >= 1 && entryField.text.length <= 16
    readonly property bool canAccept: isDisplay ? false : (isEntry ? validEntry : true)

    readonly property var content: {
        const name = `"${deviceName}"`;

        switch (kind) {
        case "confirm":
            return {
                title: `Pair with ${name}?`,
                message: "Make sure this code matches the one shown on the device."
            };
        case "authorize":
            return req?.uuid ? {
                title: `Allow ${name} to connect?`,
                message: "This device wants to use a service on this computer."
            } : {
                title: `Allow ${name} to pair?`,
                message: "This device wants to pair with this computer."
            };
        case "display":
            return {
                title: `Pairing with ${name}`,
                message: "Enter this code on the device."
            };
        case "pin":
            return {
                title: `Pair with ${name}`,
                message: "Enter the PIN for this device."
            };
        case "passkey":
            return {
                title: `Pair with ${name}`,
                message: "Enter the passkey (up to 6 digits) shown on the device."
            };
        default:
            return {
                title: "",
                message: ""
            };
        }
    }

    function formatCode(r) {
        if (!r)
            return "";
        if (r.pin !== undefined)
            return r.pin;
        if (r.passkey !== undefined) {
            const digits = String(r.passkey).padStart(6, "0");
            return `${digits.slice(0, 3)} ${digits.slice(3)}`;
        }
        return "";
    }

    function accept() {
        if (kind === "pin")
            BluetoothAgent.respond(true, entryField.text);
        else if (kind === "passkey")
            BluetoothAgent.respond(true, parseInt(entryField.text, 10));
        else
            BluetoothAgent.respond(true);
    }

    function reject() {
        if (isDisplay)
            BluetoothAgent.requestDevice?.cancelPair();
        BluetoothAgent.respond(false);
    }

    function focusInput() {
        (isEntry ? entryField : root).forceActiveFocus();
    }

    onReqChanged: {
        entryField.clear();
        Qt.callLater(focusInput);
    }

    width: 300
    margins: Config.spacingS
    color: Colors.surfaceContainerLow
    radius: Config.radiusM

    Keys.onEscapePressed: reject()
    Keys.onReturnPressed: accept()
    Keys.onEnterPressed: accept()

    // Keep showing the last request while the card animates out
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

    PromptActions {
        showAccept: !root.isDisplay
        acceptEnabled: root.canAccept
        onCloseRequested: root.reject()
        onAcceptRequested: root.accept()
    }

    PromptHeading {
        title: root.content.title
        message: root.content.message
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
        onAccepted: root.accept()
        Keys.onEscapePressed: root.reject()
    }
}
