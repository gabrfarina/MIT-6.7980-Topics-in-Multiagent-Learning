#set page(width: auto, height: auto, margin: .5mm, fill: none)
#import "../libs/typography.typ": figure-font, figure-style
#set text(font: figure-font, size: 9pt)
#show: figure-style
#import "@preview/cetz:0.3.4"
#import "../libs/sperner.typ": _sperner_grid

#cetz.canvas(length: 10mm, {
  import cetz.draw: *

  let overview-step = .35
  let overview-width = 4 * overview-step
  let overview-y = .7
  let zoom-origin = (3.2, .55)
  let zoom-step = .94
  let (zoom-x, zoom-y) = zoom-origin
  let guide = (paint: luma(42%), thickness: .7pt, dash: "dashed")
  let selection = rgb("7358aa")

  group({
    translate((0, overview-y))
    _sperner_grid(
      "rbbbb",
      "ryryb",
      "ryryb",
      "ryryb",
      "yyyyb",
      highlight: false,
      radius: .48mm,
      w: overview-step,
      h: overview-step,
    )
  })
  rect((.12, 1.08), (.42, 1.46), stroke: .8pt + selection)
  content((overview-width / 2, 2.8))[Full grid (schematic)]
  content((overview-width / 2, .37))[$1024$ squares per side]

  line((.42, 1.46), (zoom-x - .88, zoom-y + 2 * zoom-step), stroke: guide)
  line((.42, 1.08), (zoom-x - .88, zoom-y), stroke: guide)
  group({
    translate(zoom-origin)
    line(
      (zoom-step, 2 * zoom-step),
      (2 * zoom-step, 2 * zoom-step),
      (2 * zoom-step, zoom-step),
      close: true,
      fill: selection.lighten(62%),
      stroke: none,
    )
    _sperner_grid(
      "ryry",
      "ryry",
      "ryry",
      bg: none,
      highlight: false,
      radius: .8mm,
      w: zoom-step,
      h: zoom-step,
    )
  })

  for index in range(4) {
    content((zoom-x + index * zoom-step, zoom-y - .3))[#(186 + index)]
  }
  for index in range(3) {
    content((zoom-x - .24, zoom-y + index * zoom-step), anchor: "east")[#(422 + index)]
  }
  content((zoom-x + 1.5 * zoom-step, 2.8))[Zoomed grid]
  content((zoom-x + 1.5 * zoom-step, zoom-y - .62))[$x$]
  content((zoom-x - .67, zoom-y + 2 * zoom-step + .34))[$y$]
})
