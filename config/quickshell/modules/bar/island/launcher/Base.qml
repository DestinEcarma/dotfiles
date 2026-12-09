import QtQuick

import qs.services

QtObject {
    id: base

    default property list<QtObject> data

    property string key
    property string prefix: ""
    property string placeholder: "Search…"
    property string emptyText: "No results"

    property string idProp: ""
    property string layout: "list"
    property int visibleCount: 7
    property int defaultIndex: 0

    // NOTE: Closing the launcher still makes it the active mode
    // * It get's unloaded anyway the Loader
    readonly property bool active: (Launcher.active && Launcher.mode === key) || !Launcher.active
    readonly property string query: Launcher.query

    property var results: []
    property Component delegate
    property Component header: null
    property Component footer: null

    property real rowHeight: 60
    property real wantedWidth: 480
    property real wantedHeight: layout === "list" ? Math.min(results.length, visibleCount) * rowHeight : 0

    function accept(index) {
    }

    function handleKey(event, index) {
        return false;
    }
}
