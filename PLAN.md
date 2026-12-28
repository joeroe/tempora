# Plan: backwards-era relation comparisons and unbounded intervals

## Overview

Split the work into two pull requests, delivered in this order:

1. **PR 1: Fix relation comparison for backwards-counted eras.**
   Make era-backed relation predicates chronological rather than raw numeric
   comparisons. This is an independent bug fix for existing finite intervals
   and is a prerequisite for reliable unbounded era-backed relations.
2. **PR 2: Add first-class support for unbounded intervals.**
   Formalise `Inf`/`-Inf` as the canonical representation; add the
   `before()`, `after()`, `ante_quem()`, `post_quem()` and `eternity()`
   constructors; and cover construction, formatting, vector operations,
   durations, sequences, set operations and relations with thorough tests.

PR 1 was implemented on `era-relations` and its commit `007e341` has been
merged into `taq-tpq`. PR 2 is implemented on `taq-tpq`, reusing the merged
relation-comparator implementation without duplication.

Both PRs follow the package workflow: documentation first, tests before
implementation, implementation delegated to a sub-agent without permission to
modify tests or documentation, and clean `devtools::check()` and
`lintr::lint_package()` runs before submission.

## Agreed design decisions

- Use `Inf` and `-Inf` as the canonical internal and direct-constructor
  representation of unbounded bounds.
- Do **not** add an unmatched-`NA` alias. Paired `NA` endpoints continue to
  represent a missing interval.
- Permit lower-unbounded, upper-unbounded and wholly unbounded intervals.
- Reject degenerate infinite point intervals such as `[-Inf, -Inf]` and
  `[Inf, Inf]`.
- Interpret start and end chronologically, not as numeric minima and maxima.
  Consequently, infinity signs reverse in backwards-counted eras.
- Keep the existing declarative relation formulas and strictness rules.
  Shared infinite bounds therefore compare equal.
- Add five user-facing, era-aware constructors:
  - `before()` and its archaeological alias `ante_quem()`;
  - `after()` and its archaeological alias `post_quem()`;
  - `eternity()` for the wholly unbounded interval.
- Format lower-unbounded intervals as **“before ...”**, upper-unbounded
  intervals as **“after ...”**, and wholly unbounded intervals as
  **“eternity”**. Do not expose mathematical infinity symbols or raw `Inf`
  sentinels in formatted output.
- Do not add open/closed endpoint metadata or separate TPQ/TAQ S3 subclasses.

---

# PR 1: Fix relation comparison for backwards-counted eras

**Status: complete.** Commit `007e341` (`Fix relations with backwards-counted
eras`) was merged into `taq-tpq` as a fast-forward merge.

## Problem and intended change

The relation definitions in `R/relations-levy.R` are comparisons of
chronological endpoints. Before this fix, `evaluate_predicate()` applied base R
operators directly to the extracted values. This worked for numeric endpoints
and forward-counted eras, but raw numeric ordering is reversed in
backwards-counted eras.

For example:

```r
x <- interval(1200, 1100, "BCE")
y <- interval(1000,  900, "BCE")

ends_before_start_of(x, y)
```

The result should be `TRUE`: `x` ends at 1100 BCE and `y` starts at 1000 BCE.
The previous evaluator instead effectively calculated `1100 <= 1000`, returning
`FALSE`.

The interval constructor already handles era direction with
`era::yr_later_than()` (`R/s3-interval.R:118-126`), and era-backed set
operations use `yr_earliest()` and `yr_latest()`. Relation evaluation should
use the same chronological interpretation.

### Scope of the fix

Add an internal chronology-aware comparison helper in `R/s3-predicate.R`, used
after the existing strict-operator rewriting.

For numeric boundaries, continue to use the base comparison operator unchanged.
For two `era_yr` boundaries, map operators to existing **era** functions:

| Declarative operator | Era-backed evaluation |
| --- | --- |
| `<` | `yr_earlier_than(x, y)` |
| `<=` | `yr_not_later_than(x, y)` |
| `>` | `yr_later_than(x, y)` |
| `>=` | `yr_not_earlier_than(x, y)` |
| `==` | Transform `y` to `yr_era(x)`, then compare for equality |
| `!=` | Transform `y` to `yr_era(x)`, then compare for inequality |

This preserves era harmonisation, vector recycling, missing-value propagation
and era-direction handling supplied by **era**. Transforming before equality and
inequality also allows equivalent finite intervals expressed in different eras
to compare equal. Mixed numeric and era-backed boundary comparisons raise
`tempora_invalid_argument`.

Do not change:

