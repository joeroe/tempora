test_that("can get start_of() and end_of() a two-element numeric vector", {
  expect_equal(start_of(c(0,1)), 0)
  expect_equal(end_of(c(0,1)), 1)
})

test_that("can get start_of() and end_of() a list of vectors", {
  periods <- list(c(0,1), c(2, 3), c(4, 5))
  expect_equal(start_of(periods), c(0, 2, 4))
  expect_equal(end_of(periods), c(1, 3, 5))
})

# Levy (2025) ordering relations (Table 5, relations 1-4) --------------------

test_that("starts_before_end_of() implements Levy 1a (beg(x) <= end(y))", {
  expect_true(starts_before_end_of(c(0, 2), c(1, 3)))
  expect_false(starts_before_end_of(c(5, 6), c(0, 1)))
  x <- c(1, 2)
  y <- c(0, 1)
  expect_true(starts_before_end_of(x, y))
  expect_false(starts_before_end_of(x, y, strict = TRUE))
})

test_that("ends_after_start_of() implements Levy 1b (end(x) >= beg(y))", {
  expect_true(ends_after_start_of(c(0, 2), c(1, 3)))
  expect_false(ends_after_start_of(c(0, 1), c(5, 6)))
  x <- c(0, 1)
  y <- c(1, 2)
  expect_true(ends_after_start_of(x, y))
  expect_false(ends_after_start_of(x, y, strict = TRUE))
})

test_that("starts_before_start_of() implements Levy 2a (beg(x) <= beg(y))", {
  expect_true(starts_before_start_of(c(0, 1), c(2, 3)))
  expect_false(starts_before_start_of(c(5, 6), c(0, 1)))
  x <- c(1, 2)
  y <- c(1, 3)
  expect_true(starts_before_start_of(x, y))
  expect_false(starts_before_start_of(x, y, strict = TRUE))
})

test_that("starts_after_start_of() implements Levy 2b (beg(x) >= beg(y))", {
  expect_true(starts_after_start_of(c(2, 3), c(0, 1)))
  expect_false(starts_after_start_of(c(0, 1), c(5, 6)))
  x <- c(1, 2)
  y <- c(1, 3)
  expect_true(starts_after_start_of(x, y))
  expect_false(starts_after_start_of(x, y, strict = TRUE))
})

test_that("ends_before_end_of() implements Levy 3a (end(x) <= end(y))", {
  expect_true(ends_before_end_of(c(0, 1), c(2, 3)))
  expect_false(ends_before_end_of(c(5, 6), c(0, 1)))
  x <- c(0, 1)
  y <- c(0, 1)
  expect_true(ends_before_end_of(x, y))
  expect_false(ends_before_end_of(x, y, strict = TRUE))
})

test_that("ends_after_end_of() implements Levy 3b (end(x) >= end(y))", {
  expect_true(ends_after_end_of(c(2, 3), c(0, 1)))
  expect_false(ends_after_end_of(c(0, 1), c(5, 6)))
  x <- c(0, 1)
  y <- c(0, 1)
  expect_true(ends_after_end_of(x, y))
  expect_false(ends_after_end_of(x, y, strict = TRUE))
})

test_that("ends_before_start_of() implements Levy 4a (end(x) <= beg(y))", {
  expect_true(ends_before_start_of(c(0, 1), c(2, 3)))
  expect_false(ends_before_start_of(c(2, 3), c(0, 1)))
  x <- c(0, 1)
  y <- c(1, 2)
  expect_true(ends_before_start_of(x, y))
  expect_false(ends_before_start_of(x, y, strict = TRUE))
})

test_that("starts_after_end_of() implements Levy 4b (beg(x) >= end(y))", {
  expect_true(starts_after_end_of(c(2, 3), c(0, 1)))
  expect_false(starts_after_end_of(c(0, 1), c(2, 3)))
  x <- c(1, 2)
  y <- c(0, 1)
  expect_true(starts_after_end_of(x, y))
  expect_false(starts_after_end_of(x, y, strict = TRUE))
})

