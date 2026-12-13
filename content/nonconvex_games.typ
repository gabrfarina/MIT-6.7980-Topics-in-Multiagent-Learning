#import "meta/gabri_notes.typ": *
#let cF = $cal(F)$
#show: gabri_notes.with(
  lec_num: 17,
  date: [Thu, Nov 12, 2026],
  title: "Nonconvex games",
  instructor: [Weiqiang Zheng],
)

= Why non-concave games? <sec-l17-intro>

Almost every game we have studied so far had a hidden convexity built in. In a normal-form game, a player's expected utility is _linear_ in their own mixed strategy; in the online convex optimization setting, losses are convex in the learner's decision. This structure is what powered the existence theorems and the efficient learning algorithms of the previous lectures.

Many multiagent problems arising in machine learning do not have this structure. When a player's strategy is the parameter vector of a neural network (as for the generator and discriminator of a generative adversarial network, the attacker and defender in adversarial training, or the policies of agents in multi-agent reinforcement learning), the player's utility is typically far from concave in their own strategy. #citet(<daskalakis2022nonconcave>) frames understanding such games as a central challenge for game theory, and asks: is there a theory of non-concave games, and which solution concepts are _meaningful, universal, and tractable_? This lecture develops one answer.

#remark[Concave utilities, convex losses][
  We follow the game-theoretic convention that players _maximize_ utilities. A utility that is concave in a player's own strategy is the same as a loss that is convex in it, so "non-concave games" (stated in terms of utilities) and "nonconvex games" (stated in terms of losses) refer to the same class of games.
]

== The setting <sec-l17-setting>

#definition[Smooth game][
  A _smooth game_ consists of $n$ players $[n] = {1, ..., n}$. Each player $i$ chooses a strategy $vx_i$ from a nonempty, convex, compact set $cX_i subset.eq RR^(d_i)$ with diameter at most $D_i$. Writing $cX := cX_1 times ... times cX_n$ for the set of strategy profiles, player $i$ receives utility $u_i : cX -> [0, 1]$. We assume that each $u_i$ is $G$-Lipschitz and $L$-smooth (that is, its gradient is $L$-Lipschitz) in $vx_i$.

  The game is _concave_ if, for every player $i$ and every $vx_(-i)$, the function $vx_i |-> u_i (vx_i, vx_(-i))$ is concave. Otherwise, it is _non-concave_.
]

The strategy sets are still convex and only the shape of the utilities changes. Normal-form games are a special case of concave games since $u_i$ is linear in a player's own mixed strategy $vx_i in Delta(A_i)$.

== Nash equilibria may not exist <sec-l17-no-nash>

Recall the #lecture-link("nfgs_nash", <def-nash-equilibrium>)[Nash equilibrium]: a profile $vx^* in cX$ such that, for every player $i$ and every $vx_i in cX_i$,
$
  u_i (vx^*) >= u_i (vx_i, vx^*_(-i)).
$
In concave games, a Nash equilibrium always exists #citep(<debreu1952social>, <rosen1965existence>). The proof applies Kakutani's fixed-point theorem to the best-response correspondence, and concavity is exactly what makes each player's set of best responses convex. Without concavity, that step fails, and so can the conclusion.

#example[A smooth game without a Nash equilibrium][
  Let $n = 2$ and $cX_1 = cX_2 = [0, 1]$, with
  $
    u_1 (x_1, x_2) = (x_1 - x_2)^2, quad u_2 (x_1, x_2) = 1 - (x_1 - x_2)^2.
  $
  Player 1 wants to be far from Player 2, and Player 2 wants to be close to Player 1. The utilities are smooth, and $u_2$ is concave in $x_2$, but $u_1$ is _convex_ in $x_1$.

  Suppose $(x_1^*, x_2^*)$ were a Nash equilibrium. Player 2's unique best response is to match Player 1, so $x_2^* = x_1^*$, and Player 1's utility is $0$. But Player 1 can then move to whichever endpoint of $[0, 1]$ is farther from $x_2^*$, which is at distance at least $1\/2$, and obtain utility at least $1\/4 > 0$. This contradicts the equilibrium condition, so no Nash equilibrium exists.

  Note that Player 1's best responses always lie at the endpoints $0$ and $1$: the best-response set is ${1}$ when $x_2 < 1\/2$, ${0}$ when $x_2 > 1\/2$, and ${0, 1}$ when $x_2 = 1\/2$. That last set is not convex, which is where the Kakutani argument breaks.
]

