import QtQuick
import QtQuick.Layouts

import Quickshell
import Quickshell.Services.Notifications

import qs.config
import qs.components
import qs.services
import qs.modules.bar.components

ColumnLayout {
    id: root

    readonly property int maxPopups: 3
    readonly property int defaultTimeout: 5000
    readonly property int lowTimeout: 3000

    width: 360
    spacing: Config.spacingS

    property date now: new Date()

    Timer {
        running: Notifs.popups.length > 0
        repeat: true
        interval: 15000
        onTriggered: root.now = new Date()
    }

    Repeater {
        model: ScriptModel {
            values: Notifs.popups
        }

        delegate: NotifBase {
            id: popup

            required property int index

            now: root.now
            suppressed: index >= root.maxPopups
            collapsedLines: 1

            readonly property int timeoutMs: {
                if (critical)
                    return 0;

                const t = modelData.expireTimeout * 1000;

                if (t > 0)
                    return t;

                return low ? root.lowTimeout : root.defaultTimeout;
            }

            property real progress: 1

            NumberAnimation on progress {
                from: 1
                to: 0
                duration: Math.max(1, popup.timeoutMs)
                running: popup.timeoutMs > 0 && popup.shown && !popup.suppressed && !popup.closing
                paused: popup.busy
                onFinished: popup.hide()
            }

            onClosed: remove => {
                Notifs.hidePopup(modelData);

                if (remove)
                    modelData.dismiss();
            }

            onSwiped: dismiss()

            StyledRect {
                parent: popup.clippingRect.contentItem
                visible: popup.timeoutMs > 0 && !popup.closing && !popup.suppressed
                anchors.left: parent.left
                anchors.bottom: parent.bottom
                height: 3
                radius: 2
                width: parent.width * popup.progress
                color: popup.accent
                opacity: popup.busy ? 0.5 : 1

                Behavior on opacity {
                    enabled: !GameMode.enabled
                    Anim {}
                }
            }
        }
    }
}