# Levy (2025) sequence and contemporaneity (Table 5, relations 5-6) ---------

test_that("meets() returns TRUE when end of x equals start of y", {
  expect_true(meets(c(0, 1), c(1, 2)))
  expect_false(meets(c(0, 1), c(2, 3)))
})

test_that("met_by() returns TRUE when start of x equals end of y", {
  expect_true(met_by(c(1, 2), c(0, 1)))
  expect_false(met_by(c(2, 3), c(0, 1)))
})

test_that("contemporary_with() returns TRUE for intervals sharing any time", {
  expect_true(contemporary_with(c(0, 2), c(1, 3)))
  expect_true(contemporary_with(c(0, 3), c(1, 2)))
  expect_false(contemporary_with(c(0, 1), c(2, 3)))
  expect_false(contemporary_with(c(2, 3), c(0, 1)))
  expect_true(contemporary_with(c(0, 1), c(1, 2)))
  expect_false(contemporary_with(c(0, 1), c(1, 2), strict = TRUE))
})

# Levy (2025) start and end inclusion (Table 5, relations 7-8) --------------

test_that("starts_during() returns TRUE when x's start falls within y", {
  expect_true(starts_during(c(1, 3), c(0, 2)))
  expect_false(starts_during(c(0, 2), c(1, 3)))
  expect_true(starts_during(c(2, 3), c(0, 2)))
  expect_false(starts_during(c(2, 3), c(0, 2), strict = TRUE))
})

test_that("includes_start_of() returns TRUE when y's start falls within x", {
  expect_true(includes_start_of(c(0, 2), c(1, 3)))
  expect_false(includes_start_of(c(1, 3), c(0, 2)))
  expect_true(includes_start_of(c(0, 1), c(1, 3)))
  expect_false(includes_start_of(c(0, 1), c(1, 3), strict = TRUE))
})

test_that("ends_during() returns TRUE when x's end falls within y (Levy 8a)", {
  expect_true(ends_during(c(0, 3), c(1, 5)))
  expect_true(ends_during(c(0, 2), c(0, 4)))
  expect_false(ends_during(c(0, 1), c(2, 3)))
  expect_false(ends_during(c(0, 5), c(2, 3)))
  expect_false(ends_during(c(2, 5), c(0, 3)))
  expect_true(ends_during(c(0, 3), c(0, 3)))
  expect_true(ends_during(c(0, 3), c(0, 5)))
  expect_true(ends_during(c(0, 5), c(0, 5)))
  expect_false(ends_during(c(0, 3), c(0, 3), strict = TRUE))
  expect_false(ends_during(c(0, 3), c(0, 3), strict = TRUE))
  expect_false(ends_during(c(0, 5), c(0, 5), strict = TRUE))
  expect_true(ends_during(c(0, 3), c(1, 5)))
  expect_true(contemporary_with(c(0, 3), c(1, 5)))
})

test_that("includes_end_of() returns TRUE when y's end falls within x (Levy 8b)", {
  expect_true(includes_end_of(c(0, 5), c(1, 3)))
  expect_true(includes_end_of(c(0, 4), c(0, 2)))
  expect_false(includes_end_of(c(0, 2), c(3, 5)))
  expect_false(includes_end_of(c(0, 2), c(0, 5)))
  expect_false(includes_end_of(c(2, 3), c(3, 4)))
  expect_false(includes_end_of(c(0, 2), c(0, 3)))
  expect_true(includes_end_of(c(0, 3), c(0, 3)))
  expect_true(includes_end_of(c(0, 5), c(0, 3)))
  expect_true(includes_end_of(c(0, 5), c(0, 5)))
  expect_false(includes_end_of(c(0, 3), c(0, 3), strict = TRUE))
  expect_false(includes_end_of(c(0, 3), c(0, 3), strict = TRUE))
  expect_false(includes_end_of(c(0, 5), c(0, 5), strict = TRUE))
  expect_true(includes_end_of(c(0, 5), c(1, 3)))
  expect_true(contemporary_with(c(0, 5), c(1, 3)))
})

