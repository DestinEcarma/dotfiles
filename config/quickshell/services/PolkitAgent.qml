pragma Singleton

import Quickshell
import Quickshell.Services.Polkit

Singleton {
    id: root

    readonly property bool active: agent.isActive
    readonly property AuthFlow flow: agent.flow

    PolkitAgent {
        id: agent
    }
}
