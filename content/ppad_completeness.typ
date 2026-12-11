#import "meta/gabri_notes.typ": *
#import "meta/note-status.typ": note-status
#show: gabri_notes.with(
  lec_num: 20,
  date: [Tue, Nov 24, 2026],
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

The first step requires a carefully encoded path and interpolation construction; we will not cover it here. The second step is more involved and requires a careful construction of a reduction from Brouwer to Nash equilibria. This is the part we will focus on in this lecture.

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
  Replace each comparison by a continuous ramp: output $0$ when $x_1-x_2 <= -delta/2$, output $1$ when $x_1-x_2 >= delta/2$, and interpolate linearly between. All other gates already give continuous maps into $[0,1]$. Updating every output coordinate defines a continuous self-map of $[0,1]^n$, which has a fixed point by #lecture-link("brouwer", <sec-brouwer-general>)[Brouwer's theorem]. Rounding this fixed point to a sufficiently fine rational grid preserves the displayed $delta$ constraints: the arithmetic gates are Lipschitz, and comparisons have a margin between the ramp's transition and the required thresholds. Polynomially many bits suffice. The PPAD reduction and hardness construction are the substantive additional parts of the cited result.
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

These local arguments explain the gate simulation. They do not by themselves prove the full hardness theorem: composing all gadgets while preserving their incentives, controlling approximation errors, and converting the graphical construction to a fixed number of players require the remaining reductions in the cited papers.

= Problems <sec-ppad-problems>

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
