#import "meta/gabri_notes.typ": *
#show: gabri_notes.with(
  lec_num: 18,
  date: [Tue, Nov 17, 2026],
  title: "Total search and TFNP",
  instructor: [Prof. Constantinos Daskalakis (`costis@mit.edu`)],
)

For two-player zero-sum games, von Neumann's minimax theorem guarantees the existence of a Nash equilibrium and provides a computational route: finding a minimax equilibrium can be reduced to solving a linear program. Conversely, linear programming and minimax equilibrium computation are closely connected, and no-regret learning algorithms provide a way to solve either problem.

For general games, however, the picture is less encouraging. Although Nash's theorem, formalized in #lecture-link("nfgs_nash", <cor-nash-existence>)[], guarantees that every finite game has a Nash equilibrium, its existence proof relies on Brouwer's fixed-point theorem and is non-constructive. No simpler proof has been discovered, and no polynomial-time algorithm is known for computing a Nash equilibrium in general games.

This distinction between existence and efficient computation is not new: we encountered it in #lecture-link("brouwer", <thm-sperner>)[Sperner's lemma], which guarantees a trichromatic triangle, even though the path certifying its existence can be exponentially long. In this lecture, we investigate why existence does not immediately translate into efficient computation, formalize search problems whose solutions are guaranteed to exist, and isolate the directed parity argument underlying PPAD #citep(<papadimitriou1994parity>).

= Initial definitions

Let us define classes of problem we shall call "search problems" as follows:

#definition[Search Problem][
A problem $L$ is a search problem defined by a relation $R_L subset.eq \{0, 1\}^* times \{0, 1\}^*$ such that $(x,y) in R_L$ iff $y$ is a solution to $x$.
]

We define a _total search problem_ as follows:

#definition[Total search problem][
A search problem $L$ is _total_ iff $ forall x , exists y "such that" (x, y) in R_L, $ i.e. a solution to $L$ exists for all inputs $x$.
]

We define the problem class _functional NP_ (FNP) as such:
#definition[Functional NP problem][
A search problem $L in "FNP"$ iff there exists a polynomial-time algorithm $A_L$ and a polynomial function $p_L$ such that
   + $forall x, y:$, $A_L(x, y)=1 <==> (x, y) in R_L$, i.e. a solution $y$ to instance $x$ can be verified in polynomial time;
   + $forall x, exists y "such that" (x, y) in R_L ==> exists z "with" |z| <= p_L (|x|) "such that" (x,z) in R_L$, i.e. whenever $x$ has a solution, there exists a solution of $x$ with polynomial length.
]

If a search problem is both total and FNP, we say that it is in the class TFNP (total FNP):

#definition[TFNP][
We say a search problem $L in "TFNP"$ if $L in "FNP"$ and $L$ is total.
]

We now define the notion of FNP completeness:

#definition[FNP-completeness][
A search problem $L in$ FNP is poly-time (Karp) reducible if there exist efficiently computable functions $f,g$ such that 
+ $f: {0, 1}^* -> {0,1}^*$ maps inputs $x$ into $L$ to inputs $f(x)$ into $L'$
+ $forall x, y: y "solves" f(x) => g(y) "solves" x$
+ $forall x: f(x) "has no solution" => x "has no solution"$

and $L$ is FNP-complete if $L in "FNP"$ and $L'$ is poly-time reducible to $L$ for all $L' in$ FNP.
]

For example, SAT is an FNP-complete problem. However, we cannot poly-time reduce SAT to Sperner, Brouwer or Nash!

Why? Suppose we have a SAT problem with a formula $x$ that does not have a solution. Now we consider the function $f$ that maps the SAT formula $x$ to a game $f(x)$. By existence of Nash equilibrium, there exists a Nash equilibrium $y$ to the game $f(x)$, which should imply $g(y)$ solves $x$, which cannot be true sine $x$ had no solution.

A more formal set of reasoning is provided in @sec-search-reductions.

Since existence of a solution for the Nash, Brouwer and Sperner problems has been proven, therefore they are total problems. They are also FNP (why?) and hence fall under TFNP.

Further, you will notice that we attempt to solve the _approximate_ Nash problem defined as follows:

#definition[$epsilon$-Nash equilibrium][
Define an $epsilon$-Nash equilibrium as a strategy profile $arrow(x) = (x_1, ... , x_n)$ such that $ forall i, x'_i : u_i (x_i, x_(-i)) >= u_i (x'_i, x_(-i)) - epsilon . $
]

