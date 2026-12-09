#import "meta/gabri_notes.typ": *
#import "meta/note-status.typ": note-status
#show: gabri_notes.with(
  lec_num: 14,
  date: [Tue, Nov 10, 2026],
  title: "Alignment (part II)",
  instructor: [Natalie Collina],
)

#note-status[Draft section for L14 (Section 2: Alignment via Market) - work in progress.]

= Alignment via the market <sec-al2-market>

We continue the study of alignment in the model of #lecture-link("calibrated_agreement"), in which a user, Alice, takes an action after conversing with one of $k$ AI providers, the Bobs, each of whom maximizes his own utility. In this section we see that Alice can do essentially as well as with an aligned provider even when no Bob is aligned with her, as long as the Bobs' utilities jointly satisfy a condition called _coalitional alignment_ #citep(<collina2026emergent>).

== The doctor and the prescription <sec-al2-doctor>

A doctor, Alice, has to prescribe one of two drugs to a patient, and can consult an AI model whose provider knows which drug works better. The provider, however, is funded by the manufacturer of one of the two drugs, and it prefers that this drug be prescribed.

#example[Doctor and prescription][
  Alice prescribes $a in {upsans(J), upsans(P)}$, where $upsans(J)$ and $upsans(P)$ are the drugs made by J&J and Pfizer. The state $y in {upsans(J), upsans(P)}$ is the drug that works better for the patient, and $y = upsans(P)$ with probability $p < 1\/2$. Alice gets utility $1$ if she prescribes the better drug and $0$ otherwise, that is, $u_A (a, y) = bb(1)[a = y]$. She knows only the prior $p$, while every provider also observes $y$.

  Provider $1$ is funded by the manufacturer of $upsans(J)$, and provider $2$ by the manufacturer of $upsans(P)$. Each of them values the patient's outcome as Alice does, and in addition receives a bonus $b > 1$ whenever its own drug is prescribed:
  $
    U_1 (a, y) = bb(1)[a = y] + b dot bb(1)[a = upsans(J)], quad U_2 (a, y) = bb(1)[a = y] + b dot bb(1)[a = upsans(P)].
  $
  Since $b > 1$, provider $1$ prefers $a = upsans(J)$ in both states, and provider $2$ prefers $a = upsans(P)$ in both states.

  Suppose first that only provider $1$ is available. If it reveals nothing about $y$, Alice acts on the prior and prescribes $upsans(J)$ to every patient. This is the best outcome for provider $1$ in both states, so it has no reason to reveal anything. Alice's expected utility is $1 - p$, although a provider that told her $y$ would give her utility $1$.

  Suppose now that both providers are available, and that Alice uses whichever of the two gives her the higher expected utility. If neither of them reveals anything, provider $2$ can deviate and reveal $y$. Alice then switches to provider $2$ and always prescribes the better drug, and the expected utility of provider $2$ rises from $1 - p$ to $1 + b p$. So the profile in which nobody reveals anything is not a Nash equilibrium.
] <ex-al2-doctor>

= Formal setting <sec-market-formal-setting>

We model a user, Alice, making a decision with the help of $k$ AI providers, Bob 1 through Bob $k$. The following setup is based on #citet(<collina2026emergent>).

== Players and information

Let $cal(A)$ and $cal(Y)$ denote the action space and the state space, respectively. The utility functions are
$
  u_A: cal(A) times cal(Y) -> [0, 1], quad
  U_i: cal(A) times cal(Y) -> [0, 1], quad i in [k].
$
Only Alice takes the final action $a$. All players evaluate the same outcome $(a, y)$ according to their own utility functions.

The prior $P(x_A, x_B, y)$ is common knowledge. Alice observes $x_A$, and all Bobs observe the same private features $x_B$. Neither signal necessarily determines the state $y$.

== Conversation and decision rules

A Bob's conversation rule $C_B$ specifies a distribution over replies given $x_B$ and the conversation history. Alice's rule $C_A$ governs her messages, and her decision rule $D_A$ maps her features and the final transcript to a distribution over actions. Communication is limited to $R$ rounds and messages from a space $M$.

For a fixed $C_B$, Alice optimizes her own rules:
$
  (C_A^*, D_A^*) in arg max_(C_A, D_A) bb(E)[u_A (a, y)].
