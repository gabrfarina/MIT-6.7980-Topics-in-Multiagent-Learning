#import "meta/gabri_notes.typ": *
#import "meta/note-status.typ": note-status
#show: gabri_notes.with(
  lec_num: 19,
  date: [Thu, Nov 19, 2026],
  title: "PPAD-hardness of Nash equilibrium",
  instructor: [Prof. Constantinos Daskalakis (`costis@mit.edu`)],
)

#note-status[Lecture note unfinished - work in progress.]

// HTML cell padding and math fonts need more room for labels such as x = 0.
#let payoff-table-columns() = {
  let width = if target() == "html" { 2cm } else { 1.3cm }
  (width, width, width)
}


We continue the discussion from #lecture-link("tfnp", none)[] by giving a glimpse of how the PPAD-hardness of finding $eps$-approximate Nash equilibria was shown by #citet(<dgp09>).

The proof can be broken down into two main steps:
- Reduction from #lecture-link("tfnp", <sec-end-of-line>)[End-of-Line] to (approximate) Brouwer.
- Reduction from (approximate) Brouwer to (approximate) Nash equilibria.

For the path embedding in the first step, see #ref(<sec-cube-paths>, supplement: [Appendix]). Extending the paths to a continuous map requires a further interpolation construction. The second step is more involved and requires a careful construction of a reduction from Brouwer to Nash equilibria. This is the part we will focus on in this lecture.

The key idea is the following: in the reduction from #smallcaps[End-of-the-line] to Brouwer, we define a continuous function $f$ for which we need to find an approximate fixed point. We now need to construct a game such that every sufficiently accurate approximate Nash equilibrium can be decoded into an approximate fixed point of $f$. The issue is that it is not clear how we can have games "compute" functions. Can we construct games in such a way that their behavior at Nash equilibria can be seen as "computing something"? The answer is positive, as we see next.

= Generalized circuits and approximation <sec-generalized-circuits>

We show that given a function represented as an _arithmetic circuit_, it is possible to construct a game whose Nash equilibria correspond to computing a fixed point of the function. This is the key idea behind the reduction from Brouwer to Nash equilibria.

In particular, we will restrict our attention to functions constructed through circuits that are composed of the following:
- Variable nodes $v_1, ..., v_n$;
- Gate nodes $g_1, ..., g_m$ of six possible types:
  #table(
    columns: (2.65cm, 4cm, 1fr),
    align: (horizon + left, horizon + center, horizon + left),
    inset: (x: 2mm, y: 2.5mm),
    stroke: .2mm,
    table.header[*Gate*][*Symbol*][*Input-output relationship*],
    [Assignment],
    [#image("figures/ppad_completeness/gate_assignment.svg", width: 3cm, alt: "Assignment gate.")],
    [$y = x_1$],

    [Constant], [#image("figures/ppad_completeness/gate_constant.svg", width: 3cm, alt: "Constant gate.")], [$y=a$],
    [Addition],
    [#image("figures/ppad_completeness/gate_addition.svg", width: 3cm, alt: "Addition gate.")],
    [$y=min{1, x_1+x_2}$],

    [Subtraction],
    [#image("figures/ppad_completeness/gate_subtraction.svg", width: 3cm, alt: "Subtraction gate.")],
    [$y=max{0, x_1-x_2}$],

    [Scaling],
    [#image("figures/ppad_completeness/gate_multiplication.svg", width: 3cm, alt: "Multiplication gate.")],
    [$y=max{0,min{1, a dot x_1}}$],

    [Comparison],
    [#image("figures/ppad_completeness/gate_comparison.svg", width: 3cm, alt: "Comparison gate.")],
    [$y=display(
        cases(
          1\, qquad& "if" x_1 > x_2,
          0\, & "if" x_1<x_2, "any"\, & "if" x_1 = x_2.
        )
      )$

      When the inputs are equal, this gate does not restrict the output.
    ],
  )
- Each constant $a$ is rational and lies in $[0,1]$. Scaling multiplies by this constant; multiplication of two variable inputs is not one of the permitted gates.
- Directed edges connecting variables to gates and gates to variables (loops are allowed);
- Variable nodes have in-degree 1; gates have 0, 1, or 2 inputs depending on type as above; gates & nodes have arbitrary fanout.

The table gives ideal gate relations. To state a finite search problem appropriate for approximate Nash, fix a rational tolerance $delta in (0,1/4)$.

#definition[Approximate generalized-circuit problem][
  Find a rational assignment $v_1,...,v_n in [0,1]$ such that each assignment, constant, addition, subtraction, and scaling gate has output within $delta$ of the value in the table. A comparison gate must satisfy
  $ x_1 > x_2+delta ==> y >= 1-delta, quad x_1 < x_2-delta ==> y <= delta. $
  If $|x_1-x_2| <= delta$, any output in $[0,1]$ is allowed. Cyclic wiring is permitted; this is a simultaneous constraint problem, rather than an acyclic circuit evaluation.
]

#example[
  In the diagram below, the exact relations force $a=b=c=1/2$; with positive tolerance, assignments need only satisfy the approximate relations.
  #figure[
    #image(
      "figures/ppad_completeness/circuit.svg",
      width: 6cm,
      alt: "A cyclic arithmetic circuit containing a one-half constant, a comparison gate, and an assignment gate.",
    )
  ]
]

#theorem[Generalized-circuit hardness #citep(<chen2009settling>)][
  Approximate generalized circuits always have a solution. For sufficiently small inverse-polynomial tolerance in the circuit encoding size, finding such a solution is PPAD-complete.
]