Why do we solve this instead of the exact equilibrium?

#remark[Exact and approximate equilibria][
 Two-player games with rational payoffs have rational equilibria of polynomial encoding length. With three or more players, exact equilibria can require #lecture-link("correlated", <sec-irrational-equilibria>)[irrational probabilities], so one cannot simply use a rational profile as the FNP witness for exact Nash. The algebraic fixed-point class FIXP captures this different issue #citep(<etessami2010fixedpoints>).
]

We now move to formalising this reasoning.

= Reductions between search problems <sec-search-reductions>

#definition[Search reduction][
  A polynomial-time reduction from relation $R$ to relation $Q$ consists of polynomial-time functions $f$ and $g$ such that, whenever $R$ has a solution on $x$, $Q$ has a solution on $f(x)$ and every such solution satisfies
  $ Q(f(x),y) ==> R(x,g(x,y)). $
  Thus $f$ constructs the input into $Q$ and $g$ converts a solution of $Q$ with input $f(x)$ to a solution $g(x,y)$ of $R$. For reductions between total problems, the implication holds for every $x$.
]

Totality also explains why the usual SAT decision reduction is not an immediate model of hardness here. A total solver always returns something, including on instances constructed from unsatisfiable formulas. A reduction intended to decide SAT would need to specify how to interpret that answer.

#remark[A useful NP versus coNP argument][
  Suppose a polynomial construction maps a formula $F$ to an instance of a total polynomially verifiable search problem, and a polynomial decoder labels every valid witness with the correct satisfiable/unsatisfiable answer for $F$. Then unsatisfiability has an NP certificate: provide a valid target witness that the decoder labels unsatisfiable. Totality supplies such a witness, and correctness prevents a false one. Hence such a reduction would imply $"NP"="coNP"$. For the connection with search reductions, see @ex-totality-condition.
] <rem-np-conp>

= The End-of-Line problem <sec-end-of-line>

Consider a finite directed graph in which every vertex has at most one incoming edge and at most one outgoing edge. Its nontrivial components are directed paths or cycles. If one vertex has unequal in-degree and out-degree, some other vertex must also be unbalanced, because the sum of out-degree minus in-degree over all vertices is zero.

The graph we use is exponentially large but succinctly represented. Its vertices are the $n$-bit strings, and two Boolean circuits $P,S : {0,1}^n -> {0,1}^n$ propose predecessors and successors. Define an edge $v -> w$ precisely when
$ S(v)=w, quad P(w)=v, quad w != v. $
Requiring agreement between the two circuits ensures in-degree and out-degree at most one. Self-loops are treated as absent edges.

#definition[End-of-Line, with a total encoding][
  Given $P,S$, let $0$ denote the all-zero vertex. Return:
  - $0$ if its in-degree equals its out-degree; or
  - any vertex $v != 0$ whose in-degree differs from its out-degree.
]

This convention handles every circuit pair. On the usual valid instances, $0$ is a specified source with one outgoing edge and no incoming edge, and the task is to find another endpoint. An isolated vertex has both degrees zero and is not an endpoint.

#theorem[
  End-of-Line is a total polynomially verifiable search problem.
]
#proof[
  If $0$ is balanced, output it. Otherwise the directed degree-sum identity implies another unbalanced vertex. A witness needs only $n$ bits. To check the outgoing edge at $v$, test $S(v)!=v$ and $P(S(v))=v$; to check the incoming edge, test $P(v)!=v$ and $S(P(v))=v$. These require only a constant number of circuit evaluations.
]

#figure(
  caption: [The predecessor and successor circuits, P and S, respectively, jointly define the directed graph. They agree on the directed edge $v_1 -> v_2$. At the end of the path, $t$ has a confirmed incoming edge from $u$, and $S(t) = t$ indicates that it has no outgoing edge, making it a sink.],
)[
  #image(
    "figures/tfnp/section18_3_fig1.svg",
    width: 60%,
    alt: "The predecessor circuit P and successor circuit S each map a node ID to another node ID. A directed path starts at the all-zero vertex, passes through v1 and v2, and ends with u pointing to t. The diagram shows the circuit checks for an edge and for a sink. The directed edge and sink checks show that a constant number of circuit evaluations are needed to verify a witness.",
  )
] <fig-tfnp-end-of-line-circuits>

