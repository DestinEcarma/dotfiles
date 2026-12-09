pragma Singleton

import QtQuick

import Quickshell
import Quickshell.Services.Notifications

Singleton {
    id: root

    property bool doNotDisturb: false

    property var popups: []
    readonly property list<Notification> history: server.trackedNotifications.values

    property var timestamps: ({})

    function timeOf(notif) {
        return root.timestamps[notif.id] ?? Date.now();
    }

    function showPopup(notif) {
        root.popups = [notif, ...root.popups];
    }

    function hidePopup(notif) {
        root.popups = root.popups.filter(p => p !== notif);
    }

    function dismissAll() {
        const all = root.history.slice();

        for (const n of all)
            n.dismiss();
    }

    NotificationServer {
        id: server

        keepOnReload: false
        actionsSupported: true
        bodyHyperlinksSupported: true
        bodyImagesSupported: true
        bodyMarkupSupported: true
        imageSupported: true
        inlineReplySupported: true
        persistenceSupported: true

        onNotification: notif => {
            notif.tracked = true;

            const t = Object.assign({}, root.timestamps);
            t[notif.id] = Date.now();
            root.timestamps = t;

            notif.closed.connect(() => {
                root.hidePopup(notif);
                const c = Object.assign({}, root.timestamps);
                delete c[notif.id];
                root.timestamps = c;
            });

            if (GameMode.enabled || root.doNotDisturb)
                return;

            root.showPopup(notif);
        }
    }
}
