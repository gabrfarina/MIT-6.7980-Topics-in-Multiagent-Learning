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

= From decision to search

A decision problem asks for a yes/no answer. A search problem asks for a witness. For example, satisfiability asks whether a Boolean formula has a satisfying assignment; the corresponding search problem asks us to produce one when it exists.

#definition[Polynomially verifiable search][
  A relation $R(x,y)$ specifies the valid solutions $y$ to instance $x$. It is polynomially balanced if there is a polynomial $p$ such that
  $ R(x,y) ==> |y| <= p(|x|). $
  The class FNP consists of search problems with a polynomially balanced relation decidable in polynomial time. A search algorithm must return a valid witness whenever one exists, though a valid solution is not guaranteed to exist for every given input.
]

The length bound is part of the definition: efficient verification alone would not ensure that a solution can even be written in polynomial time. Instances and witnesses here are finite binary strings. When a mathematical solution is a real vector, its required finite representation must be specified.

#definition[TFNP][
  A search problem is in TFNP if it is in FNP and is total:
  $ forall x, exists y: R(x,y). $
]

An existence theorem supplies the last condition. Polynomial balance and verification must still be established separately. Ill-formed encodings can be handled by a designated, efficiently recognizable witness; they should not silently become exceptions to totality.

For a rational finite game and rational $epsilon.alt>0$, an $epsilon.alt$-Nash equilibrium can be represented by a rational profile of polynomial encoding length in the game description and $log(1/epsilon.alt)$. To see the length bound, round an exact equilibrium to a sufficiently fine rational grid: multilinearity and bounded payoffs control the resulting change in every deviation gain. Payoffs and deviations can then be evaluated in polynomial time for an explicitly represented game.

#remark[Exact and approximate equilibria][
  Two-player games with rational payoffs have rational equilibria of polynomial encoding length. With three or more players, exact equilibria can require #lecture-link("correlated", <sec-irrational-equilibria>)[irrational probabilities], so one cannot simply use a rational profile as the FNP witness for exact Nash. The algebraic fixed-point class FIXP captures this different issue #citep(<etessami2010fixedpoints>).
]

= Reductions between search problems <sec-search-reductions>

#definition[Search reduction][
  A polynomial-time reduction from relation $R$ to relation $Q$ consists of polynomial-time functions $f$ and $g$ such that, whenever $R$ has a solution on $x$, the target problem has a solution on $f(x)$ and every such solution satisfies
  $ Q(f(x),y) ==> R(x,g(x,y)). $
  Thus $f$ constructs the target instance and $g$ converts any of its solutions into a solution of the original instance. For reductions between total problems, the implication holds for every $x$.
]

The decoder may use both the original instance and the target witness. It must work for every target solution; it cannot rely on a solver returning a specially chosen one. This matters when a graph has many endpoints or a game has many equilibria.

Totality also explains why the usual SAT decision reduction is not an immediate model of hardness here. A total solver always returns something, including on instances constructed from unsatisfiable formulas. A reduction intended to decide SAT would need to specify how to interpret that answer.

#remark[A useful NP versus coNP argument][
  Suppose a polynomial construction maps a formula $F$ to an instance of a total polynomially verifiable search problem, and a polynomial decoder labels every valid witness with the correct satisfiable/unsatisfiable answer for $F$. Then unsatisfiability has an NP certificate: provide a valid target witness that the decoder labels unsatisfiable. Totality supplies such a witness, and correctness prevents a false one. Hence such a reduction would imply $"NP"="coNP"$. This statement concerns reductions that recover the decision answer, not just a search reduction required to work on satisfiable formulas.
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

  To build a TFNP problem, we can start with an FNP problem that has an efficiently checkable condition on the instance $x$ guaranteeing a solution $y$. For example, in End-of-Line, the FNP problem asks for an unbalanced vertex $y != 0$, and the efficiently checkable condition is that $0$ is unbalanced. The TFNP variant accepts $y=0$ if $0$ is balanced, and any unbalanced $y != 0$. The FNP version can be shown to be FNP-complete, while the TFNP version is, by definition, complete for the subclass $"PPAD" subset.eq "TFNP"$.

  Finding an approximate Nash equilibrium is in PPAD, since the path-following argument proving Sperner's lemma is exactly an End-of-Line search (@sec-ppad-encoding). It is also PPAD-hard, as #lecture-link("ppad_completeness", none)[] shows. If $"PPAD"="FP"$, approximate Nash equilibria and Brouwer fixed points could be computed in polynomial time. This is believed false: approximate Brouwer fixed points require exponentially many queries in the black-box model #citep(<hirsch1989exponential>), and End-of-Line is hard under cryptographic assumptions #citep(<bitansky2015cryptographic>). Still, proving $"PPAD" != "FP"$ would imply $"P" != "NP"$. If $"PPAD"="TFNP"$, finding a Nash equilibrium would be as hard as any total search problem, and every problem in PLS, PPA, and PPP would reduce to End-of-Line; no such reductions are known.
] <rem-ppad-context>

