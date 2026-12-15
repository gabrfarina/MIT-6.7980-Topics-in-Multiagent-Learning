// Standalone preview header. Omit it when assembling Lecture 15.
#import "meta/gabri_notes.typ": *
#show: gabri_notes.with(
  lec_num: 15,
  date: [Tue, Nov 3, 2026],
  title: "Forecasting and calibration",
  instructor: [Prof. Gabriele Farina (`gfarina@mit.edu`)],
)

// These examples fit after the best-response rule in Section 6.
= Two examples of forecast-based decisions <sec-calibration-decision-examples>

#example[Carrying an umbrella based upon the day of the week][
We again consider the 70-day example from the multicalibration section. Suppose it rains
  on 40 of 50 weekdays and 9 of 20 weekend days. Carrying an umbrella costs $0.6$ and pays $1$ if it rains, so the best response is to carry whenever the
  forecast exceeds $0.6$.

 Best responding to a forecast of $0.7$ every day, which matches the overall rain rate, means carrying the umbrella every day and earning
  $49 - 0.6 dot 70 = 7$. Forecasts of $0.8$ on weekdays and $0.45$ on
  weekends means a best reponse of carrying only on weekdays, for a payoff of $40 - 0.6 dot 50 = 10$.
  The context-aware policy thus improves payoff by $3$.
] <ex-calibration-context-umbrella>

#example[Sampling an action versus playing its mean][

  Let $x in [0,1]$ earn utility $x u$. The two equally likely forecasts $p=-1$ and
  $p=1$ give best responses $x=0$ and $x=1$. With $u=1$, sampling the best responses and always playing their mean $x=1/2$ both earn $1/2$ in expectation.

  Now, we consider the deviation $phi.alt(x)=4x(1-x)$ which sends both sampled endpoints to $0$ and the
  mean to $1$. Its expected gain is $-1/2$ against sampling and $1/2$
  against the mean. Over $T$ repetitions, with $Phi={"id",phi.alt}$,
  #box[$Phi$-regret] is $0$ for sampling and $T/2$ for playing the mean.
] <ex-calibration-nonlinear-mean>
