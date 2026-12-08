pragma Singleton

import QtQuick

import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string dir: Quickshell.env("HOME") + "/Pictures/Wallpapers"
    readonly property var extensions: ["jpg", "jpeg", "png", "webp", "bmp"]

    property bool restoreOnStart: true
    property var files: []
    readonly property string current: store.current ?? ""

    function commandFor(path) {
        return ["sh", "-c", 'awww img "$1" --transition-type fade --transition-duration 1 && matugen image "$1" --source-color-index 1', "sh", path];
    }

    function urlFor(path) {
        return "file://" + path.split("/").map(encodeURIComponent).join("/");
    }

    function refresh() {
        if (!listProc.running)
            listProc.running = true;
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

    Process {
        id: listProc

        command: ["sh", "-c", 'find -L "$1" -type f \\( ' + root.extensions.map(e => '-iname "*.' + e + '"').join(" -o ") + ' \\) 2>/dev/null | sort', "sh", root.dir]

        stdout: StdioCollector {
            onStreamFinished: {
                root.files = text.split("\n").filter(l => l !== "").map(path => ({
                            path,
                            name: path.slice(path.lastIndexOf("/") + 1).replace(/\.[^.]+$/, ""),
                            rel: path.slice(root.dir.length + 1).toLowerCase()
                        }));
            }
        }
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

    Component.onCompleted: refresh()
}
