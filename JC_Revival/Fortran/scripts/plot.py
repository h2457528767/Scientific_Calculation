#!/usr/bin/env python3
"""
JC 模型塌缩与复苏可视化

  fig1: 2x2 四个工况的 W(t)
  fig2: 相干态 vs 热态的光子数分布 p_n

用法: python3 scripts/plot.py [--save]
"""
import sys
import numpy as np
import matplotlib
try:
    matplotlib.use("TkAgg")
except Exception:
    pass
import matplotlib.pyplot as plt

SAVE = "--save" in sys.argv
G    = 1.0


def load(fn):
    d = np.loadtxt(fn)
    return d[:, 0], d[:, 1]


cases = [
    ("jc_coh25.dat",     r"Coherent state, $\bar n = 25$", 25,   True),
    ("jc_coh100.dat",    r"Coherent state, $\bar n = 100$", 100, True),
    ("jc_fock25.dat",    r"Fock state, $n = 25$",          None, False),
    ("jc_thermal25.dat", r"Thermal state, $\bar n = 25$",  25,   False),
]

fig, axes = plt.subplots(2, 2, figsize=(13, 8))
axes = axes.ravel()

tc = np.sqrt(2.0) / G

for ax, (fn, title, nbar, is_coh) in zip(axes, cases):
    t, w = load(fn)
    ax.plot(t, w, lw=0.6, color="steelblue")
    ax.set_title(title, fontsize=10)
    ax.set_xlabel(r"time (units of $1/g$)")
    ax.set_ylabel(r"$\langle\sigma_z\rangle$")
    ax.set_ylim(-1.15, 1.15)
    ax.grid(alpha=0.3)

    ax.axvline(tc, color="gray", ls=":", lw=0.9)
    ax.text(tc, 1.06, r"$t_c$", fontsize=8, color="gray", ha="left")

    if is_coh and nbar:
        tr = 2 * np.pi * np.sqrt(nbar) / G
        k = 1
        while k * tr < t[-1]:
            ax.axvline(k * tr, color="crimson", ls="--", lw=0.8, alpha=0.7)
            ax.text(k * tr, -1.08, rf"${k}t_R$", fontsize=8,
                    color="crimson", ha="center")
            k += 1

fig.suptitle("Jaynes-Cummings: collapse and revival of Rabi oscillations",
             fontsize=12)
fig.tight_layout()

# ---------------- 光子数分布 ----------------
fig2, ax2 = plt.subplots(figsize=(8, 4.2))
d = np.loadtxt("jc_pn.dat")
ax2.plot(d[:, 0], d[:, 1], "o-", ms=2.5, lw=0.9,
         label=r"coherent, $\bar n = 25$  ($\Delta n \approx 5$)")
ax2.plot(d[:, 0], d[:, 2], "s-", ms=2.5, lw=0.9,
         label=r"thermal, $\bar n = 25$  ($\Delta n \approx 25$)")
ax2.set_xlabel("photon number $n$")
ax2.set_ylabel(r"$p_n$")
ax2.set_title("Photon-number distribution: why coherence revives")
ax2.set_xlim(0, 150)
ax2.grid(alpha=0.3)
ax2.legend(fontsize=9)

if SAVE:
    fig.savefig("jc_collapse_revival.png", dpi=150)
    fig2.savefig("jc_pn.png", dpi=150)
    print("saved jc_collapse_revival.png, jc_pn.png")

plt.show()
