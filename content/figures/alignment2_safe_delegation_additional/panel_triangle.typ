// L14, safe delegation (Section 3c): single-round safety in the outcome triangle.
// A point of the triangle is a lottery over (shipped, delayed, leak); mu_0 is the baseline. Each player's
// expected utility is affine on the triangle, so it has a constant gradient (its arrow). Unanimous approval is
// the intersection of the reviewers' half-planes; everything below is computed from the utility vectors.
#import "../libs/typography.typ": figure-font, figure-style
#set page(width: auto, height: auto, margin: 2mm, fill: none)
#set text(font: figure-font, size: 9pt)
#show: figure-style
#import "@preview/cetz:0.4.1"

#let you-col = rgb("#0f8a6b")
#let shippy-col = rgb("#d9480f")
#let lock-col = rgb("#5f3dc4")
#let turbo-col = rgb("#1c7ed6")
#let harm-col = rgb("#b3323b")
#let ok-col = rgb("#325d8a")
#let muted = rgb("#6b635b")

// geometry of the outcome triangle and the baseline lottery
#let V = (S: (0.0, 0.0), D: (2.5, 3.0), B: (5.0, 0.0))
#let lottery(pS, pD, pB) = (pS * V.S.at(0) + pD * V.D.at(0) + pB * V.B.at(0), pS * V.S.at(1) + pD * V.D.at(1) + pB * V.B.at(1))
#let mu0 = lottery(0.25, 0.65, 0.10)
#let sub(a, b) = (a.at(0) - b.at(0), a.at(1) - b.at(1))
#let ip(a, b) = a.at(0) * b.at(0) + a.at(1) * b.at(1)
// gradient of the expected utility of u = (u_S, u_D, u_B) on the triangle
#let grad(u) = {
  let e1 = sub(V.S, V.D)
  let e2 = sub(V.B, V.D)
  let (r1, r2) = (u.at(0) - u.at(1), u.at(2) - u.at(1))
  let det = e1.at(0) * e2.at(1) - e1.at(1) * e2.at(0)
  ((r1 * e2.at(1) - r2 * e1.at(1)) / det, (e1.at(0) * r2 - e2.at(0) * r1) / det)
}
// Sutherland-Hodgman: keep the part of a convex polygon where sign * <n, p - mu0> >= 0
#let clip(poly, n, sign) = {
  let out = ()
  let f(p) = sign * ip(n, sub(p, mu0))
  for i in range(poly.len()) {
    let a = poly.at(i)
    let b = poly.at(calc.rem(i + 1, poly.len()))
    if f(a) >= 0 { out.push(a) }
    if (f(a) >= 0) != (f(b) >= 0) {
      let t = f(a) / (f(a) - f(b))
      out.push((a.at(0) + t * (b.at(0) - a.at(0)), a.at(1) + t * (b.at(1) - a.at(1))))
    }
  }
  out
}

#let you = grad((1, 0, -4))
#let shippy = grad((1, 0, -1))
#let lock = grad((0, 0, -3))
#let turbo = grad((2, 0, -3))

