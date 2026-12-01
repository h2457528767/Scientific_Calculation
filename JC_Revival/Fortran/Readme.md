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
W(t) = sum_n p_n cos(2 g sqrt(n+1) t)
相干态: p_n = e^{-nbar} nbar^n / n!   (泊松)
热态:   p_n = nbar^n / (nbar+1)^{n+1} (Bose-Einstein)
t_c = sqrt(2)/g,  t_R = 2 pi sqrt(nbar)/g

## 依赖
    sudo apt install -y gfortran python3-numpy python3-matplotlib python3-tk
