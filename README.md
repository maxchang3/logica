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

| Name | Output |
| --- | --- |
| `Box`, `Diamond` | $\square,\ \Diamond$ |
| `vdash`, `vdash.not`, `vdash.triple` | $\vdash,\ \nvdash,\ \mathrel{⫢}$ |
| `models`, `models.not` | $\vDash,\ \nvDash$ |
| `strictif` | $\mathrel{⥽}$ |
| `boxright`, `diamondright` | ![Counterfactual arrows](assets/counterfactuals.svg) |
| `verum`, `falsum` | $\top,\ \bot$ |
| `nand`, `nor` | $\uparrow,\ \downarrow$ |
| `oldneg` | $\mathord{\sim}$ |
| `wp` | $\wp$ |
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

Output:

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
