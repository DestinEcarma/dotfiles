import QtQuick
import QtQuick.Effects

import qs.config
import qs.services

RectangularShadow {
    z: -1
    opacity: enabled && !GameMode.enabled ? 1 : 0
    visible: opacity > 0
    blur: Config.shadowBlur
    spread: 0
    color: Config.shadowColor
    offset: Qt.point(0, Config.shadowOffsetY)

    Behavior on opacity {
        enabled: !GameMode.enabled
        Anim {}
    }
}
