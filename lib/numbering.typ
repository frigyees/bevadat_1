// Section-relative numbering, shared by theorem-like environments, equations
// and image figures.
// Both counters restart at every level-1 heading (see `numbering-rules`).

// Numbers like "3.2": current level-1 section, then the element's own count.
#let by-section(..n) = numbering("1.1", counter(heading).get().first(), ..n)

// Equations are numbered "(3.4)", but only when they carry a label.
#let eq-numbering(..n) = "(" + by-section(..n) + ")"

#let numbering-rules(doc) = {
  // Restart per-section counters at each chapter-level heading.
  show heading.where(level: 1): it => {
    counter(figure.where(kind: "thm")).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(math.equation).update(0)
    it
  }

  // Number every display, then strip the number from unlabelled ones and
  // step the counter back, so only labelled equations consume a number.
  show figure.where(kind: image): set figure(numbering: by-section)
  set math.equation(numbering: eq-numbering, supplement: none)
  show math.equation.where(block: true): it => {
    if it.has("label") or it.numbering == none { it } else {
      counter(math.equation).update(n => n - 1)
      math.equation(it.body, block: true, numbering: none)
    }
  }
  doc
}
