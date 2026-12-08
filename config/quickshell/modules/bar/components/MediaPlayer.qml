import QtQuick
import QtQuick.Layouts

import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Mpris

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

    Component.onCompleted: {
        selected = Players.list.find(p => p.isPlaying) ?? null;

        if (root.player && root.player.isPlaying)
            root.player.positionChanged();
    }

    Connections {
        target: IslandState

        function onControlCenterOpenChanged() {
            if (IslandState.controlCenterOpen && root.player && root.player.isPlaying)
                root.player.positionChanged();
        }
    }

    Timer {
        interval: 1000
        repeat: true
        running: IslandState.controlCenterOpen && root.visible && root.player.isPlaying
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

                tapHandler.onTapped: {
                    track.setSeeking();
                    root.selected = modelData;
                }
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
                model: ScriptModel {
                    values: [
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
                }

                Item {
                    required property var modelData

                    width: Config.iconSizeM
                    height: Config.iconSizeM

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
                        color: parent.enabledState ? Colors.textOnSurface : Colors.textOnSurfaceVariant
                        opacity: parent.enabledState ? 1 : 0.6

                        Behavior on opacity {
                            enabled: !GameMode.enabled
                            Anim {}
                        }
                    }

                    HoverHandler {
                        cursorShape: Qt.PointingHandCursor
                    }

                    TapHandler {
                        enabled: parent.enabledState

                        onTapped: {
                            const a = parent.modelData.action;

                            if (a === "prev") {
                                track.setSeeking();
                                root.player.previous();
                            } else if (a === "next") {
                                track.setSeeking();
                                root.player.next();
                            } else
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

            property bool seeking: false

            function setSeeking() {
                track.seeking = true;
                seekReset.restart();
            }

            Layout.fillWidth: true
            height: 14

            StyledRect {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                height: 4
                radius: 2
                color: Colors.surfaceContainerHighest

                StyledRect {
                    readonly property real ratio: root.player && root.player.length > 0 ? Math.min(1, root.player.position / root.player.length) : 0

                    width: parent.width * ratio
                    height: parent.height
                    radius: 2
                    color: Colors.secondary

                    Behavior on width {
                        enabled: !GameMode.enabled && IslandState.controlCenterOpen

                        Anim {
                            duration: track.seeking ? Config.animationFast : 1000
                            easing: track.seeking ? Config.easingStandard : Easing.Linear
                        }
                    }
                }
            }

            HoverHandler {
                cursorShape: Qt.PointingHandCursor
            }

            TapHandler {
                enabled: root.player && root.player.canSeek

                onTapped: eventPoint => {
                    track.setSeeking();
                    const ratio = Math.max(0, Math.min(1, eventPoint.pressPosition.x / track.width));
                    root.player.position = ratio * root.player.length;
                }
            }

            Timer {
                id: seekReset
                interval: Config.animationFast
                onTriggered: track.seeking = false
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
