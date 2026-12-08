import QtQuick
import QtQuick.Layouts

import Quickshell
import Quickshell.Widgets

import qs.config
import qs.components
import qs.services

Base {
    id: root

    readonly property real rowHeight: 60

    key: "apps"
    placeholder: "Search..."
    emptyText: "No apps found"

    results: Apps.search(query)
    wantedHeight: Math.min(results.length, visibleCount) * rowHeight

    function accept(index) {
        const entry = results[index];

        if (!entry)
            return;

        Apps.launch(entry);
        Launcher.close();
    }

    property Component delegate: Component {
        Item {
            id: row

            required property var modelData
            required property int index

            readonly property bool selected: ListView.isCurrentItem

            width: ListView.view.width
            height: root.rowHeight

            StyledRect {
                anchors.fill: parent
                radius: Config.radiusM
                color: row.selected ? Colors.primary : "transparent"
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: Config.spacingM
                anchors.rightMargin: Config.spacingM
                spacing: Config.spacingM

                IconImage {
                    implicitSize: root.rowHeight - Config.spacingS * 2
                    source: Quickshell.iconPath(row.modelData.icon, "application-x-executable")
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0

                    StyledText {
                        Layout.fillWidth: true
                        text: row.modelData.name
                        font.bold: true
                        color: row.selected ? Colors.textOnPrimary : Colors.textOnBackground
                        elide: Text.ElideRight
                    }

                    StyledText {
                        Layout.fillWidth: true
                        visible: text !== ""
                        text: row.modelData.genericName || row.modelData.comment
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
}
