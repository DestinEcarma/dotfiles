pragma Singleton

import QtQuick

import Quickshell
import Quickshell.Io
import Quickshell.Bluetooth

Singleton {
    id: root

    property bool enabled: true
    property string helperPath: Quickshell.shellPath("scripts/bluetooth-agent.py")

    readonly property bool ready: internal.ready

    property var requests: []
    readonly property var request: requests.length > 0 ? requests[0] : null

    readonly property BluetoothDevice requestDevice: {
        if (!request)
            return null;
        return (Bluetooth.devices?.values ?? []).find(device => device.dbusPath === request.device) ?? null;
    }

    readonly property string requestDeviceName: requestDevice?.name || requestDevice?.address || "this device"

    function respond(accept, value) {
        const current = request;
        if (!current)
            return;

        if (agentProcess.running) {
            agentProcess.write(JSON.stringify({
                id: current.id,
                accept: accept,
                value: value ?? null
            }) + "\n");
        }

        requests = requests.filter(r => r.id !== current.id);
    }

    function handleLine(line) {
        let message;

        try {
            message = JSON.parse(line);
        } catch (e) {
            return;
        }

        switch (message.kind) {
        case "ready":
            internal.ready = true;
            break;
        case "done":
            requests = requests.filter(r => r.id !== message.id);
            break;
        default:
            requests = [...requests, message];
        }
    }

    QtObject {
        id: internal
        property bool ready: false
    }

    Process {
        id: agentProcess

        command: ["python3", root.helperPath]
        running: root.enabled
        stdinEnabled: true

        stdout: SplitParser {
            onRead: data => root.handleLine(data)
        }

        stderr: SplitParser {
            onRead: data => console.warn("[bt-agent]", data)
        }

        onExited: {
            internal.ready = false;
            root.requests = [];
        }
    }

    Connections {
        target: root.requestDevice

        function onPairedChanged() {
            if (root.request?.kind === "display" && root.requestDevice?.paired)
                root.respond(false);
        }
    }
}
