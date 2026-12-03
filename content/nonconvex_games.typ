#import "meta/gabri_notes.typ": *
#show: gabri_notes.with(
  lec_num: 17,
  date: [Thu, Nov 12, 2026],
  title: "Nonconvex games",
  instructor: [Weiqiang Zheng],
)

= Local Nash and local $Phi$-equilibria <sec-l17-local-definitions>

Let two players each choose a position on the interval $[0,1]$. If Player 1 chooses $x_1$ and Player 2 chooses $x_2$, their payoffs are
$
  u_(1)(x_1,x_2) &= (x_1-x_2)^2, \
  u_(2)(x_1,x_2) &= -(x_1-x_2)^2.
$
Both players want a higher payoff. Player 1 earns more when the positions are farther apart. Player 2 earns more when they are closer together, with a highest possible payoff of zero when the positions coincide.

Take the _action profile_ $(x_1,x_2)=(0.5,0.3)$. This pair records one choice for each player. The distance between them is $0.2$, so Player 1 earns $0.2^2=0.04$ and Player 2 earns $-0.04$. If Player 1 moves to $0.7$ while Player 2 stays at $0.3$, the new profile is $(0.7,0.3)$. This is a _unilateral deviation_. Only Player 1 changed their action, although both players' payoffs changed.

== Local Nash equilibrium <sec-l17-local-nash-definition>

Write $vx^star$ for the profile we want to test, $cX_i$ for player $i$'s feasible actions, and $vx_(-i)^star$ for the other players' actions. A local Nash equilibrium compares each player's current payoff with what they could earn by moving a short distance on their own.

#definition[Local Nash equilibrium][
  Fix a radius $delta>0$ and a payoff tolerance $epsilon.alt>=0$. A profile $vx^star$ is an _$(epsilon.alt,delta)$-local Nash equilibrium_ if, for every player $i$ and every $z in cX_i$ with $norm(z-vx_i^star)<=delta$,
  $
    u_(i)(z,vx_(-i)^star) - u_(i)(vx^star) <= epsilon.alt.
  $
] <def-l17-local-nash>

The first payoff is what player $i$ would earn after switching to $z$. Subtracting their current payoff gives the gain from that move. The radius $delta$ is measured in units of action, and $epsilon.alt$ is measured in units of payoff. An _exact local Nash equilibrium_ satisfies the condition with $epsilon.alt=0$ for some positive radius.

In the distance game, take $vx^star=(0.5,0.3)$, $delta=0.2$, and $epsilon.alt=0.04$. For Player 1, the proposed move to $z=0.7$ is allowed because $abs(0.7-0.5)=0.2$. Their payoff increases from $0.04$ to $(0.7-0.3)^2=0.16$. Substituting into the definition gives
$
  u_(1)(0.7,0.3)-u_(1)(0.5,0.3) = 0.16-0.04 = 0.12.
$
Since $0.12>0.04$, this one move rules out the profile. At $(0.5,0.7)$ Player 1 can earn the same gain by moving left to $0.3$. The profitable direction depends on where Player 2 is.

At $(0.5,0.5)$, the same test succeeds. A move of $h$ by Player 1 gains $h^2$. A move of $h$ by Player 2 gains $-h^2$. Since $abs(h)<=0.2$, neither player can gain more than $0.04$. The midpoint is therefore a $(0.04,0.2)$-local Nash equilibrium.

== Local $Phi$-equilibrium <sec-l17-local-phi-definition>

Now let $r$ assign probability $1/2$ to $(0.5,0.3)$ and probability $1/2$ to $(0.5,0.7)$. After a profile is drawn, each player privately receives their own position as a recommendation. Player 1 hears “play $0.5$” in both cases. Player 2 hears either “play $0.3$” or “play $0.7$.” A player can use their own recommendation to decide how to move.

#definition[Local $Phi$-equilibrium][
  Let $r$ be a joint distribution on action profiles. For each player $i$, let $Phi_(i)(delta)$ contain all measurable rules $phi.alt_i:cX_i->cX_i$ such that
  $
    norm(phi.alt_(i)(z)-z)<=delta quad "for every" z in cX_i.
  $
  The distribution $r$ is an _$(epsilon.alt,delta)$-$Phi$-equilibrium_ if, for every player $i$ and every $phi.alt_i in Phi_(i)(delta)$,
  $
    EE_(vx ~ r) [u_(i)(phi.alt_(i)(vx_i), vx_(-i)) - u_(i)(vx)] <= epsilon.alt.
  $
] <def-l17-local-phi>

