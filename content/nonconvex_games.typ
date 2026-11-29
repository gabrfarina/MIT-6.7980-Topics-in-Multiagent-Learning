#import "meta/gabri_notes.typ": *
#import "meta/reference-solutions.typ": reference-solutions as disclosure
#show: gabri_notes.with(
  lec_num: 17,
  date: [Thu, Nov 12, 2026],
  title: "Nonconvex games",
  instructor: [Weiqiang Zheng],
  extrathanks: [Section contributed by Michael Zhang (Task 3).],
)
#let cF = $cal(F)$

= Why non-concave games? <sec-l17-intro>

Almost every game we have studied so far had a hidden convexity built in. In a normal-form game, a player's expected utility is _linear_ in their own mixed strategy; in the online convex optimization setting, losses are convex in the learner's decision. This structure is what powered the existence theorems and the efficient learning algorithms of the previous lectures.

Many multiagent problems arising in machine learning do not have this structure. When a player's strategy is the parameter vector of a neural network (as for the generator and discriminator of a generative adversarial network, the attacker and defender in adversarial training, or the policies of agents in multi-agent reinforcement learning), the player's utility is typically far from concave in their own strategy. Daskalakis (2022) frames understanding such games as a central challenge for game theory, and asks: is there a theory of non-concave games, and which solution concepts are _meaningful, universal, and tractable_? This lecture develops one answer.

#remark[Concave utilities, convex losses][
  We follow the game-theoretic convention that players _maximize_ utilities. A utility that is concave in a player's own strategy is the same as a loss that is convex in it, so "non-concave games" (stated in terms of utilities) and "nonconvex games" (stated in terms of losses) refer to the same class of games.
]

== The setting <sec-l17-setting>

#definition[Smooth game][
  A _smooth game_ consists of $n$ players $[n] = {1, ..., n}$. Each player $i$ chooses a strategy $vx_i$ from a nonempty, convex, compact set $cX_i subset.eq RR^(d_i)$ with diameter at most $D_i$. Writing $cX := cX_1 times ... times cX_n$ for the set of strategy profiles, player $i$ receives utility $u_i : cX -> [0, 1]$. We assume that each $u_i$ is $G$-Lipschitz and $L$-smooth (that is, its gradient is $L$-Lipschitz) in $vx_i$.

  The game is _concave_ if, for every player $i$ and every $vx_(-i)$, the function $vx_i |-> u_i (vx_i, vx_(-i))$ is concave. Otherwise, it is _non-concave_.
]

Notice what the definition does _not_ change: the strategy sets $cX_i$ are still convex. The only difference from the concave setting is the shape of the utilities. The smoothness parameter $L$ will play a central role later in the lecture, since it controls how well a utility is approximated by its linearization over a small neighborhood.

Normal-form games are a special case of concave games: if $cX_i = Delta(A_i)$ is a simplex of mixed strategies, then $u_i$ is multilinear, and in particular linear in $vx_i$. So everything in this lecture applies to them as well, but the interesting phenomena appear only when concavity fails.

= What breaks without concavity <sec-l17-what-breaks>

Recall the #lecture-link("nfgs_nash", <def-nash-equilibrium>)[Nash equilibrium]: a profile $vx^* in cX$ such that, for every player $i$ and every $vx_i in cX_i$,
$
  u_i (vx^*) >= u_i (vx_i, vx^*_(-i)).
$
In concave games, a Nash equilibrium always exists (Debreu 1952; Rosen 1965). The proof applies Kakutani's fixed-point theorem to the best-response correspondence, and concavity is exactly what makes each player's set of best responses convex. Without concavity, that step fails, and so can the conclusion.

#example[A smooth game without a Nash equilibrium][
  Let $n = 2$ and $cX_1 = cX_2 = [0, 1]$, with
  $
    u_1 (x_1, x_2) = (x_1 - x_2)^2, quad u_2 (x_1, x_2) = -(x_1 - x_2)^2.
  $
  Player 1 wants to be far from Player 2, and Player 2 wants to be close to Player 1. The utilities are smooth, and $u_2$ is concave in $x_2$, but $u_1$ is _convex_ in $x_1$.

  Suppose $(x_1^*, x_2^*)$ were a Nash equilibrium. Player 2's unique best response is to match Player 1, so $x_2^* = x_1^*$, and Player 1's utility is $0$. But Player 1 can then move to whichever endpoint of $[0, 1]$ is farther from $x_2^*$, which is at distance at least $1\/2$, and obtain utility at least $1\/4 > 0$. This contradicts the equilibrium condition, so no Nash equilibrium exists.

  Note that Player 1's best responses always lie at the endpoints $0$ and $1$: the best-response set is ${1}$ when $x_2 < 1\/2$, ${0}$ when $x_2 > 1\/2$, and ${0, 1}$ when $x_2 = 1\/2$. That last set is not convex, which is precisely where the Kakutani argument breaks.
]

== Randomization restores existence, but not tractability <sec-l17-randomization>

// Task 1, PR #211. Keep the heading in the draft while the Task 1 and 2 authors coordinate.
// The original subsection is preserved below for their review.
/*
The standard remedy is to let players randomize. By Glicksberg's theorem (Glicksberg 1952), every game with compact strategy sets and continuous utilities has a mixed Nash equilibrium, in which each player draws $vx_i$ from a distribution over $cX_i$. In the example above, one such equilibrium has Player 1 choosing $0$ or $1$ with probability $1\/2$ each, while Player 2 plays $x_2 = 1\/2$. (Check: against $x_2 = 1\/2$, no $x_1$ earns more than $1\/4$, and both endpoints earn exactly $1\/4$; against Player 1's coin flip, Player 2's expected loss $(x_2^2 + (1 - x_2)^2)\/2$ is minimized at $x_2 = 1\/2$.)

Allowing correlation weakens the solution concept further. The inclusions familiar from #lecture-link("correlated", <sec-cce>)[correlated and coarse correlated equilibria] carry over, now with distributions over the continuous set $cX$:
$
  "NE" subset.eq "mixed NE" subset.eq "CE" subset.eq "CCE".
$
Since mixed Nash equilibria exist, so do correlated and coarse correlated equilibria. The trouble is computational. These equilibria are distributions over continuous strategy spaces, which in general may require infinite support (Cai et al. 2024), and computing them is hard even for the weakest notion, CCE.

To see why, consider the extreme case of a single player ($n = 1$) with a smooth, non-concave utility $u$. A CCE is then a distribution $sigma in Delta(cX)$ satisfying
$
  EE_(vx ~ sigma) [u(vx)] >= max_(vx' in cX) u(vx'),
$
which forces $sigma$ to be supported on global maximizers of $u$. Similarly, any $epsilon$-approximate CCE contains in its support a point $vx$ with $u(vx) >= max_(vx') u(vx') - epsilon$. So computing a CCE is at least as hard as globally maximizing a smooth non-concave function, which is #NP\-hard in general and requires exponentially many queries for algorithms that only access $u$ and its gradient.

Concave games are a different story. There, if every player runs a no-regret algorithm such as online gradient ascent, the empirical distribution of play converges to a CCE at rate $O(1 \/ sqrt(T))$ #lecture-link("learning_intro", <sec-phi-regret>)[by the regret-to-equilibrium connection], so an $epsilon$-approximate CCE can be computed in time polynomial in the dimension and $1\/epsilon$. Concavity is exactly what lets a gradient step certify global progress; without it, the gradient only carries _local_ information.
*/

== Local Nash equilibrium is not an easy fix either <sec-l17-local-preview>

Since gradients only see local information, intuition would be to ask only for _local_ stability: a profile from which no player can gain much by moving a small distance $delta$. Such local Nash equilibria do exist when the required stability is weak enough, but computing them is still intractable in general: for two-player zero-sum smooth games, finding an approximate local min-max point is #PPAD\-complete (Daskalakis, Skoulakis, and Zampetakis 2021). We return to local solution concepts, and to where the boundary of tractability lies, later in this lecture.

== Summary <sec-l17-summary>

@tab-l17-summary summarizes the picture.

