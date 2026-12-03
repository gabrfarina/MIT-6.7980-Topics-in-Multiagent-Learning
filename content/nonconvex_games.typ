#import "meta/gabri_notes.typ": *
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
    u_1 (x_1, x_2) = (x_1 - x_2)^2, quad u_2 (x_1, x_2) = -(x_1 - x_2)^2.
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

Every classical solution concept either fails to exist or is intractable in non-concave games. The rest of the lecture combines correlation with restricted, local deviations into _local $Phi$-equilibria_. As we will see, this concept becomes efficiently computable right where a gradient step can certify progress, and gradient descent achieves it by minimizing a strong notion of regret called _proximal regret_.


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

= Bibliography
#lec_bibliography("meta/refs.bib", title: none)

#changelog[
  - 2026-11-30: Garrett Campagna wrote the introduction to non-concave games, the setting, the no-equilibrium example, and the summary table.
  - 2026-12-03: Added Jerry Liu's section on $Phi$-equilibrium and $Phi$-regret.
]
