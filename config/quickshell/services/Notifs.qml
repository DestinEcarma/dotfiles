pragma Singleton

import QtQuick

import Quickshell
import Quickshell.Services.Notifications

Singleton {
    id: root

    property var popups: []

    function showPopup(notif: Notification) {
        root.popups = [notif, ...root.popups];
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
        inlineReplySupported: true
        persistenceSupported: true

        onNotification: notif => {
            notif.tracked = true;

            // TODO: Ignore when on DND
            if (GameMode.enabled)
                return;

            root.showPopup(notif);
            notif.closed.connect(() => root.hidePopup(notif));
        }
    }
}
