"""kNN decision regions for a small and a large k on the same data."""
import numpy as np
from sklearn.datasets import make_moons
from sklearn.neighbors import KNeighborsClassifier
from matplotlib.colors import ListedColormap

import style as s


def main():
    X, y = make_moons(n_samples=80, noise=0.32, random_state=3)
    fig, axes = s.figure(13, 5.4, ncols=2)
    xx, yy = np.meshgrid(np.linspace(-1.6, 2.6, 400), np.linspace(-1.2, 1.7, 300))
    cmap = ListedColormap([s.C["blue-fill"], s.C["red-fill"]])
    for ax, k in zip(axes, (1, 15)):
        clf = KNeighborsClassifier(n_neighbors=k).fit(X, y)
        z = clf.predict(np.c_[xx.ravel(), yy.ravel()]).reshape(xx.shape)
        ax.contourf(xx, yy, z, levels=[-0.5, 0.5, 1.5], cmap=cmap)
        ax.contour(xx, yy, z, levels=[0.5], colors=s.C["ink"], linewidths=s.W["data"])
        for label in (0, 1):
            s.class_points(ax, X[y == label], label)
        ax.set_title(f"$k = {k}$", fontsize=s.FONT["label"], pad=3)
        ax.set_xticks([]); ax.set_yticks([])
        for side in ("top", "right", "bottom", "left"):
            ax.spines[side].set_visible(True)
            ax.spines[side].set_linewidth(s.W["thin"])
            ax.spines[side].set_color(s.C["muted"])
        ax.set_aspect("equal")
    fig.subplots_adjust(wspace=0.08)
    s.save(fig, "t03-knn-k")


if __name__ == "__main__":
    main()
