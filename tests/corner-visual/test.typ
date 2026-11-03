#import "/src/lib.typ": corner
#set page(width: 160mm, height: auto, margin: 8mm)
#set text(size: 13pt)

#for (index, font) in ("New Computer Modern Math", "STIX Two Math").enumerate() {
  if index > 0 { pagebreak() }
  show math.equation: set text(font: font)
  heading(level: 1)[Corner quotes · #font]
  for (name, style) in (("Inline", math.inline), ("Display", math.display),
                       ("Script", math.script), ("Scriptscript", math.sscript)) {
    heading(level: 2, name)
    table(columns: (1fr, 1fr), align: center + horizon, inset: 4pt, stroke: none,
      ..($phi$.body, $2^2$.body, $x/y$.body, $sum_(i=1)^n x_i$.body,
         $x_(y_(z))$.body, $phi -> psi$.body, $-x$.body, $a+b$.body,
         $sqrt(x^2+y^2)$.body, $mat(1,2;3,4)$.body).map(body =>
        math.equation(block: true, style(body + h(1em) + corner(body)))
      ),
    )
  }
  heading(level: 2)[Context, nesting, and outer alignment]
  $ corner(#context $x/y$) quad corner(corner(#context $x/y$)) $
  $ corner(corner(corner(corner(corner(corner(corner(corner(x/y)))))))) $
  $ a &= corner(x/y) \ b &= corner(sum_(i=1)^n x_i) $
  $ corner(x/y) / corner(a/b) $
  let quoted = $corner(x/y)$
  context { let _ = measure(quoted); quoted }
  text(fill: rgb("245a9a"))[$ corner(#[]) quad corner(phi) $]
}
