import QtQuick
import QtQuick.Controls

import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland

import qs.config
import qs.services
import qs.components

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: win

        required property ShellScreen modelData
        readonly property HyprlandMonitor hyprMonitor: Hyprland.monitorFor(modelData)

        readonly property string specialName: hyprMonitor?.lastIpcObject?.specialWorkspace?.name ?? ""
        readonly property HyprlandWorkspace specialWorkspace: Hyprland.workspaces.values.find(ws => ws.name === specialName) ?? null

        readonly property HyprlandWorkspace visibleWorkspace: specialWorkspace ?? hyprMonitor?.activeWorkspace ?? null
        readonly property bool fullscreen: visibleWorkspace?.toplevels.values.some(t => t.wayland?.fullscreen) ?? false

        property real reveal: island.open ? 1 : 0

        Connections {
            target: Hyprland

            function onRawEvent(event) {
                if (event.name === "activespecial")
                    Hyprland.refreshMonitors();
            }
        }

        Component.onCompleted: Hyprland.refreshMonitors()

        screen: modelData

        anchors {
            top: true
            left: true
            right: true
            bottom: true
        }

        WlrLayershell.exclusionMode: ExclusionMode.Ignore
        WlrLayershell.keyboardFocus: island.exclusive ? WlrKeyboardFocus.Exclusive : win.fullscreen ? WlrKeyboardFocus.None : WlrKeyboardFocus.OnDemand
        WlrLayershell.layer: WlrLayer.Overlay
        color: "transparent"

        mask: win.fullscreen && !island.open ? emptyRegion : regions

        Region {
            id: emptyRegion
        }

        Region {
            id: regions
            regions: [
                Region {
                    x: bar.x + centerContent.x + island.x
                    y: bar.y + centerContent.y + island.y
                    width: island.implicitWidth
                    height: island.implicitHeight
                },
                Region {
                    item: workspaces
                },
                Region {
                    item: systray
                },
                Region {
                    item: powerButton
                },
                Region {
                    item: ramUsage
                },
                Region {
                    item: cpuUsage
                },
                Region {
                    item: cpuTemp
                }
            ]
        }

        Item {
            id: bar
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: Config.barMargin
            visible: !win.fullscreen || win.reveal > 0
            opacity: win.fullscreen ? win.reveal : 1

            Row {
                id: leftContent
                spacing: Config.barMargin
                anchors.top: parent.top

                Workspaces {
                    id: workspaces
                }

                Systray {
                    id: systray
                }
            }

            Row {
                id: centerContent
                anchors.top: parent.top
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: Config.barMargin

                Island {
                    id: island
                }
            }

            Row {
                id: rightContent
                anchors.top: parent.top
                anchors.right: parent.right
                spacing: Config.barMargin

                CpuTemp {
                    id: cpuTemp
                }

                CpuUsage {
                    id: cpuUsage
                }

                RamUsage {
                    id: ramUsage
                }

                PowerButton {
                    id: powerButton
                }
            }
        }

        Behavior on reveal {
            enabled: !GameMode.enabled
            Anim {}
        }
    }
}
