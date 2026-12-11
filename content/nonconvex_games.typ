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
= Local Nash and local $Phi$-equilibria <sec-l17-local-definitions>

An _action profile_ $vx=(vx_1,...,vx_n)$ records one feasible action for each of the $n$ players. In a _unilateral deviation_, player $i$ changes their own action while the other players keep theirs fixed. Write $cX_i$ for player $i$'s feasible actions, $vx_(-i)$ for the other players' actions, and $u_i(vx)$ for player $i$'s payoff.

== Local Nash equilibrium <sec-l17-local-nash-definition>

Fix a profile $vx^star$. The local Nash condition asks how much each player could gain by switching to a nearby feasible action on their own.

#definition[Local Nash equilibrium][
  Fix a radius $delta>0$ and a payoff tolerance $epsilon.alt>=0$. A profile $vx^star$ is an _$(epsilon.alt,delta)$-local Nash equilibrium_ if, for every player $i$ and every $z in cX_i$ with $norm(z-vx_i^star)<=delta$,
  $
    u_(i)(z,vx_(-i)^star) - u_(i)(vx^star) <= epsilon.alt.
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

== The role of smoothness <sec-l17-local-curvature>

On a convex action set, suppose player $i$'s gradient in their own action is $L$-Lipschitz. For a feasible move $h=z-vx_i$ of length at most $delta$, smoothness bounds the error in the gain predicted by the gradient.
$
  abs(u_(i)(z,vx_(-i))-u_(i)(vx)-ip(nabla_(vx_i) u_(i)(vx),h))
    <= L/2 norm(h)^2 <= L delta^2/2.
$
The inner product is the payoff gain predicted by the gradient. For any move of length at most $delta$, the actual gain can differ from that prediction by at most $L delta^2/2$. Halving the radius divides this error bound by four.

The same bound holds after averaging over recommendations. If every allowed rule has expected linear gain at most $epsilon.alt - L delta^2/2$, then every rule has expected payoff gain at most $epsilon.alt$. In particular, if all expected linear gains are at most zero, the gradient certifies a tolerance of $L delta^2/2$ #citep(<cai2024tractable>, [Section 4]). Below this $O(L delta^2)$ threshold, however, the problem becomes computationally intractable: finding an $(epsilon.alt, delta)$-local $Phi$-equilibrium is #NP\-hard when $epsilon.alt = o(delta^2)$ #citep(<cai2024tractable>, [Theorem 7]). For local Nash equilibrium, even in smooth two-player zero-sum games with coupled linear constraints, computing an $(epsilon.alt, delta)$-local min-max equilibrium is #PPAD\-complete when $epsilon.alt <= L delta^2$ #citep(<daskalakis2021complexity>, [Theorems 4.3--4.4]).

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


= Bibliography
#lec_bibliography("meta/refs.bib", title: none)

#changelog[
  - 2026-11-30: Garrett Campagna wrote the introduction to non-concave games, the setting, the no-equilibrium example, and the summary table.
  - 2026-12-03: Added Jerry Liu's section on $Phi$-equilibrium and $Phi$-regret.
  - 2026-12-03: Alfredo Celedon contributed to “Local Nash equilibrium,” “Local $Phi$-equilibrium,” and “The role of smoothness.” ChatGPT assisted with drafting the structure, checking the calculations and references, and preparing the Typst source.
]
