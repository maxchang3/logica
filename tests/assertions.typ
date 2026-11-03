/// Asserts approximate equality, reporting both values and the tolerance on failure.
#let assert-close(actual, expected, tolerance: 0.01pt) = assert(
  calc.abs(actual - expected) < tolerance,
  message: "Expected " + repr(expected) + " within " + repr(tolerance) + ", got " + repr(actual),
)