# Levy (2025) equal start/end and overlap (Table 5, relations 9-11) ---------

test_that("starts_with() returns TRUE when x and y share start", {
  expect_true(starts_with(c(0, 1), c(0, 2)))
  expect_false(starts_with(c(0, 2), c(1, 2)))
})

test_that("ends_with() returns TRUE when x and y share end", {
  expect_true(ends_with(c(0, 2), c(1, 2)))
  expect_false(ends_with(c(0, 1), c(0, 2)))
})

test_that("overlaps_before() returns TRUE when x starts first and y ends last", {
  expect_true(overlaps_before(c(0, 2), c(1, 3)))
  expect_false(overlaps_before(c(0, 3), c(1, 2)))
  expect_true(overlaps_before(c(0, 2), c(0, 3)))
  expect_false(overlaps_before(c(0, 2), c(0, 3), strict = TRUE))
})

test_that("overlaps_after() returns TRUE when y starts first and x ends last", {
  expect_true(overlaps_after(c(1, 3), c(0, 2)))
  expect_false(overlaps_after(c(1, 2), c(0, 3)))
  expect_true(overlaps_after(c(0, 2), c(0, 1)))
  expect_false(overlaps_after(c(0, 2), c(0, 1), strict = TRUE))
})

# Levy (2025) inclusion (Table 5, relation 12) -------------------------------

test_that("includes() returns TRUE when x fully contains y", {
  expect_true(includes(c(0, 3), c(1, 2)))
  expect_false(includes(c(0, 2), c(1, 3)))
  expect_true(includes(c(0, 3), c(0, 2)))
  expect_false(includes(c(0, 3), c(0, 2), strict = TRUE))
})

test_that("included_in() returns TRUE when x is fully contained within y", {
  expect_true(included_in(c(1, 2), c(0, 3)))
  expect_false(included_in(c(1, 3), c(0, 2)))
  expect_true(included_in(c(0, 2), c(0, 3)))
  expect_false(included_in(c(0, 2), c(0, 3), strict = TRUE))
})

# Levy (2025) beginning, ending, equality (Table 5, relations 13-15) ---------

test_that("begins() works", {
  expect_true(begins(c(0, 1), c(0, 2)))
  expect_false(begins(c(1, 2), c(0, 2)))
  expect_true(begins(c(0, 1), c(0, 1)))
  expect_false(begins(c(0, 1), c(0, 1), strict = TRUE))
})

test_that("begun_by() works", {
  expect_true(begun_by(c(0, 2), c(0, 1)))
  expect_false(begun_by(c(1, 2), c(0, 1)))
  expect_true(begun_by(c(0, 1), c(0, 1)))
  expect_false(begun_by(c(0, 1), c(0, 1), strict = TRUE))
})

test_that("ends() works", {
  expect_true(ends(c(1, 2), c(0, 2)))
  expect_false(ends(c(1, 2), c(0, 3)))
  expect_true(ends(c(1, 2), c(1, 2)))
  expect_false(ends(c(1, 2), c(1, 2), strict = TRUE))
})

test_that("ended_by() works", {
  expect_true(ended_by(c(0, 2), c(1, 2)))
  expect_false(ended_by(c(0, 3), c(1, 2)))
  expect_true(ended_by(c(1, 2), c(1, 2)))
  expect_false(ended_by(c(1, 2), c(1, 2), strict = TRUE))
})

test_that("equal_to() works", {
  expect_true(equal_to(c(0, 2), c(0, 2)))
  expect_false(equal_to(c(0, 2), c(1, 2)))
  expect_false(equal_to(c(0, 2), c(0, 3)))
  expect_false(equal_to(c(0, 2), c(1, 3)))
})

# Vectorisation --------------------------------------------------------------

