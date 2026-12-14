#import "../libs/typography.typ": figure-font, figure-style

#set page(width: 432pt, height: 243pt, margin: 0pt, fill: white)
#set text(font: ("Arial", figure-font))
#show: figure-style

#let unit = 0.45pt
#let point(x, y) = (x * unit, y * unit)
#let at(x, y, body) = place(top + left, dx: x * unit, dy: y * unit, body)

#let circuit-fill = rgb("#a4e4ee")
#let circuit-border = rgb("#134f5c")
#let vertex-border = rgb("#073763")
#let graph-edge = rgb("#595959")
#let source-fill = rgb("#f4cccc")
#let balanced-fill = rgb("#d9ead3")
#let sink-fill = rgb("#fff2cc")

#let arrow(x, base, tip, y, spread, thickness, color) = {
  let stroke = (paint: color, thickness: thickness * unit)
  at(0, 0, curve(
    stroke: stroke,
    curve.move(point(x, y)),
    curve.line(point(base, y)),
  ))
  at(0, 0, curve(
    fill: color,
    stroke: stroke,
    curve.move(point(base, y - spread)),
    curve.line(point(tip, y)),
    curve.line(point(base, y + spread)),
    curve.close(),
  ))
}

#let label(x, y, body, size: 20, weight: "regular", style: "normal") = {
  at(x, y, text(size: size * unit, weight: weight, style: style, body))
}

#let circuit(top, line-y, letter-y, letter) = {
  at(199.14, top, rect(
    width: 98.57 * unit,
    height: 101.43 * unit,
    fill: circuit-fill,
    stroke: 1.8 * unit + circuit-border,
  ))
  label(43, line-y - 5, [NODE ID])
  label(377, line-y - 5, [NODE ID])
  arrow(137.61, 182.95, 195.21, line-y, 4.46, 2.7, black)
  arrow(297.70, 350.73, 362.99, line-y, 4.46, 2.7, black)
  label(236, letter-y, letter, size: 36, style: "italic")
}

#circuit(152.69, 203.405, 191.5, [P])
#circuit(282.82, 334.142, 321.5, [S])
#label(185, 125, [(predecessor)], size: 21.6)
#label(196, 400, [(successor)], size: 21.6)

#let vertex(x, color) = at(x, 93, ellipse(
  width: 55.47 * unit,
  height: 55.21 * unit,
  fill: color,
  stroke: 1.09 * unit + vertex-border,
))

#vertex(478.26, source-fill)
#vertex(562.11, balanced-fill)
#vertex(645.97, balanced-fill)
#vertex(785.29, balanced-fill)
#vertex(868.98, sink-fill)

#label(498, 115, [0], size: 18, style: "italic")
#label(508, 114, [n], size: 12, style: "italic")
#label(581, 114, [v], size: 18, style: "italic")
#label(592, 126, [1], size: 12, style: "italic")
#label(665, 114, [v], size: 18, style: "italic")
#label(675, 126, [2], size: 12, style: "italic")
#label(808, 114.5, [u], size: 18, style: "italic")
#label(894, 114.5, [t], size: 18, style: "italic")

#for x in (718.49, 740.72, 762.94) {
  at(x, 116.86, rect(width: 5.48 * unit, height: 5.48 * unit, fill: graph-edge))
}
#arrow(533.73, 556.11, 560.64, 120.606, 1.65, 1, graph-edge)
#arrow(617.59, 639.97, 644.50, 120.606, 1.65, 1, graph-edge)
#arrow(840.76, 862.98, 867.52, 120.606, 1.65, 1, graph-edge)

#label(524, 207, [Checking directed edge :], size: 23.8, weight: "bold")
#label(524, 322.2, [Checking sink #text(style: "italic")[t] :], size: 23.8, weight: "bold")

#let equation(x, y, expression) = {
  at(x, y, text(size: 33 * unit, expression))
}

#equation(568, 262.5, $P(v_2) = v_1 #h(9 * unit) and #h(10 * unit) S(v_1) = v_2$)
#equation(557, 380.5, $P(t) = u #h(14 * unit) and #h(17 * unit) u != t #h(14 * unit) and$)
#equation(561, 432, $S(u) = t #h(14 * unit) and #h(16 * unit) S(t) = t$)
