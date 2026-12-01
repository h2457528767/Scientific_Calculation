#!/usr/bin/env python3
"""
Lorenz 吸引子可视化（弹窗显示，不落盘）

  子图 1: 3D 相空间轨迹（按时间着色）
  子图 2: x(t) 双轨迹对比 —— 前段重合、后段分岔
  子图 3: 分离距离 log10|Δ| 随时间 —— 线性段斜率即 Lyapunov 指数

用法: python3 scripts/plot.py [--save]
      --save  额外保存 lorenz.png（默认不保存）
"""
import sys
import numpy as np
import matplotlib
try:
    matplotlib.use("TkAgg")        # 树莓派桌面优先 Tk 后端
except Exception:
    pass
import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d import Axes3D   # noqa: F401  (注册 3d 投影)

SAVE = "--save" in sys.argv
H      = 1.0e-3      # 与 main.f90 中的步长一致
NOUT   = 10          # 与 main.f90 中的 nout 一致

# ---------------------------------------------------------------- 读数据
a = np.loadtxt("lorenz_a.dat")
b = np.loadtxt("lorenz_b.dat")
n = min(len(a), len(b))
a, b = a[:n], b[:n]
t = np.arange(n) * H * NOUT          # 每帧对应的时间

# 3D 轨迹降采样，避免树莓派上旋转卡顿
step3d = max(1, n // 6000)
ad = a[::step3d]

# ---------------------------------------------------------------- 画布
fig = plt.figure(figsize=(13, 8))

# ---- (1) 3D 相空间 ----
ax1 = fig.add_subplot(2, 2, 1, projection="3d")
ax1.plot(ad[:, 0], ad[:, 1], ad[:, 2], lw=0.4, color="steelblue", alpha=0.85)
ax1.scatter(0, 0, 0, color="k", s=18, marker="o", label="O")
r = np.sqrt(8.0 / 3.0 * 27.0)
ax1.scatter([r, -r], [r, -r], [27, 27], color="crimson", s=30,
            marker="^", label=r"$C_\pm$")
ax1.set_xlabel("x"); ax1.set_ylabel("y"); ax1.set_zlabel("z")
ax1.set_title(r"Phase space ($\sigma$=10, $\rho$=28, $\beta$=8/3)", fontsize=10)
ax1.legend(loc="upper left", fontsize=8)

# ---- (2) x(t) 双轨迹 ----
ax2 = fig.add_subplot(2, 2, 2)
ax2.plot(t, a[:, 0], lw=0.6, color="steelblue", label="A: (1, 1, 1)")
ax2.plot(t, b[:, 0], lw=0.6, color="darkorange", alpha=0.8,
         label=r"B: (1+$10^{-6}$, 1, 1)")
ax2.set_xlabel("time")
ax2.set_ylabel("x(t)")
ax2.set_title("Two trajectories: identical, then diverge", fontsize=10)
ax2.grid(alpha=0.3)
ax2.legend(loc="upper right", fontsize=8)

# ---- (3) 分离距离（半对数） ----
ax3 = fig.add_subplot(2, 2, 3)
sep = np.linalg.norm(a - b, axis=1)
sep = np.maximum(sep, 1e-16)
ax3.semilogy(t, sep, lw=0.8, color="crimson")
ax3.axhline(1.0, color="gray", ls=":", lw=0.8)
# 线性增长段拟合（sep 在 1e-5 ~ 1e-1 之间）
mask = (sep > 1e-5) & (sep < 1e-1)
if mask.sum() > 10:
    slope, icpt = np.polyfit(t[mask], np.log10(sep[mask]), 1)
    lam = slope * np.log(10.0)
    ax3.plot(t[mask], 10**(icpt + slope * t[mask]), "k--", lw=1.0,
             label=rf"fit: $\lambda$ = {lam:.3f}")
    ax3.legend(loc="lower right", fontsize=8)
ax3.set_xlabel("time")
ax3.set_ylabel(r"$|\Delta y|$")
ax3.set_title(r"Separation growth $\to$ Lyapunov exponent", fontsize=10)
ax3.grid(alpha=0.3, which="both")

# ---- (4) z(t) 时间序列（看吸引子的"翻面"） ----
ax4 = fig.add_subplot(2, 2, 4)
ax4.plot(t, a[:, 2], lw=0.5, color="seagreen")
ax4.set_xlabel("time")
ax4.set_ylabel("z(t)")
ax4.set_title("z(t): irregular switching between lobes", fontsize=10)
ax4.grid(alpha=0.3)

fig.suptitle("Lorenz attractor — RK4, h = 1e-3", fontsize=12)
fig.tight_layout()

if SAVE:
    fig.savefig("lorenz.png", dpi=150)
    print("saved lorenz.png")

plt.show()
