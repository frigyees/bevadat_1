// Exercise data, schematically: a few distinguishing attributes and many noise
// attributes; a mark is a value of 1.
#import "../style.typ": *

#diagram(length: 1cm, {
  import cetz.draw: *
  let (dw, nw, h) = (1.3, 5.2, 3.6)
  rect((0, 0), (dw + nw, h), stroke: (paint: c.ink, thickness: w.axis))
  line((dw, 0), (dw, h), stroke: (paint: c.ink, thickness: w.axis))
  line((0, h / 2), (dw + nw, h / 2), stroke: (paint: c.ink, thickness: w.axis))
  // Distinguishing attributes: class A has 1s in the left columns, class B in the right ones.
  for (i, x) in (0.2, 0.4, 0.6).enumerate() {
    line((x, h - 0.15 - i * 0.5), (x, h - 0.6 - i * 0.5), stroke: (paint: c.blue, thickness: w.data))
  }
  for (i, x) in (0.75, 0.95, 1.15).enumerate() {
    line((x, h / 2 - 0.15 - i * 0.5), (x, h / 2 - 0.6 - i * 0.5), stroke: (paint: c.red, thickness: w.data))
  }
  // Noise attributes: 1s at random, with the same frequency in both classes.
  let noise = ((1.8, 3.3), (2.6, 3.2), (3.4, 3.35), (5.9, 3.1), (2.0, 2.8), (3.1, 2.65), (4.3, 2.9),
               (5.1, 2.4), (1.7, 2.1), (2.7, 2.0), (3.9, 2.2), (4.8, 1.95), (6.1, 2.25),
               (2.2, 1.5), (3.3, 1.35), (4.4, 1.45), (5.6, 1.6), (1.9, 0.9), (2.9, 0.75),
               (4.0, 1.0), (5.0, 0.7), (6.0, 0.85), (3.6, 0.3), (5.4, 0.25))
  for p in noise { line(p, (p.at(0), p.at(1) - 0.22), stroke: (paint: c.muted, thickness: w.axis)) }
  content((dw / 2, h), anchor: "south", align(center, note(text(fill: c.ink)[megkülönböztető])))
  content((dw + nw / 2, h), anchor: "south", note(text(fill: c.ink)[zajos attribútumok]))
  content((dw + nw, h * 3 / 4), anchor: "west", [A osztály])
  content((dw + nw, h / 4), anchor: "west", [B osztály])
  content((0, h / 2), anchor: "east", note(text(fill: c.ink)[rekordok]))
})
