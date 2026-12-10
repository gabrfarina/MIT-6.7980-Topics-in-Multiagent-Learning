= Bayesian agreement and the motivation for calibration

MIT 6.7980 · Fall 2026 · Lecture 13 · Tasks 2 and 3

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
