!-----------------------------------------------------------------------
! main.f90 -- Lorenz 吸引子双轨迹积分
!
!   轨迹 A: 初值 (1, 1, 1)
!   轨迹 B: 初值 (1+1e-6, 1, 1)   <- 微小扰动，用于演示初值敏感性
!
!   输出: lorenz_a.dat, lorenz_b.dat   (每行 x y z，不含时间列)
!-----------------------------------------------------------------------
program lorenz_main
  use mod_lorenz
  implicit none

  type(lorenz_params) :: p
  real(dp) :: ya(3), yb(3), h, t, t_end, sep, sep_max, sep_cross
  real(dp) :: o(3), cp(3), cm(3), t_cross
  integer  :: nstep, istep, nout, iu_a, iu_b, nwrite
  real(dp), parameter :: eps0 = 1.0e-6_dp

  !---------------- 参数 ----------------
  h     = 1.0e-3_dp          ! 步长（经典取值，RK4 足够）
  t_end = 100.0_dp           ! 总时长
  nstep = nint(t_end/h)
  nout  = 10                 ! 每 10 步输出一次 -> 20000 帧

  !---------------- 初值 ----------------
  ya = [1.0_dp, 1.0_dp, 1.0_dp]
  yb = ya
  yb(1) = yb(1) + eps0       ! 只扰动 x 分量

  !---------------- 解析诊断 ----------------
  call fixed_points(p, o, cp, cm)

  write(*,'(A)')        ' ===== Lorenz system ====='
  write(*,'(A,F8.4)')   ' sigma          = ', p%sigma
  write(*,'(A,F8.4)')   ' rho            = ', p%rho
  write(*,'(A,F8.4)')   ' beta           = ', p%beta
  write(*,'(A,F10.4)')  ' div f          = ', divergence(p)
  write(*,'(A,3F9.4)')  ' O              = ', o
  write(*,'(A,3F9.4)')  ' C+             = ', cp
  write(*,'(A,3F9.4)')  ' C-             = ', cm
  write(*,'(A,F8.4)')   ' h              = ', h
  write(*,'(A,I0)')     ' steps          = ', nstep
  write(*,'(A,ES10.3)') ' initial sep    = ', eps0

  !---------------- 积分并输出 ----------------
  open(newunit=iu_a, file='lorenz_a.dat', status='replace', action='write')
  open(newunit=iu_b, file='lorenz_b.dat', status='replace', action='write')

  t = 0.0_dp
  sep_max   = 0.0_dp
  sep_cross = 0.0_dp
  t_cross   = -1.0_dp
  nwrite    = 0

  do istep = 0, nstep
     if (mod(istep, nout) == 0) then
        write(iu_a,'(3ES17.8)') ya
        write(iu_b,'(3ES17.8)') yb
        nwrite = nwrite + 1
     end if

     ! 分离距离（相对初值扰动，做归一化）
     sep = norm2(ya - yb)
     if (sep > sep_max) sep_max = sep

     ! 首次放大到 1（即扰动增长 6 个数量级）的时刻
     if (t_cross < 0.0_dp .and. sep >= 1.0_dp) then
        t_cross   = t
        sep_cross = sep
     end if

     if (istep == nstep) exit
     call rk4_step(ya, h, p)
     call rk4_step(yb, h, p)
     t = t + h
  end do

  close(iu_a)
  close(iu_b)

  !---------------- 结果汇总 ----------------
  write(*,'(A)')        ' ----- diagnostics -----'
  write(*,'(A,3F10.5)') ' final A        = ', ya
  write(*,'(A,3F10.5)') ' final B        = ', yb
  write(*,'(A,ES12.4)') ' max separation = ', sep_max
  if (t_cross > 0.0_dp) then
     write(*,'(A,F8.3)')   ' t(sep=1)       = ', t_cross
     write(*,'(A,F8.3)')   ' pred. t(sep=1) = ', log(1.0_dp/eps0)/max_lyapunov_ref()
     write(*,'(A,F8.4)')   ' lambda_est     = ', log(sep_cross/eps0)/t_cross
     write(*,'(A,F8.4)')   ' lambda_ref     = ', max_lyapunov_ref()
  else
     write(*,'(A)')        ' separation never reached 1 in this window'
  end if
  write(*,'(A,I0,A)')   ' wrote ', nwrite, ' frames per trajectory'
  write(*,'(A)')        ' output -> lorenz_a.dat, lorenz_b.dat'
end program lorenz_main