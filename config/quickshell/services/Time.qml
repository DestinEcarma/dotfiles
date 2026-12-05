pragma Singleton

import QtQuick
import Quickshell

Singleton {
    property alias enabled: clock.enabled

    readonly property int hours: clock.hours
    readonly property int minutes: clock.minutes

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
}