- any relation formula in `R/relations-levy.R`;
- exported relation signatures;
- `relation()` or the definitions it exposes;
- `strict = TRUE`, which continues to rewrite only `<=` and `>=` to `<` and
  `>`;
- numeric relation behaviour.

Unbounded examples and infinity-specific comparator tests belong to PR 2, so
PR 1 remains a finite backwards-era bug fix.

## Documentation changes

- Update the temporal-relations roxygen documentation to state that era-backed
  boundaries are compared chronologically and harmonised across eras.
- Clarify that strictness affects ordering comparisons, not equality tests.
- Add a development-version `NEWS.md` entry describing the fix for relations
  between intervals in backwards-counted eras and equality across eras.
- Regenerate the affected `man/` pages.

## Tests to write first

### `tests/testthat/test-s3-predicate.R` — new

Test the internal comparison infrastructure directly:

1. All six operators with numeric endpoints.
2. All six operators with finite forward-era endpoints.
3. All six operators with finite backwards-era endpoints, including BCE and BP.
4. Different-era harmonisation for ordering comparisons.
5. Equality between equivalent finite values expressed in different eras.
6. Missing-value propagation.
7. Vectorised comparisons and scalar recycling.
8. `rewrite_to_strict()` changes `<=` and `>=` only.
9. `==` remains unchanged under strict evaluation.

### `tests/testthat/test-relations.R`

Add public-API regression tests:

1. The finite BCE `ends_before_start_of()` example above returns `TRUE`.
2. Equivalent BP ordering cases return chronological results.
3. Forward-era control cases remain unchanged.
4. Representative disjoint, touching and overlapping finite intervals produce
   the same relation results when expressed in equivalent forward and backward
   eras.
5. Era-invariance checks cover every exported relation, in both inclusive and
   strict modes, for representative finite interval pairs.
6. `equal_to()` works for equivalent finite intervals expressed in different
   eras.
7. Vectorised era-backed relations retain their expected lengths and values.

Use explicit `interval()` objects only; do not refer to the unbounded
constructors introduced in PR 2.

## Implementation steps

1. Add the comparison helper below `evaluate_predicate()` in
   `R/s3-predicate.R`.
2. Route the extracted operands and possibly rewritten operator through this
   helper.
3. Leave `R/relations-levy.R` formulas and all exported wrappers unchanged.
4. Run the focused predicate and relation tests with `devtools::test()`.
5. Run the full test suite and fix regressions without weakening the new tests.

## PR 1 verification and scope check

Completed verification:

- The change contains no unbounded-constructor, interval-validation,
  formatting, duration, sequence or set-operation changes.
- All new relation examples use finite bounds.
- `devtools::test()` passes with 290 tests and no failures, warnings or skips.
- `devtools::check()` passes with zero errors, warnings or notes.
- `lintr::lint_package()` introduces no new findings. The 344 findings in the
  pre-existing package baseline remain unchanged.
- `PLAN.md` is excluded from package builds through `.Rbuildignore`.
- Commit `007e341` on `era-relations` was merged into `taq-tpq`; unbounded work
  can now proceed on this branch.

---

# PR 2: Add first-class unbounded intervals

**Status: implemented.** All five constructors, unbounded interval operations,
plain-English formatting, documentation and tests are complete on `taq-tpq`.

## Public API

Add `R/unbounded.R` with five exported constructors:

| Constructor | Meaning | Numeric representation |
| --- | --- | --- |
| `before(bound, era = NULL)` | Unbounded towards the past, ending at `bound` | `interval(-Inf, bound)` |
| `ante_quem(bound, era = NULL)` | Archaeological alias of `before()` | Same as `before()` |
| `after(bound, era = NULL)` | Starting at `bound`, unbounded towards the future | `interval(bound, Inf)` |
| `post_quem(bound, era = NULL)` | Archaeological alias of `after()` | Same as `after()` |
| `eternity(era = NULL)` | Wholly unbounded interval covering all time | `interval(-Inf, Inf)` |

`ante_quem()` and `post_quem()` should be thin wrappers so that their behaviour
is pairwise-identical to `before()` and `after()`.

`eternity()` always returns a length-one interval. With no era it returns a
numeric interval; with an era label or `era::era()` object it returns an
era-backed interval.

### Era-aware construction

Generate the infinite endpoint after resolving the target era, rather than
choosing numeric signs without regard to era direction.

Examples of stored values:

```r
before(1000, "CE")   # -Inf–1000 CE
after(1000, "CE")    # 1000–Inf CE
eternity("CE")       # -Inf–Inf CE

before(1000, "BP")   # Inf–1000 BP
after(1000, "BP")    # 1000–-Inf BP
eternity("BP")       # Inf–-Inf BP
```

