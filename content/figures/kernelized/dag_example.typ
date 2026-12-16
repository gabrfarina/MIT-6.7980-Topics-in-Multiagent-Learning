// Small DAG for the paths kernel example: source s, intermediate u, v, destination t.
#set page(width: auto, height: auto, margin: 1mm, fill: none)
#import "../libs/typography.typ": figure-font, figure-style
#set text(font: figure-font, size: 10pt)
#show: figure-style
#import "@preview/cetz:0.4.1"

#cetz.canvas({
  import cetz.draw: *

  let r = .35
  let bg = white

  let node(coord, lbl) = {
    circle(coord, radius: r, stroke: black + .3mm, fill: white)
    content(coord, lbl)
  }

  let arr(start, end, lbl) = {
    let dx = end.at(0) - start.at(0)
    let dy = end.at(1) - start.at(1)
    let len = calc.sqrt(dx * dx + dy * dy)
    let ux = dx / len
    let uy = dy / len
    let ns = (start.at(0) + r * ux, start.at(1) + r * uy)
    let ne = (end.at(0) - r * ux, end.at(1) - r * uy)
    let mp = ((start.at(0) + end.at(0)) / 2, (start.at(1) + end.at(1)) / 2)

    line(ns, ne, mark: (end: "stealth", scale: .7, fill: black), stroke: .3mm)
    content(mp)[#box(fill: bg, inset: (y: .3mm, x: .3mm))[#lbl]]
  }

  let s = (0, 0)
  let u = (2, 1)
  let v = (2, -1)
  let t = (4, 0)

  arr(s, u, $2$)
  arr(s, v, $3$)
  arr(u, t, $5$)
  arr(v, t, $7$)
  arr(u, v, $1$)

  node(s, $s$)
  node(u, $u$)
  node(v, $v$)
  node(t, $t$)
})
