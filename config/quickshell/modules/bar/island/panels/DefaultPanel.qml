import QtQuick
import QtQuick.Layouts

import qs.config
import qs.components
import qs.modules.bar.components

Item {
    id: root

    signal networkRequested
    signal bluetoothRequested
    signal audioRequested

    implicitHeight: contentColumn.implicitHeight

    ColumnLayout {
        id: contentColumn
        width: parent.width
        spacing: Config.spacingM

        RowLayout {
            spacing: Config.spacingM

            Network {
                onActivated: root.networkRequested()
            }

            Bluetooth {
                onActivated: root.bluetoothRequested()
            }
        }

        Brightness {}

        Volume {
            onActivated: root.audioRequested()
        }

        MediaPlayer {}
        NotifCenter {}
    }
}
