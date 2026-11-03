/// Draws top-aligned corner quotes around a single math expression.
///
/// Inherits the surrounding math style. Supports detached measurement.
/// Corners stay at least `0.7em` above the baseline and rise for taller content.
/// Internal line breaks and alignment points are unsupported.
/// Transparent Unicode corners support PDF copying.
///
/// - body (content): The expression to enclose.
/// -> content
#let cornerquote(body) = {
  import "@preview/mannot:0.4.0": core-mark
  let align-point = $&$.body.func()
  let has-layout-break(it) = {
    if type(it) == content {
      if it.func() in (linebreak, align-point) { return true }
      return it.fields().values().any(has-layout-break)
    } else if type(it) == array {
      return it.any(has-layout-break)
    } else if type(it) == dictionary {
      return it.values().any(has-layout-break)
    }
    false
  }
  assert(
    not has-layout-break(body),
    message: "cornerquote expects a single math expression; "
      + "put line breaks and alignment points outside the quotes",
  )

  math.class("normal", context {
    let em = 1em.to-absolute()
    let arm = 0.2 * em
    let gap = 0.08 * em
    let min-height = 0.7 * em
    let stroke = (paint: text.fill, thickness: 0.045 * em, cap: "square")
    let corner(flipped: false) = box(width: arm, height: arm, {
      place(top + left, line(length: arm, stroke: stroke))
      place(top + left, dx: if flipped { arm } else { 0pt }, line(end: (0pt, arm), stroke: stroke))
    })
    // Keep Unicode text for PDF copying without changing the visible geometry.
    let copy-space(glyph) = box(
      width: arm + gap,
      height: 0pt,
      baseline: bottom,
      place(top + left, dy: -min-height, text(
        size: em,
        fill: rgb("#00000000"),
        top-edge: "bounds",
        bottom-edge: "bounds",
        math.equation(block: false, math.inline(glyph)),
      )),
    )
    copy-space(sym.corner.l.t)
    // Detached measurement has no corresponding marker in the document.
    // Emit the same body and spacing, and defer the overlay until actual layout.
    let origin = here()
    [#metadata(origin)<_logica-corner-render>]
    let rendered = query(<_logica-corner-render>).any(it => it.value == origin)
    // A zero-width strut reserves the minimum corner height above the baseline.
    // Mark the whole expression so context-generated content is also labeled.
    let strut = box(width: 0pt, height: min-height, baseline: bottom)
    let body = math.class("normal", body + strut)
    if rendered {
      core-mark(body, overlay: (width, height, _) => {
        box(width: width, height: height, {
          place(top + left, dx: -(arm + gap), corner())
          place(top + right, dx: arm + gap, corner(flipped: true))
        })
      })
    } else {
      body
    }
    copy-space(sym.corner.r.t)
  })
}