== Classical solution concepts at a glance <sec-l17-summary>

Letting players randomize or correlate their strategies restores existence, which is discussed in the next section, but not tractability as even computing a coarse correlated equilibrium is #NP\-hard in non-concave games #citep(<cai2024tractable>). Since gradients only see local information, intuition would be to ask only for _local_ stability instead, but local Nash equilibria are also intractable in general #citep(<daskalakis2021complexity>). @tab-l17-summary summarizes the picture.

#figure(
  {
    set par(justify: false)
    table(
      columns: 3,
      align: (left + horizon, left + horizon, left + horizon),
      inset: .6em,
      stroke: (x, y) => if y == 0 { (bottom: 0.6pt) } else { none },
      [*Solution concept*], [*Concave games*], [*Non-concave games*],
      [Nash equilibrium], [Exists; #PPAD\-hard even for normal-form games], [May not exist],
      [Mixed NE, CE, CCE], [Exist; CE and CCE are learnable efficiently by no-regret dynamics], [Exist, but may need infinite support; #NP\-hard even for CCE],
      [Local Nash equilibrium], [Coincides with Nash equilibrium], [Exists for weak enough stability; intractable in general],
    )
  },
  caption: [Classical solution concepts in concave and non-concave games.],
) <tab-l17-summary>

This motivates a more general question: which deviations should an equilibrium rule out?

= $Phi$-equilibrium <sec-l17-phi-equilibrium>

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

= Why consider local solutions? <sec-l17-local-motivation>

The computational obstacles above motivate weakening the deviations an equilibrium must withstand. A global guarantee compares against every feasible unilateral deviation, including distant strategies. A _local_ guarantee instead asks whether a player can gain substantially through a small feasible change, keeping the opponents fixed. This matches the local information available to gradient-based learning, although locality alone does not ensure tractability.

For concave utilities, exact local best responses are already global best responses: if a better strategy existed, concavity would make any positive step along the segment toward it profitable, however small. Nonconcavity breaks this implication.

#example[A profitable deviation outside the neighborhood][
  Fix the opponents' strategies and consider the utility $u(x)=(2+x^3-x^2)/6$ on $[-1,2]$. At $x=0$, every feasible deviation of distance at most $1$ satisfies
  $ u(x)-u(0)=frac(x^2(x-1),6)<=0 quad "for" abs(x)<=1. $
  Nevertheless, moving to $x=2$ raises utility from $1/3$ to $1$. Thus stability against nearby deviations can coexist with a substantial gain from a distant strategy.
] <ex-l17-local-global-gap>

Local solution concepts therefore provide a weaker incentive guarantee: they describe resistance to nearby unilateral changes, not the absence of all profitable deviations. The next section specifies the allowed deviations and approximation error, and explains when these guarantees can be computed efficiently.

= Local Nash and local $Phi$-equilibria <sec-l17-local-definitions>

An _action profile_ $vx=(vx_1,...,vx_n)$ records one feasible action for each of the $n$ players. In a _unilateral deviation_, player $i$ changes their own action while the other players keep theirs fixed. Write $cX_i$ for player $i$'s feasible actions, $vx_(-i)$ for the other players' actions, and $u_(i)(vx)$ for player $i$'s payoff.

== Local Nash equilibrium <sec-l17-local-nash-definition>

Fix a profile $vx^*$. The local Nash condition asks how much each player could gain by switching to a nearby feasible action on their own.