test_that("temporal relations functions are vectorised", {
  x <- list(c(0, 2), c(1, 3), c(5, 6))
  y <- list(c(1, 3), c(2, 4), c(7, 8))

  result <- contemporary_with(x, y)
  expect_length(result, 3)
  expect_true(result[1])
  expect_true(result[2])
  expect_false(result[3])

  result <- starts_before_start_of(x, y)
  expect_length(result, 3)
  expect_true(result[1])
  expect_true(result[2])
  expect_true(result[3])

  result <- equal_to(x, y)
  expect_length(result, 3)
  expect_false(result[1])
  expect_false(result[2])
  expect_false(result[3])
  expect_true(equal_to(list(c(0, 1)), list(c(0, 1))))
})

# tempora_interval inputs ---------------------------------------------------

test_that("start_of() and end_of() work with tempora_interval_numeric", {
  intv <- interval(c(0, 2), c(1, 3))
  expect_equal(start_of(intv), c(0, 2))
  expect_equal(end_of(intv), c(1, 3))
})

test_that("start_of() and end_of() work with tempora_interval_era_yr", {
  intv <- interval(era::yr(c(100, 200), "CE"), era::yr(c(150, 250), "CE"))
  expect_equal(start_of(intv), era::yr(c(100, 200), "CE"))
  expect_equal(end_of(intv), era::yr(c(150, 250), "CE"))
})

test_that("relations functions work with tempora_interval_numeric", {
  x <- interval(0, 2)
  y <- interval(1, 3)
  expect_true(starts_before_end_of(x, y))
  expect_true(contemporary_with(x, y))
  expect_true(overlaps_before(x, y))
})

test_that("relations functions work with tempora_interval_era_yr", {
  x <- interval(era::yr(100, "CE"), era::yr(200, "CE"))
  y <- interval(era::yr(150, "CE"), era::yr(250, "CE"))
  expect_true(starts_before_end_of(x, y))
  expect_true(contemporary_with(x, y))
  expect_true(overlaps_before(x, y))
})

# Era-aware comparison --------------------------------------------------------

relation_test_names <- relation_names()

evaluate_relation_set <- function(x, y, strict = FALSE) {
  result <- purrr::map_lgl(relation_test_names, function(name) {
    relation_function <- get(name, envir = asNamespace("tempora"))
    relation_function(x, y, strict = strict)
  })
  names(result) <- relation_test_names
  result
}

transform_test_interval <- function(x, era) {
  tempora::interval(
    era::yr_transform(tempora::intv_start(x), era),
    era::yr_transform(tempora::intv_end(x), era)
  )
}

backward_era_relation_pairs <- list(
  disjoint = list(
    interval(1200, 1100, "BCE"),
    interval(1000, 900, "BCE")
  ),
  touching = list(
    interval(1200, 1100, "BCE"),
    interval(1100, 1000, "BCE")
  ),
  overlapping = list(
    interval(1200, 1000, "BCE"),
    interval(1100, 900, "BCE")
  ),
  contained = list(
    interval(1200, 900, "BCE"),
    interval(1100, 1000, "BCE")
  )
)

test_that("ends_before_start_of() compares BCE intervals chronologically", {
  x <- interval(1200, 1100, "BCE")
  y <- interval(1000, 900, "BCE")

  expect_true(ends_before_start_of(x, y))
  expect_true(ends_before_start_of(x, y, strict = TRUE))
  expect_true(starts_after_end_of(y, x))
  expect_false(contemporary_with(x, y))
})

test_that("ends_before_start_of() compares BP intervals chronologically", {
  x <- interval(1200, 1100, "BP")
  y <- interval(1000, 900, "BP")

  expect_true(ends_before_start_of(x, y))
  expect_true(ends_before_start_of(x, y, strict = TRUE))
  expect_true(starts_after_end_of(y, x))
  expect_false(contemporary_with(x, y))
})

test_that("ends_before_start_of() preserves forward-era comparisons", {
  x <- interval(900, 1000, "CE")
  y <- interval(1100, 1200, "CE")

  expect_true(ends_before_start_of(x, y))
  expect_true(ends_before_start_of(x, y, strict = TRUE))
  expect_false(contemporary_with(x, y))
})

