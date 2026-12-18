"""Output folder shared by the report scripts, and a copy of what they print."""

import sys
from pathlib import Path

PROJECT = Path(__file__).resolve().parents[2]  # the folder with pyproject.toml
OUT = PROJECT / "report" / "outputs"
OUT.mkdir(exist_ok=True)


class _Tee:
    def __init__(self, *streams):
        self.streams = streams

    def write(self, text):
        for s in self.streams:
            s.write(text)
            s.flush()

    def flush(self):
        for s in self.streams:
            s.flush()


def log_to(name):
    """Also write everything printed from now on to outputs/<name>."""
    sys.stdout = _Tee(sys.stdout, open(OUT / name, "w", encoding="utf-8"))
