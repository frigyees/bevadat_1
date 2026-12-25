// Exercise data: class B inside an ellipse and outside a larger one, class A in
// the ring between; the grid gives the five-interval discretisation of X and Y.
#import "../style.typ": *

#diagram(length: 0.62cm, {
  import cetz.draw: *
  let (cx, cy) = (5, 3.6)
  rect((0, 0), (10, 7.2), fill: c.red-fill, stroke: none)
  circle((cx, cy), radius: (3.2, 2.3), fill: c.blue-fill, stroke: (paint: c.ink, thickness: w.axis))
  circle((cx, cy), radius: (1.5, 1.05), fill: c.red-fill, stroke: (paint: c.ink, thickness: w.axis))
  for x in (cx - 3.2, cx - 1.5, cx + 1.5, cx + 3.2) {
    line((x, 0), (x, 7.2), stroke: (paint: c.muted, thickness: w.thin, dash: "dashed"))
  }
  for y in (cy - 2.3, cy - 1.05, cy + 1.05, cy + 2.3) {
    line((0, y), (10, y), stroke: (paint: c.muted, thickness: w.thin, dash: "dashed"))
  }
  line((0, 0), (10.4, 0), mark: arrow-mark)
  line((0, 0), (0, 7.6), mark: arrow-mark)
  content((10.4, 0), anchor: "west", $X$)
  content((0, 7.6), anchor: "south", $Y$)
  let xs = (0, cx - 3.2, cx - 1.5, cx + 1.5, cx + 3.2, 10)
  let ys = (0, cy - 2.3, cy - 1.05, cy + 1.05, cy + 2.3, 7.2)
  for i in range(5) {
    content(((xs.at(i) + xs.at(i + 1)) / 2, 0), anchor: "north", note[#(i + 1)])
    content((0, (ys.at(i) + ys.at(i + 1)) / 2), anchor: "east", note[#(i + 1)])
  }
  content((cx, cy), [B])
  content((cx, cy + 1.65), [A])
  content((1.2, 6.5), [B])
})
