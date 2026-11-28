#import "meta/gabri_notes.typ": *
#import "meta/note-status.typ": note-status
#let cF = $cal(F)$
#show: gabri_notes.with(
  lec_num: 17,
  date: [Thu, Nov 12, 2026],
  title: "Task 6: Proximal Regret",
  instructor: [Weiqiang Zheng],
)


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

#lec_bibliography("meta/refs.bib")
