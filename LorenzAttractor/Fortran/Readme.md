# Lorenz Attractor (Fortran 2018 + RK4)

## 编译与运行
    make            # 编译
    make run        # 积分并输出轨迹数据
    make plot       # 弹窗显示（数据不存在时自动先算）
    make plot-save  # 弹窗 + 保存 lorenz.png
    make debug      # 带边界检查的调试版
    make clean

## 文件
    mod_lorenz.f90   参数类型、RHS、RK4、解析诊断
    main.f90         双轨迹积分（初值差 1e-6）
    scripts/plot.py  4 子图可视化

## 参数
默认 sigma=10, rho=28, beta=8/3（经典混沌参数）
步长 h=1e-3，总时长 t=200，每 10 步输出一帧

## 依赖
    sudo apt install -y gfortran python3-numpy python3-matplotlib python3-tk
