// The network of the worked backpropagation example, with its forward values.
#import "../style.typ": *

#diagram(length: 1cm, {
  import cetz.draw: *
  let r = 0.34
  let pos = (x: (0, 0), h: (2.2, 0), a1: (4.4, 0.85), a2: (4.4, -0.85), y: (6.6, 0))
  let lab = (x: $x$, h: $h$, a1: $a_1$, a2: $a_2$, y: $hat(y)$)
  let val = (x: [1], h: [1], a1: [2], a2: [1], y: [3])
  for (k, p) in pos {
    node(p, k, lab.at(k), r: r, fill: if k == "x" { white } else { c.blue-fill })
    content((p.at(0), p.at(1) + r), anchor: "south", text(fill: c.gold)[#val.at(k)])
  }
  let edges = (("x", "h", $w = 1$, "south"), ("h", "a1", $u_1 = 2$, "south-east"),
               ("h", "a2", $u_2 = 1$, "north-east"), ("a1", "y", $v_1 = 1$, "south-west"),
               ("a2", "y", $v_2 = 1$, "north-west"))
  for (a, b, l, anc) in edges {
    let (p, q) = (pos.at(a), pos.at(b))
    edge(p, q, r1: r, r2: r)
    let m = ((p.at(0) + q.at(0)) / 2, (p.at(1) + q.at(1)) / 2)
    content(m, anchor: anc, l)
  }
  content((7.15, 0), anchor: "west", [$y = 2$])
})
