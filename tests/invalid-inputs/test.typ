#import "/lib.typ": turnstile, cornerquote

// catch() covers eager argument validation, not errors raised during layout.
#{
  for (options, message) in (
    ((left: -1), "line counts"), ((horizontal: 4), "line counts"),
    ((right: 1.5), "line counts"), ((left: "2"), "line counts"),
    ((copy-text: 42), "copy-text"),
    ((baseline: none), "baseline"), ((baseline: 50%), "baseline"),
    ((baseline: top), "baseline"), ((baseline: "2pt"), "baseline"),
  ) {
    let error = catch(() => turnstile(..options))
    assert.ne(error, none, message: "Expected turnstile to reject " + repr(options))
    assert(error.contains(message), message: error)
  }
  for body in ($x \ y$.body, $x &= 1$.body) {
    let error = catch(() => cornerquote(body))
    assert.ne(error, none)
    assert(error.contains("cornerquote expects a single math expression"), message: error)
  }
}
