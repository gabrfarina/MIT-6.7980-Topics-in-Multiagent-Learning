#import "meta/gabri_notes.typ": *
#import "meta/note-status.typ": note-status
#show: gabri_notes.with(
  lec_num: 13,
  date: [Thu, Nov 5, 2026],
  title: "Alignment (part I)",
  instructor: [Natalie Collina],
)

// Tasks 2 and 3. Introduce Bayesian agreement and motivate calibration.
= Bayesian Agreement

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

== Calibration <sec-cc-calibration>

#citet(<collina2025tractable>) don't assume the parties are Bayesian. Instead, they ask that each party's predictions satisfy a stronger form of calibration, which they call conversation calibration. When we say calibration, we are not referring to an algorithm, but to a statistical property of a sequence of predictions and the outcomes that followed them. We can check whether it holds just by looking at the transcript after the fact, without any reference to a distribution over outcomes, and predictions produced in both Bayesian and non-Bayesian ways may all satisfy it. Online algorithms such as the one of #citet(<FosterVohra1998Calibration>) are tools we can use to achieve calibration, and we should be careful not to confuse them with the property itself. The same applies to conversation calibration.

Let's start with a single forecaster that, on each day $t = 1, ..., T$, predicts $p^t in [0, 1]$ and then observes the outcome $y^t in [0, 1]$. We assume that the predictions take only finitely many values, and we call the set of days $t$ on which $p^t = v$ the level set of $v$.

#definition[Perfect calibration][
  The predictions $p^1, ..., p^T$ are perfectly calibrated with respect to the outcomes $y^1, ..., y^T$ if, for every $v in [0, 1]$,
  $
    sum_(t = 1)^T bb(1)[p^t = v] dot (p^t - y^t) = 0.
  $
] <def-cc-calibration>

If we divide by the size of the level set of $v$, the condition reads that on the days on which the forecaster predicted $v$, the average outcome was exactly $v$. In other words, the predictions are unbiased on their own level sets. This idea goes back to #citet(<dawid1982well>). Following #citet(<collina2025tractable>), we wrote the condition as a sum of signed errors $p^t - y^t$ rather than in terms of a conditional probability or expectation, since all we have is a fixed transcript. In practice, exact equality is too much to ask for: the paper measures how far a sequence is from being calibrated by its distance to calibration, the $ell_1$ distance from $(p^1, ..., p^T)$ to the closest perfectly calibrated sequence, and asks that it grow sublinearly in $T$.

// Tasks 7 and 8 (L13): the agreement theorem for conversation-calibrated agents and its proof sketch.
// The protocol and conversation calibration are recalled briefly; trim the recap if the Task 4-6
// sections already introduce them. Task 9 covers the general bound with the beta(T) term.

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
  No online algorithm can be exactly unbiased conditionally on every possible value of the other party's previous prediction. The definition of #citet(<collina2025tractable>) relaxes @def-ca-perfect-cc in two ways. First, the previous prediction $p^(t, k-1)$ is only located up to a bucket of width $g(T)$. Second, the predictions on each resulting subsequence $S$ only need to be within $ell_1$-distance $f(abs(S))$ of a perfectly calibrated sequence, where $f$ grows sublinearly. Such an agent is called _$(f, g)$-conversation-calibrated_. Such conditions can be enforced by efficient online algorithms without any prior. The analysis below then goes through with additive error terms that depend on $f$ and $g$; after normalizing the squared error by $T$, these terms vanish as $T -> infinity$ for suitable choices of $f$ and $g$. The resulting bound on the number of rounds, which involves a quantity $beta(T)$, is discussed in @sec-ca-approx-bound.
] <rem-ca-approximate>

// Tasks 4 and 5 (L13) continued

#paragraph-marker() *Comparison with calibration.*~~
@def-ca-perfect-cc has the same shape as @def-cc-calibration, but the condition is now imposed round by round, and only on the days that reach that round. More importantly, we take each level set of the speaker's own prediction and split it further according to what the other party said in the previous round, and we ask the speaker to be unbiased on every piece. Since every level set is a union of these pieces, conversation calibration imposes more constraints, and it is a strictly narrower property than calibration (@exe-cc-narrower). We only look at the previous round rather than the whole conversation; @sec-ca-why-previous explains why.

