# tempora (development version)

* Added support for unbounded temporal intervals using infinite endpoints.
  The new era-aware constructors `before()`, `after()`, `ante_quem()`,
  `post_quem()` and `eternity()` create one-sided and wholly unbounded
  intervals. Unbounded intervals are supported by formatting, durations, set
  operations and temporal relations, and are printed using plain-English
  descriptions such as `"before 1000 CE"` and `"eternity"`.

* Fixed temporal relations between intervals in backwards-counted eras, such as
  BCE and BP. Era-backed boundaries are now compared chronologically and
  equivalent boundaries expressed in different eras compare equal.

# tempora 0.1.0

* Initial CRAN submission.
