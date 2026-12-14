#set page(width: auto, height: auto, margin: .5mm, fill: none)
#import "../libs/typography.typ": figure-font, figure-style
#set text(font: figure-font, size: 10pt)
#show: figure-style
#import "@preview/cetz:0.3.4"

#cetz.canvas(length: 10mm, {
  import cetz.draw: *

  let ink = luma(20%)
  let arrow = (end: ">", fill: ink, scale: .8)
  let solid = .75pt + ink
  let dashed = (paint: ink, thickness: .75pt, dash: "dashed")

  for (x, y, half-width, label) in (
    (6.25, .2, .82, [Nash]),
    (4.1, 1.45, 1.12, [Brouwer]),
    (1.95, 2.7, 1.03, [Sperner]),
    (5, 5.25, .84, [FNP]),
  ) {
    rect((x - half-width, y - .31), (x + half-width, y + .31), radius: 2pt, fill: white, stroke: .55pt + ink)
    content((x, y), label)
  }

  rect((3.8, 3.45), (6.2, 4.37), radius: 2pt, fill: rgb("edf3fa"), stroke: .55pt + ink)
  content((5, 4.08))[PPAD]
  content((5, 3.72))[#text(size: 8.5pt)[via End-of-Line]]

  line((5.67, .58), (4.57, 1.07), stroke: solid, mark: arrow)
  line((3.61, 1.83), (2.4, 2.32), stroke: solid, mark: arrow)
  line((2.55, 3.08), (4.19, 3.38), stroke: solid, mark: arrow)

  line((4.73, 1.83), (4.79, 3.38), stroke: dashed, mark: arrow)
  line((6.35, .58), (5.52, 3.38), stroke: dashed, mark: arrow)

  line((5, 4.44), (5, 4.87), stroke: solid, mark: arrow)
  content((5.26, 4.65), anchor: "west")[#text(size: 8.5pt)[class inclusion]]
})
