import QtQuick
import QtQuick.Layouts

import Quickshell.Io
import Quickshell.Widgets

import qs.config
import qs.components
import qs.services

Base {
    id: root

    key: "clipboard"
    prefix: ">"
    placeholder: "Search clipboard…"
    emptyText: Clipboard.available ? "Clipboard is empty" : "cliphist not found"

    readonly property real rowHeight: 60
    readonly property real thumbHeight: 50
    readonly property real thumbWidth: Math.round(thumbHeight * 16 / 9)

    results: Clipboard.search(query)

    wantedWidth: 640
    wantedHeight: Math.min(results.length, visibleCount) * rowHeight

    onActiveChanged: if (active)
        Clipboard.refresh()

    function accept(index) {
        const entry = results[index];

        if (!entry)
            return;

        Clipboard.copy(entry);
        Launcher.close();
    }

    function handleKey(event, index) {
        const ctrl = event.modifiers & Qt.ControlModifier;

        if (ctrl && (event.modifiers & Qt.ShiftModifier) && event.key === Qt.Key_D) {
            Clipboard.wipe();
            return true;
        }

        if (ctrl && event.key === Qt.Key_D) {
            const entry = results[index];

            if (entry)
                Clipboard.remove(entry);

            return true;
        }

        return false;
    }

    delegate: Component {
        Item {
            id: row

            required property var modelData
            required property int index

            readonly property bool selected: ListView.isCurrentItem
            readonly property bool decoded: !!Clipboard.cached[modelData.id]

            width: ListView.view.width
            height: root.rowHeight

            Process {
                running: row.modelData.isImage && !row.decoded
                command: Clipboard.thumbCommand(row.modelData)
                onExited: Clipboard.markCached(row.modelData.id)
            }

            StyledRect {
                anchors.fill: parent
                anchors.margins: 2
                radius: Config.radiusM
                color: row.selected ? Colors.primary : "transparent"
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: Config.spacingM
                anchors.rightMargin: Config.spacingM
                spacing: Config.spacingM

                ClippingRectangle {
                    visible: row.modelData.isImage
                    Layout.preferredWidth: root.thumbWidth
                    Layout.preferredHeight: root.thumbHeight
                    radius: Config.radiusM / 2
                    color: "transparent"

                    Image {
                        source: row.decoded && row.modelData.isImage ? "file://" + row.modelData.file : ""
                        anchors.fill: parent
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        cache: false
                        sourceSize: Qt.size(root.thumbWidth * 2, root.thumbHeight * 2)
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0

                    StyledText {
                        Layout.fillWidth: true
                        text: row.modelData.isImage ? "Image" : row.modelData.text
                        color: row.selected ? Colors.textOnPrimary : Colors.textOnBackground
                        elide: Text.ElideRight
                    }

                    StyledText {
                        Layout.fillWidth: true
                        visible: row.modelData.isImage
                        text: row.modelData.width + "×" + row.modelData.height + " · " + row.modelData.format + " · " + row.modelData.size
                        color: row.selected ? Colors.textOnPrimary : Colors.textOnSurfaceVariant
                        font.pixelSize: Config.fontSizeS
                        elide: Text.ElideRight
                    }
                }
            }

            HoverHandler {
                onHoveredChanged: if (hovered)
                    row.ListView.view.currentIndex = row.index
            }

            TapHandler {
                onTapped: root.accept(row.index)
            }
        }
    }

    footer: Component {
        StyledText {
            horizontalAlignment: Text.AlignHCenter
            text: "ctrl+d Delete | ctrl+shift+d Clear histroy"
            color: Colors.textOnSurfaceVariant
            font.pixelSize: Config.fontSizeS
        }
    }
}
