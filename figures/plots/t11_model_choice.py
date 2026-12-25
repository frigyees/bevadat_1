"""Exercise data: three labelled point sets for choosing a clustering model."""
import numpy as np

import style as s


def main():
    rng = np.random.default_rng(11)
    x = np.linspace(0, 10, 16)
    bands = [np.column_stack([x + rng.normal(0, 0.15, 16), 2.4 + rng.normal(0, 0.12, 16)]),
             np.column_stack([x + rng.normal(0, 0.15, 16), 0.6 + rng.normal(0, 0.18, 16)])]
    def disc(center, r, n):
        t, u = rng.uniform(0, 2 * np.pi, n), np.sqrt(rng.uniform(0, 1, n))
        return np.column_stack([center[0] + r * u * np.cos(t), center[1] + r * u * np.sin(t)])
    discs = [disc((0, 0), 2.0, 28), disc((4.1, 0.3), 2.0, 28)]
    rot = lambda a: np.array([[np.cos(a), -np.sin(a)], [np.sin(a), np.cos(a)]])
    narrow = rng.normal(0, 1, (30, 2)) * (2.6, 0.45) @ rot(np.pi / 4).T
    broad = rng.normal(0, 1, (30, 2)) * (2.6, 1.3) @ rot(-np.pi / 4).T
    crossing = [broad, narrow]
    fig, axes = s.figure(15.8, 4.0, ncols=3, gridspec_kw={"width_ratios": [1.5, 1.1, 1]})
    limits = [((-0.5, 10.5), (-1.7, 4.7)), ((-2.3, 6.4), (-3.15, 3.75)), ((-5.0, 5.0), (-4.4, 4.4))]
    for ax, (p0, p1), tag, (xl, yl) in zip(axes, (bands, discs, crossing), "abc", limits):
        ax.set_xlim(*xl); ax.set_ylim(*yl)
        s.class_points(ax, p0, 0)
        s.class_points(ax, p1, 1)
        ax.set_title(f"({tag})", fontsize=s.FONT["label"], pad=4)
        ax.axis("off")
    fig.subplots_adjust(wspace=0.12)
    s.save(fig, "t11-model-choice")


if __name__ == "__main__":
    main()
