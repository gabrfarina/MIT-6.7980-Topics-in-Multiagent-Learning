// Standalone preview header. Omit it when assembling Lecture 15.
// In the assembled lecture, link the ECE definition, sign tests, and
// multicalibration bound to <def-l15-ece>, <ex-multicalibration-ece>,
// and <thm-noregret-mc>, respectively.
#import "meta/gabri_notes.typ": *
#show: gabri_notes.with(
  lec_num: 15,
  date: [Tue, Nov 3, 2026],
  title: "Forecasting and calibration",
  instructor: [Prof. Gabriele Farina (`gfarina@mit.edu`)],
)

= From multicalibration to realized ECE <sec-calibration-realized-ece>

In the multicalibration algorithm, Nature sees the distribution $D_t$ and
chooses the outcome $y_t$ before seeing the sampled forecast $p_t$. The
algorithm's guarantee averages each round's residual over $D_t$. When we score
the resulting forecast record, we instead place each residual in the bucket
of the forecast that was actually drawn. We can quantify the difference
between the two scores.

Suppose $y_t in {0,1}$ and all forecast distributions are supported on a fixed
grid $Q subset.eq [0,1]$ of size $K$. Let $D_t(q)$ denote the probability of
drawing $q$ and $bb(1)_{p_t=q}$ the indicator that it was drawn. Define
$
  "ECE"_T := 1/T sum_(q in Q)
    abs(sum_(t=1)^T bb(1)_{p_t=q} (y_t-q)),
  quad
  tilde("ECE")_T := 1/T sum_(q in Q)
    abs(sum_(t=1)^T D_t(q)(y_t-q)).
$
For the sign tests from the multicalibration section, $tilde("ECE")_T$ is the
worst cumulative multicalibration error divided by $T$. Each sign is chosen
to match the sign of its bucket's cumulative residual.

#example[Two rounds of rain forecasts][
  Let $D_1$ assign probabilities $3/4$ and $1/4$ to forecasts $1/4$ and
  $3/4$, respectively, and let $D_2$ reverse these probabilities. Suppose
  Nature chooses $y_1=0$ and $y_2=1$.
  The two terms in the distribution-averaged residual for forecast $1/4$
  are $-3/16$ and $3/16$. The terms for forecast $3/4$ also cancel, so
  $tilde("ECE")_2 = 0$. If the sampled forecasts are $p_1=1/4$ and $p_2=3/4$,
  each bucket has one observation and an absolute error of $1/4$, giving
  $"ECE"_2=1/4$.
] <ex-calibration-ece-two-rounds>

#lemma[Sampling error on a finite grid][
  Under the private-draw protocol,
  $
    EE[abs("ECE"_T-tilde("ECE")_T)] <= sqrt(K/T).
  $
  Nature can choose $y_t$ using the past rounds and the current $D_t$.
] <lem-calibration-ece-sampling>

#proof[
  Let $Z_t in RR^K$ have coordinates
  $Z_t(q) := bb(1)_{p_t=q}(y_t-q)$. Write $cG_t$ for the information just before
  the forecast draw, including the past, $D_t$, and Nature's committed $y_t$.
  Given this information, $p_t$ has law $D_t$. Thus the conditional mean vector
  $mu_t := EE[Z_t | cG_t]$ has coordinates $mu_t(q)=D_t(q)(y_t-q)$.

  Set $M_t := Z_t-mu_t$. This vector has conditional mean zero. Since $Z_t$
  has at most one nonzero coordinate and its magnitude is at most one,
  $
    EE[norm(M_t)_2^2 | cG_t]
    = EE[norm(Z_t)_2^2 | cG_t] - norm(mu_t)_2^2 <= 1.
  $
  For $s<t$, the increment $M_s$ is known given $cG_t$, so
  $EE[ip(M_s, M_t)]=0$. Expanding the square therefore gives
  $EE[norm(sum_(t=1)^T M_t)_2^2] <= T$.

  The two scores are the $ell_1$ norms of the respective cumulative vectors
  divided by $T$. The reverse triangle inequality and Cauchy--Schwarz give
  $
    EE[abs("ECE"_T-tilde("ECE")_T)]
    <= 1/T EE[norm(sum_(t=1)^T M_t)_1]
    <= sqrt(K)/T sqrt(EE[norm(sum_(t=1)^T M_t)_2^2])
    <= sqrt(K/T).
  $
]

If the learner's external regret is bounded by $R_T$ uniformly over the sign
tests and its EVI tolerance on round $t$ is $epsilon_t$, the Section 5 multicalibration
guarantee #citep(<farina2026multicalibration>, [Theorem 4]) gives $T tilde("ECE")_T <= R_T + sum_(t=1)^T epsilon_t$.
Applying @lem-calibration-ece-sampling yields
$
  EE["ECE"_T] <= frac(R_T + sum_(t=1)^T epsilon_t, T) + sqrt(K/T).
$

// Use the shared lecture bibliography when assembling Lecture 15.
#lec_bibliography("meta/refs.bib")
