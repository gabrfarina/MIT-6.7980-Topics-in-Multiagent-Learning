#import "meta/gabri_notes.typ": *
#show: gabri_notes.with(
  lec_num: 17,
  date: [Thu, Nov 12, 2026],
  title: "Nonconvex games",
  instructor: [Weiqiang Zheng],
)


// Place after the discussion of local Nash and local Phi-equilibria.
#example[Coordinated deviations at a strict Nash equilibrium][
  Let $x, y in [-1, 1]$ be the actions of two players with a common payoff.
  We plot the score
  $
    u(x, y) = 3 x y - x^2 - y^2 + (x^4 + y^4) / 2.
  $
  Since $-4 <= u(x, y) <= 2$, the normalized payoff $(u(x, y) + 4) / 6$
  lies in $[0, 1]$ and preserves the comparisons below. The score is
  smooth and symmetric. Its second derivative in $x$, $-2 + 6 x^2$,
  is positive near $x = 1$, so it is nonconcave in each player's action.

  *One player moves.* At $(0, 0)$, the score is zero. If either player
  moves alone to $t != 0$, the score changes by
  $-t^2 + t^4 / 2 <= -t^2 / 2 < 0$. Thus $(0, 0)$ is a strict Nash
  equilibrium. The point mass at this profile is also an exact local
  $Phi$-equilibrium for every deviation radius, since each rule changes
  only one player's action.

  *Both players move.* At $(t, t)$, the score is $t^2 + t^4 > 0$ for
  any nonzero $t in [-1, 1]$. Every neighborhood of $(0, 0)$ therefore
  contains an outcome that both players strictly prefer.
] <sec-l17-coordinated-deviations>

#figure(
  image(
    "figures/l17_coordinated_deviations/payoff_contours.svg",
    width: 240pt,
    alt: "Shared score contours with two axis arrows from the origin showing losses and a diagonal arrow showing a gain.",
  ),
  caption: [
    The dashed arrows show unilateral moves from the equilibrium that lower
    the shared score. The diagonal arrow shows a joint move that raises it.
  ],
) <fig-l17-coordinated-payoff>

= Bibliography
#lec_bibliography("meta/refs.bib", title: none)