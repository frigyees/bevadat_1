#import "lib/layout.typ": notes

#show: notes.with(
  title: [Bevezetés az adattudományba 1],
  subtitle: [vizsgajegyzet],
  lang: "hu",
  toc: true,
  cover: {
    // Full-bleed page: the network runs off the edges, the title sits
    // in the bottom right corner.
    place(center + horizon, dx: 0.6cm, dy: -4.4cm,
      rotate(-24deg, reflow: false, include "figures/diagrams/cover.typ"))
    place(bottom + right, dx: -2.4cm, dy: -2.8cm, align(right, {
      set par(leading: 0.3em)
      text(size: 40pt, weight: "bold")[Bevezetés az \ adattudományba 1]
    }))
  },
)

// Tables: a rule under the header row, compact text.
#set table(stroke: (x, y) => if y == 0 { (bottom: 0.5pt) }, inset: (x: 5pt, y: 3.5pt))
#show table: set text(size: 10pt)
#show table: set par(justify: false)
#set list(indent: 0.6em)
#set enum(indent: 0.6em)

#include "sections/t01.typ"
#include "sections/t02.typ"
#include "sections/t03.typ"
#include "sections/t04.typ"
#include "sections/t05.typ"
#include "sections/t06.typ"
#include "sections/t07.typ"
#include "sections/t08.typ"
#include "sections/t09.typ"
#include "sections/t10.typ"
#include "sections/t11.typ"
#include "sections/t12.typ"
#include "sections/t13.typ"
#include "sections/t14.typ"
#include "sections/t15.typ"
#include "sections/t16.typ"
