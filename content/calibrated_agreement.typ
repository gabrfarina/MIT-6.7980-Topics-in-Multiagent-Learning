#import "meta/gabri_notes.typ": *
#import "meta/note-status.typ": note-status
#show: gabri_notes.with(
  lec_num: 13,
  date: [Thu, Oct 29, 2026],
  title: "Alignment (part I)",
  instructor: [Natalie Collina],
)

// Tasks 7 and 8 (L13): the agreement theorem for conversation-calibrated agents and its proof
// under exact conversation calibration. Task 9 covers the general bound with the beta(T) term.

#note-status[Draft section for L13 (Tasks 7 and 8) - work in progress.]

= Conversation calibration implies fast agreement <sec-calibrated-agreement>

#citet(<aaronson2005complexity>) showed that two Bayesian agents with a common prior who take turns announcing their posterior estimates of a quantity reach approximate agreement after a number of rounds that does not depend on how much private information they hold. In this section we see that the same kind of guarantee survives when we drop both the prior and Bayesian rationality, and only ask each agent to satisfy a statistical property of its predictions, _conversation calibration_. The result is due to #citet(<collina2025tractable>).

= Proof of Theorem 3.1 Under Exact Conversation Calibration <sec-conversation-calibration-proof>

== Setting and Definitions

We have days $t = 1, 2, ..., T$, each of them containing some outcome $y_t in [0, 1]$. A human and a model both predict the value of $y_t$, possibly with disagreement.

On each day $t$, the human and the model have a _conversation_. They take turns giving predictions for each round $k$, with odd $k$ corresponding to model predictions, and even $k$ corresponding to human predictions. Accordingly, we write $p_t^k$ as the round-$k$ prediction on the $t$th day.

Each day's conversation ends when the model and human predictions meet $eps$-agreement, where $abs(p_t^k - p_t^(k-1)) <= eps$ (the distance between the human and model predictions is less than some predefined threshold $eps$) for rounds $k >= 2$. We only receive feedback on $y_t$ after the conversation ends.

Let $T^(>= k) subset.eq {1, 2, ..., T}$ denote the days whose conversation reaches round $k$. Note that these sets are nested, so $T^(>= k + 1) subset.eq T^(>= k)$.

Finally, we have the conversation calibration assumption. Define $S_k (v', v) = {t in T^(>= k) : p_t^(k - 1) = v', p_t^k = v}$ as the set of days where the other party predicted $v'$ at round $k - 1$ and the current speaker responded with prediction $v$ at round $k$. Conversation calibration assumes that $sum_(t in S_k (v', v)) (y_t - v) = 0$. This means that on the days in $S_k (v', v)$, the outcomes $y_t$ average exactly $v$, so even given the other party's prediction, the speaker's prediction is unbiased for any $k >= 2$ and $v, v' in [0, 1]$.

#definition[Perfect conversation calibration][
  The speaker of round $k >= 2$ is _perfectly conversation-calibrated_ at round $k$ if, for every pair of values $v', v in [0, 1]$,
  $
    sum_(t in S_k (v', v)) (y_t - v) = 0.
  $
  In words, on the days that reach round $k$ and on which the previous speaker said $v'$ and the current speaker said $v$, the average outcome is exactly $v$. The human (resp. the model) is perfectly conversation-calibrated if it is so at every even (resp. odd) round.
] <def-ca-perfect-cc>

Like ordinary calibration, this is a property of a sequence of predictions, not an algorithm. Exact empirical unbiasedness on a finite transcript is an idealization that we adopt only to make the proof transparent; @rem-ca-approximate describes the condition that is actually achievable.

#remark[Approximate conversation calibration][
  No online algorithm can be exactly unbiased conditionally on every possible value of the other party's previous prediction. The definition of #citet(<collina2025tractable>) relaxes @def-ca-perfect-cc in two ways. First, the previous prediction $p_t^(k-1)$ is only located up to a bucket of width $g(T)$. Second, the predictions on each resulting subsequence $S$ only need to be within $ell_1$-distance $f(abs(S))$ of a perfectly calibrated sequence, where $f$ grows sublinearly. Such an agent is called _$(f, g)$-conversation-calibrated_. Such conditions can be enforced by efficient online algorithms without any prior. The analysis below then goes through with additive error terms that depend on $f$ and $g$; after normalizing the squared error by $T$, these terms vanish as $T -> infinity$ for suitable choices of $f$ and $g$. The resulting bound on the number of rounds, which involves a quantity $beta(T)$, is discussed separately.
] <rem-ca-approximate>

== Theorem Statement

Assume that both parties are conversationally calibrated. Then, for any $eps, delta in (0, 1)$ and any $K >= 1 + 1 / (eps^2 delta)$, at most $delta T$ days need more than $K$ rounds, i.e. $abs(T^(>= K + 1)) <= delta T$.

In other words, on all but a $delta$ fraction of days, the parties will reach agreement within about $1 / (eps^2 delta)$ rounds.

#block(breakable: false)[
#theorem[Agreement under conversation calibration, idealized][
  Suppose that both the human and the model are perfectly conversation-calibrated, and let $eps, delta in (0, 1)$. Then for any $K >= 1 + 1 / (eps^2 delta)$, at most $delta T$ days need more than $K$ rounds:
  $
    abs(T^(>= K + 1)) <= delta T.
  $
  Moreover, if we stop all conversations at a common round $k$, the total squared error of the predictions in force at that point is non-increasing in $k >= 1$.
] <thm-ca-agreement>
]

