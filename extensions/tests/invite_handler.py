"""Stands in for Manpack where a test opens an invite: for a while, Windows gives links that start with
manpack-tretest:// to a little program that writes them down. Test builds open only such links, so the real Manpack never
sees them."""
from contextlib import contextmanager
from pathlib import Path
import sys
import winreg

SCHEME = "manpack-tretest"
KEY = "Software\\Classes\\"+SCHEME


def _remove():
    for key in (KEY+"\\shell\\open\\command", KEY+"\\shell\\open", KEY+"\\shell", KEY):
        try:
            winreg.DeleteKey(winreg.HKEY_CURRENT_USER, key)
        except FileNotFoundError:
            pass


@contextmanager
def handler(folder):
    """Yields a function that returns the links opened so far, each as the list of arguments the program got. Windows puts a
    slash behind the address, which Manpack ignores; it is left out here."""
    folder = Path(folder)
    log, script = folder/"invites.txt", folder/"write_down.py"
    script.write_text(f"import sys\nwith open({str(log)!r}, 'a') as log:\n    print(*sys.argv[1:], sep='\\t', file=log)\n")
    windowless = Path(sys.executable).with_name("pythonw.exe")
    try:
        with winreg.CreateKey(winreg.HKEY_CURRENT_USER, KEY) as key:
            winreg.SetValueEx(key, "URL Protocol", 0, winreg.REG_SZ, "")
        with winreg.CreateKey(winreg.HKEY_CURRENT_USER, KEY+"\\shell\\open\\command") as key:
            winreg.SetValueEx(key, "", 0, winreg.REG_SZ, f'"{windowless}" -I "{script}" "%1"')
        yield lambda: [line.replace("/?", "?").split("\t") for line in log.read_text().splitlines()] if log.exists() else []
    finally:
        _remove()
