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


We continue the discussion from #lecture-link("tfnp", none)[] by sketching how PPAD-hardness of finding $eps$-approximate Nash equilibria was shown, first for three or more players by #citet(<dgp09>), and then for two players by #citet(<chen2009settling>).

#theorem[PPAD-completeness of Nash equilibrium #citep(<dgp09>, <chen2009settling>)][
  For every fixed $k >= 2$, the problem of finding an $eps$-approximate Nash equilibrium of a given $k$-player normal-form game with rational payoffs in $[0,1]$, for a given rational $eps > 0$, is PPAD-complete.
] <thm-nash-ppad-complete>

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
    [$y=a dot x_1$],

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
- Each constant $a$ is rational and lies in $[0,1]$. Scaling multiplies by this constant; multiplication of two variable inputs is not one of the permitted gates. Because $a$ and $x_1$ both lie in $[0,1]$, so does $a dot x_1$: unlike addition and subtraction, scaling needs no clipping.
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

#proof[
  The constant gate gives $c=1/2$ and the assignment gate gives $a=b$. We show $a=c$ by contradiction.
  - If $a lt c$, the comparison gate forces $1 = b = a lt.not c = 1/2$.
  - If $a gt c$, the comparison gate forces $0 = b = a gt.not c = 1/2$.

  Thus, $b=a=c=1/2$.
]

#theorem[Existence of approximate solutions][
  For every $delta in (0, 1/4)$, every generalized circuit has a $delta$-approximate solution.
] <thm-gcircuit-existence>

#proof[
  We prove this theorem by turning the circuit into a continuous function whose fixed points are approximate solutions, and then applying #lecture-link("brouwer", <sec-brouwer-general>)[Brouwer's theorem]. The proof has three steps.
  + Make the function continuous by replacing each comparison gate with a continuous ramp.
  + Apply Brouwer's theorem to get a fixed point.
  + Round the fixed point to a nearby rational point, and check that it is a $delta$-approximate solution.

  _Step 1: making the function continuous._ To apply Brouwer's theorem, the function must be continuous. The assignment, constant, addition, subtraction, and scaling gates are continuous functions of their inputs, so only the comparison gate, which jumps from $0$ to $1$ at $x_1 = x_2$, needs to be made continuous. We replace each comparison gate by the ramp
  $ r(x_1, x_2) = min{1, max{0, 1/2 + (x_1 - x_2)/delta}}, $
  which is continuous, equals $0$ when $x_1 - x_2 <= -delta/2$, and equals $1$ when $x_1 - x_2 >= delta/2$.

  _Step 2: applying Brouwer's theorem._ Let $F: [0,1]^n -> [0,1]^n$ be the continuous function from Step 1: it sends $v$ to the vector whose $j$-th coordinate is the output of $v_j$'s incoming gate evaluated at $v$ (with ramps instead of comparisons). This is well defined because each variable has exactly one incoming gate and every gate outputs a value in $[0,1]$. By Brouwer's theorem, $F$ has a fixed point $v^*$. At $v^*$, every non-comparison gate holds exactly, and every comparison gate has output $r(x_1, x_2)$.

  _Step 3: rounding._ The problem asks for a rational assignment, so let $v' in [0,1]^n$ be any rational point with $|v'_j - v^*_j| <= delta/4$ for all $j$. Moving every variable by at most $delta/4$ moves the value of each non-comparison gate by at most $delta/2$, since addition and subtraction depend on two inputs and the other gates on at most one. The gate's output variable also moves by at most $delta/4$, so each non-comparison gate holds within $3delta\/4 < delta$. For a comparison gate, if $x'_1 > x'_2 + delta$, then $x^*_1 - x^*_2 > delta/2$, so the ramp outputs $1$ at $v^*$ and $y' >= 1 - delta/4$. The case $x'_1 < x'_2 - delta$ is symmetric. Hence $v'$ is a $delta$-approximate solution.
]

#theorem[Hardness of generalized circuits #citep(<chen2009settling>)][
  For a sufficiently small inverse-polynomial tolerance $delta$ in the circuit encoding size, finding a $delta$-approximate solution of a generalized circuit is PPAD-complete.
] <thm-gcircuit-hardness>

