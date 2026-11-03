/// Extends Typst’s math notation with logic symbols and optional shorthands.

/* Modal notation */

/// Modal necessity.
#let Box = sym.square
/// Modal possibility.
#let Diamond = sym.diamond

/* Logical relations */

/// Single right turnstile, with a negated variant.
#let vdash = symbol(
  sym.tack.r,
  ("not", sym.tack.r.not),
)

/// Left turnstile.
#let dashv = sym.tack.l

/// One vertical bar and two horizontal bars, with a negated variant.
#let vDash = symbol(
  sym.tack.rr,
  ("not", sym.tack.rr.not),
)

/// Two vertical bars and one horizontal bar, with a negated variant.
#let Vdash = sym.forces

/// Two vertical bars and two horizontal bars, with a negated variant.
#let VDash = symbol(
  "⊫",
  ("not", "⊯"),
)

/// Three vertical bars and one horizontal bar.
#let Vvdash = symbol("⊪")

/// One vertical bar and three horizontal bars.
#let vDdash = sym.tack.rrr

/// Fish-hook notation for strict implication.
#let strictif = symbol("⥽")

/* Additional notation */

/// Falsity.
#let falsum = sym.bot
/// Truth.
#let verum = sym.top

/// Logical NAND.
#let nand = sym.arrow.t
/// Logical NOR.
#let nor = sym.arrow.b

/// Traditional tilde negation (∼), with ordinary-symbol spacing.
#let oldneg = math.class("normal", sym.tilde.op)

// Axis-centering approach inspired by egreg's answer:
// https://tex.stackexchange.com/questions/139546/is-there-a-logic-symbol-for-counterfactuals

#let _counterfactual(shape, overlap) = math.class("relation", {
  // Center the shape on the math axis; suppress spacing inside the composite.
  math.class("normal", math.class("large", shape))
  h(-overlap)
  math.class("normal", sym.arrow.r)
})

/// Lewis would-counterfactual, composed from □ and → with relation spacing.
#let boxright = _counterfactual(sym.square, 0.14em)

/// Lewis might-counterfactual, composed from ◇ and → with relation spacing.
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
