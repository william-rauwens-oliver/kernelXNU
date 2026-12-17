"""Start the real ARM64 ELF. Exercise the tablet, display and UART over QMP."""
import json
from pathlib import Path
import socket
import subprocess
import sys
import tempfile
import time


def command(name, **args):
    message = json.dumps({"execute": name, "arguments": args}).encode()
    channel.write(message + b"\n")
    while True:
        reply = json.loads(channel.readline())
        if "event" not in reply:
            assert "return" in reply, reply
            return


def expect(message):
    deadline = time.monotonic() + 5
    output = serial.readline()
    while not output.endswith(b"\n") and time.monotonic() < deadline:
        time.sleep(0.02)
        output += serial.readline()
    assert output.strip() == message, (output, message)


def tap(x, y, page):
    button = {"button": "left", "down": True}
    command("input-send-event", events=[
        {"type": "abs", "data": {"axis": "x", "value": x * 32768 // 402}},
        {"type": "abs", "data": {"axis": "y", "value": y * 32768 // 874}},
        {"type": "btn", "data": button},
    ])
    command("input-send-event", events=[
        {"type": "btn", "data": {"button": "left", "down": False}}
    ])
    expect(str(page).encode())


def capture(label):
    path = Path("build/mobile", label + ".png").resolve()
    command("screendump", filename=str(path), format="png")
    data = path.read_bytes()
    assert data[16:24] == bytes.fromhex("000001920000036a"), "unexpected display size"
    return data


with tempfile.TemporaryDirectory() as tmp:
    logfile = Path(tmp, "serial")
    logfile.touch()
    monitor = str(Path(tmp, "qmp"))
    proc = subprocess.Popen(sys.argv[1:] + [
        "-display", "none", "-serial", f"file:{logfile}",
        "-qmp", f"unix:{monitor},server=on,wait=off"
    ])
    try:
        with socket.socket(socket.AF_UNIX) as sock, logfile.open("rb") as serial:
            sock.settimeout(5)
            expect(b"kernelXNU / Embedded Swift / ARM64")
            expect(b"RAMFB OK")
            expect(b"TABLET OK")
            sock.connect(monitor)
            channel = sock.makefile("rwb", buffering=0)
            assert "QMP" in json.loads(channel.readline())
            command("qmp_capabilities")
            time.sleep(0.3)
            home = capture("home")
            tap(63, 640, 1)
            tap(110, 500, 1)
            time.sleep(0.25)
            tap(110, 500, 1)
            assert capture("clock") != home
            tap(201, 785, 0)
            tap(155, 640, 2)
            for x, y in [(157, 552), (333, 648), (245, 552), (245, 648)]:
                tap(x, y, 2)
            capture("calculator")
            tap(201, 785, 0)
            tap(247, 640, 3)
            tap(201, 420, 3)
            capture("palette")
            tap(201, 785, 0)
            assert capture("lagoon") != home
            tap(339, 640, 4)
            tap(201, 785, 0)
            tap(201, 785, 5)
            tap(201, 420, 0)
            print("ARM64 boot, RAMFB, tablet and navigation passed")
    finally:
        proc.terminate()
        proc.wait(timeout=5)
