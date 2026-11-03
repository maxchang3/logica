/// Creates transparent Unicode text for PDF copying.
///
/// - body (content, str, symbol): The text or symbol to copy.
/// - size (length): The resolved surrounding math font size.
/// -> content
#let copy-layer(body, size) = text(
  size: size,
  fill: rgb("#00000000"),
  top-edge: "bounds",
  bottom-edge: "bounds",
  math.equation(block: false, numbering: none, math.inline(body)),
)
