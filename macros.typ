// Document-specific environments and helpers (Hungarian labels).
#import "lib/thm.typ": env

// Figures. Native diagrams live in figures/diagrams/*.typ; plots are PDFs
// written by figures/plots/*.py into figures/generated/. Both are placed at
// their natural size, so their text matches the figure style exactly.
//   #abra(plot("t04-roc"))[Caption.] <fig-roc>    ... (#fref(<fig-roc>) ábra)
// Figures that belong to an exercise statement stay in the flow, right before
// the exercise: #abra(placement: none, ...).
#let diagram(name) = include "figures/diagrams/" + name + ".typ"
#let plot(name) = image("figures/generated/" + name + ".pdf")
#let abra(body, caption, placement: auto) = figure(body, caption: caption, supplement: [ábra], placement: placement)
// Bare figure number with its trailing dot, for parenthetical references.
#let fref(label) = [#ref(label, supplement: none).]

#let definicio  = env[Definíció]
#let tetel      = env[Tétel]
#let allitas    = env[Állítás]
#let pelda      = env[Példa]
#let feladat    = env[Feladat]
#let megjegyzes = env[Megjegyzés]

// Unnumbered trailers, closed by an end mark.
#let trailer(label) = (name: none, body) => block(width: 100%)[
  _#label#if name != none [ (#name)]._ #body #h(1fr) $square.stroked$
]
#let biz      = trailer[Bizonyítás]
#let megoldas = trailer[Megoldás]

// Outline for the oral answer, set as an ordinary paragraph.
#let vazlat(body) = [_A felelet vázlata._ #body]

// Marks material that the topic list names but the slides do not cover.
#let kieg(body) = [(_#body _)]