We will not prove this theorem here; for a sketch of the hardness direction, see #ref(<sec-discrete-circuit>, supplement: [Appendix]).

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

== Subtraction gate

The subtraction gate uses the same four players and interaction structure as the addition gadget; only the payoff of $w$ for action $0$ changes, so that it now measures $x-y$ instead of $x+y$.

#example[Subtraction gadget game][
  Consider any game that contains as a substructure the gadget shown in the diagram below, and payoffs set as follows.

  #figure(
    caption: [Subtraction gadget game. The interaction structure is the same as in the addition gadget. The dashed edges still do not affect the result.],
  )[
    #image(
      "figures/ppad_completeness/addition_gadget.svg",
      width: 4cm,
      alt: "Subtraction gadget: input players x and y influence w, and w and the output player z influence each other.",
    )
  ]

  #block(width: 100%, breakable: false)[
    #paragraph-marker(shape: "triangle-right") _Payoffs of player $w$._~ If $w$ plays $0$, her payoff depends only on $x$ and $y$, according to the payoff table
    #align(center)[#context table(
      columns: payoff-table-columns(),
      align: center,
      fill: none,
      stroke: .2mm,
      [     ], [$y=0$], [$y=1$],
      [$x=0$], [$0$], [$-1$],
      [$x=1$], [$1$], [$0$],
    )]
     If $w$ plays $1$, her payoff is what $z$ plays, exactly as in the addition gadget.
  ]

  #paragraph-marker(shape: "triangle-right") _Payoffs of player $z$ and other considerations._~~
  Player $z$ has the same payoffs as in the addition gadget: $1\/2$ for action $0$, and for action $1$ a payoff of $1$ if $w$ plays $0$ and $0$ if $w$ plays $1$. The utilities of players $x$ and $y$ are independent of the strategies of $w$ and $z$, and $w$ does not affect other players in the game.
]

#theorem[
  In all Nash equilibria of the game, $z = max{0, x - y}$.
] <thm-gadget-subtraction>
#proof[
  Follows the same structure as @thm-gadget-addition.

  Suppose that $z < max{0, x - y}$. Then, $z < x - y$, as $z lt.not 0$. Player $w$ plays action $0$, which will force $z = 1$. This is a contradiction, since $z = 1 lt.not x - y$.

  Suppose now that $z > max{0, x - y}$. Then $z > x - y$ implying $w = 1$ and $z = 0$. This is again a contradiction, since $z = 0 gt.not max{0,x-y}$.

  The only remaining possibility is therefore $z = max{0, x - y}$, as we wanted to show.
]

== Comparison gate

Consider any game that contains the following interaction between three players $x, y, z$, each of which has two actions, denoted ${0,1}$. As before, we call $x, y, z in [0,1]$ the probability of playing action $1$.

#example[Comparison gadget game][
  Consider any game that contains as a substructure the gadget shown in the diagram below, and payoffs set as follows.

  #figure(
    caption: [Comparison gadget game. The dashed blue edges denote possible edges in the game, which do not affect the result in @thm-gadget-comparison.],
  )[
    #image(
      "figures/ppad_completeness/comparison_gadget.svg",
      width: 4cm,
      alt: "Comparison gadget: input players x and y each influence the output player z.",
    )
  ]

  #block(width: 100%, breakable: false)[
    #paragraph-marker(shape: "triangle-right") _Payoffs of player $z$._~ The payoff of player $z$ is defined as follows.
    If $z$ plays $1$, her payoff does not depend on $y$'s strategy, but only on $x$'s, according to the table
    #align(center)[#context table(
      columns: payoff-table-columns(),
      align: center,
      fill: none,
      stroke: .2mm,
      [], [$x=0$], [$x=1$],
      [], [$0$], [$1$],
    )]
  ]

  #block(width: 100%, breakable: false)[
    If $z$ plays $0$, her payoff does not depend on $x$'s strategy, but only on $y$'s, according to the table
    #align(center)[#context table(
      columns: payoff-table-columns(),
      align: center,
      fill: none,
      stroke: .2mm,
      [], [$y=0$], [$y=1$],
      [], [$0$], [$1$],
    )]
  ]

  #paragraph-marker(shape: "triangle-right") _Other payoffs and considerations_.~~
  The payoff of player $z$ does not depend on the strategy of any player other than $x$ and $y$.
  The gadget does not restrict the payoffs of $x$ and $y$, nor how $z$ affects other players in the game.
]

