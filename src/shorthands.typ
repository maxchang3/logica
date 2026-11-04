/// Enables optional logic shorthands within the supplied content.
///
/// Use with `#show: logica-shorthands` or call directly for a local scope.
///
/// You can use the following shorthands:
///
/// - `$[]$` renders as $square$
/// - `$<>$` renders as $diamond$
/// - `$|||-$` renders as $#symbol("⊪")$
/// - `$||!-$` renders as $forces.not$
/// - `$||-$` renders as $forces$
/// - `$||!=$` renders as $#symbol("⊯")$
/// - `$||=$` renders as $#symbol("⊫")$
/// - `$|!-$` renders as $tack.r.not$
/// - `$|-$` renders as $tack.r$
/// - `$|!=$` renders as $tack.rr.not$
/// - `$|=$` renders as $tack.rr$
///
/// -> content
#let logica-shorthands(body) = {
  import "@preview/quick-maths:0.2.1": shorthands

  show: shorthands.with(
    // Modal operators.
    ($[]$, sym.square),
    ($<>$, sym.diamond),

    // Three vertical strokes.
    ($|||-$, symbol("⊪")),

    // Two vertical strokes.
    ($||!-$, sym.forces.not),
    ($||-$, sym.forces),
    ($||!=$, symbol("⊯")),
    ($||=$, symbol("⊫")),

    // One vertical stroke.
    ($|!-$, sym.tack.r.not),
    ($|-$, sym.tack.r),
    ($|!=$, sym.tack.rr.not),
    ($|=$, sym.tack.rr),
  )

  body
}
