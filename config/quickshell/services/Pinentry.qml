pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property bool active: false
    property string description: ""
    property string prompt: "Passphrase"
    property string error: ""

    signal submitted(string pin)
    signal cancelled

    function request(desc, prompt, err) {
        description = desc;
        root.prompt = prompt;
        error = err;
        active = true;
    }

    function submit(pin) {
        active = false;
        submitted(pin);
    }

    function cancel() {
        active = false;
        cancelled();
    }

    SocketServer {
        active: true
        path: (Quickshell.env("XDG_RUNTIME_DIR") ?? "/tmp") + "/qs-pinentry.sock"

        handler: Socket {
            id: sock

            property var cleanup: null

            // Helper went away mid-prompt: hide the UI and drop handlers
            onConnectedChanged: {
                if (!connected && cleanup) {
                    cleanup();
                    root.active = false;
                }
            }

            parser: SplitParser {
                onRead: line => {
                    const req = JSON.parse(line);
                    root.request(req.desc, req.prompt, req.error);

                    const onSub = pin => {
                        sock.write(JSON.stringify({
                            ok: true,
                            pin: pin
                        }) + "\n");
                        sock.flush();
                        sock.cleanup();
                    };

                    const onCan = () => {
                        sock.write(JSON.stringify({
                            ok: false
                        }) + "\n");
                        sock.flush();
                        sock.cleanup();
                    };

                    sock.cleanup = () => {
                        root.submitted.disconnect(onSub);
                        root.cancelled.disconnect(onCan);
                        sock.cleanup = null;
                    };

                    root.submitted.connect(onSub);
                    root.cancelled.connect(onCan);
                }
            }
        }
    }
}