= Encoding a PPAD reduction <sec-ppad-encoding>

#lecture-link("brouwer", none)[] established the geometric ingredients: the directed Sperner graph and the conversion from a trichromatic cell to an approximate fixed point. We now use those results to explain what a polynomial-time reduction must actually construct #citep(<papadimitriou1994parity>).

#paragraph-marker() *Short cell encodings.*~~ Consider the #lecture-link("brouwer", <sec-sperner>)[two-dimensional Sperner grid] with $2^b$ subdivisions per coordinate. Its interior colors are given by a Boolean circuit $C$ on the binary coordinates; the standard boundary colors are imposed by a fixed rule. Thus validity of the boundary does not require checking exponentially many outputs of $C$. Splitting each grid square along a fixed diagonal produces $2^(2b+1)$ triangles, but a triangle is specified by only its two square indices and one bit selecting the half-square. The #lecture-link("brouwer", <sec-sperner-proof>)[boundary padding] adds only a constant number of bits to this $O(b)$-bit encoding.

#example[How large can the succinct Sperner graph be?][
  Even before boundary padding, the grid already contains $2^(2b+1)$ triangular cells. An interior cell is named by two $b$-bit square indices and one bit selecting the half-square, so its address uses only $2b+1$ bits:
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
  Increasing $b$ by $10$ multiplies the number of cells by $2^20$, roughly one million, while adding only $20$ address bits. For $b=30$, even at an enumeration rate of one billion cells per second, listing all cells would take about $73$ years. This exponential gap is why the reduction evaluates the coloring circuit $C$ and computes neighbors locally instead of writing down the Sperner graph.
]

#paragraph-marker() *Local predecessor and successor circuits.*~~ Given a cell encoding, compute its three corners, evaluate their colors, and apply the #lecture-link("brouwer", <sec-sperner-graph>)[orientation rule for the Sperner graph] to identify its incoming and outgoing neighbors. This uses a constant number of calls to $C$ and arithmetic on $O(b)$-bit coordinates. These local procedures therefore give polynomial-size circuits $P,S$; constructing them never requires listing the grid. A missing neighbor is represented by the cell itself. Relabel the known boundary source as the all-zero vertex, and make unused bit strings isolated vertices by setting $P(v)=S(v)=v$.

#paragraph-marker() *A decoder for every endpoint.*~~ By these Sperner-graph properties, every unbalanced vertex other than the designated boundary source is a trichromatic cell. Decoding its coordinates takes polynomial time. Consequently, _any_ valid End-of-Line answer solves the succinct Sperner instance, including an endpoint on a different path from the one that starts at zero. This is the search-reduction requirement from @sec-search-reductions.

The reduction has polynomial cost in the circuit description and $b$, even though the represented graph has exponentially many vertices. End-of-Line is asked to supply an endpoint; the reduction does not find one by tracing a potentially exponential path. This distinction is what makes the Sperner existence argument a PPAD membership argument.

For a fixed-point application, one must additionally derive a suitable polynomially bounded precision $b$ and an efficiently computable coloring from the finite description of the function and the requested accuracy. The #lecture-link("brouwer", <thm-sperner-approximation>)[quantitative approximation bound] supplies this accuracy control; continuity alone does not supply these computational guarantees #citep(<etessami2010fixedpoints>). The two-dimensional example explains the encoding step. Applications in variable dimension require the corresponding higher-dimensional construction.

= The connection to Nash computation

Membership reduces approximate Nash to End-of-Line via a fixed-point construction. Hardness reduces End-of-Line to a game whose every sufficiently accurate equilibrium decodes to a valid endpoint.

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

#lec_bibliography("meta/refs.bib")
