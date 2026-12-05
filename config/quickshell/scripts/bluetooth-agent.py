#!/usr/bin/env python3
"""Minimal BlueZ pairing agent for Quickshell.

Talks to the shell over stdin/stdout using one JSON object per line.

  agent -> shell   {"id": 1, "kind": "confirm", "device": "/org/bluez/hci0/dev_XX", "passkey": 123456}
  shell -> agent   {"id": 1, "accept": true, "value": null}

Kinds sent to the shell:
  confirm    compare passkey with the one on the device   (reply accept)
  authorize  allow pairing / service connection            (reply accept)
  pin        legacy device wants a PIN typed here          (reply accept + value)
  passkey    device wants a 0-999999 passkey typed here    (reply accept + value)
  display    show a code to type on the device             (informational)
  ready      agent registered
  done       request `id` is over, withdraw it

Requires: python 3, dbus-next (pip install dbus-next, or your distro's package).
Only one agent can be the default: stop blueman-applet / bluedevil agents first.
"""

import asyncio
import json
import sys

from dbus_next import BusType, DBusError
from dbus_next.aio import MessageBus
from dbus_next.service import ServiceInterface, method

AGENT_PATH = "/org/quickshell/bluetooth/agent"
CAPABILITY = "KeyboardDisplay"
REPLY_TIMEOUT = 30

pending = {}
display_ids = {}
counter = 0


def emit(**message):
    sys.stdout.write(json.dumps(message) + "\n")
    sys.stdout.flush()


def new_id():
    global counter
    counter += 1
    return counter


def rejected(text="Rejected"):
    return DBusError("org.bluez.Error.Rejected", text)


async def ask(kind, device, **extra):
    """Send a request to the shell and wait for the user's answer."""
    request_id = new_id()
    future = asyncio.get_running_loop().create_future()
    pending[request_id] = future
    emit(id=request_id, kind=kind, device=device, **extra)

    try:
        reply = await asyncio.wait_for(future, REPLY_TIMEOUT)
    except asyncio.TimeoutError:
        raise rejected("Timed out") from None
    finally:
        pending.pop(request_id, None)
        emit(id=request_id, kind="done")

    if not reply.get("accept"):
        raise rejected()

    return reply.get("value")


def show(device, **extra):
    """Display-only request. BlueZ calls this repeatedly, so show it once."""
    if device in display_ids:
        return

    request_id = new_id()
    display_ids[device] = request_id
    emit(id=request_id, kind="display", device=device, **extra)


class Agent(ServiceInterface):
    def __init__(self):
        super().__init__("org.bluez.Agent1")

    @method()
    def Release(self):
        pass

    @method()
    async def RequestPinCode(self, device: "o") -> "s":
        value = await ask("pin", device)
        return str(value or "")[:16]

    @method()
    async def RequestPasskey(self, device: "o") -> "u":
        value = await ask("passkey", device)
        return max(0, min(999999, int(value)))

    @method()
    def DisplayPinCode(self, device: "o", pincode: "s"):
        show(device, pin=pincode)

    @method()
    def DisplayPasskey(self, device: "o", passkey: "u", entered: "q"):
        show(device, passkey=passkey)

    @method()
    async def RequestConfirmation(self, device: "o", passkey: "u"):
        await ask("confirm", device, passkey=passkey)

    @method()
    async def RequestAuthorization(self, device: "o"):
        await ask("authorize", device)

    @method()
    async def AuthorizeService(self, device: "o", uuid: "s"):
        await ask("authorize", device, uuid=uuid)

    @method()
    def Cancel(self):
        for future in list(pending.values()):
            if not future.done():
                future.set_exception(DBusError("org.bluez.Error.Canceled", "Canceled"))

        for request_id in display_ids.values():
            emit(id=request_id, kind="done")
        display_ids.clear()


async def read_replies():
    """Read the shell's answers until it closes our stdin."""
    reader = asyncio.StreamReader()
    await asyncio.get_running_loop().connect_read_pipe(lambda: asyncio.StreamReaderProtocol(reader), sys.stdin)

    while True:
        line = await reader.readline()
        if not line:
            return

        try:
            message = json.loads(line)
        except ValueError:
            continue

        request_id = message.get("id")

        future = pending.get(request_id)
        if future is not None and not future.done():
            future.set_result(message)

        for device, shown_id in list(display_ids.items()):
            if shown_id == request_id:
                del display_ids[device]


async def main():
    bus = await MessageBus(bus_type=BusType.SYSTEM).connect()
    bus.export(AGENT_PATH, Agent())

    introspection = await bus.introspect("org.bluez", "/org/bluez")
    manager = bus.get_proxy_object("org.bluez", "/org/bluez", introspection).get_interface("org.bluez.AgentManager1")

    await manager.call_register_agent(AGENT_PATH, CAPABILITY)
    await manager.call_request_default_agent(AGENT_PATH)
    emit(kind="ready")

    await read_replies()

    try:
        await manager.call_unregister_agent(AGENT_PATH)
    except Exception:
        pass


if __name__ == "__main__":
    try:
        asyncio.run(main())
    except KeyboardInterrupt:
        pass
    except Exception as error:
        print(f"bt-agent: {error}", file=sys.stderr)
        sys.exit(1)
