#import "meta/gabri_notes.typ": *
#show: gabri_notes.with(
  lec_num: 17,
  date: [Thu, Nov 12, 2026],
  title: "Nonconvex games",
  instructor: [Weiqiang Zheng],
)

= Examples of proximal regret <sec-l17-proximal-examples>

The definition above gives a way to turn a function $f$ into a strategy modification. We now look at three choices of $f$ that recover familiar classes of deviations. These examples follow #citet(<cai2026proximal>).

== Singleton indicators: external regret

#example[Constant deviations][
  Fix a comparison strategy $va in cX$ and let
  $
    f_va(vy) = cases(0 & "if" vy = va, +infinity & "otherwise").
  $
  The only point where $f_va$ is finite is $va$, so its proximal operator is constant:
  $
    op("prox")_(f_va)(vx) = va quad "for all" vx in cX.
  $
  Hence regret against these proximal deviations is precisely external regret:
  $
    sup_(va in cX) sum_(t=1)^T lr(ell^((t))(vx^((t))) - ell^((t))(va))
    = sum_(t=1)^T ell^((t))(vx^((t))) - inf_(va in cX) sum_(t=1)^T ell^((t))(va).
  $
  In particular, full proximal regret is at least external regret.
]

== Linear functions: projected translations

#example[Projected translations][
  For a vector $vv in RR^d$, choose $f_v(vy) = ip(vv, vy)$. Completing the square gives
  $
    ip(vv, vy) + 1/2 norm(vy-vx)^2
    = 1/2 norm(vy-(vx-vv))^2 + ip(vv,vx) - 1/2 norm(vv)^2.
  $
  The terms after the squared norm do not depend on $vy$, so
  $
    op("prox")_(f_v)(vx) = Pi_cX(vx-vv).
  $
  Thus the same vector $vv$ determines a projected step at each round, while the replacement action depends on the current $vx$. For example, on $cX=[0,1]$ with $v=-0.3$, the actions $0.4$ and $0.9$ are sent to $0.7$ and $1$, respectively.
]

== Quadratic functions: affine deviations

#example[An affine proximal map][
  Let $A in RR^(d times d)$ be symmetric positive definite and let $vb in RR^d$. Assume that $A vx+vb in cX$ for every $vx in cX$. Set
  $
    f(vy) = 1/2 vy^top (A^(-1)-I)vy - ip(A^(-1)vb,vy).
  $
  Up to terms independent of $vy$, the proximal objective becomes
  $
    1/2 vy^top A^(-1)vy - ip(A^(-1)vb+vx,vy).
  $
  Its gradient vanishes at $vy=A vx+vb$, and its Hessian $A^(-1)$ is positive definite. Since this minimizer lies in $cX$ by assumption,
  $
    op("prox")_f(vx)=A vx+vb.
  $
  For instance, on $cX=[0,1]$, take $A=1/2$ and $b=1/4$. Then $f(y)=1/2 y^2-1/2 y$ and $op("prox")_f(x)=x/2+1/4$.
]

The three cases recover constant deviations, projected translations, and a family of affine deviations. Unlike external regret, the latter two allow the replacement action to depend on the learner's current action. The next section shows that projected gradient descent controls regret against the full class of proximal deviations, not just these examples.

= Bibliography
#lec_bibliography("meta/refs.bib", title: none)