$
Write $I^*(C_B)$ for the resulting distribution of $(a, y)$, with fixed tie-breaking, and define
$
  U_A (C_B) := bb(E)_((a, y) tilde.op I^*(C_B))[u_A (a, y)].
$

== The Best-AI Selection Game <sec-market-selection-game>

Consider the following single-provider selection mechanism #citep(<collina2026emergent>, [Section 5.1]):

+ The Bobs simultaneously commit to $arrow(C)_B = (C_(B,1), ..., C_(B,k))$.
+ Before the instance is drawn, Alice observes the committed conversation rules and selects a provider $j$ using
  $
    j in arg max_(i in [k]) U_A (C_(B,i)),
  $
  choosing the lowest index in case of ties.
+ An instance is drawn from $P$. Alice converses only with Bob $j$ and acts using her best-response rules.

Each Bob's payoff is $bb(E)_(I^*(C_(B,j)))[U_i (a, y)]$, including those not selected. A Nash equilibrium is a profile in which no Bob can improve this payoff by changing his own conversation rule, accounting for the possibility that Alice switches providers.

= Coalitional alignment <sec-al2-coalitional>

#paragraph-marker() *Traditional alignment.*~~
Bob $i$ is _aligned_ with Alice if $U_i (a, y) = u_A (a, y)$ for every action $a$ and state $y$. Neither provider in @ex-al2-doctor is aligned. Coalitional alignment does not need this exact matching.

#definition[Coalitional alignment][
  The Bobs are _coalitionally aligned_ with Alice with error $eps >= 0$ if there exist weights $w_1, ..., w_k >= 0$ with $sum_i w_i = 1$ and an offset $c in RR$ such that
  #math.equation(
    block: true,
    numbering: "(1)",
    $abs(sum_(i=1)^k w_i U_i (a, y) + c - u_A (a, y)) <= eps quad "for all" a in cal(A), y in cal(Y).$.body,
  ) <eq-market-coalitional>
  In other words, Alice's utility is within $eps$ of a weighted average of the Bobs' utilities plus a constant. The Bobs are _exactly_ coalitionally aligned with Alice if the condition holds with $eps = 0$.
] <def-al2-coalitional>

As such, coalitional alignment is a property of the Bobs' utilities as a group rather than of an individual Bob, which allows all of them to be far from aligned. In particular, if some Bob is aligned, then (@eq-market-coalitional) holds with $eps = 0$ by putting all the weight on him.

#example[Doctor and prescription, continued][
  Returning to the scenario of @ex-al2-doctor, note that exactly one of the two providers collects its bonus, whatever Alice prescribes. As such, we have
  $
    1/2 U_1 (a, y) + 1/2 U_2 (a, y) = u_A (a, y) + b/2 quad "for all" a "and" y,
  $
  whence the two providers are exactly coalitionally aligned with Alice, with $w_1 = w_2 = 1\/2$ and $c = -b\/2$. However, neither provider is coalitionally aligned with Alice on its own. Indeed, with provider $1$ alone the weight must be one, and
  $
    U_1 (a, y) - u_A (a, y) = b dot bb(1)[a = upsans(J)]
  $
  takes the values $0$ and $b$, so (@eq-market-coalitional) fails for every $eps < b\/2$. Finally, note that the same calculation applies when the bonus depends on the state, i.e., $b = b(y)$, in which case the offset $-b(y)\/2$ depends on the state as well (cf. @rem-market-beta).
] <ex-al2-doctor-ca>

Suppose the Bobs are exactly coalitionally aligned with Alice, and let $I$ and $I'$ be two distributions over $cal(A) times cal(Y)$. Taking expectations in (@eq-market-coalitional) with respect to each of $I'$ and $I$ and subtracting, we obtain
$
  bb(E)_(I') [u_A (a, y)] - bb(E)_I [u_A (a, y)] = sum_(i=1)^k w_i (bb(E)_(I') [U_i (a, y)] - bb(E)_I [U_i (a, y)]),
$
since the offset cancels. In particular, if Alice's expected utility is strictly larger under $I'$ than under $I$, then so is that of at least one Bob with $w_i > 0$. In other words, whenever Alice gains from a change in the outcome, some Bob gains from it as well.

= Coalitional alignment yields good outcomes in equilibrium <sec-market-results>

