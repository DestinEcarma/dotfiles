import QtQuick
import QtQuick.Layouts

import qs.config
import qs.components

RowLayout {
    id: root

    property string title
    property string subtitle
    property bool checked: false

    signal toggled(bool value)

    Layout.fillWidth: true
    spacing: Config.spacingM

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 0

        StyledText {
            text: root.title
            color: Colors.textOnSurface
        }

        StyledText {
            visible: root.subtitle !== ""
            Layout.fillWidth: true
            text: root.subtitle
            elide: Text.ElideRight
            font.pixelSize: Config.fontSizeS
            color: Colors.textOnSurfaceVariant
        }
    }

    ToggleSwitch {
        id: toggle
        padding: 0
        checked: root.checked

        onToggled: {
            root.toggled(toggle.checked);
            toggle.checked = Qt.binding(() => root.checked);
        }
    }
}
