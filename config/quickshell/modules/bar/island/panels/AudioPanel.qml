import QtQuick
import QtQuick.Layouts

import Quickshell
import Quickshell.Services.Pipewire

import qs.config
import qs.components
import qs.utils
import qs.services
import qs.modules.bar.components

Item {
    id: root

    signal backRequested

    function byDevice(a, b) {
        return AudioHelper.deviceLabel(a).localeCompare(AudioHelper.deviceLabel(b), undefined, {
            sensitivity: "base"
        });
    }

    function byApp(a, b) {
        return AudioHelper.appLabel(a).localeCompare(AudioHelper.appLabel(b), undefined, {
            sensitivity: "base"
        }) || a.id - b.id;
    }

    readonly property var partitioned: {
        const outputs = [];
        const inputs = [];
        const apps = [];

        for (const node of (Pipewire.nodes?.values ?? [])) {
            if (!node.audio)
                continue;

            if (node.isStream) {
                if (node.isSink)
                    apps.push(node);
            } else if (node.isSink) {
                outputs.push(node);
            } else {
                inputs.push(node);
            }
        }

        outputs.sort(byDevice);
        inputs.sort(byDevice);
        apps.sort(byApp);

        return {
            outputs,
            inputs,
            apps
        };
    }

    readonly property var outputs: partitioned.outputs
    readonly property var inputs: partitioned.inputs
    readonly property var apps: partitioned.apps

    readonly property string statusText: outputs.length === 0 && inputs.length === 0 ? "No audio devices found" : ""

    implicitHeight: columnContent.implicitHeight

    component DeviceList: ListView {
        id: list

        property var devices: []
        property bool isInput: false
        property real maxHeight: 131

        signal chosen

        Layout.fillWidth: true
        implicitHeight: Math.min(contentHeight, maxHeight)
        interactive: contentHeight > maxHeight
        clip: true
        spacing: Config.spacingXS

        model: ScriptModel {
            values: list.devices
        }

        delegate: AudioDeviceItem {
            isInput: list.isInput
            onChosen: list.chosen()
        }
    }

    component DeviceSection: ColumnLayout {
        id: section

        property string title
        property bool isInput: false
        property PwNode current: null
        property var devices: []
        property bool expanded: false

        readonly property bool canExpand: devices.length > 1

        Layout.fillWidth: true
        spacing: Config.spacingM

        ColumnLayout {
            spacing: Config.spacingXS

            RowLayout {
                spacing: Config.spacingXS

                StyledText {
                    text: section.title
                    font.bold: true
                    color: Colors.textOnSurfaceVariant
                    leftPadding: Config.spacingS
                }

                StyledText {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignRight
                    text: AudioHelper.deviceLabel(section.current)
                    elide: Text.ElideRight
                    font.pixelSize: Config.fontSizeS
                    color: Colors.textOnSurfaceVariant
                    rightPadding: section.devices.length === 1 ? Config.spacingS : 0
                }

                IconText {
                    visible: section.canExpand
                    text: "expand_more"
                    font.pixelSize: Config.iconSizeXS
                    color: Colors.textOnSurfaceVariant
                    opacity: 0.6
                    rotation: section.expanded ? 180 : 0

                    Behavior on rotation {
                        enabled: !GameMode.enabled

                        Anim {
                            easing: Config.easingStandard
                        }
                    }
                }

                HoverHandler {
                    enabled: section.canExpand
                    cursorShape: Qt.PointingHandCursor
                }

                TapHandler {
                    enabled: section.canExpand
                    onTapped: section.expanded = !section.expanded
                }
            }

            AudioSlider {
                node: section.current
                isInput: section.isInput
                icon: section.isInput ? "graphic_eq" : "speaker"
                showMute: true
            }
        }

        DeviceList {
            visible: section.expanded && section.canExpand
            devices: section.devices
            isInput: section.isInput
            onChosen: section.expanded = false
        }
    }

    component AppList: ListView {
        id: appList

        property var apps: []
        property real maxHeight: 220

        Layout.fillWidth: true
        implicitHeight: Math.min(contentHeight, maxHeight)
        interactive: contentHeight > maxHeight
        clip: true
        spacing: Config.spacingXS

        model: ScriptModel {
            values: appList.apps
        }

        delegate: AppVolumeItem {}
    }

    ColumnLayout {
        id: columnContent
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: Config.spacingM

        PanelHeader {
            title: "Audio"
            onBackRequested: root.backRequested()
        }

        StyledText {
            visible: root.statusText !== ""
            text: root.statusText
            font.pixelSize: Config.fontSizeS
            color: Colors.textOnSurfaceVariant
            Layout.alignment: Qt.AlignHCenter
        }

        DeviceSection {
            visible: root.outputs.length > 0
            title: "Output"
            current: Pipewire.defaultAudioSink
            devices: root.outputs
        }

        DeviceSection {
            visible: root.inputs.length > 0
            title: "Input"
            isInput: true
            current: Pipewire.defaultAudioSource
            devices: root.inputs
        }

        ColumnLayout {
            visible: root.outputs.length > 0
            spacing: Config.spacingXS

            StyledText {
                text: "Applications"
                font.bold: true
                color: Colors.textOnSurfaceVariant
                leftPadding: Config.spacingS
            }

            AppList {
                visible: root.apps.length > 0
                apps: root.apps
            }
        }

        StyledText {
            visible: root.apps.length === 0
            text: "Nothing is playing audio"
            font.pixelSize: Config.fontSizeS
            color: Colors.textOnSurfaceVariant
            Layout.alignment: Qt.AlignHCenter
        }
    }
}