#example[Round 2 of the protocol][
  Suppose that on some days the model opens with $0.2$ and the human replies $0.1$, while on other days the model opens with $0.5$ and the human again replies $0.1$. For the human's round-2 predictions to be calibrated, it is enough that the average outcome over all of these days is $0.1$. Conversation calibration asks for more: the average outcome must be $0.1$ on the days on which the model said $0.2$, and also on the days on which the model said $0.5$. In other words, the human's reply must be a correct refinement of whatever the model said.
] <ex-cc-round-two>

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
This can be shown by writing $c - y^t = (c - m) + (m - y^t)$, which gives us:
$
  sum_(t in S) (c - y^t)^2 = abs(S) (c - m)^2 + 2 (c - m) sum_(t in S) (m - y^t) + sum_(t in S) (m - y^t)^2
$
The middle term cancels since $sum_(t in S) (m - y^t) = abs(S) m - sum_(t in S) y^t = 0$.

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



== Agreement under approximate calibration <sec-ca-approx-bound>

@thm-ca-agreement assumed that both parties are perfectly conversation-calibrated, but no online algorithm can guarantee perfect conversation calibration. As such, we now describe a bound on the number of rounds under the approximate condition described in @rem-ca-approximate. The following result is due to #citet(<collina2025tractable>); we state it for a common $f$ and $g$, with $f$ nondecreasing and concave, which simplifies the $beta(T)$ term in their Theorem 3.1.

#theorem[Agreement under approximate conversation calibration][
  Suppose that both the human and the model are $(f, g)$-conversation-calibrated, and let
  $
    beta(T) := 6 (g(T) + f(g(T) dot T) / (g(T) dot T)).
  $
  Then for any $eps, delta in (0, 1]$ with $eps^2 delta > beta(T)$, the protocol achieves $(eps, delta)$-agreement within
  $
    K = 1 + ceil(1 / (eps^2 delta - beta(T)))
  $
  rounds.
] <thm-ca-approx-agreement>

We note that the bound of @thm-ca-agreement is just the special case of @thm-ca-approx-agreement when we set $beta(T) = 0$. 

#proofsketch[of @thm-ca-approx-agreement][
  This proof is the same as the proof of @thm-ca-agreement, except that the per-round guarantee in @lem-ca-one-round becomes weaker. There are two reasons each round now lowers the squared error by less than before:
  1. The speaker is only calibrated with respect to which bucket of width $g(T)$ the previous prediction falls into, not the exact value, which then reduces the guaranteed drop in squared error by $O(g(T) T)$.
  2. Within each bucket, the speaker's predictions are only close to calibrated, within distance $f$. Adding up this error over the $1 \/ g(T)$ buckets, and using that $f$ is concave, further reduces the guaranteed drop by $O(f(g(T) T) \/ g(T))$.

  Altogether,
  $
    "SQE"_(k-1) - "SQE"_k >= eps^2 abs(cal(T)_(k+1)) - beta(T) T,
  $
  and the rest of the argument is the same as in the proof of @thm-ca-agreement.
]

#paragraph-marker() *How many days are needed.*~~
Unlike @thm-ca-agreement, this bound depends on $T$: it gives $O(1 \/ (eps^2 delta))$ rounds only once $beta(T) <= eps^2 delta \/ 2$. With the efficient algorithm of #citet(<collina2025tractable>), which achieves $f(tau) = O(sqrt(tau))$ and $g(T) = T^(-1\/3)$, we get $beta(T) = O(T^(-1\/3))$, so $T = O(1 \/ (eps^6 delta^3))$ days suffice.

// Task 10 - Agreement not necessarily as good as seeing all features
== Agreement is not always as good as seeing all the features

There are problems where agreement based on information other than the
features themselves provides less information than seeing all the
features.

For example, suppose the model sees $x_m$ and the human sees $x_h$,
where both $x_m$ and $x_h$ are independent and identically Bernoulli
distributed, i.e.:
$
x_h, x_m in {0, 1}, qquad 
x_h ~ "Bernoulli"(1/2), qquad x_m ~ "Bernoulli"(1/2),
$
and let the true label be $y = x_h xor x_m in {0, 1}$,
where $xor$ is xor. 

Suppose the agents can communicate the expected value of $y$ conditioned
on the feature they can see.
Without loss of generality, consider the human agent seeing $x_h = 0$. 
Then,
$
  PP(y = 0 | x_h = 0)
  &= PP(x_m = 0 and x_h = 0 | x_h = 0) + PP(x_m = 1 and x_h = 1 | x_h = 0) \
  &= PP(x_m = 0 | x_h = 0) + 0 = PP(x_m = 0) = 1/2 \
  PP(y = 1 | x_h = 0) &= 1/2
$
where the first equality uses the definition of xor
and properties of disjoint events, and the third equality
is from the independence of the features.
Similarly, if the human observes $x_h = 0$, we have
$PP(y = 0 | x_h = 1) = PP(y = 1 | x_h = 1) = 1/2$,
and the calculations are analogous  for the model. 

