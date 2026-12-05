import QtQuick

import qs.services
import qs.modules.bar.components

ResourceWidget {
    icon: "memory"
    value: SystemUsage.memPerc
    detailText: SystemUsage.kbToGb(SystemUsage.memUsedKb) + " Gib / " + SystemUsage.kbToGb(SystemUsage.memTotalKb) + " Gib"
}
