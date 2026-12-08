import QtQuick
import QtQuick.Layouts

import qs.config
import qs.components
import qs.services
import qs.modules.bar.components

CardColumn {
    id: root

    function accept() {
        Pinentry.submit(entryField.text);
        entryField.clear();
    }
    function reject() {
        Pinentry.cancel();
        entryField.clear();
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

    PromptActions {
        showAccept: true
        onCloseRequested: root.reject()
        onAcceptRequested: root.accept()
    }

    PromptHeading {
        title: "GPG passphrase"
        message: Pinentry.description
    }

    StyledText {
        visible: Pinentry.error !== ""
        text: Pinentry.error
        color: Colors.error
    }

    StyledTextField {
        id: entryField
        Layout.fillWidth: true
        echoMode: TextInput.Password
        onAccepted: root.accept()
    }

    Component.onCompleted: Qt.callLater(focusInput)
}