#example[Which endpoint may a solver return?][
  On eight vertices, consider paths $0 -> 1 -> 3$ and $4 -> 6$, a cycle $2 -> 5 -> 2$, and isolated vertex $7$. Set the missing predecessor of a source and missing successor of a sink equal to the vertex itself. The valid outputs are $3,4,6$. The solver need not return the endpoint of the path starting at $0$. Neither a cycle vertex nor isolated vertex $7$ is valid.
  #figure(
    caption: [In this graph construction, the designated source is $0$. The valid outputs are sinks $3$ and $6$, as well as the other source, $4$.],
  )[
    #image(
      "figures/tfnp/L18_8_end_of_line.svg",
      width: 85%,
      alt: "Directed paths 0 to 1 to 3 and 4 to 6, a two-way cycle between 2 and 5, and isolated vertex 7.",
    )
  ] <fig-tfnp-l18-8-end-of-line>
]

#exercise[Interpreting an End-of-Line Instance][Let $n=3$ and match every 3-bit string to its encoding in binary, so that the vertices are $0, 1, ..., 7$. Consider the directed graph described by edges $ 0 -> 6 -> 3, quad 5 -> 1, quad 2 -> 4 -> 7 -> 2. $

1. Find $P(v)$ and $S(v)$ for every vertex $v$ (set $S(v) = v$ or $P(v) = v$ when no outgoing/incoming edge, respectively, exists).
2. Give the in-degree and out-degree of every vertex and list all valid End-of-Line outputs.
3. If we change only $S(3)$ to $1$, how does the graph change?
]<ex-end-of-line-instance>

#solution[
  Note each edge $v -> w$ forces $S(v) = w$ and $P(w) = v$, and every other entry corresponds to a $0$ in- or out-degree and thus points to the vertex itself. So reading off the in- and out-degrees of each vertex yields the following table below:
  #align(center)[
    #table(
      columns: 9,
      align: center,
      [$v$],
      [$0$], [$1$], [$2$], [$3$], [$4$], [$5$], [$6$], [$7$],
      // P(v)
      [$P(v)$],
      [$0$], [$5$], [$7$], [$6$], [$2$], [$5$], [$0$], [$4$],
      // S(v)
      [$S(v)$],
      [$6$], [$1$], [$4$], [$3$], [$7$], [$1$], [$3$], [$2$],
      // in
      [in],
      [$0$], [$1$], [$1$], [$1$], [$1$], [$0$], [$1$], [$1$],
      // out
      [out],
      [$1$], [$0$], [$1$], [$0$], [$1$], [$1$], [$1$], [$1$],
    )
  ]
  To find every possible End-of-Line output, note that there are $4$ unbalanced vertices: $0$ and $5$, which are both sources, and $3$ and $1$, which are both sinks. However, we cannot output $0$ since it is unbalanced; thus, the valid outputs are $1$, $3$, and $5$. 

  On part 3, the graph doesn't change at all - this new entry proposes the edge $3 -> 1$, but $P(1) = 5$ is inconsistent, so the circuits disagree and no edge is created.
]

Following the path from $0$ will eventually find an endpoint, but can require exponentially many steps. The input contains circuits of polynomial size, not an explicit list of all $2^n$ vertices. The gap between verification and search is therefore compatible with a very simple graph-theoretic existence proof.

= PPAD and other total-search classes <sec-ppad>

#definition[PPAD][
  PPAD is the class of total polynomially verifiable search problems that admit a polynomial-time search reduction to End-of-Line. A problem is PPAD-hard if every problem in PPAD reduces to it, and PPAD-complete if it is both PPAD-hard and in PPAD.
]

End-of-Line is complete by definition and transitivity of reductions. PPAD is a subclass of TFNP: composing a reduction with a locally verifiable endpoint certificate gives the requisite search relation, with the standard witness encoding that includes the target endpoint when necessary.

Other classes organize total search by different existence principles. PPA uses parity of odd-degree vertices in undirected graphs; PPP uses a pigeonhole principle; PLS uses the existence of a local optimum in a finite search space with efficiently computable improving moves. These names identify formal reduction classes. A proof that merely mentions parity or a potential function still needs an efficient encoding and a reduction before it establishes membership.