test_that("relation functions are invariant under era transformation", {
  purrr::walk(backward_era_relation_pairs, function(pair) {
    x <- pair[[1]]
    y <- pair[[2]]
    x_ce <- transform_test_interval(x, era("CE"))
    y_ce <- transform_test_interval(y, era("CE"))

    expect_equal(
      evaluate_relation_set(x, y),
      evaluate_relation_set(x_ce, y_ce)
    )
    expect_equal(
      evaluate_relation_set(x, y, strict = TRUE),
      evaluate_relation_set(x_ce, y_ce, strict = TRUE)
    )
  })
})

test_that("equal_to() harmonises eras before comparing boundaries", {
  x <- interval(1200, 1000, "BCE")
  y <- transform_test_interval(x, era("CE"))

  expect_true(equal_to(x, y))
  expect_true(equal_to(y, x))
  expect_true(equal_to(x, y, strict = TRUE))
  expect_true(starts_with(x, y))
  expect_true(ends_with(x, y))
})

test_that("relation functions vectorise backwards-era intervals", {
  x <- interval(c(1200, 1200, 1000), c(1100, 1000, 900), "BCE")
  y <- interval(c(1000, 1100, 900), c(900, 1000, 800), "BCE")

  expect_equal(ends_before_start_of(x, y), c(TRUE, FALSE, TRUE))
  expect_equal(contemporary_with(x, y), c(FALSE, TRUE, TRUE))
  expect_equal(
    contemporary_with(x, y, strict = TRUE),
    c(FALSE, TRUE, FALSE)
  )
})

# Unbounded intervals ------------------------------------------------------

unbounded_numeric_cases <- list(
  eternity_eternity = list(
    x = interval(-Inf, Inf),
    y = interval(-Inf, Inf),
    inclusive = c(
      "begins", "begun_by", "contemporary_with", "ended_by",
      "ends_after_end_of", "ends_after_start_of", "ends_before_end_of",
      "ends_during", "ends", "ends_with", "equal_to", "included_in",
      "includes_end_of", "includes", "includes_start_of", "overlaps_after",
      "overlaps_before", "starts_after_start_of", "starts_before_end_of",
      "starts_before_start_of", "starts_during", "starts_with"
    ),
    strict = c(
      "contemporary_with", "ends_after_start_of", "ends_with", "equal_to",
      "starts_before_end_of", "starts_with"
    )
  ),
  eternity_bounded = list(
    x = interval(-Inf, Inf),
    y = interval(10, 20),
    inclusive = c(
      "contemporary_with", "ends_after_end_of", "ends_after_start_of",
      "includes_end_of", "includes", "includes_start_of",
      "starts_before_end_of", "starts_before_start_of"
    ),
    strict = c(
      "contemporary_with", "ends_after_end_of", "ends_after_start_of",
      "includes_end_of", "includes", "includes_start_of",
      "starts_before_end_of", "starts_before_start_of"
    )
  ),
  lower_lower = list(
    x = interval(-Inf, 10),
    y = interval(-Inf, 20),
    inclusive = c(
      "begins", "contemporary_with", "ends_after_start_of",
      "ends_before_end_of", "ends_during", "included_in",
      "includes_start_of", "overlaps_before", "starts_after_start_of",
      "starts_before_end_of", "starts_before_start_of", "starts_during",
      "starts_with"
    ),
    strict = c(
      "begins", "contemporary_with", "ends_after_start_of",
      "ends_before_end_of", "ends_during", "starts_before_end_of",
      "starts_with"
    )
  ),
  upper_upper = list(
    x = interval(10, Inf),
    y = interval(20, Inf),
    inclusive = c(
      "contemporary_with", "ended_by", "ends_after_end_of",
      "ends_after_start_of", "ends_before_end_of", "ends_during",
      "ends_with", "includes_end_of", "includes", "includes_start_of",
      "overlaps_before", "starts_before_end_of", "starts_before_start_of"
    ),
    strict = c(
      "contemporary_with", "ended_by", "ends_after_start_of", "ends_with",
      "includes_start_of", "starts_before_end_of", "starts_before_start_of"
    )
  ),
  opposite_overlap = list(
    x = interval(-Inf, 20),
    y = interval(10, Inf),
    inclusive = c(
      "contemporary_with", "ends_after_start_of", "ends_before_end_of",
      "ends_during", "includes_start_of", "overlaps_before",
      "starts_before_end_of", "starts_before_start_of"
    ),
    strict = c(
      "contemporary_with", "ends_after_start_of", "ends_before_end_of",
      "ends_during", "includes_start_of", "overlaps_before",
      "starts_before_end_of", "starts_before_start_of"
    )
  ),
  opposite_touch = list(
    x = interval(-Inf, 10),
    y = interval(10, Inf),
    inclusive = c(
      "contemporary_with", "ends_after_start_of", "ends_before_end_of",
      "ends_before_start_of", "ends_during", "includes_start_of", "meets",
      "overlaps_before", "starts_before_end_of", "starts_before_start_of"
    ),
    strict = c(
      "ends_before_end_of", "meets", "starts_before_end_of",
      "starts_before_start_of"
    )
  ),
  opposite_disjoint = list(
    x = interval(-Inf, 0),
    y = interval(10, Inf),
    inclusive = c(
      "ends_before_end_of", "ends_before_start_of", "starts_before_end_of",
      "starts_before_start_of"
    ),
    strict = c(
      "ends_before_end_of", "ends_before_start_of", "starts_before_end_of",
      "starts_before_start_of"
    )
  )
)

