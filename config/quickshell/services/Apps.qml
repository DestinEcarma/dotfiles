pragma Singleton

import QtQuick

import Quickshell
import Quickshell.Io

import qs.config

Singleton {
    id: root

    readonly property real halfLifeDays: 14
    readonly property var all: DesktopEntries.applications.values.filter(e => !e.noDisplay)

    function frecency(id) {
        const u = store.usage[id];

        if (!u)
            return 0;

        const days = (Date.now() - u.last) / 86400000;

        return u.count * Math.pow(0.5, days / halfLifeDays);
    }

    function matchScore(e, q) {
        const name = (e.name ?? "").toLowerCase();

        if (name === q)
            return 100;
        if (name.startsWith(q))
            return 80;
        if (name.split(/[\s\-_.]+/).some(w => w.startsWith(q)))
            return 60;
        if (name.includes(q))
            return 40;

        const extra = [e.genericName ?? "", ...(e.keywords ?? [])].join(" ").toLowerCase();

        if (extra.includes(q))
            return 20;
        if ((e.comment ?? "").toLowerCase().includes(q))
            return 10;

        return 0;
    }

    function search(query) {
        const q = query.trim().toLowerCase();

        if (!q)
            return all.map(e => ({
                        e,
                        f: frecency(e.id)
                    })).sort((a, b) => b.f - a.f || a.e.name.localeCompare(b.e.name)).map(r => r.e);

        return all.map(e => ({
                    e,
                    m: matchScore(e, q),
                    f: frecency(e.id)
                })).filter(r => r.m > 0).map(r => ({
                    e: r.e,
                    s: r.m + Math.log2(1 + r.f) * 5
                })).sort((a, b) => b.s - a.s).map(r => r.e);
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