#figure(
  {
  set par(justify: false)
  table(
    columns: 3,
    align: (left + horizon, left + horizon, left + horizon),
    inset: .6em,
    stroke: (x, y) => if y == 0 { (bottom: 0.6pt) } else { none },
    [*Solution concept*], [*Concave games*], [*Non-concave games*],
    [Nash equilibrium], [Exists (Rosen 1965); #PPAD\-hard even for normal-form games], [May not exist],
    [Mixed NE, CE, CCE], [Exist; CE and CCE are learnable efficiently by no-regret dynamics], [Exist, but may need infinite support; #NP\-hard even for CCE],
    [Local Nash equilibrium], [Coincides with Nash equilibrium], [Exists for weak enough stability; intractable in general],
  )
  },
  caption: [Classical solution concepts in concave and non-concave games.],
) <tab-l17-summary>

Every classical solution concept either fails to exist or is intractable in non-concave games. This motivates the approach taken in the rest of the lecture, which combines the two relaxations above (correlation and restricted deviations) into _local $Phi$-equilibria_. As we will see, this concept becomes efficiently computable right where a gradient step can certify progress, and gradient descent achieves it by minimizing a strong notion of regret called _proximal regret_.

== References <sec-l17-intro-references>

- Weiqiang Zheng, #link("https://www.mit.edu/~6.7980/slides/L17_nonconvex_games.pdf")[Nonconvex Games]. MIT 6.7980, Lecture 17, pp. 1–4.
- Constantinos Daskalakis, #link("https://cowles.yale.edu/sites/default/files/2022-10/nonconvex-games-non-concave-utilities-and-machine-learning.pdf")[Non-Concave Games: A Challenge for Game Theory's Next 100 Years], 2022.
- Gérard Debreu, #link("https://doi.org/10.1073/pnas.38.10.886")[A Social Equilibrium Existence Theorem], _PNAS_ 38(10), 1952.
- J. B. Rosen, #link("https://doi.org/10.2307/1911749")[Existence and Uniqueness of Equilibrium Points for Concave $N$-Person Games], _Econometrica_ 33(3), 1965.
- I. L. Glicksberg, #link("https://doi.org/10.1090/S0002-9939-1952-0046638-5")[A Further Generalization of the Kakutani Fixed Point Theorem, with Application to Nash Equilibrium Points], _Proceedings of the AMS_ 3(1), 1952.
- Yang Cai, Constantinos Daskalakis, Haipeng Luo, Chen-Yu Wei, and Weiqiang Zheng, #link("https://arxiv.org/abs/2403.08171")[On Tractable $Phi$-Equilibria in Non-Concave Games], NeurIPS 2024.
- Constantinos Daskalakis, Stratis Skoulakis, and Manolis Zampetakis, #link("https://arxiv.org/abs/2009.09623")[The Complexity of Constrained Min-Max Optimization], STOC 2021.

== $Phi$-equilibrium <sec-l17-phi-equilibrium>

In #lecture-link("correlated", <sec-cce>)[Lecture 3], we introduced coarse correlated equilibrium (CCE) and correlated equilibrium (CE), which generalize Nash equilibrium by allowing distributions over joint strategy profiles. We can further generalize these notions by specifying which strategy modifications a player is allowed to make.

Consider a game with players $i in [n]$, convex and compact strategy sets $cX_i$, and utilities $u_i : cX -> RR$, where $cX = product_(i=1)^n cX_i$. For each player $i$, let $Phi_i$ be a family of deviation functions $phi.alt_i : cX_i -> cX_i$. A distribution $r in Delta(cX)$ is a _$Phi$-equilibrium_ if, for every player $i$,
$
  bb(E)_(vx ~ r) [u_i (vx)]
  >= max_(phi.alt_i in Phi_i) bb(E)_(vx ~ r) [
    u_i (phi.alt_i (vx_i), vx_(-i))
  ].
$
In other words, no player can improve their expected utility by applying any permitted deviation to their recommended strategy. Under standard compactness and continuity assumptions, $Phi$-equilibria exist, since every mixed Nash equilibrium is also a $Phi$-equilibrium.

The familiar equilibrium concepts are recovered by choosing particular deviation families. If $Phi_i$ contains only constant deviations $phi.alt_i (x_i) = x'_i$, we recover CCE, since the player must choose a replacement strategy independently of their recommendation. If $Phi_i$ contains all deviation functions $phi.alt_i : cal(X)_i -> cal(X)_i$, we recover CE, since the player can choose a different response for each recommendation. Note that this implies $"Mixed NE" subset.eq "CE" subset.eq "CCE"$.

This framework also connects directly to the _$Phi$-regret_ introduced in #lecture-link("learning_intro", <sec-phi-regret>)[Lecture 4]. Recall that, given a sequence of strategy profiles $vx^((1)), dots, vx^((T))$, player $i$'s cumulative $Phi_i$-regret is
$
  R_i^((T)) = max_(phi.alt_i in Phi_i)
  sum_(t=1)^T (
    u_i (phi.alt_i (vx_i^((t))), vx_(-i)^((t)))
    - u_i (vx^((t)))
  ).
$
If every player has $R_i^((T)) <= epsilon.alt T$, then the empirical distribution $mu_T = 1/T sum_(t=1)^T delta_(vx^((t)))$ is an $epsilon.alt$-$Phi$-equilibrium, since no permitted deviation improves expected utility by more than $epsilon.alt$. In particular, sublinear $Phi$-regret implies convergence to $Phi$-equilibrium.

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

= Local Nash and local $Phi$-equilibria <sec-l17-local-definitions>

*Action profiles and unilateral deviations.* In a game with $n$ players, let $X_i$ be the set of actions available to player $i$. An _action profile_ is a tuple
$
  x=(x_1,...,x_n) in X, quad X=X_1 times ... times X_n.
$
Each entry records one player's action. The payoff function $u_i:X->RR$ assigns player $i$ a payoff at each profile. Write $x_(-i)$ for the other players' actions. If player $i$ alone changes to $z_i in X_i$, the new profile is $(z_i,x_(-i))$ and their payoff gain is
$
  Delta u_i=u_(i)(z_i,x_(-i))-u_(i)(x).
$
This is a _unilateral deviation_. Only one action changes, although several players' payoffs may change.

*The distance game.* Take $n=2$ and $X_1=X_2=[0,1]$. Let the payoff functions be
$
  u_(1)(x_1,x_2)=(x_1-x_2)^2, quad u_(2)(x_1,x_2)=-(x_1-x_2)^2.
$
The actions are positions on a line. Player 1 wants the positions far apart. Player 2 wants them close together. At $x=(0.5,0.5)$, both receive zero. Take $i=1$ and $z_1=0.7$. Then $x_(-1)$ is Player 2's position, $0.5$, and the general payoff comparison becomes
$
  Delta u_1 = u_(1)(0.7,0.5)-u_(1)(0.5,0.5)
            = (0.7-0.5)^2-(0.5-0.5)^2 = 0.04.
$
Player 1 moves a distance of $0.2$ and gains $0.04$. Player 2 stays at $0.5$ and loses $0.04$.

== Local Nash equilibrium <sec-l17-local-nash-definition>

#definition[Local Nash equilibrium][
  Let $epsilon>=0$ and $delta>0$. A profile $x^star in X$ is an _$(epsilon,delta)$-local Nash equilibrium_ if, for every player $i$ and every $x_i in X_i$ with $norm(x_i-x_i^star)<=delta$,
  $
    u_(i)(x^star) >= u_(i)(x_i,x_(-i)^star)-epsilon.
  $
]

The left side is the current payoff. The right side is the payoff from a feasible nearby move, less the allowed improvement $epsilon$. The radius $delta$ is measured in action space, using Euclidean distance. An _exact local Nash equilibrium_ satisfies the inequality with $epsilon=0$ for some positive radius.

In the distance game, set $x^star=(0.5,0.5)$ and $delta=0.2$. For Player 1, write the alternative as $x_1=0.5+h$, where $abs(h)<=0.2$, and keep $x_2^star=0.5$. Substituting into the definition gives
$
  u_(1)(0.5,0.5) &>= u_(1)(0.5+h,0.5)-epsilon, \
  0 &>= h^2-epsilon.
$
The condition is $epsilon>=h^2$ for *every* allowed $h$. The largest $h^2$ is $0.04$. For Player 2 the same substitution gives $0>=-h^2-epsilon$, which holds even at $epsilon=0$. Combining the two players' conditions, the midpoint is an $(epsilon,0.2)$-local Nash equilibrium exactly when $epsilon>=0.04$. It fails exact local Nash for every positive radius because any sufficiently small nonzero move by Player 1 earns $h^2>0$.

== Local $Phi$-equilibrium <sec-l17-local-phi-definition>

Let $r in Delta(X)$ be a joint distribution on action profiles. First a profile $x$ is drawn from $r$. Each player $i$ privately receives its $i$th entry, $x_i$. A _deviation rule_ $phi$ specifies which action the player would take for each possible recommendation. Two draws that give the player the same recommendation must therefore give the same replacement action.

#definition[Local $Phi$-equilibrium][
  Fix $epsilon>=0$ and $delta>0$. For each player $i$, let $Phi_(i)(delta)$ consist of all measurable rules $phi:X_i->X_i$ such that
  $
    norm(phi(z)-z)<=delta quad "for every" z in X_i.
  $
  A distribution $r$ on $X$ is an _$(epsilon,delta)$-$Phi$-equilibrium_ if, for every player $i$ and every $phi in Phi_(i)(delta)$,
  $
    EE_(x ~ r) [u_(i)(phi(x_i),x_(-i))-u_(i)(x)] <= epsilon.
  $
]

