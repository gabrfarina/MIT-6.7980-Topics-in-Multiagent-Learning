#import "meta/gabri_notes.typ": *
#import "meta/note-status.typ": note-status
#show: gabri_notes.with(
  lec_num: 13,
  date: [Thu, Oct 29, 2026],
  title: "Alignment (part I)",
  instructor: [Natalie Collina],
)

// Tasks 2 and 3. Introduce Bayesian agreement and motivate calibration.
== Bayesian Agreement

Suppose Alice and Bob want to estimate the same quantity $f(omega) in [0,1]$, where $omega$ is the unknown state of the world. They share a prior $P$ over states, and each sees a private signal, $S_A$ for Alice and $S_B$ for Bob. Let $H_t$ be the transcript after $t$ messages. At this point Alice's estimate is
$ p_A^t = bb(E)_P [f(omega) bar.v S_A, H_t] $
and Bob computes $p_B^t$ by conditioning on $S_B$ and $H_t$.

In the _standard protocol_, Alice and Bob take turns announcing their current estimates (Aaronson, 2005). Each announcement gives the listener evidence about the speaker's private signal. Given his own signal and the transcript, Bob retains the states in which Alice would have made the announcement he just heard, and updates his estimate using the prior conditioned on those states. By exchanging forecasts, each party can learn from the other’s evidence even when the raw evidence is hard to share.

*Example.* Let $X$ and $Y$ be independent fair bits, and let $f = (X + Y) / 2$. Alice sees $X = 1$ and announces $3/4$. Bob sees $Y = 0$. Since Alice would have announced $1/4$ had she seen $X = 0$, Bob infers $X = 1$ and announces $1/2$. Alice can now infer $Y = 0$, so both estimates are $1/2$. In this example the messages reveal the private signals. More generally, several possible signals can lead to the same announcement.

== Communication and computation

Aumann's agreement theorem says that under a common prior, if the two posterior expectations are common knowledge, then they are equal. Aaronson (2005) asks how much communication is needed to get close. For any fixed failure probability, a discretized protocol can bring the estimates within $epsilon.alt$ with $O(1 / epsilon.alt^2)$ bits of communication, independently of how much private information the agents hold. The probability is over the state drawn from the prior.

A short transcript can be expensive to interpret. Bob has to work out what Alice would have announced under the different private signals she could have received. In later rounds, each of those hypothetical announcements depends on how Alice would have interpreted Bob's earlier messages. Aaronson gives a sampling-based simulation of a smoothed protocol under sampling assumptions, with a runtime bound that is independent of the number of bits of private information but exponential in a power of $1 / epsilon.alt$. For a human and an AI model, even specifying a common prior over the outcome and both parties' signals can be difficult.

== From Bayesian forecasts to calibration

The Bayesian protocol gives us a reason to exchange forecasts. Computing exact posteriors can be difficult. If the same human and AI make predictions together repeatedly and eventually see the outcomes, we can ask for a simpler property. When the model says there is a 70% chance of rain, does it rain on roughly 70% of those days? This is the idea of _calibration_. It gives us a way to assess forecasts using the reported probabilities and the observed outcomes, without specifying a shared prior.

Can a calibration condition also give us the fast agreement we saw in the Bayesian protocol? To answer that, we will need to account for what each party hears before making its next forecast.

== References

- Scott Aaronson (2005). “The Complexity of Agreement.” STOC, pp. 634–643. #link("https://doi.org/10.1145/1060590.1060686")[DOI]
- Natalie Collina, Surbhi Goel, Varun Gupta, and Aaron Roth (2025). “Tractable Agreement Protocols.” STOC, pp. 1532–1543. #link("https://doi.org/10.1145/3717823.3718222")[DOI]

// Tasks 7 and 8 (L13): the agreement theorem for conversation-calibrated agents and its proof sketch.
// The protocol and conversation calibration are recalled briefly; trim the recap if the Task 4-6
// sections already introduce them. Task 9 covers the general bound with the beta(T) term.

#note-status[Draft section for L13 (Tasks 7 and 8) - work in progress.]

= Conversation calibration implies fast agreement <sec-calibrated-agreement>

#citet(<aaronson2005complexity>) showed that two Bayesian agents with a common prior who take turns announcing their posterior estimates of a quantity reach approximate agreement after a number of rounds that does not depend on how much private information they hold. In this section we see that the same kind of guarantee survives when we drop both the prior and Bayesian rationality, and only ask each agent to satisfy a statistical property of its predictions, _conversation calibration_. The result is due to #citet(<collina2025tractable>).