The number of rounds depends only on the agreement tolerance $eps$ and on the fraction $delta$ of days we are willing to give up, not on the dimension of the features, the number of days, or how the outcomes are generated. The bound matches the $O(1 \/ (delta eps^2))$ rounds of the Bayesian protocol of #citet(<aaronson2005complexity>), but neither party needs a prior, and neither needs to compute a posterior.

The second part of the theorem says that conversation does not hurt accuracy in aggregate: summed over the days, the final predictions have squared error at most that of the model's opening predictions and of the human's first replies. (This need not hold on each individual day.)

== Proof idea: squared error decreases with every disagreement <sec-ca-proof>

The proof rests on one idea. Fix a round $k >= 2$, and consider the days in $T^(>= k)$ on which the previous speaker said $v'$ and the current speaker says $v$. On these days, the old prediction is the constant $v'$, and by calibration the new prediction $v$ is the average outcome. Replacing a constant by the average outcome reduces the total squared error on these days by $(v - v')^2$ per day on average, which is at least $eps^2$ when the two disagree.

#example[One round of conversation][
  Take $eps < 0.1$, and suppose that on six days the model announces $0.2$ at round $k - 1$. In round $k$, the human disagrees: they announce $0.1$ on three of the days and $0.3$ on the other three. If the human is conversation-calibrated, the outcomes average to $0.1$ on the first three days and to $0.3$ on the other three. On the first three days, moving from $0.2$ to the average outcome $0.1$ lowers the squared error by $3 dot (0.2 - 0.1)^2 = 0.03$, and the same holds for the other three days. In total the squared error falls by $0.06$. If instead the human had echoed the model's $0.2$ on all six days, the conversation would have ended with no change in squared error.
] <ex-ca-one-round>

== Theorem Proof

Define $k_t$ to be the last round of day $t$. Let $q_t^k = p_t^(min(k, k_t))$ be the $k$th prediction on the $t$th day, clipped at the final prediction. Also define
$
  "MSE"_k = 1 / T sum_(t=1)^T (q_t^k - y_t)^2
$
Note that $"MSE"_k in [0, 1]$, since both $q_t^k$ and $y_t$ are in the range $[0, 1]$.

*Lemma 1:*
We claim that for any non-empty set of days $S$ with mean outcome $m = 1 / abs(S) sum_(t in S) y_t$ and any constant $x$, we have:
$
  sum_(t in S) (x - y_t)^2 = sum_(t in S) (m - y_t)^2 + abs(S) (x - m)^2
