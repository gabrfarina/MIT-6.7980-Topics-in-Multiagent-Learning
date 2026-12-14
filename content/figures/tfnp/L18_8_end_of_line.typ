// Coordinates follow the reference SVG's 960 × 540 view box.
#import "../libs/typography.typ": figure-font, figure-style

#set page(width: 432pt, height: 243pt, margin: 0pt, fill: white)
#set text(font: ("Arial", figure-font))
#show: figure-style

#let unit = 0.45pt
#let point(x, y) = (x * unit, y * unit)
#let at(x, y, body) = place(top + left, dx: x * unit, dy: y * unit, body)

#let source = rgb("#f4cccc")
#let sink = rgb("#fff2cc")
#let balanced = rgb("#d9ead3")
#let edge = rgb("#595959")
#let outline = 1.35 * unit + edge

#let node(x, y, number, color, stroke: outline) = {
  at(x - 50, y - 51.7, ellipse(
    width: 100 * unit, height: 103.4 * unit, fill: color, stroke: stroke,
    align(center + horizon, text(size: 42 * unit, str(number))),
  ))
}

#let shaft(..segments) = at(0, 0, curve(stroke: 4 * unit + edge, ..segments))
#let arrowhead(base-top, tip, base-bottom) = at(0, 0, curve(
  fill: edge, stroke: 3.5 * unit + edge,
  curve.move(base-top), curve.line(tip), curve.line(base-bottom), curve.close(),
))

// The first two paths slope in different directions through the staggered nodes.
#shaft(curve.move(point(456.2, 177.2)), curve.line(point(542.7, 131.8)))
#arrowhead(point(545.8, 137.7), point(559, 123.3), point(539.6, 125.9))
#shaft(curve.move(point(664.1, 120.5)), curve.line(point(740.9, 144.9)))
#arrowhead(point(738.9, 151.3), point(758.4, 150.5), point(742.9, 138.6))
#shaft(curve.move(point(588.3, 291.6)), curve.line(point(641.7, 269.5)))
#arrowhead(point(644.2, 275.7), point(658.7, 262.5), point(639.2, 263.3))

// The two arcs travel in opposite directions between vertices 2 and 5.
#shaft(
  curve.move(point(471.6, 464)),
  curve.cubic(point(471.6, 490), point(534, 507), point(580.2, 497.3)),
)
#arrowhead(point(582.4, 503.6), point(597.4, 491), point(577.8, 491.1))
#shaft(
  curve.move(point(602.9, 415.8)),
  curve.cubic(point(602.9, 390), point(515, 351), point(490, 376)),
)
#arrowhead(point(483.5, 369.5), point(476, 390), point(496.5, 382.5))

#node(420.9, 213.8, 0, source, stroke: 1.35 * unit + rgb("#073763"))
#node(614.2, 120.5, 1, balanced)
#node(436.3, 427.4, 2, balanced)
#node(814, 152.3, 3, sink)
#node(538.3, 291.6, 4, source)
#node(638.2, 452.3, 5, balanced)
#node(714.1, 260.3, 6, sink)
#node(840.2, 343.3, 7, balanced)

#at(77.9, 11.9, rect(width: 255 * unit, height: 192.1 * unit, stroke: 2.31 * unit))
#at(89, 19, text(size: 24 * unit, weight: "bold")[Vertex color key])
#for (y, color, label) in (
  (81.4, source, [SOURCE]),
  (126.1, sink, [SINK]),
  (170.9, balanced, [BALANCED]),
) {
  at(99, y - 14.9, ellipse(
    width: 28.7 * unit, height: 29.8 * unit, fill: color,
    stroke: 1.48 * unit + rgb("#073763"),
  ))
  at(150, y - 11, text(size: 22 * unit, label))
}
