#import "meta/gabri_notes.typ": *
#import "meta/note-status.typ": note-status
#show: gabri_notes.with(
  lec_num: 14,
  date: [Tue, Nov 10, 2026],
  title: "Alignment (part II)",
  instructor: [Natalie Collina],
)





#let vd = $bold(d)$
#let cD = $cal(D)$
#let cW = $cal(W)$

#note-status[Draft of Section 3a and 3b, work in progress.]

= What is safe delegation conceptually? <sec-sd-concept>

Users of AI agents increasingly want them to act on their behalf to do long tasks like writing code and sending messages, but if they do this without asking user about the important actions, there's a risk that some of those actions will be misaligned with the user's interests. However, having a human manually approve actions before they run them is slow, and the human may not be able to judge what the agent is proposing. Having another AI model approve them is fast, but that approver model may also be misaligned as well. #citet(<collina2026delegating>) proposes a method that avoids requiring any one model to be aligned. They delegate the decision makring to a whole _panel_ of reviewers instead, and this can be safe even if each reviewer is misaligned.

The human _principal_ first chooses a safe (possibly simple) _baseline policy_, for example, refusing every tool call. Then, an agent called the _proposer_ will suggest an alternative to the baseline action. This agent might be arbitrarily misaligned. Then, in our panel, each _reviewer_ agent  judges the proposal against the baseline according to its own utility function, and casts one vote to approve/disapprove the action. A fixed rule about the votes, like a threshold rule or unanimity, combines the agents' votes into a final decision on whether to execute the alternative action.


= The single-round setting <sec-sd-single-round>

Before the full problem, let's see how it works on a single-round decision. The proposer gives an action distribution, the reviewers vote according to their utility functions.

== The decision problem

#definition[One-decision authorization problem][
  Let $Omega$ be a finite set of outcomes, and let the principal $P$ and reviewers $i in N := {1, ..., n}$ have utility functions $u_j : Omega -> RR$.

Each agent evaluates a lottery $mu in Delta(Omega)$ with its expected utility, $U_j (mu) = sum_(omega in Omega) mu(omega) u_j(omega)$.

There is a finite set of actions $A$ containing a baseline $a_0$, and each action $a in A$ induces an outcome lottery $mu_a in Delta (Omega)$. We write $mu_0 := mu_(a_0)$ for the baseline lottery. Finally, a _proposal_ $q in Delta (A)$ induces the lottery $mu (q) := sum_a q(a) mu_a$, and participant $j$'s _gain_ over the baseline is
  $
    g_j (q) := U_j (mu(q)) - U_j (mu_0).
  $
] <def-sd-one-decision>

To walk through all the dense notation in the definition, an outcome $omega in Omega$ is a possible state of the world after the decision, and $u_j$ is a mapping of outcomes to values of how much the agent would like it. 

Actions are uncertain in their effects, so each action $a$ comes with a lottery $mu_a in Delta (Omega)$, which represents how likely each outcome is if action $a$ is taken. The sum $U_j (mu_a) = sum_omega mu_a (omega) u_j (omega)$ weights each outcome's score by its probability, so it is participant $j$'s expected score from action $a$. A proposal $q$ is a randomized action, in which the proposer takes action $a$ with probability $q(a)$, so the resulting outcome distribution $mu (q)$ is the mixture of the $mu_a$. 
 
Finally, the gain $g_j (q)$ measures how much better (or, if negative, worse) participant $j$ expects under the alternative proposal compared to the baseline. 

We want to compare proposals against the baseline, so we also define the _deviation_ $d (q) := mu (q) - mu_0$. If we view $u_j$ and the lotteries as vectors in $RR^Omega$, then $U_j (mu) = ip(u_j, mu)$, so the gain is $g_j (q) = ip(u_j, d (q))$. We can also write $cC$ to represent the set of all nonnegative multiples of feasible deviations, $cC := {t dot d (q) : t >= 0, q in Delta (A)}$.

== Authorization rules

We assume reviewers vote sincerely. This means reviewer $i$ approves deviation $vd$ exactly when $ip(vu_i, vd) >= 0$, which is when it likes the proposal at least as much as the baseline. Let $S (vd) := {i in N : ip(vu_i, vd) >= 0}$ for the set of approving reviewers.

