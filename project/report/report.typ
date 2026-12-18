#import "@preview/stellar-springer-nature:0.1.0": article, bmhead

#show: article.with(
  title: [A predictive safety filter for a reversing truck],
  authors: (
    (name: "Nathan Mutin (407923)", affiliations:()),
    (name: "Maroun Hindieh (428620)", affiliations:()),
    (name: "Albert Thaury (430021)", affiliations:()),
  ),
)
#set text(lang: "en")

= Model of the truck-trailer system

#figure(
  image("../figures/anatomy.svg", width: 60%),
  caption: [Top view of the truck and its trailer, with the
    state $x = (p_y, theta, Phi)$ and the steering.]
) <model-anatomy>

The system is defined by the state vector $x = vec(p_y, theta, Phi) in RR^3$ and control $u in RR$ which follows the following non-linear equations:

$
&p_y' = d(cos Phi + M u sin Phi) sin theta \
&theta' = d/L_1 (sin Phi - M u cos Phi) \
&Phi' = d u - theta'
$

== Why is reversing so much harder than driving forward ?

=== Linearized system

Around $x=0$ and $u=0$, the system can be linearized to obtain:

$
vec(p_y', theta', Phi') approx underbrace(mat(0, d, 0; 0, 0, d/L_1; 0, 0, -d/L_1), = A_c) vec(p_y, theta, Phi) + underbrace(vec(0, -(M d)/L_1, d(1+M/L_1)), = B_c) u
$

=== Eigenvalues of the linearized system

$A_c$ is triangular, hence the spectrum of $A_c$ is composed of its diagonal entries ${0, -d/L_1}$. The corresponding eigenspaces are :

- $E_0 = "Span"{vec(1, 0, 0)}$ : the value of $p_y$ has no influence on the system dynamics which is invariant by translation

- $E_(-d/L_1) = "Span"{vec(L_1, -1, 1)}$ : the component of $x$ along this axis will be exponentially damped or amplified

When $Phi = 0$, the trailer heading remains constant.
A nonzero heading causes lateral drift since $p_y' = d theta$.

=== Truck-trailer angle dynamics

In the absence of input $u$, the angle $Phi$ between the truck and its trailer is such that, for small values : $Phi' = -d/L_1 Phi$. The solution of this differential equation is

$ Phi(s) = Phi_0 e^(-d/L_1 s) $

Going forward, the angle reaches zero at a rate $-1/L_1 = -0.2222 " m"^(-1)$. Driving in reverse direction amplifies the angle at the same rate.
Solving the non-linear equation, we obtain the same rate $-0.2222 " m"^(-1)$ forward and $+0.2221 " m"^(-1)$ reverse. The reverse rate deviates from the linear one; while increasing, the angle starts to move out of the small angle approximation.

#figure(
  image("outputs/1.1_growth.pdf", width: 50%),
  caption: [Hitch angle of the full model over 10 m from
    $Phi_0 = 1 degree$, forward and in reverse, on a
    logarithmic scale.]
) <model-growth>

=== Conclusion

 When driving forward, small deviations of the hitch angle decay exponentially, naturally aligning the truck and trailer. In reverse, these deviations are amplified, requiring continuous steering corrections from the driver.


== Past which hitch angle is the trailer lost ?

For a constant steering $u$, equilibria of the truck-trailer angle are obtained when

$
&Phi' = 0 = d u - d/L_1 (sin Phi - M u cos Phi) \
arrow.double.l.r &sin Phi - M u cos Phi = L_1 u
$

Hence, the steady-state relationship between the steering and the hitch angle is

$ u = (sin Phi) / (L_1 + M cos Phi) $

=== Jackknife angle

The maximum steering curvature is given by

$ u_max = tan(delta_max)/L_0 = tan(35°)/5.5 $

The jackknife angle $Phi_J$ corresponds to the equilibrium at full lock, and therefore satisfies

$ sin Phi_J - u_max (L_1 + M cos Phi_J) = 0 $

Using Brent's method, we obtain a jackknife angle of
45.06°, which matches the experimental value.

#figure(
  image("outputs/1.2_equilibria.pdf", width: 50%),
  caption: [Steady-state relationship between the steering and the hitch angle]
)

The largest absolute value of $Phi'$ at the end of the
simulations is $1.24 times 10^(-9)$ deg/m, confirming
that the hitch angle has reached its equilibrium.

=== Stability of the equilibrium

The stability of the equilibrium can be studied by
differentiating the hitch angle dynamics with respect
to $Phi$:

