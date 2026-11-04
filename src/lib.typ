/// Extends Typst with logic notation and optional shorthands.
///
/// #example(`$ Box phi -> Diamond phi $`)

/* Modal notation */

/// Modal necessity.
///
/// #example(`$ Box phi $`)
#let Box = sym.square

/// Modal possibility.
///
/// #example(`$ Diamond phi $`)
#let Diamond = sym.diamond

/* Logical relations */

#import "turnstile.typ": turnstile

/// Fish-hook notation for strict implication.
///
/// #example(`$ phi strictif psi $`)
#let strictif = symbol("⥽")

/* Additional notation */

/// Falsity.
///
/// #example(`$ falsum -> phi $`)
#let falsum = sym.bot

/// Truth.
///
/// #example(`$ phi -> verum $`)
#let verum = sym.top

/// Logical NAND.
///
/// #example(`$ phi nand psi $`)
#let nand = sym.arrow.t

/// Logical NOR.
///
/// #example(`$ phi nor psi $`)
#let nor = sym.arrow.b

/// Traditional tilde negation (∼), with ordinary-symbol spacing.
///
/// #example(`$ oldneg phi $`)
#let oldneg = math.class("normal", sym.tilde.op)

#import "corner.typ": corner

// Axis-centering approach inspired by egreg's answer:
// https://tex.stackexchange.com/questions/139546/is-there-a-logic-symbol-for-counterfactuals

/// Combines a modal shape and a right arrow with relation spacing.
///
/// - shape (symbol): The shape before the arrow.
/// - overlap (length): How far the arrow overlaps the shape.
/// -> content
#let _counterfactual(shape, overlap) = math.class("relation", {
  // Center the shape on the math axis; suppress spacing inside the composite.
  math.class("normal", math.class("large", shape))
  h(-overlap)
  math.class("normal", sym.arrow.r)
})

/// Lewis would-counterfactual, composed from □ and → with relation spacing.
///
/// #example(`$ A Boxright B $`)
#let Boxright = _counterfactual(sym.square, 0.14em)

/// Lewis might-counterfactual, composed from ◇ and → with relation spacing.
///
/// #example(`$ A Diamondright B $`)
#let Diamondright = _counterfactual(sym.diamond, 0.16em)

/// Enables optional logic shorthands within the supplied content.
///
/// Use with `#show: logica-shorthands` or call directly for a local scope.
/// 
/// You can use the following shorthands:
/// 
/// - `$[]$` with $square$
/// - `$<>$` with $diamond$
/// - `$|||-$` with $#symbol("⊪")$
/// - `$||!-$` with $forces.not$
/// - `$||-$` with $forces$
/// - `$||!=$` with $#symbol("⊯")$
/// - `$||=$` with $#symbol("⊫")$
/// - `$|!-$` with $tack.r.not$
/// - `$|-$` with $tack.r$
/// - `$|!=$` with $tack.rr.not$
/// - `$|=$` with $tack.rr$
/// 
/// -> content
#let logica-shorthands(body) = {
  import "@preview/quick-maths:0.2.1": shorthands

  show: shorthands.with(
    // Modal operators.
    ($[]$, Box),
    ($<>$, Diamond),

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
