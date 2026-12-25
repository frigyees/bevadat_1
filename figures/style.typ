// Native (CeTZ) diagrams: shared palette and helpers.
// Values come from style.toml, which the Python plots read as well.
#import "@preview/cetz:0.4.2"

#let style = toml("style.toml")
#let c = style.color.pairs().map(((k, v)) => (k, rgb(v))).to-dict()
#let pt-of(x) = x * 1pt
#let w = (
  thin: pt-of(style.stroke.thin),
  axis: pt-of(style.stroke.axis),
  data: pt-of(style.stroke.data),
)
#let point-r = pt-of(style.mark.point) / 2

// Every diagram is drawn inside this canvas, so labels share the plot font size.
// Note: `import cetz.draw: *` brings in functions named `fill` and `stroke`;
// helpers below import names selectively so their parameters are not shadowed.
#let diagram(length: 1cm, body) = {
  set text(size: pt-of(style.font.label), fill: c.ink)
  cetz.canvas(length: length, {
    import cetz.draw: *
    set-style(stroke: (paint: c.ink, thickness: w.axis), content: (padding: 2pt))
    body
  })
}

// A data point: filled disc (class 1) or filled triangle (class 2).
#let dot(pos, fill: c.blue, ..args) = cetz.draw.circle(pos, radius: point-r, fill: fill, stroke: none, ..args)
#let tri(pos, fill: c.red) = {
  import cetz.draw: group, translate, line
  let r = point-r * 1.25
  group({
    translate(pos)
    line((0pt, r), (r * 0.866, -r / 2), (-r * 0.866, -r / 2), close: true, fill: fill, stroke: none)
  })
}

// A graph node with a centred label.
#let node(pos, name, label, fill: white, r: 0.32) = {
  import cetz.draw: circle, content
  circle(pos, radius: r, fill: fill, stroke: (paint: c.ink, thickness: w.axis), name: name)
  content(pos, label)
}
#let arrow-mark = (end: "stealth", fill: c.ink, scale: 0.6)

// A straight edge between two circular nodes of radius r1 and r2 (canvas units),
// shortened so it meets the circles' borders instead of their centres.
#let edge(p, q, r1: 0.32, r2: 0.32, arrow: true, gap: 0.04, ..args) = {
  let (dx, dy) = (q.at(0) - p.at(0), q.at(1) - p.at(1))
  let d = calc.sqrt(dx * dx + dy * dy)
  let (ux, uy) = (dx / d, dy / d)
  let a = (p.at(0) + ux * (r1 + gap), p.at(1) + uy * (r1 + gap))
  let b = (q.at(0) - ux * (r2 + gap), q.at(1) - uy * (r2 + gap))
  cetz.draw.line(a, b, mark: if arrow { arrow-mark } else { none }, ..args)
}

// Small secondary text (counts, values) next to a mark.
#let note(body) = text(size: pt-of(style.font.tick), fill: c.muted, body)
