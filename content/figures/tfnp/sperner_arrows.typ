#set page(width: auto, height: auto, margin: .5mm, fill: none)
#import "@preview/cetz:0.3.4"
#import "../libs/sperner.typ": _sperner_grid, sperner_example_rows

#cetz.canvas(length: 13mm, {
  import cetz.draw: *

  let w = 1
  let h = .78
  let vertex(x, y) = (x * w, y * h)
  let center(x, y, upper: false) = {
    let offset = if upper { 2 / 3 } else { 1 / 3 }
    vertex(x + offset, y + offset)
  }

  line(vertex(1, 4), vertex(2, 4), vertex(1, 5), close: true, fill: green.lighten(50%), stroke: none)
  _sperner_grid(..sperner_example_rows, bg: none, highlight: false, radius: 1mm, w: w, h: h)

  let paths = (
    (center(0, 4), center(0, 4, upper: true), center(1, 4)),
    (center(0, 0), center(0, 0, upper: true), center(0, 1), center(0, 1, upper: true), center(1, 1)),
  )
  let ink = luma(15%)
  for path in paths {
    for (from, to) in path.zip(path.slice(1), exact: false) {
      let tip = (from.at(0) + .9 * (to.at(0) - from.at(0)), from.at(1) + .9 * (to.at(1) - from.at(1)))
      line(from, tip, stroke: 2.8pt + white)
      line(from, tip, stroke: 1.1pt + ink, mark: (end: ">", fill: ink, scale: .85))
    }
    for point in path {
      circle(point, radius: .55mm, fill: ink, stroke: none)
    }
  }
})
