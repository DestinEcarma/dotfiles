pragma Singleton

import QtQuick

import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string dir: Quickshell.env("HOME") + "/Pictures/Wallpapers"
    readonly property string posterDir: Quickshell.cachePath("launcher/posters")

    readonly property var imageExtensions: ["jpg", "jpeg", "png", "webp", "bmp"]
    readonly property var animatedExtensions: ["gif"]
    readonly property var videoExtensions: ["mp4", "mkv", "webm", "mov"]
    readonly property var allExtensions: imageExtensions.concat(animatedExtensions, videoExtensions)

    property bool restoreOnStart: true
    property var files: []
    property int posterGen: 0
    readonly property string current: store.current ?? ""

    function kindOf(path) {
        const ext = path.substring(path.lastIndexOf(".") + 1).toLowerCase();

        if (videoExtensions.includes(ext))
            return "video";
        if (animatedExtensions.includes(ext))
            return "animated";
        return "image";
    }

    function commandFor(path) {
        const script = `
        pkill mpvpaper
        if [ "$2" = video ]; then
            (
                f="\${XDG_CACHE_HOME:-$HOME/.cache}/wallpaper-frame.png"
                ffmpeg -hide_banner -loglevel error -nostdin -y -ss 1 -i "$1" -frames:v 1 "$f" \\
                    && matugen image "$f" --source-color-index 0
            ) &
            exec mpvpaper -o "no-audio loop hwdec=auto" '*' "$1"
        else
            awww img "$1" --transition-type fade --transition-duration 1 \\
                && matugen image "$1" --source-color-index 0
        fi
        `;

        return ["sh", "-c", script, "sh", path, kindOf(path)];
    }

    function urlFor(path) {
        return "file://" + path.split("/").map(encodeURIComponent).join("/");
    }

    function thumbFor(path) {
        return "file://" + posterDir + "/" + Qt.md5(path) + ".jpg";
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

    function posterCommand() {
        const pattern = allExtensions.map(e => `-iname '*.${e}'`).join(" -o ");

        const script = `
        mkdir -p "$1"
        find "$2" -type f \\( ${pattern} \\) -print0 |
        while IFS= read -r -d '' f; do
            h=$(printf %s "$f" | md5sum | cut -d' ' -f1)
            out="$1/$h.jpg"
            [ -s "$out" ] && continue

            case "\${f,,}" in
                ${videoExtensions.map(e => `*.${e}`).join("|")}) seek="-ss 1" ;;
            esac

            nice -n 19 ffmpeg -hide_banner -loglevel error -nostdin -y \\
                $seek -i "$f" -frames:v 1 -vf scale=640:-2 "$out" \\
                || { echo "poster failed: $f" >&2; rm -f "$out"; }
        done
        `;

        return ["bash", "-c", script, "bash", root.posterDir, root.dir];
    }

    Process {
        id: scanner
        command: root.findCommand()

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
                        rel: rel.toLowerCase(),
                        kind: root.kindOf(path)
                    });
                }

                out.sort((a, b) => a.rel < b.rel ? -1 : a.rel > b.rel ? 1 : 0);
                root.files = out;

                if (!posters.running && out.length > 0)
                    posters.running = true;
            }
        }
    }

    Process {
        id: posters
        command: root.posterCommand()

        stdout: SplitParser {
            onRead: data => console.log("[stdout]", data)
        }

        onExited: root.posterGen++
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

        onRunningChanged: if (running)
            root.refresh()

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
