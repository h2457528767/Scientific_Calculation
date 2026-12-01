# Jaynes-Cummings: Collapse and Revival (Fortran 2018)

## 编译与运行
    make            # 编译
    make run        # 生成 4 个工况数据
    make verify     # RK4 积分验证解析解
    make plot       # 弹窗显示（数据不存在时自动先算）
    make plot-save  # 弹窗 + 保存 PNG
    make debug      # 带边界检查的调试版
    make clean

## 文件
    mod_jc.f90       光子数分布、反转演化、时间尺度、RK4 验证
    main.f90         4 工况扫描 + 验证模式
    scripts/plot.py  4 子图 + 光子数分布

## 物理
$$
W(t) = \sum_{n=0}^\infty p_n\cos\left(2g\sqrt{n+1}\,t\right),\qquad p_n = |c_n|^2
$$
相干态: 
$$
p_n = e^{-\bar n}\frac{\bar n^{\,n}}{n!},\qquad \bar n = |\alpha|^2
$$
热态 (Bose-Einstein) :   
$$
p_n^{\rm th} = \frac{\bar n^{\,n}}{(\bar n+1)^{n+1}} 
$$

$t_c = \sqrt{2}/g,  t_R = 2 \pi \sqrt{\bar n}/g$

## 依赖
```bash
    sudo apt install -y gfortran python3-numpy python3-matplotlib python3-tk
```