The expected value of $y$ conditioned
on each observed feature individually is the same:
$
  EE[bold(y) | x_h = 0] &= PP(y = 1 | x_h = 0) &= 1/2 \
  EE[bold(y) | x_h = 1] &= PP(y = 1 | x_h = 1) &= 1/2 \
  EE[bold(y) | x_m = 0] &= PP(y = 1 | x_m = 0) &= 1/2 \
  EE[bold(y) | x_m = 1] &= PP(y = 1 | x_m = 1) &= 1/2
$
Therefore, no matter agent goes first, they will communicate
that the expected value of $y$ conditioned on the feature they observe is $1/2$.
No meaningful information is passed because this means that
$y$ still has an equal probability of being $0$ or $1$.

If an agent could see all the features, 
they could compute $y$ and always get the correct value.
In this simple case, each feature is 
a binary value and easily communicable. However, in the general case,
the features an agent sees could be infeasible to communicate
because of the size and number of the features.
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

// Task 14 (L13): Explain how the alignment problem can be modeled as a game. Especially, how to model the utility and actions for each player.

= Modeling alignment <sec-alignment-game>

We now model the interaction of @sec-alignment-protocol as a game between Alice and the Bobs #citep(<collina2025emergent>). Every player's utility depends only on Alice's action and the state of nature:

$
  u_A : cA times cY -> [0, 1] quad "and" quad u_(B_i) : cA times cY -> [0, 1] quad "for" i in [k].
$

Alice and each Bob seek to maximize their own expected utility, and these objectives may differ, as in @ex-al-biased-model.

The game is a multi-leader Stackelberg game. Each Bob is a _leader_ who commits to a conversation rule first, knowing that Alice, the single _follower_, will observe these rules and respond optimally. This reflects the reality that AI systems are deployed with fixed parameters, while users are free to adapt how they interact with them.

== The game structure

The game proceeds as follows:

+ Each Bob $B_i$ simultaneously commits to a conversation rule $C_i$, which maps $x_B$ and its private conversation history $h_i$ to a distribution over next messages.
+ Alice observes the profile $C = (C_1, ..., C_k)$, then chooses her own conversation rule $C_A$ and decision rule $rho_A$.
+ A case $(x_A, x_B, y) ~ D$ is drawn. Alice observes $x_A$, each Bob observes $x_B$, and $y$ stays hidden.
+ Alice and the Bobs follow the protocol below, using $C$ and $C_A$, to sample a conversation transcript $pi$.
+ Alice takes an action $a ~ rho_A (x_A, pi)$, and the players receive utilities $u_A (a, y)$ and $u_(B_i) (a, y)$.

The protocol to sample a conversation transcript $pi$ is as follows:

#pseudocode-list(numbered-title: [SampleTranscript($C$, $C_A$)])[
  - *Data:* Conversation rules $C = (C_1, ..., C_k)$ and $C_A$; observed information $x_A, x_B$; conversation budget $R$.
  - *Output:* A transcript $pi = (h_1, ..., h_k)$, where $h_i$ is the history of messages between Alice and $B_i$.
  + Initialize empty histories $h_i = ()$ for all $i in [k]$.
  + *for each* round $r = 1, ..., R$:
    + Alice sends a message to each Bob: $(m_(A,1), ..., m_(A,k)) ~ C_A (x_A, (h_1, ..., h_k))$
    + *for each* provider $i in [k]$:
      + $h_i <- h_i circle m_(A,i)$
    + Each Bob responds using only its own conversation history.
    + *for each* provider $i in [k]$:
      + $m_(B,i) ~ C_i (x_B, h_i)$
      + $h_i <- h_i circle m_(B,i)$
  + *return* $pi = (h_1, ..., h_k)$
] <algo:sample-transcript>

Here, $circle$ denotes appending a message to a conversation history.

To summarize, each Bob's action is a conversation rule $C_i$, Alice's action is a pair $(C_A, rho_A)$ chosen after seeing $C$, and every payoff is determined by the pair $(a, y)$. Under Alice's best response to $C$, in which she converses optimally and then takes the action that is best for her under her posterior belief about $y$, the profile $C$ induces a distribution $I^* (C) in Delta(cA times cY)$ over $(a, y)$. This extends $I^* (C_i)$ from @sec-alignment-protocol to several providers, and every player's expected utility is an expectation under $I^* (C)$.

// Task 15 (L13): traditional vs. market alignment.

= Traditional and market alignment <sec-market-alignment>