#proofsketch[
  Replace each comparison by a continuous ramp: output $0$ when $x_1-x_2 <= -delta/2$, output $1$ when $x_1-x_2 >= delta/2$, and interpolate linearly between. All other gates already give continuous maps into $[0,1]$. Updating every output coordinate defines a continuous self-map of $[0,1]^n$, which has a fixed point by #lecture-link("brouwer", <sec-brouwer-general>)[Brouwer's theorem]. Rounding this fixed point to a sufficiently fine rational grid preserves the displayed $delta$ constraints: the arithmetic gates are Lipschitz, and comparisons have a margin between the ramp's transition and the required thresholds. Polynomially many bits suffice. For the hardness direction, see #ref(<sec-discrete-circuit>, supplement: [Appendix]).
]

The restriction to rational-constant scaling matters. Allowing arbitrary variable multiplication changes the exact fixed-point problem to an algebraic one; exact multiplayer Nash is associated with FIXP #citep(<etessami2010fixedpoints>). The statement above explicitly concerns approximate solutions.

= From gates to games

It is possible to convert an approximate generalized-circuit instance into an approximate Nash equilibrium computation problem in a _multiplayer game_. (The game can also be
converted into a two-player #citep(<chen2009settling>) or three-player game #citep(<dgp09>), but we do not show how in this lecture).

The idea is to use _gadgets_: constructions that simulate the behavior of the gates in the circuit. We first prove their exact equilibrium behavior to expose the mechanism. A full approximation reduction must also bound the error of each gadget, normalize payoffs, and choose the Nash tolerance as a function of the circuit tolerance.

== Addition gate

Consider any game that contains the following interaction between four players $x, y, z, w$, each of which has two actions, denoted ${0,1}$. With a slight abuse of notation, we will call $x,y,z,w$ the probability of playing action $1$; hence, $x, y, z, w in [0,1].$

#example[Addition gadget game][
  Consider any game that contains as a substructure the gadget shown in the diagram below, and payoffs set as follows.

  #figure(
    caption: [Addition gadget game. The dashed blue edges denote possible edges in the game, which do not affect the result in @thm-gadget-addition.],
  )[
    #image(
      "figures/ppad_completeness/addition_gadget.svg",
      width: 4cm,
      alt: "Addition gadget: input players x and y influence w, and w and the output player z influence each other.",
    )
  ]

  #block(width: 100%, breakable: false)[
    #paragraph-marker(shape: "triangle-right") _Payoffs of player $w$._~ The payoff of player $w$ is defined as follows.
    If $w$ plays $0$, her payoff does not depend on $z$'s strategy, but only on $x$ and $y$, according to the payoff table
    #align(center)[#context table(
      columns: payoff-table-columns(),
      align: center,
      fill: none,
      stroke: .2mm,
      [     ], [$y=0$], [$y=1$],
      [$x=0$], [$0$], [$1$],
      [$x=1$], [$1$], [$2$],
    )]
  ]

  #block(width: 100%, breakable: false)[
    If $w$ plays $1$, her payoff does not depend on $x$ and $y$'s strategy and depends on $z$'s according to the table
    #align(center)[#context table(
      columns: payoff-table-columns(),
      align: center,
      fill: none,
      stroke: .2mm,
      [], [$z=0$], [$z=1$],
      [], [$0$], [$1$],
    )]
  ]

  #block(width: 100%, breakable: false)[
    #paragraph-marker(shape: "triangle-right") _Payoffs of player $z$._~ The payoff of player $z$ is defined according to the table
    #align(center)[#context table(
      columns: payoff-table-columns(),
      align: center,
      fill: none,
      stroke: .2mm,
      [     ], [$z=0$], [$z=1$],
      [$w=0$], [$1\/2$], [$1$],
      [$w=1$], [$1\/2$], [$0$],
    )]
  ]

  #paragraph-marker(shape: "triangle-right") _Other payoffs and considerations_.~~
  The utilities of players $x$ and $y$ are independent of the strategies of $w$ and $z$.
  Player $w$ does not affect other players in the game.
]