$ frac(partial Phi', partial Phi)
= -d/L_1 (M u sin Phi + cos Phi) $

Around the equilibrium, this derivative is negative
when driving forward and positive when reversing.
The equilibrium is therefore stable in forward driving
and unstable in reverse driving.

=== Conclusion

When reversing beyond the jackknife angle, even full
counter-steering cannot reduce the absolute value of
the hitch angle. Continuing to reverse would eventually
lead to a collision between the truck and its trailer
at the physical limit of 60°.

The driver must therefore stop reversing and drive
forward to reduce the hitch angle before reversing again.

= The linear filter

== Design of the linear filter

+ Figure @linear-sets shows the projections of the state
  constraint set $X$ and the terminal invariant set $X_f$
  in reverse for the two LQR weightings.

  #figure(
    image("outputs/2.1_terminal_sets.pdf", width: 95%),
    caption: [Projections of the state constraint set $X$
      and terminal set $X_f$ for both LQR weightings.]
  ) <linear-sets>

  The set $X$ remains unchanged since the state constraints
  are independent of the LQR weights. However, changing
  $Q$ modifies the feedback gain $K$ and therefore the
  terminal invariant set.

  With $Q = I_3$, the terminal set allows relatively small
  lateral displacements (approximately $plus.minus 1.1$ m).
  Increasing the weights on the angles to
  $Q = op("diag")(1,100,100)$ extends this range to
  approximately $plus.minus 3.7$ m, while reducing the range
  of admissible trailer headings.

  This is consistent with the controller prioritizing angular
  stabilization over lateral position. Neither terminal set
  necessarily contains the other.

+ We measured the accepted hitch angle by bisection for
  different prediction horizons, starting from
  $x_0 = (0,0,phi)$ with $u_D = 0$.

  #figure(
    image("outputs/2.1_accepted_angle.pdf", width: 60%),
    caption: [Accepted hitch angle as a function of the
      prediction horizon for both LQR weightings.]
  ) <linear-tuning>

  The accepted hitch angle increases with $N$, as a longer
  horizon gives the truck more distance to reach the terminal
  set while satisfying the constraints. A feasible plan can
  also be extended by applying the terminal control law,
  which explains why increasing the horizon cannot reduce
  the theoretical feasible set.

  For both weightings, the accepted angle eventually
  saturates at approximately $30.74 degree$. It can exceed
  $30 degree$ because the state constraints are not imposed
  on the initial state $x_0$. The controller only needs to
  bring the hitch angle within the admissible range by the
  first prediction step.

  The LQR weights affect the feasible set indirectly through
  the gain $K$ and the terminal set $X_f$. Increasing the
  angular weights reduces the accepted angle for short
  horizons but improves it for intermediate horizons.

  We selected the following tuning:

  $
    N = 30, quad
    Q = mat(1,0,0; 0,100,0; 0,0,100), quad
    R = mat(1).
  $

  This corresponds to a prediction distance of $7.5$ m
  and achieves the maximum measured accepted angle with
  the shortest tested horizon reaching that value.

+ The selected tuning achieves an accepted hitch angle of
  approximately $30.74 degree$, satisfying the minimum
  requirement of $30 degree$.

  All three benchmark drivers completed $80.01$ m without
  crashing. Therefore, both specifications are satisfied.
  All five automated tests for the linear filter also passed.


== The linear filter in closed loop

+ With the selected tuning, failed solves were observed
  for two of the three benchmark drivers.

  - Constant driver: 59 failed solves. The first failure
    occurred after 16.75 m, with a hitch angle of
    $28.5 degree$. The truck travelled 14.75 m using
    its backup plans.

  - Weaving driver: 16 failed solves. The first failure
    occurred after 16.75 m, with a hitch angle of
    $29.0 degree$. The truck travelled 4.00 m using
    its backup plans.

  - Switching driver: no failed solves and no distance
    travelled using the backup plan.

  Recursive feasibility assumes that the prediction model
  represents the actual system dynamics. However, the truck
  follows nonlinear dynamics, whereas the filter predicts
  its evolution using a linear approximation.

  Consequently, the actual successor state may differ from
  the predicted one, especially at large hitch angles.
  The shifted plan is therefore not necessarily feasible
  from the measured state. Numerical solver inaccuracies
  may also contribute to failed solves.

+ When a solve fails, the truck applies the next control
  input from the last successful plan instead of the
  driver's requested input. This allows it to continue
  driving while attempting to find a new feasible plan
  at each grid crossing.

  If the backup sequence is exhausted and no new feasible
  plan is found, the truck brakes because no further safe
  input sequence is available.

  Although the constant and weaving drivers used their
  backup plans, all three drivers completed the benchmark
  without crashing.