#definition[Local Nash equilibrium][
  Fix a radius $delta>0$ and a payoff tolerance $epsilon.alt>=0$. A profile $vx^*$ is an _$(epsilon.alt,delta)$-local Nash equilibrium_ if, for every player $i$ and every $z in cX_i$ with $norm(z-vx_i^*)<=delta$,
  $
    u_(i)(z,vx_(-i)^*) - u_(i)(vx^*) <= epsilon.alt.
  $
] <def-l17-local-nash>

The first payoff is what player $i$ would earn after switching to $z$. Subtracting their current payoff gives the gain from that move. The radius $delta$ is measured in units of action, and $epsilon.alt$ is measured in units of payoff. An _exact local Nash equilibrium_ satisfies the condition with $epsilon.alt=0$ for some positive radius.

== Local $Phi$-equilibrium <sec-l17-local-phi-definition>

Now suppose a profile is drawn from a joint distribution $r$, and each player privately receives their own action as a recommendation. A player can decide how to deviate based on that recommendation. Whenever they receive the same recommendation, their rule must prescribe the same action.

#definition[Local $Phi$-equilibrium][
  Let $r$ be a joint distribution on action profiles. For each player $i$, let $Phi_(i)(delta)$ be the set of all measurable rules $phi.alt_i:cX_i->cX_i$ such that
  $
    norm(phi.alt_(i)(z)-z)<=delta quad "for every" z in cX_i.
  $
  The distribution $r$ is an _$(epsilon.alt,delta)$-$Phi$-equilibrium_ if, for every player $i$ and every $phi.alt_i in Phi_(i)(delta)$,
  $
    EE_(vx ~ r) [u_(i)(phi.alt_(i)(vx_i), vx_(-i)) - u_(i)(vx)] <= epsilon.alt.
  $
] <def-l17-local-phi>

The first inequality limits how far a rule can move any recommendation. The second compares two payoffs on the _same draw_. In the first, player $i$ uses the rule. In the second, they follow their recommendation. Everyone else follows theirs in both cases. The difference is the gain from the rule. No allowed rule may gain more than $epsilon.alt$ on average, even if it gains more on some draws #citep(<cai2024tractable>, [Definitions 1 and 3]).

When $r$ puts all its probability on one profile, a rule can prescribe any nearby feasible action at that profile. The local $Phi$ condition then reduces to the local Nash condition.

// Place after the discussion of local Nash and local Phi-equilibria.
#example[Coordinated deviations at a strict Nash equilibrium][
  Let $x, y in [-1, 1]$ be the actions of two players with a common payoff.
  We plot the score
  $
    u(x, y) = 3 x y - x^2 - y^2 + (x^4 + y^4) / 2.
  $
  Since $-4 <= u(x, y) <= 2$, the normalized payoff $(u(x, y) + 4) / 6$
  lies in $[0, 1]$ and preserves the comparisons below. The score is
  smooth and symmetric. Its second derivative in $x$, $-2 + 6 x^2$,
  is positive near $x = 1$, so it is nonconcave in each player's action.

  *One player moves.* At $(0, 0)$, the score is zero. If either player
  moves alone to $t != 0$, the score changes by
  $-t^2 + t^4 / 2 <= -t^2 / 2 < 0$. Thus $(0, 0)$ is a strict Nash
  equilibrium. The point mass at this profile is also an exact local
  $Phi$-equilibrium for every deviation radius, since each rule changes
  only one player's action.

  *Both players move.* At $(t, t)$, the score is $t^2 + t^4 > 0$ for
  any nonzero $t in [-1, 1]$. Every neighborhood of $(0, 0)$ therefore
  contains an outcome that both players strictly prefer.
] <sec-l17-coordinated-deviations>

#figure(
  image(
    "figures/l17_coordinated_deviations/payoff_contours.svg",
    width: 240pt,
    alt: "Shared score contours with two axis arrows from the origin showing losses and a diagonal arrow showing a gain.",
  ),
  caption: [
    The dashed arrows show unilateral moves from the equilibrium that lower
    the shared score. The diagonal arrow shows a joint move that raises it.
  ],
) <fig-l17-coordinated-payoff>

