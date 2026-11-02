#import "@preview/logica:0.0.1": *
#set page(width: 180mm, height: auto, margin: 15mm)

= logica 0.0.1


Symbols:
$ Gamma vdash phi quad Gamma vdash.not psi quad Gamma vdash.triple phi $
$ Gamma models phi quad Gamma models.not psi $
$ Box phi -> Diamond phi quad phi strictif psi $
$ wp(A) quad verum quad falsum $
$ oldneg phi quad oldneg oldneg phi $
$ phi nand psi quad phi nor psi $

Brackets and quotations:
$ denote(phi)_M^s quad denote(frac(x, y)) quad denote(denote(phi)) $
$ cornerquote(phi -> psi) quad cornerquote(2^2) quad cornerquote(cornerquote(phi)) $
$ x_(denote(phi)) quad x_(cornerquote(phi)) $
$ cornerquote(x / y) quad cornerquote(sum_(i=1)^n x_i) $

Counterfactuals:
$ A boxright B quad A diamondright B $
$ X_(A boxright B) quad scripts(boxright)_"PC" $

Scoped shorthands:
#logical-shorthands[
  $ Gamma |- phi quad Gamma |!- psi $
  $ Gamma |= phi quad Gamma |!= psi $
  $ Gamma |-_L phi quad Gamma |=_M phi $
  $ [] phi -> <> phi quad [] (phi -> <> psi) $
  $ frac(Gamma |- phi, Gamma |= phi) $
]

Outside shorthand scope:
$ [] quad <> quad Gamma tack.r phi $
