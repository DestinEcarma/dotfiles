import QtQuick
import QtQuick.Layouts

import Quickshell

import qs.config
import qs.components
import qs.services

Base {
    id: root

    key: "calc"
    prefix: "="
    placeholder: "Calculate…"
    emptyText: "No history yet"

    idProp: "id"
    defaultIndex: -1
    results: active ? Calc.history : []

    onActiveChanged: if (!active)
        Calc.evaluate("")

    onQueryChanged: if (active)
        Calc.evaluate(query)

    function accept(index) {
        if (index < 0) {
            Calc.submit();
            return;
        }

        const entry = results[index];

        if (!entry)
            return;

        Calc.copy(entry);
        Launcher.close();
    }

    function handleKey(event, index) {
        if (index < 0)
            return false;

        const ctrl = event.modifiers & Qt.ControlModifier;

        if (ctrl && (event.modifiers & Qt.ShiftModifier) && event.key === Qt.Key_D) {
            Calc.clearHistory();
            return true;
        }

        if (ctrl && event.key === Qt.Key_D) {
            const entry = results[index];

            if (entry)
                Calc.remove(entry);

            return true;
        }

        return false;
    }

    header: Component {
        CardColumn {
            anchors.fill: parent
            anchors.leftMargin: Config.spacingM
            anchors.rightMargin: Config.spacingM
            anchors.verticalCenter: parent.verticalCenter
            spacing: 0

            Item {
                Layout.fillHeight: true
            }

            Caption {
                Layout.fillWidth: true
                visible: Calc.input !== ""
                text: Calc.ready ? Calc.expr : Calc.input
                elide: Text.ElideRight
            }

            StyledText {
                Layout.fillWidth: true

                text: {
                    if (Calc.input === "")
                        return "Type an expression";
                    if (!Calc.ready && Calc.error)
                        return "Can't evaluate";
                    if (!Calc.ready)
                        return "…";

                    return (Calc.approx ? "≈ " : "= ") + Calc.value;
                }

                color: Calc.ready ? Colors.textOnBackground : Colors.textOnSurfaceVariant
                font.pixelSize: Calc.ready ? Config.fontSizeXL : Config.fontSizeM
                font.bold: Calc.ready
                elide: Text.ElideRight
            }

            Item {
                Layout.fillHeight: true
            }
        }
    }

    delegate: Component {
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

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0

                    Caption {
                        Layout.fillWidth: true
                        text: row.modelData.expr
                        color: row.selected ? Colors.textOnPrimary : Colors.textOnSurfaceVariant
                        elide: Text.ElideRight
                    }

                    StyledText {
                        Layout.fillWidth: true
                        text: (row.modelData.approx ? "≈ " : "= ") + row.modelData.value
                        color: row.selected ? Colors.textOnPrimary : Colors.textOnBackground
                        font.bold: true
                        elide: Text.ElideRight
                    }
                }

                Loader {
                    active: !!row.modelData.rate

                    sourceComponent: ColumnLayout {
                        spacing: 0

                        Caption {
                            Layout.alignment: Qt.AlignRight
                            text: row.modelData.rate ?? ""
                            color: row.selected ? Colors.textOnPrimary : Colors.textOnSurfaceVariant
                        }

                        Caption {
                            Layout.alignment: Qt.AlignRight
                            text: row.modelData.date ?? ""
                            color: row.selected ? Colors.textOnPrimary : Colors.textOnSurfaceVariant
                        }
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
        Caption {
            horizontalAlignment: Text.AlignHCenter
            text: "ctrl+d Delete | ctrl+shift+d Clear histroy"
            visible: root.results.length > 0
        }
    }
}
