!-----------------------------------------------------------------------
! main.f90 -- 二能级原子布居动力学驱动
!   用法: ./twolevel [mode]
!     mode = 1 : 方波（阶跃开启），观察拉比振荡 -> 饱和稳态
!     mode = 2 : 高斯 pi  脉冲，布居完全反转后按 T1 衰减
!     mode = 3 : 高斯 2pi 脉冲，布居完全回到基态
!-----------------------------------------------------------------------
program twolevel
  use mod_obe
  implicit none

  type(obe_params) :: p
  real(dp) :: y(3), t, h, t_end, rho22, rho11, max_rho22, rho22_end
  real(dp) :: pi, area
  integer  :: mode, nsteps, nout, istep, iu
  character(len=64)  :: arg, fname

  pi = acos(-1.0_dp)

  !---------------- 工况选择 ----------------
  mode = 1
  call get_command_argument(1, arg)
  if (len_trim(arg) > 0) read(arg, *) mode

  !---------------- 缺省原子/光场参数 ----------------
  p%gamma1 = 2.0e7_dp          ! T1 = 50 ns
  p%gamma2 = 1.0e7_dp          ! T2 = 100 ns   (满足 Gamma2 >= Gamma1/2)
  p%omega0 = 1.0e9_dp          ! Omega0 = 1e9 rad/s  (~159 MHz)
  p%delta  = 0.0_dp            ! 共振

  select case (mode)
  case (1)
     p%drive = 1
     p%t_on  = 0.0_dp
     p%t_off = huge(1.0_dp)
     t_end   = 600.0e-9_dp       ! 200 ns -> 1 us，稳态收敛到 ~1e-7
     h       = 1.0e-12_dp      ! 1 ps
  case (2, 3)
     p%drive = 2
     area    = merge(1.0_dp, 2.0_dp, mode == 2)   ! pi 或 2pi 脉冲面积
     p%tau   = area*sqrt(pi)/p%omega0             ! 面积 = Omega0*tau*sqrt(pi)
     p%t0    = 5.0_dp*p%tau
     t_end   = 12.0_dp*p%tau
     h       = p%tau/2000.0_dp
  case default
     stop 'ERROR: mode must be 1, 2 or 3'
  end select

  !---------------- 初值：全部处于基态 ----------------
  y = [0.0_dp, 0.0_dp, -1.0_dp]     ! w = -1  =>  rho11 = 1
  t = 0.0_dp

  nsteps = nint(t_end/h)
  h      = t_end/real(nsteps, dp)   ! 让步长与总时长严格对齐
  nout   = max(1, nsteps/2000)      ! 最多输出约 2000 帧

  write(fname, '("pop_mode", I1, ".dat")') mode
  open(newunit=iu, file=trim(fname), status='replace', action='write')
  write(iu, '(A)') '#        t[s]                u                 v' // &
                   '                 w             rho22             rho11'

  max_rho22 = -1.0_dp
  do istep = 0, nsteps
     rho22 = 0.5_dp*(1.0_dp + y(3))
     rho11 = 0.5_dp*(1.0_dp - y(3))
     max_rho22 = max(max_rho22, rho22)

     if (mod(istep, nout) == 0) then
        write(iu, '(6ES17.8)') t, y(1), y(2), y(3), rho22, rho11
     end if

     if (istep == nsteps) exit
     call rk4_step(t, y, h, p)
  end do
  close(iu)

  rho22_end = 0.5_dp*(1.0_dp + y(3))

  !---------------- 诊断信息 ----------------
  write(*, '(A, I0)')      ' mode              = ', mode
  write(*, '(A, ES12.4)')  ' Delta      [rad/s]= ', p%delta
  write(*, '(A, ES12.4)')  ' Omega0     [rad/s]= ', p%omega0
  write(*, '(A, ES12.4)')  ' Gamma1     [1/s]  = ', p%gamma1
  write(*, '(A, ES12.4)')  ' Gamma2     [1/s]  = ', p%gamma2
  write(*, '(A, I0)')      ' steps             = ', nsteps
  write(*, '(A, ES12.4)')  ' dt         [s]    = ', h
  write(*, '(A, ES12.4)')  ' max rho22         = ', max_rho22
  write(*, '(A, ES12.4)')  ' rho22(t_end)      = ', rho22_end
  write(*, '(A, ES12.4)')  ' trace error       = ', &
        abs(0.5_dp*(1.0_dp+y(3)) + 0.5_dp*(1.0_dp-y(3)) - 1.0_dp)
  if (mode == 1) then
     write(*, '(A, ES12.4)') ' rho22 steady (ana)= ', 0.5_dp*(1.0_dp + w_steady(p))
  end if
  write(*, '(A, A)') ' output -> ', trim(fname)

end program twolevel
