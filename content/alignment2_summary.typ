#import "meta/gabri_notes.typ": *
#import "meta/note-status.typ": note-status
#show: gabri_notes.with(
  lec_num: 14,
  date: [Tue, Nov 3, 2026],
  title: "Alignment (part II)",
  instructor: [Natalie Collina],
)

// L14, Section 4. After merging with Sections 2 and 3, replace the in-prose mentions
// of their results with @-references.

#note-status[Draft section for L14 (Section 4) - work in progress.]

= Summary and open directions <sec-a2-summary>

In this lecture, we shifted away from considering one model whose utility function matches the user's exactly, and instead examined when a _system_ of misaligned models still acts aligned. We looked at two systems, a market of competing AI providers and a panel of AI reviewers. In both, the answer came down to *coalitional alignment*.

== Two systems, one underlying condition

#figure(
  {
    set par(justify: false)
    set text(size: 0.9em)
    table(
      columns: (0.7fr, 1fr, 1fr),
      align: left + top,
      stroke: none,
      inset: (x: 5pt, y: 4pt),
      table.hline(stroke: 0.8pt),
      table.header([], [*Competition between providers*], [*Delegated authorization*]),
      table.hline(stroke: 0.5pt),
      [Who acts], [The user, after picking one model and conversing with it], [A proposer agent, on the user's behalf],
      [What the misaligned parties choose], [A conversation rule, fixed before deployment], [Whether to approve each proposed action],
      [Benchmark], [$"OPT"$, the user's utility with a perfectly aligned model], [$V^(pi_0)$, the user's utility under a safe baseline policy $pi_0$],
      [Guarantee], [In every Nash equilibrium the user gets at least $"OPT"$], [Unanimous approval never does worse than the baseline],
      [Condition], [Coalitional alignment of the providers], [Coalitional alignment of the review panel],
      table.hline(stroke: 0.8pt),
    )
  },
  caption: [The two settings of this lecture.],
) <tab-a2-summary>

In the market, every provider fixes a conversation rule $C_i$ before deployment which the user gets to see. The user, using knowledge of these rules, can then update with Bayes' rule and picks the action with the highest expected utility. Let $I^*(C)$ be the joint distribution over (action, state) when she uses rule $C$. The user then goes with the provider whose rule gives her the largest $EE_(I^*(C_i)) [u_A (a, y)]$. 

The two proofs use the same trick. From each misaligned party we only get one inequality, and it is about that party's own utility. For a provider in the market, this comes from the Nash condition. Say the user is on $C_1$, and let $C^*$ be the rule a perfectly aligned model would use. Then
$
  EE_(I^*(C_1)) [u_i (a, y)] >= EE_(I^*(C^*)) [u_i (a, y)],
$
since otherwise provider $i$ could just switch to $C^*$. For a reviewer on the panel, the inequality is simply its vote: it approved, so it likes the proposal at least as much as the baseline. Now bring in coalitional alignment,
$
  u_A (a, y) = sum_(i=1)^k alpha_i u_i (a, y) + beta(y), quad alpha_1, ..., alpha_k >= 0.
$
Multiply the $i$-th inequality by $alpha_i$ and sum everything (note that the weights are nonnegative so no inequality signs flip). $beta(y)$ doesn't depend on the action and $y$ is drawn from the prior in both cases, leaving us with exactly the inequality we wanted for $u_A$.

The converse holds as well. When $u_A$ can't be written in this form, LP duality (or a separating hyperplane) weakly improves the utility for all parties while failing to improve the user's. On the panel, this change is a harmful proposal that all reviewers approve. In the market setting, one can build a decision problem with an equilibrium where the user fails to achieve than $"OPT"$. Thus, coalitional alignment is also necessary.

#example[Opposite biases and shared biases][
  Let each provider's utility be the doctor's plus a bonus $b > 0$ when its own drug is prescribed:
  $
    u_J (a, y) = u_A (a, y) + b dot bb(1)[a = J], quad u_P (a, y) = u_A (a, y) + b dot bb(1)[a = P].
  $
  For large $b$ neither provider is aligned, since each wants its own drug prescribed in every state. Exactly one of the two indicators equals $1$, though, so $1/2 u_J + 1/2 u_P = u_A + b/2$ and the pair is coalitionally aligned with the doctor, with $alpha = (1/2, 1/2)$ and $beta equiv -b/2$. If instead both providers are paid for prescribing $J$, with bonuses $b_1, b_2 > 0$, every nonnegative combination equals $(alpha_1 + alpha_2) u_A + (alpha_1 b_1 + alpha_2 b_2) bb(1)[a = J]$, which keeps a bias toward $J$ unless both weights are zero.
] <ex-a2-diversity>

== Open directions

The guarantees assume coalitional alignment, and a real set of models may not satisfy it. It can also be hard to check: #citet(<collina2026delegating>) show that certifying the robust version of the condition for a review panel is coNP-complete in general, though it is tractable in fixed dimension. Both papers report some empirical support, using LLM personas and panels of existing reward models @collina2026emergent @collina2026delegating.

The market result also assumes that providers reach a Nash equilibrium of a complicated game, which may be hard to compute, and that the user forms exact Bayesian posteriors. #citet(<collina2026emergent>) partly relax the second assumption by letting the user choose actions by quantal response, a smoothed best response. For the panel, strategic reviewers and voting rules more permissive than unanimity are discussed in Section 3.

We also assume a single user with one utility function, while real users want different things. #citet(<collina2026personalization>) show that when providers can personalize their policies, competition still gives each user near-aligned outcomes, under a weaker market alignment condition.

Both settings need several models that are misaligned in different directions. However, in the setting of frontier AI systems, there is often only one extremely capable model whose copies share the same utility. The _AI control_ line of work from Redwood Research studies this case @greenblatt2024control. It assumes the capable model may be trying to subtly cause harm, and keeps it in check with a weaker trusted model as a monitor. Even if the weaker model is assumed to be fully benign, we may still wish to defer to the untrusted model on the basis of its superior ability to select actions that yield high utility (in a sense, alignment increases with capability). 

Other work also explores running the proposer agent more than once before committing to an action. #citet(<bhatt2025ctrlz>) add _resampling_: when an action looks suspicious, the protocol draws new samples from the same model and runs the least suspicious one, and repeated suspicious samples count as evidence for an audit for misalignment.

Even with several models, coalitional alignment needs their misalignments to point in different directions, and models trained in similar ways tend to agree. #citet(<eaton2026anchoring>) show that agreement in prediction space can emerge even between independently trained models. We do not yet know how to train or select models whose interests jointly cover the user's, or what incentives would lead providers to do so.

== Takeaway

In Part I, the agents in the agreement protocols are cooperative and report honest predictions. In this lecture, they are strategic and want different things from the user. Even so, if their interests jointly cover the user's, competition among them (in the market) or review by them (on the panel) gives the user what a perfectly aligned model would, even though each model on its own may be far from aligned. Coalitional alignment does not hold automatically and may be hard to verify, but it may be an easier target than aligning a single model. From this perspective, we may view alignment as a property of systems rather than of individual models.

#lec_bibliography("meta/refs.bib")
