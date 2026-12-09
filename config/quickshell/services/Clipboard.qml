pragma Singleton

import QtQuick

import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string cacheDir: Quickshell.cachePath("launcher/clipboard")
    readonly property var cachedSet: ({})

    property var entries: []
    property bool available: true
    property bool pruned: false

    // ---------- list ----------

    function parse(out) {
        const list = [];

        for (const line of out.split("\n")) {
            const tab = line.indexOf("\t");

            if (tab < 1)
                continue;

            const id = line.slice(0, tab);
            const text = line.slice(tab + 1);
            const m = text.match(/^\[\[ binary data (.+) (\S+) (\d+)x(\d+) \]\]$/);

            list.push({
                id,
                raw: line,
                text,
                isImage: !!m,
                size: m ? m[1] : "",
                format: m ? m[2] : "",
                width: m ? +m[3] : 0,
                height: m ? +m[4] : 0,
                file: m ? cacheDir + "/" + id + "." + m[2] : "",
                hay: (m ? "image " + m[2] + " " + m[3] + "x" + m[4] + " " + m[1] : text).toLowerCase()
            });
        }

        entries = list;

        if (!pruned) {
            // NOTE: No need to reset, do this once every new shell
            pruned = true;
            prune();
        }
    }

    function refresh() {
        if (!listProc.running)
            listProc.running = true;
    }

    function search(query) {
        const words = query.trim().toLowerCase().split(/\s+/).filter(w => w !== "");

        if (words.length === 0)
            return entries;

        return entries.filter(e => words.every(w => e.hay.includes(w)));
    }

    // ---------- actions ----------

    function copy(entry) {
        Quickshell.execDetached(["sh", "-c", 'cliphist decode "$1" | wl-copy', "sh", entry.id]);
    }

    function remove(entry) {
        entries = entries.filter(e => e.id !== entry.id);

        Quickshell.execDetached(["sh", "-c", 'printf "%s\\n" "$1" | cliphist delete; rm -f -- "$2"/"$3".*', "sh", entry.raw, cacheDir, entry.id]);
    }

    function wipe() {
        entries = [];
        Quickshell.execDetached(["sh", "-c", 'cliphist wipe; rm -rf -- "$1"/*', "sh", cacheDir]);
    }

    // ---------- image cache ----------

    function thumbCommand(entry) {
        return ["sh", "-c", 'mkdir -p "${2%/*}" && { [ -s "$2" ] || { cliphist decode "$1" > "$2.tmp" && mv "$2.tmp" "$2"; }; }', "sh", entry.id, entry.file];
    }

    function markCached(id) {
        cachedSet[id] = true;
    }

    function prune() {
        if (pruneProc.running)
            return;

        pruneProc.command = ["sh", "-c", 'cd "$1" 2>/dev/null || exit 0; shift; for f in *; do [ -e "$f" ] || continue; id=${f%%.*}; case " $* " in *" $id "*) ;; *) rm -f -- "$f";; esac; done', "sh", cacheDir].concat(entries.map(e => e.id));
        pruneProc.running = true;
    }

    // ---------- plumbing ----------

    Process {
        id: listProc
        command: ["cliphist", "list"]

        stdout: StdioCollector {
            onStreamFinished: root.parse(text)
        }
    }

    Process {
        id: pruneProc
    }

    Process {
        running: true
        command: ["sh", "-c", "command -v cliphist"]

        stdout: StdioCollector {
            onStreamFinished: root.available = text.trim() !== ""
        }
    }
}