#theorem[
  In all Nash equilibria of the game,
  $ z = cases(
    1\, quad& "if" x > y,
    0\, & "if" x < y.
  ) $
  If $x = y$, the gadget does not restrict $z$.
] <thm-gadget-comparison>
#proof[
  Action $1$ pays player $z$ one unit exactly when $x$ plays $1$, so its expected payoff is $x$. Similarly, the expected payoff of action $0$ is $y$. In a Nash equilibrium, $z$ plays with positive probability only actions with the highest expected payoff.

  Suppose that $x > y$. Then action $1$ is strictly better than action $0$, so $z$ deterministically plays $1$; that is, $z = 1$.

  Suppose now that $x < y$. Then action $0$ is strictly better than action $1$, so $z = 0$.

  The only remaining possibility is $x = y$. In this case $z$ is indifferent between her two actions, and every $z in [0,1]$ is a best response, matching the "any" case in the gate table of @sec-generalized-circuits.
]

The same computation shows why approximate comparisons need a gap. Player $z$'s expected payoff is $z x + (1-z) y$, so switching to always playing action $1$ gains $(1-z)(x-y)$. In an #box[$epsilon.alt$-Nash] equilibrium with $x-y>delta$, this deviation gain is at most $epsilon.alt$, so $1-z <= epsilon.alt\/delta$. Taking $epsilon.alt <= delta^2$ enforces $z >= 1-delta$. The case $y-x>delta$ is symmetric.

These local arguments explain the gate simulation. They do not by themselves prove the full hardness theorem: composing all gadgets while preserving their incentives, controlling approximation errors, and converting the graphical construction to a fixed number of players require the remaining reductions in the cited papers. In the full reduction, the #lecture-link("tfnp", <sec-search-reductions>)[search-reduction decoder] takes any sufficiently accurate approximate Nash equilibrium and reads each wire player’s probability of playing $1$ as the value of that circuit variable.

== Hands-on 1

The accompanying #link("https://colab.research.google.com/github/gabrfarina/MIT-6.7980-Topics-in-Multiagent-Learning/blob/main/content/notebooks/ppad_completeness/circuit_mwu.ipynb")[notebook] builds a game for a constant gate followed by an assignment gate. Compare the last iterates and running averages of #lecture-link("learning1", <sec-mwu>)[multiplicative weights] and #lecture-link("learning2", <sec-optimism>)[optimistic multiplicative weights].

= Other existence arguments and the classes PPA, PPP, and PLS <sec-other-total-classes>

Some search problems always have a solution because a simple mathematical argument guarantees one, even though the argument does not say how to find it quickly. Total search problems can be grouped according to which argument provides this guarantee. We have already met one such group. Recall from #lecture-link("tfnp", <sec-ppad>)[] that PPAD is the class of total search problems that reduce to #lecture-link("tfnp", <sec-end-of-line>)[End-of-Line], where the guarantee is that a directed path that has a start also has an end.

Three other classes arise in the same way from three other arguments. Each class in the table below can be described as the total search problems that reduce to one _defining problem_, in which Boolean circuits on #box[$n$-bit] strings describe an exponentially large object.

