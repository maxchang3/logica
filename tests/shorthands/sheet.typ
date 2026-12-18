#import "/src/lib.typ": logica-shorthands

#let sheet(expected: false) = {
  set page(width: 180mm, height: auto, margin: 8mm)
  set text(size: 12pt)
  let rewrite(body) = if expected { body } else { logica-shorthands(body) }
  let equation(body) = rewrite(math.equation(block: true, body))
  for (index, font) in ("New Computer Modern Math", "STIX Two Math").enumerate() {
    if index > 0 { pagebreak() }
    show math.equation: set text(font: font)
    heading(level: 1)[Shorthands · #font]
    table(columns: (1fr, 1fr, 1fr, 1fr), align: center + horizon, inset: 5pt,
      [Formula], [Bare], [Subscript], [Fraction],
      ..for (input, output) in (
        ($|-$, sym.tack.r), ($|!-$, sym.tack.r.not),
        ($|=$, sym.tack.rr), ($|!=$, sym.tack.rr.not),
        ($||-$, sym.forces), ($||!-$, sym.forces.not),
        ($||=$, symbol("⊫")), ($||!=$, symbol("⊯")),
        ($|||-$, symbol("⊪")),
      ) {
        let base = if expected { output } else { input.body }
        (
          equation($Gamma #base phi$.body), equation(base),
          equation($Gamma #(base)_L phi$.body), equation($frac(Gamma #base phi, x)$.body),
        )
      },
    )
    heading(level: 2)[Local and show-rule scopes]
    let modal = if expected { $square phi -> diamond phi quad Gamma tack.r phi$ }
      else { $[] phi -> <> phi quad Gamma |- phi$ }
    rewrite(modal)
    $ [] phi -> <> phi quad Gamma |- phi $
    if expected {
      $ square phi -> diamond phi quad Gamma tack.r phi $
    } else {
      show: logica-shorthands
      $ [] phi -> <> phi quad Gamma |- phi $
    }
    heading(level: 2)[Group toggles]
    if expected {
      $ [] phi -> <> phi quad Gamma tack.r phi $
      $ square phi -> diamond phi quad Gamma |- phi $
      $ [] phi -> <> phi quad Gamma |- phi $
    } else {
      {
        show: logica-shorthands.with(modal: false)
        $ [] phi -> <> phi quad Gamma |- phi $
      }
      {
        show: logica-shorthands.with(turnstiles: false)
        $ [] phi -> <> phi quad Gamma |- phi $
      }
      {
        show: logica-shorthands.with(modal: false, turnstiles: false)
        $ [] phi -> <> phi quad Gamma |- phi $
      }
    }
    heading(level: 2)[Spaced bars retain their native meaning]
    for body in ($|| -x ||$, $||x|| = 1$, $|x| - y$, $A || B$) {
      equation(body.body)
    }
  }
}
