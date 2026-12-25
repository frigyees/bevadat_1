// The burglary network of the exercise.
#import "../style.typ": *

#diagram(length: 1cm, {
  import cetz.draw: *
  let pos = (B: (0, 1.6), E: (3, 1.6), A: (1.5, 0.6), J: (0, -0.4), M: (3, -0.4))
  let names = (B: [betörés], E: [földrengés], A: [riasztó], J: [John hív], M: [Mary hív])
  for (k, p) in pos { node(p, k, [$#k$], fill: c.blue-fill) }
  for (a, b) in (("B", "A"), ("E", "A"), ("A", "J"), ("A", "M")) {
    edge(pos.at(a), pos.at(b))
  }
  content((-0.45, 1.6), anchor: "east", names.B)
  content((3.45, 1.6), anchor: "west", names.E)
  content((1.95, 0.6), anchor: "west", names.A)
  content((-0.45, -0.4), anchor: "east", names.J)
  content((3.45, -0.4), anchor: "west", names.M)
})
