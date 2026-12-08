import QtQuick

import qs.components
import qs.services

Loader {
    required property IslandSlot slot
    required property bool shown

    anchors.horizontalCenter: parent.horizontalCenter
    active: shown || slot.warm || opacity > 0
    sourceComponent: slot.content
    opacity: shown ? 1 : 0

    Component.onCompleted: slot.item = this

    Behavior on opacity {
        enabled: !GameMode.enabled
        Anim {}
    }
}