== The role of smoothness <sec-l17-local-curvature>

On a convex action set, suppose player $i$'s gradient in their own action is $L$-Lipschitz. For a feasible move $h=z-vx_i$ of length at most $delta$, smoothness bounds the error in the gain predicted by the gradient.
$
  abs(u_(i)(z,vx_(-i))-u_(i)(vx)-ip(nabla_(vx_i) u_(i)(vx),h))
    <= L/2 norm(h)^2 <= L delta^2/2.
$
The inner product is the payoff gain predicted by the gradient. For any move of length at most $delta$, the actual gain can differ from that prediction by at most $L delta^2/2$. Halving the radius divides this error bound by four.

The same bound holds after averaging over recommendations. If every allowed rule has expected linear gain at most $epsilon.alt - L delta^2/2$, then every rule has expected payoff gain at most $epsilon.alt$. In particular, if all expected linear gains are at most zero, the gradient certifies a tolerance of $L delta^2/2$ #citep(<cai2024tractable>, [Section 4]). Below this $O(L delta^2)$ threshold, however, the problem becomes computationally intractable: finding an $(epsilon.alt, delta)$-local $Phi$-equilibrium is #NP\-hard when $epsilon.alt = o(delta^2)$ #citep(<cai2024tractable>, [Theorem 7]). For local Nash equilibrium, even in smooth two-player zero-sum games with coupled linear constraints, computing an $(epsilon.alt, delta)$-local min-max equilibrium is #PPAD\-complete when $epsilon.alt <= L delta^2$ #citep(<daskalakis2021complexity>, [Theorems 4.3--4.4]).

// Task 5
= From local equilibria to $Phi$-regret minimization <sec-l17-regret-equilibria>

Having reduced the computation of local equilibria to controlling linearized deviation gains, we are interested in which families of transformations $Phi$ admit efficient learning in online convex optimization.

Recall from #lecture-link("learning_intro", <sec-phi-regret>)[Lecture 4] that minimizing $Phi$-regret allows us to compute $Phi$-equilibria. Richer families of transformations yield stronger equilibrium guarantees, but may come at a greater computational cost. Let us examine whether three regret minimization algorithms we've covered so far can reconcile these two objectives.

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
} 
#figure(
  image("figures/l17_regret_equilibria/deviation_families.svg", width: 100%,
    alt: "Three maps on identical unit-square axes: the constant map 0.65, the affine map 0.2 + 0.6x, and the nonlinear example x squared."),
  caption: [The graphs above show one example from each deviation family. Dots mark $x = 0.2, 0.5, 0.8$.],
)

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

// Task 6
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

// Task 7

= Examples of proximal regret <sec-l17-proximal-examples>

The definition above gives a way to turn a function $f$ into a strategy modification. We now look at three choices of $f$ that recover familiar classes of deviations. These examples follow #citet(<cai2026proximal>).

== Singleton indicators: external regret

#example[Constant deviations][
  Fix a comparison strategy $va in cX$ and let
  $
    f_va(vy) = cases(0 & "if" vy = va, +infinity & "otherwise").
  $
  The only point where $f_va$ is finite is $va$, so its proximal operator is constant:
  $
    op("prox")_(f_va)(vx) = va quad "for all" vx in cX.
  $
  Hence regret against these proximal deviations is precisely external regret:
  $
    sup_(va in cX) sum_(t=1)^T lr(ell^((t))(vx^((t))) - ell^((t))(va))
    = sum_(t=1)^T ell^((t))(vx^((t))) - inf_(va in cX) sum_(t=1)^T ell^((t))(va).
  $
  In particular, full proximal regret is at least external regret.
]

== Linear functions: projected translations

