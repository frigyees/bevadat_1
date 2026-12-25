"""K-means on the exercise data: first assignment and the converged state."""
import numpy as np

import style as s

P = np.array([(0.25, 0.25), (0.25, 0.5), (0.5, 1), (0.75, 0.25), (0.75, 0.5), (1, 0.5),
              (1, 1), (2, 0.5), (2, 1), (2.5, 0.25), (2.5, 0.5), (2.5, 1)])


def assign(c):
    d = ((P[:, None, :] - c[None, :, :]) ** 2).sum(-1)
    return d.argmin(1)


def bisector(ax, a, b):
    # Points p with |p-a|^2 = |p-b|^2:  2 p.(b-a) = |b|^2 - |a|^2.
    n, r = 2 * (b - a), b @ b - a @ a
    y = np.array([-0.2, 1.4])
    x = (r - n[1] * y) / n[0]
    ax.plot(x, y, color=s.C["muted"], linewidth=s.W["thin"], linestyle=(0, (3, 2)))


def centroid(ax, c, **kw):
    ax.scatter(*c, marker="X", s=(s.POINT * 2.2) ** 2, color=s.C["gold"],
               edgecolors=s.C["ink"], linewidths=s.W["thin"], zorder=4, **kw)


def panel(ax, c, history=None):
    lab = assign(c)
    for k in (0, 1):
        s.class_points(ax, P[lab == k], k)
    bisector(ax, c[0], c[1])
    if history is not None:
        for k in (0, 1):
            path = np.array([h[k] for h in history])
            ax.plot(*path.T, color=s.C["gold"], linewidth=s.W["thin"] * 1.5, zorder=2)
            ax.scatter(*path[:-1].T, s=(s.POINT * 0.9) ** 2, color=s.C["gold"], zorder=2, linewidths=0)
    for k in (0, 1):
        centroid(ax, c[k])
    ax.set_xlim(0, 2.75); ax.set_ylim(0, 1.25); ax.set_aspect("equal")
    ax.set_xticks([0, 0.5, 1, 1.5, 2, 2.5]); ax.set_yticks([0, 0.5, 1])


def main():
    c0 = np.array([(0.5, 0.25), (1.25, 0.75)])
    history = [c0]
    c = c0
    for _ in range(5):
        lab = assign(c)
        c = np.array([P[lab == k].mean(0) for k in (0, 1)])
        history.append(c)
    fig, axes = s.figure(15.8, 4.2, ncols=2)
    panel(axes[0], c0)
    panel(axes[1], c, history)
    axes[0].set_title("(a) kezdő centroidok, első hozzárendelés", fontsize=s.FONT["label"], pad=4)
    axes[1].set_title("(b) megállás után, a centroidok útjával", fontsize=s.FONT["label"], pad=4)
    fig.subplots_adjust(wspace=0.12)
    s.save(fig, "t10-kmeans")


if __name__ == "__main__":
    main()
