import QtQuick

import qs.config
import qs.services

Rectangle {
    color: Colors.background

    Behavior on color {
        enabled: !GameMode.enabled
        CAnim {}
    }
}