test_that("relation functions implement complete unbounded numeric matrices", {
  purrr::walk(unbounded_numeric_cases, function(case) {
    inclusive <- relation_test_names[evaluate_relation_set(case$x, case$y)]
    strict <- relation_test_names[
      evaluate_relation_set(case$x, case$y, strict = TRUE)
    ]

    expect_setequal(inclusive, case$inclusive)
    expect_setequal(strict, case$strict)
  })
})

test_that("relations preserve shared unbounded-bound semantics", {
  expect_true(equal_to(eternity(), eternity()))
  expect_true(equal_to(eternity(), eternity(), strict = TRUE))
  expect_true(starts_with(before(10), before(20)))
  expect_true(starts_with(before(10), before(20), strict = TRUE))
  expect_true(begins(before(10), before(20)))
  expect_true(begins(before(10), before(20), strict = TRUE))
  expect_true(included_in(before(10), before(20)))
  expect_false(included_in(before(10), before(20), strict = TRUE))
  expect_true(ends_with(after(10), after(20)))
  expect_true(ends_with(after(10), after(20), strict = TRUE))
  expect_true(meets(before(10), after(10)))
  expect_true(meets(before(10), after(10), strict = TRUE))
  expect_true(contemporary_with(before(10), after(10)))
  expect_false(contemporary_with(before(10), after(10), strict = TRUE))
  expect_true(contemporary_with(eternity(), interval(10, 20)))
  expect_true(contemporary_with(eternity(), interval(10, 20), strict = TRUE))
})

test_that("relations accept raw unbounded numeric periods", {
  expect_true(starts_with(c(-Inf, 10), c(-Inf, 20)))
  expect_true(ends_with(c(10, Inf), c(20, Inf)))
  expect_true(equal_to(c(-Inf, Inf), c(-Inf, Inf)))
  expect_true(contemporary_with(c(-Inf, 10), c(10, Inf)))
  expect_false(contemporary_with(c(-Inf, 10), c(10, Inf), strict = TRUE))
})

test_that("relations vectorise unbounded numeric periods", {
  periods_x <- list(c(-Inf, 10), c(-Inf, 0), c(-Inf, Inf))
  periods_y <- list(c(10, Inf), c(10, Inf), c(10, 20))

  expect_equal(contemporary_with(periods_x, periods_y), c(TRUE, FALSE, TRUE))
  expect_equal(
    contemporary_with(periods_x, periods_y, strict = TRUE),
    c(FALSE, FALSE, TRUE)
  )

  x <- c(before(10), after(10), eternity())
  y <- c(before(20), after(20), eternity())
  expect_equal(starts_with(x, y), c(TRUE, FALSE, TRUE))
  expect_equal(ends_with(x, y), c(FALSE, TRUE, TRUE))
  expect_equal(equal_to(x, y), c(FALSE, FALSE, TRUE))
})

