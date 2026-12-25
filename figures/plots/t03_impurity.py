"""The three impurity measures of a two-class node as functions of p."""
import numpy as np

import style as s


def main():
    p = np.linspace(1e-6, 1 - 1e-6, 400)
    curves = [
        (-p * np.log2(p) - (1 - p) * np.log2(1 - p), "entrópia", s.C["blue"], (0.5, 1.03)),
        (2 * p * (1 - p), "Gini", s.C["red"], (0.84, 0.33)),
        (np.minimum(p, 1 - p), "félreosztályozási hiba", s.C["green"], (0.5, 0.16)),
    ]
    fig, ax = s.figure(7.5, 5)
    for values, label, color, (tx, ty) in curves:
        ax.plot(p, values, color=color)
        ax.text(tx, ty, label, color=color, ha="center", va="bottom")
    ax.set_xlim(0, 1); ax.set_ylim(0, 1.15)
    ax.set_xticks([0, 0.5, 1]); ax.set_yticks([0, 0.5, 1])
    ax.set_xlabel(r"$p = p(1 \mid t)$")
    s.save(fig, "t03-impurity")


if __name__ == "__main__":
    main()