// Narrow cells read better ragged-right and without hyphenation. Keep the table on one page.
#block(breakable: false)[
  #set par(justify: false)
  #set text(hyphenate: false)
  #table(
    columns: (3.5cm, 1fr, 1.3fr),
    align: (horizon + left, horizon + left, horizon + left),
    inset: (x: 2mm, y: 2.5mm),
    stroke: .2mm,
    table.header[*Class*][*Existence argument*][*Defining problem*],
    [PPA \ Polynomial Parity Argument #citep(<papadimitriou1994parity>)],
    [In an undirected graph, the number of vertices with an odd number of edges is even. In particular, a path that has one end has another end.],
    [A circuit describes a graph on the #box[$n$-bit] strings in which every vertex has at most two edges and vertex $0$ has exactly one. Find another vertex with exactly one edge.],

    [PPP \ Polynomial Pigeonhole Principle #citep(<papadimitriou1994parity>)],
    [If there are more pigeons than holes, two pigeons share a hole. So a function from a finite set to itself that never outputs some element gives the same output on two different inputs.],
    [A circuit maps #box[$n$-bit] strings to #box[$n$-bit] strings. Find an input that is mapped to the all-zero string, or two different inputs with the same output.],

    [PLS \ Polynomial Local Search #citep(<JohnsonPY88:LocalSearch>)],
    [Costs cannot decrease forever. So a cost function on a finite set has a local optimum, a point that no allowed move makes cheaper.],
    [One circuit proposes a neighbor $S(v)$ of every point $v$ and another computes an integer cost $V(v)$. Find a point $v$ with $V(S(v)) >= V(v)$.],
  )
]

#paragraph-marker() *Reading the table.*~~ The PPA problem is End-of-Line without the directions. In the PPP problem, if no input is mapped to the all-zero string, then $2^n$ inputs share only $2^n - 1$ outputs, so two of them collide. In the PLS problem, the only allowed move from a point $v$ is to $S(v)$, so a point with $V(S(v)) >= V(v)$ is a local optimum. In all three problems a solution is guaranteed to exist but is hard to find, because the object described by the circuits has $2^n$ elements and the obvious search, along the path or through cheaper neighbors, can take exponentially many steps. In short, PPA, PPP, and PLS each collect the problems whose solutions exist for one and the same reason, which is parity for PPA, the pigeonhole principle for PPP, and local improvement for PLS.

#paragraph-marker() *Examples of complete problems.*~~ Recall that a problem is complete for a class if it belongs to the class and every problem of the class reduces to it, so a fast algorithm for a complete problem would give a fast algorithm for the whole class. Approximate Nash equilibrium plays this role for PPAD. Each of the other classes has natural complete problems as well.
- _PPA._ Approximate consensus halving #citep(<FilosRatsikasG18:ConsensusHalving>). Picture an interval as a long cake with different toppings along its length, and $n$ agents who each care about different toppings. The task is to cut the cake in at most $n$ places and to sort the resulting pieces into two piles so that every agent, judging by their own taste, finds the two piles almost equally valuable. For a single agent one cut is enough, placed where the part to its left is worth exactly half to that agent. For several agents the same few cuts must balance everyone at once. A suitable division always exists, and the proof rests on a parity argument, which is why the problem belongs to PPA.
- _PPP._ A constrained version of the short integer solution problem #citep(<SotirakiZZ18:PPP>). In the basic problem we are given a system of linear equations modulo an integer with many more unknowns than equations, and we look for a nonzero solution whose entries are small integers. Here the pigeons are the vectors with entries $0$ or $1$, and the holes are the possible values of the equations. There are more pigeons than holes, so two such vectors give the same values, and their difference is a solution with entries $-1$, $0$, or $1$.
- _PLS._ Finding a pure Nash equilibrium of a congestion game #citep(<FabrikantPT04:PureNash>). Picture drivers who each choose a route made of roads, where a road becomes slower as more drivers use it. In general, a congestion game lets every player choose a set of resources, and the cost of a resource depends only on the number of players that use it. A pure Nash equilibrium is a choice of routes, made without randomizing, in which no driver can shorten their own trip by switching alone. One always exists, because every switch that helps a driver also lowers a common potential function, so drivers who switch one at a time must eventually stop.

#paragraph-marker() *Inclusions.*~~ @fig-total-search-classes shows the known inclusions. Every class contains FP, the total search problems solvable in polynomial time, and is contained in TFNP. PPAD is contained in both PPA and PPP #citep(<papadimitriou1994parity>), and no other inclusion among the four classes is known. Proving that any two of them differ would imply $"P" != "NP"$.

#figure(
  caption: [Known inclusions among the total-search classes of this section. An arrow points from a class to a class that contains it. No inclusion is known to be strict.],
)[
  #image(
    "figures/ppad_completeness/total_search_classes.svg",
    width: 5.2cm,
    alt: "Inclusion diagram in which FP is contained in PPAD and in PLS, PPAD is contained in PPA and in PPP, and each of PPA, PPP, and PLS is contained in TFNP.",
  )
] <fig-total-search-classes>

= Exercises <sec-ppad-exercises>

#let practice-payoff-table(player, ..cells) = block(breakable: false)[
  #align(center)[
    _Payoffs of player #player._

    #context table(
      columns: payoff-table-columns(),
      align: center,
      inset: (x: 2pt, y: 4pt),
      fill: none,
      stroke: .2mm,
      ..cells,
    )
  ]
]

