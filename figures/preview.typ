// Contact sheet of all native diagrams, for iterating on them in isolation.
// typst compile --root . --font-path fonts figures/preview.typ
#set page(width: 17cm, height: auto, margin: 0.6cm)
#set text(font: "TeX Gyre Pagella", size: 11pt)
#show math.equation: set text(font: "TeX Gyre Pagella Math")
#for f in ("t02-unit-balls", "t03-kdtree", "t05-alarm", "t07-svm-margin", "t08-nn-chain", "t13-factorization", "t14-lattice", "t16-web-graph", "t05-noise-attributes", "t05-ellipse-ring", "t06-regression-points", "t10-kmeans-shapes", "cover") {
  block(breakable: false)[#text(size: 7pt, f) #align(center, include "/figures/diagrams/" + f + ".typ") #v(4mm)]
}
