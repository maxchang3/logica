/// Drawn turnstiles with configurable strokes, labels, and math-axis placement.
/// Inspired by the LaTeX turnstile package.

#let _origin = top + left

// Conservative mappings only: never substitute a positive symbol for an
// unmapped negated form. Key order: left, horizontal, right.
#let _unicode = (
  "110": ("⊢", "⊬"),
  "120": ("⊨", "⊭"),
  "210": ("⊩", "⊮"),
  "220": ("⊫", "⊯"),
  "310": ("⊪", none),
  "130": ("⫢", none),
  "011": ("⊣", none),
)

/// Draws a turnstile with relation spacing and optional centered labels.
///
/// Labels extend the horizontal strokes as needed. Dimensions follow the
/// surrounding math size, including subscripts and superscripts.
/// The default alignment follows the current math font; use `baseline` to override it.
/// PDF copying behavior can vary between readers.
///
/// - left (int, content): Number of left vertical strokes, from 0 to 3.
/// - horizontal (int, content): Number of horizontal strokes, from 0 to 3.
/// - right (int, content): Number of right vertical strokes, from 0 to 3.
///   Stroke counts also accept single-digit text produced by math-mode arguments.
/// - above (content, none): Label centered above the horizontal strokes.
/// - below (content, none): Label centered below the horizontal strokes.
/// - negated (bool): Whether to add a diagonal negation stroke.
/// - copy-text (str, content, auto, none): PDF copy text. Defaults to `auto`,
///   which maps known combinations to Unicode. A string overrides the mapping;
///   `none` or an empty string disables the transparent text layer.
///   Text content containing a string is also accepted in math mode.
/// - width (length): Minimum horizontal stroke length.
/// - height (length): Vertical stroke length.
/// - thickness (length): Stroke thickness.
/// - gap (length): Clear space between parallel strokes.
/// - label-gap (length): Clear space between labels and horizontal strokes.
/// - label-padding (length): Padding on each side of a label.
/// - baseline (length, auto): Baseline distance above the bottom of the layout
///   box, including labels. Positive lengths move the symbol down, as with
///   `box.baseline`. Defaults to `auto`, which aligns the horizontal strokes'
///   center with the current font's math axis.
/// - paint (color, gradient, auto): Stroke paint. Defaults to `auto`, which inherits the text fill.
/// -> content
#let turnstile(
  left: 1,
  horizontal: 1,
  right: 0,
  above: none,
  below: none,
  negated: false,
  copy-text: auto,
  width: 0.55em,
  height: 0.72em,
  thickness: 0.045em,
  gap: 0.14em,
  label-gap: 0.1em,
  label-padding: 0.15em,
  baseline: auto,
  paint: auto,
) = {
  let count(n) = {
    if type(n) == content and n.func() == text and n.text in ("0", "1", "2", "3") {
      n = int(n.text)
    }
    assert(
      type(n) == int and n >= 0 and n <= 3,
      message: "turnstile: line counts must be integers from 0 to 3; got " + repr(n),
    )
    n
  }
  let (left, horizontal, right) = (left, horizontal, right).map(count)
  assert(type(negated) == bool, message: "turnstile: negated must be a boolean")
  assert(
    baseline == auto or type(baseline) == length,
    message: "turnstile: baseline must be auto or a length",
  )
  let copy-text = if type(copy-text) == content and copy-text.func() == text {
    copy-text.text
  } else { copy-text }
  assert(
    copy-text == auto or copy-text == none or type(copy-text) == str,
    message: "turnstile: copy-text must be auto, none, or a string",
  )
  let copy-text = if copy-text == auto {
    let key = str(left) + str(horizontal) + str(right)
    _unicode.at(key, default: (none, none)).at(if negated { 1 } else { 0 })
  } else { copy-text }

  math.class("relation", context {
    // Resolve lengths here, before entering a non-math layout container.
    let em = 1em.to-absolute()
    let width = width.to-absolute()
    let height = height.to-absolute()
    let thickness = thickness.to-absolute()
    let gap = gap.to-absolute()
    let label-gap = label-gap.to-absolute()
    let label-padding = label-padding.to-absolute()
    let baseline = if baseline == auto { auto } else { baseline.to-absolute() }
    assert(
      width > 0pt and height > 0pt and thickness > 0pt and gap >= 0pt and label-gap >= 0pt and label-padding >= 0pt,
      message: "turnstile: dimensions must be positive (gaps may be zero)",
    )
    let ink = if paint == auto { text.fill } else { paint }

    // Nested equations reset math size. Select script/sscript explicitly for
    // labels, retaining the surrounding font's own script scaling factors.
    // The threshold distinguishes full size from either script level; labels
    // on script-level symbols use scriptscript, which is the smallest style.
    let label-style = if em / text.size < 0.99 { math.sscript } else { math.script }
    let label(body) = if body == none { [] } else {
      text(top-edge: "bounds", bottom-edge: "bounds", math.equation(label-style(body)))
    }
    let upper = label(above)
    let lower = label(below)
    let upper-size = measure(upper)
    let lower-size = measure(lower)
    // Width is a minimum. Keep closing stems and the full negation stroke
    // inside the box even when width is smaller than the stroke thickness.
    let label-width = (
      calc.max(upper-size.width, lower-size.width)
        + if above != none or below != none { 2 * label-padding } else { 0pt }
    )
    let horizontal-width = calc.max(
      width,
      thickness,
      label-width,
      if negated { 0.26 * em + thickness } else { 0pt },
    )
    let span(n) = if n == 0 { 0pt } else { n * thickness + (n - 1) * gap }
    let left-span = span(left)
    let right-span = span(right)
    let horizontal-half = span(horizontal) / 2
    let stem-half = if left + right == 0 { 0pt } else { height / 2 }
    let top-extent = calc.max(
      stem-half,
      horizontal-half + if above == none { 0pt } else { label-gap + upper-size.height },
    )
    let bottom-extent = calc.max(
      stem-half,
      horizontal-half + if below == none { 0pt } else { label-gap + lower-size.height },
    )
    let horizontal-start = calc.max(0pt, left-span - thickness)
    let horizontal-end = horizontal-start + horizontal-width
    let total-width = horizontal-end + calc.max(0pt, right-span - thickness)
    let side-bearing = 0.06 * em
    let slash-height = calc.max(height, 2 * horizontal-half + 0.18 * em)
    // Include the slash in the layout bounds even with no vertical strokes.
    // Butt caps still extend perpendicular to the diagonal's centre line.
    if negated {
      top-extent = calc.max(top-extent, (slash-height + thickness) / 2)
      bottom-extent = calc.max(bottom-extent, (slash-height + thickness) / 2)
    }
    let baseline = if baseline == auto {
      // A single large-class glyph is centered on the font's math axis.
      // Measure its ascent and descent with struts sharing its baseline.
      let probe = text(
        size: em,
        top-edge: "bounds",
        bottom-edge: "bounds",
        math.equation(block: false, numbering: none, math.inline(math.class("large", sym.bar.v))),
      )
      let extent(baseline) = {
        let strut = box(width: 0pt, height: 2 * em, baseline: baseline)
        measure(text(top-edge: "bounds", bottom-edge: "bounds", [#probe#strut])).height - 2 * em
      }
      bottom-extent - (extent(top) - extent(bottom)) / 2
    } else { baseline }
    let bar(dx, dy, width, height) = place(_origin, dx: side-bearing + dx, dy: dy, rect(
      width: width,
      height: height,
      fill: ink,
      stroke: none,
    ))
    box(width: total-width + 2 * side-bearing, height: top-extent + bottom-extent, baseline: baseline, {
      if copy-text != none and copy-text != "" {
        // Match the selection width to the drawn symbol, including stretched
        // horizontal strokes. Resolve font size explicitly because the nested
        // equation starts a new math-size context. Labels remain separate text.
        let copy-layer = text(
          size: em,
          fill: rgb("#00000000"),
          top-edge: "bounds",
          bottom-edge: "bounds",
          math.equation(copy-text),
        )
        let copy-size = measure(copy-layer)
        if copy-size.width > 0pt {
          place(_origin, dx: side-bearing, dy: top-extent - copy-size.height / 2, scale(
            x: total-width / copy-size.width * 100%,
            y: 100%,
            origin: _origin,
            reflow: true,
            copy-layer,
          ))
        }
      }
      for i in range(left) {
        bar(i * (thickness + gap), top-extent - height / 2, thickness, height)
      }
      for i in range(horizontal) {
        bar(horizontal-start, top-extent - horizontal-half + i * (thickness + gap), horizontal-width, thickness)
      }
      for i in range(right) {
        bar(horizontal-end - thickness + i * (thickness + gap), top-extent - height / 2, thickness, height)
      }
      if negated {
        place(
          _origin,
          dx: side-bearing + horizontal-start + horizontal-width / 2 - 0.13 * em,
          dy: top-extent + slash-height / 2,
          line(start: (0pt, 0pt), end: (0.26 * em, -slash-height), stroke: (
            paint: ink,
            thickness: thickness,
            cap: "butt",
          )),
        )
      }
      if above != none {
        place(
          _origin,
          dx: side-bearing + horizontal-start + (horizontal-width - upper-size.width) / 2,
          dy: top-extent - horizontal-half - label-gap - upper-size.height,
          upper,
        )
      }
      if below != none {
        place(
          _origin,
          dx: side-bearing + horizontal-start + (horizontal-width - lower-size.width) / 2,
          dy: top-extent + horizontal-half + label-gap,
          lower,
        )
      }
    })
  })
}