#figure(
  caption: [Schematic complexity-class inclusions, with the total-search region labeled explicitly. Nesting denotes inclusions; the displayed strict separations and placement of FNP-complete problems outside TFNP are conjectural, not proved by this diagram. FP here denotes polynomial-time solvable total search problems.],
)[
  #image(
    "figures/tfnp/complexity_classes.svg",
    width: 5cm,
    alt: "A schematic with polynomial-time total search inside PPAD, inside TFNP, inside FNP; FNP-complete problems are shown separately as a conjectural placement.",
  )
] <fig-complexity-classes>

#remark[Situating PPAD][
  FP and FNP are the search analogs of P and NP. For FNP, search is no harder than decision: we can find a satisfying assignment to a SAT instance by fixing the variables one at a time and querying a SAT decision oracle. Since search SAT is FNP-complete, $"P"="NP"$ if and only if $"FP"="FNP"$. Studying search therefore adds something new only for problems whose difficulty is not captured by a decision problem.

  This motivates the subclass TFNP of total problems, whose decision problem $exists y: R(x,y)$ is trivial. As mentioned in @rem-np-conp, TFNP is likely easier than FNP: if a total problem were FNP-complete, then $"NP"="coNP"$. This is the dashed line separating TFNP from the FNP-complete problems in @fig-complexity-classes. Note that FNP also contains non-total problems that are likely not FNP-complete, such as any non-total problem in FP.

  To build a TFNP problem, we can start with an FNP problem that has an efficiently checkable condition on the instance $x$ guaranteeing a solution $y$. For example, in End-of-Line, the FNP problem asks for an unbalanced vertex $y != 0$, and the efficiently checkable condition is that $0$ is unbalanced. The TFNP variant accepts $y=0$ if $0$ is balanced, and any unbalanced $y != 0$. The FNP version is FNP-complete, as shown in @ex-totality-condition, while the TFNP version is, by definition, complete for the subclass $"PPAD" subset.eq "TFNP"$.

  Finding an approximate Nash equilibrium is in PPAD, since the path-following argument proving Sperner's lemma is exactly an End-of-Line search (@sec-ppad-encoding). It is also PPAD-hard, as #lecture-link("ppad_completeness", none)[] shows. If $"PPAD"="FP"$, approximate Nash equilibria and Brouwer fixed points could be computed in polynomial time. This is believed false: approximate Brouwer fixed points require exponentially many queries in the black-box model #citep(<hirsch1989exponential>), and End-of-Line is hard under cryptographic assumptions #citep(<bitansky2015cryptographic>). Still, proving $"PPAD" != "FP"$ would imply $"P" != "NP"$. If $"PPAD"="TFNP"$, finding a Nash equilibrium would be as hard as any total search problem, and every problem in PLS, PPA, and PPP would reduce to End-of-Line; no such reductions are known.
] <rem-ppad-context>

= Reducing succinct Sperner to End-of-Line <sec-ppad-encoding>

To show that succinct Sperner is in PPAD, we reduce it to #link(<sec-end-of-line>)[End-of-Line] in polynomial time #citep(<papadimitriou1994parity>).

#definition[Succinct Sperner][
  #parbreak()
  *Input.* A positive integer $b$ and a Boolean circuit $C$. The grid has $2^b$ squares on each side, each split along a fixed diagonal. For an interior vertex with coordinates $(x,y)$, its color is $C(x,y)$. The boundary uses the fixed #lecture-link("brouwer", <sec-sperner-proof>)[standard Sperner coloring]. The grid itself is given implicitly.

  *Output.* A triangle with one corner of each color. Sperner's lemma guarantees that such a triangle exists.
]

