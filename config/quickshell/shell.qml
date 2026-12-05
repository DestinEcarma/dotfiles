//@ pragma UseQApplication

import QtQuick

import Quickshell
import Quickshell.Io

import qs.modules.bar
import qs.modules.launcher
import qs.services

ShellRoot {
    Bar {}
    Launcher {}

    Component.onCompleted: {
        GameMode;
        Notifs;
    }
}
