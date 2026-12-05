"""A tray icon whose menu covers everything TrayMenuList renders.

    python3 systray_test.py          normal menu
    python3 systray_test.py --long   adds 40 items, to test scrolling

Needs PySide6 (pip install --user PySide6, or your distro's python-pyside6).
Clicks and menu choices are printed to this terminal.
"""

import signal
import sys

from PySide6.QtCore import QTimer
from PySide6.QtGui import QActionGroup
from PySide6.QtWidgets import QApplication, QMenu, QStyle, QSystemTrayIcon

LONG = "--long" in sys.argv

app = QApplication(sys.argv)
app.setQuitOnLastWindowClosed(False)


def shutdown(signum, frame):
    print("\nStopping tray test...", flush=True)
    app.quit()


signal.signal(signal.SIGINT, shutdown)
signal.signal(signal.SIGTERM, shutdown)
signal.signal(signal.SIGHUP, shutdown)

keepalive = QTimer()
keepalive.timeout.connect(lambda: None)
keepalive.start(200)

LONG = "--long" in sys.argv

style = app.style()
tray = QSystemTrayIcon(style.standardIcon(QStyle.StandardPixmap.SP_ComputerIcon))
tray.setToolTip("Tray test")

menu = QMenu()


def log(text):
    return lambda *_: print(text, flush=True)


menu.addAction("Plain item").triggered.connect(log("plain item"))
disabled = menu.addAction("Disabled item")
disabled.setEnabled(False)

menu.addSeparator()

checkable = menu.addAction("Checkable item")
checkable.setCheckable(True)
checkable.setChecked(True)
checkable.toggled.connect(lambda on: print("checkable ->", on, flush=True))

group = QActionGroup(menu)
group.setExclusive(True)

for name in ("Radio A", "Radio B"):
    action = menu.addAction(name)
    action.setCheckable(True)
    group.addAction(action)
    action.triggered.connect(log(name))

group.actions()[0].setChecked(True)

menu.addSeparator()

more = menu.addMenu("Submenu")
more.addAction("Sub item 1").triggered.connect(log("sub item 1"))
more.addAction("Sub item 2").triggered.connect(log("sub item 2"))
deeper = more.addMenu("Nested submenu")
deeper.addAction("Deep item").triggered.connect(log("deep item"))

with_icon = menu.addAction(style.standardIcon(QStyle.StandardPixmap.SP_DialogApplyButton), "Item with icon")
with_icon.triggered.connect(log("icon item"))

if LONG:
    menu.addSeparator()
    for i in range(1, 41):
        menu.addAction(f"Long list item {i}").triggered.connect(log(f"long item {i}"))

menu.addSeparator()
menu.addAction("Quit").triggered.connect(app.quit)

tray.setContextMenu(menu)
tray.activated.connect(lambda reason: print("activated:", reason, flush=True))
tray.show()

sys.exit(app.exec())
