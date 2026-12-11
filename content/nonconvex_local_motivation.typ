#import "meta/gabri_notes.typ": *
#show: gabri_notes.with(
  lec_num: 17,
  date: [Fall 2026],
  title: "Nonconvex games: why local solutions?",
  instructor: [Weiqiang Zheng],
  extrathanks: [Section contributed by Michael Zhang (Task 3).],
)

// A standalone contribution to be combined with the other L17 sections.
// Task 4 supplies the formal local-equilibrium definitions and hardness results.

= Why restrict deviations? <sec-nonconvex-local-motivation>

An equilibrium condition compares each player's strategy with possible unilateral deviations. In a nonconvex game, ruling out profitable deviations everywhere can be computationally demanding. We therefore ask: can a player improve substantially by making a _small change_ to their current strategy?

Let player $i$ choose $vx_i$ from a compact convex set $X_i subset.eq RR^(d_i)$ and maximize a smooth utility $u_i$. Write $vx = (vx_i, vx_(-i))$. Here, nonconvexity refers to the optimization problem: $u_i$ need not be concave in $vx_i$, even though $X_i$ is convex. Equivalently, the loss $-u_i$ need not be convex.

== The cost of a global guarantee

At a global Nash equilibrium $vx^*$, every player must satisfy
$
  u_(i)(vx_i^*, vx_(-i)^*) >= u_(i)(vy_i, vx_(-i)^*)
  quad forall vy_i in X_i.
$
Here, _global_ describes each player's unilateral deviations; it does not mean jointly maximizing a common objective. Finding a best response with opponents fixed requires globally maximizing $u_(i)(dot, vx_(-i))$. Without concavity, this can be computationally hard. Even a one-player game contains this obstacle: its Nash equilibria are exactly the global maximizers of its utility.

Randomization and correlation do not by themselves eliminate this difficulty. In the one-player case, a coarse correlated equilibrium distribution $sigma$ must satisfy
$ EE_(vx ~ sigma)[u(vx)] >= u(vy) quad forall vy in X. $
Its expected utility must therefore equal the global maximum. Allowing a distribution has not relaxed the global comparison. Computational obstacles also hold more generally for classical equilibrium concepts in nonconcave games #citep(<cai2024tractable>). This motivates restricting deviations.

== Nearby deviations

Fix a radius $delta > 0$. Instead of comparing $vx_i$ with every point of $X_i$, compare it with feasible alternatives in
$ X_i inter B_(2)(vx_i, delta), $
where $B_(2)(vx_i, delta) = {vy_i : norm(vy_i - vx_i)_2 <= delta}$. The other players' strategies remain fixed. An approximation tolerance $epsilon.alt >= 0$ specifies how much utility improvement we are willing to allow within this neighborhood.

These parameters have different roles: $delta$ measures a distance in strategy space, while $epsilon.alt$ measures utility. A smaller radius tests fewer deviations; a smaller tolerance demands greater stability against the deviations being tested. If the radius covers the whole feasible set, the comparison is global again. The guarantee concerns individual deviations from the current profile, not an arbitrary sequence of moves that eventually leaves its neighborhood.

For a concave utility, exact local optimality already implies global optimality. Indeed, fix the opponents and write $f(vz) = u_(i)(vz, vx_(-i))$. If $f(vy) > f(vx_i)$, convexity of $X_i$ makes $vz_t = (1-t)vx_i + t vy$ feasible, and concavity gives
$
  f(vz_t) >= (1-t) f(vx_i) + t f(vy) > f(vx_i)
  quad (0 < t <= 1).
$
Taking $t$ arbitrarily small produces a profitable deviation arbitrarily close to $vx_i$. This argument explains why the distinction becomes substantive when concavity is lost. It concerns _exact_ local optimality; a fixed positive error tolerance need not give the same global guarantee.

== A local guarantee can miss a better strategy

#example[Nearby stability, distant improvement][
  Consider two players with $x in [-1,2]$, $y in [-1,1]$, and utilities
  $ u_(1)(x,y) = (2 + x^3 - x^2)/6, quad u_(2)(x,y) = 1-y^2. $
  Both utilities are smooth and take values in $[0,1]$. They are independent of the opponent's action so that we can isolate the effect of nonconcavity.

  At $(x,y) = (0,0)$, player 1 obtains $1/3$. For every $|x| <= 1$,
  $ u_(1)(x,0) - u_(1)(0,0) = frac(x^2 (x-1), 6) <= 0. $
  Player 2 cannot improve on $y=0$ either. Thus neither player benefits from any feasible unilateral deviation of distance at most $1$. Nevertheless, player 1 can switch to $x=2$ and obtain $1$, an improvement of $2/3$. The profile is stable against these nearby deviations, but it is not a global Nash equilibrium.
] <ex-nonconvex-local-gap>

#figure(
  image("figures/nonconvex_local_motivation/local_gap.svg", width: 90%,
    alt: "Player 1's utility (2+x cubed-x squared)/6 on [-1,2]. The interval [-1,1] is shaded. The utility at x=0 is 1/3 and no shaded point has higher utility. Outside the shaded neighborhood, x=2 yields utility 1."),
  caption: [Player 1's utility in @ex-nonconvex-local-gap. The shaded interval contains every feasible deviation within distance $1$ of $x=0$. A better strategy lies outside it.],
) <fig-nonconvex-local-gap>

== Why local information helps

Local comparisons are compatible with the information supplied by gradients. For a fixed opponent profile, suppose $f(vz) = u_(i)(vz, vx_(-i))$ has an $L$-Lipschitz gradient in the Euclidean norm. Smoothness gives
$
  abs(f(vx_i + vh) - f(vx_i) - ip(nabla f(vx_i), vh))
  <= L/2 norm(vh)_2^2
$
for every feasible displacement $vh$. On a neighborhood of radius $delta$, the error in the linear approximation is at most $L delta^2/2$. Thus local deviations allow us to control what the gradient fails to capture about the nonlinear utility. This is the reason to connect local solution concepts with learning methods based on linearized payoffs.

This observation is a motivation, not a convergence theorem. A zero gradient alone does not certify a local maximum, and restricting deviations does not automatically make an equilibrium easy to find. The next section makes the distinction precise through local Nash and local $Phi$-equilibria, and examines how the required accuracy and the family of allowed deviations affect tractability.

#lec_bibliography("meta/refs.bib")
