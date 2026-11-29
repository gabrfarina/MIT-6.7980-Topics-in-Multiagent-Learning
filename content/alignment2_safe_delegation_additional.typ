#import "meta/gabri_notes.typ": *
#import "meta/note-status.typ": note-status
#show: gabri_notes.with(
  lec_num: 14,
  date: [Tue, Nov 10, 2026],
  title: "Alignment (part II)",
  instructor: [Natalie Collina],
)

// Section 3d (L14): additional results on safe delegated authorization.
// This file compiles on its own. When it is merged into the Section 3 PR:
//  - drop the first sentence of the first subsection, which restates the approval rule of Section 3b,
//  - demote the headings by one level if Section 3 is a top-level "=" heading,
//  - replace the hard-coded "Section 3c" and the TODO(merge) notes with labels,
//  - check that the sd- labels do not collide with labels chosen in Sections 3a-3c.
// Notation follows the slides: user utility u_A, reviewer utilities u_1, ..., u_n,
// baseline q^b (one round) or pi_0 (many rounds), proposal q^p.

#note-status[Draft of Section 3d (L14, additional results on safe delegation) - work in progress.]

= Safe delegation: additional results <sec-sd-more>

== The single-round theorem in inequality form <sec-sd-converse>

// TODO(merge): drop this subsection if Section 3c already proves the converse in this form.
In the single-round model of Section 3c, reviewer $i$ approves a proposal $q^p$ when $EE_(q^p)[u_i] >= EE_(q^b)[u_i]$. The long-horizon result below uses the single-round theorem in a form that also covers deterministic baselines, the usual case for $pi_0$ in an MDP (in @ex-sd-mdp, $pi_0$ always plays $"keep"$). Under the unanimous rule, the panel is safe if and only if there are weights $alpha_i >= 0$ such that
$
  u_A (a) - EE_(q^b)[u_A] >= sum_i alpha_i (u_i (a) - EE_(q^b)[u_i]) quad "for every action" a.
$
When $q^b$ assigns positive probability to every action, this reduces to $u_A = sum_i alpha_i u_i + beta$ for some $beta in RR$. The "if" direction follows by averaging over $a ~ q^p$. For the "only if" direction, minimize $EE_q [u_A] - EE_(q^b)[u_A]$ over all $q$ with $EE_q [u_i] >= EE_(q^b)[u_i]$ for every $i$. This linear program has optimal value $0$ exactly when the panel is safe, and the optimal dual variables of the approval constraints are then the weights $alpha_i$; if no such weights exist, the minimizer is a harmful proposal that every reviewer approves (cf. #citep(<collina2026delegating>, [Thm.~1])).

== From one decision to long horizons <sec-sd-mdp>

An agent that edits files or executes transactions acts repeatedly, and each action changes the state in which the next action is proposed. Voting on per-step utilities is not enough: a reviewer who only tracks failures sees no difference at the step where the risk is taken (@ex-sd-mdp). We therefore let reviewers compare long-run values.

Consider a finite discounted MDP with states $y in cY$, actions $a in cA$, transition probabilities $P(dot mid(|) a, y)$, discount factor $gamma in (0, 1)$, per-step utilities $u_j : cA times cY -> RR$ for $j in {A, 1, ..., n}$, and a stationary baseline policy $pi_0$. For a per-step utility $u$, let $V^(pi_0)(u, y)$ be the expected discounted utility of following $pi_0$ from $y$, and let
$
  Q^(pi_0)(u, a, y) & := u(a, y) + gamma EE_(y' ~ P(dot mid(|) a, y))[V^(pi_0)(u, y')], \
  "Adv"_j (q, y) & := EE_(a ~ q)[Q^(pi_0)(u_j, a, y)] - V^(pi_0)(u_j, y), quad q in Delta(cA).
$
Thus the _advantage_ $"Adv"_j (q, y)$ is the change in $j$'s expected discounted utility when the first action is drawn from $q$ instead of $pi_0(dot mid(|) y)$ and $pi_0$ is followed afterwards; in particular $"Adv"_j (pi_0(dot mid(|) y), y) = 0$. We write $"Adv"_j (a, y)$ when $q$ plays $a$ with probability one. At each step $t$, the proposer chooses $q_t in Delta(cA)$ as a function of the history of states, proposals, votes and actions, reviewer $i$ approves if and only if $"Adv"_i (q_t, y_t) >= 0$ (@fig-sd-local-global, left), and $a_t$ is drawn from $q_t$ if every reviewer approves and from $pi_0(dot mid(|) y_t)$ otherwise.

#definition[Long-run safety][
  Let $J(u_A, y_0)$ be the user's expected discounted utility when this process starts at $y_0$ with a given proposer. The panel is _long-run safe_ if $J(u_A, y_0) >= V^(pi_0)(u_A, y_0)$ for every initial state $y_0$ and every proposer.
] <def-sd-long-run-safe>

Each vote assumes that $pi_0$ is followed afterwards, while later proposals deviate as well (@fig-sd-local-global, right); the next theorem shows that these one-deviation checks nonetheless add up.

#figure(
  image(
    "figures/alignment2_safe_delegation_additional/local_vs_global.svg",
    width: 100%,
    alt: "Left: from state y_t, one path takes a first action drawn from the proposal and then follows the baseline, and another path follows the baseline from the start; the reviewer approves if and only if the first path is worth at least as much. Right: a run y_0, y_1, y_2, y_3 in which executed proposals and baseline actions alternate, with the performance-difference identity below.",
  ),
  caption: [Local votes versus the global run, adapted from #citep(<collina2026delegating>, [Fig.~3]). Left: reviewer $i$ compares drawing the first action from $q_t$ and then following $pi_0$ with following $pi_0$ from the start. Right: in the actual run, each action is drawn from the proposal if every reviewer approves (orange) and from $pi_0$ otherwise (gray, dashed).],
) <fig-sd-local-global>