#example[Projected translations][
  For a vector $vv in RR^d$, choose $f_v(vy) = ip(vv, vy)$. Completing the square gives
  $
    ip(vv, vy) + 1/2 norm(vy-vx)^2
    = 1/2 norm(vy-(vx-vv))^2 + ip(vv,vx) - 1/2 norm(vv)^2.
  $
  The terms after the squared norm do not depend on $vy$, so
  $
    op("prox")_(f_v)(vx) = Pi_cX(vx-vv).
  $
  Thus the same vector $vv$ determines a projected step at each round, while the replacement action depends on the current $vx$. For example, on $cX=[0,1]$ with $v=-0.3$, the actions $0.4$ and $0.9$ are sent to $0.7$ and $1$, respectively.
]

== Quadratic functions: affine deviations

#example[An affine proximal map][
  Let $A in RR^(d times d)$ be symmetric positive definite and let $vb in RR^d$. Assume that $A vx+vb in cX$ for every $vx in cX$. Set
  $
    f(vy) = 1/2 vy^top (A^(-1)-I)vy - ip(A^(-1)vb,vy).
  $
  Up to terms independent of $vy$, the proximal objective becomes
  $
    1/2 vy^top A^(-1)vy - ip(A^(-1)vb+vx,vy).
  $
  Its gradient vanishes at $vy=A vx+vb$, and its Hessian $A^(-1)$ is positive definite. Since this minimizer lies in $cX$ by assumption,
  $
    op("prox")_f(vx)=A vx+vb.
  $
  For instance, on $cX=[0,1]$, take $A=1/2$ and $b=1/4$. Then $f(y)=1/2 y^2-1/2 y$ and $op("prox")_f(x)=x/2+1/4$.
]

The three cases recover constant deviations, projected translations, and a family of affine deviations. Unlike external regret, the latter two allow the replacement action to depend on the learner's current action. The next section shows that projected gradient descent controls regret against the full class of proximal deviations, not just these examples.


// Task 8


= Gradient descent minimizes proximal regret <sec-gd-proximal>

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


// Task 9
#proof[
  #let prox = math.op("prox")
  #set math.equation(numbering: "(1)")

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
    &= frac(D^2, 2 eta) + frac(eta, 2) G^2T.
  $
]

#remark[Since this upper bound does not depend on $f$, it holds for all admissible $f$ simultaneously.]

// Also Task 8 adding another remark about the theorem

#remark[
  If we know the time horizon $T$, we can choose $eta$ to optimize the bound. 
  $ D^2/(2 eta) + eta/2 G^2 T = (D/sqrt(2 eta) - G sqrt((eta T)/2))^2 + D G sqrt(T) >= D G sqrt(T), quad "with equality iff" eta = D/(G sqrt(T)). $
  
  If we do not know $T$, we can use a doubling trick to achieve the same bound up to constant factors.
]

*Implication for local $Phi$-equilibria.* As seen above, for linear $f_(vv)(vy) = ip(vv, vy)$ with $norm(vv) <= delta$, $op("prox")_(f_(vv))(vx) = Pi_(cX)(vx - vv)$,
which is a deviation that moves $vx$ by at most $delta$ by (@eq-projection). Hence, gradient descent with $eta = D / (G sqrt(T))$
has regret at most $D G sqrt(T)$ against all such $delta$-local deviations simultaneously.

= Bibliography
#lec_bibliography("meta/refs.bib", title: none)

#changelog[
  - 2026-11-25: Diego de Lope contributed the recap of regret minimization and equilibrium computation.
  - 2026-11-30: Garrett Campagna wrote the introduction to non-concave games, the setting, the no-equilibrium example, and the summary table.
  - 2026-12-03: Added Jerry Liu's section on $Phi$-equilibrium and $Phi$-regret.
  - 2026-12-03: Alfredo Celedon contributed to “Local Nash equilibrium,” “Local $Phi$-equilibrium,” and “The role of smoothness.” ChatGPT assisted with drafting the structure, checking the calculations and references, and preparing the Typst source.
  - 2026-12-12: Mehmet Can Bastemir stated the theorem that projected gradient descent minimizes proximal regret.
  - 2026-12-13: Michael Zhang contributed “Why consider local solutions?” (Task 3), with AI assistance for drafting and validation.
]