== The repeated agreement protocol

A human and an AI model make predictions together on each of $T$ days. On day $t$, they both want to predict an outcome $y^t in [0, 1]$, such as whether an operation succeeds. Each sees its own private features, and we make no assumption on how the features relate to $y^t$. On each day they hold a short conversation, in which they take turns announcing predictions in $[0, 1]$:

+ In odd rounds $k = 1, 3, 5, ...$ the model announces a prediction $p^(t, k)$.
+ In even rounds $k = 2, 4, 6, ...$ the human announces a prediction $p^(t, k)$.
+ The conversation on day $t$ stops at the first round $k >= 2$ in which $abs(p^(t, k) - p^(t, k-1)) < eps$. We then say that the two parties _$eps$-agree_ at round $k$.

After the conversation ends, both parties observe $y^t$ and move on to day $t + 1$. Since the speaker is determined by the parity of $k$, we write a single symbol $p^(t, k)$ for the prediction of whoever speaks at round $k$.

We write $cal(T)_k subset.eq {1, ..., T}$ for the set of days on which the conversation reaches round $k$. Every conversation has rounds $1$ and $2$, so $cal(T)_1 = cal(T)_2 = {1, ..., T}$, and the sets shrink as $k$ grows: a day $t in cal(T)_k$ also belongs to $cal(T)_(k+1)$ exactly when the two parties still disagree at round $k$, that is,
$
  cal(T)_(k+1) = {t in cal(T)_k : abs(p^(t, k) - p^(t, k-1)) >= eps} quad "for all" k >= 2.
$

#paragraph-marker() *Conversation calibration.*~~
In each round $k >= 2$, the speaker is asked to be unbiased on the days that reach round $k$, conditionally on both its own current prediction and the prediction the other party announced in round $k - 1$. For simplicity, we state the condition exactly and assume that predictions take finitely many values.

#definition[Perfect conversation calibration][
  The speaker of round $k >= 2$ is _perfectly conversation-calibrated_ at round $k$ if, for every pair of values $v', v in [0, 1]$,
  $
    sum_(t in cal(T)_k) bb(1)[p^(t, k-1) = v'] dot bb(1)[p^(t, k) = v] dot (v - y^t) = 0.
  $
  In words, on the days that reach round $k$ and on which the previous speaker said $v'$ and the current speaker said $v$, the average outcome is exactly $v$. The human (resp. the model) is perfectly conversation-calibrated if it is so at every even (resp. odd) round.
] <def-ca-perfect-cc>

Like ordinary calibration, this is a property of a sequence of predictions, not an algorithm. Exact empirical unbiasedness on a finite transcript is an idealization that we adopt only to make the proof transparent; @rem-ca-approximate describes the condition that is actually achievable.

#remark[Approximate conversation calibration][
  No online algorithm can be exactly unbiased conditionally on every possible value of the other party's previous prediction. The definition of #citet(<collina2025tractable>) relaxes @def-ca-perfect-cc in two ways. First, the previous prediction $p^(t, k-1)$ is only located up to a bucket of width $g(T)$. Second, the predictions on each resulting subsequence $S$ only need to be within $ell_1$-distance $f(abs(S))$ of a perfectly calibrated sequence, where $f$ grows sublinearly. Such an agent is called _$(f, g)$-conversation-calibrated_. Such conditions can be enforced by efficient online algorithms without any prior. The analysis below then goes through with additive error terms that depend on $f$ and $g$; after normalizing the squared error by $T$, these terms vanish as $T -> infinity$ for suitable choices of $f$ and $g$. The resulting bound on the number of rounds, which involves a quantity $beta(T)$, is discussed separately.
] <rem-ca-approximate>

// Task 6 (L13): why conversation calibration conditions only on the other party's previous prediction.
// I was not sure where to put my section but this seemed like the best but feel free to move if anyone else has opinions

== Why only the previous round? <sec-ca-why-previous>

@def-ca-perfect-cc conditions on more than ordinary calibration, which looks only at the speaker's own prediction, but on much less than Bayesian rationality. A Bayesian agent with a correct prior is unbiased conditionally on everything it has observed, including the whole conversation. Conditioning only on the other party's last prediction is enough for the agreement theorem, and conditioning on more would be both unnecessary and too expensive #citep(<collina2025tractable>).

