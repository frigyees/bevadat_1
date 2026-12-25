"""ROC curve of exercise 4.11, with the area under it shaded."""
import style as s


def main():
    pts = [(0, 0), (0, 1/6), (1/4, 1/6), (1/4, 1/2), (1/2, 1/2),
           (3/4, 1/2), (3/4, 2/3), (1, 2/3), (1, 1)]
    xs, ys = zip(*pts)
    fig, ax = s.figure(5.6, 5.6)
    ax.fill_between(xs, ys, step=None, color=s.C["blue-fill"], linewidth=0)
    ax.plot([0, 1], [0, 1], color=s.C["muted"], linewidth=s.W["thin"], linestyle=(0, (3, 2)))
    ax.plot(xs, ys, color=s.C["blue"], marker="o", markersize=s.POINT * 0.8)
    ax.text(0.62, 0.22, r"$\mathrm{AUC} = 11/24$", ha="center")
    ax.text(0.55, 0.62, "véletlen", color=s.C["muted"], rotation=45, ha="center", va="center")
    ax.set_xlim(0, 1); ax.set_ylim(0, 1); ax.set_aspect("equal")
    ax.set_xticks([0, 0.25, 0.5, 0.75, 1], ["0", "1/4", "1/2", "3/4", "1"])
    ax.set_yticks([0, 1/6, 1/3, 1/2, 2/3, 5/6, 1], ["0", "1/6", "1/3", "1/2", "2/3", "5/6", "1"])
    ax.set_xlabel("FPR"); ax.set_ylabel("TPR")
    s.save(fig, "t04-roc")


if __name__ == "__main__":
    main()