Constructor rules:

- Numeric `bound`, `era = NULL`: return a numeric interval.
- Numeric `bound` with `era`: return an interval in that era.
- `era_yr` `bound`, `era = NULL`: use the bound's existing era.
- `era_yr` `bound` with a different `era`: transform the finite bound first,
  then choose infinity signs for the target era.
- `era` may be an era label or an `era::era()` object.
- Scalar infinite endpoints are recycled across vector bounds by `interval()`.
- `eternity()` accepts only the optional era specification and uses the same
  era-direction logic as the one-sided constructors.

### Plain-English formatting

Format unbounded intervals as chronological descriptions rather than pairs of
bounds:

| Object | Formatted value |
| --- | --- |
| `before(1000)` | `before 1000` |
| `after(1000)` | `after 1000` |
| `eternity()` | `eternity` |
| `before(1000, "CE")` | `before 1000 CE` |
| `after(1000, "BP")` | `after 1000 BP` |
| `eternity("BP")` | `eternity BP` |

Finite intervals retain the existing en-dash representation. Era-backed
unbounded intervals retain a single trailing era label. Do not use `Inf`,
`-Inf`, `∞` or `-∞` in formatted interval output.

`intv_start()` and `intv_end()` continue returning the stored numeric or
`era_yr` values, including the era-dependent `Inf` signs. The plain-English
phrases are a presentation concern only.

Because validated intervals permit an infinite start only towards the
chronological past and an infinite end only towards the chronological future,
formatting can select `before`, `after` or `eternity` from which bounds are
infinite without examining era direction.

### Boundary and missing-data behaviour

Define and test the following explicitly:

- Vector bounds produce vectorised intervals.
- Empty numeric and `era_yr` bounds return empty interval vectors of the
  appropriate type.
- Infinite values supplied as the finite `bound` argument to `before()`,
  `after()`, `ante_quem()` or `post_quem()` raise
  `tempora_invalid_argument`.
- Typed missing bounds such as `NA_real_` propagate to the existing paired-`NA`
  missing interval representation. They do not represent unbounded bounds:
  `before(NA_real_)` returns a missing interval, not `-Inf–NA`.
- `NaN` follows the same missing-data convention as `NA`.
- Unsupported input types raise a package-prefixed invalid-argument condition.
- `interval(NA_real_, 100)` and `interval(100, NA_real_)` remain errors.
- `interval(-Inf, -Inf)` and `interval(Inf, Inf)`, including their era-backed
  equivalents, raise `tempora_invalid_interval`.
- `interval(-Inf, Inf)` remains a valid direct numeric constructor equivalent
  to `eternity()`.
- The new constructors do not attach open/closed endpoint metadata. Finite
  bounds behave like other `interval()` endpoints.

## Documentation changes

### `interval()` reference

Document:

- `Inf` and `-Inf` as the canonical unbounded markers;
- the distinction between unbounded and missing bounds;
- valid lower-, upper- and wholly unbounded forms;
- rejection of infinite point intervals;
- chronological start/end semantics and reversed signs in backwards eras;
- links to `before()`, `after()`, `ante_quem()`, `post_quem()` and `eternity()`.

### New unbounded-constructor reference

Use one shared reference page for all five constructors, covering:

- the aliases and their equivalence;
- `eternity()` as the convenient constructor for `interval(-Inf, Inf)`;
- argument types, vectorisation and empty input;
- era resolution and transformation;
- missing and infinite bound behaviour;
- numeric, CE, BCE and BP examples;
- plain-English formatted output.

Add all five constructors to the “Temporal intervals” section of
`_pkgdown.yml`.

### Other documentation

- `intv_duration()`: unbounded intervals have infinite duration.
- `intv_seq()` and `seq()`: unbounded intervals cannot generate sequences and
  raise a classed error.
- `intv_union()` and `intv_intersection()`: document unbounded extrema,
  zero-element inputs and empty intersections.
- Relations: document extended-real numeric comparisons, shared unbounded
  bounds and the interaction with strictness. Era-aware comparison itself is
  documented in PR 1.
- Vignette: add “Unbounded intervals and chronological constraints”, including
  TPQ, TAQ, `eternity()`, backwards-era examples and plain-English printing.
- `NEWS.md`: retain the PR 1 bug-fix entry and add entries for unbounded
  intervals and the five constructors.
- Regenerate `NAMESPACE` and `man/` with roxygen2.

## Tests to write first

### A. `tests/testthat/test-unbounded.R` — new

Cover all five public constructors:

