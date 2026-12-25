// Matrix factorisation: the sparse rating matrix as a product of two thin factors.
#import "../style.typ": *

#diagram(length: 0.42cm, {
  import cetz.draw: *
  let (m, n, k) = (6, 9, 2)
  let (ri, cj) = (2, 5)          // highlighted user row and item column (0-based from the top/left)
  let box(o, wd, ht, name) = rect(o, (o.at(0) + wd, o.at(1) + ht), stroke: (paint: c.ink, thickness: w.axis), name: name)
  // X: observed cells shaded, the predicted cell (i, j) highlighted.
  let obs = ((0,0),(0,3),(0,7),(1,1),(1,4),(2,0),(2,2),(2,8),(3,3),(3,6),(4,1),(4,5),(4,7),(5,2),(5,8))
  for (r, col) in obs {
    rect((col, m - r - 1), (col + 1, m - r), fill: c.faint, stroke: none)
  }
  rect((cj, m - ri - 1), (cj + 1, m - ri), fill: c.gold, stroke: none)
  box((0, 0), n, m, "X")
  content((n / 2, m), anchor: "south", $X$)
  content((n / 2, 0), anchor: "north", note[$n$ tétel])
  content((0, m / 2), anchor: "east", note[$m$])
  content((n + 1, m / 2), $approx$)
  // U: m x K
  let ux = n + 2
  rect((ux, m - ri - 1), (ux + k, m - ri), fill: c.gold-fill, stroke: none)
  box((ux, 0), k, m, "U")
  content((ux + k / 2, m), anchor: "south", $U$)
  content((ux + k / 2, 0), anchor: "north", note[$K$])
  content((ux + k / 2, m - ri - 0.5), $u_i$)
  // V: K x n
  let vx = ux + k + 1
  let vy = m - k
  rect((vx + cj, vy), (vx + cj + 1, vy + k), fill: c.gold-fill, stroke: none)
  box((vx, vy), n, k, "V")
  content((vx + n / 2, m), anchor: "south", $V$)
  content((vx + n, vy + k / 2), anchor: "west", note[$K$])
  content((vx + cj + 0.5, vy + k / 2), $v_j$)
  content((cj + 0.5, -1.6), anchor: "north", text(fill: c.gold)[$hat(x)_(i j) = u_i^T v_j$])
})
