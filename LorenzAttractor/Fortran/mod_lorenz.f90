!-----------------------------------------------------------------------
! mod_lorenz.f90 -- Lorenz (1963) 系统的右端项、RK4 步进与解析诊断量
!
!   dx/dt = sigma*(y - x)
!   dy/dt = x*(rho - z) - y
!   dz/dt = x*y - beta*z
!
!   经典参数: sigma=10, rho=28, beta=8/3  ->  混沌吸引子
!-----------------------------------------------------------------------
module mod_lorenz
  implicit none
  private
  public :: dp, lorenz_params, lorenz_rhs, rk4_step, &
            divergence, fixed_points, max_lyapunov_ref

  integer, parameter :: dp = kind(1.0d0)

  type :: lorenz_params
     real(dp) :: sigma = 10.0_dp            ! Prandtl 数
     real(dp) :: rho   = 28.0_dp            ! Rayleigh 数
     real(dp) :: beta  = 8.0_dp/3.0_dp      ! 几何因子
  end type lorenz_params

contains

  !> 右端项  y = [x, y, z]
  pure function lorenz_rhs(y, p) result(dy)
    real(dp),         intent(in) :: y(3)
    type(lorenz_params), intent(in) :: p
    real(dp) :: dy(3)

    dy(1) = p%sigma*(y(2) - y(1))
    dy(2) = y(1)*(p%rho - y(3)) - y(2)
    dy(3) = y(1)*y(2) - p%beta*y(3)
  end function lorenz_rhs

  !> 经典四阶 Runge-Kutta 单步（定步长）
  pure subroutine rk4_step(y, h, p)
    real(dp),         intent(inout) :: y(3)
    real(dp),         intent(in)    :: h
    type(lorenz_params), intent(in) :: p
    real(dp) :: k1(3), k2(3), k3(3), k4(3)

    k1 = lorenz_rhs(y,                p)
    k2 = lorenz_rhs(y + 0.5_dp*h*k1,  p)
    k3 = lorenz_rhs(y + 0.5_dp*h*k2,  p)
    k4 = lorenz_rhs(y + h*k3,         p)

    y = y + (h/6.0_dp)*(k1 + 2.0_dp*k2 + 2.0_dp*k3 + k4)
  end subroutine rk4_step

  !> 相空间体积收缩率  div f = -sigma - 1 - beta  （与状态无关，恒为负）
  pure function divergence(p) result(div)
    type(lorenz_params), intent(in) :: p
    real(dp) :: div

    div = -p%sigma - 1.0_dp - p%beta
  end function divergence

  !> 三个不动点：原点 O 与 C± = (±sqrt(beta*(rho-1)), ±..., rho-1)
  pure subroutine fixed_points(p, o, cplus, cminus)
    type(lorenz_params), intent(in)  :: p
    real(dp),            intent(out) :: o(3), cplus(3), cminus(3)
    real(dp) :: r

    o = 0.0_dp
    if (p%rho > 1.0_dp) then
       r = sqrt(p%beta*(p%rho - 1.0_dp))
       cplus  = [ r,  r, p%rho - 1.0_dp]
       cminus = [-r, -r, p%rho - 1.0_dp]
    else
       cplus  = 0.0_dp
       cminus = 0.0_dp
    end if
  end subroutine fixed_points

  !> 经典参数下的最大 Lyapunov 指数参考值（文献值，用于对照）
  pure function max_lyapunov_ref() result(lam)
    real(dp) :: lam
    lam = 0.9056_dp
  end function max_lyapunov_ref

end module mod_lorenz