1. `before()` and `after()` construct the expected numeric intervals.
2. `ante_quem()` is identical to `before()`.
3. `post_quem()` is identical to `after()`.
4. `eternity()` is identical to `interval(-Inf, Inf)`.
5. `eternity()` returns length one and the expected numeric subclass.
6. Accessors return the expected finite and infinite endpoints.
7. Scalar and vector bounds work.
8. Empty numeric and `era_yr` bounds work.
9. Numeric bounds with era labels and `era::era()` objects return the correct
   subclass and era.
10. Existing `era_yr` bounds retain their era by default.
11. Supplying a different era transforms the finite bound and selects the
    correct infinity signs.
12. `eternity()` selects correct signs and retains the era in CE, BCE and BP.
13. Formatting uses `before`, `after` and `eternity` exactly, for numeric and
    era-backed intervals and regardless of era direction.
14. Formatted output never exposes an infinity sign or raw `Inf` sentinel.
15. Typed missing bounds produce paired-`NA` missing intervals.
16. `NaN` follows missing-data behaviour.
17. Infinite bound arguments raise `tempora_invalid_argument`.
18. Unsupported input types raise `tempora_invalid_argument`.
19. Unmatched `NA` arguments to `interval()` remain errors, confirming that no
    `NA` alias was introduced.

### B. `tests/testthat/test-s3-interval.R`

Add core representation tests:

- Numeric lower-, upper- and wholly unbounded intervals are valid.
- Vectors may mix bounded, unbounded and paired-`NA` elements.
- `[-Inf, -Inf]` and `[Inf, Inf]` raise `tempora_invalid_interval`.
- Equivalent infinite points in forward and backwards eras are rejected.
- Existing finite-point and missing-interval behaviour remains unchanged.
- Numeric and era transformations preserve the unbounded side correctly.
- Integer-backed and double/infinite-backed intervals can be sliced and
  combined with `c()` and `vec_c()`.
- Combination preserves classes, applicable names and endpoint values.
- `format()` produces `eternity` for wholly unbounded numeric intervals and
  appends the era label for era-backed intervals.
- Missing intervals continue to format as `NA`.

### C. `tests/testthat/test-intv_misc.R`

- `intv_duration()` returns `Inf` for lower-, upper- and wholly unbounded
  numeric intervals.
- Equivalent duration tests pass for forward and backwards eras.
- Bounded durations remain unchanged.
- `seq()` on every unbounded shape raises `tempora_unbounded_interval`.
- `intv_seq()` raises the same class if any element is unbounded.
- Bounded elements and empty interval vectors retain existing behaviour.

### D. `tests/testthat/test-intv_sets.R`

Cover numeric and era-backed cases:

- Union with `eternity()` returns an equivalent wholly unbounded interval.
- Intersection with `eternity()` acts as an identity.
- Union of lower- and upper-unbounded intervals returns a wholly unbounded
  bounding interval, even when the inputs are disjoint.
- Overlapping `before()`/`after()` constraints produce the expected bounded
  intersection.
- Touching constraints produce a finite point interval.
- Contradictory constraints raise `tempora_empty_intersection` rather than
  returning a backwards interval.
- Zero-element union and intersection inputs raise a classed error without
  base `min()`/`max()` warnings.
- Missing intervals propagate as missing results.
- Integer-backed and double-backed inputs combine successfully.
- Backwards-era results retain the correct subclass, era and infinity signs.

`intv_difference()` remains unimplemented and unchanged.

### E. `tests/testthat/test-relations.R`

#### Unbounded numeric relation matrices

Use table-driven tests covering every exported relation, in both strict modes,
for representative pairs:

1. `eternity()` versus itself.
2. `eternity()` versus a bounded interval.
3. Two lower-unbounded intervals with different ends.
4. Two upper-unbounded intervals with different starts.
5. Lower- versus upper-unbounded intervals that overlap.
6. Lower- versus upper-unbounded intervals that touch.
7. Lower- versus upper-unbounded intervals that are disjoint.

The complete matrices are important: inclusive formulas can make overlap,
inclusion, beginning and ending relations true for wholly unbounded or
shared-infinite-bound pairs, not just contemporaneity and equality.

Explicitly document and test these representative consequences:

| Expression | Inclusive | Strict |
| --- | --- | --- |
| `equal_to(eternity(), eternity())` | `TRUE` | `TRUE` |
| `starts_with(before(10), before(20))` | `TRUE` | `TRUE` |
| `begins(before(10), before(20))` | `TRUE` | `TRUE` |
| `included_in(before(10), before(20))` | `TRUE` | `FALSE` |
| `ends_with(after(10), after(20))` | `TRUE` | `TRUE` |
| `meets(before(10), after(10))` | `TRUE` | `TRUE` |
| `contemporary_with(before(10), after(10))` | `TRUE` | `FALSE` |
| `contemporary_with(eternity(), interval(10, 20))` | `TRUE` | `TRUE` |

