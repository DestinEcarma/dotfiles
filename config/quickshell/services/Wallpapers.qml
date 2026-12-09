pragma Singleton

import QtQuick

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

    function refresh() {
        scanner.running = false;
        scanner.running = true;
    }

    function findCommand() {
        const args = ["find", root.dir, "-type", "f", "("];

        allExtensions.forEach((ext, i) => {
            if (i > 0)
                args.push("-o");
            args.push("-iname", "*." + ext);
        });

        args.push(")", "-print0");
        return args;
    }

    Process {
        id: scanner
        command: root.findCommand()
        running: true

        stdout: StdioCollector {
            onStreamFinished: {
                const prefix = root.dir + "/";
                const out = [];

                for (const path of text.split("\0")) {
                    if (path === "")
                        continue;

                    const rel = path.startsWith(prefix) ? path.substring(prefix.length) : path;
                    const fileName = rel.substring(rel.lastIndexOf("/") + 1);

                    out.push({
                        path,
                        name: root.stripExt(fileName),
                        rel: rel.toLowerCase()
                    });
                }

                out.sort((a, b) => a.rel.localeCompare(b.rel));
                root.files = out;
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

    Process {
        command: ["inotifywait", "-m", "-r", "-e", "create,delete,moved_to,moved_from", root.dir]
        running: Launcher.mode === "wallpaper" && Launcher.active

        stdout: SplitParser {
            onRead: debounce.restart()
        }
    }

    Timer {
        id: debounce
        interval: 300
        onTriggered: root.refresh()
    }
}
