"""Shared matplotlib style for the generated plots.

The palette and the type scale come from ../style.toml, which the native
Typst diagrams read as well. Figures are created at their final printed size
and embedded without scaling, so 8.5 pt here is 8.5 pt on the page.
"""
from __future__ import annotations

import tomllib
from pathlib import Path

import matplotlib

matplotlib.use("pdf")
import matplotlib.pyplot as plt  # noqa: E402
from matplotlib import font_manager  # noqa: E402

FIGURES = Path(__file__).resolve().parent.parent
ROOT = FIGURES.parent
OUT = FIGURES / "generated"
STYLE = tomllib.loads((FIGURES / "style.toml").read_text())

C = STYLE["color"]
W = STYLE["stroke"]
FONT = STYLE["font"]
POINT = STYLE["mark"]["point"]
TEXT_WIDTH = STYLE["size"]["text-width"]
CM = 1 / 2.54


def _register_fonts() -> None:
    for path in sorted((ROOT / "fonts").glob("*.otf")):
        font_manager.fontManager.addfont(str(path))


def apply() -> None:
    _register_fonts()
    family = FONT["family"]
    plt.rcParams.update({
        "font.family": family,
        "font.size": FONT["label"],
        "axes.labelsize": FONT["label"],
        "xtick.labelsize": FONT["tick"],
        "ytick.labelsize": FONT["tick"],
        "legend.fontsize": FONT["tick"],
        "mathtext.fontset": "custom",
        "mathtext.rm": family,
        "mathtext.it": f"{family}:italic",
        "mathtext.bf": f"{family}:bold",
        "text.color": C["ink"],
        "axes.labelcolor": C["ink"],
        "axes.edgecolor": C["ink"],
        "axes.linewidth": W["axis"],
        "axes.spines.top": False,
        "axes.spines.right": False,
        "axes.prop_cycle": plt.cycler(color=[C["blue"], C["red"], C["green"], C["gold"]]),
        "xtick.color": C["ink"],
        "ytick.color": C["ink"],
        "xtick.major.width": W["axis"],
        "ytick.major.width": W["axis"],
        "xtick.major.size": 2.5,
        "ytick.major.size": 2.5,
        "lines.linewidth": W["data"],
        "lines.markersize": POINT,
        "legend.frameon": False,
        "pdf.fonttype": 42,
        "savefig.transparent": True,
    })


def figure(width: float, height: float, **kwargs):
    """Create a figure of the given printed size in centimetres."""
    apply()
    return plt.subplots(figsize=(width * CM, height * CM), **kwargs)


def class_points(ax, xy, label, **kwargs):
    """Scatter points in the class convention shared with the diagrams:
    class 0 is a blue disc, class 1 a red triangle."""
    marker, color = ("o", C["blue"]) if label == 0 else ("^", C["red"])
    size = POINT ** 2 if label == 0 else (POINT * 1.15) ** 2
    ax.scatter(*zip(*xy), s=size, marker=marker, color=color, linewidths=0, zorder=3, **kwargs)


def save(fig, name: str) -> None:
    OUT.mkdir(exist_ok=True)
    fig.savefig(OUT / f"{name}.pdf", pad_inches=0.02, bbox_inches="tight")
    plt.close(fig)
    print(f"wrote generated/{name}.pdf")