$
This can be shown by writing $x - y_t = (x - m) + (m - y_t)$, which gives us:
$
  sum_(t in S) (x - y_t)^2 = abs(S) (x - m)^2 + 2 (x - m) sum_(t in S) (m - y_t) + sum_(t in S) (m - y_t)^2
$
The middle term cancels since $sum_(t in S) (m - y_t) = abs(S) m - sum_(t in S) y_t = 0$, giving us:
$
  sum_(t in S) (x - y_t)^2 = sum_(t in S) (m - y_t)^2 + abs(S) (x - m)^2
$
Which is what we were meant to show.

*Lemma 2:*
We claim that the MSE monotonically decreases with $k$. Fix any round $k >= 2$.

Since any day outside of $T^(>= k)$ ended before round $k$, this means that $q_t^k = q_t^(k-1)$ (as we clip to the last round), so the MSE contributions are identical. Meanwhile, any day inside of $T^(>= k)$ has $q_t^(k-1) = p_t^(k - 1)$ and $q_t^k = p_t^k$. This means that we have:
$
  T ("MSE"_(k - 1) - "MSE"_k) = sum_(t in T^(>= k)) [(p_t^(k-1) - y_t)^2 - (p_t^k - y_t)^2]
$

We note that each day $t in T^(>= k)$ belongs to exactly one set $S_k (v', v)$, determined by the last two predictions $p_t^(k-1), p_t^k$. Fix one of these sets. By our conversation calibration assumption, the mean outcome of this set is $v$. By Lemma 1 with $x = v'$ and $m = v$, we have:
$
  sum_(t in S_k (v', v)) [(v' - y_t)^2 - (v - y_t)^2] = abs(S_k (v', v)) (v' - v)^2
$

Then, summing over all of the prediction pairs observed at round $k$, we get:
$
  T ("MSE"_(k - 1) - "MSE"_k) = sum_(t in T^(>= k)) (p_t^(k - 1) - p_t^k)^2 >= 0
$
This means that the MSE is monotonically decreasing, proving Lemma 2.

#block(breakable: false)[
#lemma[Each round reduces squared error][
  If the speaker of round $k >= 2$ is perfectly conversation-calibrated at round $k$, then
  $
    T ("MSE"_(k - 1) - "MSE"_k) = sum_(t in T^(>= k)) (p_t^(k - 1) - p_t^k)^2 >= 0.
  $
] <lem-ca-one-round>
]

*Completing the proof.*
Suppose for the sake of contradiction that more than $delta T$ days need more than $K$ rounds to meet the $eps$ threshold. On each of these days, the predictions differed by more than $eps$ at every round $k = 2, ..., K$, as otherwise, the conversation would have ended.

Fix any such round $k$. By Lemma 2, we have:
$
  "MSE"_(k-1) - "MSE"_k = 1 / T sum_(t in T^(>= k)) (p_t^k - p_t^(k - 1))^2 > delta eps^2
$
As more than $delta T$ terms exceed $eps^2$, and all other terms are nonnegative.

Summing over the $K - 1$ rounds, we obtain:
$
  "MSE"_1 - "MSE"_K > (K - 1) delta eps^2 >= 1
$
Where the last inequality follows from the definition $K >= 1 + 1 / (delta eps^2)$.

However, this is impossible, as $"MSE"_1 <= 1$ (as shown earlier) and $"MSE"_K >= 0$ (as all terms are nonnegative). Therefore, at most $delta T$ days need more than $K$ rounds, as claimed.

Informally, each round in which at least a $delta$ fraction of the days remain in conversation after that round removes at least $eps^2 delta$ from the MSE, which starts at most at $1$ and never becomes negative. So there can be at most about $1 \/ (eps^2 delta)$ such rounds.

#lec_bibliography("meta/refs.bib")
