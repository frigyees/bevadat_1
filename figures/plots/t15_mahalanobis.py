"""Mahalanobis contours of the exercise covariance against the Euclidean circle."""
import numpy as np
from matplotlib.patches import Circle, Ellipse

import style as s

SIGMA = np.array([[4.0, 3.0], [3.0, 4.0]])


def main():
    vals, vecs = np.linalg.eigh(SIGMA)
    angle = np.degrees(np.arctan2(vecs[1, -1], vecs[0, -1]))
    fig, ax = s.figure(6.2, 6.2)
    for r in (1, 2, 3):
        ax.add_patch(Ellipse((0, 0), 2 * r * np.sqrt(vals[-1]), 2 * r * np.sqrt(vals[0]), angle=angle,
                             fill=r == 1, facecolor=s.C["blue-fill"], edgecolor=s.C["blue"],
                             linewidth=s.W["axis"], zorder=1))
        at = r * np.sqrt(vals[0]) * vecs[:, 0] * np.sign(vecs[0, 0])
        ax.text(*(at + (0.12, -0.12)), rf"$d_M={r}$" if r == 1 else str(r), color=s.C["blue"],
                fontsize=s.FONT["tick"], ha="left", va="top")
    ax.add_patch(Circle((0, 0), np.sqrt(18), fill=False, edgecolor=s.C["muted"],
                        linewidth=s.W["thin"], linestyle=(0, (3, 2))))
    for name, p, dy in (("A", (3, 3), (-0.45, 0.3)), ("B", (3, -3), (0.45, -0.3))):
        ax.scatter(*p, s=s.POINT ** 2 * 1.2, color=s.C["gold"], edgecolors=s.C["ink"],
                   linewidths=s.W["thin"], zorder=3)
        ax.text(p[0] + dy[0], p[1] + dy[1], name, ha="center", va="center")
    ax.axhline(0, color=s.C["faint"], linewidth=s.W["thin"], zorder=0)
    ax.axvline(0, color=s.C["faint"], linewidth=s.W["thin"], zorder=0)
    ax.set_xlim(-6, 6); ax.set_ylim(-6, 6); ax.set_aspect("equal")
    ax.set_xticks([-6, -3, 0, 3, 6]); ax.set_yticks([-6, -3, 0, 3, 6])
    s.save(fig, "t15-mahalanobis")


if __name__ == "__main__":
    main()
