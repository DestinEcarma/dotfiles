import QtQuick
import QtQuick.Layouts

import qs.config
import qs.components

ColumnLayout {
    property alias title: titleText.text
    property alias message: messageText.text

    Layout.fillWidth: true
    spacing: 0

    StyledText {
        id: titleText
        Layout.fillWidth: true
        wrapMode: Text.WordWrap
        font.bold: true
        color: Colors.textOnSurface
    }

    StyledText {
        id: messageText
        Layout.fillWidth: true
        wrapMode: Text.WordWrap
        font.pixelSize: Config.fontSizeS
        color: Colors.textOnSurfaceVariant
    }
}
