# JC 模型

物理模型 **旋波近似下的光学布洛赫方程（OBE）** 

数值方法 **定步长经典 RK4** 

输出数据由 Python 绘图。

---

## 物理模型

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



## 几点提示

1. **步长选取**：RK4 稳定域要求 $h\cdot\max(\Omega,\Gamma)\lesssim2.8$。
2. **$\Gamma_2\ge\Gamma_1/2$**：这是密度矩阵正定性的必要条件，改参数时别越界，否则会出现 $\rho_{22}>1$ 的非物理结果。
3. **失谐扫描**：把 `p%delta` 改成循环变量，记录末态 $\rho_{22}$，就得到**洛伦兹吸收线型**，半宽 $\Gamma_2\sqrt{1+s}$——这正是饱和吸收光谱里功率展宽的来源。
4. **真实光谱**，二能级需要补充：多普勒展宽（对速度做 Maxwell 平均）、激光线宽（$\Omega(t)$ 加相位噪声）、Zeeman 子能级与偏振选择定则（扩成 $(2J+1)^2$ 维密度矩阵）、以及三能级 $\Lambda$ 型 EIT。
