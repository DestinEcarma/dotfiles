pragma Singleton

import QtQuick

import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property int maxHistory: 100
    readonly property int debounceMs: 50
    readonly property int maxTextLines: 12

    property var extraArgs: []

    property string baseCurrency: "EUR"

    property bool available: true

    property string input: ""
    property string expr: ""
    property string value: ""
    property bool approx: false
    property bool ready: false
    property string text: ""
    property string notes: ""

    readonly property bool error: !ready && text !== ""
    readonly property var history: store.history ?? []

    property int seq: 0
    property var currencyCache: ({})

    property string lastOut: ""

    // ---------- qalc plumbing ----------

    function clean(out) {
        return out.replace(/\x1b\[[0-9;?]*[A-Za-z]/g, "").split("\n").map(l => l.trim()).filter(l => l !== "");
    }

    function qalc(args, callback) {
        return runner.createObject(root, {
            command: ["sh", "-c", 'exec qalc "$@" 2>&1', "qalc"].concat(extraArgs, args),
            callback: callback
        });
    }

    function unitsOf(s) {
        const words = s.replace(/[-+]?\d[\d.,]*(?:[eE][-+]?\d+)?/g, " ").match(/[^\s\d.,+\-*\/^()\[\]=≈<>|!%·×÷:;"']+/g) ?? [];
        return words.filter((w, i) => words.indexOf(w) === i);
    }

    // ---------- live preview ----------

    function clearResult() {
        ready = false;
        expr = "";
        value = "";
        approx = false;
        text = "";
        notes = "";
    }

    function evaluate(raw) {
        input = raw.trim();
        seq++;

        if (input === "") {
            debounce.stop();
            clearResult();
            return;
        }

        debounce.restart();
    }

    function run() {
        const id = ++seq;

        // Don't kill the previous process; just ignore its result.
        qalc([" " + input], out => {
            if (id === seq)
                apply(parseOut(out));
        });
    }

    function parseOut(out) {
        const lines = clean(out);
        const re = /^(.*) (=|≈) (approx\.\s*)?(.+)$/;
        let idx = -1;
        let m = null;

        for (let i = lines.length - 1; i >= 0 && idx < 0; i--) {
            m = lines[i].match(re);

            if (m)
                idx = i;
        }

        if (idx < 0) {
            return {
                ok: false,
                text: lines.slice(0, maxTextLines).join("\n")
            };
        }

        return {
            ok: true,
            expr: m[1],
            approx: m[2] === "≈" || !!m[3],
            value: m[4],
            notes: lines.filter((_, i) => i !== idx).join("\n")
        };
    }

    function apply(r) {
        if (!r.ok) {
            ready = false;
            expr = "";
            value = "";
            approx = false;
            notes = "";
            text = r.text;
            return;
        }

        expr = r.expr;
        approx = r.approx;
        value = r.value;
        notes = r.notes;
        text = "";
        ready = true;
    }

    function submit() {
        const q = input;

        if (q === "")
            return;

        debounce.stop();

        qalc([" " + q], out => {
            const r = parseOut(out);

            if (!r.ok)
                return;

            const entry = {
                id: Date.now(),
                expr: r.expr,
                value: r.value,
                approx: r.approx,
                date: Qt.formatDate(new Date(), "yyyy-MM-dd")
            };

            copy(entry);
            push(entry);
            attachRate(entry);

            if (q === input)
                apply(r);
        });
    }

    // ---------- currency detection (asks qalc, no list) ----------

    function numericOnly(line) {
        const l = line.replace(/^(approx\.|≈)\s*/, "");
        return /\d/.test(l) && unitsOf(l).length === 0;
    }

    function isCurrency(token, callback) {
        if (Object.prototype.hasOwnProperty.call(currencyCache, token)) {
            callback(currencyCache[token]);
            return;
        }

        qalc(["-t", " (1 " + token + ")/(1 " + baseCurrency + ")"], out => {
            const ok = clean(out).some(numericOnly);
            currencyCache[token] = ok;
            callback(ok);
        });
    }

    function filterCurrencies(tokens, callback) {
        if (tokens.length === 0) {
            callback([]);
            return;
        }

        const ok = {};
        let left = tokens.length;

        tokens.forEach(t => isCurrency(t, r => {
                ok[t] = r;

                if (--left === 0)
                    callback(tokens.filter(x => ok[x]));
            }));
    }

    function attachRate(entry) {
        const to = unitsOf(entry.value);

        if (to.length === 0)
            return;

        const from = unitsOf(entry.expr);
        const candidates = to.concat(from.filter(u => to.indexOf(u) < 0));

        filterCurrencies(candidates, found => {
            const target = to.find(u => found.indexOf(u) >= 0);
            const source = from.find(u => found.indexOf(u) >= 0 && u !== target);

            if (!target || !source)
                return;

            qalc(["-t", " 1 " + source + " to " + target], out => {
                const line = (clean(out).pop() ?? "").replace(/^(approx\.|≈)\s*/, "").trim();

                if (line === "" || unitsOf(line).indexOf(target) < 0)
                    return;

                patch(entry, {
                    rate: "1 " + source + " = " + line
                });
            });
        });
    }

    // ---------- history ----------

    function push(entry) {
        const rest = history.filter(h => !(h.expr === entry.expr && h.value === entry.value));
        store.history = [entry].concat(rest).slice(0, maxHistory);
    }

    function patch(entry, fields) {
        store.history = history.map(h => h.expr === entry.expr && h.value === entry.value && h.date === entry.date ? Object.assign({}, h, fields) : h);
    }

    function commit() {
        if (!ready)
            return false;

        const entry = {
            id: Date.now(),
            expr,
            value,
            approx,
            date: Qt.formatDate(new Date(), "yyyy-MM-dd")
        };

        push(entry);
        attachRate(entry);

        return true;
    }

    function copy(entry) {
        Quickshell.execDetached(["wl-copy", entry.value]);
    }

    function clearHistory() {
        store.history = [];
    }

    function remove(entry) {
        store.history = history.filter(h => !(h.expr === entry.expr && h.value === entry.value));
    }

    // ---------- plumbing objects ----------

    Timer {
        id: debounce
        interval: root.debounceMs
        onTriggered: root.run()
    }

    Component {
        id: runner

        Process {
            id: p

            property var callback

            running: true

            stdout: StdioCollector {
                onStreamFinished: {
                    p.callback(text);
                    p.destroy();
                }
            }
        }
    }

    Process {
        running: true
        command: ["sh", "-c", "command -v qalc"]

        stdout: StdioCollector {
            onStreamFinished: root.available = text.trim() !== ""
        }
    }

    FileView {
        path: Quickshell.statePath("launcher/calc.json")

        adapter: JsonAdapter {
            id: store
            property var history: []
        }

        onAdapterUpdated: writeAdapter()
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound)
                writeAdapter();
        }
    }
}
