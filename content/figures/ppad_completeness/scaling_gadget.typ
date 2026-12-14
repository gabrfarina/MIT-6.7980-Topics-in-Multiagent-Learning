#set page(width: auto, height: auto, margin: 1mm, fill: none)
#import "../libs/typography.typ": figure-font, figure-style
#set text(font: figure-font, size: 10.2pt)
#show: figure-style

#let player = circle.with(radius: 3mm, stroke: .3mm, fill: white, inset: 0pt)
#block(inset: (left: 5mm))[
  #block(stroke: blue, radius: 2mm, inset: 3mm, fill: blue.transparentize(90%))[
    #grid(
      columns: (auto, auto, auto, auto, auto),
      column-gutter: 1mm,
      align: center + horizon,
      player[$x$], $arrow.r.long$, player[$w$], $arrow.l.r.long$, player[$z$],
    )
  ]
  #place(left + horizon, dx: -5mm, dy: -.4mm, text(fill: blue, size: 24pt)[$arrow.r.dashed$])
]
