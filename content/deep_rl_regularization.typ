#import "meta/gabri_notes.typ": *
#show: gabri_notes.with(
  lec_num: 9,
  date: [Thu, Oct 15, 2026],
  title: "Multiagent deep RL",
  instructor: [Prof. Gabriele Farina (`gfarina@mit.edu`)],
)

= Self-play and regularization <sec-rl-regularization>

Choosing a policy representation and a gradient estimator does not settle
whether self-play converges. Each player's objective changes as the opponent
learns. Even with exact gradients, the current strategies can keep moving
without approaching equilibrium.

== Exact gradients need not converge <sec-rl-cycling>

#example[Matching pennies][
  The row player receives $+1$ when the actions match and $-1$ otherwise;
  the column player receives the opposite payoff. If $p,q$ are their
  probabilities of choosing the first action, the expected row payoff is
  $u(p,q)=(2p-1)(2q-1)$. The unique Nash equilibrium is $p=q=1/2$.

  Consider simultaneous gradient ascent and descent in the scalar coordinates
  $p,q$ with step size $eta>0$. As long as both updates remain in $[0,1]$,
  $ p^+ = p + eta(4q-2), quad q^+ = q - eta(4p-2). $
  With $x=p-1/2$ and $y=q-1/2$ this reads $x^+ = x+4eta y$, $y^+ = y-4eta x$, so
  $ (x^+)^2+(y^+)^2 = (1+16eta^2)(x^2+y^2). $
  In continuous time, trajectories that start close to the equilibrium are
  circles around it: the strategies cycle forever. With a positive step
  size, every such update from a nonequilibrium point instead moves farther
  from the equilibrium.
] <ex-rl-cycling>

The
#lecture-link("learning_intro", <thm-regret-gap>)[no-regret self-play guarantee]
concerns average strategies, whereas
#lecture-link("learning2", <sec-optimism>)[optimistic updates] can give
convergence of the current strategies. Here we study regularization.

== KL regularization and MMD <sec-rl-kl-objective>

Return to a finite matrix game with strategies $vp in Delta^m$ and
$vq in Delta^n$, where $Delta^k$ denotes distributions over $k$ actions.
The row payoff is $vp^top matU vq$. Fix reference distributions
$vrho_1,vrho_2$ with every coordinate positive.
#block(breakable: false)[
  Define the Kullback--Leibler divergence using natural logarithms and $0 log 0=0$:
  $ upright("KL")(vp || vrho_1) = sum_(a=1)^m p_a log(p_a/rho_(1,a)). $
]
For a weight $alpha>0$, the row player maximizes and the column player
minimizes the regularized payoff
#set math.equation(numbering: "(1)")
$ L_(alpha)(vp,vq) := vp^top matU vq
    -alpha upright("KL")(vp || vrho_1)
    +alpha upright("KL")(vq || vrho_2). $ <eq-rl-kl-game>
#set math.equation(numbering: none)

For uniform references,
$upright("KL")(vp || vrho_1)=log m+H(vp)$, where
$H(vp)=sum_a p_a log p_a$ is negative entropy. So, up to a constant, each
player's own utility gains $alpha$ times the entropy of its strategy, which
rewards keeping the strategy spread out. The regularized payoff is strictly
concave in $vp$ and strictly convex in $vq$, and has a unique saddle point.

Magnetic mirror descent (MMD) adds a reference penalty to the
#lecture-link("learning1", <sec-omd-mwu>)[entropy-based mirror-descent update]
#citep(<Sokota23:MMD>). Starting from full-support strategies, the row player computes
#set math.equation(numbering: "(1)")
$ vp^((t+1)) = argmax_(vp in Delta^m) {
  vp^top matU vq^((t)) - alpha upright("KL")(vp || vrho_1)
  - eta^(-1) upright("KL")(vp || vp^((t)))
}. $ <eq-rl-mmd-prox>
#set math.equation(numbering: none)
The two KL terms do different jobs. The first is the penalty in
(@eq-rl-kl-game), so it changes the game being solved. The second only limits
how far one step moves, as in ordinary mirror descent. The column player
minimizes the row payoff plus its own two KL penalties, and both players
use the old opponent strategy, so the updates are simultaneous.