= The tube filter

== Design of the tube filter

+ The final tuning of the tube filter is

  $
    N = 40, quad Q = upright("diag")(0.01, 1, 1),
    quad R = 1, quad "angle_lim" = 20 degree.
  $

  We started with identity matrices for $Q$ and $R$, 
  a horizon of 40 steps and an angle limit of 15°.
  We first increased the angle limit while keeping 
  the other parameters unchanged.

  #figure(
    table(
      columns: (1fr, 1fr, 1fr, 1fr),
      align: center,
      table.header(
        [Angle limit],
        [Remaining steering],
        [Tightened hitch bound],
        [Accepted angle],
      ),
      [15°], [61.23%], [10.15°], [15.00°],
      [20°], [24.30%], [10.53°], [18.33°],
      [22°], [5.11%], [10.12°], [13.92°],
      [25°], [Infeasible], [-], [-],
    ),
    caption: [Tube filter with $Q = I$, $R = 1$ and $N = 40$, for
      several angle limits.]
  ) <tube-angle-lim>

  Increasing the angle limit increases the 
  linearization error and therefore the steering 
  capacity required by the ancillary controller.
  At 25°, the tightened constraints become infeasible.

  We then fixed the angle limit at 20° and decreased 
  the weight of the lateral position error in $Q$.

  #figure(
    table(
      columns: (1fr, 1fr, 1fr, 1fr),
      align: center,
      table.header(
        [$Q$ diagonal],
        [Remaining steering],
        [Tightened hitch bound],
        [Accepted angle],
      ),
      [(1, 1, 1)], [24.30%], [10.53°], [18.33°],
      [(0.1, 1, 1)], [61.61%], [13.65°], [20.00°],
      [(0.01, 1, 1)], [78.07%], [15.78°], [20.00°],
      [(0.001, 1, 1)], [Infeasible], [-], [-],
    ),
    caption: [Tube filter with an angle limit of $20 degree$,
      $R = 1$ and $N = 40$, for several weights on the lateral
      position in $Q$.]
  ) <tube-q>

  Reducing the weight on the lateral position error 
  leaves more steering capacity for the nominal 
  trajectory and reduces the tightening of the hitch 
  angle constraint. However, reducing it too much 
  makes the tightened constraints infeasible.

  We selected $Q = upright("diag")(0.01, 1, 1)$ 
  because it satisfies the required steering capacity 
  and accepted hitch angle. Since all specifications 
  were met, we kept the initial values of $N$ and $R$.

+ With the final tuning, the filter accepts an initial
  hitch angle of 20°, which was also verified directly 
  by solving the QP at this angle. The remaining 
  steering capacity in reverse is

  $
    tilde(u) / u_max = 78.07% > 70%.
  $

  All three scripted drivers completed 80.01 m 
  without crashing, without any failed solve and 
  without using the backup plan.

  Therefore, all three tuning specifications are 
  satisfied.

= The nonlinear filter

== Design of the nonlinear filter

+ We computed the invariance violation of the terminal set
  of Part 2 and of the terminal set of the nonlinear filter
  with `invariance_violation`, which maximizes, over $X_f$,
  how far the exact successor under $u = K x$ leaves each
  facet of $X_f$. A set passes when this value is at most
  $10^(-7)$.

  #figure(
    table(
      columns: (2fr, 1fr, 1fr),
      align: center,
      table.header([Terminal set], [Violation], [Check]),
      [Linear filter (Part 2), reverse], [$+1.37 times 10^(-2)$], [fails],
      [Linear filter (Part 2), forward], [$+1.11 times 10^(-3)$], [fails],
      [Nonlinear filter, reverse], [$-7.28 times 10^(-4)$], [passes],
      [Nonlinear filter, forward], [$-3.55 times 10^(-4)$], [passes],
    ),
    caption: [Invariance violations of the terminal sets
      under the exact kinematics.]
  ) <nonlinear-violation>

  The terminal set of Part 2 is the maximal invariant set of
  the linear closed loop $x_(k+1) = (A + B K) x_k$: its
  facets are tight, since states on its boundary are mapped
  exactly onto its boundary by the linear model. The exact
  kinematics add the linearization error $w_k$, which pushes
  some of these successors out of the set.

  Our set is the maximal _robust_ invariant set of
  $x_(k+1) = (A + B K) x_k + w_k$ with $w_k in W$. Each
  facet $a_j^top x <= b_j$ keeps a margin for the
  worst error, and the set lies inside
  $X inter {x : |K x| <= u_max}$, where $W$ was measured, so
  the exact successor stays inside. The violation is even
  negative, because $W$ is the worst error over the whole
  angle box and not only at the states on each facet.

