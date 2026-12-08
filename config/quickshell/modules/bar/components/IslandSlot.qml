import QtQuick

QtObject {
    required property string key

    property int priority: 0
    property bool temporary: false
    property bool modal: false
    property bool allowsModal: true
    property bool hoverKeepsOpen: false
    property bool warm: false
    property Component content
    property Loader item: null
}
