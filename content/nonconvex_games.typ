#import "meta/gabri_notes.typ": *
#show: gabri_notes.with(
  lec_num: 17,
  date: [Thu, Nov 12, 2026],
  title: "Nonconvex games",
  instructor: [Weiqiang Zheng],
)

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

= Bibliography
#lec_bibliography("meta/refs.bib", title: none)

#changelog[
  - 2026-12-03: Alfredo Celedon contributed to “Local Nash equilibrium,” “Local $Phi$-equilibrium,” and “The role of smoothness.” ChatGPT assisted with drafting the structure, checking the calculations and references, and preparing the Typst source.
]