#definition[Authorization rule and soundness][
 An _authorization rule_ is a family $cW subset.eq 2^N$ of winning sets with $N in cW$. A proposal with deviation $vd$ is executed if $S (vd) in cW$, and otherwise the baseline is executed. The rule is _sound_ if every executed $vd in cC$ satisfies $ip(vu_P, vd) >= 0$.
] <def-sd-rule>
We also want to exclude the rule that rejects everything, since it's not useful.

The _$k$-tolerant threshold rules_ execute a proposal when at most $k$ reviewers disapprove. For example, the $k=0$ case is unanimity. Another example is $(n,k) = (3,1)$ means the "two out of three must agree" rule. Intuitively, a larger $k$ lets more proposals through, which makes soundness harder to guarantee.

== Coalitional coverage

Coalitional alignment only needs to hold on feasible deviations, so we let the principal's utility differ from a combination of reviewer utilities by a vector in the dual cone $cC^* := {z : ip(z, d) >= 0 "for all" d in cC}$. A vector in $cC^*$ weakly prefers every feasible proposal to the baseline.

#definition[Coverage and coalitional alignment][
  A coalition $S subset.eq N$ _covers_ the principal if
  $
    u_P = sum_(i in S) lambda_i u_i + z quad "for some" lambda_i >= 0 "and" z in cC^*.
  $
  The panel is _coalitionally aligned_ if $N$ covers the principal, and _$k$-robustly coalitionally aligned_ if every $S subset.eq N$ with $abs(S) = n - k$ covers the principal.
] <def-sd-coverage>

#example[Two complementary reviewers][
  Suppose the feasible deviations fill a plane, so that $cC^* = {0}$ in plane coordinates, and let $u_1 = e_1$, $u_2 = e_2$ and $u_P = e_1 + e_2$. Reviewer $1$ approves $d = (1, -2)$ even though it hurts the principal, so reviewer $1$ is not aligned. By symmetry, neither is reviewer $2$. The panel is still coalitionally aligned, with $u_P = u_1 + u_2$. It is not $1$-robustly aligned, since neither reviewer covers the principal alone.
] <ex-sd-complementary>


#note-status[Draft of Section 3c (L14, coalitional alignment implies safety) - work in progress.]

= Coalitional alignment implies safety <sec-sd-coalitional>

We work in the single-round setting, assuming sincere voting, soundness, and coverage. Corollary~1 of #citet(<collina2026delegating>), a special case of their Theorem~1 for monotone rules, shows that coalitional alignment is necessary and sufficient for the soundness of the unanimity rule.

#theorem[
  The unanimity rule is sound if and only if the panel is coalitionally aligned with the principal.
] <thm-sd-unanimity>

#proof[of sufficiency][
  If every reviewer approves $d in cC$, then $ip(u_i, d) >= 0$ for all $i$, so
  $
    ip(u_P, d) = sum_i lambda_i ip(u_i, d) + ip(z, d) >= 0,
  $
  because $lambda_i >= 0$, $ip(u_i, d) >= 0$, and $z in cC^*$.
]

We can think of each individual approval as a "promise" that $ip(u_i, d) >= 0$. If all members of the panel approve, then each term $ip(u_i, d)$ is non-negative, and thus the principal's utility gain over the baseline is non-negative, which guarantees soundness.

#proof[of necessity][
  Any polyhedral cone $cC$ can be written as the solution set of finitely many weak linear inequalities. In other words, there exist vectors $a_h$ for $h in {1, ..., ell}$ such that
  $
    cC = {d : ip(a_h, d) >= 0 "for all" h}.
  $
  Minimize $ip(u_P, d)$ subject to $ip(a_h, d) >= 0$ for all $h$ and $ip(u_i, d) >= 0$ for all $i$. If unanimity is sound, then $ip(u_P, d) >= 0$ for all $d$ satisfying these constraints, so the optimum is achieved at $d = 0$. By LP strong duality, there are $alpha, lambda >= 0$ such that $u_P = sum_h alpha_h a_h + sum_i lambda_i u_i$. Each $a_h in cC^*$, so $z := sum_h alpha_h a_h in cC^*$ and $lambda$ certifies coalitional alignment.
]