In the first inequality, $z$ is any recommendation the player could receive and $phi(z)$ is the action they would take instead. The radius $delta$ limits the distance between the two actions. In the second inequality, compare the payoffs from playing $phi(x_i)$ and from following $x_i$ on the _same draw_, holding the other players' actions $x_(-i)$ fixed. Average those differences using their probabilities under $r$. A rule may help on some draws and hurt on others. The tolerance $epsilon$ is the largest permitted _average_ gain. At $epsilon=0$, even one rule with positive expected gain violates equilibrium.

There is another way to read the inequality. Fix player $i$. Following the recommendation gives an expected payoff of $EE_(x ~ r)[u_(i)(x)]$. This number is the same whichever deviation rule we are testing. By linearity of expectation, we can move it to the right side of the inequality. We can then compare it with the best expected payoff available across all allowed rules. When a best rule exists, the condition becomes
$
  max_(phi in Phi_(i)(delta)) EE_(x ~ r) [u_(i)(phi(x_i),x_(-i))]
  <= EE_(x ~ r) [u_(i)(x)] + epsilon.
$
The order of the operations matters. For each rule, first compute its average payoff over all draws. Then take the largest of those averages. Choosing the most profitable move separately after seeing each _entire profile_ would give the player information beyond their own recommendation. This order of maximization and averaging is the one in #link("https://arxiv.org/html/2403.08171v4#Thmdefinition1")[Cai et al., Definition 1].

*Substitution in the distance game.* Keep $delta=0.2$ and let $r$ assign probability $1/2$ to each profile $(0.5,0.3)$ and $(0.5,0.7)$. Player 1 receives $x_1=0.5$ in either case. Consider the rule $phi(z)=min{z+0.2,1}$, which moves right by $0.2$ or stops at the boundary. Since $phi(0.5)=0.7$, Player 1 plays $0.7$ in both rows below.

#table(
  columns: (auto, auto, auto, auto), align: center,
  inset: (x: 7pt, y: 4pt), stroke: 0.4pt + luma(175),
  table.header([Player 2's $x_2$], [Follow $x_1=0.5$], [Play $x_1=0.7$], [Gain]),
  [$0.3$], [$0.04$], [$0.16$], [$+0.12$],
  [$0.7$], [$0.04$], [$0$], [$-0.04$],
)
In the first row, moving right increases the distance between the players. In the second, it puts them at the same position. Substituting the two gains and their probabilities into the definition gives
$
  1/2 (0.16-0.04) + 1/2 (0-0.04) = 0.04.
$
This rule violates the inequality for any $epsilon<0.04$. To see whether $epsilon=0.04$ suffices, we must check all allowed rules for both players.

*Player 1 sees the same recommendation twice.* Write $phi(0.5)=0.5+h$, where $abs(h)<=0.2$. A positive $h$ moves Player 1 right and a negative $h$ moves them left. The first row of the table gives the solid blue curve in the left panel of @fig-l17-local-gains. Player 2 is at $0.3$, so a move to the right takes Player 1 farther away. The second row gives the dashed red curve. Player 2 is at $0.7$, so that same move brings Player 1 closer. Substituting each of Player 2's positions into Player 1's payoff gives
$
  x_2=0.3: quad &(0.2+h)^2-0.04 = h^2+0.4h, \
  x_2=0.7: quad &(-0.2+h)^2-0.04 = h^2-0.4h.
$
The two draws are equally likely, so at each $h$ the average of the two gains is $h^2$. The dotted curve shows this average. Its maximum is $0.04$ at $h=plus.minus 0.2$. In expected-payoff terms, following earns $0.04$ and the best rule earns $0.04+0.04=0.08$. Substitution into the maximum formula gives $0.08<=0.04+epsilon$.

*Player 2 can distinguish the draws.* Player 2 receives $0.3$ on one draw and $0.7$ on the other. Both recommendations start $0.2$ from Player 1 at $0.5$. Let $t$ measure how far Player 2 moves _toward_ $0.5$, with $t<0$ indicating a move away. The new action is $0.3+t$ after a recommendation of $0.3$, and $0.7-t$ after a recommendation of $0.7$. In either case the new distance is $0.2-t$ for $-0.2<=t<=0.2$. Subtracting the payoff from following gives
$
  -(0.2-t)^2-(-0.04)=0.4t-t^2.
$
The right panel shows this gain. One curve covers both draws because moving the same distance toward the midpoint gives the same payoff in either case. A rule can choose a different $t$ for each recommendation, but the best choice on each is $t=0.2$. It takes Player 2 from $0.3$ to $0.5$ on one draw and from $0.7$ to $0.5$ on the other.

#figure(
  context {
    let ink = rgb("#252c32")
    let grid-color = rgb("#d4dbe1")
    let solid = 1.5pt + rgb("#175c89")
    let dashed = (paint: rgb("#a34222"), thickness: 1.5pt, dash: "dashed")
    let dotted = (paint: ink, thickness: 1.7pt, dash: "dotted", cap: "round")
    let width = 181pt
    let px(move) = 28pt + (move + 0.2) / 0.4 * 143pt
    let py(gain) = 23pt + (0.12 - gain) / 0.24 * 99pt
    let segment(x1, y1, x2, y2, pen) = place(top + left,
      line(start: (x1, y1), end: (x2, y2), stroke: pen))
    let label(x, y, w, body, position: left, weight: "regular", size: 8pt) = place(top + left, dx: x, dy: y, box(width: w, {
        set align(position)
        text(size: size, weight: weight, body)
      }))
    // The three exact Bézier control ordinates for q·s² + a·s on [-0.2, 0.2].
    let gain-curve(q, a, pen) = place(top + left, curve(
      curve.move((px(-0.2), py(0.04*q - 0.2*a))),
      curve.quad((px(0), py(-0.04*q)), (px(0.2), py(0.04*q + 0.2*a))),
      stroke: pen,
    ))
    let key(y, pen, body) = {
      segment(12pt, y+3pt, 26pt, y+3pt, pen)
      label(31pt, y, 148pt, body)
    }
    let panel(player) = box(width: width, height: 189pt, {
      set text(font: "Source Sans 3", fill: ink)
      label(0pt, 0pt, width, "Player " + str(player) + "’s payoff gain", weight: "bold", size: 10pt)
      for (g, tick) in ((-0.12,"−0.12"),(-0.08,"−0.08"),(-0.04,"−0.04"),
                         (0,"0"),(0.04,"0.04"),(0.08,"0.08"),(0.12,"0.12")) {
        segment(px(-0.2), py(g), px(0.2), py(g), if g==0 {0.7pt + ink} else {0.35pt + grid-color})
        label(0pt, py(g)-2.8pt, 24pt, tick, position: right)
      }
      segment(px(-0.2), py(-0.12), px(-0.2), py(0.12), 0.5pt + ink)
      segment(px(0), py(-0.12), px(0), py(0.12), (paint: grid-color, thickness: 0.5pt, dash: "dashed"))
      for (h, tick) in ((-0.2,"−0.2"),(-0.1,"−0.1"),(0,"0"),(0.1,"0.1"),(0.2,"0.2")) {
        segment(px(h), py(-0.12), px(h), py(-0.12)+2pt, 0.5pt + ink)
        label(px(h)-10pt, 126pt, 20pt, tick, position: center)
      }
      if player == 1 {
        gain-curve(1, 0.4, solid)
        gain-curve(1, -0.4, dashed)
        gain-curve(1, 0, dotted)
        label(20pt, 140pt, 158pt, "Move h (right is positive)", position: center, weight: "bold")
        key(155pt, solid, "Player 2 at 0.3     h² + 0.4h")
        key(166pt, dashed, "Player 2 at 0.7     h² − 0.4h")
        key(177pt, dotted, "Expected gain     h²")
      } else {
        gain-curve(-1, 0.4, solid)
        place(top+left, dx: px(0.2)-2.4pt, dy: py(0.04)-2.4pt,
          circle(radius: 2.4pt, fill: rgb("#175c89")))
        segment(px(0.2)-6pt, py(0.04)-9pt, px(0.2)-1.5pt, py(0.04)-2pt, 0.55pt + ink)
        label(81pt, py(0.04)-18pt, 82pt, "Maximum gain 0.04", position: right, weight: "bold")
        label(20pt, 140pt, 158pt, "Move t (toward 0.5 is positive)", position: center, weight: "bold")
        key(155pt, solid, "Both starting positions     0.4t − t²")
      }
    })
    if target() == "html" {
      let description = (
        "Player 1 always receives 0.5 and makes the same signed move h on both draws. The two conditional gains are h squared plus or minus 0.4h. Their average is h squared, attaining 0.04 at either endpoint.",
        "Player 2 moves t toward 0.5 from either starting position. Both payoff gains equal 0.4t minus t squared. The best gain is 0.04 for t equal to 0.2.",
      )
      html.elem("div", attrs: (style: "display:flex;flex-wrap:wrap;justify-content:center;gap:0.75em;"), {
        for i in (1,2) {
          html.elem("span", attrs: (class: "lecture-image", role: "img", "aria-label": description.at(i - 1)),
            html.frame(panel(i)))
        }
      })
    } else {
      grid(columns: (width,width), gutter: 10pt, panel(1), panel(2))
    }
  },
  caption: [The two profiles are equally likely. Player 1 receives $0.5$ in both and must use the same move $h$. Player 2 observes their own position. Moving $t=0.2$ toward $0.5$ means moving right from $0.3$ and left from $0.7$.],
) <fig-l17-local-gains>

