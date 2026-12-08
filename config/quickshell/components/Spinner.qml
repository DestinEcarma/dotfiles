import QtQuick

import qs.config

IconText {
    id: root
    text: "progress_activity"
    font.pixelSize: Config.iconSizeXS
    color: Colors.textOnSurfaceVariant

    RotationAnimator on rotation {
        from: 0
        to: 360
        duration: 1000
        loops: Animation.Infinite
        running: root.visible
    }
}
