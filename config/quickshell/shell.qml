//@ pragma UseQApplication

import QtQuick

import Quickshell
import Quickshell.Io

import qs.modules.bar
import qs.services

ShellRoot {
    Bar {}

    Component.onCompleted: {
        GameMode;
        Notifs;
        Launcher;
        BluetoothAgent;

        Wallpapers.refresh();

        //     BluetoothAgent.handleLine(JSON.stringify({
        //         id: "test-passkey-" + Date.now(),
        //         kind: "display",
        //         device: "/org/bluez/hci0/dev_00_11_22_33_44_55",
        //         passkey: "123456"
        //     }));
    }
}
