"""PCA on the four-point example: principal direction, projections, reconstructions."""
import numpy as np

import style as s

P = np.array([(2, 2), (3, 1), (5, 5), (6, 4)], dtype=float)
NAMES = ["A", "B", "C", "D"]


def main():
    mu = P.mean(0)
    u1 = np.array([1, 1]) / np.sqrt(2)
    z = (P - mu) @ u1
    R = mu + np.outer(z, u1)
    fig, ax = s.figure(6.2, 5.4)
    t = np.array([-4, 4])
    ax.plot(*(mu + np.outer(t, u1)).T, color=s.C["blue"], linewidth=s.W["data"])
    for p, r in zip(P, R):
        ax.plot(*np.array([p, r]).T, color=s.C["red"], linewidth=s.W["thin"] * 2)
    ax.scatter(*R.T, s=(s.POINT * 1.1) ** 2, facecolor="white", edgecolor=s.C["blue"],
               linewidths=s.W["axis"] * 1.4, zorder=3)
    ax.scatter(*P.T, s=s.POINT ** 2, color=s.C["ink"], linewidths=0, zorder=4)
    ax.scatter(*mu, marker="X", s=(s.POINT * 2) ** 2, color=s.C["gold"],
               edgecolors=s.C["ink"], linewidths=s.W["thin"], zorder=4)
    off = {"A": (-0.15, 0.2), "B": (0.2, -0.05), "C": (-0.15, 0.2), "D": (0.2, -0.05)}
    for name, p in zip(NAMES, P):
        ax.text(*(p + off[name]), name, ha="center" if off[name][0] < 0 else "left", va="center")
    ax.text(mu[0] + 0.25, mu[1] - 0.2, r"$\mu$", va="top")
    ax.text(6.55, 5.85, r"$u_1$", color=s.C["blue"])
    ax.set_xlim(1, 7.2); ax.set_ylim(0, 6.2); ax.set_aspect("equal")
    ax.set_xticks(range(1, 8)); ax.set_yticks(range(0, 7))
    s.save(fig, "t12-pca")


if __name__ == "__main__":
    main()
