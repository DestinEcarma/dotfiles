import QtQuick

import Quickshell.Widgets

import qs.config
import qs.components
import qs.services

Base {
    id: root

    key: "wallpaper"
    prefix: "@"
    layout: "carousel"
    visibleCount: 5
    placeholder: "Search wallpapers…"
    emptyText: "No images in ~/Pictures/Wallpapers"

    readonly property real idleScale: 0.8

    readonly property real itemWidth: wantedWidth / visibleCount
    readonly property real itemHeight: itemWidth * 9 / 16

    results: Wallpapers.search(query)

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

            opacity: PathView.fade

            width: PathView.view.width / root.visibleCount
            height: PathView.view.height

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
                    source: Wallpapers.urlFor(row.modelData.path)
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    sourceSize.width: Math.ceil(root.itemWidth * 2)
                    opacity: status === Image.Ready ? 1 : 0

                    Behavior on opacity {
                        enabled: !GameMode.enabled
                        Anim {}
                    }
                }

                Behavior on scale {
                    enabled: !GameMode.enabled
                    Anim {}
                }
            }

            StyledText {
                id: label
                y: card.y + (card.height + card.height * card.scale) / 2 + Config.spacingXS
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

            Shadow {
                anchors.fill: card
                radius: card.radius
                enabled: row.selected
                scale: card.scale
                transformOrigin: card.transformOrigin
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
