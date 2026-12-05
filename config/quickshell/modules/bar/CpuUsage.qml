import QtQuick

import qs.services
import qs.modules.bar.components

ResourceWidget {
    icon: "speed"
    value: SystemUsage.cpuPerc
    detailText: Math.round(SystemUsage.cpuPerc * 100) + "%"
}