unbounded_backward_pairs <- list(
  overlapping = list(
    interval(Inf, 1200, "BCE"),
    interval(1300, -Inf, "BCE")
  ),
  touching = list(
    interval(Inf, 1100, "BCE"),
    interval(1100, -Inf, "BCE")
  ),
  disjoint = list(
    interval(Inf, 1200, "BCE"),
    interval(900, -Inf, "BCE")
  ),
  shared_start = list(
    interval(Inf, 1200, "BCE"),
    interval(Inf, 1000, "BCE")
  ),
  eternity_bounded = list(
    interval(Inf, -Inf, "BCE"),
    interval(1200, 1000, "BCE")
  )
)

test_that("contemporary_with() compares unbounded BCE intervals", {
  overlapping <- unbounded_backward_pairs$overlapping
  touching <- unbounded_backward_pairs$touching
  disjoint <- unbounded_backward_pairs$disjoint

  expect_true(contemporary_with(overlapping[[1]], overlapping[[2]]))
  expect_true(contemporary_with(
    overlapping[[1]], overlapping[[2]], strict = TRUE
  ))
  expect_true(contemporary_with(touching[[1]], touching[[2]]))
  expect_false(contemporary_with(touching[[1]], touching[[2]], strict = TRUE))
  expect_false(contemporary_with(disjoint[[1]], disjoint[[2]]))
})

test_that("contemporary_with() compares unbounded BP intervals", {
  x <- before(1200, "BP")
  y <- after(1300, "BP")

  expect_true(contemporary_with(x, y))
  expect_true(contemporary_with(x, y, strict = TRUE))
})

test_that("contemporary_with() preserves unbounded forward-era comparisons", {
  x <- before(1000, "CE")
  y <- after(900, "CE")

  expect_true(contemporary_with(x, y))
  expect_true(contemporary_with(x, y, strict = TRUE))
})

test_that("unbounded relations are invariant under era transformation", {
  purrr::walk(unbounded_backward_pairs, function(pair) {
    x <- pair[[1]]
    y <- pair[[2]]
    x_ce <- transform_test_interval(x, era("CE"))
    y_ce <- transform_test_interval(y, era("CE"))

    expect_equal(
      evaluate_relation_set(x, y),
      evaluate_relation_set(x_ce, y_ce)
    )
    expect_equal(
      evaluate_relation_set(x, y, strict = TRUE),
      evaluate_relation_set(x_ce, y_ce, strict = TRUE)
    )
  })
})

test_that("equal_to() harmonises unbounded intervals across eras", {
  purrr::walk(
    list(before(1200, "BCE"), after(1000, "BCE"), eternity("BCE")),
    function(x) {
      y <- transform_test_interval(x, era("CE"))

      expect_true(equal_to(x, y))
      expect_true(equal_to(y, x))
      expect_true(equal_to(x, y, strict = TRUE))
    }
  )
})

test_that("starts_with() and ends_with() harmonise unbounded bounds", {
  earlier <- before(1200, "BCE")
  later <- after(1000, "BCE")

  expect_true(starts_with(earlier, transform_test_interval(earlier, era("CE"))))
  expect_true(ends_with(later, transform_test_interval(later, era("CE"))))
})

test_that("eternity() relations work in backwards eras", {
  all_time <- eternity("BCE")
  bounded <- interval(1200, 1000, "BCE")

  expect_true(contemporary_with(all_time, bounded))
  expect_true(contemporary_with(all_time, bounded, strict = TRUE))
  expect_true(includes(all_time, bounded))
  expect_true(includes(all_time, bounded, strict = TRUE))
  expect_true(equal_to(all_time, transform_test_interval(all_time, era("CE"))))
})
