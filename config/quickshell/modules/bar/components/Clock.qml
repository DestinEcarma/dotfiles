import QtQuick
import QtQuick.Layouts

import qs.config
import qs.components
import qs.services

RowLayout {
    id: digitalClock
    spacing: 0

    component Digit: RollingDigit {
        font.family: Config.fontFamilyMono
        font.bold: true
    }

    Digit {
        value: Math.floor(Time.hours / 10 % 10)
    }

    Digit {
        value: Time.hours % 10
    }

    StyledText {
        text: ":"
        font.family: Config.fontFamilyMono
        font.bold: true
        rightPadding: -2
    }

    Digit {
        value: Math.floor(Time.minutes / 10 % 10)
    }

    Digit {
        value: Time.minutes % 10
    }
}
