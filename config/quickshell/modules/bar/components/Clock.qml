import QtQuick
import QtQuick.Layouts

import qs.config
import qs.components
import qs.services

RowLayout {
    id: digitalClock
    spacing: 0

    RollingDigit {
        value: Math.floor(Time.hours / 10 % 10)
        font.family: Config.fontFamilyMono
        font.bold: true
    }

    RollingDigit {
        value: Time.hours % 10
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
        value: Math.floor(Time.minutes / 10 % 10)
        font.family: Config.fontFamilyMono
        font.bold: true
    }

    RollingDigit {
        value: Time.minutes % 10
        font.family: Config.fontFamilyMono
        font.bold: true
    }
}
