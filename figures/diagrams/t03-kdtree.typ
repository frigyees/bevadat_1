// The k-d tree of the exercise: the plane partition and the search for (7, 4).
#import "../style.typ": *

#diagram(length: 0.5cm, {
  import cetz.draw: *
  let pts = ((1, 9), (2, 3), (4, 1), (3, 7), (5, 4), (6, 8), (7, 2), (8, 8), (7, 9), (9, 6))
  rect((0, 0), (10, 10), stroke: (paint: c.muted, thickness: w.thin))
  line((6, 0), (6, 10), stroke: (paint: c.ink, thickness: w.data))
  line((0, 4), (6, 4), stroke: (paint: c.ink, thickness: w.axis))
  line((6, 8), (10, 8), stroke: (paint: c.ink, thickness: w.axis))
  content((6, 10), anchor: "south", $x = 6$)
  content((0, 4), anchor: "east", $y = 4$)
  content((10, 8), anchor: "west", $y = 8$)
  circle((7, 4), radius: 2, stroke: (paint: c.gold, thickness: w.axis, dash: "dashed"))
  for p in pts { dot(p) }
  for p in ((7, 2), (5, 4)) {
    circle(p, radius: point-r * 2.1, stroke: (paint: c.gold, thickness: w.axis))
  }
  dot((7, 4), fill: c.gold)
  content((7.25, 4), anchor: "west", text(fill: c.gold)[$q$])
  for i in range(0, 11, step: 2) {
    content((i, 0), anchor: "north", note[#i])
  }
})