#let practice-layout(..items) = context {
  let items = items.pos()
  if target() == "html" {
    for item in items { item }
  } else {
    align(center, grid(columns: (auto,) * items.len(), column-gutter: 4mm, ..items))
  }
}

#let output-payoffs = practice-payoff-table(
  $z$,
  [], [$z=0$], [$z=1$],
  [$w=0$], [$1\/2$], [$1$],
  [$w=1$], [$1\/2$], [$0$],
)

#exercise[Constant gadget][
  Given a rational $a in [0,1]$, construct a gadget with no input player and prove that its output satisfies $z=a$ in every Nash equilibrium.
]
#solution[
  Use an auxiliary player $w$ and an output player $z$ with the following payoffs.

  #practice-layout(
    block(width: 4.5cm)[
      #figure(caption: [Constant gadget.])[
        #image(
          "figures/ppad_completeness/constant_gadget.svg",
          height: 1.25cm,
          alt: "The auxiliary player w and the output player z influence each other's payoffs.",
        )
      ]
    ],
    practice-payoff-table(
      $w$,
      [], [$z=0$], [$z=1$],
      [$w=0$], [$a$], [$a$],
      [$w=1$], [$0$], [$1$],
    ),
    output-payoffs,
  )

  Player $w$ expects $a$ from action $0$ and $z$ from action $1$. In a Nash equilibrium, if $z<a$, then $w$ will choose action $0$, and $z$ will in turn choose action $1$. In that case, $1=z<a<=1$, a contradiction. If $z>a$, then $w$ will choose action $1$, and $z$ will choose action $0$. Similarly, we would have $0=z>a>=0$, a contradiction. Thus, $z=a$.
]

#exercise[Scaling gadget][
  Given a rational $a in [0,1]$ and an input player $x$, construct a gadget and prove that its output satisfies $z=a x$ in every Nash equilibrium. Which choice of $a$ gives the assignment gadget?
]
#solution[
  Use an input player $x$, an auxiliary player $w$, and an output player $z$ with the following payoffs.

  #figure(caption: [Scaling gadget game. The dashed blue arrow denotes a possible influence on $x$ from the surrounding game.])[
    #image(
      "figures/ppad_completeness/scaling_gadget.svg",
      height: 1.25cm,
      alt: "A dashed arrow from outside the gadget points to x. The input player x influences w, and w and z influence each other's payoffs.",
    )
  ]

  #practice-layout(
    practice-payoff-table(
      $w$,
      [], [$x=0$], [$x=1$],
      [$w=0$], [$0$], [$a$],
      table.hline(y: 2, stroke: .4mm),
      [], [$z=0$], [$z=1$],
      [$w=1$], [$0$], [$1$],
    ),
    output-payoffs,
  )

  Player $w$ expects $a x$ from action $0$ and $z$ from action $1$. In a Nash equilibrium, if $z<a x$, then $w$ chooses action $0$ and $z$ chooses action $1$. This gives $1=z<a x<=1$, a contradiction. If $z>a x$, then $w$ chooses action $1$ and $z$ chooses action $0$. This gives $0=z>a x>=0$, a contradiction. Thus, $z=a x$. With $a=1$ we obtain the assignment gadget $z=x$.
]

