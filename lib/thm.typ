// Theorem-like environments. All kinds share one counter, numbered by section.
// Fragments import this file: #import "../lib/thm.typ": *
//   #theorem(name: [Yoneda])[Statement.] <yoneda>     ... by @yoneda
//   #proof[Argument.]                                 #proof(name: [of @yoneda])[...]
// New kind: one line, e.g. `#let conjecture = env[Conjecture]`.

#import "numbering.typ": by-section

// Each environment is a figure of kind "thm", which is what makes @refs work.
#let env(supplement) = (name: none, body) => figure(
  kind: "thm", supplement: supplement, numbering: by-section, outlined: false,
  { if name != none [ (#name)]; strong[.]; [ ]; body },
)

#let definition  = env[Definition]
#let theorem     = env[Theorem]
#let lemma       = env[Lemma]
#let proposition = env[Proposition]
#let corollary   = env[Corollary]
#let remark      = env[Remark]
#let example     = env[Example]

#let proof(name: none, body) = block(width: 100%)[
  _Proof#if name != none [ #name]._ #body #h(1fr) $square.stroked$
]

#let thm-rules(doc) = {
  // Spacing comes from the global block rule in layout.typ.
  show figure.where(kind: "thm"): set block(breakable: true)
  // Head: bold name and number, regular-weight note (amsthm). Body upright.
  show figure.where(kind: "thm"): it => block(width: 100%, align(left)[
    #strong[#it.supplement #context it.counter.display(it.numbering)]#it.body
  ])
  doc
}