#paragraph-marker() *More is not needed.*~~
The proof only compares each round with the one before it, so it only uses the cells defined by the pair $(p^(t, k-1), p^(t, k))$. Conditioning on the entire conversation would not improve the bound, since Bayesian agents satisfy that stronger property and their bound has the same $O(1 \/ (eps^2 delta))$ form.

#paragraph-marker() *More is too expensive.*~~
In the approximate version of @rem-ca-approximate, the previous prediction is located up to one of $B = 1 \/ g(T)$ buckets, so conditioning on the previous round creates $B$ subsequences of days per round. Conditioning on the whole conversation would instead create up to $B^(k-1)$ subsequences at round $k$, one for each history of bucketed predictions. The paper's construction runs a separate online calibration algorithm on each subsequence, and each algorithm learns only from the days in its own subsequence, so this would require exponentially many algorithms and exponentially many days.

The paper's extension to $n$ parties follows the same principle: each party is conversation-calibrated with respect to each other party separately, rather than to all of them jointly.

== The agreement theorem

The conclusion of the theorem concerns agreement, not calibration. We say that the protocol achieves _$(eps, delta)$-agreement within $K$ rounds_ if on at least a $(1 - delta)$ fraction of the $T$ days the conversation stops by round $K$, that is, the two parties $eps$-agree at some round $k <= K$.

#theorem[Agreement under conversation calibration, idealized][
  Suppose that both the human and the model are perfectly conversation-calibrated, and let $eps, delta in (0, 1]$. Then the protocol achieves $(eps, delta)$-agreement within
  $
    K = 1 + ceil(1 / (eps^2 delta))
  $
  rounds. Moreover, if we stop all conversations at a common round $k$, the total squared error of the predictions in force at that point is non-increasing in $k >= 1$.
] <thm-ca-agreement>

The number of rounds depends only on the agreement tolerance $eps$ and on the fraction $delta$ of days we are willing to give up, not on the dimension of the features, the number of days, or how the outcomes are generated. The bound matches the $O(1 \/ (delta eps^2))$ rounds of the Bayesian protocol of #citet(<aaronson2005complexity>), but neither party needs a prior, and neither needs to compute a posterior.

The second part of the theorem says that conversation does not hurt accuracy in aggregate: summed over the days, the final predictions have squared error at most that of the model's opening predictions and of the human's first replies. (This need not hold on each individual day.)

== Proof sketch: squared error decreases with every disagreement <sec-ca-proof>

The proof tracks the squared error of the predictions in force after each round. Since conversations end at different rounds on different days, we freeze a prediction once the conversation ends: let $k_t$ be the last round of day $t$, and set $overline(p)^(t, k) := p^(t, min(k, k_t))$. The potential function is
$
  "SQE"_k := sum_(t = 1)^T (overline(p)^(t, k) - y^t)^2,
$
the squared error over all days if every conversation is cut off after round $k$. Since $y^t$ and the predictions all lie in $[0, 1]$, we have $0 <= "SQE"_k <= T$.

The proof rests on one idea. Fix a round $k >= 2$, and consider the days in $cal(T)_k$ on which the previous speaker said $v'$ and the current speaker says $v$. On these days, the old prediction is the constant $v'$, and by calibration the new prediction $v$ is the average outcome. Replacing a constant by the average outcome reduces the total squared error on these days by $(v - v')^2$ per day on average, which is at least $eps^2$ when the two disagree.

#example[One round of conversation][
  Take $eps <= 0.1$, and suppose that on six days the model announces $0.2$ at round $k - 1$. In round $k$, the human disagrees: they announce $0.1$ on three of the days and $0.3$ on the other three. If the human is conversation-calibrated, the outcomes average to $0.1$ on the first three days and to $0.3$ on the other three. On the first three days, moving from $0.2$ to the average outcome $0.1$ lowers the squared error by $3 dot (0.2 - 0.1)^2 = 0.03$, and the same holds for the other three days. In total the squared error falls by $0.06$. If instead the human had echoed the model's $0.2$ on all six days, the conversation would have ended with no change in squared error.
] <ex-ca-one-round>

The following elementary identity makes the idea precise. For any finite set of days $S$, constant $c in RR$, and mean outcome $m := 1 / abs(S) sum_(t in S) y^t$, expanding the square shows that the cross term vanishes:
$
  sum_(t in S) (c - y^t)^2 = sum_(t in S) (m - y^t)^2 + abs(S) (c - m)^2.
$

