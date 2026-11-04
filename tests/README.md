# Tests

We use [Tytanic](https://github.com/typst-community/tytanic) for running tests. To run all tests, use:

```sh
tt --use-system-fonts run --warnings promote
```

## Visual references

Inspect the `out` and `diff` images before accepting an intentional change:

```sh
tt --use-system-fonts update corner-visual turnstile-visual
tt --use-system-fonts run --warnings promote
```

## Fonts

Tests use system fonts. STIX Two Math must be installed.
