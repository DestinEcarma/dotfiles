import QtQuick
import QtMultimedia

import Quickshell.Io
import Quickshell.Widgets

import qs.config
import qs.components
import qs.services

Base {
    id: root

    readonly property real idleScale: 0.8

    readonly property real itemWidth: wantedWidth / visibleCount
    readonly property real itemHeight: itemWidth * 9 / 16

    key: "wallpaper"
    prefix: "@"
    layout: "carousel"
    visibleCount: 5
    placeholder: "Search wallpapers…"
    emptyText: "No images in ~/Pictures/Wallpapers"

    idProp: "path"
    results: active ? Wallpapers.search(query) : []

    defaultIndex: {
        if (query.trim() !== "")
            return 0;

        const i = results.findIndex(r => r.path === Wallpapers.current);
        return i < 0 ? 0 : i;
    }

    wantedWidth: 1280
    wantedHeight: Math.ceil(itemHeight) + Config.fontSizeM + Config.spacingXS * 2

    function accept(index) {
        const entry = results[index];

        if (!entry)
            return;

        Wallpapers.set(entry.path);
    }

    delegate: Component {
        Item {
            id: row

            required property var modelData
            required property int index

            readonly property bool selected: PathView.isCurrentItem
            readonly property bool shouldPlay: selected && !GameMode.enabled
            readonly property bool animated: modelData.kind !== "image"

            property bool live: false

            onShouldPlayChanged: {
                if (shouldPlay) {
                    settle.restart();
                } else {
                    settle.stop();
                    live = false;
                }
            }

            Timer {
                id: settle
                interval: 250
                onTriggered: row.live = true
            }

            property bool thumbFailed: false
            readonly property string stillSource: Wallpapers.thumbFor(modelData.path)

            width: PathView.view.width / root.visibleCount
            height: PathView.view.height

            Connections {
                target: Wallpapers

                function onPosterGenChanged() {
                    row.thumbFailed = false;
                    fileChecker.reload();
                }
            }

            ClippingRectangle {
                id: card
                y: (row.height - (height + Config.fontSizeM + Config.spacingXS)) / 2
                width: row.width
                height: width * 9 / 16
                radius: Config.radiusM
                color: Colors.surfaceContainer
                scale: row.selected ? 1 : root.idleScale

                Image {
                    anchors.fill: parent
                    source: fileChecker.loaded ? row.stillSource : ""
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    cache: false
                    sourceSize.width: Math.ceil(root.itemWidth * 2)
                    sourceSize.height: Math.ceil(root.itemHeight * 2)
                    opacity: status === Image.Ready ? 1 : 0
                    visible: !row.thumbFailed

                    FileView {
                        id: fileChecker
                        path: row.stillSource
                        printErrors: false

                        onLoadFailed: error => {
                            if (error === FileViewError.FileNotFound) {
                                row.thumbFailed = true;
                            }
                        }
                    }

                    Behavior on opacity {
                        enabled: !GameMode.enabled
                        Anim {}
                    }
                }

                Loader {
                    active: row.thumbFailed
                    anchors.centerIn: parent

                    sourceComponent: IconText {
                        text: "broken_image"
                        font.pixelSize: Config.iconSizeXXXL
                        color: Colors.textOnSurface
                    }
                }

                Loader {
                    anchors.fill: parent
                    active: row.live && row.animated
                    sourceComponent: row.modelData.kind === "video" ? videoMedia : animatedMedia
                }

                Component {
                    id: animatedMedia

                    AnimatedImage {
                        source: Wallpapers.urlFor(row.modelData.path)
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        cache: false
                        opacity: status === Image.Ready ? 1 : 0

                        Behavior on opacity {
                            enabled: !GameMode.enabled
                            Anim {}
                        }
                    }
                }

                Component {
                    id: videoMedia

                    Item {
                        VideoOutput {
                            id: output
                            anchors.fill: parent
                            fillMode: VideoOutput.PreserveAspectCrop
                            opacity: player.hasVideo ? 1 : 0

                            Behavior on opacity {
                                enabled: !GameMode.enabled
                                Anim {}
                            }
                        }

                        MediaPlayer {
                            id: player
                            source: Wallpapers.urlFor(row.modelData.path)
                            videoOutput: output
                            loops: MediaPlayer.Infinite
                            Component.onCompleted: play()
                        }
                    }
                }

                Behavior on scale {
                    enabled: !GameMode.enabled
                    Anim {}
                }
            }

            Caption {
                id: label
                y: card.y + (card.height + card.height * card.scale) / 2 + Config.spacingXXS
                anchors.horizontalCenter: card.horizontalCenter
                width: card.width * card.scale
                horizontalAlignment: Text.AlignHCenter
                text: row.modelData.name
                font.bold: row.selected
                font.pixelSize: row.selected ? Config.fontSizeM : Config.fontSizeS
                elide: Text.ElideRight

                Behavior on font.pixelSize {
                    enabled: !GameMode.enabled
                    Anim {}
                }
            }

            Loader {
                anchors.fill: card
                active: row.selected
                z: -1

                sourceComponent: Shadow {
                    radius: card.radius
                    scale: card.scale
                }
            }

            HoverHandler {
                cursorShape: Qt.PointingHandCursor
            }

            TapHandler {
                onTapped: {
                    row.PathView.view.currentIndex = row.index;
                    root.accept(row.index);
                }
            }
        }
    }
}
