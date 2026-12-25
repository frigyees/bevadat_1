// Page, type and heading setup, the title/contents block, and the `notes`
// template that main.typ applies with `#show: notes.with(..)`.

#import "numbering.typ": numbering-rules
#import "thm.typ": thm-rules

// Layout switch: keep exactly one of these two lines uncommented.
#let p = (columns: 1, margin: (x: 2.6cm, y: 2.5cm), size: 11pt, leading: 0.66em, gap: 1.2em, h1: 12.5pt, raw: 8.6pt, raw-inset: 1.2em, caption: 9.5pt)
// #let p = (columns: 2, margin: (x: 1.8cm, y: 2cm), size: 10pt, leading: 0.6em, gap: 1.1em, h1: 11.5pt, raw: 8pt, raw-inset: 0.8em, caption: 9pt)

// Title block, optionally followed by the table of contents on the same page.
#let front(title, subtitle, author, date, toc) = {
  align(center)[
    #text(size: 15pt, title)
    #if subtitle != none [ \ #v(0.3em) #subtitle ]
    #if author != none or date != none [
      \ #v(0.2em) #(author, date).filter(x => x != none).join[, ]
    ]
  ]
  v(0.8em)
  if toc {
    // Contents entries: line spacing within a chapter, one unit before each.
    show outline.entry: set block(spacing: p.leading)
    show outline.entry.where(level: 1): set block(above: p.gap)
    show outline.entry.where(level: 1): strong
    outline(depth: 2, indent: auto)
  }
}

// Optional cover: a full-bleed page of its own (no margins, no number);
// the cover content places its parts itself. Page numbering starts at 1 on
// the following page.
#let cover-page(body) = {
  page(numbering: none, margin: 0pt, body)
  counter(page).update(1)
}

#let notes(title: [Untitled], subtitle: none, author: none, date: none,
           toc: true, lang: "en", cover: none, doc) = {
  set document(title: title)
  set page(paper: "a4", margin: p.margin, numbering: "1")
  set text(font: "TeX Gyre Pagella", size: p.size, lang: lang)
  show math.equation: set text(font: "New Computer Modern Math")

  // Vertical rhythm. One unit, `p.gap`, separates every pair of consecutive
  // blocks in the text flow: paragraphs, environments, proofs, displays,
  // lists, tables. Paragraphs are not indented, so a paragraph looks the same
  // whether it follows text, a display or an environment. A display belongs to
  // its paragraph and gets a smaller fixed fraction of the unit, so text after
  // it reads as a continuation rather than a new paragraph. Headings use fixed
  // multiples of the unit: more space above than below, binding each heading
  // to the text it introduces.
  set par(justify: true, leading: p.leading, spacing: p.gap, first-line-indent: 0em)
  set block(spacing: p.gap)
  show math.equation.where(block: true): set block(spacing: 0.75 * p.gap)

  // Level 1: enlarged bold. Level 2: body-size bold. Level 3: body-size italic.
  set heading(numbering: "1.1")
  show heading: set text(size: p.size, weight: "bold")
  show heading.where(level: 1): set text(size: p.h1)
  show heading.where(level: 1): set block(above: 2.5 * p.gap, below: 1.25 * p.gap)
  // Pending floating figures are placed before a new chapter starts, so a
  // figure never drifts into the next chapter.
  show heading.where(level: 1): it => { place.flush(); it }
  show heading.where(level: 2): set block(above: 2 * p.gap, below: p.gap)
  show heading.where(level: 3): set text(weight: "regular", style: "italic")
  show heading.where(level: 3): set block(above: 1.5 * p.gap, below: p.gap)

  show raw: set text(font: "DejaVu Sans Mono", size: p.raw)
  show raw.where(block: true): block.with(inset: (left: p.raw-inset, y: 0.4em))
  show figure.caption: set text(size: p.caption)
  // Image figures: a bold head, then the caption text, centred under the
  // figure. Hungarian puts the number first ("3.2. ábra."), English after
  // the supplement ("Figure 3.2.").
  show figure.where(kind: image): set figure(gap: 0.9em)
  show figure.caption.where(kind: image): it => context {
    let n = it.counter.display(it.numbering)
    let head = if text.lang == "hu" [#n. #it.supplement.] else [#it.supplement #n.]
    set par(justify: false)
    block(width: 100%, inset: (x: 2em), align(center)[#strong(head) #it.body])
  }
  set table(stroke: none)

  // Environment and numbering rules come after the set rules above, so that
  // the spacing rules reach the environments they build.
  show: thm-rules
  show: numbering-rules

  // Front matter spans the page; with a contents list the body starts afresh.
  if cover != none { cover-page(cover) }
  front(title, subtitle, author, date, toc)
  if toc { pagebreak(weak: true) }
  if p.columns == 1 { doc } else { columns(p.columns, gutter: 1.4em, doc) }
}
