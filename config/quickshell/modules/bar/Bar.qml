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

        screen: modelData

        anchors {
            top: true
            left: true
            right: true
            bottom: true
        }

        WlrLayershell.exclusionMode: ExclusionMode.Ignore
        WlrLayershell.keyboardFocus: island.exclusive ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.OnDemand
        WlrLayershell.layer: WlrLayer.Top
        color: "transparent"
        surfaceFormat.opaque: false

        mask: Region {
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
    }
}
