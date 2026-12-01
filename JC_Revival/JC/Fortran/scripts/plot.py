#!/usr/bin/env python3
"""绘制二能级原子布居动力学。用法: python3 scripts/plot.py"""
import numpy as np
import matplotlib.pyplot as plt

cases = [
    (1, r"Square pulse (step-on), $\Delta=0$: Rabi oscillation $\to$ saturation"),
    (2, r"Gaussian $\pi$-pulse: full inversion, then $T_1$ decay"),
    (3, r"Gaussian \$2\pi$-pulse: return to ground state"),
]

fig, axes = plt.subplots(3, 1, figsize=(9, 9))
for ax, (mode, title) in zip(axes, cases):
    d = np.loadtxt(f"pop_mode{mode}.dat")
    t = d[:, 0] * 1e9                     # -> ns
    ax.plot(t, d[:, 4], lw=1.6, label=r"$\rho_{22}$ (excited)")
    ax.plot(t, d[:, 5], lw=1.6, label=r"$\rho_{11}$ (ground)")
    ax.plot(t, d[:, 3], "--", lw=1.0, label=r"$w=\rho_{22}-\rho_{11}$")
    ax.set_title(title, fontsize=10)
    ax.set_xlabel("time (ns)")
    ax.set_ylabel("population")
    ax.set_ylim(-1.1, 1.1)
    ax.grid(alpha=0.3)
    ax.legend(loc="best", fontsize=8)

fig.tight_layout()
plt.show()
