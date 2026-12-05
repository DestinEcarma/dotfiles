pragma Singleton

import QtQuick

import Quickshell
import Quickshell.Services.Notifications

Singleton {
    id: root

    readonly property int maxPopups: 4
    property var popups: []

    function showPopup(notif: Notification) {
        root.popups = [notif, ...root.popups].slice(0, root.maxPopups);
    }

    function hidePopup(notif: Notification) {
        root.popups = root.popups.filter(p => p !== notif);
    }

    NotificationServer {
        id: server

        keepOnReload: false
        actionsSupported: true
        bodyHyperlinksSupported: true
        bodyImagesSupported: true
        bodyMarkupSupported: true
        imageSupported: true
        persistenceSupported: true

        onNotification: notif => {
            notif.tracked = true;
            // TODO: Ignore when on DND
            root.showPopup(notif);
            notif.closed.connect(() => root.hidePopup(notif));
        }
    }
}
