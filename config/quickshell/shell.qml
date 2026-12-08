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
        PolkitAgent;
        Pinentry;

        Wallpapers.refresh();
    }
}
