# logica

Extends Typst with logic notation and optional math shorthands.

```typst
#import "@preview/logica:0.0.1": *

$
Gamma vdash phi quad Gamma vDash.not psi \
Box phi -> Diamond phi quad A boxright B
$
```

<p align="center">
	<img src="assets/intro.svg" alt="Notation preview">
</p>

See [examples/demo.typ](examples/demo.typ) for a complete example.

## Notation

We provide aliases and variants for Typst's built-in symbols:

| Name | Built-in symbol | Preview |
| --- | --- | --- |
| `Box`, `Diamond` | `sym.square`, `sym.diamond` | $\square,\ \Diamond$ |
| `vdash`, `vdash.not`, `vDdash` | `sym.tack.r`, `sym.tack.r.not`, `sym.tack.rrr` | $\vdash,\ \nvdash,\ \mathrel{⫢}$ |
| `dashv` | `sym.tack.l` | $\dashv$ |
| `vDash`, `vDash.not` | `sym.tack.rr`, `sym.tack.rr.not` | $\vDash,\ \nvDash$ |
| `Vdash`, `Vdash.not` | `sym.forces`, `sym.forces.not` | $\Vdash,\ \nVdash$ |
| `verum`, `falsum` | `sym.top`, `sym.bot` | $\top,\ \bot$ |
| `nand`, `nor` | `sym.arrow.t`, `sym.arrow.b` | $\uparrow,\ \downarrow$ |

We also add the following notation:

| Name | Preview |
| --- | --- |
| `VDash`, `VDash.not` | $\mathrel{\text{⊫}},\ \nVDash$ |
| `Vvdash` | $\Vvdash$ |
| `strictif` | $\mathrel{⥽}$ |
| `boxright`, `Diamondright` | ![Counterfactual arrows](assets/counterfactuals.svg) |
| `oldneg` | $\mathord{\sim}$ |
| `cornerquote(x)` | $\ulcorner x \urcorner$ |

## Corner quotes

`cornerquote(body)` draws corner quotes that rise to fit tall expressions and
scale in scripts.

```typst
$ cornerquote(2^2) quad cornerquote(phi -> psi) $
$ X_(cornerquote(phi)) $
```

<p align="center">
	<img src="assets/cornerquotes.svg" alt="Corner quotes around a power, an implication, and a subscript">
</p>


Powered by [mannot](https://typst.app/universe/package/mannot/), inspired by [Corner quotes for Gödel numbers](https://logicmatters.net/latex-for-logicians/corner-quotes.html). 

See [typst/typst#5071](https://github.com/typst/typst/issues/5071) for the underlying layout issue.

## Drawn turnstiles

`turnstile(...)` draws a relation with configurable horizontal and vertical
strokes. Centered labels extend the horizontal strokes as needed, and the
symbol scales in subscripts and superscripts.

```typst
#import "@preview/logica:0.0.1": turnstile

$ Gamma turnstile(below: L) phi $
$ Gamma turnstile(horizontal: 2, above: x comma y comma z comma w, below: "LC") phi $
$ Gamma turnstile(left: 2, negated: #true) phi $
$ A turnstile(left: 0, right: 1) B $
```

<p align="center">
	<img src="assets/turnstiles.svg" alt="Drawn turnstiles with labels, negation, and a left-facing variant">
</p>

Inspired by the LaTeX [turnstile package](https://ctan.org/pkg/turnstile).

## Optional shorthands

Enable shorthands in the current scope:

```typst
#show: logical-shorthands

$
Gamma |- phi quad Gamma |!- psi \
Gamma |= phi quad Gamma |!= psi \
[] phi -> <> phi
$
```

Preview:

$$
\begin{aligned}
\Gamma \vdash \phi \quad \Gamma \nvdash \psi \\
\Gamma \vDash \phi \quad \Gamma \nvDash \psi \\
\Box \phi \rightarrow \Diamond \phi
\end{aligned}
$$

Powered by [quick-maths](https://github.com/EpicEricEE/typst-quick-maths).

## Development

This package is maintained using:

- [Typush](https://github.com/Vncntvx/typush) - for publishing to the Typst package registry.
- [Typst Upgrade](https://github.com/Coekjan/typst-upgrade) - for upgrading Typst packages.

## License

[MIT](LICENSE)