In the market we have described (@sec-market-selection-game), none of the AI providers is trying to help Alice. The J&J model would like her to prescribe J&J, the Pfizer model would like her to prescribe Pfizer, and in general each Bob $i$ cares only about his own utility $U_i$. It is therefore not obvious that Alice should end up making good decisions. The goal of this section is to show that, as long as the Bobs are _coalitionally_ aligned with Alice, the competition between them does the work that alignment of a single model would otherwise have to do: in every Nash equilibrium of the game played by the providers, Alice is (approximately) as well off as if she were talking to a model built to serve her. These results are due to #citet(<collina2026emergent>).

Throughout, we use the notation of @sec-market-formal-setting and the coalitional alignment condition (@eq-market-coalitional) of @def-al2-coalitional.

== The benchmark: a perfectly aligned model <sec-market-benchmark>

Before asking how well Alice does against misaligned providers, we need a yardstick. The traditional notion of alignment asks for a single model whose utility coincides with Alice's, $U_B (a, y) = u_A (a, y)$ for every action and state. Such a model has no reason to hide information or to steer Alice, so it would choose whichever conversation rule leaves Alice best off once she uses it optimally.

#definition[Utility with a perfectly aligned model][
  The _aligned benchmark_ is the largest expected utility Alice can obtain by talking to a single Bob who shares her utility function:
  $
    U_A (C_B^*) := max_(C_B) bb(E)_((a, y) tilde.op I^*(C_B)) [u_A (a, y)],
  $
  where $I^*(C_B)$ is the distribution over actions and states induced when Alice best responds to the conversation rule $C_B$, and $C_B^*$ is a maximizer.
] <def-market-aligned-benchmark>

The benchmark can never exceed Alice's first-best utility $"OPT"$, the utility of knowing both $x_A$ and $x_B$ and acting optimally: no conversation can teach Alice more than everything the model knows. The two coincide whenever the message space is rich enough for an aligned Bob to simply tell Alice $x_B$. The lecture slides work in this case and write $"OPT"$ for the benchmark; in these notes we keep the more general $U_A (C_B^*)$, which also covers settings where communication is limited.

== The main theorem <sec-market-main-theorem>

We work in the game from the lecture, the _Best-AI Selection game_ of @sec-market-selection-game: Alice evaluates every deployed model and subscribes to the one that gives her the highest expected utility.

#theorem[Competition among coalitionally aligned models][
  Suppose the Bobs satisfy coalitional alignment with error $eps$ as in (@eq-market-coalitional). Then in every Nash equilibrium of the Best-AI Selection game, Alice's expected utility is at least
  $
    U_A (C_B^*) - 2 eps.
  $
  In particular, under exact coalitional alignment ($eps = 0$), Alice does exactly as well as with a perfectly aligned model. #citep(<collina2026emergent>, [Theorem 6])
] <thm-market-main>

#paragraph-marker() *Intuition.*~~
The key observation is that every provider always has the same outside option: he could stop pursuing his own agenda and deploy $C_B^*$, the model an aligned provider would build. If he does, he becomes Alice's favourite and she switches to him. In equilibrium nobody takes this option, which means each provider weakly prefers the current state of affairs to "Alice gets the best possible advice." One such preference, on its own, says nothing about Alice. But coalitional alignment says that Alice's utility is, up to $eps$, a weighted average of the providers' utilities. Averaging the providers' preferences with those weights therefore produces a statement about Alice herself: she weakly prefers the equilibrium to the aligned benchmark.

In the prescription example, suppose that whenever Pfizer's drug is better for the patient, the J&J model hides this. Alice would then sometimes prescribe J&J when she should not. That outcome is good for J&J but bad for Pfizer, and Pfizer could fix it by deploying an honest model, which Alice would immediately adopt. In equilibrium Pfizer must not want to do so, and the theorem shows that this can only happen when Alice is already close to her benchmark. Neither company is on Alice's side; it is enough that whatever hurts Alice hurts at least one of them.

#remark[State-dependent offsets][
  The offset $c$ in (@eq-market-coalitional) may be replaced by any function $beta(y)$ of the state, as in the lecture. The reason is that the providers' strategies change only Alice's _action_: the state $y$ is always drawn from the prior, so $bb(E)[beta(y)]$ is the same under every induced distribution and cancels in the proof below. Adding $beta(y)$ to a utility never changes which action is better in a given state, so it does not change anyone's preferences.
] <rem-market-beta>