+ The final tuning of the nonlinear filter is

  $
    N = 60, quad
    Q = upright("diag")(1, 100, 100), quad
    R = 1, quad "angle_lim" = 15 degree.
  $

  We measured the accepted hitch angle by bisection, as in
  Part 2, for $N in {10, 20, 30, 40, 60, 80}$, for
  $"angle_lim" in {10, 15, 20, 25} degree$ and for the two
  weightings of Part 2. The filter is reset before each solve.

  #figure(
    image("outputs/4.1_accepted_angle.pdf", width: 100%),
    caption: [Accepted hitch angle of the nonlinear filter as
      a function of the prediction horizon, for several
      angle limits and both LQR weightings.]
  ) <nonlinear-tuning>

  - The horizon is the main lever: the accepted angle grows
    from about $20 degree$ at $N = 10$ to about $37 degree$
    at $N = 60$ to $80$.

  - The angle limit has little effect. A larger limit gives a
    larger box $|theta|, |phi| <= "angle_lim"$, but also a larger
    $W$, which shrinks the robust invariant set. With $Q = I$,
    there is no terminal set at $25 degree$. With
    $Q = upright("diag")(1, 100, 100)$, the set exists.

  - $Q = upright("diag")(1, 100, 100)$ performs better than
    $Q = I$ from $N = 20$ on. With $Q = I$, the accepted angle
    even decreases from $33.8 degree$ at $N = 60$ to
    $32.3 degree$ at $N = 80$. IPOPT is a local solver and
    fails to find plans that exist, so the measured angle is
    only a lower bound on the feasible set.

  We kept $N = 60$, which is a prediction distance of 15 m
  and the shortest tested horizon with a comfortable margin
  above the $33 degree$ spec. $N = 80$ gains less than
  $1 degree$ for a larger problem.

  *What limits the accepted angle?*

  - *The horizon and the terminal set.* With
    $Q = upright("diag")(1, 100, 100)$, the accepted angle keeps
    growing with $N$ (@nonlinear-tuning): $33.22 degree$ at
    $N = 40$, $36.65 degree$ at $N = 60$ and $37.38 degree$ at
    $N = 80$. Looking further ahead lets the plan reach $X_f$
    from larger angles, so at our horizon, what limits the
    accepted angle is reaching the terminal set in time.
    The terminal set cannot simply be enlarged
    either: $X_f$ lies inside $|theta|, |phi| <= "angle_lim"$,
    and it becomes empty for angle_lim between $20$ and $25 degree$ with
    $Q = I$ and for angle_lim between $25$ and $30 degree$ with
    $Q = upright("diag")(1, 100, 100)$.

  - *The corridor width, for an infinite horizon.* The gain
    flattens as $N$ grows, so an upper bound of about
    $37$ to $38 degree$ seems to remain even with an infinite
    horizon. We conjecture that it comes from the width of the
    corridor. The larger the hitch angle, the closer it is to the
    jackknife angle, and the more slowly full counter-steering
    straightens it. In a 12 m corridor, with an 8.4 m truck and
    a 6 m trailer, there is little room for
    this manoeuvre, so beyond some angle no plan stays between
    the walls.

  - *The jackknife angle* ($45.06 degree$) is the physical upper
    bound: beyond it, even full counter-steering increases the
    hitch angle (Part 1), whatever the horizon and the corridor.

  - *Not the $55 degree$ bound*: the accepted angle never comes
    close to it.

+ With the final tuning:

  - the accepted hitch angle is $36.65 degree >= 33 degree$;

  - the invariance violations of the terminal set are
    $-3.55 times 10^(-4)$ forward and $-7.28 times 10^(-4)$
    in reverse, both below $10^(-7)$ (@nonlinear-violation);

  - all three benchmark drivers completed 80 m without
    crashing, without any failed solve and without using the
    backup plan (@benchmark-table).

  Therefore, all three specifications are satisfied. The four
  automated tests of the nonlinear filter also pass.

== The three filters compared

