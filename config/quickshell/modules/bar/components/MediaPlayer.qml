import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import Quickshell.Widgets

import qs.config
import qs.components
import qs.services

ClippingCardColumn {
    id: root

    property var selected: null

    readonly property var player: {
        const list = Players.list;

        if (selected) {
            for (let i = 0; i < list.length; i++)
                if (list[i] === selected)
                    return selected;
        }

        for (let i = 0; i < list.length; i++)
            if (list[i].isPlaying)
                return list[i];

        return list.length > 0 ? list[0] : null;
    }

    visible: player !== null
    Layout.fillWidth: true
    spacing: Config.spacingM

    Component.onCompleted: selected = Players.list.find(p => p.isPlaying) ?? null

    Timer {
        interval: 1000
        repeat: true
        running: root.visible && root.player && root.player.isPlaying
        onTriggered: root.player.positionChanged()
    }

    AudioVisualizer {
        parent: root.clippingRect.contentItem
        anchors.fill: parent
        enabled: IslandState.controlCenterOpen
        active: root.player !== null && root.player.isPlaying
        opacity: 0.05
        z: -1
    }

    Row {
        visible: Players.list.length > 1
        spacing: 6

        Repeater {
            model: Players.list

            ActionButton {
                required property var modelData
                readonly property bool current: modelData === root.player

                height: textPixelSize + Config.spacingS * 2
                width: rawText.implicitWidth + Config.spacingM * 2
                radius: height / 2
                text: modelData.identity
                textPixelSize: Config.fontSizeS
                primary: current

                tapHandler.onTapped: root.selected = modelData
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: Config.spacingM

        ClippingRectangle {
            Layout.preferredWidth: 64
            Layout.preferredHeight: 64
            radius: Config.radiusM
            color: Colors.surfaceContainerHigh

            Image {
                anchors.fill: parent
                source: Players.getArtUrl(root.player)
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                visible: status === Image.Ready
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0

            StyledText {
                Layout.fillWidth: true
                text: root.player ? (root.player.trackTitle || "Unknown title") : ""
                color: Colors.textOnSurface
                font.pixelSize: Config.fontSizeL
                font.bold: true
                elide: Text.ElideRight
            }

            StyledText {
                Layout.fillWidth: true
                text: root.player ? (root.player.trackArtist || root.player.identity) : ""
                color: Colors.textOnSurfaceVariant
                font.pixelSize: Config.fontSizeS
                elide: Text.ElideRight
            }
        }

        Row {
            spacing: Config.spacingXS

            Repeater {
                model: [
                    {
                        icon: "skip_previous",
                        action: "prev"
                    },
                    {
                        icon: root.player && root.player.isPlaying ? "pause" : "play_arrow",
                        action: "toggle"
                    },
                    {
                        icon: "skip_next",
                        action: "next"
                    }
                ]

                Item {
                    required property var modelData
                    width: Config.iconSizeM
                    height: Config.iconSizeM
                    opacity: enabledState ? 1 : 0.35

                    readonly property bool enabledState: {
                        if (!root.player)
                            return false;
                        if (modelData.action === "prev")
                            return root.player.canGoPrevious;
                        if (modelData.action === "next")
                            return root.player.canGoNext;
                        return root.player.canTogglePlaying;
                    }

                    IconText {
                        anchors.centerIn: parent
                        anchors.verticalCenterOffset: 1
                        text: parent.modelData.icon
                        color: Colors.textOnSurface
                    }

                    HoverHandler {
                        cursorShape: Qt.PointingHandCursor
                    }

                    TapHandler {
                        enabled: parent.enabledState

                        onTapped: {
                            const a = parent.modelData.action;
                            if (a === "prev")
                                root.player.previous();
                            else if (a === "next")
                                root.player.next();
                            else
                                root.player.togglePlaying();
                        }
                    }
                }
            }
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 0
        visible: root.player && root.player.lengthSupported

        Item {
            id: track
            Layout.fillWidth: true
            height: 14

            readonly property real ratio: root.player && root.player.length > 0 ? Math.min(1, root.player.position / root.player.length) : 0

            StyledRect {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                height: 4
                radius: 2
                color: Colors.surfaceContainerHighest

                StyledRect {
                    width: parent.width * track.ratio
                    height: parent.height
                    radius: 2
                    color: Colors.secondary
                }
            }

            MouseArea {
                anchors.fill: parent
                enabled: root.player && root.player.canSeek
                cursorShape: Qt.PointingHandCursor
                onClicked: mouse => {
                    root.player.position = (mouse.x / width) * root.player.length;
                }
            }
        }

        RowLayout {
            StyledText {
                text: Players.formatTime(root.player ? root.player.position : 0)
                color: Colors.textOnSurfaceVariant
                font.pixelSize: Config.fontSizeS
                Layout.fillWidth: true
            }

            StyledText {
                text: Players.formatTime(root.player ? root.player.length : 0)
                color: Colors.textOnSurfaceVariant
                font.pixelSize: Config.fontSizeS
            }
        }
    }
}
