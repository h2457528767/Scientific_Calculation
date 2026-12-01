!-----------------------------------------------------------------------
! mod_obe.f90 -- 二能级原子光学布洛赫方程 (Optical Bloch Equations)
!
!   du/dt = -Delta*v - Gamma2*u
!   dv/dt =  Delta*u + Omega(t)*w - Gamma2*v
!   dw/dt = -Omega(t)*v - Gamma1*(w + 1)
!
!   rho22 = (1+w)/2 ,  rho11 = (1-w)/2
!-----------------------------------------------------------------------
module mod_obe
  implicit none
  private
  public :: dp, obe_params, obe_rhs, rk4_step, rabi_omega, w_steady

  integer, parameter :: dp = kind(1.0d0)

  type :: obe_params
     real(dp) :: delta  = 0.0_dp        ! 失谐 Delta = w_L - w_0  [rad/s]
     real(dp) :: omega0 = 1.0e9_dp      ! 拉比频率峰值 Omega0     [rad/s]
     real(dp) :: gamma1 = 2.0e7_dp      ! 自发辐射率 Gamma1 = 1/T1 [1/s]
     real(dp) :: gamma2 = 1.0e7_dp      ! 退相干率   Gamma2 = 1/T2 [1/s]
     real(dp) :: t_on   = 0.0_dp        ! 方波开启时刻 [s]
     real(dp) :: t_off  = huge(1.0_dp)  ! 方波关闭时刻 [s]
     real(dp) :: t0     = 0.0_dp        ! 高斯脉冲中心 [s]
     real(dp) :: tau    = 1.0e-9_dp     ! 高斯脉冲宽度 [s]
     integer  :: drive  = 1             ! 1=方波, 2=高斯
  end type obe_params

contains

  !> 时变拉比频率
  pure function rabi_omega(t, p) result(om)
    real(dp),         intent(in) :: t
    type(obe_params), intent(in) :: p
    real(dp) :: om

    select case (p%drive)
    case (1)                                   ! 方波（阶跃开启）
       if (t >= p%t_on .and. t < p%t_off) then
          om = p%omega0
       else
          om = 0.0_dp
       end if
    case (2)                                   ! 高斯脉冲
       om = p%omega0 * exp(-((t - p%t0)/p%tau)**2)
    case default
       om = 0.0_dp
    end select
  end function rabi_omega

  !> OBE 右端项  y = [u, v, w]
  pure function obe_rhs(t, y, p) result(dy)
    real(dp),         intent(in) :: t
    real(dp),         intent(in) :: y(3)
    type(obe_params), intent(in) :: p
    real(dp) :: dy(3), om

    om    = rabi_omega(t, p)
    dy(1) = -p%delta*y(2) - p%gamma2*y(1)
    dy(2) =  p%delta*y(1) + om*y(3) - p%gamma2*y(2)
    dy(3) = -om*y(2) - p%gamma1*(y(3) + 1.0_dp)
  end function obe_rhs

  !> 经典四阶 Runge-Kutta 单步
  pure subroutine rk4_step(t, y, h, p)
    real(dp),         intent(inout) :: t
    real(dp),         intent(inout) :: y(3)
    real(dp),         intent(in)    :: h
    type(obe_params), intent(in)    :: p
    real(dp) :: k1(3), k2(3), k3(3), k4(3)

    k1 = obe_rhs(t,           y,                p)
    k2 = obe_rhs(t + 0.5_dp*h, y + 0.5_dp*h*k1, p)
    k3 = obe_rhs(t + 0.5_dp*h, y + 0.5_dp*h*k2, p)
    k4 = obe_rhs(t + h,        y + h*k3,        p)

    y = y + (h/6.0_dp)*(k1 + 2.0_dp*k2 + 2.0_dp*k3 + k4)
    t = t + h
  end subroutine rk4_step

  !> 方波驱动下的稳态布居反转（仅用于终端诊断打印）
  pure function w_steady(p) result(w)
    type(obe_params), intent(in) :: p
    real(dp) :: w, s

    s = p%omega0**2 * p%gamma2 / (p%gamma1*(p%delta**2 + p%gamma2**2))
    w = -1.0_dp/(1.0_dp + s)
  end function w_steady

end module mod_obe
