// Unit balls of the Minkowski distances for p = 1, 2, infinity.
#import "../style.typ": *

#diagram(length: 1.3cm, {
  import cetz.draw: *
  line((-1.45, 0), (1.45, 0), stroke: (paint: c.muted, thickness: w.thin), mark: (end: "stealth", fill: c.muted, scale: 0.5))
  line((0, -1.45), (0, 1.45), stroke: (paint: c.muted, thickness: w.thin), mark: (end: "stealth", fill: c.muted, scale: 0.5))
  rect((-1, -1), (1, 1), stroke: (paint: c.green, thickness: w.data))
  circle((0, 0), radius: 1, stroke: (paint: c.blue, thickness: w.data))
  line((1, 0), (0, 1), (-1, 0), (0, -1), close: true, stroke: (paint: c.red, thickness: w.data))
  content((1, -0.05), anchor: "north-west", text(fill: c.muted)[1])
  content((-0.05, 1), anchor: "south-east", text(fill: c.muted)[1])
  let key = ((c.red, $r = 1$), (c.blue, $r = 2$), (c.green, $r = infinity$))
  for (i, (col, lab)) in key.enumerate() {
    let y = 0.5 - i * 0.42
    line((1.75, y), (2.1, y), stroke: (paint: col, thickness: w.data))
    content((2.2, y), anchor: "west", lab)
  }
})
