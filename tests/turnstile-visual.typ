#import "../lib.typ": turnstile
#set page(width: 180mm, height: auto, margin: 12mm)
#set text(size: 11pt)
#set par(leading: 0.7em)

#for (index, font) in ("New Computer Modern Math", "STIX Two Math").enumerate() {
  if index > 0 { pagebreak() }
  set text(font: font)
  show math.equation: set text(font: font)
  heading(level: 1)[Turnstile · stress checks]
  text(font)
  parbreak()
  [All 64 line combinations. Each cell shows positive / negated.]
  table(
    columns: (auto, 1fr, 1fr, 1fr, 1fr),
    inset: 5pt,
    align: center + horizon,
    [Left / horizontal], [Right: 0], [Right: 1], [Right: 2], [Right: 3],
    ..range(4).map(l => range(4).map(h => (
      [#l / #h],
      ..range(4).map(r => {
        let a = turnstile(left: l, horizontal: h, right: r)
        let b = turnstile(left: l, horizontal: h, right: r, negated: true)
        $ #a quad #b $
      }),
    )).flatten()).flatten(),
  )
  heading(level: 2)[Formulas at 8, 12 and 24 pt]
  for size in (8pt, 12pt, 24pt) {
    text(size: 9pt)[#size]
    {
      set text(size: size)
      $ A turnstile() B quad X_(A turnstile() B) quad X_(Y_(A turnstile() B)) $
      $ frac(Gamma turnstile(below: L) phi, Delta turnstile(horizontal: 2, negated: #true) psi) quad sqrt(A turnstile() B) $
    }
  }
  heading(level: 2)[Complex labels, nested symbols and multiline math]
  $ Gamma turnstile(above: sum_(i=1)^n x_i, below: frac(alpha, beta)) phi
    quad Gamma turnstile(below: A turnstile() B) phi $
  $ cases(Gamma turnstile(horizontal: 3, above: x_i^2, below: L) phi & x > 0,
    Gamma turnstile(negated: #true, below: L) phi & x <= 0) $
  [Inline flow: $Gamma turnstile(below: L) phi$ and
  $Gamma turnstile(horizontal: 2, negated: #true) psi$ appear in running
  text. A label above and below, $Gamma turnstile(above: n, below: "A longer logic name") phi$,
  must leave enough room for the following line of text.]
  heading(level: 2)[Narrow, thick strokes · layout boxes outlined]
  for r in (0, 1, 3) {
    box(stroke: red + 0.3pt, inset: 0pt,
      math.equation(block: true, turnstile(
        left: 1, right: r, negated: true, width: 0.05em, thickness: 0.12em,
      )),
    )
    h(1em)
  }
  heading(level: 2)[Copy text overrides and opt-out]
  $ A turnstile(width: #3em) B quad A turnstile(copy-text: #none) B $
  $ A turnstile(left: 3, horizontal: 3, right: 3, copy-text: "CUSTOM") B $
  heading(level: 2)[Baselines: auto, 0pt, +2pt, -2pt]
  $ A turnstile() B quad A turnstile(baseline: #0pt) B
    quad A turnstile(baseline: #2pt) B quad A turnstile(baseline: #(-2pt)) B $
  $ A turnstile(baseline: #0pt, above: "Upper", below: frac(1, 2)) B $
}