Solving (@eq-rl-mmd-prox) in closed form gives
$ p^((t+1))_a prop (p^((t))_a dot rho_(1,a)^(eta alpha) dot e^(eta (matU vq^((t)))_a))^(1/(1+eta alpha)). $
With $alpha=0$ this is multiplicative weights. With $alpha>0$, the new
strategy is the normalized geometric mean of the multiplicative-weights
strategy and the fixed reference $vrho_1$, with weight
$(eta alpha)/(1+eta alpha)$ on the reference.
For an exact-feedback matrix game, fixed $alpha>0$ and
$0<eta<=alpha/M^2$, where $M=max_(a,b)|matU_(a,b)|>0$, guarantee convergence
to the regularized saddle point #citep(<Sokota23:MMD>, [Theorem 3.4]).

== Convergence to which equilibrium? <sec-rl-regularization-bias>

To measure progress in the original game, use its Nash gap $gamma(vp,vq)$:
the sum of the two players' best-response gains. It is zero exactly at Nash
equilibrium. For matching pennies,
$ gamma(vp,vq)=|2p-1|+|2q-1|. $ <eq-rl-nash-gap>

#example[A small residual, but a nonzero Nash gap][
  Use matching pennies with $vrho_1=vrho_2=(0.8,0.2)$, $alpha=0.3$, and
  $eta=0.1$, starting from $p=0.8,q=0.35$. After $1000$ simultaneous MMD
  steps, the first-action probabilities are $p approx 0.624$ and $q approx 0.434$.
  The regularized residual, the largest absolute partial derivative of
  $L_alpha$, is then below $10^(-10)$ (dashed curve in @fig-rl-mmd-bias),
  while the original Nash gap is still $gamma(vp,vq) approx 0.380$ (solid
  curve). The update has nearly solved the regularized game, whose
  equilibrium differs from the original game's.
] <ex-rl-fixed-magnet>

#figure(
  image("figures/deep_rl_regularization/mmd_bias.svg", width: 100%,
    alt: "MMD approaches a regularized limit away from the Nash equilibrium. The original Nash gap stays near 0.38 while the regularized residual approaches zero."),
  caption: [Matching pennies from the
    #link("https://www.mit.edu/~6.7980/slides/L09_deep_rl.html#rl-regularization")[lecture slides].
    Residual: the largest absolute partial derivative of $L_alpha$ in $p,q$,
    plotted on a logarithmic scale.],
) <fig-rl-mmd-bias>

The regularization weight controls this bias. Let $(vp_alpha,vq_alpha)$ be the
regularized equilibrium. Since $vp_alpha$ maximizes $L_(alpha)(dot,vq_alpha)$,
every $vp'$ satisfies
$ vp'^top matU vq_alpha - vp_alpha^top matU vq_alpha
  <= alpha(upright("KL")(vp' || vrho_1) - upright("KL")(vp_alpha || vrho_1))
  <= alpha log 1/(min_a rho_(1,a)), $
because KL is nonnegative and, being convex, is largest at a pure strategy.
The same argument for the column player, added to this one, gives
$ gamma(vp_alpha,vq_alpha) <= alpha(
      log 1/(min_a rho_(1,a)) + log 1/(min_b rho_(2,b))). $
Uniform references give $alpha(log m+log n)$.

With fixed full-support references, this bound vanishes as $alpha -> 0$.
It holds at the regularized equilibrium, so the error in solving each
regularized game must shrink together with $alpha$. The guarantee above
also weakens as $alpha$ shrinks, because its step size is capped at
$alpha/M^2$.

#paragraph-marker() *How much entropy regularization?*~~

Across five games, Rudolph et al.
#citep(<Rudolph26:Reevaluating>, [Figure 7 and Appendix E]) found the lowest
mean exploitability at entropy coefficients $0.05$--$0.2$, pooling MMD, PPO,
and PPG. Surveyed PPO defaults ranged from $0$ to $0.01$.
A coefficient only has meaning relative to the payoff scale: in the matrix
game, doubling every payoff and doubling $alpha$ leaves the regularized
equilibrium unchanged. The reported PPO coefficients were measured with
advantage normalization, so they are relative to normalized advantages, not
raw payoffs.

#lec_bibliography("meta/refs.bib")
