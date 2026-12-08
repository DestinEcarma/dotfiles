import QtQuick

import qs.services

QtObject {
    id: base

    default property list<QtObject> data

    property string key
    property string prefix: ""
    property string placeholder: "Search…"
    property string emptyText: "No results"

    property string layout: "list"
    property int visibleCount: 7
    property int defaultIndex: 0
    property int currentIndex: -1
    readonly property var current: currentIndex >= 0 ? (results[currentIndex] ?? null) : null

    readonly property bool active: Launcher.active && Launcher.mode === key
    readonly property string query: Launcher.query

    property var results: []
    property Component delegate
    property Component header: null
    property Component footer: null

    property real wantedWidth: 480
    property real wantedHeight: 0

    function accept(index) {
    }

    function handleKey(event, index) {
        return false;
    }
}
