pragma Singleton

import QtQuick
import Qt.labs.folderlistmodel

import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string dir: Quickshell.env("HOME") + "/Pictures/Wallpapers"
    readonly property var imageExtensions: ["jpg", "jpeg", "png", "webp", "bmp"]
    readonly property var videoExtensions: ["mp4", "mkv", "webm", "mov", "gif"]
    readonly property var allExtensions: imageExtensions.concat(videoExtensions)

    property bool restoreOnStart: true
    property var files: []
    readonly property string current: store.current ?? ""

    function commandFor(path) {
        return ["sh", "-c", 'awww img "$1" --transition-type fade --transition-duration 1 && matugen image "$1" --source-color-index 1', "sh", path];
    }

    function urlFor(path) {
        return "file://" + path.split("/").map(encodeURIComponent).join("/");
    }

    function rebuild() {
        const out = [];

        for (let i = 0; i < model.count; i++) {
            const path = model.get(i, "filePath");
            const fileName = model.get(i, "fileName");

            out.push({
                path,
                name: stripExt(fileName),
                rel: fileName.toLowerCase()
            });
        }

        files = out;
    }

    function stripExt(name) {
        const lower = name.toLowerCase();

        for (const ext of allExtensions) {
            const suffix = "." + ext;

            if (lower.endsWith(suffix))
                return name.substring(0, name.length - suffix.length);
        }

        return name;
    }

    function search(query) {
        const words = query.trim().toLowerCase().split(/\s+/).filter(w => w !== "");

        if (words.length === 0)
            return files;

        return files.filter(f => words.every(w => f.rel.includes(w)));
    }

    function set(path) {
        Quickshell.execDetached(commandFor(path));
        store.current = path;
    }

    FolderListModel {
        id: model
        folder: "file://" + root.dir
        nameFilters: root.allExtensions.map(e => "*." + e)
        caseSensitive: false
        showDirs: false
        showFiles: true
        sortField: FolderListModel.Name

        onCountChanged: root.rebuild()
        onStatusChanged: if (status === FolderListModel.Ready)
            root.rebuild()
    }

    FileView {
        path: Quickshell.statePath("launcher/wallpaper.json")

        adapter: JsonAdapter {
            id: store
            property string current: ""
        }

        onLoaded: if (root.restoreOnStart && root.current !== "")
            Quickshell.execDetached(root.commandFor(root.current))

        onAdapterUpdated: writeAdapter()

        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound)
                writeAdapter();
        }
    }
}
