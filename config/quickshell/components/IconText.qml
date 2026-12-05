import QtQuick

import qs.config
import qs.services

Text {
    font.family: Config.iconFontFamily
    font.pixelSize: Config.iconSizeM
    color: Colors.textOnBackground
    renderType: Text.NativeRendering

    Behavior on color {
        enabled: !GameMode.enabled
        CAnim {}
    }
}
