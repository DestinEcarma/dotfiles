import QtQuick
import QtQuick.Layouts

import qs.config
import qs.components
import qs.modules.bar.components
import qs.modules.bar.island.panels

Item {
    id: root

    implicitWidth: 400
    implicitHeight: loader.item?.implicitHeight ?? 0

    Item {
        anchors.fill: parent

        Loader {
            id: loader
            anchors.fill: parent
            sourceComponent: defaultPanelComp
        }
    }

    Component {
        id: defaultPanelComp

        DefaultPanel {
            implicitWidth: root.implicitWidth
            onNetworkRequested: loader.sourceComponent = networkPanelComp
            onBluetoothRequested: loader.sourceComponent = bluetoothPanelComp
            onAudioRequested: loader.sourceComponent = audioPanelComp
        }
    }

    Component {
        id: networkPanelComp

        NetworkPanel {
            implicitWidth: root.implicitWidth
            onBackRequested: loader.sourceComponent = defaultPanelComp
        }
    }

    Component {
        id: bluetoothPanelComp

        BluetoothPanel {
            implicitWidth: root.implicitWidth
            onBackRequested: loader.sourceComponent = defaultPanelComp
        }
    }

    Component {
        id: audioPanelComp

        AudioPanel {
            implicitWidth: root.implicitWidth
            onBackRequested: loader.sourceComponent = defaultPanelComp
        }
    }
}
