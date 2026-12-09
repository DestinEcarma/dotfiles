pragma Singleton

import QtQuick

import Quickshell
import Quickshell.Io

import qs.config

Singleton {
    id: root

    readonly property real halfLifeDays: 14
    readonly property var all: DesktopEntries.applications.values.filter(e => !e.noDisplay)

    readonly property var index: all.map(e => {
        const name = (e.name ?? "").toLowerCase();
        return {
            e,
            name,
            words: name.split(/[\s\-_.]+/),
            extra: [e.genericName ?? "", ...(e.keywords ?? [])].join(" ").toLowerCase(),
            comment: (e.comment ?? "").toLowerCase()
        };
    })

    function frecency(usage, id, now) {
        const u = usage[id];
        return u ? u.count * Math.pow(0.5, (now - u.last) / 86400000 / halfLifeDays) : 0;
    }

    function matchScore(r, q) {
        if (r.name === q)
            return 100;
        if (r.name.startsWith(q))
            return 80;
        if (r.words.some(w => w.startsWith(q)))
            return 60;
        if (r.name.includes(q))
            return 40;
        if (r.extra.includes(q))
            return 20;
        if (r.comment.includes(q))
            return 10;
        return 0;
    }

    function search(query) {
        const q = query.trim().toLowerCase();
        const usage = store.usage;
        const now = Date.now();
        const out = [];

        for (const r of index) {
            const f = frecency(usage, r.e.id, now);
            if (!q) {
                out.push({
                    e: r.e,
                    n: r.name,
                    s: f
                });
                continue;
            }
            const m = matchScore(r, q);
            if (m > 0)
                out.push({
                    e: r.e,
                    n: r.name,
                    s: m + Math.log2(1 + f) * 5
                });
        }

        out.sort((a, b) => b.s - a.s || (a.n < b.n ? -1 : a.n > b.n ? 1 : 0));
        return out.map(r => r.e);
    }

    function record(id) {
        const next = Object.assign({}, store.usage);
        const u = next[id] ?? {
            count: 0,
            last: 0
        };

        next[id] = {
            count: u.count + 1,
            last: Date.now()
        };

        store.usage = next;
    }

    function launch(entry) {
        record(entry.id);

        if (entry.runInTerminal)
            Quickshell.execDetached([Config.terminal, "-e", ...entry.command]);
        else
            entry.execute();
    }

    FileView {
        path: Quickshell.statePath("launcher/usage.json")

        adapter: JsonAdapter {
            id: store
            property var usage: ({})
        }

        onAdapterUpdated: writeAdapter()
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound)
                writeAdapter();
        }
    }
}
