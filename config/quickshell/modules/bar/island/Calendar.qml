import QtQuick
import QtQuick.Layouts

import qs.config
import qs.components

Column {
    id: root

    property int firstDay: 0
    property int cell: Config.fontSizeM + Config.spacingS * 2

    property date today: new Date()
    property int monthOffset: 0

    readonly property date month: new Date(today.getFullYear(), today.getMonth() + monthOffset, 1)
    readonly property int leading: (month.getDay() - firstDay + 7) % 7

    spacing: 0

    Timer {
        interval: 60000
        running: true
        repeat: true
        onTriggered: root.today = new Date()
    }

    RowLayout {
        width: parent.width

        IconButton {
            nudgeX: -1
            nudgeY: 1
            Layout.alignment: Qt.AlignLeft
            text: "chevron_left"
            padding: Config.spacingXS
            tapHandler.onTapped: root.monthOffset--
        }

        StyledText {
            Layout.alignment: Qt.AlignCenter
            text: Qt.formatDate(root.month, "MMM yyyy")
            font.bold: true

            HoverHandler {
                cursorShape: Qt.PointingHandCursor
            }

            TapHandler {
                id: tapHandler
                gesturePolicy: TapHandler.ReleaseWithinBounds
                onTapped: root.monthOffset = 0
            }
        }

        IconButton {
            nudgeX: 1
            nudgeY: 1
            Layout.alignment: Qt.AlignRight
            text: "chevron_right"
            padding: Config.spacingXS
            tapHandler.onTapped: root.monthOffset++
        }
    }

    Row {
        Repeater {
            model: 7

            StyledText {
                required property int index

                verticalAlignment: Text.AlignVCenter
                width: root.cell
                height: root.cell
                text: ["S", "M", "T", "W", "T", "F", "S"][(index + root.firstDay) % 7]
                horizontalAlignment: Text.AlignHCenter
            }
        }
    }

    Grid {
        columns: 7

        Repeater {
            model: 42

            StyledRect {
                id: day

                required property int index

                readonly property date value: new Date(root.month.getFullYear(), root.month.getMonth(), index - root.leading + 1)
                readonly property bool inMonth: value.getMonth() === root.month.getMonth()
                readonly property bool isToday: value.toDateString() === root.today.toDateString()

                width: root.cell
                height: root.cell
                radius: width / 2
                color: isToday ? Colors.primary : "transparent"

                StyledText {
                    anchors.centerIn: parent
                    text: day.value.getDate()
                    color: day.isToday ? Colors.textOnPrimary : day.inMonth ? Colors.textOnBackground : Colors.textOnSurfaceVariant
                    opacity: day.inMonth ? 1 : 0.6
                }
            }
        }
    }
}
