import QtQuick
import QtQuick.Layouts

import Quickshell

import qs.config
import qs.components
import qs.services
import qs.modules.bar.island.launcher

Item {
    id: root

    readonly property list<Base> modes: [apps, calc, clipboard, wallpaper]
    readonly property Base mode: modes.find(m => m.key === Launcher.mode) ?? apps
    readonly property Component view: mode.layout === "list" ? list : carousel

    readonly property bool hasResults: root.mode.results.length > 0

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

    function focusInput() {
        input.forceActiveFocus();
    }

    function move(dir) {
        const v = viewLoader.item;
        if (!v)
            return;

        const forward = dir === "down" || dir === "right";

        if (!forward && mode.layout === "list" && mode.defaultIndex === -1 && v.currentIndex <= 0) {
            v.currentIndex = -1;
            return;
        }

        if (forward)
            v.incrementCurrentIndex();
        else
            v.decrementCurrentIndex();
    }

    function reset() {
        input.text = "";
        input.forceActiveFocus();

        Qt.callLater(() => {
            if (viewLoader.item)
                viewLoader.item.currentIndex = mode.defaultIndex;
        });
    }

    Component.onCompleted: reset()

    ColumnLayout {
        id: column
        width: parent.width
        spacing: Config.spacingS

        StyledTextField {
            id: input
            Layout.fillWidth: true
            topPadding: Config.spacingM
            bottomPadding: Config.spacingM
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
                if (text.length === 1) {
                    const m = root.modes.find(m => m.prefix && text.startsWith(m.prefix));

                    if (m && m !== root.mode) {
                        Launcher.mode = m.key;
                        text = text.slice(m.prefix.length);
                        return;
                    }
                }

                debounce.restart();
            }

            onAccepted: if (viewLoader.item)
                root.mode.accept(viewLoader.item.currentIndex)

            Keys.onPressed: event => {
                const view = viewLoader.item;
                if (view && root.mode.handleKey(event, view.currentIndex)) {
                    event.accepted = true;
                    return;
                }

                const ctrl = event.modifiers & Qt.ControlModifier;
                const carousel = root.mode.layout === "carousel";

                if (event.key === Qt.Key_Escape)
                    Launcher.close();
                else if (event.key === Qt.Key_Backspace && text === "" && Launcher.mode !== "apps")
                    Launcher.mode = "apps";
                else if (carousel && event.key === Qt.Key_Right)
                    root.move("right");
                else if (carousel && event.key === Qt.Key_Left)
                    root.move("left");
                else if (event.key === Qt.Key_Down || (ctrl && (event.key === Qt.Key_J || event.key === Qt.Key_N)))
                    root.move("down");
                else if (event.key === Qt.Key_Up || (ctrl && (event.key === Qt.Key_K || event.key === Qt.Key_P)))
                    root.move("up");
                else
                    return;

                event.accepted = true;
            }

            Timer {
                id: debounce
                interval: 40

                onTriggered: {
                    Launcher.query = input.text;

                    const view = viewLoader.item;
                    if (root.mode.layout !== "list" || view === null || root.mode.defaultIndex < 0)
                        return;

                    const target = input.text === "" ? root.mode.defaultIndex : 0;
                    view.currentIndex = Math.min(target, view.count - 1);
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
            visible: root.hasResults

            Loader {
                id: viewLoader
                anchors.fill: parent
                sourceComponent: root.view
            }

            Component {
                id: list

                ListView {
                    clip: true

                    model: ScriptModel {
                        values: root.mode.results
                        objectProp: root.mode.idProp
                    }

                    delegate: root.mode.delegate
                    keyNavigationEnabled: false
                    boundsBehavior: Flickable.StopAtBounds

                    reuseItems: true
                    cacheBuffer: 0

                    onCountChanged: if (currentIndex >= 0 && count > 0)
                        currentIndex = Math.min(currentIndex, count - 1)
                    else
                        currentIndex = Math.min(root.mode.defaultIndex, count - 1)
                }
            }

            Component {
                id: carousel

                PathView {
                    id: pathView

                    model: ScriptModel {
                        values: root.mode.results
                        objectProp: root.mode.idProp
                    }

                    delegate: root.mode.delegate
                    interactive: false

                    pathItemCount: Math.min(count, root.mode.visibleCount)
                    preferredHighlightBegin: 0.5
                    preferredHighlightEnd: 0.5
                    highlightRangeMode: PathView.StrictlyEnforceRange
                    highlightMoveDuration: 250

                    path: Path {
                        startX: 0
                        startY: pathView.height / 2

                        PathLine {
                            x: pathView.width
                            y: pathView.height / 2
                        }
                    }

                    WheelHandler {
                        property real acc: 0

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
            }
        }

        Loader {
            Layout.alignment: Qt.AlignHCenter
            active: !root.hasResults
            visible: active
            sourceComponent: StyledText {
                padding: Config.spacingL
                text: root.mode.emptyText
                color: Colors.textOnSurfaceVariant
            }
        }

        Loader {
            Layout.fillWidth: true
            active: root.mode.footer !== null && root.hasResults
            visible: active
            sourceComponent: root.mode.footer
        }
    }
}