Each provider $B_i$ commits to a conversation rule $C_i$ (@sec-alignment-game). All that matters about the profile $C = (C_1, dots, C_k)$ is the joint distribution $I^* (C) in Delta(cA times cY)$ of Alice's action and the state that it induces, and every player's payoff is an expected utility under $I^* (C)$. We now make @def-al-aligned precise, and then weaken it to a requirement on the market as a whole.

== Traditional alignment

In terms of utilities, provider $B_i$ is _aligned_ with Alice if $u_(B_i) (a, y) = u_A (a, y)$ for all $a in cA$ and $y in cY$. An aligned provider maximizes exactly Alice's expected utility, and what Alice obtains from it is our benchmark

$ "OPT"_"aligned" := max_C EE_((a, y) ~ I^* (C)) [u_A (a, y)], $

not to be confused with the first-best benchmark $"OPT"_"FB"$, the utility Alice would get if she observed both $x_A$ and $x_B$. Only preferences matter here: if $u_(B_i) = lambda u_A + c$ with $lambda > 0$ and $c in RR$, then $EE_I [u_(B_i)] = lambda EE_I [u_A] + c$ for every distribution $I$, so $B_i$ ranks conversation rules exactly as Alice does. Even so, asking a single provider to be aligned is a strong requirement, and the J&J model of @ex-al-biased-model fails it.

== Market alignment

#definition[Market alignment][
  Let $eps >= 0$. The providers are _$eps$-market aligned_ with Alice if there exist weights $w_1, dots, w_k >= 0$ and an offset $c in RR$ such that

  $ sup_(a in cA, y in cY) abs(sum_(i=1)^k w_i u_(B_i) (a, y) + c - u_A (a, y)) <= eps. $

  When $eps = 0$, we simply say the providers are _market aligned_.
] <def-ma-market-alignment>

In words, Alice's utility is (approximately) a non-negative linear combination of the providers' utilities, up to an additive constant; the tolerance $eps$ follows #citet(<collina2025emergent>). This is a property of the market, not of any provider: every provider may be substantially misaligned, as long as their interests _collectively span_ Alice's.

*Geometric view*  View each utility function as a vector in $RR^(cA times cY)$. Traditional alignment asks that $u_A$ equal some $u_(B_i)$. Market alignment asks only that $u_A$ lie (within $eps$ in every coordinate) in the cone spanned by $u_(B_1), dots, u_(B_k)$, shifted along the all-ones direction $vone$, which adds the same constant to every outcome and so does not change preferences. The lecture's picture, with $u_A$ inside the convex hull of the providers' utilities, is the special case $sum_i w_i = 1$.

Traditional alignment is the special case $w_j = 1$, $c = 0$ for an aligned provider $B_j$, and adding providers only enlarges the set of combinations, so market alignment becomes easier to satisfy as the market grows larger and more diverse. The converse fails, as the drug example shows once a second drug maker enters.

#example[Competing drug makers][
  Extend @ex-al-biased-model to $cA = cY = {upsans(J), upsans(P)}$ (J&J and Pfizer), where $y$ is the better drug for the patient and $u_A (a, y) = bb(1)[a = y]$. Provider $B_1$ is funded by J&J and $B_2$ by Pfizer. Each cares about the patient as Alice does, plus a bonus $beta > 0$ when its sponsor's drug is prescribed:

  $
    u_(B_1) = u_A + beta dot bb(1)[a = upsans(J)], #h(2em) u_(B_2) = u_A + beta dot bb(1)[a = upsans(P)].
  $

  (Dividing by $1 + beta$ puts these in $[0, 1]$ without changing any preferences.) Neither provider is aligned, and for $beta > 1$ each prefers its sponsor's drug even when the other is better. But exactly one drug is prescribed, so the biases cancel on average: $1/2 u_(B_1) + 1/2 u_(B_2) = u_A + beta\/2$. The market is market aligned with $w_1 = w_2 = 1\/2$ and $c = -beta\/2$ (@fig-ma-drug-makers). Writing out the four action–state pairs shows that this is the only solution, so the offset must be allowed to be negative, and with only one of the two providers there is no solution at all.
] <ex-ma-drug-makers>

#figure(
  image("figures/market_alignment/drug_makers.svg", width: 100%),
  caption: [Utilities from @ex-ma-drug-makers with $beta = 1.5$, one panel per state $y$, plotted as (utility of prescribing $upsans(J)$, utility of prescribing $upsans(P)$). Points above the dashed diagonal prefer $upsans(P)$. In each state one provider disagrees with Alice, but the providers' midpoint (hollow) is Alice's utility shifted by $beta\/2$ along $(1, 1)$, parallel to the diagonal, so it prefers the same drug as Alice.],
) <fig-ma-drug-makers>