#exercise[Decoding approximate equilibria][
  This problem carries out the reduction from the approximate generalized-circuit problem to approximate Nash equilibria, given suitable gadgets for all gate types. Fix an instance with variable nodes $v_1, ..., v_n$ and tolerance $delta$, and assume that no gate has its output variable among its inputs and that the two inputs of a gate are different variables. Otherwise, replace such an input by a new variable, and add an assignment gate from the original variable to the new one; this costs only a constant factor in $delta$.

  Build a game $cG$ as follows. Each variable node becomes a player with actions ${0,1}$, and, as for the gadgets, we identify the variable with the probability that this player plays $1$. For each variable $v$, let $g$ be the unique gate with an edge into $v$. Add a separate copy of the gadget for $g$ whose output player is $v$, whose input players are the input variables of $g$, and whose remaining players, such as $w$ in the addition gadget, are new _auxiliary_ players. A gadget never specifies the payoffs of its input players. We assume that all payoffs lie in $[0,1]$; for the addition gadget, this holds after halving the payoffs of $w$.

  Call a gadget _$(epsilon.alt, delta)$-robust_ if, for all strategies of its input players, its output satisfies the constraint of its gate in the approximate generalized-circuit problem whenever neither its output player nor any of its auxiliary players can gain more than $epsilon.alt$ by deviating.

  + Show that the payoff of every player of $cG$ is specified by exactly one copy. Then suppose that the gadget of every gate type is $(epsilon.alt, delta)$-robust, and show that in every $epsilon.alt$-Nash equilibrium of $cG$, that is, in every profile in which no player can gain more than $epsilon.alt$ by deviating, the strategies of the variable players satisfy every constraint of the instance.
  + In the comparison gadget of the lecture, the output player $z$ has expected payoff $x$ for action $1$ and $y$ for action $0$. Show that this gadget is $(epsilon.alt, delta)$-robust only if $epsilon.alt <= delta^2$. Now let an auxiliary player $w$ have expected payoff $x$ for action $1$ and $y$ for action $0$, and let the output player $z$ have expected payoff $w$ for action $1$ and $1\/2$ for action $0$. Show that this comparison gadget is $(delta\/4, delta)$-robust.
  + Suppose that, for a constant integer $c >= 2$ and every $delta$, every other gate type also has a $(delta^c, delta)$-robust gadget with a bounded number of players, each with actions ${0,1}$, whose payoffs are computable in polynomial time and, as in the gadgets above, are sums of payoffs in $[0,1]$ from interactions with single other players. Show that building $cG$ and reading off the strategies of the variable players gives a #lecture-link("tfnp", <sec-search-reductions>)[search reduction]. Conclude that finding an $epsilon.alt$-Nash equilibrium of a #lecture-link("nash_algorithms", <sec-lit-n-player>)[polymatrix game] in which every player has two actions is PPAD-hard for some inverse-polynomial $epsilon.alt$.
] <ex-ppad-decoding>

#solution[
  + Every auxiliary player belongs to a single copy. Every variable is the output player of a single copy, the one for the unique gate with an edge into it, and an input player of all other copies that contain it, which do not specify its payoffs. Hence the payoff of every player is specified by exactly one copy.

    Now fix an $epsilon.alt$-Nash equilibrium of $cG$ and a variable $v$, and consider the copy whose output player is $v$. Its auxiliary players and $v$ are players of $cG$ whose payoffs in $cG$ are their payoffs in this copy, which depend only on the players of the copy. So, given the strategies of the input players, none of them can gain more than $epsilon.alt$ by deviating within the copy. By robustness, $v$ satisfies the constraint of its gate. This holds for every variable, so the strategies of the variable players satisfy every constraint of the instance.

  + For the gadget of the lecture, suppose that $epsilon.alt > delta^2$, and let $t = min{1, sqrt(epsilon.alt)}$, so that $t > delta$. Take $x = t$, $y = 0$, and $z = 1-t$. Since $x > y$, the best deviation of $z$ is to action $1$, which gains $(1-z)(x-y) = t^2 <= epsilon.alt$. However, $x > y + delta$ and $z < 1-delta$, which violates the constraint of the comparison gate. Together with the discussion of the comparison gate, this shows that the gadget is $(epsilon.alt, delta)$-robust exactly when $epsilon.alt <= delta^2$.

    For the gadget with an auxiliary player, let $epsilon.alt = delta\/4$, and suppose that neither $w$ nor $z$ can gain more than $epsilon.alt$ by deviating. If $x > y + delta$, then $w$ gains $(1-w)(x-y)$ by switching to action $1$, so $1-w <= epsilon.alt\/delta = 1\/4$. Then action $1$ gives $z$ expected payoff $w >= 3\/4$, so $z$ gains $(1-z)(w-1\/2) >= (1-z)\/4$ by switching to it, and $1-z <= 4 epsilon.alt = delta$. Symmetrically, if $x < y - delta$, then $w <= 1\/4$ and $z <= delta$. If $|x-y| <= delta$, every output is allowed. Hence the gadget is $(delta\/4, delta)$-robust. Since $delta^2 < delta\/4$, it tolerates larger deviation gains than the gadget of the lecture: $w$ only has to lean toward the correct action, and $z$ then amplifies the difference.

  + After the rewiring described in the statement, which replaces $delta$ by a constant fraction of it, building $cG$ takes polynomial time: each variable contributes a bounded number of players, whose payoffs are sums of a bounded number of payoff tables for pairs of players. Reading off the strategies of the variable players also takes polynomial time. Let $epsilon.alt = delta^c$. Both comparison gadgets are $(epsilon.alt, delta)$-robust, since $delta^c <= delta^2 < delta\/4$ and robustness for some $epsilon.alt$ implies robustness for every smaller one. By #lecture-link("nfgs_nash", <cor-nash-existence>)[Nash's theorem] and rounding as in #lecture-link("tfnp", none)[], $cG$ has a rational $epsilon.alt$-Nash equilibrium of polynomial encoding length. By part 1, the strategies of the variable players in every rational $epsilon.alt$-Nash equilibrium form a rational solution, so this is a search reduction from the approximate generalized-circuit problem to finding an $epsilon.alt$-Nash equilibrium of a polymatrix game with two actions per player. By the generalized-circuit hardness theorem, the former problem is PPAD-hard for some inverse-polynomial $delta$, and then $epsilon.alt = delta^c$ is inverse-polynomial as well.

  *Further reading.* We refer interested readers to #citet(<Rubinstein18:Inapproximability>), who showed that finding an $epsilon.alt$-Nash equilibrium of a polymatrix game in which every player has two actions is PPAD-hard even for some constant $epsilon.alt > 0$.
] <sol-ppad-decoding>

