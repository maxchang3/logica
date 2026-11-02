# logica

Extends Typst's math notation with logic symbols and optional shorthands.

```typst
#import "@preview/logica:0.0.1": *

$
Gamma vdash phi quad Gamma models.not psi \
Box phi -> Diamond phi quad A boxright B \
denote(phi)_M quad cornerquote(phi -> psi)
$
```

<p align="center">
	<img src="assets/intro.svg" alt="Notation preview">
</p>

## Notation

We provide aliases and variants for Typst's built-in symbols:

| Name | Built-in symbol | Preview |
| --- | --- | --- |
| `Box`, `Diamond` | `sym.square`, `sym.diamond` | $\square,\ \Diamond$ |
| `vdash`, `vdash.not`, `vdash.triple` | `sym.tack.r`, `sym.tack.r.not`, `sym.tack.rrr` | $\vdash,\ \nvdash,\ \mathrel{⫢}$ |
| `models`, `models.not` | `sym.tack.rr`, `sym.tack.rr.not` | $\vDash,\ \nvDash$ |
| `verum`, `falsum` | `sym.top`, `sym.bot` | $\top,\ \bot$ |
| `nand`, `nor` | `sym.arrow.t`, `sym.arrow.b` | $\uparrow,\ \downarrow$ |

We also add the following notation and typesetting helpers:

| Name | Preview |
| --- | --- |
| `strictif` | $\mathrel{⥽}$ |
| `boxright`, `diamondright` | ![Counterfactual arrows](assets/counterfactuals.svg) |
| `oldneg` | $\mathord{\sim}$ |
| `denote(x)` | $\mathopen{⟦}x\mathclose{⟧}$ |
| `cornerquote(x)` | $\ulcorner x \urcorner$ |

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

See [examples/demo.typ](examples/demo.typ) for a complete example.

## Development

This package is maintained using:

- [Typush](https://github.com/Vncntvx/typush) - for publishing to the Typst package registry.
- [Typst Upgrade](https://github.com/Coekjan/typst-upgrade) - for upgrading Typst packages.

## Limitations

- `cornerquote` uses Typst's native corner delimiters, which may not align with
the top of tall expressions such as fractions. See
[typst/typst#5071](https://github.com/typst/typst/issues/5071).

## License

[MIT](LICENSE)