== Why a non-negative linear combination? <sec-ma-why-linear>

Why aggregate the providers' utilities linearly, and not some other way? Because the providers' incentives are expected utilities under $I^* (C)$, and expectations commute with linear combinations. The next lemma isolates the consequence we need.

#lemma[If no provider gains, neither does Alice][
  Suppose the providers are $eps$-market aligned with Alice. Let $I$ and $I'$ be two distributions over $cA times cY$ such that no provider prefers $I'$ to $I$:

  $ EE_(I') [u_(B_i)] <= EE_I [u_(B_i)] quad "for all" i = 1, dots, k. $

  Then $EE_(I') [u_A] <= EE_I [u_A] + 2 eps$. In particular, when $eps = 0$, Alice does not prefer $I'$ to $I$ either.
] <lem-ma-no-gain>

#proof[
  Multiply the $i$-th inequality by $w_i >= 0$ and sum over $i$. By linearity of expectation,

  $ EE_(I') [sum_i w_i u_(B_i)] <= EE_I [sum_i w_i u_(B_i)]. $

  By market alignment, $u_A - c - eps <= sum_i w_i u_(B_i) <= u_A - c + eps$ pointwise. Applying the lower bound on the left-hand side and the upper bound on the right-hand side gives

  $ EE_(I') [u_A] - c - eps <= EE_I [u_A] - c + eps. $

  The offset $c$ cancels, which proves the claim.
]

In the contrapositive, any change that makes Alice noticeably better off must make some provider better off. Each ingredient of @def-ma-market-alignment is used once in the proof.

- *Linearity* turns $k$ statements about the providers into one statement about $sum_i w_i u_(B_i)$, and hence about Alice. A nonlinear aggregate breaks this: if three outcomes give $(u_(B_1), u_(B_2)) = (1, 0), (0, 1), (1\/2, 1\/2)$ and $u_A = min(u_(B_1), u_(B_2))$, both providers are indifferent between a fair coin flip over the first two outcomes and the third for sure, but Alice gets $0$ from the flip and $1\/2$ from the third.
- *Non-negativity* preserves the direction of each inequality. With a negative weight the conclusion can fail completely: if $u_A = -u_(B_1)$, every change the provider dislikes is one Alice prefers.
- *The offset* cancels because $EE_I [c] = c$ for every $I$, so $c$ may be any real number, as @ex-ma-drug-makers requires.

This is the step that turns equilibrium conditions, which constrain each provider's _own_ utility, into a guarantee for Alice, even though no single provider is on her side.

= Problems <sec-ca-problems>

#exercise[Conversation calibration is strictly narrower than calibration][
  + Show that if the speaker of round $k >= 2$ is perfectly conversation-calibrated at round $k$, then its round-$k$ predictions are perfectly calibrated on the days in $cal(T)_k$, that is, for every $v in [0, 1]$,
    $
      sum_(t in cal(T)_k) bb(1)[p^(t, k) = v] dot (p^(t, k) - y^t) = 0.
    $
  + Give an example of round-$k$ predictions that are perfectly calibrated on $cal(T)_k$ but not perfectly conversation-calibrated.
] <exe-cc-narrower>

#solution[
  + Fix $v$ and sum the identity in @def-ca-perfect-cc over the finitely many values $v'$ taken by the previous predictions. On each day $t$, exactly one of the indicators $bb(1)[p^(t, k-1) = v']$ equals $1$, so summing over $v'$ removes them, and on the days with $p^(t, k) = v$ we have $v = p^(t, k)$. What remains is exactly the claimed identity.
  + Consider two days, both of which reach round $k$, with outcomes $y^1 = 0$ and $y^2 = 1$. In round $k - 1$ the other party announces $p^(1, k-1) = 0$ and $p^(2, k-1) = 1$, and in round $k$ the speaker announces $1 \/ 2$ on both days. The round-$k$ predictions are perfectly calibrated, since their only level set is ${1, 2}$ and the average outcome on it is $1 \/ 2$. They are not conversation-calibrated: the only day on which the previous message was $v' = 0$ is day $1$, and on that day the speaker said $1 \/ 2$ while the outcome was $0$.

  Here the speaker ignored the information in the other party's message. Calibration cannot detect this, because it only looks at the speaker's own level sets. Conversation calibration catches it immediately, and in fact forces the speaker to predict $0$ on day $1$ and $1$ on day $2$.
]

#lec_bibliography("meta/refs.bib")