Thus, LP duality shows that a sound unanimity rule implies that the panel is coalitionally aligned with the principal, and supplies the certificate $lambda$. Equivalently, if no certificate $u_P = sum_i lambda_i u_i + z$ exists, then some feasible $d$ in the LP gives $ip(u_P, d) < 0$, and therefore soundness fails for the unanimity rule.

#example[Coalitional safety for shipping apps][
  Imagine you are in charge of updates for an AI security app with lots of users. You tell your AI agent Claude to propose a plan for your coding agents to implement and execute. The plan could be cautious or aggressive, and it could even be dangerous if Claude is misaligned with you.

  We model three possible outcomes of any plan. The update ships successfully, the release gets delayed, or the app accidentally leaks all of the users' information. For the sake of example, suppose your utility vector is $u_P = (1, 0, -4)$. Shipping successfully gives you utility $+1$, a delay gives you $0$, and a massive leak gives you $-4$.
] <ex-sd-shipping>

#figure(
  image(
    "figures/alignment2_safe_delegation_additional/panel_triangle.svg",
    width: 85%,
    alt: "Two triangles whose corners are shipped, delayed and leak. In each, the baseline mu_0 is a dot and each utility is an arrow from it; the region approved by every reviewer is shaded blue and the region worse for the principal light red. Left, Shippy and Locky: the approved region stays out of the red side. Right, Shippy and Turbo: the approved region overlaps the red side, and an arrow from mu_0 to an approved proposal mu_1 in the overlap is labeled You lose -0.15.",
  ),
  caption: [Each point in the triangle represents a probability triple over the three outcomes. Each utility ($u_P$, $u_"Shippy"$, $u_"Locky"$, $u_"Turbo"$) is represented by an arrow. In (a), the principal's arrow is a non-negative combination of the reviewers' arrows, so coalitional alignment is achieved. In (b), it is not and $mu_1$ is approved by all reviewers despite worsening your utility. Thus, soundness fails.],
) <fig-sd-triangle>

#block(width: 100%, fill: luma(95%), stroke: .15mm + luma(80%), inset: 3mm, radius: .65mm, breakable: true, align(left)[
  #context {
    let n = counter(figure.where(kind: "lecture-environment")).at(<ex-sd-shipping>).first()
    strong[Example #lecture-number-label(lecnum.get()).#n]
    [ (continued)]
    strong[.]
  }
  #h(0.2em)To ensure Claude acts in your best interests (soundness), we will employ a panel of reviewers. The first reviewer is $u_"Shippy" = (1, 0, -1)$, who shares your love for shipping the app, but does not care as much about a data leak. The second reviewer is $u_"Locky" = (0, 0, -3)$, who does not care whether the app ships, but greatly fears leaking the users' data. The third reviewer is $u_"Turbo" = (2, 0, -3)$, who likes shipping a little more and fears leaking a little less than you do. Each reviewer is individually misaligned with you. However, with the right combination, they can achieve coalitional alignment and thus guarantee soundness.

  Suppose the baseline plan results in $mu_0 = (0.25, 0.65, 0.10)$. First, consider the panel ${"Shippy", "Locky"}$. Since $u_P = u_"Shippy" + u_"Locky"$, this panel is coalitionally aligned (certified by $lambda = (1, 1)$ and $z = 0$), so unanimity is sound. On the other hand, the panel ${"Shippy", "Turbo"}$ is not coalitionally aligned. If Claude proposes $mu_1 = (0.50, 0.30, 0.20)$, Shippy gains $+0.15$ and Turbo gains $+0.20$. However, your expected utility falls by $-0.15$. Intuitively, both Shippy and Turbo neglect leaks in favor of shipping, so any combination of the two would not care about leaks as much as you do.
])


#note-status[Draft of Section 3d (L14, additional results on safe delegation) - work in progress.]
// Section 3d (L14): additional results on safe delegated authorization.
// This file compiles on its own. When it is merged into the Section 3 PR:
//  - drop the first sentence of the first subsection, which restates the approval rule of Section 3b,
//  - demote the headings by one level if Section 3 is a top-level "=" heading,
//  - replace the hard-coded "Section 3c" and the TODO(merge) notes with labels,
//  - check that the sd- labels do not collide with labels chosen in Sections 3a-3c.
// Notation follows the slides: user utility u_A, reviewer utilities u_1, ..., u_n,
// baseline q^b (one round) or pi_0 (many rounds), proposal q^p.
// 
// 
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