#theorem[
  In all Nash equilibria of the game, $z = min{x + y, 1}$.
] <thm-gadget-addition>
#proof[
  Suppose that $z < min{x + y, 1}.$ Then, $z < x + y$. But then $w$ will deterministically play $w=0$, which will force $z$ to play $z=1$. This is a contradiction, since by hypothesis $z < min{x+y,1}$, which implies $z < 1$.

  Suppose now that $z > min{x+y,1}.$ In this case, $min{x+y,1} != 1$, as otherwise this would imply $z > 1$ which is impossible. Thus, $z > x + y.$ This implies $w = 1$ and hence $z = 0$, which is again impossible since $z > x + y$, which implies $z > 0$.

  The only remaining possibility is therefore $z = min{x+y,1},$ as we wanted to show.
]

== Comparison gate

For input players with action-$1$ probabilities $x,y$, give an output player $z$ payoff equal to the input action of $x$ when she plays $1$, and equal to the input action of $y$ when she plays $0$. Her expected payoff difference between the two actions is $x-y$. Therefore, in an exact equilibrium, $z=1$ if $x>y$, $z=0$ if $x<y$, and any mixture is allowed at a tie.

This also illustrates why approximate comparisons need a gap. In an $epsilon.alt$-Nash equilibrium, if $x-y>delta$, then playing action $0$ with probability $1-z$ incurs deviation gain $(1-z)(x-y)$, so $1-z <= epsilon.alt/delta$. Taking $epsilon.alt <= delta^2$ enforces $z >= 1-delta$. The case $y-x>delta$ is symmetric.

These local arguments explain the gate simulation. They do not by themselves prove the full hardness theorem: composing all gadgets while preserving their incentives, controlling approximation errors, and converting the graphical construction to a fixed number of players require the remaining reductions in the cited papers. In the full reduction, the #lecture-link("tfnp", <sec-search-reductions>)[search-reduction decoder] takes any sufficiently accurate approximate Nash equilibrium and reads each wire player’s probability of playing $1$ as the value of that circuit variable.

#lec_bibliography("meta/refs.bib")

