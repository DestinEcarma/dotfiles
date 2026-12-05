import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import Quickshell

import qs.config
import qs.components

ColumnLayout {
    id: root

    property QsMenuHandle menu: null

    signal itemTriggered

    spacing: 0

    QsMenuOpener {
        id: opener
        menu: root.menu
    }

    Repeater {
        model: opener.children

        delegate: ColumnLayout {
            id: entry

            required property QsMenuEntry modelData

            property bool expanded: false

            readonly property bool hasButton: modelData.buttonType !== QsMenuButtonType.None
            readonly property bool isRadio: modelData.buttonType === QsMenuButtonType.RadioButton
            readonly property bool checked: modelData.checkState === Qt.Checked

            Layout.fillWidth: true
            spacing: 0

            Separator {
                visible: entry.modelData.isSeparator
                Layout.topMargin: Config.spacingXXS
                Layout.bottomMargin: Config.spacingXXS
            }

            ItemDelegate {
                id: row

                visible: !entry.modelData.isSeparator
                Layout.fillWidth: true
                Layout.preferredHeight: Config.fontSizeM + Config.spacingM
                leftPadding: Config.spacingS
                rightPadding: Config.spacingS
                topPadding: 0
                bottomPadding: 0
                hoverEnabled: true
                enabled: entry.modelData.enabled

                background: Rectangle {
                    radius: Config.radiusXS
                    color: row.hovered ? Colors.surfaceContainerHighest : "transparent"
                }

                contentItem: RowLayout {
                    spacing: Config.spacingS

                    IconText {
                        visible: entry.hasButton
                        text: entry.isRadio ? (entry.checked ? "radio_button_checked" : "radio_button_unchecked") : (entry.checked ? "check_box" : "check_box_outline_blank")
                        font.pixelSize: Config.iconSizeS
                        color: row.enabled ? Colors.textOnBackground : Colors.textOnSurfaceVariant
                    }

                    Image {
                        visible: entry.modelData.icon !== ""
                        Layout.preferredWidth: 20
                        Layout.preferredHeight: 20
                        source: entry.modelData.icon
                        sourceSize: Qt.size(20, 20)
                    }

                    StyledText {
                        Layout.fillWidth: true
                        text: entry.modelData.text
                        font.pixelSize: Config.fontSizeS
                        color: row.enabled ? Colors.textOnBackground : Colors.textOnSurfaceVariant
                        elide: Text.ElideRight
                    }

                    IconText {
                        visible: entry.modelData.hasChildren
                        text: entry.expanded ? "expand_less" : "expand_more"
                        font.pixelSize: Config.iconSizeXS
                        opacity: 0.75
                    }
                }

                onClicked: {
                    if (entry.modelData.hasChildren) {
                        entry.expanded = !entry.expanded;
                        return;
                    }

                    entry.modelData.triggered();
                    root.itemTriggered();
                }
            }

            Loader {
                id: submenu

                Layout.fillWidth: true
                Layout.leftMargin: Config.spacingM
                active: entry.expanded
                visible: active
                source: "TrayMenuList.qml"
            }

            Binding {
                target: submenu.item
                property: "menu"
                value: entry.modelData
                when: submenu.item !== null
            }

            Connections {
                target: submenu.item

                function onItemTriggered() {
                    root.itemTriggered();
                }
            }
        }
    }
}
