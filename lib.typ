/// Extends Typst with logic notation and optional shorthands.

/* Modal notation */

/// Modal necessity.
/// -> symbol
#let Box = sym.square

/// Modal possibility.
/// -> symbol
#let Diamond = sym.diamond

/* Logical relations */

#import "turnstile.typ": turnstile

/// Single right turnstile, with a negated variant.
/// -> symbol
#let vdash = symbol(
  sym.tack.r,
  ("not", sym.tack.r.not),
)

/// Left turnstile.
/// -> symbol
#let dashv = sym.tack.l

/// One vertical bar and two horizontal bars, with a negated variant.
/// -> symbol
#let vDash = symbol(
  sym.tack.rr,
  ("not", sym.tack.rr.not),
)

/// Two vertical bars and one horizontal bar, with a negated variant.
/// -> symbol
#let Vdash = sym.forces

/// Two vertical bars and two horizontal bars, with a negated variant.
/// -> symbol
#let VDash = symbol(
  "⊫",
  ("not", "⊯"),
)

/// Three vertical bars and one horizontal bar.
/// -> symbol
#let Vvdash = symbol("⊪")

/// One vertical bar and three horizontal bars.
/// -> symbol
#let vDdash = sym.tack.rrr

/// Fish-hook notation for strict implication.
/// -> symbol
#let strictif = symbol("⥽")

/* Additional notation */

/// Falsity.
/// -> symbol
#let falsum = sym.bot

/// Truth.
/// -> symbol
#let verum = sym.top

/// Logical NAND.
/// -> symbol
#let nand = sym.arrow.t

/// Logical NOR.
/// -> symbol
#let nor = sym.arrow.b

/// Traditional tilde negation (∼), with ordinary-symbol spacing.
/// -> content
#let oldneg = math.class("normal", sym.tilde.op)

#import "cornerquote.typ": cornerquote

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
/// -> content
#let Boxright = _counterfactual(sym.square, 0.14em)

/// Lewis might-counterfactual, composed from ◇ and → with relation spacing.
/// -> content
#let Diamondright = _counterfactual(sym.diamond, 0.16em)

/// Enables optional logic shorthands within the supplied content.
///
/// Use with `#show: logical-shorthands` or call directly for a local scope.
/// Requires `@preview/quick-maths:0.2.1`.
///
/// - body (content): The content in which shorthands are enabled.
/// -> content
#let logical-shorthands(body) = {
  import "@preview/quick-maths:0.2.1": shorthands

  show: shorthands.with(
    ($[]$, Box),
    ($<>$, Diamond),
    ($|!-$, vdash.not),
    ($|-$, vdash),
    ($|!=$, vDash.not),
    ($|=$, vDash),
  )

  body
}
