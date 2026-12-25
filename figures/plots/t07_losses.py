"""Binary classification losses as functions of the margin y*z."""
import numpy as np

import style as s


def main():
    m = np.linspace(-2, 3, 500)
    fig, ax = s.figure(7.5, 5)
    ax.step([-2, 0, 0, 3], [1, 1, 0, 0], where="post", color=s.C["ink"], label="0–1 hiba")
    ax.plot(m, np.log2(1 + np.exp(-m)), color=s.C["blue"], label="log-veszteség")
    ax.plot(m, np.maximum(0, 1 - m), color=s.C["red"], label="zsanérveszteség")
    ax.axvline(0, color=s.C["faint"], linewidth=s.W["thin"], zorder=0)
    ax.legend(loc="upper right", handlelength=1.6)
    ax.set_xlim(-2, 3); ax.set_ylim(0, 3.2)
    ax.set_xticks([-2, -1, 0, 1, 2, 3]); ax.set_yticks([0, 1, 2, 3])
    ax.set_xlabel(r"$y\,z$")
    s.save(fig, "t07-losses")


if __name__ == "__main__":
    main()