At that choice Player 2 earns $0$, an improvement of $0.04$ over following. Both players' largest expected gain is $0.04$, so $r$ is an $(epsilon,0.2)$-$Phi$-equilibrium exactly when $epsilon>=0.04$.

Neither recommended profile is itself a $(0.04,0.2)$-local Nash equilibrium. At either fixed profile, Player 1 can move $0.2$ away from Player 2 and gain $0.4^2-0.2^2=0.12$. This requires moving right at the first profile and left at the second. Player 1's recommendation alone cannot distinguish them. If a distribution puts all its probability on a single profile, the two tests coincide because every feasible nearby move at that profile can be made by a local rule.

== Why the error scales as $L delta^2$ <sec-l17-local-curvature>

Assume each action set is convex and each payoff is differentiable with an $L$-Lipschitz gradient in its player's own action. For a move $h=z_i-x_i$ with $norm(h)<=delta$, smoothness gives
$
  abs(Delta u_i-ip(nabla_(x_i) u_(i)(x),h)) <= L/2 norm(h)^2 <= L delta^2/2.
$
The inner product is the gain predicted by the gradient at the starting point. To see where the factor $1/2$ comes from, follow the straight line from $x_i$ to $z_i$. At a fraction $t$ of the way, the gradient has changed by at most $L t norm(h)$. Integrating its effect on the payoff from $t=0$ to $1$ gives $L norm(h)^2/2$.

For Player 1 in the distance game, $h=z_1-x_1$, the starting slope is $2(x_1-x_2)$, and $L=2$ because a displacement $h$ changes the slope by $2h$. Expanding the actual payoff gain gives
$
  u_(1)(x_1+h,x_2)-u_(1)(x_1,x_2)=2(x_1-x_2)h+h^2.
$
Subtracting the predicted gain $2(x_1-x_2)h$ leaves exactly $h^2$. With $x_1=x_2=0.5$, $h=0.2$, and $delta=0.2$, the slope is zero and the error equals the full bound, $L delta^2/2=2(0.2)^2/2=0.04$. Under the two-point recommendation, the slopes $+0.4$ and $-0.4$ cancel in expectation, leaving the same quadratic gain.

The bound also holds after averaging over recommendations. If every allowed rule has expected linear gain at most $alpha$, its expected payoff gain is at most $alpha+L delta^2/2$. For $epsilon>L delta^2/2$, it suffices to bring the linear gain down to $epsilon-L delta^2/2$. Below the bound, even a zero linear gain can conceal an improvement larger than $epsilon$. See #link("https://arxiv.org/html/2403.08171v4#Thmlemma1")[Cai et al., Lemma 1 and Appendix C].

With nonempty compact convex action sets and continuously differentiable payoffs satisfying this smoothness assumption, a stationary profile exists. At such a profile every player's feasible linear gain is nonpositive, so it is an $(L delta^2/2,delta)$-local Nash equilibrium. See #link("https://arxiv.org/html/2403.08171v4#A1.SS0.SSS0.Px2")[Cai et al., Appendix A].

== Computational hardness <sec-l17-local-hardness>

For some restricted families of rules, efficient algorithms control expected linear gain. When the tolerance leaves room for curvature, the smoothness bound converts this into a guarantee on expected payoff. See #link("https://arxiv.org/html/2403.08171v4#S4")[Cai et al., Section 4].

=== Computing an equilibrium distribution <sec-l17-clique-proof>

For the full family of local rules, even a smooth single-player game can encode a hard problem. #link("https://arxiv.org/html/2403.08171v4#Thmtheorem7")[Cai et al., Theorem 7] gives games in dimension $d$ with $L=2d$ for which a polynomial-time equilibrium algorithm would imply P = NP whenever
$ 0<delta<=1, quad 0<epsilon<=delta^2/(16d^2). $

#disclosure(title: [Proof of NP-hardness for equilibrium distributions], proof[
  A _clique_ is a set of vertices in a graph in which every pair is connected. Let $omega$ be the size of the largest clique in a graph with $d$ vertices and adjacency matrix $A$. For an integer $1<=k<=d$, give the player a nonnegative vector $x$ with $norm(x)_1<=1$ and payoff
  $
    f_(k)(x)=x^T A x-(1-1/k) norm(x)_1^2.
  $
  The #link("https://doi.org/10.4153/CJM-1965-053-6")[Motzkin–Straus theorem] gives
  $ max_(p>=0, norm(p)_1=1) p^T A p=1-1/omega. $
  To see why, choose a maximizer that assigns positive weight to as few vertices as possible. If two of those vertices are unconnected, moving weight between them changes the objective linearly. Putting their combined weight at one endpoint preserves the maximum and removes a vertex. Hence the positive weights lie on a clique. On a clique of size $m$, the objective equals $1-sum_j p_j^2<=1-1/m$. Uniform weights on a largest clique attain $1-1/omega$.

  Thus the best payoff on the face $norm(p)_1=1$ is $c=1/k-1/omega$, attained at some $p^star$. If $k!=omega$, then $abs(c)=abs(omega-k)/(k omega)>1/d^2$. The quadratic satisfies $f_(k)(t x)=t^2 f_(k)(x)$ and has smoothness bound $2d$ (#link("https://arxiv.org/html/2403.08171v4#Thmlemma3")[Lemma 3]).

  Write $tau=delta/2$ and $eta=delta^2/(16d^2)$. Consider the event $S={x : norm(x)_1<=tau}$. We show that the sign of $c$ forces an equilibrium to put most of its probability on one side of this threshold.

  - If $k>omega$, then $c<0$. Take an action with $t=norm(x)_1>=tau$. Shrink it to $(1-tau/t)x$, a move of Euclidean length at most $tau$. Since $f_(k)(x)<=c t^2$, the gain is at least $abs(c)(2t tau-tau^2)>=abs(c)tau^2>2eta$.
  - If $k<omega$, then $c>0$. Take $x in S$. Both $2x$ and $tau p^star$ are feasible and within distance $delta$ of $x$, since $2 tau=delta<=1$. If $f_(k)(x)>2eta$, doubling $x$ gains $3 f_(k)(x)>2eta$. Otherwise switching to $tau p^star$ gains $tau^2 c-f_(k)(x)>4eta-2eta=2eta$.

  In each case a single rule can make the indicated move on the entire set of profitable actions and follow the recommendation elsewhere. If the set had probability at least $1/2$, the rule would gain more than $eta$ on average, which violates the definition when $epsilon<=eta$. Thus an equilibrium puts *less than half* its mass in $S$ when $k<omega$, and *more than half* there when $k>omega$. This is the probability test behind #link("https://arxiv.org/html/2403.08171v4#Thmlemma4")[Lemma 4 and Theorem 7].

  To decide whether a given graph contains a clique of size $s$, take two copies of the graph and connect every vertex in one copy to every vertex in the other. The largest clique now has twice its original size. Set $k=2s-1$ in the game for this new graph, using its vertex count for $d$. The new clique number is even, so equality with $k$ is impossible. It exceeds $k$ exactly when the original graph has a clique of size at least $s$. Reading the probability of $S$ from the returned equilibrium would therefore decide the NP-complete Clique problem in polynomial time.

  The theorem's second bound follows by substitution. For a positive polynomial factor $g$ in the game parameters and $b>0$, choosing $delta$ so that $g delta^b<=1/(16d^2)$ gives $g delta^(2+b)<=delta^2/(16d^2)$. An algorithm attaining that tolerance on all such instances would solve the same problem.
])

=== Computing a constrained local min-max equilibrium <sec-l17-minmax-proof>

In #link("https://arxiv.org/pdf/2009.09623")[#emph[The Complexity of Constrained Min-Max Optimization]], Daskalakis, Skoulakis, and Zampetakis study a two-player zero-sum game. The first player chooses $x$ to minimize $f(x,y)$ and the second chooses $y$ to maximize it. Joint linear constraints require $(x,y)$ to belong to a nonempty rational polytope $K$ inside the unit cube. A move from $x$ to $x'$ is feasible only if $(x',y) in K$. The feasible moves for $y$ depend on $x$ in the same way.

