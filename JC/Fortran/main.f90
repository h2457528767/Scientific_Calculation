!-----------------------------------------------------------------------
! main.f90 -- 二能级原子布居动力学 + 连续场末态吸收/色散扫描
!
!   无参数      : 跑全部（mode 1,2,3 时间序列 + 连续场末态扫描）
!   ./twolevel 1: 方波驱动（拉比振荡 -> 饱和）
!   ./twolevel 2: 高斯 pi  脉冲
!   ./twolevel 3: 高斯 2pi 脉冲
!   ./twolevel 4: 连续场末态吸收/色散扫描
!-----------------------------------------------------------------------
program twolevel
  use mod_obe
  implicit none

  type(obe_params) :: p
  real(dp) :: pi
  integer  :: mode, nargs
  character(len=64) :: arg

  pi = acos(-1.0_dp)

  !---------------- 缺省原子/光场参数 ----------------
  p%gamma1 = 2.0e7_dp          ! T1 = 50 ns
  p%gamma2 = 1.0e7_dp          ! T2 = 100 ns  (Gamma2 >= Gamma1/2)
  p%omega0 = 1.0e9_dp          ! Omega0 = 1e9 rad/s
  p%delta  = 0.0_dp            ! 共振

  nargs = command_argument_count()
  if (nargs == 0) then
     call run_case(1, p)
     call run_case(2, p)
     call run_case(3, p)
     call scan_final_cw(p)
  else
     call get_command_argument(1, arg)
     read(arg, *) mode
     select case (mode)
     case (1, 2, 3)
        call run_case(mode, p)
     case (4)
        call scan_final_cw(p)
     case default
        write(*,'(A)') ' usage: ./twolevel [1|2|3|4]'
     end select
  end if

