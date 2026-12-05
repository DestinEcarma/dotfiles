import QtQuick

import qs.services
import qs.modules.bar.components

ResourceWidget {
    icon: "thermostat"
    value: Math.max(0, Math.min(1, (SystemUsage.cpuTemp - 30) / 70))
    detailText: Math.round(SystemUsage.cpuTemp) + "°C"
}