Also test raw two-element numeric vectors containing `Inf`, vectorised list
input and vectorised `tempora_interval` input.

#### Unbounded era-backed relations

Building on PR 1's comparator, add:

- Overlapping unbounded BCE intervals that the old raw comparison would
  incorrectly report as non-contemporary.
- Equivalent BP cases.
- Forward-era controls.
- Era-invariance matrices for representative unbounded pairs expressed in
  equivalent forward and backwards eras.
- Equality between equivalent unbounded intervals expressed in different eras.
- Shared unbounded endpoints after cross-era transformation.
- Strict and inclusive comparisons in both era directions.
- `eternity()` relations in numeric, forward-era and backwards-era forms.

### F. `tests/testthat/test-s3-predicate.R`

Extend the PR 1 tests with infinite era-backed operands:

- All ordering operators with infinite endpoints in forward eras.
- All ordering operators with infinite endpoints in backwards eras.
- Equality after transforming infinite endpoints between eras.
- Missing-value propagation remains distinct from infinite-bound comparison.

## Implementation steps

Delegate implementation to a sub-agent after the documentation and tests are
complete. The sub-agent must not modify the tests or documentation.

### 1. `R/unbounded.R`

- Implement `before()`, `after()`, `ante_quem()`, `post_quem()` and
  `eternity()`.
- Add internal helpers below their callers for resolving the target era,
  selecting chronological infinity signs, validating finite bounds and
  propagating typed missing bounds.
- Reuse `interval()` for recycling, subclass construction and validation.

### 2. `R/s3-interval.R`

- Normalise numeric endpoint fields to double so integer-backed finite
  intervals and double/infinite-backed intervals combine cleanly.
- Reject degenerate infinite points in numeric and era-backed validators.
- Add interval-formatting helpers that describe lower-unbounded intervals as
  `before`, upper-unbounded intervals as `after`, and wholly unbounded
  intervals as `eternity`.
- Preserve finite formatting, missing formatting and raw accessor values.

### 3. `R/intv_misc.R`

- Add explicit boundedness checks to `seq()` and `intv_seq()`.
- Raise `tempora_unbounded_interval` with structured `rlang` messages.
- Leave duration arithmetic unchanged; existing subtraction already produces
  infinite durations.

### 4. `R/intv_sets.R`

- Handle zero-element inputs explicitly with package-prefixed conditions.
- Detect disjoint intersections chronologically and raise
  `tempora_empty_intersection`.
- Return validated results through `interval()`.
- Preserve finite touching intersections and missing results.
- Leave `intv_difference()` unchanged.

### 5. Relations

- Reuse PR 1's comparison helper without changing its design.
- Do not special-case individual Levy relations for infinity.
- Do not change `relation()` definitions or strictness rewriting.

### 6. Generated files and site configuration

- Export the five constructors through roxygen2.
- Regenerate `NAMESPACE` and affected `man/` pages.
- Update `_pkgdown.yml` and the vignette.
- Run focused tests after each component, then the complete test suite.

## PR 2 verification

Completed verification:

- PR 1 is merged into `taq-tpq`; PR 2 reuses its comparator without duplication.
- Formatted output uses `before`, `after` and `eternity`, never mathematical
  infinity symbols or raw `Inf` sentinels.
- `eternity()` is tested and documented for numeric, forward-counted and
  backwards-counted eras.
- No unmatched-`NA` alias or open/closed endpoint model was introduced.
- `devtools::test()` passes with 534 tests and no failures, warnings or skips.
- `devtools::check()` passes with zero errors, warnings or notes.
- `pkgdown::check_pkgdown()` reports no problems.
- `lintr::lint_package()` introduces no new findings. The total fell from 344
  baseline findings to 320 because targeted suppression of the existing static
  `object_usage_linter` false-positive pattern also covered some older lines.
- `NAMESPACE`, `man/unbounded.Rd`, affected reference pages, `_pkgdown.yml` and
  the vignette were regenerated or updated.

## Explicitly out of scope

- An unmatched-`NA` syntax for unbounded endpoints.
- Open or closed endpoint metadata.
- Empty-interval set representation beyond explicit errors for invalid empty
  set-operation cases.
- Implementation of `intv_difference()`.
- Separate TPQ/TAQ or bounded/unbounded S3 subclasses.
- Changes to Levy relation formulas or the public relation API.
