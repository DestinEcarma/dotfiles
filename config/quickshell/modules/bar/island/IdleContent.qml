import QtQuick

import qs.config
import qs.components
import qs.services
import qs.modules.bar.components

Item {
    implicitWidth: 120
    implicitHeight: Config.barHeight

    Clock {
        anchors.centerIn: parent
    }
}
