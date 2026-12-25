// Maximum-margin separating line, its margin lines and the support vectors.
#import "../style.typ": *

#diagram(length: 0.75cm, {
  import cetz.draw: *
  // Hyperplane x + y = 0; margin lines x + y = +-1.2 (normalised to w^T x + b = +-1).
  let seg(k) = ((-1.9 + k / 2, 1.9 + k / 2), (1.9 + k / 2, -1.9 + k / 2))
  line(..seg(0), stroke: (paint: c.ink, thickness: w.data))
  line(..seg(1.2), stroke: (paint: c.muted, thickness: w.axis, dash: "dashed"))
  line(..seg(-1.2), stroke: (paint: c.muted, thickness: w.axis, dash: "dashed"))
  let blues = ((-0.6, -0.6), (-1.2, 0), (-1.7, -1.1), (-0.6, -2.0), (-2.2, -0.2), (-1.4, -1.7))
  let reds = ((0.6, 0.6), (0.1, 1.1), (1.5, 0.6), (0.9, 1.7), (1.9, 1.5), (0.4, 2.1))
  for p in blues { dot(p) }
  for p in reds { tri(p) }
  for p in ((-0.6, -0.6), (-1.2, 0), (0.6, 0.6)) {
    circle(p, radius: point-r * 2.2, stroke: (paint: c.ink, thickness: w.thin))
  }
  // Margin width, perpendicular to the lines.
  line((0.6, -1.8), (1.8, -0.6), stroke: (paint: c.ink, thickness: w.thin),
       mark: (start: "stealth", end: "stealth", fill: c.ink, scale: 0.45))
  content((1.8, -0.6), anchor: "south-west", $2 slash norm(bold(w))$)
  content((-2.0, 2.05), anchor: "south-east", $bold(w)^T bold(x) + b = 0$)
  content((2.5, -1.3), anchor: "north-west", text(fill: c.muted)[$+1$])
  content((1.3, -2.5), anchor: "north-west", text(fill: c.muted)[$-1$])
})
