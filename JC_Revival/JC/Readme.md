# JC 模型

物理模型 **旋波近似下的光学布洛赫方程（OBE）** 

数值方法 **定步长经典 RK4** 

输出数据由 Python 绘图。

---

## 一、物理模型

二能级原子 $\{|1\rangle,|2\rangle\}$，密度矩阵用实 Bloch 矢量表示：

$$
u=\rho_{12}+\rho_{21},\qquad v=-i(\rho_{12}-\rho_{21}),\qquad w=\rho_{22}-\rho_{11}
$$

旋波近似下的运动方程：

$$
\begin{aligned}
\dot u &= -\Delta\, v-\Gamma_2 u\\
\dot v &= \Delta\, u+\Omega(t)\,w-\Gamma_2 v\\
\dot w &= -\Omega(t)\,v-\Gamma_1 (w+1)
\end{aligned}
$$

其中 $\Delta=\omega_L-\omega_0$ 为激光失谐，$\Omega(t)$ 为拉比频率，$\Gamma_1=1/T_1$ 为自发辐射率，$\Gamma_2=1/T_2$ 为总退相干率（物理上要求 $\Gamma_2\ge\Gamma_1/2$）。布居由 $w$ 直接给出：

$$
\rho_{22}=\frac{1+w}{2},\qquad \rho_{11}=\frac{1-w}{2}
$$

稳态解析解（用于代码自检）：

$$
w_{\rm ss}=-\frac{1}{1+s},\qquad s=\frac{\Omega_0^2\,\Gamma_2}{\Gamma_1(\Delta^2+\Gamma_2^2)}
$$

---

## 二、工程结构

```
twolevel/
├── Makefile
├── mod_obe.f90        # 参数类型 + 右端项 + RK4 步进
├── main.f90           # 主程序：三种驱动工况
├── scripts/
│   └── plot.py        # 绘图
└── README.md
```

---

## 三、`mod_obe.f90`

---

## 四、`main.f90`

---

## 五、`Makefile`

---

## 六、`scripts/plot.py`

---

## 七、编译与运行

```bash
make            # 编译
make run        # 依次跑三种工况
make plot       # 绘图（需 numpy + matplotlib）
```


---

## 八、预期结果

| 工况 | 现象 | 关键数值 |
|---|---|---|
| mode 1 方波 | 拉比振荡（周期 $2\pi/\Omega_0\approx6.28$ ns）被 $\Gamma_1,\Gamma_2$ 阻尼，约 50 ns 后趋于饱和稳态 | $\rho_{22}^{\rm ss}\approx0.49990$，$s=\Omega_0^2/(\Gamma_1\Gamma_2)=5000$ |
| mode 2 π 脉冲 | 布居在脉冲结束时几乎完全翻转到 $\rho_{22}\approx1$，随后按 $e^{-t/T_1}$ 衰减 | 末态 $\rho_{22}\approx0.78$ |
| mode 3 2π 脉冲 | 布居先到 1 再回到 0，净效果为零 | 末态 $\rho_{22}\approx0$ |

`trace error` 应稳定在 $10^{-15}$ 量级

---

## 九、几点提示

1. **步长选取**：RK4 稳定域要求 $h\cdot\max(\Omega,\Gamma)\lesssim2.8$，本工程 $h\Omega_0=10^{-3}$，余量极大。若把 $\Omega_0$ 提到 $10^{11}$，记得同步缩小 $h$。
2. **$\Gamma_2\ge\Gamma_1/2$**：这是密度矩阵正定性的必要条件，改参数时别越界，否则会出现 $\rho_{22}>1$ 的非物理结果。
3. **脉冲面积的定义**：$\int\Omega\,dt=\Omega_0\tau\sqrt{\pi}$（高斯），代码里由 `area` 反解 $\tau$，改 $\Omega_0$ 时脉冲宽度会自动适配。
4. **失谐扫描**：把 `p%delta` 改成循环变量，记录末态 $\rho_{22}$，就得到**洛伦兹吸收线型**，半宽 $\Gamma_2\sqrt{1+s}$——这正是饱和吸收光谱里功率展宽的来源。
5. **真实光谱**，二能级需要补充：多普勒展宽（对速度做 Maxwell 平均）、激光线宽（$\Omega(t)$ 加相位噪声）、Zeeman 子能级与偏振选择定则（扩成 $(2J+1)^2$ 维密度矩阵）、以及三能级 $\Lambda$ 型 EIT。
