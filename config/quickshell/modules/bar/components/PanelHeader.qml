import QtQuick
import QtQuick.Layouts

import qs.config
import qs.components

RowLayout {
    id: root

    property string title: ""
    property bool showBack: true
    signal backRequested

    default property alias trailing: trailingRow.data

    spacing: Config.spacingM

    IconButton {
        visible: root.showBack
        nudgeX: -2
        nudgeY: 1
        text: "arrow_back_ios_new"
        tapHandler.onTapped: root.backRequested()
    }

    StyledText {
        text: root.title
        font.bold: true
        font.pixelSize: Config.fontSizeL
        Layout.fillWidth: true
    }

    RowLayout {
        id: trailingRow
        spacing: Config.spacingM
    }
}
