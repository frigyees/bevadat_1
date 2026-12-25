"""Regenerate every plot: python3 figures/plots/build.py [name ...]

Each module figures/plots/tNN_*.py defines main(), which writes one PDF
into figures/generated/. Without arguments all modules are run.
"""
import importlib
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

names = sys.argv[1:] or sorted(p.stem for p in HERE.glob("t[0-9][0-9]_*.py"))
for name in names:
    importlib.import_module(name).main()