Here $z$ is a recommendation, $phi.alt_(i)(z)$ is what the player would do upon receiving it, and $Phi_(i)(delta)$ collects their allowed rules. The first inequality keeps every move within the radius. In the second, compare using the rule with following the recommendation on the _same draw_, holding everyone else's actions fixed. Average those gains using the probabilities in $r$. For $r$ to be an equilibrium, even the best allowed rule can gain at most $epsilon.alt$ on average. At $epsilon.alt=0$, any rule with positive expected gain rules out equilibrium #citep(<cai2024tractable>, [Definition 1]).

*Player 1.* Consider the rule “move to $0.7$ when told $0.5$ and follow any other recommendation.” When Player 2 is at $0.3$, that move gains $0.12$, as we just calculated. When Player 2 is at $0.7$, it puts the two players together, so Player 1's payoff falls from $0.04$ to zero. The same rule on the two equally likely draws gains, on average,
$
  1/2 (0.12) + 1/2 (-0.04) = 0.04.
$
To check _every_ rule, write $0.5+h$ for the action it assigns to $0.5$, where $abs(h)<=0.2$. The rule must use the same $h$ on both draws. The gains are $(0.2+h)^2-0.04$ and $(-0.2+h)^2-0.04$. Averaging gives
$
  1/2 (h^2+0.4h) + 1/2 (h^2-0.4h) = h^2 <= 0.04.
$

*Player 2.* Either recommendation starts $0.2$ away from Player 1 at $0.5$. From $0.3$ the best move is right to $0.5$, and from $0.7$ it is left to $0.5$. Moving a distance $t$ toward $0.5$ leaves a gap of $0.2-t$. Player 2's gain is $0.04-(0.2-t)^2=0.4t-t^2$, the curve in the right panel below. At $t=0.2$ the positions coincide and Player 2's payoff rises from $-0.04$ to zero. This achieves the largest possible gain, $0.04$.

Both players' best rules gain $0.04$, so $r$ is a $(0.04,0.2)$-$Phi$-equilibrium. Each of its two profiles failed the local Nash test at the same tolerance. Player 1 could choose the profitable direction at either fixed profile, but receives the same recommendation at both. If $r$ assigns probability one to a single profile, every nearby move at that profile can be chosen by a rule, and the two tests agree.

#figure(
  context {
    let ink = rgb("#252c32")
    let grid-color = rgb("#d4dbe1")
    let solid = 1.5pt + rgb("#175c89")
    let dashed = (paint: rgb("#a34222"), thickness: 1.5pt, dash: "dashed")
    let dotted = (paint: ink, thickness: 1.7pt, dash: "dotted", cap: "round")
    let width = 181pt
    let px(move) = 28pt + (move + 0.2) / 0.4 * 143pt
    let py(gain) = 23pt + (0.12 - gain) / 0.24 * 99pt
    let segment(x1, y1, x2, y2, pen) = place(top + left,
      line(start: (x1, y1), end: (x2, y2), stroke: pen))
    let label(x, y, w, body, position: left, weight: "regular", size: 8pt) = place(top + left, dx: x, dy: y, box(width: w, {
        set align(position)
        text(size: size, weight: weight, body)
      }))
    // The three exact Bézier control ordinates for q·s² + a·s on [-0.2, 0.2].
    let gain-curve(q, a, pen) = place(top + left, curve(
      curve.move((px(-0.2), py(0.04*q - 0.2*a))),
      curve.quad((px(0), py(-0.04*q)), (px(0.2), py(0.04*q + 0.2*a))),
      stroke: pen,
    ))
    let key(y, pen, body) = {
      segment(12pt, y+3pt, 26pt, y+3pt, pen)
      label(31pt, y, 148pt, body)
    }
    let panel(player) = box(width: width, height: 189pt, {
      set text(font: "Source Sans 3", fill: ink)
      label(0pt, 0pt, width, "Player " + str(player) + "’s payoff gain", weight: "bold", size: 10pt)
      for (g, tick) in ((-0.12,"−0.12"),(-0.08,"−0.08"),(-0.04,"−0.04"),
                         (0,"0"),(0.04,"0.04"),(0.08,"0.08"),(0.12,"0.12")) {
        segment(px(-0.2), py(g), px(0.2), py(g), if g==0 {0.7pt + ink} else {0.35pt + grid-color})
        label(0pt, py(g)-2.8pt, 24pt, tick, position: right)
      }
      segment(px(-0.2), py(-0.12), px(-0.2), py(0.12), 0.5pt + ink)
      segment(px(0), py(-0.12), px(0), py(0.12), (paint: grid-color, thickness: 0.5pt, dash: "dashed"))
      for (h, tick) in ((-0.2,"−0.2"),(-0.1,"−0.1"),(0,"0"),(0.1,"0.1"),(0.2,"0.2")) {
        segment(px(h), py(-0.12), px(h), py(-0.12)+2pt, 0.5pt + ink)
        label(px(h)-10pt, 126pt, 20pt, tick, position: center)
      }
      if player == 1 {
        gain-curve(1, 0.4, solid)
        gain-curve(1, -0.4, dashed)
        gain-curve(1, 0, dotted)
        label(20pt, 140pt, 158pt, "Move h (right is positive)", position: center, weight: "bold")
        key(155pt, solid, "Player 2 at 0.3     h² + 0.4h")
        key(166pt, dashed, "Player 2 at 0.7     h² − 0.4h")
        key(177pt, dotted, "Expected gain     h²")
      } else {
        gain-curve(-1, 0.4, solid)
        place(top+left, dx: px(0.2)-2.4pt, dy: py(0.04)-2.4pt,
          circle(radius: 2.4pt, fill: rgb("#175c89")))
        segment(px(0.2)-6pt, py(0.04)-9pt, px(0.2)-1.5pt, py(0.04)-2pt, 0.55pt + ink)
        label(81pt, py(0.04)-18pt, 82pt, "Maximum gain 0.04", position: right, weight: "bold")
        label(20pt, 140pt, 158pt, "Move t (toward 0.5 is positive)", position: center, weight: "bold")
        key(155pt, solid, "Both starting positions     0.4t − t²")
      }
    })
    if target() == "html" {
      let description = (
        "Player 1 always receives 0.5 and makes the same signed move h on both draws. The two conditional gains are h squared plus or minus 0.4h. Their average is h squared, attaining 0.04 at either endpoint.",
        "Player 2 moves t toward 0.5 from either starting position. Both payoff gains equal 0.4t minus t squared. The best gain is 0.04 for t equal to 0.2.",
      )
      html.elem("div", attrs: (style: "display:flex;flex-wrap:wrap;justify-content:center;gap:0.75em;"), {
        for i in (1,2) {
          html.elem("span", attrs: (class: "lecture-image", role: "img", "aria-label": description.at(i - 1)),
            html.frame(panel(i)))
        }
      })
    } else {
      grid(columns: (width,width), gutter: 10pt, panel(1), panel(2))
    }
  },
  caption: [The left panel shows the gain from moving $h$ to the right ($h<0$ means left). Blue gives Player 1's gain when Player 2 is at $0.3$, dashed red when Player 2 is at $0.7$, and the dotted curve is their average. In the right panel, $t$ measures Player 2's move toward $0.5$. Both starting positions give the same gain.],
) <fig-l17-local-gains>

