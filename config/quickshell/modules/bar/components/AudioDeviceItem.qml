import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import Quickshell.Services.Pipewire

import qs.config
import qs.components
import qs.utils

ItemDelegate {
    id: root

    required property PwNode modelData

    property bool isInput: false

    signal chosen

    readonly property PwNode current: isInput ? Pipewire.defaultAudioSource : Pipewire.defaultAudioSink
    readonly property bool selected: modelData === current

    width: ListView.view.width
    leftPadding: Config.spacingS
    rightPadding: Config.spacingS
    hoverEnabled: true

    onClicked: {
        if (!modelData)
            return;

        if (isInput)
            Pipewire.preferredDefaultAudioSource = modelData;
        else
            Pipewire.preferredDefaultAudioSink = modelData;

        chosen();
    }

    HoverHandler {
        cursorShape: Qt.PointingHandCursor
    }

    contentItem: RowLayout {
        spacing: Config.spacingM

        IconText {
            text: AudioHelper.deviceIcon(root.modelData, root.isInput)
            color: root.selected ? Colors.primary : Colors.textOnSurface
        }

        StyledText {
            Layout.fillWidth: true
            text: AudioHelper.deviceLabel(root.modelData)
            elide: Text.ElideRight
            color: Colors.textOnSurface
        }

        IconText {
            visible: root.selected
            text: "check"
            font.pixelSize: Config.iconSizeS
            color: Colors.primary
        }
    }

    background: StyledRect {
        radius: Config.radiusM
        color: root.hovered ? Colors.surfaceContainer : Colors.surfaceContainerLow
    }
}