+ @benchmark-table gives the benchmark of the three filters on
  the three drivers. Every run covered 80 m. The only failed solves
  occurred for the linear filter; the tube and
  nonlinear filters never failed.

  #figure(
    text(size: 7pt)[#table(
      columns: (auto, auto, auto, 1fr, 1fr, 1fr, 1fr, 1fr, 1fr, 1fr, 1fr),
      align: (left, left, center, right, right, right, right, right, right, right, right),
      table.header(
        [Driver], [Filter], [Outcome], [Backup (m)], [Failed solves],
        [Mean $Delta u slash u_max$], [Max $Delta u slash u_max$],
        [Max $|phi|$ (deg)], [Min wall margin (m)],
        [Median solve (ms)], [Max solve (ms)],
      ),
      [constant], [linear], [safe], [14.75], [59], [0.467], [1.289], [29.25], [0.099], [3.32], [47.90],
      [constant], [tube], [safe], [0.00], [0], [0.289], [1.185], [19.71], [1.236], [10.54], [222.29],
      [constant], [nonlinear], [safe], [0.00], [0], [0.490], [1.267], [32.44], [0.098], [21.41], [72.89],
      [weaving], [linear], [safe], [4.00], [16], [0.367], [1.497], [29.98], [0.113], [3.47], [23.67],
      [weaving], [tube], [safe], [0.00], [0], [0.345], [1.329], [19.92], [0.516], [8.33], [44.54],
      [weaving], [nonlinear], [safe], [0.00], [0], [0.497], [1.513], [35.12], [0.100], [19.33], [39.57],
      [switching], [linear], [safe], [0.00], [0], [0.741], [1.998], [29.98], [0.119], [3.29], [6.19],
      [switching], [tube], [safe], [0.00], [0], [0.980], [1.883], [19.92], [0.426], [7.79], [12.24],
      [switching], [nonlinear], [safe], [0.00], [0], [1.364], [1.998], [35.48], [0.100], [17.61], [59.43],
    )],
    caption: [Benchmark of the three filters on the three
      scripted drivers.]
  ) <benchmark-table>

  #figure(
    image("outputs/4.2_benchmark_constant.pdf", width: 80%),
    caption: [Hitch angle and steering with the constant driver.]
  ) <benchmark-constant>

  #figure(
    image("outputs/4.2_benchmark_weaving.pdf", width: 80%),
    caption: [Hitch angle and steering with the weaving driver.]
  ) <benchmark-weaving>

  #figure(
    image("outputs/4.2_benchmark_switching.pdf", width: 80%),
    caption: [Hitch angle and steering with the switching driver.]
  ) <benchmark-switching>

+ *Conservatism.* The tube filter is the most conservative: by design, the
  hitch angle never exceeds $20 degree$, and the truck stays
  at least 0.43 m from the walls, because both constraints are
  tightened by the tube. The
  linear filter lets the hitch reach its $30 degree$ bound and
  the truck reach the 0.1 m margin. The nonlinear filter is the
  least conservative: the hitch reaches $35.5 degree$ and the
  truck the 0.1 m margin, since it plans with the exact model
  and imposes the constraints at their true limits, without
  any tightening. This is consistente with the hypothesis that
  the corridor width limits the accepted angle.

  *Backup plan.* Only the linear filter needs its backup plan
  (14.75 m with the constant driver and 4.00 m with the weaving
  driver), because its model is wrong at large angles. The tube
  filter is robust to the linearization error, and the
  nonlinear filter has no model error, so the shifted plan
  should always remains feasible and both always find a new plan.

  *Changes to the steering.* The nonlinear filter changes the
  driver's steering most on average, for all three drivers
  (0.490, 0.497 and $1.364 u_max$, against at most 0.467, 0.367
  and $0.980 u_max$ for the others). The cost only penalizes
  the current deviation $(u_0 - u_D)^2$, so each filter lets
  the driver's input through as long as a safe plan exists.
  With the largest feasible set, the nonlinear filter lets the
  hitch reach $30$ to $35 degree$. There, the only safe plans
  left require full counter-steering over 6 to 8 m to
  straighten the hitch, as the long saturated steering phases
  in @benchmark-constant to @benchmark-switching show. Its
  interventions are later, but longer and stronger. The tube
  filter intervenes earlier, at smaller angles, where small
  corrections suffice. With the constant driver, it ends up
  driving straight, with a constant intervention equal to the
  driver's request, $0.29 u_max$.

+ We would put the nonlinear filter in a real truck. It is the
  only filter that is both reliable and not conservative: it
  never needed its backup plan, it leaves the driver the whole
  corridor and hitch angles up to $35 degree$, close to what can
  still be recovered, while the tube filter stops at
  $20 degree$ and stays more than 0.4 m from the walls. Its
  largest solve time is the only concern, but at maximum
  70  ms, it is still fast compared to the usual manoeuvre time
  of a truck.

  It has two weaknesses, which a real implementation should
  address. Its guarantee rests on the sampled bound $W$ and on
  a numerical invariance check, not on a proof, and IPOPT may
  fail to find a plan, so the backup and braking logic must be
  kept. Its solve times must also be verified on the embedded
  hardware of the truck.