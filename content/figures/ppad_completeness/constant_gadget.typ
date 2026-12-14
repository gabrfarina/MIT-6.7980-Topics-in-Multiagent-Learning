#set page(width: auto, height: auto, margin: 1mm, fill: none)
#import "../libs/typography.typ": figure-font, figure-style
#set text(font: figure-font, size: 10.2pt)
#show: figure-style

#let player = circle.with(radius: 3mm, stroke: .3mm, fill: white, inset: 0pt)
#block(stroke: blue, radius: 2mm, inset: 3mm, fill: blue.transparentize(90%))[
  #grid(
    columns: (auto, auto, auto),
    column-gutter: 1mm,
    align: center + horizon,
    player[$w$], $arrow.l.r.long$, player[$z$],
  )
]
