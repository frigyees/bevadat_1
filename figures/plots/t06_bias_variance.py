"""Schematic bias-variance decomposition of the expected test error."""
import numpy as np

import style as s


def main():
    c = np.linspace(0.6, 10, 300)
    bias2 = 3.2 / c
    var = 0.035 * c ** 1.6
    noise = np.full_like(c, 0.6)
    total = bias2 + var + noise
    fig, ax = s.figure(7.5, 5)
    ax.plot(c, total, color=s.C["ink"])
    ax.plot(c, bias2, color=s.C["blue"])
    ax.plot(c, var, color=s.C["red"])
    ax.plot(c, noise, color=s.C["muted"], linestyle=(0, (3, 2)), linewidth=s.W["thin"] * 2)
    best = c[np.argmin(total)]
    ax.axvline(best, color=s.C["faint"], linewidth=s.W["thin"], zorder=0)
    ax.text(8.6, 3.75, "MSE", ha="center")
    ax.text(1.55, 3.35, r"Bias$^2$", color=s.C["blue"])
    ax.text(8.0, 1.8, "Var", color=s.C["red"])
    ax.text(9.9, 0.68, r"Var$(\varepsilon)$", color=s.C["muted"], ha="right", va="bottom")
    ax.set_xlim(0, 10); ax.set_ylim(0, 4.4)
    ax.set_xticks([]); ax.set_yticks([])
    ax.set_xlabel("modellbonyolultság"); ax.set_ylabel("hiba")
    s.save(fig, "t06-bias-variance")


if __name__ == "__main__":
    main()
