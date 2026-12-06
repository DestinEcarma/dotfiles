import QtQuick

import qs.config
import qs.services

Text {
    font.family: Config.fontFamily
    font.pixelSize: Config.fontSizeM
    color: Colors.textOnBackground
    renderType: Text.NativeRendering

    Behavior on color {
        enabled: !GameMode.enabled
        CAnim {}
    }
}
