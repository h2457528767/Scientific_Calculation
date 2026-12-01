#!/usr/bin/env python3
"""
二能级原子动力学 + 连续场末态吸收/色散

2x2 布局：
  (0,0) 方波驱动：拉比振荡 -> 饱和
  (0,1) 高斯 pi  脉冲：完全反转后 T1 衰减
  (1,0) 高斯 2pi 脉冲：回到基态
  (1,1) 连续场末态：吸收 + 色散 vs 失谐（各自归一化，同一纵轴）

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

fig, axes = plt.subplots(2, 2, figsize=(14, 9))
ax1, ax2, ax3, ax4 = axes.ravel()

# ==================== (0,0) 方波驱动 ====================
d = np.loadtxt("pop_mode1.dat")
t = d[:, 0] * 1e9
ax1.plot(t, d[:, 4], lw=1.4, label=r"$\rho_{22}$ (excited)")
ax1.plot(t, d[:, 5], lw=1.4, label=r"$\rho_{11}$ (ground)")
ax1.plot(t, d[:, 3], "--", lw=0.9, label=r"$w=\rho_{22}-\rho_{11}$")
ax1.set_title(r"Square pulse ($\Delta=0$): Rabi oscillation $\to$ saturation",
              fontsize=10)
ax1.set_xlabel("time (ns)")
ax1.set_ylabel("population")
ax1.set_ylim(-1.1, 1.1)
ax1.grid(alpha=0.3)
ax1.legend(loc="upper right", fontsize=8)

# ==================== (0,1) pi 脉冲 ====================
d = np.loadtxt("pop_mode2.dat")
t = d[:, 0] * 1e9
ax2.plot(t, d[:, 4], lw=1.4, label=r"$\rho_{22}$ (excited)")
ax2.plot(t, d[:, 5], lw=1.4, label=r"$\rho_{11}$ (ground)")
ax2.plot(t, d[:, 3], "--", lw=0.9, label=r"$w=\rho_{22}-\rho_{11}$")
ax2.set_title(r"Gaussian $\pi$-pulse: full inversion, then $T_1$ decay",
              fontsize=10)
ax2.set_xlabel("time (ns)")
ax2.set_ylabel("population")
ax2.set_ylim(-1.1, 1.1)
ax2.grid(alpha=0.3)
ax2.legend(loc="center right", fontsize=8)

# ==================== (1,0) 2pi 脉冲 ====================
d = np.loadtxt("pop_mode3.dat")
t = d[:, 0] * 1e9
ax3.plot(t, d[:, 4], lw=1.4, label=r"$\rho_{22}$ (excited)")
ax3.plot(t, d[:, 5], lw=1.4, label=r"$\rho_{11}$ (ground)")
ax3.plot(t, d[:, 3], "--", lw=0.9, label=r"$w=\rho_{22}-\rho_{11}$")
ax3.set_title(r"Gaussian $2\pi$-pulse: return to ground state",
              fontsize=10)
ax3.set_xlabel("time (ns)")
ax3.set_ylabel("population")
ax3.set_ylim(-1.1, 1.1)
ax3.grid(alpha=0.3)
ax3.legend(loc="center right", fontsize=8)

# ============ (1,1) 连续场末态：吸收 + 色散（各自归一化） ============
d = np.loadtxt("final_cw.dat")
x = d[:, 0]     # Delta/Gamma2
A = d[:, 1]     # 吸收
D = d[:, 2]     # 色散

An = A / A.max()                 # 峰值归一化到 1
Dn = D / np.abs(D).max()         # 极值归一化到 ±1

ax4.plot(x, An, lw=1.7, color="tab:red",  label=r"absorption  $A/A_{\max}$")
ax4.plot(x, Dn, lw=1.7, color="tab:blue", label=r"dispersion  $D/|D|_{\max}$")
ax4.axhline(0, color="k", lw=0.6)
ax4.set_xlabel(r"detuning  $\Delta/\Gamma_2$")
ax4.set_ylabel("normalized amplitude")
ax4.set_title(r"CW drive: final-state absorption and dispersion vs detuning",
              fontsize=10)
ax4.set_ylim(-1.15, 1.15)
ax4.grid(alpha=0.3)
ax4.legend(loc="upper right", fontsize=8)

fig.suptitle("Two-level atom: population dynamics and CW final-state spectra",
             fontsize=13)
fig.tight_layout()

if SAVE:
    fig.savefig("twolevel_overview.png", dpi=150)
    print("saved twolevel_overview.png")

plt.show()