#example[How big can Sperner graphs get?][
  #parbreak()
  Take $b=10$. The grid has $2^10 = 1024$ squares per side, so the Sperner graph has $2 dot 1024^2 = 2,097,152$ vertices before padding, one for each triangle. Let's say we define a circuit that reads only the last bit of $x$, and colors every interior vertex red for even $x$ and yellow for odd $x$. Every square with four interior corners then contributes an arrow across its diagonal, so there are already at least $1022^2 = 1,044,484$ arrows for just $b=10$.

  However, we need far fewer bits to encode a specific triangle. We number the squares from zero in each direction and identify each square by the $(x,y)$ coordinates of its lower-left corner. Use $0$ for the triangle below the diagonal and $1$ for the triangle above it.
  For example, the highlighted triangle in @fig-sperner-grid-size is the upper half of the square at $(187,423)$. Its ID is `0010111011 0110100111 1`, just $21$ bits.

  #figure(
    image(
      "figures/tfnp/sperner_grid_size.svg",
      width: 10cm,
      alt: "A small schematic of the full grid beside a larger view of a few interior squares. The triangle above the diagonal of the square at (187, 423) is highlighted.",
    ),
    caption: [The $1024$-by-$1024$ grid and a magnified view of the square at $(187,423)$ and its neighbors.],
  ) <fig-sperner-grid-size>

  In general, the grid has $2^(2b+1)$ triangles before padding. Each triangle's ID uses $2b+1$ bits. The table shows how the two quantities grow as we increase $b$.
  #align(center)[
    #table(
      columns: 3,
      align: center,
      [Grid parameter $b$],
      [Number of triangles],
      [Address bits],
      [$10$], [$2^21 approx 2.1 times 10^6$], [$21$],
      [$20$], [$2^41 approx 2.2 times 10^12$], [$41$],
      [$30$], [$2^61 approx 2.3 times 10^18$], [$61$],
    )
  ]
  Increasing $b$ by $10$ multiplies the number of triangles by $2^20$, roughly one million, while adding only $20$ bits to each ID. For $b=30$, listing the triangles at one billion per second would take about $73$ years. The reduction below computes a triangle's neighbors directly from its ID and the circuit $C$.
]

#paragraph-marker() *Checking the colors.*~~ To check whether a triangle has three colors, call $C$ on each interior corner's coordinates and use the fixed coloring for any boundary corners. All three corners of the highlighted triangle in @fig-sperner-circuit are interior, and the three calls return yellow, blue, and red.

#figure(
  image(
    "figures/tfnp/sperner_circuit.svg",
    width: 12cm,
    alt: "A circuit C takes the coordinates of an interior vertex and returns its color. The highlighted triangle has a circled yellow corner at (1, 4), a blue corner at (2, 4), and a red corner at (1, 5).",
  ),
  caption: [Three interior color queries for the highlighted triangle in the #lecture-link("brouwer", <sec-sperner>)[example grid coloring].],
) <fig-sperner-circuit>

The #lecture-link("brouwer", <sec-sperner-proof>)[boundary padding] adds only a constant number of bits to the ID.

#paragraph-marker() *Local predecessor and successor circuits.*~~ Turn the Sperner-colored grid into a directed graph by making each triangle a vertex. When two triangles share a side with one red and one yellow endpoint, draw an arrow across the side in the direction that keeps the red endpoint on your left. This is the #lecture-link("brouwer", <sec-sperner-graph>)[orientation rule].

#figure(
  image(
    "figures/tfnp/sperner_arrows.svg",
    width: 8cm,
    alt: "Selected Sperner graph arrows on the earlier grid. Black dots mark triangle centers. Near the top left, two arrows lead into the green trichromatic triangle. A second group of arrows appears near the bottom left.",
  ),
  caption: [Selected arrows on the grid from @fig-sperner-circuit. The arrow into the green triangle crosses its left side from west to east, keeping the red corner on the left.],
) <fig-sperner-arrows>

For a triangle ID $t$, define the predecessor and successor circuits as follows.

- $P(t)$ returns the ID of the triangle whose arrow enters $t$.
- $S(t)$ returns the ID of the triangle whose arrow leaves $t$.

Given $t$, compute its three corner coordinates, look up their colors, and use the rule to tell which sides have arrows and where they point. This takes a constant number of calls to $C$ and arithmetic on $O(b)$-bit coordinates. The circuits therefore have polynomial size and work directly from the implicit grid.

When there is no incoming arrow, set $P(t)=t$. When there is no outgoing arrow, set $S(t)=t$. Relabel the known boundary source as the all-zero vertex, and make unused bit strings isolated by setting $P(v)=S(v)=v$.

#paragraph-marker() *A decoder for every endpoint.*~~ In the padded Sperner graph, the degree of a triangle counts its incoming and outgoing arrows together.

- *Degree 1.* Trichromatic triangles and the designated boundary source.
- *Degree 2.* The remaining triangles with both red and yellow corners and no blue corner.
- *Degree 0.* All other triangles.

