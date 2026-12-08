import QtQuick
import QtQuick.Controls

import qs.config
import qs.services

TextField {
    font.family: Config.fontFamily
    font.pixelSize: Config.fontSizeM
    color: Colors.textOnBackground
    placeholderTextColor: Colors.textOnSurfaceVariant
    renderType: Text.NativeRendering

    leftPadding: Config.spacingM
    rightPadding: Config.spacingM
    topPadding: Config.spacingS
    bottomPadding: Config.spacingS

    background: StyledRect {
        color: Colors.surfaceContainerHigh
        radius: Config.radiusM
    }

    Behavior on color {
        enabled: !GameMode.enabled
        CAnim {}
    }
}
