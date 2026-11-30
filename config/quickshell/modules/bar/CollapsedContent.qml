import QtQuick
import QtQuick.Layouts

import Quickshell

import qs.config
import qs.components
import qs.modules.components
import qs.services

Item {
    id: root

    property bool osdActive: OsdService.visible

    implicitWidth: 120
    implicitHeight: 30

    RowLayout {
        id: digitalClock
        anchors.centerIn: parent
        visible: !osdActive
        spacing: 0

        SystemClock {
            id: clock
            precision: SystemClock.Minutes
        }

        property int hours: clock.date.getHours()
        property int minutes: clock.date.getMinutes()

        RollingDigit {
            value: Math.floor(root.hours / 10 % 10)
            font.family: Config.fontFamilyMono
            font.bold: true
        }

        RollingDigit {
            value: digitalClock.hours % 10
            font.family: Config.fontFamilyMono
            font.bold: true
        }

        StyledText {
            text: ":"
            font.family: Config.fontFamilyMono
            font.bold: true
            rightPadding: -2
        }

        RollingDigit {
            value: Math.floor(root.minutes / 10 % 10)
            font.family: Config.fontFamilyMono
            font.bold: true
        }

        RollingDigit {
            value: digitalClock.minutes % 10
            font.family: Config.fontFamilyMono
            font.bold: true
        }
    }
}
