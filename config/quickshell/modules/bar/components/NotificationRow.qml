import QtQuick
import QtQuick.Layouts

import Quickshell.Services.Notifications

import qs.config
import qs.components
import qs.services

RowLayout {
    id: root

    required property Notification notif
    property bool compact: false

    spacing: Config.spacingS

    Image {
        readonly property int size: root.compact ? 28 : 48
        visible: status === Image.Ready
        source: root.notif?.image ?? ""
        sourceSize: Qt.size(size * 2, size * 2)
        Layout.preferredWidth: size
        Layout.preferredHeight: size
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 2

        StyledText {
            text: root.notif?.summary ?? ""
            font.bold: true
            color: "white"
            elide: Text.ElideRight
            Layout.fillWidth: true
        }

        StyledText {
            text: root.notif?.body ?? ""
            color: "white"
            opacity: 0.8
            wrapMode: Text.Wrap
            maximumLineCount: root.compact ? 1 : 3
            elide: Text.ElideRight
            Layout.fillWidth: true
        }

        RowLayout {
            visible: opacity > 0
            opacity: !root.compact && (root.notif?.actions?.length ?? 0) > 0 ? 1 : 0

            Repeater {
                model: root.notif?.actions ?? []
                delegate: Text {
                    required property var modelData
                    text: modelData.text
                    color: "white"
                    TapHandler {
                        onTapped: {
                            modelData.invoke();
                            Notifications.dismissPopup(root.notif);
                        }
                    }
                }
            }

            Behavior on opacity {
                enabled: !GameMode.enabled
                Anim {}
            }
        }
    }
}