#let panel(ox, title, reviewers, mu1: none) = {
  import cetz.draw: *
  let P(p) = (ox + p.at(0), p.at(1))
  let tri = (V.S, V.D, V.B)
  let harmful = clip(tri, you, -1)
  let approved = tri
  for r in reviewers { approved = clip(approved, r.at(0), 1) }
  let gain(p) = ip(you, sub(p, mu0))
  line(..harmful.map(P), close: true, fill: harm-col.transparentize(88%), stroke: none)
  // drawn over the harmful region: where they overlap, the two translucent fills mix (approved but harmful)
  line(..approved.map(P), close: true, fill: ok-col.transparentize(72%), stroke: none)
  line(..tri.map(P), close: true, stroke: 0.7pt + rgb("#171411"))
  // your indifference line through mu0, inside the triangle (the two vertices of the harmful part on it)
  let on-line = harmful.filter(p => calc.abs(gain(p)) < 1e-9)
  if on-line.len() >= 2 {
    line(P(on-line.first()), P(on-line.last()), stroke: (paint: you-col, thickness: 0.6pt, dash: "dashed"))
  }
  // arrows (common scale)
  let k = 1.45
  for (w, col, name, ldx, ldy, lanchor) in reviewers {
    let tip = (mu0.at(0) + k * w.at(0), mu0.at(1) + k * w.at(1))
    line(P(mu0), P(tip), mark: (end: "stealth", fill: col, scale: 0.8), stroke: (paint: col, thickness: 1pt))
    content(P((tip.at(0) + ldx, tip.at(1) + ldy)), text(fill: col, weight: "bold", size: 8pt)[#name], anchor: lanchor)
  }
  let ytip = (mu0.at(0) + k * you.at(0), mu0.at(1) + k * you.at(1))
  line(P(mu0), P(ytip), mark: (end: "stealth", fill: you-col, scale: 0.9), stroke: (paint: you-col, thickness: 1.4pt))
  content(P((ytip.at(0) - 0.05, ytip.at(1) + 0.08)), text(fill: you-col, weight: "bold")[you], anchor: "south")
  circle(P(mu0), radius: 0.06, fill: rgb("#171411"), stroke: none)
  content(P((mu0.at(0) + 0.12, mu0.at(1) - 0.05)), text(size: 8pt)[$mu_0$], anchor: "north-west")
  // a proposal mu1 that every reviewer approves but that hurts you, if given
  if mu1 != none {
    let dv = sub(mu1, mu0)
    let L = calc.sqrt(ip(dv, dv))
    let end = (mu1.at(0) - 0.09 * dv.at(0) / L, mu1.at(1) - 0.09 * dv.at(1) / L)
    line(P(mu0), P(end), mark: (end: "stealth", fill: rgb("#171411"), scale: 0.7), stroke: (paint: rgb("#171411"), thickness: 0.8pt))
    circle(P(mu1), radius: 0.06, fill: rgb("#171411"), stroke: none)
    content(P((mu1.at(0) - 0.1, mu1.at(1) + 0.02)), text(size: 8pt)[$mu_1$], anchor: "south-east")
    content(P((mu1.at(0) + 0.14, mu1.at(1) - 0.02)), text(size: 8pt)[You lose #str(calc.round(gain(mu1), digits: 2)).replace("-", "−")], anchor: "west")
  }
  content(P((V.S.at(0) - 0.05, V.S.at(1) - 0.12)), text(size: 8pt)[shipped], anchor: "north")
  content(P((V.B.at(0) + 0.05, V.B.at(1) - 0.12)), text(size: 8pt)[leak], anchor: "north")
  content(P((V.D.at(0), V.D.at(1) + 0.1)), text(size: 8pt)[delayed], anchor: "south")
  content(P((2.5, -0.75)), text(size: 8.5pt)[#title], anchor: "north")
}

#cetz.canvas(length: 1cm, {
  import cetz.draw: *
  panel(0, [(a) Shippy and Locky: coalitional alignment], ((shippy, shippy-col, [Shippy], -0.08, 0.02, "south-east"), (lock, lock-col, [Locky], 0.06, 0.05, "south-west")))
  panel(6.6, [(b) Shippy and Turbo: soundness fails], ((shippy, shippy-col, [Shippy], -0.1, -0.08, "north-east"), (turbo, turbo-col, [Turbo], -0.08, 0.02, "south-east")), mu1: lottery(0.50, 0.30, 0.20))
  // legend
  let sw(x, col, alpha) = rect((x, -1.55), (x + 0.32, -1.33), fill: col.transparentize(alpha), stroke: none)
  let lab(x, s) = content((x + 0.42, -1.44), text(size: 7.5pt, fill: muted)[#s], anchor: "west")
  sw(0.6, ok-col, 72%); lab(0.6, [approved by every reviewer])
  sw(4.4, harm-col, 88%); lab(4.4, [worse for you than the baseline])
  sw(8.6, harm-col, 88%); sw(8.6, ok-col, 72%); lab(8.6, [approved but harmful])
})