#block(breakable: false)[
#lemma[Each round reduces squared error][
  If the speaker of round $k >= 2$ is perfectly conversation-calibrated at round $k$, then
  $
    "SQE"_(k-1) - "SQE"_k = sum_(t in cal(T)_k) (p^(t, k) - p^(t, k-1))^2 >= eps^2 abs(cal(T)_(k+1)).
  $
] <lem-ca-one-round>
]

#proof[
  On a day $t in.not cal(T)_k$, the conversation has already ended, so $overline(p)^(t, k) = overline(p)^(t, k-1)$, and the day contributes nothing to $"SQE"_(k-1) - "SQE"_k$. On a day $t in cal(T)_k$ both rounds took place, so $overline(p)^(t, k-1) = p^(t, k-1)$ and $overline(p)^(t, k) = p^(t, k)$.

  Partition $cal(T)_k$ into the cells $S_(v', v) := {t in cal(T)_k : p^(t, k-1) = v', p^(t, k) = v}$. By @def-ca-perfect-cc, the mean outcome on $S_(v', v)$ is $v$. Applying the identity above on this cell, once with $c = v'$ and once with $c = v$, and subtracting,
  $
    sum_(t in S_(v', v)) (v' - y^t)^2 - sum_(t in S_(v', v)) (v - y^t)^2 = abs(S_(v', v)) (v' - v)^2 = sum_(t in S_(v', v)) (p^(t, k-1) - p^(t, k))^2.
  $
  Summing over all cells gives the equality in the statement. For the inequality, drop the days of $cal(T)_k$ on which the two parties agree at round $k$. On every remaining day, $(p^(t, k) - p^(t, k-1))^2 >= eps^2$, and by the description of $cal(T)_(k+1)$ in the protocol, these days are exactly $cal(T)_(k+1)$.
]

#proofsketch[of @thm-ca-agreement][
  The second part of the theorem is immediate from @lem-ca-one-round: $"SQE"_k <= "SQE"_(k-1)$ for every $k >= 2$.

  For the first part, apply @lem-ca-one-round at rounds $k = 2, ..., K$ and add the inequalities. The left-hand sides telescope:
  $
    T >= "SQE"_1 - "SQE"_K >= eps^2 sum_(k=2)^K abs(cal(T)_(k+1)) >= eps^2 (K - 1) abs(cal(T)_(K+1)),
  $
  where the first inequality uses $0 <= "SQE"_k <= T$, and the last uses that the sets $cal(T)_k$ are nested, so $abs(cal(T)_(k+1)) >= abs(cal(T)_(K+1))$ for all $k <= K$. The days on which the parties have not $eps$-agreed within the first $K$ rounds are exactly the days in $cal(T)_(K+1)$, and their fraction is
  $
    abs(cal(T)_(K+1)) / T <= 1 / (eps^2 (K - 1)) <= delta
  $
  by the choice of $K$.
]

Informally, each round in which at least a $delta$ fraction of the days remain in conversation after that round removes at least $eps^2 delta T$ from a potential that starts at most at $T$ and never becomes negative. So there can be at most about $1 \/ (eps^2 delta)$ such rounds.

// Task 11 (L13): remark on the collaborative prediction results of
// Collina, Globus-Harris, Goel, Gupta, Roth and Shi (SODA 2026).

#remark[From agreement to information aggregation][
  Agreement does no harm, but, as the XOR example shows, it need not aggregate information: the agreed predictions can be worse than what one could achieve from both parties' features together. Collina et al. #cite(<collina2026collaborative>) identify what more is needed.

  #lecture-link("learning_intro", <sec-regret-transformations>)[Swap regret] asks that, on the rounds where a predictor output a given value, no alternative would have done better. For prediction with squared loss, taking the alternatives to be constants recovers calibration, so swap regret with respect to a class of predictors strengthens calibration by also ruling out improvements by any predictor in that class.

  Swap regret alone is not enough, and the missing ingredient is a condition that Collina et al. define in the paper, called _weak learnability_. At a high level, the parties' classes are weakly learnable with respect to a class of predictors on the joint features if, whenever some joint predictor beats the best constant, some predictor using only one party's features already beats it by a smaller but nontrivial margin. That is, any signal in the joint features is partly visible from one side alone, which is exactly what fails in the XOR example.

  If both parties have no conversation swap regret with respect to their own classes in every round of the conversation, they reach agreement, and the agreed predictions cannot be improved by either party's class. If, in addition, the classes are weakly learnable, the agreed predictions are as accurate as the best joint predictor, as if the parties had pooled their features, even though they only exchange predictions #cite(<collina2026collaborative>, supplement: [Thm.~4.6]).
] <rem-ca-aggregation>