Each vertex has at most one incoming and one outgoing arrow, so only degree-one vertices are unbalanced. Every unbalanced vertex other than the designated boundary source is therefore a trichromatic cell, and decoding its coordinates takes polynomial time. Consequently, we can use _any_ valid End-of-Line answer to solve a succinct Sperner instance, including an endpoint on a different path from the one that starts at zero. This is the search-reduction requirement from @sec-search-reductions.

The reduction has polynomial cost in the circuit description and $b$, even though the represented graph has exponentially many vertices. End-of-Line is asked to supply an endpoint; the reduction does not find one by tracing a potentially exponential path. This distinction is what makes the Sperner existence argument a PPAD membership argument.

For a fixed-point application, one must additionally derive a suitable polynomially bounded precision $b$ and an efficiently computable coloring from the finite description of the function and the requested accuracy. The #lecture-link("brouwer", <thm-sperner-approximation>)[quantitative approximation bound] supplies this accuracy control; continuity alone does not supply these computational guarantees #citep(<etessami2010fixedpoints>). The two-dimensional example explains the encoding step. Applications in variable dimension require the corresponding higher-dimensional construction.

= The connection to Nash computation

The chain in @fig-nash-reductions shows why approximate Nash is in PPAD. The fixed-point formulation reduces approximate Nash to approximate Brouwer. A Sperner coloring encodes the fixed-point search, and @sec-ppad-encoding reduces succinct Sperner to End-of-Line.

#figure(
  image(
    "figures/tfnp/nash_reductions.svg",
    width: 8cm,
    alt: "Nash, Brouwer, and Sperner ascend toward a PPAD box labeled via End-of-Line. Dashed arrows show the composed reductions from Nash and Brouwer to End-of-Line. A separate upward arrow marks the inclusion of PPAD in FNP.",
  ),
  caption: [Polynomial-time search reductions lead from approximate Nash to PPAD's defining problem, End-of-Line. The dashed arrows compose the reductions. The top arrow shows that PPAD is contained in FNP.],
) <fig-nash-reductions>

Hardness reduces End-of-Line to a game whose every sufficiently accurate equilibrium decodes to a valid endpoint.

#lecture-link("ppad_completeness", none)[] uses action probabilities as circuit variables and payoff incentives to enforce gate relations #citep(<dgp09>, <chen2009settling>). The gates, payoff normalization, and approximation tolerance must be specified. PPAD-completeness concerns worst-case instances; a long path-following algorithm alone proves no lower bound on all algorithms.

= Problems <sec-tfnp-problems>

#exercise[Understanding reductions][
  A student proposes the following search reductions that aim to show that succinct Sperner of @sec-ppad-encoding is in PPAD. Where a proposal builds $P, S$, it encodes cells and computes $P, S$ on valid cell encodings as in @sec-ppad-encoding. For each proposal, decide what is incorrect about it.
  #enum(
    numbering: "(a)",
    [Construct the directed Sperner graph and designate its known boundary source as $0$. Given an End-of-Line solution, follow the path from $0$ and decode the endpoint reached by that path into a trichromatic triangle.],
    [On bit strings that encode no cell, leave the outputs of $P$ and $S$ unspecified since the solver only ever returns endpoints of the Sperner graph. The decoder reads the coordinates of the returned vertex.],
    [Give a valid polynomial-time map $f$ from any pair of circuits $(P, S)$ to a coloring circuit $C$, and a valid polynomial-time map $g$ that converts every trichromatic triangle of $C$ into an unbalanced vertex of $(P, S)$.],
  )
] <ex:understanding-reductions>

#solution[
  
  *(a)* This is wrong because the decoder $g$ must run in polynomial time. The path from $0$ can be exponentially long in $b$, and tracing it redoes the search that the End-of-Line solver was supposed to perform. The decoder should instead decode the returned vertex directly.

  *(b)* This is wrong because the implication $Q(f(x), y) ==> R(x, g(x, y))$ must hold for every solution $y$ of $f(x)$. Arbitrary values on non-encodings can create endpoints that encode no cell. For example, $S(v) = v + 1$ and $P(v) = v - 1$ make $u$ a source whenever $u$ and $u + 1$ are non-encodings and $u - 1$ is a cell. Setting $P(v) = S(v) = v$ on non-encoding fixes this.

  *(c)* This is wrong because the reduction goes in the wrong direction. Mapping End-of-Line instances to Sperner instances shows that Sperner is PPAD-hard. To show membership in PPAD, we require a reduction from Sperner to End-of-Line.
]