== Proof <sec-market-proof>

#proof[
  Fix a Nash equilibrium $arrow(C)_B$, let $j^*$ be the Bob that Alice selects, and let $I_"NE" = I^*(C_(B, j^*))$ be the induced distribution, so that Alice's equilibrium utility is $bb(E)_(I_"NE") [u_A]$. Suppose for contradiction that
  #set math.equation(numbering: "(1)")
  $
    bb(E)_(I_"NE") [u_A (a, y)] < U_A (C_B^*) - 2 eps.
  $ <eq-market-contra>
  #set math.equation(numbering: none)

  *Step 1: every Bob has the same profitable-for-Alice deviation.* Pick any Bob $i$ and let him deviate to $C_B^*$, keeping everyone else fixed. Every other Bob offers Alice at most $bb(E)_(I_"NE") [u_A]$, since that is the best value available in equilibrium, and by (@eq-market-contra) this is strictly less than $U_A (C_B^*)$. So Alice strictly prefers the deviator and switches to him, and the induced distribution becomes $I_"dev" := I^*(C_B^*)$. Note that this distribution does not depend on which Bob deviated: Alice's behaviour is determined by the conversation rule she uses, not by who deployed it. (The strict inequality also settles ties: no other Bob can match the deviator.)

  *Step 2: the Nash conditions.* Since $arrow(C)_B$ is an equilibrium, no Bob gains from this deviation:
  $
    bb(E)_(I_"NE") [U_i (a, y)] >= bb(E)_(I_"dev") [U_i (a, y)] quad "for all" i in [k].
  $

  *Step 3: aggregate with the coalition weights.* Multiplying the $i$-th inequality by $w_i >= 0$ and summing preserves the direction of the inequalities; this is exactly where the non-negativity of the weights is needed. By linearity of expectation,
  $
    bb(E)_(I_"NE") [sum_i w_i U_i (a, y)] >= bb(E)_(I_"dev") [sum_i w_i U_i (a, y)].
  $

  *Step 4: translate into Alice's utility.* By (@eq-market-coalitional), $sum_i w_i U_i$ differs from $u_A - c$ by at most $eps$ at every outcome, hence also in expectation. Bounding the left side from above and the right side from below,
  $
    bb(E)_(I_"NE") [u_A] - c + eps >= bb(E)_(I_"NE") [sum_i w_i U_i] >= bb(E)_(I_"dev") [sum_i w_i U_i] >= bb(E)_(I_"dev") [u_A] - c - eps = U_A (C_B^*) - c - eps.
  $
  The offset $c$ cancels, leaving $bb(E)_(I_"NE") [u_A] >= U_A (C_B^*) - 2 eps$, which contradicts (@eq-market-contra).
]

The two factors of $eps$ come from using the alignment condition twice, once under the equilibrium distribution and once under the deviation distribution. The proof also only uses alignment on the outcomes that actually arise under these two distributions, so the condition could be weakened accordingly #citep(<collina2026emergent>, [Remark 5]).

== A converse to coalitional alignment

@thm-market-main shows that competition can benefit Alice even when none of the Bobs is individually aligned with her. But how much of this guarantee comes from competition itself, and how much comes from coalitional alignment?

#theorem[Converse][
  If the Bobs are not coalitionally aligned with Alice, there exists a decision problem for which a Nash equilibrium of the market is suboptimal for Alice.
] <thm-market-converse>

To understand why, we recall the key step in the previous argument: under exact coalitional alignment, if Alice could obtain a higher expected utility, at least one Bob would also benefit from that change. This Bob would then have an incentive to deviate from his current conversation rule. Now suppose Alice wants to guess the outcome of a fair coin toss, while all the Bobs know the outcome and want her to guess incorrectly. If none of the Bobs reveals any information, Alice has only a 50% chance of guessing correctly. No Bob can benefit from unilaterally changing this situation, so it is a Nash equilibrium, even though Alice could achieve 100% accuracy with one single aligned Bob.

The converse does not say that a market without coalitional alignment always performs poorly. Rather, it shows that competition alone is not enough to guarantee an optimal outcome for Alice.

#lec_bibliography("meta/refs.bib")
