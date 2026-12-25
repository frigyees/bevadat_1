// The five-page web graph; node size follows the stationary distribution.
#import "../style.typ": *

#diagram(length: 1cm, {
  import cetz.draw: *
  let pi = (v1: 2, v2: 3, v3: 1.5, v4: 1.5, v5: 3)      // times 1/11
  let r(k) = 0.26 + 0.12 * (pi.at(k) - 1.5) / 1.5
  let pos = (v1: (0, 1), v2: (2, 2), v3: (1, -0.6), v4: (3, -0.6), v5: (4, 1))
  let lab = (v1: $v_1$, v2: $v_2$, v3: $v_3$, v4: $v_4$, v5: $v_5$)
  let straight = (("v1", "v2"), ("v1", "v3"), ("v2", "v5"), ("v3", "v2"),
                  ("v4", "v1"), ("v4", "v2"), ("v4", "v3"), ("v5", "v4"))
  for (a, b) in straight { edge(pos.at(a), pos.at(b), r1: r(a), r2: r(b)) }
  // v5 -> v1 arcs over the top so that it crosses no other edge.
  bezier((3.72, 1.32), (0.28, 1.32), (3.2, 3.3), (0.8, 3.3), mark: arrow-mark)
  for (k, p) in pos {
    circle(p, radius: r(k), fill: c.gold-fill, stroke: (paint: c.ink, thickness: w.axis))
    content(p, lab.at(k))
  }
  let side = (v1: "east", v2: "west", v3: "east", v4: "west", v5: "west")
  let off = (v1: (-1, 0), v2: (1, 0), v3: (-1, 0), v4: (1, 0), v5: (1, 0))
  for (k, p) in pos {
    let o = off.at(k)
    content((p.at(0) + o.at(0) * (r(k) + 0.06), p.at(1)), anchor: side.at(k),
            note[$#str(pi.at(k))\/11$])
  }
})