Suppose $f$ is bounded, $G$-Lipschitz, and $L$-smooth, and its value and gradient can be computed to a requested precision in polynomial time. #link("https://arxiv.org/pdf/2009.09623#page=19")[Theorem 4.3] establishes existence and membership in PPAD for $L delta^2/2<epsilon$. #link("https://arxiv.org/pdf/2009.09623#page=19")[Theorem 4.4] establishes PPAD-hardness in the part of that regime where $epsilon<=L delta^2$. In this overlap the problem is PPAD-complete. A polynomial-time solver for these games would also give a polynomial-time solver for the approximate Brouwer fixed-point problem. The paper uses a strict payoff-gain bound. The slack in the existence argument below gives this stricter guarantee.

#disclosure(title: [Proof of existence and PPAD membership], proof[
  *Existence and membership in PPAD.* Write $z=(x,y)$ and let $s=(-nabla_x f(z),nabla_y f(z))$ point in each player's preferred direction. Let $Pi_K$ denote Euclidean projection onto $K$ and set $T(z)=Pi_(K)(z+s)$. This continuous map takes $K$ into itself, so Brouwer's theorem gives a fixed point. At a fixed point, the projection inequality gives $ip(s,w-z)<=0$ for every feasible $w$. Taking $w=(x',y)$ or $w=(x,y')$ shows that every feasible unilateral move has nonpositive linear gain. By smoothness its actual gain is at most $L delta^2/2<epsilon$.

  For a computation with finite precision, put $e=T(z)-z$ and let $h$ be any feasible unilateral move with $norm(h)<=delta$. The projection inequality is $ip(s-e,h-e)<=0$. Expanding it and using $norm(s)<=G$ gives
  $
    ip(s,h) <= ip(s,e)+ip(e,h)-norm(e)^2 <= (G+delta) norm(e).
  $
  The actual gain is therefore at most $(G+delta)norm(e)+L delta^2/2$. A fixed-point residual smaller than $(epsilon-L delta^2/2)/(G+delta)$ suffices. Projection is nonexpansive and computable to the required precision on a rational polytope. Thus $T$ is efficiently evaluable and $(1+L)$-Lipschitz. The approximate Brouwer problem belongs to PPAD (#link("https://arxiv.org/pdf/2009.09623#page=13")[Lemma 2.5]). To use its cube formulation, extend $T$ by first projecting the input onto $K$. Projecting an approximate fixed point of the extension onto $K$ can only decrease its residual, since the image is already in $K$.
])

#disclosure(title: [Proof of PPAD-hardness for constrained equilibria], proof[
  *PPAD-hardness.* The starting problem is a grid whose vertices carry one sign, $+1$ or $-1$, for each coordinate. The prescribed signs point into the cube at each boundary face. A solution is a single grid cell containing both signs in every coordinate, or a vertex violating a boundary sign condition. Finding such a solution is PPAD-hard (#link("https://arxiv.org/pdf/2009.09623#page=35")[Theorems 7.1–7.2]). We show how a local equilibrium solver would locate it.

  Write $C_(j)(v)$ for the sign at vertex $v$ in coordinate $j$. The paper supplies smooth weights $P_(v)(x)$ that average the nearby vertex labels. The weights are nonnegative and sum to one. Construct a game on $x,y in [0,1]^d$ with joint constraints $abs(x_j-y_j)<=Delta$ and payoff
  $
    a_(j)(x)=-sum_v P_(v)(x) C_(j)(v), quad
    f(x,y)=sum_(j=1)^d (x_j-y_j)a_(j)(x).
  $
  #link("https://arxiv.org/pdf/2009.09623#page=38")[Lemma 7.5 and Theorem 7.6] bound the smoothness of this payoff and give a polynomial-time procedure to evaluate it and its gradient.

  To see how the game encodes a grid cell, suppose all contributing vertices in an interior cell have sign $-1$ in coordinate $j$. Then $a_(j)(x)=1$ and $partial_(y_j) f=-1$. Differentiating with respect to $x_j$ also gives a main term of $1$. The choice of strip width $Delta$ bounds the sum of the remaining terms in magnitude by $1/2$. Thus lowering $x_j$ helps the minimizer and lowering $y_j$ helps the maximizer. If the strip blocks one move, it leaves room for the other. Reversing all signs reverses these directions. #link("https://arxiv.org/pdf/2009.09623#page=40")[Lemmas 7.7–7.8] give the following quantitative implication. Whenever the two separately projected gradient steps have combined length below $alpha=Delta/3$, the active vertices reveal both signs in every coordinate or a violated boundary condition. The construction lists these vertices in polynomial time.

  It remains to show that a local equilibrium produces steps short enough for this test. For either player let $s_i$ be their signed gradient, and let $d_i$ be the displacement obtained by projecting their gradient step onto their feasible set with the opponent fixed. Put $rho=norm(d_i)$. Projection gives $ip(s_i,d_i)>=rho^2$. If $rho>=delta$, convexity allows the shorter move $delta d_i/rho$. Smoothness bounds its gain from below by $delta rho-L delta^2/2$. At equilibrium this implies
  $
    rho <= epsilon/delta + L delta/2.
  $
  Choose $delta_0=alpha/(5L+2)$ and $epsilon=L delta_0^2$. At radius $delta_0$, the displayed bound gives $rho<=3L delta_0/2<alpha/2$ whenever $rho>=delta_0$. If $rho<delta_0$, the same conclusion follows from $delta_0<=alpha/2$. Both players' steps are therefore short enough to decode the grid solution. Any equilibrium at the same tolerance and a larger radius also passes the test at $delta_0$. The width $Delta$ and hence the fixed-point accuracy $alpha$ are inverse-polynomial, while $G$ and $L$ are polynomially bounded. The reduction therefore has polynomial size and proves hardness for $sqrt(epsilon/L)<=delta<sqrt(2epsilon/L)$. The interpolation and boundary lemmas used in this reduction are proved in #link("https://arxiv.org/pdf/2009.09623#page=33")[Sections 7–8 and Appendices C–D].
])

== References <sec-l17-local-references>

- Constantinos Daskalakis, #link("https://www.mit.edu/~6.7980/nfgs_nash.html#sec-normal-form")[Setting and equilibria: the Nash equilibrium]. MIT 6.7980, §1.1.
- Weiqiang Zheng, #link("https://www.mit.edu/~6.7980/slides/L17_nonconvex_games.pdf")[Nonconvex Games]. MIT 6.7980, Lecture 17, pp. 2–5. The distance game's action sets and payoffs appear on p. 2. The numerical radius, two-point distribution, and figure are chosen for these notes.
- Yang Cai, Constantinos Daskalakis, Haipeng Luo, Chen-Yu Wei, and Weiqiang Zheng, #link("https://arxiv.org/html/2403.08171v4")[On Tractable $Phi$-Equilibria in Non-Concave Games], arXiv v4. Appendix B.1, #link("https://arxiv.org/html/2403.08171v4#Thmexample4")[Example 4], studies the same payoff functions on $[-1,1]$.
- Constantinos Daskalakis, Stratis Skoulakis, and Manolis Zampetakis, #link("https://arxiv.org/abs/2009.09623")[The Complexity of Constrained Min-Max Optimization], STOC 2021, Theorems 4.3–4.4.

= Unilateral stability and coordinated deviations <sec-l17-coordinated-deviations>

Can both players gain by moving together from a Nash equilibrium? Let
$x, y in [-1, 1]$ be the two players' actions and give both players the payoff
$
  u(x, y) = 3 x y - x^2 - y^2 + (x^4 + y^4) / 2.
$
The game is smooth and nonconcave in each player's own action. For example,
the second derivative with respect to $x$ is $-2 + 6 x^2$, which is positive
near either endpoint.

*Unilateral moves.* At $(0, 0)$, both players receive zero. If player 1
alone moves to $t != 0$, the payoff change is
$-t^2 + t^4 / 2 <= -t^2 / 2 < 0$. The same holds for player 2 by symmetry,
so $(0, 0)$ is a strict Nash equilibrium. The point mass at $(0, 0)$ is
also an exact local $Phi$-equilibrium for every deviation radius, since each
rule changes only one player's action.

*Coordinated moves.* Both players gain $u(t, t) = t^2 + t^4 > 0$ by moving
to any common nonzero action $t$. The term $3 x y$ vanishes along the axes
and rewards moving together along the diagonal. Since $t$ can be arbitrarily
small, every neighborhood of the equilibrium contains a profile both strictly prefer.

#figure(
  image(
    "figures/l17_coordinated_deviations/payoff_contours.svg",
    width: 240pt,
    alt: "Shared payoff contours over the two action coordinates. From the origin, each axis arrow leads to a loss, and the diagonal arrow leads to a gain.",
  ),
  caption: [
    From the equilibrium at the origin, the dashed arrows show unilateral
    moves that lower the payoff. The solid arrow shows a joint move that raises it.
  ],
) <fig-l17-coordinated-payoff>

// Standalone Task 5 contribution; place after the local-equilibria section.
= From local equilibria to $Phi$-regret minimization <sec-l17-regret-equilibria>