#exercise[From many players to two][
  The games built from gadgets have many players. This problem shows how a two-player game can simulate a polymatrix game whose players form two groups, with each of the two players acting as a _lawyer_ for one group. #citet(<dgp09>) used this idea to reduce the number of players. Number the players of each group $1, ..., n$, adding dummy players with zero payoffs if the groups have different sizes. Every player has actions ${0,1}$, and her payoff is a sum of payoffs from her interactions with the players of the other group: when player $i$ of the first group plays $a$ and player $j$ of the second group plays $b$, they receive $A_(i j)(a, b) in [0,1]$ and $B_(j i)(b, a) in [0,1]$ from this interaction, respectively.

  In the _lawyer game_ with stakes $M > n$, the first lawyer chooses a player $i$ of the first group and an action $a$ for her, and the second lawyer chooses a player $j$ of the second group and an action $b$ for her. The first lawyer receives $A_(i j)(a, b)$, plus $M$ if $i = j$. The second lawyer receives $B_(j i)(b, a)$, minus $M$ if $i = j$. As in matching pennies, the first lawyer wants to match the choice of the second, who wants to avoid it. Fix a Nash equilibrium of the lawyer game, and let $p_i$ and $q_j$ be the probabilities that the lawyers choose $i$ and $j$, respectively.

  + Show that $|p_i - 1\/n| <= 1\/M$ and $|q_j - 1\/n| <= 1\/M$ for all $i$ and $j$.
  + Let $x_i$ and $y_j$ be the probabilities of action $1$ given that the lawyers choose $i$ and $j$, respectively; these are well defined by part 1. Show that these strategies form a $(2n^2\/M)$-Nash equilibrium of the polymatrix game.
  + In the addition gadget, the payoff of the auxiliary player $w$ depends only on variable players, and the payoff of the output player $z$ depends only on $w$. Suppose that the gadget for every gate type in @ex-ppad-decoding has this property; for comparisons, use the gadget with an auxiliary player, which has it. Show that finding a Nash equilibrium of a two-player game is PPAD-hard.
] <ex-ppad-two-players>