contains

  !> 时间序列工况（mode 1/2/3）
  subroutine run_case(mode, p)
    integer,          intent(in) :: mode
    type(obe_params), intent(in) :: p
    type(obe_params) :: pp
    real(dp) :: y(3), t, h, t_end, rho22, rho11, max_rho22, rho22_end, area
    integer  :: nsteps, nout, istep, iu
    character(len=64) :: fname

    pp = p

    select case (mode)
    case (1)
       pp%drive = 1
       pp%t_on  = 0.0_dp
       pp%t_off = huge(1.0_dp)
       t_end    = 400.0e-9_dp     ! 400 ns
       h        = 1.0e-12_dp      ! 1 ps
    case (2, 3)
       pp%drive = 2
       area     = merge(1.0_dp, 2.0_dp, mode == 2)   ! pi 或 2pi
       pp%tau   = area*sqrt(pi)/pp%omega0
       pp%t0    = 5.0_dp*pp%tau
       t_end    = 12.0_dp*pp%tau
       h        = pp%tau/2000.0_dp
    end select

    y = [0.0_dp, 0.0_dp, -1.0_dp]     ! 全部处于基态
    t = 0.0_dp

    nsteps = nint(t_end/h)
    h      = t_end/real(nsteps, dp)
    nout   = max(1, nsteps/2000)

    write(fname, '("pop_mode", I1, ".dat")') mode
    open(newunit=iu, file=trim(fname), status='replace', action='write')
    write(iu, '(A)') '# t[s] u v w rho22 rho11'

    max_rho22 = -1.0_dp
    do istep = 0, nsteps
       rho22 = 0.5_dp*(1.0_dp + y(3))
       rho11 = 0.5_dp*(1.0_dp - y(3))
       max_rho22 = max(max_rho22, rho22)

       if (mod(istep, nout) == 0) then
          write(iu, '(6ES17.8)') t, y(1), y(2), y(3), rho22, rho11
       end if

       if (istep == nsteps) exit
       call rk4_step(t, y, h, pp)
    end do
    close(iu)

    rho22_end = 0.5_dp*(1.0_dp + y(3))

    write(*, '(A, I0)')      ' --- case ', mode
    write(*, '(A, ES12.4)')  ' max rho22    = ', max_rho22
    write(*, '(A, ES12.4)')  ' rho22(t_end) = ', rho22_end
    write(*, '(A, ES12.4)')  ' trace error  = ', abs(rho22 + rho11 - 1.0_dp)
    if (mode == 1) then
       write(*, '(A, ES12.4)') ' rho22 steady = ', 0.5_dp*(1.0_dp + w_steady(pp))
    end if
    write(*, '(A, A)') ' output -> ', trim(fname)
  end subroutine run_case

  !> 连续场驱动（方波常开）：对每个失谐独立积分到 t_end，取末态
  subroutine scan_final_cw(p)
    type(obe_params), intent(in) :: p
    type(obe_params) :: pp
    integer,  parameter :: ndelta = 601
    real(dp), parameter :: tend   = 1.0e-6_dp      ! 1 us
    real(dp), parameter :: hh     = 1.0e-11_dp     ! 10 ps
    real(dp) :: dmax, delta, y(3), tt, lam, s0, halfw
    real(dp) :: amax, dabsmax, pmax
    integer  :: i, istep, ns, iu

    pp = p
    pp%drive = 1
    pp%t_on  = 0.0_dp
    pp%t_off = huge(1.0_dp)
    ! pp%omega0 保持 1.0e9（s0 = 5000，强饱和）

    ns    = nint(tend/hh)
    dmax  = 300.0_dp*pp%gamma2
    lam   = 0.5_dp*(pp%gamma1 + pp%gamma2)
    s0    = pp%omega0**2/(pp%gamma1*pp%gamma2)
    halfw = pp%gamma2*sqrt(1.0_dp + s0)

    write(*, '(A)')         ' --- case 4: CW-drive final-state scan (numerical only)'
    write(*, '(A, ES12.4)') ' Omega0      = ', pp%omega0
    write(*, '(A, F8.1)')   ' s0          = ', s0
    write(*, '(A, F7.2, A)')' HWHM        = ', halfw/pp%gamma2, ' Gamma2'
    write(*, '(A, F7.1, A)')' scan range  = +/-', dmax/pp%gamma2, ' Gamma2'
    write(*, '(A, ES12.4)') ' t_end  [s]  = ', tend
    write(*, '(A, ES12.4)') ' dt     [s]  = ', hh
    write(*, '(A, I0)')     ' steps/point = ', ns
    write(*, '(A, ES12.4)') ' e^(-lambda*t)= ', exp(-lam*tend)

    open(newunit=iu, file='final_cw.dat', status='replace', action='write')
    write(iu, '(A)') '# Delta/G2      A_num          D_num          rho22'

    amax    = 0.0_dp
    dabsmax = 0.0_dp
    pmax    = 0.0_dp

    do i = 1, ndelta
       delta   = -dmax + 2.0_dp*dmax*real(i-1,dp)/real(ndelta-1,dp)
       pp%delta = delta

       ! 从基态出发，独立积分到 t_end
       y  = [0.0_dp, 0.0_dp, -1.0_dp]
       tt = 0.0_dp
       do istep = 1, ns
          call rk4_step(tt, y, hh, pp)
       end do

       ! 归一化：A = -v*G2/Omega0, D = u*G2/Omega0
       write(iu, '(4ES16.8)') delta/pp%gamma2, &
             -y(2)*pp%gamma2/pp%omega0, y(1)*pp%gamma2/pp%omega0, &
             0.5_dp*(1.0_dp + y(3))

       amax    = max(amax,    abs(y(2))*pp%gamma2/pp%omega0)
       dabsmax = max(dabsmax, abs(y(1))*pp%gamma2/pp%omega0)
       pmax    = max(pmax,    0.5_dp*(1.0_dp + y(3)))
    end do
    close(iu)

    write(*, '(A, 3ES12.4)') ' max A, max|D|, max rho22 = ', amax, dabsmax, pmax
    write(*, '(A)') ' output -> final_cw.dat'
  end subroutine scan_final_cw

end program twolevel
