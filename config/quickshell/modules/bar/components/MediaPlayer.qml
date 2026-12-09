import QtQuick
import QtQuick.Controls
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
        return list.find(p => p === selected) ?? list.find(p => p.isPlaying) ?? list[0] ?? null;
    }
    readonly property bool playing: player?.isPlaying ?? false
    readonly property real length: player?.length ?? 0
    readonly property real position: player?.position ?? 0

    function refreshPosition() {
        if (playing)
            player.positionChanged();
    }

    visible: player !== null
    Layout.fillWidth: true
    spacing: Config.spacingM

    Component.onCompleted: {
        selected = Players.list.find(p => p.isPlaying) ?? null;
        refreshPosition();
    }

    Connections {
        target: IslandState

        function onControlCenterOpenChanged() {
            if (IslandState.controlCenterOpen)
                root.refreshPosition();
        }
    }

    Timer {
        interval: 1000
        repeat: true
        running: IslandState.controlCenterOpen && root.visible && root.playing
        onTriggered: root.refreshPosition()
    }

    AudioVisualizer {
        parent: root.clippingRect.contentItem
        anchors.fill: parent
        enabled: IslandState.controlCenterOpen && root.playing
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

                width: rawText.implicitWidth + Config.spacingM * 2
                text: modelData.identity
                textPixelSize: Config.fontSizeS
                primary: modelData === root.player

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

            Caption {
                Layout.fillWidth: true
                text: root.player ? (root.player.trackArtist || root.player.identity) : ""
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
                            enabled: root.player?.canGoPrevious ?? false,
                            run: () => {
                                track.setSeeking();
                                root.player.previous();
                            }
                        },
                        {
                            icon: root.playing ? "pause" : "play_arrow",
                            enabled: root.player?.canTogglePlaying ?? false,
                            run: () => root.player.togglePlaying()
                        },
                        {
                            icon: "skip_next",
                            enabled: root.player?.canGoNext ?? false,
                            run: () => {
                                track.setSeeking();
                                root.player.next();
                            }
                        }
                    ]
                }

                Item {
                    required property var modelData

                    width: Config.iconSizeM
                    height: Config.iconSizeM

                    IconText {
                        anchors.centerIn: parent
                        anchors.verticalCenterOffset: 1
                        text: parent.modelData.icon
                        color: parent.modelData.enabled ? Colors.textOnSurface : Colors.textOnSurfaceVariant
                        opacity: parent.modelData.enabled ? 1 : 0.6

                        Behavior on opacity {
                            enabled: !GameMode.enabled
                            Anim {}
                        }
                    }

                    HoverHandler {
                        cursorShape: Qt.PointingHandCursor
                    }

                    TapHandler {
                        enabled: parent.modelData.enabled
                        onTapped: parent.modelData.run()
                    }
                }
            }
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 0
        visible: root.player?.lengthSupported ?? false

        onVisibleChanged: track.setSeeking()

        Slider {
            id: track

            property bool seeking: false
            readonly property bool busy: seeking || pressed
            readonly property real playerRatio: root.length > 0 ? Math.min(1, root.position / root.length) : 0

            function setSeeking() {
                seeking = true;
                seekReset.restart();
            }

            Layout.fillWidth: true
            implicitHeight: 14
            padding: 0
            from: 0
            to: 1
            enabled: root.player?.canSeek ?? false

            Binding {
                target: track
                property: "value"
                value: track.playerRatio
                when: !track.busy
            }

            onPressedChanged: {
                if (!pressed) {
                    if (root.length > 0)
                        root.player.position = value * root.length;
                    setSeeking();
                }
            }

            onMoved: setSeeking()

            background: ClippingRectangle {
                id: bar
                x: track.leftPadding
                y: track.topPadding + (track.availableHeight - height) / 2
                width: track.availableWidth
                height: 4
                radius: 2
                color: Colors.surfaceContainerHighest

                StyledRect {
                    id: fill
                    width: parent.width * track.visualPosition
                    height: parent.height
                    radius: 2
                    color: Colors.secondary

                    Behavior on width {
                        enabled: !GameMode.enabled && IslandState.controlCenterOpen

                        Anim {
                            duration: track.busy ? Config.animationNormal : 1000
                            easing: track.busy ? Config.easingStandard : Easing.Linear
                        }
                    }
                }

                Behavior on color {
                    enabled: !GameMode.enabled
                    CAnim {}
                }
            }

            handle: StyledRect {
                property real size: track.hovered || track.pressed ? 10 : bar.height

                x: track.leftPadding + fill.width - width / 2
                y: track.topPadding + (track.availableHeight - height) / 2
                implicitWidth: size
                implicitHeight: size
                radius: size / 2
                color: Colors.secondary

                Behavior on size {
                    enabled: !GameMode.enabled
                    Anim {}
                }
            }

            HoverHandler {
                cursorShape: Qt.PointingHandCursor
            }

            Timer {
                id: seekReset
                interval: Config.animationFast + 50
                onTriggered: track.seeking = false
            }
        }

        RowLayout {
            Caption {
                Layout.fillWidth: true
                text: Players.formatTime(track.pressed ? track.value * root.length : root.position)
            }

            Caption {
                text: Players.formatTime(root.length)
            }
        }
    }
}