= Introduction to alignment <sec-alignment-intro>

In the prior sections, we made significant progress in improving prediction accuracy by having the two parties repeatedly exchange their predictions and update them. In the repeated, perfectly conversation-calibrated setting, the two parties $epsilon$-agree on all but a $delta$ fraction of days within a number of rounds that depends only on $epsilon$ and $delta$. Moreover, the final predictions are at least as accurate as either party's initial predictions alone, in the sense that their total squared error summed over the days is no larger. (This need not hold on each individual day.)

However, this rests on an assumption: that both parties (the human and the AI model) are optimizing for the same objective. Let's consider an example where this is not true.

#example[A model funded by a drug maker][
  Returning to the lecture's drug-prescription example, suppose the doctor asks a model funded by J&J, “Which medication should I prescribe?” In this hypothetical case, its training data indicates that Pfizer's drug works better for patients with this patient's condition. However, the model has been trained to favor J&J's products, so it recommends J&J. The doctor is unaware of the model's bias, and her own information does not distinguish between the two drugs. So the advice looks perfectly plausible, and she takes it.

  The model held information that would have improved the decision, but that information never reaches the doctor. On the patients for whom Pfizer is better, she now prescribes J&J every time, which is worse than even a 50/50 coin flip between the two drugs. Worse, she believes her decision is better informed than before. Agreement was reached, but it no longer implies a good decision.
] <ex-al-biased-model>

Given this example as motivation, we now define alignment.

#definition[Alignment, informal][
  An AI system is _aligned_ with its user if the objective it is trained to optimize coincides with the user's objective. That is, the system ranks possible outcomes and lotteries over those outcomes the same way the user does. The J&J model is misaligned: it ranks outcomes by what is best for J&J. We formalize objectives as utility functions in the next section on modeling alignment.
] <def-al-aligned>

Generally, there are two types of misalignment we consider, and in this lecture we focus on the latter:

+ *Technical misalignment.* The company fails to encode its intended goals into the model, i.e., the trained model ends up optimizing something other than what the company intended.
+ *Incentivized misalignment.* The company succeeds, at least to some extent, in encoding its intended goals, but such goals are different from the user's. The drug-prescription example falls under this type.

= Setup and protocol of interaction <sec-alignment-protocol>

Let's now formalize the AI-human interaction in the context of alignment. Throughout this setup we return to a Bayesian framework. Alice (i.e., the user) must eventually choose an action $a in cA$, where $cA$ is her set of possible actions (e.g., $cA = {"J&J", "Pfizer"}$). She privately observes information $x_A$. The Bobs $B_1, dots, B_k$ (i.e., the $k$ AI providers) observe $x_B$ as private information. As a simplifying assumption, $x_B$ is the same for all Bobs, motivated by frontier models being trained on largely the same data. The state of nature $y in cY$ is the ground truth (e.g., the patient's actual condition, which determines which drug works), and no one observes it directly. All parties share a common prior $D$, a joint distribution over $(x_A, x_B, y)$.

Models can be described as _conversation rules_ $C_i$. More rigorously, $C_i$ maps $(x_B, h)$ to a distribution over next messages, where $h$ is the conversation history. For an LLM, this is the autoregressive policy over tokens defined by the trained weights, which encode $x_B$, conditioned on the context $h$.

Now we describe the protocol of interaction:

+ *Training and selection.* Each provider $B_i$ trains and deploys a conversation rule $C_i$. Alice compares the deployed models through $I^* (C_1), dots, I^* (C_k)$ and subscribes to the one she expects to serve her best.
+ *Conversation.* A case $(x_A, x_B, y)$ is drawn from $D$. Alice observes $x_A$, and $y$ stays hidden. She converses with her chosen model, which responds according to its rule $C_i$ using $x_B$.
+ *Decision.* Combining what she learned in the conversation with $x_A$, Alice forms a posterior belief about $y$ and takes the action $a in cA$ that is best for her under that belief.

Here, $I^* (C_i) in Delta(cA times cY)$ is the joint distribution over (her eventual action, true state) when she interacts optimally with model $C_i$. Ultimately, we receive a pair $(a, y)$ of Alice's action and the ground truth. The next section allows Alice to converse with several providers. Everyone's payoff still depends only on this pair. How each party values it is what we formalize next.
#lec_bibliography("meta/refs.bib")