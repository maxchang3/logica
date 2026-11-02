/// Extends Typst’s math notation with logic symbols and optional shorthands.

/* Modal notation */

/// Modal necessity.
#let Box = sym.square
/// Modal possibility.
#let Diamond = sym.diamond

/* Logical relations */

/// Derivability.
#let vdash = symbol(
  sym.tack.r,
  ("not", sym.tack.r.not),
  ("triple", sym.tack.rrr),
)

/// Satisfaction or semantic consequence.
#let models = symbol(
  sym.tack.rr,
  ("not", sym.tack.rr.not),
)

/// Fish-hook notation for strict implication.
#let strictif = symbol("⥽")

/* Additional notation */

/// Script p, commonly used for power sets.
#let wp = symbol("℘")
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

/// Wraps content in semantic evaluation brackets ⟦…⟧.
///
/// - body (content): The expression to enclose.
/// - size (relative): Bracket size relative to the height of the expression.
/// -> content
#let denote(body, size: 100%) = math.lr(
  sym.bracket.l.stroked + body + sym.bracket.r.stroked,
  size: size,
)

/// Wraps content in corner quotes ⌜…⌝, inheriting the surrounding math style.
///
/// Tall expressions follow Typst's native delimiter positioning.
///
/// - body (content): The expression to enclose.
/// - size (relative): Quote size relative to the height of the expression.
/// -> content
#let cornerquote(body, size: 100%) = math.lr(
  sym.corner.l.t + body + sym.corner.r.t,
  size: size,
)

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
#let diamondright = _counterfactual(sym.diamond, 0.16em)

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
    ($|!=$, models.not),
    ($|=$, models),
  )

  body
}
