#import "/lib.typ": cornerquote
#import "../assertions.typ": assert-close
#set text(size: 20pt)

// Baseline-aligned struts measure ascent and descent independently.
#let edge(body, above: true) = {
  let strut = box(width: 0pt, height: 1000pt, baseline: if above { top } else { bottom })
  measure(text(top-edge: "bounds", bottom-edge: "bounds", [#body#strut])).height - 1000pt
}

#context {
  for font in ("New Computer Modern Math", "STIX Two Math") {
    show math.equation: set text(font: font)
    for style in (math.inline, math.display, math.script, math.sscript) {
      for body in (
        $phi$.body, $2^2$.body, $x/y$.body, $sum_(i=1)^n x_i$.body,
        $x_(y_(z))$.body, $phi -> psi$.body, $sqrt(x^2+y^2)$.body,
      ) {
        let plain = math.equation(style(body))
        let quoted = math.equation(style(cornerquote(body)))
        let em = measure(math.equation(style(h(1em)))).width
        assert-close(edge(quoted), calc.max(edge(plain), 0.7 * em))
        assert-close(edge(quoted, above: false), edge(plain, above: false))
        assert-close(measure(quoted).width - measure(plain).width, 0.56 * em)
      }
    }
  }
}
