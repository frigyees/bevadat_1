"""Exercise data: three point sets on which K-means and linkages are compared."""
import numpy as np
from sklearn.datasets import make_moons

import style as s


def main():
    rng = np.random.default_rng(4)
    a = np.vstack([rng.normal((0, 0), 0.35, (40, 2)), rng.normal((3, 0), 0.35, (40, 2))])
    b, _ = make_moons(n_samples=90, noise=0.05, random_state=2)
    bridge = np.column_stack([np.linspace(0.7, 3.3, 14), rng.normal(0, 0.03, 14)])
    c = np.vstack([rng.normal((0, 0), 0.35, (35, 2)), rng.normal((4, 0), 0.35, (35, 2)),
                   bridge, [(2.0, 2.2)]])
    fig, axes = s.figure(15.8, 3.9, ncols=3)
    titles = ["(a) két kompakt csoport", "(b) két félhold", "(c) összekötő pontok, egy távoli pont"]
    # Limits with a common height-to-width ratio, so that the panels share one scale
    # shape and the titles line up.
    limits = [((-1.0, 4.0), (-1.3, 1.9)), ((-1.2, 2.2), (-0.8, 1.38)), ((-1.0, 5.0), (-1.0, 2.84))]
    for ax, data, title, (xl, yl) in zip(axes, (a, b, c), titles, limits):
        ax.set_xlim(*xl); ax.set_ylim(*yl)
        ax.scatter(*data.T, s=(s.POINT * 0.8) ** 2, color=s.C["ink"], linewidths=0)
        ax.set_title(title, fontsize=s.FONT["label"], pad=4)
        ax.axis("off")
    fig.subplots_adjust(wspace=0.1)
    s.save(fig, "t10-linkage-datasets")


if __name__ == "__main__":
    main()