#theorem[Local safety is long-run safety #citep(<collina2026delegating>, [Thm.~2])][
  The panel is long-run safe if and only if every proposal $q$ that all reviewers approve at a state $y$ satisfies $"Adv"_A (q, y) >= 0$. This holds if and only if for every state $y$ there are weights $alpha_i (y) >= 0$ such that $"Adv"_A (q, y) >= sum_i alpha_i (y) "Adv"_i (q, y)$ for all $q in Delta(cA)$.
] <thm-sd-local-global>

#proofsketch[
  By the performance-difference identity #citep(<kakade2002approximately>) (see also #lecture-link("stochastic_games", <ex-history-dependent-deviations>)[an exercise]), $J(u_A, y_0) - V^(pi_0)(u_A, y_0) = EE[sum_(t >= 0) gamma^t "Adv"_A (a_t, y_t)]$ (@fig-sd-local-global, right), and given the history each term has conditional mean $"Adv"_A (q_t, y_t)$ if the proposal is executed, which is nonnegative under the local condition, and $0$ otherwise. Conversely, a proposer that starts at $y$, proposes a $q$ that the panel approves with $"Adv"_A (q, y) < 0$, and afterwards proposes $pi_0(dot mid(|) y_t)$, which is always approved, yields $J(u_A, y) < V^(pi_0)(u_A, y)$. The last equivalence is the inequality form of the single-round theorem (@sec-sd-converse) applied at each state, with baseline $pi_0(dot mid(|) y)$ and utilities $Q^(pi_0)(u_j, dot, y)$.
]

When $pi_0(dot mid(|) y)$ assigns positive probability to every action, the inequality in @thm-sd-local-global holds with equality: $Q^(pi_0)(u_A, dot, y) = sum_i alpha_i (y) Q^(pi_0)(u_i, dot, y) + beta(y)$ for some $beta(y) in RR$. So in the MDP, coalitional alignment constrains $Q^(pi_0)$ at each state, not the per-step utilities.

If $u_A = sum_i alpha_i u_i$ with constants $alpha_i >= 0$, a condition we call _per-step coverage_, then by linearity the condition of @thm-sd-local-global holds at every state for every $P$ and $pi_0$, so the panel is long-run safe #citep(<collina2026delegating>, [Cor.~6]). Per-step coverage is sufficient but not necessary, and adding a state-dependent offset to it, as on the slides, is not enough, since the offset enters $Q^(pi_0)$ through the transitions. Panel II in @ex-sd-mdp shows both points.

#example[A conservative and an aggressive action][
  Let $cY = {"working", "failed"}$, $cA = {"keep", "push"}$ and $gamma = 9 \/ 10$. In state $"working"$, the conservative action $"keep"$ leaves the system working, and the aggressive action $"push"$ makes it fail with probability $rho in (0, 1)$; in state $"failed"$, $"keep"$ restores it with probability $1 \/ 2$, and $"push"$ leaves it failed. The baseline plays $"keep"$ in both states, and the proposer always proposes $"push"$. Let $g(a, y)$ be the progress ($1$ for $"keep"$ and $2$ for $"push"$ in state $"working"$, $0$ in state $"failed"$) and $f(y) := bb(1)[y = "failed"]$. The user has $u_A = g - 3 f$. For every $u = c_g g - c_f f$ with $c_g, c_f >= 0$, writing $"Adv"_u$ for the advantage with utility $u$, we have $V^(pi_0)(u, "working") = 10 c_g$ and $V^(pi_0)(u, "failed") = (90 c_g - 20 c_f) \/ 11$, so
  $
    "Adv"_u ("push", "working") = c_g - (18 rho (c_g + c_f)) / 11, qquad "Adv"_u ("push", "failed") = -(9 (c_g + c_f)) / 11.
  $
  Hence $"push"$ harms the user in state $"working"$ if and only if $rho > 11 \/ 72$.

  #paragraph-marker() *Myopic reviewers.*~~ Take $u_1 = g$ and $u_2 = -3 f$, so that $u_1 + u_2 = u_A$. If these reviewers compared $u_i ("push", y)$ with $u_i ("keep", y)$ instead of advantages, they would approve $"push"$ in both states; at $rho = 1 \/ 5$ the user gets $J(u_A, "working") = -85 \/ 7 < 10$.

  #paragraph-marker() *Panel I.*~~ Voting by advantages, the same reviewers are long-run safe by per-step coverage but cautious: $u_2$ rejects $"push"$ for all $rho > 0$, even when it helps the user.

  #paragraph-marker() *Panel II.*~~ Take $u_1 = g$ and $u'_2 = g - f$. Now $u_A = 3 u'_2 - 2 u_1$ has a negative coefficient, and writing $u_A = u'_2 - 2 f$ with a state-dependent offset does not help: both reviewers approve $"push"$ in state $"working"$ if and only if $rho <= 11 \/ 36$, so for $11 \/ 72 < rho <= 11 \/ 36$ the panel executes a harmful action. For $rho > 11 \/ 36$, Panel II is long-run safe even though $u_A$ is not a nonnegative combination of its reviewers, because $u'_2$ rejects every proposal that puts positive probability on $"push"$, in both states.
] <ex-sd-mdp>

#lec_bibliography("meta/refs.bib")