Having reduced the computation of local equilibria to controlling linearized deviation gains, we are interested in which families of transformations $Phi$ admit efficient learning in online convex optimization.

Recall from #lecture-link("learning_intro")[] that minimizing $Phi$-regret allows us to compute $Phi$-equilibria. Richer families of transformations yield stronger equilibrium guarantees, but may come at a greater computational cost. Let us examine whether three regret minimization algorithms we've covered so far can reconcile these two objectives.

#paragraph-marker() *Setting.*~~
Consider a convex and compact strategy set $X subset.eq RR^d$ of diameter $D$. At each time $t$, the learner plays a strategy $x^((t)) in X$ and observes a differentiable convex loss function $ell^((t)): X -> RR$, with bounded gradients $norm(nabla ell^((t))(x)) <= G$ for all $x in X$.

We work with losses to be minimized rather than utilities to be maximized. Setting $ell^((t)) = -u^((t))$, the cumulative $Phi$-regret is
$ Phi"-Reg"^((T)) := sum_(t=1)^T ell^((t))(x^((t))) - min_(phi.alt in Phi) sum_(t=1)^T ell^((t))(phi.alt(x^((t)))). $

The goal is to guarantee sublinear regret, so that the average regret $(Phi"-Reg"^((T))) / T$ vanishes as $T -> infinity$. By #lecture-link("learning_intro", <thmce-formal>)[the regret-to-equilibrium theorem], average regret controls the equilibrium approximation error, making the rate of regret minimization particularly important.

#paragraph-marker() *External regret.*~~
Let $Phi$ consist of all constant transformations $phi.alt(x) = a$, where $a in X$. Minimizing external regret leads to coarse correlated equilibria (CCE), since players cannot benefit from switching to a fixed alternative strategy independently of their recommendation.

#block(breakable: false)[
An important algorithm for minimizing external regret in online convex optimization is projected gradient descent (GD). Recall that the update rule
$ x^((t+1)) = op("proj")_X [x^((t)) - eta nabla ell^((t))(x^((t)))], $
guarantees $O(sqrt(T))$ regret with a suitable step size, as established in #lecture-link("learning1", <sec-ogd>)[the projected gradient regret bound]. The update can be implemented efficiently when projection onto $X$ is efficient.
]

#paragraph-marker() *Swap regret.*~~
At the other extreme, let $Phi$ consist of all transformations $phi.alt: X -> X$. Minimizing swap regret leads to correlated equilibria (CE), since players cannot benefit from deviations that depend arbitrarily on their recommended strategy.

To minimize this richer notion of regret, the #lecture-link("phi_regret", <sec-treeswap>)[TreeSwap reduction] and related work #citep(<dagan2024external>)#citep(<peng2023fast>) achieve a schematic regret rate of order $T / (log T)$ using distributional play. Under this bound, exponentially many rounds in $1 / epsilon$ suffice to achieve $epsilon$-average regret. Furthermore, Daskalakis et al. #citep(<daskalakis2024lower>) rule out a general guarantee polynomial in both the game-tree size and $1 / epsilon$ for swap regret in extensive-form games.

#paragraph-marker() *Linear swap regret.*~~
To recover faster convergence while retaining more expressive deviations than external regret, we can restrict $Phi$ to affine transformations $phi.alt(x) = A x + b$ mapping $X$ into itself. This gives rise to linear correlated equilibrium, an intermediate solution concept between CCE and CE.

Daskalakis et al. #citep(<daskalakis2025linear>) show that $O(sqrt(T))$ regret is achievable for this family of transformations, although their algorithm requires the ellipsoid method as a subroutine, with suitable oracle access to $X$. This subroutine handles optimization over transformations, making the algorithm more involved than a single projected gradient update.

// Web: collapsible explorer. PDF: static chart.
#context if target() == "html" {
  html.elem("details", {
    html.elem("summary", attrs: (style: "cursor: pointer; padding: 0.75em 0;"))[Illustrative example]
    [Play with the toggles to compare the three deviation families.]
    // The explorer stacks below 560px, so its frame needs more height there.
    html.elem("style", ".deviation-frame{container-type:inline-size}.deviation-frame iframe{display:block;width:100%;height:370px;border:0}@container (max-width:559px){.deviation-frame iframe{height:600px}}")
    html.elem("div", attrs: (class: "deviation-frame"), html.elem("iframe", attrs: (
      src: "interactive/deviation_families.html",
      title: "Deviation families",
      loading: "lazy",
    )))
  })
} else {
  figure(
    image("figures/l17_regret_equilibria/deviation_families.svg", width: 100%,
      alt: "Three maps on identical unit-square axes: the constant map 0.65, the affine map 0.2 + 0.6x, and the nonlinear example x squared."),
    caption: [The graphs above show one example from each deviation family. Dots mark $x = 0.2, 0.5, 0.8$.],
  )
}

#figure(
  {
    set text(size: 9pt)
    set par(justify: false)
    table(
      columns: (0.9fr, 1.2fr, 0.9fr, 1fr, 1.15fr),
      align: (left, center, center, center, center),
      inset: 5pt,
      stroke: 0.4pt + luma(180),
      table.header([*Regret notion*], [*Transformations* $phi.alt(x)$], [*Equilibrium*], [*Cumulative regret*], [*Algorithm*]),
      [External], [Constant $a$], [CCE], [$O(sqrt(T))$], [Gradient descent],
      [Linear swap], [Affine $A x + b$], [Linear CE], [$O(sqrt(T))$], [Ellipsoid-based],
      [Swap], [Arbitrary], [CE], [$O(T / (log T))$], [TreeSwap],
    )
  },
  kind: table,
  caption: [The table above compares the three regret notions across transformations, equilibrium, cumulative regret, and algorithm.],
) <tab-l17-regret-comparison>

External regret admits a simple and efficient algorithm, but restricts the player to constant deviations. Richer deviation families come at the expense of either convergence speed, as in swap regret, or algorithmic simplicity, as in linear swap regret.

This motivates the search for a useful middle ground: a richer family of transformations than constant deviations for which gradient descent retains its $O(sqrt(T))$ regret guarantee.

// When assembling Lecture 17, retain a single bibliography at its end.

= Proximal regret <sec-proximal-regret>

The previous section asks which useful deviation rules can be handled by simple learning algorithms. _Proximal regret_, introduced by #citet(<cai2025proximal>), uses rules with a simple idea: move toward actions we prefer, while paying a penalty for moving farther.

The _proximal operator_ balances two goals: choosing a strategy with a smaller value of $f$, and staying close to the original strategy $x$. A replacement $y$ is worth a larger move only if the decrease in $f(y)$ offsets the larger distance penalty. Small improvements therefore justify only small changes, while larger improvements can justify moving farther. Proximal regret asks whether using this same replacement rule on every round would have reduced our total loss.

== The proximal operator

Let $X subset.eq RR^d$ be the nonempty compact convex action set from the previous section. Take a proper, lower semicontinuous function $f: X -> RR union {+infinity}$. Here _proper_ means that $f$ is finite somewhere; the value $+infinity$ can exclude an action.

#definition[Proximal operator][
  The _proximal operator_ of $f$ maps an action $x$ to
  $
    op("prox")_f (x) := argmin_(y in X) { f(y) + 1/2 norm(y - x)_2^2 }.
  $
] <def-proximal-operator>

The term $f(y)$ favors strategies with smaller values of $f$, while the squared-distance term discourages large changes from $x$. Under the assumptions above, a minimizer exists. If there is more than one, fix a choice to define the rule. When $f$ is convex, the minimizer is unique. The same $f$ can give different replacements for different starting actions.

The function $f$ defines the replacement rule. We judge that rule using the actual round losses $ell^((t))$; the distance penalty is not added to those losses.

== Defining proximal regret

#definition[Proximal regret][
  For one fixed function $f$ and its chosen proximal operator, define
  $
    "Reg"_f^((T)) := sum_(t=1)^T lr( ell^((t))(x^((t))) - ell^((t))(op("prox")_f (x^((t)))) ).
  $
  To compare against a nonempty class $cF$ of such functions, take the supremum:
  $
    "Reg"_cF^((T)) := sup_(f in cF) "Reg"_f^((T)).
  $
] <def-proximal-regret>

The first expression is actual loss minus the loss of the replacement actions. Positive regret means the replacements would have performed better. The second expression takes the largest improvement over all functions in $cF$. This is $Phi$-regret with the deviation family $Phi_cF := {op("prox")_f : f in cF}$.

One function $f$ is used across all rounds. Its replacement can depend on the action played, but we cannot pick a new $f$ each round. This is why the supremum sits outside the sum.

