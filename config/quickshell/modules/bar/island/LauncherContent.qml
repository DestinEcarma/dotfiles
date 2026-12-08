import QtQuick
import QtQuick.Layouts

import Quickshell

import qs.config
import qs.components
import qs.services
import qs.modules.bar.island.launcher

Item {
    id: root

    readonly property var modes: [apps, calc, clipboard, wallpaper]
    readonly property var mode: modes.find(m => m.key === Launcher.mode) ?? apps
    readonly property var view: mode.layout === "list" ? list : carousel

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
    WallpaperMode {
        id: wallpaper
    }

    function move(dir) {
        if (view === carousel) {
            if (dir === "down" || dir === "right")
                carousel.incrementCurrentIndex();
            else
                carousel.decrementCurrentIndex();

            return;
        }

        if (view === list) {
            if (dir === "up" && mode.defaultIndex === -1 && list.currentIndex <= 0) {
                list.currentIndex = -1;
                return;
            }

            if (dir === "down" || dir === "right")
                list.incrementCurrentIndex();
            else
                list.decrementCurrentIndex();
        }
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

                onAccepted: root.mode.accept(root.view.currentIndex)

                Keys.onPressed: event => {
                    if (root.mode.handleKey(event, root.view.currentIndex)) {
                        event.accepted = true;
                        return;
                    }

                    const ctrl = event.modifiers & Qt.ControlModifier;

                    if (event.key === Qt.Key_Escape)
                        Launcher.close();
                    else if (event.key === Qt.Key_Backspace && text === "" && Launcher.mode !== "apps")
                        Launcher.mode = "apps";
                    else if (root.view === carousel && event.key === Qt.Key_Right)
                        root.move("right");
                    else if (root.view === carousel && event.key === Qt.Key_Left)
                        root.move("left");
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
            visible: root.view.count > 0

            ListView {
                id: list
                anchors.fill: parent
                visible: count > 0
                clip: true

                model: ScriptModel {
                    values: root.view === list ? root.mode.results : []
                }

                delegate: root.mode.delegate
                keyNavigationEnabled: false
                boundsBehavior: Flickable.StopAtBounds
                onCountChanged: if (currentIndex >= 0 && count > 0)
                    currentIndex = Math.min(currentIndex, count - 1)
                else
                    currentIndex = Math.min(root.mode.defaultIndex, count - 1)
            }

            PathView {
                id: carousel
                anchors.fill: parent
                visible: count > 0
                model: root.view === carousel ? root.mode.results : null
                delegate: root.mode.delegate
                interactive: false

                pathItemCount: Math.min(count, root.mode.visibleCount)
                preferredHighlightBegin: 0.5
                preferredHighlightEnd: 0.5
                highlightRangeMode: PathView.StrictlyEnforceRange
                highlightMoveDuration: 250

                onCountChanged: currentIndex = root.navigated ? Math.min(currentIndex, count - 1) : Math.min(root.mode.defaultIndex, count - 1)

                path: Path {
                    startX: 0
                    startY: carousel.height / 2

                    PathAttribute {
                        name: "fade"
                        value: 0
                    }
                    PathLine {
                        x: carousel.width * 0.1
                        y: carousel.height / 2
                    }
                    PathAttribute {
                        name: "fade"
                        value: 1
                    }
                    PathLine {
                        x: carousel.width * 0.9
                        y: carousel.height / 2
                    }
                    PathAttribute {
                        name: "fade"
                        value: 1
                    }
                    PathLine {
                        x: carousel.width
                        y: carousel.height / 2
                    }
                    PathAttribute {
                        name: "fade"
                        value: 0
                    }
                }
            }

            WheelHandler {
                property real acc: 0

                enabled: root.view === carousel
                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad

                onWheel: event => {
                    acc += event.angleDelta.y || event.angleDelta.x;

                    while (Math.abs(acc) >= 120) {
                        root.move(acc < 0 ? "right" : "left");
                        acc += acc < 0 ? 120 : -120;
                    }
                }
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
