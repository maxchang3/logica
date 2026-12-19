#import "/src/lib.typ": turnstile
#import "../assertions.typ": assert-close
#set page(width: auto, height: auto, margin: 0pt)

#let bounds(body) = measure(text(top-edge: "bounds", bottom-edge: "bounds", body))

#for (font, axis) in (("New Computer Modern Math", 0.25), ("STIX Two Math", 0.258)) {
  show math.equation: set text(font: font)
  for size in (8pt, 12pt, 24pt) {
    set text(size: size)
    context {
      let plain = bounds($turnstile()$)
      let reference = bounds(text(size: 12pt, $turnstile()$))
      assert-close(plain.width / reference.width, size / 12pt, tolerance: 0.003)
      assert-close(plain.height / reference.height, size / 12pt, tolerance: 0.003)
      for style in (math.inline, math.display, math.script, math.sscript) {
        let scaled = bounds($style(turnstile())$)
        let ratio = measure($style(tack.r)$).width / measure($tack.r$).width
        assert-close(scaled.width / plain.width, ratio, tolerance: 0.003)
        assert-close(scaled.height / plain.height, ratio, tolerance: 0.003)

        let drawn = measure($style(A turnstile() B)$).width - scaled.width
        let native = measure($style(A tack.r B)$).width - measure($style(tack.r)$).width
        assert-close(drawn, native)
      }
      let short = bounds($turnstile(below: L)$)
      let long = bounds($turnstile(below: "A much longer logic name")$)
      assert(short.width >= plain.width)
      assert(long.width > short.width)
      assert.eq(long, bounds($turnstile(above: "A much longer logic name")$))
      assert.eq(plain, bounds($turnstile(below: #[])$))
      assert.eq(
        bounds($turnstile(width: #0.1em, height: #0.1em)$),
        bounds($turnstile(width: #0.1em, height: #0.1em, above: #[], below: #[])$),
      )
      {
        set math.equation(block: true, numbering: "(1)")
        assert.eq(
          bounds(math.equation(block: false, $turnstile(above: A, below: L)$)),
          bounds($turnstile(above: A, below: L)$),
        )
      }
    }

    for style in (math.inline, math.display, math.script, math.sscript) {
      for (options, expected) in (
        ((:), auto), ((baseline: auto), auto),
        ((baseline: 0.1em), 0.1), ((baseline: 0pt), 0),
        ((baseline: -0.1em), -0.1), ((baseline: 3pt), 3pt),
      ) {
        // Inspect the final drawing's baseline, ignoring measurement struts.
        show box: it => {
          if it.width.length > 0pt {
            let height = it.height.length
            let em = height / 0.72
            let baseline = if expected == auto { height / 2 - axis * em }
              else if type(expected) == length { expected } else { expected * em }
            assert-close(it.baseline.shift.length, baseline, tolerance: 0.000001pt)
          }
          it
        }
        math.equation(block: true, style(turnstile(..options)))
      }
    }
  }
}

#set text(size: 12pt)
#show box: it => {
  if it.width.length > 0pt { assert.eq(it.baseline.shift.length, 2pt) }
  it
}
$ turnstile(baseline: #2pt)
  quad turnstile(baseline: #2pt, above: "Upper", below: frac(1, 2)) $
