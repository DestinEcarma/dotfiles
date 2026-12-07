import QtQuick
import QtQuick.Layouts

import qs.config
import qs.components
import qs.services
import qs.modules.bar.island.launcher

Item {
    id: root

    readonly property var modes: [apps, calc, clipboard]
    readonly property var mode: modes.find(m => m.key === Launcher.mode) ?? apps

    property bool navigated: false

    implicitWidth: mode.wantedWidth
    implicitHeight: column.implicitHeight

    AppsMode {
        id: apps
    }
    CalcMode {
        id: calc
    }
    ClipboardMode {
        id: clipboard
    }
    // WallpaperMode { id: wallpaper }

    function move(dir) {
        if (dir === "up" && mode.defaultIndex === -1 && list.currentIndex <= 0) {
            list.currentIndex = -1;
            return;
        }

        if (dir === "down" || dir === "right")
            list.incrementCurrentIndex();
        else
            list.decrementCurrentIndex();
    }

    function reset() {
        input.text = "";
        navigated = false;
        list.currentIndex = mode.defaultIndex;
        input.forceActiveFocus();
    }

    Connections {
        target: Launcher

        function onOpened() {
            root.reset();
        }
    }

    Binding {
        target: root.mode
        property: "currentIndex"
        value: list.currentIndex
    }

    Component.onCompleted: input.forceActiveFocus()

    ColumnLayout {
        id: column
        width: parent.width
        spacing: Config.spacingS

        StyledRect {
            Layout.fillWidth: true
            implicitHeight: 40
            radius: Config.radiusM

            StyledTextField {
                id: input
                anchors.fill: parent
                verticalAlignment: TextInput.AlignVCenter
                placeholderText: root.mode.placeholder
                clip: true

                Connections {
                    target: Launcher

                    function onOpened() {
                        root.reset();
                    }

                    function onQueryChanged() {
                        if (input.text !== Launcher.query)
                            input.text = Launcher.query;
                    }
                }

                onTextChanged: {
                    const m = root.modes.find(m => m.prefix && text.startsWith(m.prefix));

                    if (m && m !== root.mode) {
                        Launcher.mode = m.key;
                        text = text.slice(m.prefix.length);
                        return;
                    }

                    Launcher.query = text;
                    root.navigated = false;
                    list.currentIndex = root.mode.defaultIndex;
                }

                onAccepted: root.mode.accept(list.currentIndex)

                Keys.onPressed: event => {
                    if (root.mode.handleKey(event, list.currentIndex)) {
                        event.accepted = true;
                        return;
                    }

                    const ctrl = event.modifiers & Qt.ControlModifier;

                    if (event.key === Qt.Key_Escape)
                        Launcher.close();
                    else if (event.key === Qt.Key_Backspace && text === "" && Launcher.mode !== "apps")
                        Launcher.mode = "apps";
                    else if (event.key === Qt.Key_Down || (ctrl && (event.key === Qt.Key_J || event.key === Qt.Key_N)))
                        root.move("down");
                    else if (event.key === Qt.Key_Up || (ctrl && (event.key === Qt.Key_K || event.key === Qt.Key_P)))
                        root.move("up");
                    else
                        return;

                    event.accepted = true;
                }
            }
        }

        Loader {
            Layout.fillWidth: true
            active: root.mode.header !== null
            visible: active
            sourceComponent: root.mode.header
        }

        Item {
            Layout.fillWidth: true
            implicitHeight: root.mode.wantedHeight
            visible: list.count > 0

            ListView {
                id: list
                anchors.fill: parent
                clip: true
                model: root.mode.results
                delegate: root.mode.delegate
                keyNavigationEnabled: false
                boundsBehavior: Flickable.StopAtBounds
                onCountChanged: currentIndex = root.navigated ? Math.min(currentIndex, count - 1) : Math.min(root.mode.defaultIndex, count - 1)
            }
        }

        StyledText {
            visible: root.mode.results.length === 0
            Layout.alignment: Qt.AlignCenter
            padding: Config.spacingL
            text: root.mode.emptyText
            color: Colors.textOnSurfaceVariant
        }
    }
}
