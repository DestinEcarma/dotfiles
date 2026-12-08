import QtQuick
import QtQuick.Layouts

import qs.config
import qs.components
import qs.services
import qs.modules.bar.components

CardColumn {
    id: root

    property string message: ""
    property string supplementary: ""
    property bool supplementaryIsError: false
    property string inputPrompt: ""
    property bool responseVisible: false

    readonly property bool hasFlow: PolkitAgent.flow !== null
    readonly property bool hasSupplementary: supplementary !== ""

    function accept() {
        if (!PolkitAgent.flow)
            return;
        PolkitAgent.flow.submit(entryField.text);
        entryField.clear();
    }

    function reject() {
        PolkitAgent.flow?.cancelAuthenticationRequest();
    }

    function focusInput() {
        entryField.forceActiveFocus();
    }

    width: 384
    margins: Config.spacingS
    color: Colors.surfaceContainerLow
    radius: Config.radiusM

    Keys.onEscapePressed: reject()
    Keys.onReturnPressed: accept()
    Keys.onEnterPressed: accept()

    Binding {
        target: root
        property: "message"
        value: PolkitAgent.flow?.message ?? ""
        when: root.hasFlow
        restoreMode: Binding.RestoreNone
    }

    Binding {
        target: root
        property: "supplementary"
        value: PolkitAgent.flow?.supplementaryMessage ?? ""
        when: root.hasFlow
        restoreMode: Binding.RestoreNone
    }

    Binding {
        target: root
        property: "supplementaryIsError"
        value: PolkitAgent.flow?.supplementaryIsError ?? false
        when: root.hasFlow
        restoreMode: Binding.RestoreNone
    }

    Binding {
        target: root
        property: "inputPrompt"
        value: PolkitAgent.flow?.inputPrompt ?? ""
        when: root.hasFlow
        restoreMode: Binding.RestoreNone
    }

    Binding {
        target: root
        property: "responseVisible"
        value: PolkitAgent.flow?.responseVisible ?? false
        when: root.hasFlow
        restoreMode: Binding.RestoreNone
    }

    Connections {
        target: PolkitAgent

        function onFlowChanged() {
            if (PolkitAgent.flow) {
                entryField.clear();
                Qt.callLater(root.focusInput);
            }
        }
    }

    Connections {
        target: PolkitAgent.flow

        function onFailedChanged() {
            entryField.clear();
            Qt.callLater(root.focusInput);
        }
    }

    PromptActions {
        showAccept: true
        acceptEnabled: root.hasFlow
        onCloseRequested: root.reject()
        onAcceptRequested: root.accept()
    }

    PromptHeading {
        title: "Authentication required"
        message: root.message
    }

    StyledText {
        visible: root.hasSupplementary
        Layout.fillWidth: true
        wrapMode: Text.Wrap
        horizontalAlignment: Text.AlignHCenter
        text: root.supplementary
        font.pixelSize: Config.fontSizeXS
        color: root.supplementaryIsError ? Colors.error : Colors.textOnSurface
    }

    StyledTextField {
        id: entryField
        Layout.fillWidth: true
        echoMode: root.responseVisible ? TextInput.Normal : TextInput.Password
        color: Colors.textOnSurface
        font.pixelSize: Config.fontSizeXS
        onAccepted: root.accept()
        Keys.onEscapePressed: root.reject()
    }

    Component.onCompleted: Qt.callLater(focusInput)
}