#block(breakable: false)[
#exercise[Why the totality condition matters][
  Consider the _non-total endpoint problem_: given circuits $P,S$, find an unbalanced vertex $v != 0$, using the edge rule of @sec-end-of-line. No condition is imposed on the degrees of $0$, and $0$ is never an allowed output.

  A problem is _FNP-complete_ if it is in FNP and every FNP problem reduces to it as in @sec-search-reductions. You may use that search SAT is FNP-complete and that search reductions compose.
  #enum(
    numbering: "(a)",
    [Given a Boolean formula $F$ on $m$ variables, construct circuits on $m+2$ bits whose only edges are $(1,a,0) -> (1,a,1)$ for assignments $a$ satisfying $F$. Prove that the non-total endpoint problem is FNP-complete.],
    [Apply the total End-of-Line convention to the same circuits. Why does extracting the assignment bits no longer give a valid decoder? What would a polynomial-time decoder for this construction imply?],
    [Suppose search SAT reduces to some problem $Q$ in TFNP. Show that $"NP"="coNP"$, even though the reduction is only required to decode correctly on satisfiable formulas.],
  )
] <ex-totality-condition>
]

#solution[
  #parbreak()
  *(a)* Write each vertex as $v=(b,a,t)$, with $b,t in {0,1}$ and $a in {0,1}^m$. Write $F(a)=1$ when $a$ satisfies $F$. Define the circuits on every input by
  $
    S(v) &= cases(
      (1,a,1) & "if " v=(1,a,0) " and " F(a)=1,
      v & "otherwise,",
    ) \
    P(v) &= cases(
      (1,a,0) & "if " v=(1,a,1) " and " F(a)=1,
      v & "otherwise.",
    )
  $
  Both circuits can be constructed in polynomial time using $O(|F|+m)$ gates. They copy $(b,a)$ unchanged. With $z=b and F(a)$, their last output bits are $t or z$ for $S$ and $t and not z$ for $P$.

  An edge requires $S(v)!=v$, which happens only for $v=(1,a,0)$ with $F(a)=1$. Then $S(v)=(1,a,1)$ and $P(S(v))=v$, so these are exactly the specified edges. Each satisfying $a$ gives a source and a sink; all other vertices are isolated. The leading bit keeps $0$ isolated even when the all-zero assignment satisfies $F$.

  Set $f(F)=(P,S)$ and let $g$ return the middle $m$ bits of a vertex. Whenever $F$ is satisfiable, an endpoint exists and every endpoint decodes to a satisfying assignment. This is a search reduction from search SAT, proving FNP-hardness by composition. For arbitrary circuits on $n$ bits, a witness is an $n$-bit vertex, and its degrees can be checked with a constant number of circuit evaluations. Thus the endpoint problem is in FNP.

  *(b)* The vertex $0$ is isolated, hence balanced, so it is now a valid output for every $F$. Its middle bits are the all-zero assignment, which need not satisfy $F$ (for example, take the one-variable formula $F(a)=a_1$). If a polynomial-time decoder $g$ worked for this construction, then for every satisfiable $F$, $g(F,0)$ would have to satisfy $F$. We could decide SAT by computing $g(F,0)$ and checking the assignment, implying $"P"="NP"$.

  *(c)* Let $(f,g)$ be such a reduction. To certify that $F$ is unsatisfiable, provide a valid solution $y$ to $f(F)$ for which $g(F,y)$ is not a satisfying assignment of $F$. An output that is not a valid assignment is also considered not to satisfy $F$.

  If $F$ is unsatisfiable, totality guarantees a valid $y$, and no decoded assignment can satisfy $F$. If $F$ is satisfiable, every valid $y$ must decode to a satisfying assignment. Thus the certificate exists exactly when $F$ is unsatisfiable.

  Since $Q$ is polynomially balanced and $f$ is polynomial-time, the certificate has polynomial length in $|F|$. We can check both $Q(f(F),y)$ and whether $g(F,y)$ satisfies $F$ in polynomial time. Hence unsatisfiability is in NP, so $"NP"="coNP"$. This is the certificate argument of @rem-np-conp.
]

#lec_bibliography("meta/refs.bib")
