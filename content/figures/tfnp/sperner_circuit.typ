#set page(width: auto, height: auto, margin: .5mm, fill: none)
#import "../libs/typography.typ": figure-font, figure-style
#set text(font: figure-font, size: 9.5pt)
#show: figure-style
#import "@preview/cetz:0.3.4"
#import "../libs/sperner.typ": _sperner_grid, sperner_example_rows

#cetz.canvas(length: 8mm, {
  import cetz.draw: *

  let ink = luma(18%)
  let arrow = (end: ">", fill: ink, scale: .65)

  content((0, 2.45), anchor: "west")[$(x, y)$]
  line((.99, 2.45), (1.58, 2.45), stroke: .7pt + ink, mark: arrow)
  rect((1.66, 1.96), (2.89, 2.94), radius: 2pt, fill: luma(96%), stroke: .8pt + ink)
  content((2.275, 2.45))[$C$]
  line((2.96, 2.45), (3.6, 2.45), stroke: .7pt + ink, mark: arrow)

  for (name, hue, row) in (("Red", red, 2.98), ("Blue", blue, 2.45), ("Yellow", yellow, 1.92)) {
    circle((3.98, row), radius: 1.05mm, fill: hue, stroke: .6pt + hue.darken(30%))
    content((4.26, row), anchor: "west", name)
  }
  content((2.45, 1.24))[$C(1, 4) = "yellow"$]
  content((2.45, .69))[$C(2, 4) = "blue"$]
  content((2.45, .14))[$C(1, 5) = "red"$]

  let horizontal-step = .72
  let vertical-step = .57
  let grid-origin = (6.9, 0)
  let (grid-x, grid-y) = grid-origin
  let vertex(x, y) = (x * horizontal-step, y * vertical-step)
  group({
    translate(grid-origin)
    line(vertex(1, 4), vertex(2, 4), vertex(1, 5), close: true, fill: green.lighten(50%), stroke: none)
    _sperner_grid(
      ..sperner_example_rows,
      bg: none,
      highlight: false,
      radius: .83mm,
      w: horizontal-step,
      h: vertical-step,
    )
    circle(vertex(1, 4), radius: 1.75mm, fill: none, stroke: 1pt + ink)
  })

  for index in range(7) {
    content((grid-x + index * horizontal-step, grid-y - .28))[#index]
    content((grid-x - .28, grid-y + index * vertical-step))[#index]
  }
  content((grid-x + 3 * horizontal-step, grid-y - .7))[$x$]
  content((grid-x - .76, grid-y + 3 * vertical-step))[$y$]
})
