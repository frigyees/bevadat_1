"""Single- and complete-linkage dendrograms of the similarity exercise."""
import style as s

# (left, right, level); leaves are 1..5, merged clusters are named by tuples.
SINGLE = ([1, 5, 4, 3, 2], [((1,), (5,), 0.95), ((1, 5), (4,), 0.85),
                            ((1, 5, 4), (3,), 0.70), ((1, 5, 4, 3), (2,), 0.50)])
COMPLETE = ([1, 5, 3, 2, 4], [((1,), (5,), 0.95), ((1, 5), (3,), 0.60),
                              ((2,), (4,), 0.20), ((1, 5, 3), (2, 4), 0.05)])


def draw(ax, order, merges, title):
    pos = {(leaf,): float(i) for i, leaf in enumerate(order)}
    level = {(leaf,): 1.0 for leaf in order}
    for a, b, h in merges:
        for node in (a, b):
            ax.plot([pos[node]] * 2, [level[node], h], color=s.C["ink"], linewidth=s.W["axis"])
        ax.plot([pos[a], pos[b]], [h, h], color=s.C["ink"], linewidth=s.W["axis"])
        node = a + b
        pos[node], level[node] = (pos[a] + pos[b]) / 2, h
    ax.set_xticks(range(len(order)), [str(leaf) for leaf in order])
    ax.tick_params(axis="x", length=0)
    ax.spines["bottom"].set_visible(False)
    ax.set_ylim(1.0, 0.0)        # similarity: 1 at the leaves, decreasing upwards
    ax.set_yticks([1, 0.75, 0.5, 0.25, 0])
    ax.set_xlim(-0.5, len(order) - 0.5)
    ax.set_title(title, fontsize=s.FONT["label"], pad=4)


def main():
    fig, axes = s.figure(11, 4.8, ncols=2, sharey=True)
    draw(axes[0], *SINGLE, "single linkage")
    draw(axes[1], *COMPLETE, "complete linkage")
    axes[0].set_ylabel("hasonlóság")
    fig.subplots_adjust(wspace=0.15)
    s.save(fig, "t10-dendrogram")


if __name__ == "__main__":
    main()
