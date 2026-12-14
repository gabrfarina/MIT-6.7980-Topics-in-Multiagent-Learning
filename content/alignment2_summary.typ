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
      [Benchmark], [The user's utility with a perfectly aligned provider, $U_A(C^*)$], [$V^(pi_0)$, the user's utility under a safe baseline policy $pi_0$],
      [Guarantee], [Under exact coalitional alignment, every Nash equilibrium attains $U_A(C^*)$], [Under sincere review and coalitional coverage, unanimity is no worse than the baseline in expectation],
      [Condition], [Coalitional alignment of the providers], [Coalitional alignment of the review panel],
      table.hline(stroke: 0.8pt),
    )
  },
  caption: [The two settings of this lecture.],
) <tab-a2-summary>

In the market, every provider fixes a conversation rule $C_i$ before deployment which the user gets to see. The user, using knowledge of these rules, can then update with Bayes' rule and picks the action with the highest expected utility. Let $I^*(C)$ be the joint distribution over (action, state) when she uses rule $C$. The user then goes with the provider whose rule gives her the largest $EE_(I^*(C_i)) [u_A (a, y)]$.

The two proofs use the same trick. From each misaligned party we only get one inequality, and it is about that party's own utility. For a provider in the market, this comes from the Nash condition. Suppose, for contradiction, that the user gets less than the aligned benchmark from her selected rule $C_1$. Let $C^*$ be the rule a perfectly aligned provider would use. Switching to $C^*$ would then attract the user, so the Nash condition gives
$
  EE_(I^*(C_1)) [u_i (a, y)] >= EE_(I^*(C^*)) [u_i (a, y)],
$
since otherwise provider $i$ could just switch to $C^*$. For a sincere reviewer on the panel, the inequality comes from its vote. Approval means it likes the proposal at least as much as the baseline. In the simple case where utilities satisfy the exact relation below, both arguments combine these inequalities in the same way.
$
  u_A (a, y) = sum_(i=1)^k alpha_i u_i (a, y) + beta(y), quad alpha_1, ..., alpha_k >= 0.
$
Multiply the $i$-th inequality by $alpha_i$ and sum everything (note that the weights are nonnegative so no inequality signs flip). $beta(y)$ doesn't depend on the action and $y$ is drawn from the prior in both cases, leaving us with exactly the inequality we wanted for $u_A$.

For the panel, the general condition only needs to hold on feasible changes from the baseline. The user's utility can include an additional term that is nonnegative on all these changes, as in Section 3. LP duality makes this coverage condition necessary and sufficient for sound unanimity. In the market, the converse concerns the guarantee across decision problems. Without the alignment condition, competition alone does not ensure the aligned benchmark. These statements have different scopes #citep(<collina2026delegating>, [Corollary 1]).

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

The _AI control_ line of work studies how to use a capable but untrusted model while limiting the harm it could cause @greenblatt2024control. One approach uses a weaker trusted model to monitor or edit its outputs. This makes a different assumption from the review panels here, whose members need not individually share the user's interests. Greater capability alone does not imply better alignment.

Other work also explores running the proposer agent more than once before committing to an action. #citet(<bhatt2025ctrlz>) add _resampling_: when an action looks suspicious, the protocol draws new samples from the same model and runs the least suspicious one, and repeated suspicious samples count as evidence for an audit for misalignment.

Having more models does not by itself give the right mix of interests. In the market paper's experiments, fitted nonnegative combinations approximate the user's preferences better than simple averaging #citep(<collina2026emergent>, [Section 6]). This supports the possibility of coalitional alignment, but does not establish it for an arbitrary set of deployed models. A practical question is whether weights fitted on familiar tasks still represent the user's preferences on new tasks. #citet(<eaton2026anchoring>) study agreement between independently trained models' predictions. Agreement in predictions alone does not establish whether their interests are complementary.

A safe review rule can still reject useful proposals. Suppose the user's gain is the sum of two reviewers' gains. If one reviewer gains $2$ and the other loses $1$, the user gains $1$, but unanimity rejects the proposal. If their gains are instead $1$ and $-2$, the same votes accompany a loss for the user. Approval votes alone cannot distinguish these cases #citep(<collina2026delegating>, [Section 6]).

Numerical reports can help because they retain the size of each gain. If the user's gain is a known nonnegative weighted sum of the reviewers' gains, accurate reports let the rule accept exactly the proposals that do not hurt the user #citep(<collina2026delegating>, [Section 6.3]). In practice, the scores and weights must be reliable. How should they be estimated and checked when reviewers make mistakes or have reasons to misreport?

== Takeaway

In Part I, the agents in the agreement protocols are cooperative and report honest predictions. Here, they have different objectives. With the appropriate coalitional alignment condition, the system can still serve the user even when its members are individually misaligned.

The two settings offer different guarantees. Under exact coalitional alignment, market competition attains the expected utility of a perfectly aligned provider. That benchmark need not equal the utility of knowing all available information. With sincere reviewers and coalitional coverage, delegated authorization guarantees no loss relative to the baseline in expectation. The baseline may itself be far from optimal, and useful proposals may still be rejected. The common lesson is that alignment can depend on how agents' interests fit together and how the system uses them.

#lec_bibliography("meta/refs.bib")