Sublinear proximal regret means that no allowed rule offers a positive average improvement that stays bounded away from zero as $T$ grows. The total loss we could have saved may still grow, but it grows more slowly than the number of rounds. For example, a bound of $sqrt(T)$ on total regret gives an average improvement of at most $1/sqrt(T)$ per round, which goes to zero. If $cF$ contains $f equiv 0$, leaving every action unchanged is an allowed rule, so the regret is nonnegative.

The next section gives examples of these rules and connects them to familiar regret notions.

= Examples of proximal regret <sec-l17-proximal-examples>

We have seen that a strategy modification $phi : cX -> cX$ defines a regret benchmark. What kinds of modifications can be obtained from proximal operators? Recall that, for a nonempty compact convex set $cX subset.eq RR^d$ and a proper lower-semicontinuous function $f : cX -> (-infinity, +infinity]$, a _proximal deviation_ selects a minimizer
$
  "prox"_f(vx) in argmin_(vy in cX) { f(vy) + 1/2 norm(vy - vx)^2 }.
$
The function $f$ is fixed across rounds; it is not the online loss $ell^((t))$. A minimizer exists under these assumptions, although it need not be unique. Choosing one minimizer at each input gives a deviation rule $phi_f$. In the examples below the minimizer is unique, except where explicitly noted.

For losses $ell^((1)), dots, ell^((T))$ and played strategies $vx^((1)), dots, vx^((T))$, regret against a deviation rule $phi$ is
$
  R_T(phi) = sum_(t=1)^T (ell^((t))(vx^((t))) - ell^((t))(phi(vx^((t))))).
$
For a family $cal(F)$ of admissible functions, its proximal regret is the supremum of $R_T(phi_f)$ over $f in cal(F)$ *and* all allowed selections $phi_f$. In particular, the same deviation rule must be used across rounds. We will exhibit familiar deviation families by specifying $f$.

== Singleton indicators: external regret

#example[Constant deviations from singleton indicators][
  Fix an arbitrary comparison strategy $va in cX$ and define its indicator function by
  $
    f_va(vy) = cases(0 & "if" vy = va, +infinity & "otherwise")
  $
  Since every $vy != va$ has infinite objective value, the proximal problem has the unique minimizer $va$, independently of $vx$:
  $
    "prox"_(f_va)(vx) = va quad "for all" vx in cX.
  $
  Thus the family of singleton indicators produces _exactly_ the constant strategy modifications. Taking the supremum over this family yields
  $
    sup_(va in cX) R_T("prox"_(f_va))
      = sum_(t=1)^T ell^((t))(vx^((t)))
        - min_(va in cX) sum_(t=1)^T ell^((t))(va),
  $
  which is the usual external regret. In particular, full proximal regret is at least external regret, because it competes with a larger collection of deviations.
]

A useful contrast is the _identity_ deviation. If $f$ is constant (and finite) on $cX$, then its proximal objective is minimized uniquely by $vy = vx$, so $"prox"_f(vx) = vx$ and $R_T("prox"_f) = 0$. Consequently, full proximal regret is always nonnegative, even though external regret can be negative.

== Set indicators: nearest-point deviations

An indicator may also enforce membership in a larger set. For a nonempty closed subset $S subset.eq cX$, let $f_S(vy) = 0$ on $S$ and $+infinity$ outside $S$. Then
$
  "prox"_(f_S)(vx) in argmin_(vy in S) norm(vy-vx)^2.
$
The deviation moves to a nearest point of $S$. If $S$ is convex, this is the unique Euclidean projection $Pi_S(vx)$. If $S$ is nonconvex, multiple nearest points may exist; such selections still belong to the proximal-deviation family.

#example[Projection onto a feasible interval][
  For $cX = [0,1]$ and $S = [1/4, 3/4]$, the indicator deviation is
  $
    "prox"_(f_S)(x) = cases(
      1/4 & "if" x < 1/4,
      x & "if" 1/4 <= x <= 3/4,
      3/4 & "if" x > 3/4.
    )
  $
  Unlike the constant deviations above, the replacement strategy depends on the current strategy.
]

== Linear functions: projected translations

#example[Linear proximal objectives][
  Let $vv in RR^d$ and take $f_v(vy) = ip(vv,vy)$. Completing the square gives
  $
    ip(vv,vy) + 1/2 norm(vy-vx)^2
      = 1/2 norm(vy-(vx-vv))^2 + ip(vv,vx) - 1/2 norm(vv)^2.
  $
  The last two terms do not depend on $vy$. Hence
  $
    "prox"_(f_v)(vx) = Pi_cX(vx-vv).
  $
  Thus linear functions yield a family of _projected translations_: the deviation takes a fixed step and projects back to the strategy set. This choice of linear $f$ gives the deviations studied under _projection-based regret_ (also called _no-move regret_); compare Cai et al., Section 1.1.

  For a one-dimensional example, take $cX=[0,1]$ and $v=-0.3$. Then $"prox"_(f_v)(0.4)=0.7$, while $"prox"_(f_v)(0.9)=1$: the second step is truncated at the boundary. Unlike external regret, the comparator is not obliged to use the same replacement action on every round.
]

== Quadratic functions: affine deviations

Quadratic functions can encode more general affine strategy modifications. The constraint that the modification maps $cX$ back into itself is essential.

#example[An affine proximal map][
  Let $A in RR^(d times d)$ be symmetric positive definite and $vb in RR^d$. Suppose the affine map $phi(vx)=A vx+vb$ sends $cX$ into itself. Define on $cX$
  $
    f(vy)=1/2 vy^top (A^(-1)-I) vy - ip(A^(-1) vb,vy).
  $
  After adding the proximal quadratic, the terms depending on $vy$ become
  $
    1/2 vy^top A^(-1) vy - ip(A^(-1) vb + vx,vy).
  $
  Its gradient with respect to $vy$ is
  $
    A^(-1) vy - A^(-1) vb - vx,
  $
  which vanishes exactly at $vy=A vx+vb$. The Hessian $A^(-1)$ is positive definite. Therefore this point is the unique unconstrained minimizer, and our assumption $A vx+vb in cX$ makes it the constrained minimizer as well:
  $
    "prox"_f(vx) = A vx+vb.
  $
  For example, on $cX=[0,1]$, choosing $A=1/2$ and $b=1/4$ gives $f(y)=1/2 y^2 - 1/2 y$ and $"prox"_f(x)=x/2+1/4$. This sends the interval into $[1/4,3/4]$ and is neither an identity nor a constant map.
]

The calculation uses strict convexity of the *proximal objective*, whose Hessian is $A^(-1)$. It also uses feasibility: if $A vx+vb$ does not lie in $cX$, the unconstrained minimizer does not establish the displayed formula on $cX$. The result extends to symmetric positive-semidefinite (possibly singular) $A$ by a different argument; see #link("https://arxiv.org/html/2511.01852v3")[Cai et al., Section 3.3].

== A limitation: not every deviation is proximal

These examples cover much more than constant deviations, but not every strategy modification can be obtained from a proximal operator. The following elementary test identifies one obstruction.

#example[A deviation that cannot be proximal][
  Suppose $p = "prox"_f(x)$ and $q = "prox"_f(x')$ are any selected minimizers for the _same_ function $f$. Their optimality gives
  $
    f(p)+1/2 norm(p-x)^2 &<= f(q)+1/2 norm(q-x)^2, \
    f(q)+1/2 norm(q-x')^2 &<= f(p)+1/2 norm(p-x')^2.
  $
  Adding the inequalities cancels $f(p)$ and $f(q)$; expanding the squared norms yields
  $
    ip(p-q,x-x') >= 0.
  $
  In particular, on $cX=[-1,1]$, the reflection $phi(x)=-x$ cannot be a proximal deviation: choosing $x=1$ and $x'=-1$ makes the left-hand side equal to $(-2)(2)=-4$. This necessary _monotonicity_ condition is only a two-point test; the exact characterization uses cyclic monotonicity (#link("https://arxiv.org/html/2511.01852v3")[Cai et al., Section 3.2]).
]

Thus proximal regret strictly enriches the familiar constant-deviation benchmark while retaining a structured class of modifications. The following sections state and prove that online gradient descent controls regret against *every* proximal deviation with the same order-$sqrt(T)$ bound as for external regret.

// Source and adaptation note (for the TA's review):
// - Primary lecture source: L17 handwritten notes, page 7 (examples).
// - Cai, Daskalakis, Luo, Wei, Zheng (2026), arXiv:2511.01852v3,
//   Introduction and Sections 3.2-3.3, for formal definitions and qualifications.
// - Explanations, computations, interval example, and monotonicity demonstration
//   are written afresh for this section.
// - AI assistance with drafting, mathematical checks, and Typst editing must be disclosed in the PR and Gradescope report.

= Gradient descent minimizes proximal regret <sec-gd-proximal>

Now that we gave the definition of proximal regret and showed that it covers a wide range of regret notions, we show that gradient descent minimizes proximal regret. In particular, we will show the bound for any proper, lower semicontinuous function $f$.

We make the following assumptions.
- *Strategy set.* $cX subset.eq RR^d$ is nonempty, convex, and compact, with diameter at most $D$:
  $ norm(vx - vy) <= D quad forall vx, vy in cX. $
- *Losses.* At each time $t$, the loss $ell^((t)): cX -> RR$ is convex and differentiable, with gradients bounded by $G$:
  $ norm(nabla ell^((t))(vx)) <= G quad forall vx in cX, t = 1, ..., T. $


The algorithm is projected gradient descent with step size $eta > 0$:
$ vx^((t+1)) := Pi_cX (vx^((t)) - eta nabla ell^((t))(vx^((t)))), $
where $Pi_cX$ denotes the Euclidean projection onto $cX$.

#theorem[#citet(<cai2026proximal>)][
  Under the assumptions above, for every proper, lower semicontinuous function $f$, the proximal regret of projected gradient descent with step size $eta$ satisfies
  $ "Reg"_f^((T)) <= D^2 / (2 eta) + eta / 2 G^2 T. $
  In particular, choosing $eta = D \/ (G sqrt(T))$ gives
  $ "Reg"_f^((T)) <= D G sqrt(T) quad "for all" f "simultaneously". $
] <thm-gd-proximal>


