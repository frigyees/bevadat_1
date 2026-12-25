// Exercise data: points in the plane labelled with their target values.
#import "../style.typ": *

#diagram(length: 0.75cm, {
  import cetz.draw: *
  let pts = (((2.3, 5.0), "0.4"), ((4.5, 4.0), "0.3"), ((1.25, 2.95), "0.1"), ((2.3, 2.95), "0.12"),
             ((5.3, 2.4), "0.3"), ((6.6, 2.95), "0.4"), ((1.25, 1.9), "0.1"), ((3.4, 1.9), "0.12"),
             ((2.3, 0.9), "0.11"), ((3.4, 0.9), "0.11"), ((5.55, 0.9), "0.35"))
  line((0, 0), (7.6, 0), mark: arrow-mark)
  line((0, 0), (0, 5.8), mark: arrow-mark)
  content((7.6, 0), anchor: "west", $x_1$)
  content((0, 5.8), anchor: "south", $x_2$)
  for (p, v) in pts {
    dot(p)
    content((p.at(0) + 0.12, p.at(1)), anchor: "west", note(text(fill: c.ink, v)))
  }
})
