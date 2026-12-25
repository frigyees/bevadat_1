"""DBSCAN point types: core, border and noise points with their eps-neighbourhoods."""
import numpy as np
from matplotlib.patches import Circle

import style as s

EPS, MINPTS = 1.0, 4


def main():
    rng = np.random.default_rng(7)
    blob = rng.normal((2.0, 1.8), 0.38, (14, 2))
    edge = blob[np.argmax(blob[:, 0])]
    # A border point: inside the eps-ball of the rightmost blob point only.
    X = np.vstack([blob, [edge + (0.85, 0.35)], [(5.6, 1.1)]])
    d = np.linalg.norm(X[:, None] - X[None], axis=-1)
    counts = (d <= EPS).sum(1)
    core = counts >= MINPTS
    border = ~core & (d[:, core] <= EPS).any(1)
    noise = ~core & ~border

    fig, ax = s.figure(7.5, 4.4)
    show = [np.flatnonzero(core)[np.argmax(X[core, 0])], np.flatnonzero(border)[0], np.flatnonzero(noise)[0]]
    for i in show:
        ax.add_patch(Circle(X[i], EPS, fill=False, edgecolor=s.C["muted"],
                            linewidth=s.W["thin"], linestyle=(0, (3, 2))))
    ax.scatter(*X[core].T, s=s.POINT ** 2, color=s.C["blue"], linewidths=0, zorder=3)
    ax.scatter(*X[border].T, s=s.POINT ** 2, facecolor="white", edgecolor=s.C["blue"],
               linewidths=s.W["axis"] * 1.4, zorder=3)
    ax.scatter(*X[noise].T, s=(s.POINT * 1.3) ** 2, marker="x", color=s.C["red"],
               linewidths=s.W["data"], zorder=3)
    labels = ["magpont", "határpont", "zaj"]
    offsets = [(-0.55, 1.15), (0.0, 1.15), (0.0, 1.15)]
    for i, text, (dx, dy) in zip(show, labels, offsets):
        ax.text(X[i, 0] + dx, X[i, 1] + dy, text, ha="center")
    ax.annotate("", xy=X[show[2]] + (EPS, 0), xytext=X[show[2]],
                arrowprops=dict(arrowstyle="-", color=s.C["muted"], linewidth=s.W["thin"]))
    ax.text(X[show[2], 0] + EPS / 2, X[show[2], 1] - 0.18, r"$\varepsilon$", ha="center", va="top")
    ax.set_aspect("equal"); ax.axis("off")
    ax.set_xlim(0.6, 6.6); ax.set_ylim(0.0, 3.6)
    s.save(fig, "t11-dbscan")


if __name__ == "__main__":
    main()
