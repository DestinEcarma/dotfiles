import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import qs.components
import qs.services

StyledSlider {
    id: brightnessSlider

    visible: Brightness.available
    nudgeY: 1

    text: {
        if (Brightness.percent < 15)
            return "brightness_1";
        if (Brightness.percent < 30)
            return "brightness_2";
        if (Brightness.percent < 45)
            return "brightness_3";
        if (Brightness.percent < 60)
            return "brightness_4";
        if (Brightness.percent < 75)
            return "brightness_5";
        if (Brightness.percent < 90)
            return "brightness_6";
        return "brightness_7";
    }

    value: Brightness.percent
    onMoved: Brightness.setPercent(value)
}