#remark[
  If we know the time horizon $T$, we can choose $eta$ to optimize the bound.
  $ D^2/(2 eta) + eta/2 G^2 T = (D/sqrt(2 eta) - G sqrt((eta T)/2))^2 + D G sqrt(T) >= D G sqrt(T), quad "with equality iff" eta = D/(G sqrt(T)). $

  If we do not know $T$, we can use a doubling trick to achieve the same bound up to constant factors.
]

#[
#let prox = math.op("prox")
#set math.equation(numbering: "(1)")

#proof[
  We set $vg^((t)):= gradient ell^((t))(vx^((t))), vp^((t)):= prox_(f)(vx^((t)))$. For any function $f$ that satisfies the properties in the theorem statement, we define the Moreau-envelope potential $M_(f): cX -> RR$ by

  $ M_(f)(vx) = min_(vy in cX) {f(vy) + 1/2 norm(vx - vy)^2} qquad forall vx in cX $ <moreau-envelope-def>

  so that $M_(f)(vx)$ is the optimal value of the same objective that defines $prox_(f)(vx)$. We recall that the gradient update is $vx^((t+1)) = Pi_(cX)(vx^((t)) - eta vg^((t)))$.

  // We had used proj_(cX) in class at some points; however, other materials here use the Pi notation above.

  Since each $ell^((t))$ is convex, the first-order condition for convexity gives $forall vx, vp in cX$,
  $ ell^((t))(vx) - ell^((t))(vp) <= ip(gradient ell^((t))(vx), vx - vp). $ <eq-convex-loss>

  Using this inequality, we can bound the regret for any $f$:

  $ "Reg"^((T))_(f) &= sum_(t=1)^(T) ell^((t))(vx^((t))) - sum_(t=1)^(T) ell^((t))(vp^((t))) = sum_(t=1)^(T) (ell^((t))(vx^((t))) - ell^((t))(vp^((t)))) \
  &limits(<=)^((#[@eq-convex-loss])) sum_(t=1)^(T) ip(vg^((t)), vx^((t)) - vp^((t))). $ <eq-regret>

  Next, we analyze $M_(f)(vx^((t+1)))$ for any $f$. We first bound $M_(f)(vx)$ loosely. Let $vm in argmin_(vy in cX) f(vy)$. Then, for any $vx in cX$,

  $ f(vm) <= M_(f)(vx) limits(=)^((#[@moreau-envelope-def])) min_(vy in cX) {f(vy) + 1/2 norm(vx - vy)^2} <= f(vm) + 1/2 D^2. $ <eq-global-mf-bound>

  We now bound $M_(f)(vx^((t+1)))$ more tightly and in terms of $vx^((t))$ and our parameters. We know that for any closed convex set $cS$, as shown in #citep(<ryu2016primer>, [Section 3, pages 7-8]), $forall va, vb in RR^d$

  $ norm(Pi_(cS) (va) - Pi_(cS) (vb)) <= norm(va - vb). $ <eq-projection>

  By the fact that $vp^((t))$ is already in $cX$, $forall t = 1,...,T$,
  $ M_(f)(vx^((t+1))) &limits(=)^((#[@moreau-envelope-def])) min_(vy in cX) {f(vy) + 1/2 norm(vx^((t+1)) - vy)^2} <= f(vp^((t))) + 1/2 norm(vx^((t+1)) - vp^((t)))^2\
  &= f(vp^((t))) + 1/2 norm(Pi_(cX)(vx^((t)) - eta vg^((t))) - Pi_(cX)(vp^((t))))^2 \
  &limits(<=)^((#[@eq-projection])) f(vp^((t))) + 1/2 norm(vx^((t)) - eta vg^((t)) - vp^((t)))^2 \
  &= (f(vp^((t))) + 1/2 norm(vx^((t)) - vp^((t)))^2) + 1/2 norm(eta vg^((t)))^2 - ip(vx^((t)) - vp^((t)), eta vg^((t))) \
  &= M_(f)(vx^((t))) + 1/2 eta^2 norm(vg^((t)))^2 - eta ip(vx^((t)) - vp^((t)), vg^((t))) \
  &<= M_(f)(vx^((t))) + 1/2 eta^2 G^2 - eta ip(vx^((t)) - vp^((t)), vg^((t))).
  $
  Rearranging,
  $
    ip(vx^((t)) - vp^((t)), vg^((t))) <= frac(M_(f)(vx^((t))) - M_(f)(vx^((t+1))), eta) + 1/2 eta G^2
  $ <eq-ip-upper-bound>
  which, combined with (@eq-regret) and (@eq-global-mf-bound), implies
  $
    "Reg"_(f)^((T)) &limits(<=)^((#[@eq-regret])) sum_(t=1)^(T) ip(vg^((t)), vx^((t)) - vp^((t))) \
    &limits(<=)^((#[@eq-ip-upper-bound])) sum_(t=1)^(T) (frac(M_(f)(vx^((t))) - M_(f)(vx^((t+1))), eta) + 1/2 eta G^2) \
    &= frac(sum_(t=1)^(T) (M_(f)(vx^((t))) - M_(f)(vx^((t+1)))), eta) + 1/2 eta G^2T \
    &= frac(M_(f)(vx^((1))) - M_(f)(vx^((T+1))), eta) + 1/2 eta G^2T \
    &limits(<=)^((#[@eq-global-mf-bound])) frac((f(vm) + 1/2 D^2) - f(vm), eta) + 1/2 eta G^2T \
    &= frac(D^2, 2 eta) + 1/2 eta G^2 T.
  $
]

#remark[Since this upper bound does not depend on $f$, it holds for all admissible $f$ simultaneously.]

// Referring to Task 7/8 might be useful here.
*Implication for local $Phi$-equilibria.* As seen in the examples above,
for linear $f_(vv)(vy) = ip(vv, vy)$ with $norm(vv) <= delta$, $prox_(f_(vv))(vx) = Pi_(cX)(vx - vv)$,
which is a deviation that moves $vx$ by at most $delta$ by (@eq-projection). Hence, gradient descent with $eta = D / (G sqrt(T))$
has regret at most $D G sqrt(T)$ against all such $delta$-local deviations simultaneously.
]

#block(breakable: false)[
= Bibliography
#lec_bibliography("meta/refs.bib", title: none)
]

#changelog[
  - 2026-11-23: Garrett Campagna wrote the introduction to non-concave games, the no-equilibrium example, the discussion of why classical solution concepts become intractable, and the summary table.
  - Jerry Liu contributed the introduction to $Phi$-equilibrium and its connections to CE, CCE, and $Phi$-regret.
  - 2026-11-17: Alfredo Celedon Fuentes wrote the definitions, worked examples, two-player figure, and explanations of the curvature bound and hardness proofs. ChatGPT assisted with drafting, checking the mathematics and references, and preparing the Typst source.
  - Ashton Axe contributed the coordinated-deviation example and its contour figure.
  - 2026-11-25: Diego de Lope contributed the recap of regret minimization and equilibrium computation.
  - Wyatt Mowery contributed the introduction and definitions for the proximal operator and proximal regret.
  - Daeho Lee contributed the worked proximal-regret examples and the monotonicity limitation.
  - Mehmet Can Bastemir contributed the projected gradient descent theorem, its assumptions, and the step-size remark.
  - Irem Gulce Yazgan contributed the Moreau-envelope proof and the implication for local $Phi$-equilibria.
]

*AI assistance disclosures*

*Diego de Lope.* AI assistance was used for formatting, references, and the interactive illustrative example.

*Daeho Lee.* ChatGPT was used to help draft and organize the section, derive and check mathematical examples, generate and revise Typst source, and review the rendered output. The final material was reviewed before submission.