#context if target() != "html" { pagebreak(weak: true) }
#appendix[
  = Embedding End-of-Line in the hypercube <sec-cube-paths>

  Encode an $n$-bit End-of-Line vertex $u$ by $(u,u,0)$ in a cube of dimension $2n+1$. Replace each edge $u -> v$ by a route that first writes $v$ into the second register, then copies it into the first #citep(<rubinstein2017hardness>, [§4.1.2]):
  $ (u,u,0) -> ... -> (u,v,0) -> (u,v,1) -> ... -> (v,v,1) -> (v,v,0). $
  In each dotted segment, flip the differing bits in increasing order. The control bit separates the two phases, and each step changes one coordinate.

  In phase $0$, the first register identifies the tail and hence its only possible outgoing edge. In phase $1$, the second register identifies the head and hence its only possible incoming edge. This both prevents unintended intersections and gives a local test for route membership. Use $S$ or $P$ to recover the candidate edge, check that the two circuits agree and the edge is not a self-loop, then replay at most $2n+2$ steps. At $(v,v,0)$ check both incident edge candidates. Unused vertices are isolated.

  Every route interior has one incoming and one outgoing edge. The degrees at $(v,v,0)$ are those at $v$, so an embedded endpoint decodes by reading either register. Extending these routes to a continuous displacement field is a separate step #citep(<rubinstein2017hardness>, [§4.1.3]).

  = From discrete Brouwer to a generalized circuit <sec-discrete-circuit>

  In the PPAD-hard grid problem of Chen, Deng, and Teng, a Boolean circuit $C$ colors ${0,...,7}^n$ with displacements $ve_1,...,ve_n,-vone$ #citep(<chen2009settling>, [preprint, §§4, 7–8]). On the boundary, use $ve_i$ for the largest index with coordinate zero, or $-vone$ if there is no zero coordinate. The goal is to find one vertex of each color in a single unit grid cube. The idea is to force nearby displacements to nearly cancel. Each positive coordinate direction must balance the negative color in that coordinate, so near cancellation among reliable samples forces all colors to appear.

  *Why sample?* To read a grid coordinate $min(7,floor(8x))$, compare $x$ to the thresholds $j/8$ for $j=1,...,7$. Boolean logic converts the resulting bits to a binary address and evaluates $C$. A NAND gate compares $3/4$ to the average of its inputs, restoring a bit within $delta$ of its Boolean value at each layer for sufficiently small $delta$. Near a grid threshold, however, the initial comparison can return an arbitrary value.

  Sample along a short diagonal at $y_i^((k)) = min(1,x_i+k/(32m))$ for $k=0,...,m-1$. The total shift is less than the gap between grid thresholds, so the ideal addresses lie in one unit grid cube. The sample wire and threshold constant have a combined error of at most $3delta$. A coordinate therefore gives a reliable comparison outside a $4delta$ neighborhood of the threshold. The unclipped samples are spaced more than $8delta$ apart, and clipped samples are safely beyond the last threshold. Thus each coordinate spoils at most one sample.

  *Why feed back the average?* Average the positive and negative output bits separately by scaling before summing. Let $d_i$ be the difference of these averages. If $w_i$ and $w_0$ are the fractions of all samples that are reliable and have colors $ve_i$ and $-vone$, then
  $ d_i = w_i-w_0 plus.minus O(n/m+m delta). $
  The error comes from at most $n$ unreliable samples and $O(m delta)$ accumulated gate error. Feed the projection of $x_i+d_i$ onto $[0,1]$ back into $x_i$. Halving the terms before adding and subtracting, then doubling with clipped addition, implements the projection to within $O(delta)$.

  A satisfying assignment therefore has $|d_i|=O(delta)$ wherever the update is unclipped. If it clips at $0$, then $x_i=O(delta)$ and every good address has coordinate $0$. The boundary rule gives $w_0=0$, so a large negative displacement is impossible. At the upper end, $x_i$ is within $O(delta)$ of $1$, so every good address has coordinate $7$, and $w_i=0$ rules out a large positive displacement. Hence $|w_i-w_0|=O(n/m+m delta)$ in all cases.

  Take $m$ a sufficiently large multiple of $(n+1)^2$ and $delta$ a sufficiently small multiple of $1/m^2$. The weights then differ from $w_0$ by less than $1/(4(n+1))$. A missing color would make every weight smaller than $1/(2(n+1))$, although the good samples account for more than half the weight. Thus evaluating $C$ on the ideal addresses gives a vertex of each color. The construction uses $m$ copies of $C$ and polynomially many extra gates at inverse-polynomial tolerance.
]
