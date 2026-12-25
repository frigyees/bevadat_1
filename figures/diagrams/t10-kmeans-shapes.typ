// Exercise data: five point clouds, each uniform on the drawn shapes.
#import "../style.typ": *

#diagram(length: 0.5cm, {
  import cetz.draw: *
  let blob(p, r) = circle(p, radius: r, fill: c.blue-fill, stroke: (paint: c.ink, thickness: w.axis))
  let panels = (
    ("(a)", $K = 2$, { blob((1.6, 1.6), 1.6) }),
    ("(b)", $K = 3$, { blob((0.7, 1.6), 0.7); blob((3.3, 1.6), 0.7) }),
    ("(c)", $K = 3$, { blob((0.8, 1.6), 0.8); blob((2.4, 1.6), 0.8) }),
    ("(d)", $K = 2$, { blob((1.8, 2.2), (1.8, 0.45)); blob((1.8, 1.0), (1.8, 0.45)) }),
    ("(e)", $K = 3$, { blob((1.5, 1.2), 1.2); blob((0.75, 3.0), 0.5); blob((2.25, 3.0), 0.5) }),
  )
  let x = 0
  for (tag, k, body) in panels {
    group({ translate((x, 0)); body })
    content((x + 1.7, -0.35), anchor: "north", [#tag #h(0.2em) #k])
    x += 5
  }
})
