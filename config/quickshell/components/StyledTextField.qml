import QtQuick
import QtQuick.Controls

import qs.config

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
}
