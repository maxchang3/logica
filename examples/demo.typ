#import "@preview/logica:0.0.1": *
#set page(width: 180mm, height: auto, margin: 15mm)

= logica 0.0.1

Symbols:
$ Gamma vdash phi quad Gamma vdash.not psi quad Gamma vDdash phi $
$ Gamma vDash phi quad Gamma vDash.not psi $
$ phi dashv Gamma quad Gamma Vdash phi quad Gamma Vdash.not psi quad Gamma Vvdash phi $
$ Gamma VDash phi quad Gamma VDash.not psi $
$ Box phi -> Diamond phi quad phi strictif psi $
$ verum quad falsum $
$ oldneg phi quad oldneg oldneg phi $
$ phi nand psi quad phi nor psi $

Counterfactuals:
$ A boxright B quad A Diamondright B $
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