#solution[
  + Let $r_i (a)$ be the expected value of $A_(i j)(a, b)$ when the second lawyer draws $(j, b)$ from her strategy. Then $r_i (a) in [0,1]$, and the first lawyer's expected payoff for choosing $(i, a)$ is $M q_i + r_i (a)$. Similarly, the second lawyer's expected payoff for choosing $(j, b)$ is $-M p_j + c_j (b)$ for some $c_j (b) in [0,1]$. In a Nash equilibrium, every choice made with positive probability has the highest expected payoff. Comparing such a choice with choosing player $l$ instead, and using that $r_i$ and $c_j$ take values in $[0,1]$, we get for all $i$, $j$, and $l$ that
    $ p_i > 0 & ==> q_i >= q_l - 1\/M, \
      q_j > 0 & ==> p_j <= p_l + 1\/M. $
    Suppose that $q_k = 0$ for some $k$. Taking $i = k$ and $l$ with $q_l >= 1\/n > 1\/M$ in the first implication shows that $p_k = 0$, and the second implication with $l = k$ then gives $p_j <= 1\/M$ whenever $q_j > 0$. Moreover, every $i$ with $p_i > 0$ has $q_i >= q_l - 1\/M >= 1\/n - 1\/M > 0$, and therefore $p_i <= 1\/M$. Summing over these $i$ gives $1 <= n\/M < 1$, a contradiction. Hence $q_j > 0$ for all $j$, and the second implication gives $max_j p_j <= min_l p_l + 1\/M$. Since $min_l p_l <= 1\/n <= max_j p_j$, every $p_j$ is within $1\/M$ of $1\/n$. In particular, $p_i > 0$ for all $i$, so the first implication gives $min_i q_i >= max_l q_l - 1\/M$, and every $q_j$ is within $1\/M$ of $1\/n$ as well.

  + Consider player $i$ of the first group. Once the first lawyer has chosen $i$, the term $M q_i$ does not depend on the action, so she chooses only actions $a$ that maximize $r_i (a)$. With a slight abuse of notation, write $A_(i j)(a, y_j)$ for the expected payoff when player $j$ plays $1$ with probability $y_j$. Then
    $ r_i (a) = sum_j q_j A_(i j)(a, y_j), $
    whereas player $i$ receives $U_i (a) = sum_j A_(i j)(a, y_j)$ in the polymatrix game. By part 1, $|n q_j - 1| <= n\/M$ for every $j$, so $|n r_i (a) - U_i (a)| <= n^2\/M$ for both actions $a$. Write $U_i (x_i)$ and $r_i (x_i)$ for the expectations over the action drawn from $x_i$, which satisfy the same bound. Since $x_i$ only plays actions that maximize $r_i$, every action $a$ satisfies
    $ U_i (a) & <= n r_i (a) + n^2\/M \
      & <= n r_i (x_i) + n^2\/M \
      & <= U_i (x_i) + 2n^2\/M, $
    so a deviation gains player $i$ at most $2n^2\/M$. The same argument with $c_j$ in place of $r_i$ applies to player $j$ of the second group.

  + Given such a polymatrix game and $epsilon.alt in (0,1]$, let $M = ceil(2n^2\/epsilon.alt)$, so that $M > n$. The lawyer game has $2n$ actions per player and payoffs between $-M$ and $M+1$, so it can be built in time polynomial in the size of the polymatrix game and $1\/epsilon.alt$. Like every two-player game with rational payoffs, it has Nash equilibria with rational probabilities of polynomial encoding length (#lecture-link("tfnp", none)[]); these are the solutions of the target problem, and the conditional probabilities $x_i$ and $y_j$ can be computed from any of them in polynomial time. By part 2, they form an $epsilon.alt$-Nash equilibrium of the polymatrix game. This is a search reduction from finding an $epsilon.alt$-Nash equilibrium of such a polymatrix game to finding a Nash equilibrium of a two-player game.

    If the gadget for every gate type has the stated property, then in the game $cG$ of @ex-ppad-decoding, every auxiliary player's payoff depends only on variable players, and every variable player's payoff depends only on the auxiliary players of the copy in which she is the output player. So $cG$ is a polymatrix game of the above form, with the variable players in one group and the auxiliary players in the other. Composing the two search reductions, with the inverse-polynomial $epsilon.alt$ of @ex-ppad-decoding, shows that finding a Nash equilibrium of a two-player game is PPAD-hard.

  *Further reading.* We refer interested readers to #citet(<chen2009settling>), who showed that, for every constant $c > 0$, even an $N^(-c)$-approximate equilibrium of an $N times N$ game is PPAD-hard to find.
] <sol-ppad-two-players>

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
