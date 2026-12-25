// Cover graphic: a large, faded, fully connected neural network. One path
// through it is drawn slightly stronger. Placement, tilt and the title are
// set in main.typ.
#import "../style.typ": *

#let sizes = (5, 8, 9, 9, 7, 4, 2)
#let dx = 3.4          // distance between layers
#let dy = 1.55         // distance between nodes of a layer
#let r = 0.36          // node radius
#let path = (2, 3, 5, 4, 3, 1, 0)   // highlighted node index in each layer

#let pos(l, i) = (l * dx, (i - (sizes.at(l) - 1) / 2) * dy)

#let edge-col = c.blue.lighten(82%)
#let node-col = c.blue.lighten(66%)
#let hi-col = c.blue.lighten(52%)

#cetz.canvas(length: 1.55cm, {
  import cetz.draw: *
  for l in range(sizes.len() - 1) {
    for i in range(sizes.at(l)) {
      for j in range(sizes.at(l + 1)) {
        line(pos(l, i), pos(l + 1, j), stroke: (paint: edge-col, thickness: 0.6pt))
      }
    }
  }
  for l in range(sizes.len() - 1) {
    line(pos(l, path.at(l)), pos(l + 1, path.at(l + 1)), stroke: (paint: hi-col, thickness: 2pt))
  }
  for l in range(sizes.len()) {
    for i in range(sizes.at(l)) {
      let on = path.at(l) == i
      circle(pos(l, i), radius: r, fill: if on { c.blue.lighten(70%) } else { white },
             stroke: (paint: if on { hi-col } else { node-col }, thickness: 1.2pt))
    }
  }
})