== The role of smoothness <sec-l17-local-curvature>

On a convex action set, suppose player $i$'s gradient in their own action is $L$-Lipschitz. For a feasible move $h=z-vx_i$ of length at most $delta$, smoothness bounds the error in the gain predicted by the gradient.
$
  abs(u_(i)(z,vx_(-i))-u_(i)(vx)-ip(nabla_(vx_i) u_(i)(vx),h))
    <= L/2 norm(h)^2 <= L delta^2/2.
$
In the example, Player 1's actual gain is $2(x_1-x_2)h+h^2$. The first term is the gradient prediction. The error is exactly $h^2$, which can reach $0.04$ because $L=2$ and $delta=0.2$. Under the two equally likely recommendations, the linear terms cancel. Looking only at the gradient would predict zero expected gain and miss the improvement of $0.04$.

If $epsilon.alt>L delta^2/2$, a rule whose expected linear gain is at most $epsilon.alt-L delta^2/2$ also meets the payoff tolerance. Below that scale, even zero linear gain cannot certify the desired accuracy. Above the bound, Cai et al. give efficient algorithms for specific families of rules. One such family shifts each recommendation by a fixed vector and projects the result back into the feasible set. With all measurable local rules and sufficiently small tolerance, computing an equilibrium can be #NP\-hard even for one player #citep(<cai2024tractable>, [Section 4 and Theorem 7]).

For a single profile, Daskalakis et al. show that finding an approximate local min–max equilibrium in a smooth two-player zero-sum game with joint linear constraints can be #PPAD\-complete even when existence is guaranteed #citep(<daskalakis2021complexity>, [Theorems 4.3–4.4]).

= Bibliography
#lec_bibliography("meta/refs.bib", title: none)

#changelog[
  - 2026-12-03: Alfredo Celedon contributed to “Local Nash equilibrium,” “Local $Phi$-equilibrium,” and “The role of smoothness.” The distance game's squared-distance payoff for Player 1 and negative squared-distance payoff for Player 2 were obtained from #link("https://www.mit.edu/~6.7980/slides/L17_nonconvex_games.pdf#page=2")[Weiqiang Zheng's Lecture 17 slides, p. 2]. ChatGPT assisted with drafting the structure, checking the calculations and references, and preparing the Typst source.
]
