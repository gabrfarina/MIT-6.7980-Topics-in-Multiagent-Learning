#set page(width: auto, height: auto, fill: none, margin: 2mm)
#import "../libs/typography.typ": figure-font, figure-style
#set text(font: figure-font, size: 10pt)
#show: figure-style
#import "@preview/cetz:0.4.1"
#import "@preview/cetz-plot:0.1.2": plot

#let utility(x) = (2 + x * x * x - x * x) / 6
#let blue = rgb("245b91")
#let rust = rgb("a33c26")

#cetz.canvas({
  import cetz.draw: *
  plot.plot(
    size: (10.6, 4.0),
    axis-style: "scientific",
    x-min: -1.1, x-max: 2.15,
    y-min: -0.03, y-max: 1.12,
    x-tick-step: none, y-tick-step: none,
    x-ticks: ((-1, $-1$), (0, $0$), (1, $1$), (2, $2$)),
    y-ticks: ((0, $0$), (1/3, $1/3$), (1, $1$)),
    x-label: $x$, y-label: $u_(1)(x,0)$,
    {
      plot.add-fill-between(
        ((-1, 0), (1, 0)), ((-1, 1.1), (1, 1.1)),
        style: (fill: rgb("e9f0f7"), stroke: none),
      )
      plot.add(((-1, 1/3), (1, 1/3)),
        style: (stroke: (paint: gray, thickness: .7pt, dash: "dashed")))
      plot.add(domain: (-1, 2), samples: 201,
        style: (stroke: blue + 1.5pt), utility)
    },
  )
  // Convert data coordinates using the explicitly fixed plot limits above.
  let p(x,y) = ((x + 1.1) / 3.25 * 10.6, (y + .03) / 1.15 * 4)
  circle(p(0, 1/3), radius: .06, fill: blue, stroke: none)
  circle(p(2, 1), radius: .06, fill: rust, stroke: none)
  content(p(0, .67), [Nearby deviations])
  content(p(0, .49), $x=0$, padding: .03)
  content(p(1.55, .94), $x=2$, padding: .03)
})
