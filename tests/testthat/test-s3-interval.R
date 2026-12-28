test_that("interval() constructs from scalar inputs", {
  intv <- interval(10, 20)
  expect_s3_class(intv, "tempora_interval_numeric")
  expect_s3_class(intv, "tempora_interval")
  expect_equal(intv_start(intv), 10)
  expect_equal(intv_end(intv), 20)
})

test_that("interval() constructs from vector inputs", {
  intv <- interval(c(10, 20, 30), c(20, 30, 40))
  expect_s3_class(intv, "tempora_interval_numeric")
  expect_equal(intv_start(intv), c(10, 20, 30))
  expect_equal(intv_end(intv), c(20, 30, 40))
})

test_that("interval() recycles unequal-length inputs", {
  intv <- interval(10, c(20, 30))
  expect_equal(intv_start(intv), c(10, 10))
  expect_equal(intv_end(intv), c(20, 30))
})

test_that("interval() errors when recycling is impossible", {
  expect_error(interval(c(1, 2, 3), c(1, 2)))
})

test_that("interval() errors when start > end", {
  expect_error(interval(20, 10), class = "tempora_invalid_interval")
})

test_that("interval() allows matching NA values", {
  intv <- interval(c(10, NA), c(20, NA))
  expect_s3_class(intv, "tempora_interval_numeric")
  expect_equal(intv_start(intv), c(10, NA))
  expect_equal(intv_end(intv), c(20, NA))
})

test_that("interval() errors when NA in start is not matched by NA in end", {
  expect_error(
    interval(c(10, NA), c(20, 30)),
    class = "tempora_invalid_interval"
  )
  expect_error(
    interval(c(10, 20), c(NA, 30)),
    class = "tempora_invalid_interval"
  )
})

test_that("interval() returns empty interval for no arguments", {
  intv <- interval()
  expect_s3_class(intv, "tempora_interval_numeric")
  expect_equal(vec_size(intv), 0L)
})

test_that("is_interval() returns TRUE for intervals", {
  expect_true(is_interval(interval(10, 20)))
})

test_that("is_interval() returns FALSE for non-intervals", {
  expect_false(is_interval(c(10, 20)))
  expect_false(is_interval("interval"))
  expect_false(is_interval(NULL))
})

test_that("format.tempora_interval() formats correctly", {
  intv <- interval(c(10, 20), c(30, 40))
  expect_equal(format(intv), c("10\u201330", "20\u201340"))
})

test_that("format.tempora_interval() handles NA", {
  intv <- interval(c(10, NA), c(30, NA))
  expect_equal(format(intv), c("10\u201330", NA))
})

test_that("vec_ptype_abbr.tempora_interval() returns 'intv'", {
  expect_equal(vec_ptype_abbr(interval(10, 20)), "intv")
})

test_that("vec_ptype_full.tempora_interval() returns 'interval'", {
  expect_equal(vec_ptype_full(interval(10, 20)), "interval")
})

test_that("intv_start() extracts start values", {
  intv <- interval(c(10, 20), c(30, 40))
  expect_equal(intv_start(intv), c(10, 20))
})

test_that("intv_end() extracts end values", {
  intv <- interval(c(10, 20), c(30, 40))
  expect_equal(intv_end(intv), c(30, 40))
})

test_that("intv_start() and intv_end() work for empty intervals", {
  intv <- interval()
  expect_equal(intv_start(intv), numeric())
  expect_equal(intv_end(intv), numeric())
})

test_that("new_interval() errors on mismatched lengths", {
  expect_error(new_interval(1:3, 1:2))
})

# yr-backed intervals ---------------------------------------------------

test_that("interval() constructs from yr inputs", {
  intv <- interval(yr(100, "BP"), yr(50, "BP"))
  expect_s3_class(intv, "tempora_interval_era_yr")
  expect_s3_class(intv, "tempora_interval")
  expect_s3_class(intv_start(intv), "era_yr")
  expect_s3_class(intv_end(intv), "era_yr")
})

test_that("interval() constructs from yr vector inputs", {
  intv <- interval(yr(c(100, 200, 300), "BP"), yr(c(50, 100, 200), "BP"))
  expect_s3_class(intv, "tempora_interval_era_yr")
  expect_equal(intv_start(intv), yr(c(100, 200, 300), "BP"))
  expect_equal(intv_end(intv), yr(c(50, 100, 200), "BP"))
})

test_that("interval() recycles unequal-length yr inputs", {
  intv <- interval(yr(100, "BP"), yr(c(50, 30), "BP"))
  expect_equal(intv_start(intv), yr(c(100, 100), "BP"))
  expect_equal(intv_end(intv), yr(c(50, 30), "BP"))
})

test_that("interval() transforms end to start's era for yr inputs", {
  intv <- interval(yr(100, "BP"), yr(1900, "CE"))
  expect_equal(yr_era(intv_start(intv)), yr_era(intv_end(intv)))
})

test_that("interval() errors when yr start is chronologically after end", {
  expect_error(
    interval(yr(50, "BP"), yr(100, "BP")),
    class = "tempora_invalid_interval"
  )
})

test_that("interval() allows matching NA values for yr inputs", {
  intv <- interval(yr(c(100, NA), "BP"), yr(c(50, NA), "BP"))
  expect_s3_class(intv, "tempora_interval_era_yr")
  expect_equal(intv_start(intv), yr(c(100, NA), "BP"))
  expect_equal(intv_end(intv), yr(c(50, NA), "BP"))
})

