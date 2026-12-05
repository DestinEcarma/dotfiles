import QtQuick
import QtQuick.Layouts

import Quickshell.Services.Pipewire

import qs.config
import qs.components
import qs.modules.bar.components
import qs.utils

CardColumn {
    id: root

    required property PwNode modelData

    readonly property string appName: AudioHelper.appLabel(modelData)
    readonly property string mediaName: AudioHelper.mediaLabel(modelData)

    width: ListView.view.width
    radius: Config.radiusM
    color: Colors.surfaceContainerLow

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 0

        StyledText {
            Layout.fillWidth: true
            text: root.appName
            elide: Text.ElideRight
            color: Colors.textOnSurface
        }

        StyledText {
            Layout.fillWidth: true
            visible: root.mediaName !== ""
            text: root.mediaName
            elide: Text.ElideRight
            font.pixelSize: Config.fontSizeS
            opacity: 0.75
            color: Colors.textOnSurface
        }
    }

    AudioSlider {
        Layout.fillWidth: true
        node: root.modelData
        icon: "graphic_eq"
        showMute: true
        slider.color: Colors.surfaceContainerHighest
    }
}
