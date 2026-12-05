import QtQuick
import QtQuick.Effects
import QtQuick.Layouts

import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

import qs.config
import qs.components
import qs.services

PanelWindow {
    id: root

    signal closeRequested

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    WlrLayershell.exclusionMode: ExclusionMode.Ignore
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    WlrLayershell.layer: WlrLayer.Overlay
    color: "#A0000000"

    function close() {
        root.closeRequested();
    }

    BackgroundEffect.blurRegion: Region {
        item: root.contentItem
    }

    StyledRect {
        id: card
        anchors.centerIn: parent
        implicitWidth: grid.implicitWidth + Config.spacingL * 2
        implicitHeight: grid.implicitHeight + Config.spacingL * 2
        radius: Config.radiusL
        color: Colors.surfaceContainerLowest

        focus: true
        Keys.onEscapePressed: root.close()

        MouseArea {
            anchors.fill: parent
        }

        GridLayout {
            id: grid
            anchors.centerIn: parent
            columns: 3
            rowSpacing: Config.spacingL
            columnSpacing: Config.spacingL

            PowerButtonItemList {
                label: "Lock"
                icon: "lock"
                onActivated: {
                    Session.lock();
                    root.close();
                }
            }
            PowerButtonItemList {
                label: "Logout"
                icon: "logout"
                onActivated: {
                    Session.logout();
                    root.close();
                }
            }
            PowerButtonItemList {
                label: "Suspend"
                icon: "pause_circle"
                onActivated: {
                    Session.suspend();
                    root.close();
                }
            }
            PowerButtonItemList {
                label: "Hibernate"
                icon: "bedtime"
                onActivated: {
                    Session.hibernate();
                    root.close();
                }
            }
            PowerButtonItemList {
                label: "Reboot"
                icon: "refresh"
                onActivated: {
                    Session.reboot();
                    root.close();
                }
            }
            PowerButtonItemList {
                label: "Shutdown"
                icon: "power_settings_new"
                primary: "#f38ba8"
                onActivated: {
                    Session.shutdown();
                    root.close();
                }
            }
        }
    }

    TapHandler {
        onTapped: root.close()
    }
}