test_that("interval() returns empty yr interval for empty yr inputs", {
  intv <- interval(yr(numeric(), "BP"), yr(numeric(), "BP"))
  expect_s3_class(intv, "tempora_interval_era_yr")
  expect_equal(vec_size(intv), 0L)
})

test_that("interval() constructs from numeric inputs with era argument", {
  intv <- interval(1000, 1500, "CE")
  expect_s3_class(intv, "tempora_interval_era_yr")
  expect_equal(intv_start(intv), yr(1000, "CE"))
  expect_equal(intv_end(intv), yr(1500, "CE"))
})

test_that("interval() constructs from numeric vectors with era argument", {
  intv <- interval(c(1500, 2500), c(1000, 2000), "BP")
  expect_s3_class(intv, "tempora_interval_era_yr")
  expect_equal(intv_start(intv), yr(c(1500, 2500), "BP"))
  expect_equal(intv_end(intv), yr(c(1000, 2000), "BP"))
})

test_that("interval() transforms yr inputs to specified era", {
  intv <- interval(yr(1000, "CE"), yr(1500, "CE"), "BP")
  expect_s3_class(intv, "tempora_interval_era_yr")
  expect_equal(yr_era(intv_start(intv)), era("BP"))
  expect_equal(yr_era(intv_end(intv)), era("BP"))
})

test_that("format.tempora_interval_era_yr() formats correctly", {
  intv <- interval(yr(c(100, 200), "BP"), yr(c(50, 100), "BP"))
  expect_equal(format(intv), c("100\u201350 BP", "200\u2013100 BP"))
})

test_that("format.tempora_interval_era_yr() handles NA", {
  intv <- interval(yr(c(100, NA), "BP"), yr(c(50, NA), "BP"))
  expect_equal(format(intv), c("100\u201350 BP", NA))
})

# Unbounded intervals ------------------------------------------------------

test_that("interval() constructs numeric unbounded intervals", {
  intv <- interval(c(-Inf, 0, -Inf, NA_real_), c(0, Inf, Inf, NA_real_))

  expect_s3_class(intv, "tempora_interval_numeric")
  expect_equal(intv_start(intv), c(-Inf, 0, -Inf, NA_real_))
  expect_equal(intv_end(intv), c(0, Inf, Inf, NA_real_))
  expect_equal(format(intv), c("before 0", "after 0", "eternity", NA))
})

test_that("interval() constructs era-backed unbounded intervals", {
  forward <- interval(-Inf, Inf, "CE")
  backward <- interval(Inf, -Inf, "BP")

  expect_equal(intv_start(forward), yr(-Inf, "CE"))
  expect_equal(intv_end(forward), yr(Inf, "CE"))
  expect_equal(intv_start(backward), yr(Inf, "BP"))
  expect_equal(intv_end(backward), yr(-Inf, "BP"))
  expect_equal(format(forward), "eternity CE")
  expect_equal(format(backward), "eternity BP")
})

test_that("interval() rejects infinite points with tempora_invalid_interval", {
  expect_error(interval(-Inf, -Inf), class = "tempora_invalid_interval")
  expect_error(interval(Inf, Inf), class = "tempora_invalid_interval")
  expect_error(
    interval(yr(-Inf, "CE"), yr(-Inf, "CE")),
    class = "tempora_invalid_interval"
  )
  expect_error(
    interval(yr(Inf, "CE"), yr(Inf, "CE")),
    class = "tempora_invalid_interval"
  )
  expect_error(
    interval(yr(-Inf, "BP"), yr(-Inf, "BP")),
    class = "tempora_invalid_interval"
  )
  expect_error(
    interval(yr(Inf, "BP"), yr(Inf, "BP")),
    class = "tempora_invalid_interval"
  )
})

test_that("interval() continues to construct finite points", {
  expect_equal(intv_duration(interval(10, 10)), 0)
  expect_equal(intv_duration(interval(1000, 1000, "BP")), 0)
})

test_that("interval() harmonises numeric field types for combination", {
  intv <- interval(1L, 2L)

  expect_type(intv_start(intv), "double")
  expect_type(intv_end(intv), "double")
})

test_that("unbounded intervals combine with integer-backed intervals", {
  combined <- c(
    interval(1L, 2L),
    interval(-Inf, 0),
    interval(0, Inf)
  )
  expected <- interval(c(1, -Inf, 0), c(2, 0, Inf))

  expect_equal(combined, expected)
  expect_equal(vec_c(interval(1L, 2L), interval(-Inf, 0)), expected[1:2])
  expect_equal(combined[2:3], expected[2:3])
})

test_that("era-backed unbounded intervals combine", {
  combined <- c(before(1000, "BP"), after(900, "BP"), eternity("BP"))
  expected <- interval(
    yr(c(Inf, 900, Inf), "BP"),
    yr(c(1000, -Inf, -Inf), "BP")
  )

  expect_equal(combined, expected)
})

test_that("era transformation preserves unbounded sides", {
  intv <- interval(-Inf, 1000, "CE")
  transformed <- interval(
    yr_transform(intv_start(intv), era("BP")),
    yr_transform(intv_end(intv), era("BP"))
  )

  expect_equal(intv_start(transformed), yr(Inf, "BP"))
  expect_equal(intv_end(transformed), yr_transform(yr(1000, "CE"), era("BP")))
  expect_equal(format(transformed), paste(
    "before",
    vec_data(intv_end(transformed)),
    "BP"
  ))
})
