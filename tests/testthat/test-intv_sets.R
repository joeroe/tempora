test_that("intv_union() spans earliest start to latest end", {
  result <- intv_union(interval(10, 30), interval(20, 50))
  expect_s3_class(result, "tempora_interval_numeric")
  expect_equal(intv_start(result), 10)
  expect_equal(intv_end(result), 50)
})

test_that("intv_union() works with more than two intervals", {
  result <- intv_union(interval(10, 20), interval(5, 15), interval(25, 50))
  expect_equal(intv_start(result), 5)
  expect_equal(intv_end(result), 50)
})

test_that("intv_intersection() returns latest start to earliest end", {
  result <- intv_intersection(interval(10, 30), interval(20, 50))
  expect_s3_class(result, "tempora_interval_numeric")
  expect_equal(intv_start(result), 20)
  expect_equal(intv_end(result), 30)
})

test_that("intv_intersection() works with more than two intervals", {
  result <- intv_intersection(
    interval(0, 30), interval(10, 40), interval(15, 50)
  )
  expect_equal(intv_start(result), 15)
  expect_equal(intv_end(result), 30)
})

test_that("intv_difference() is not yet implemented", {
  expect_error(intv_difference(interval(0, 10), interval(5, 15)))
})

# yr-backed intervals ---------------------------------------------------

test_that("intv_union() preserves yr subclass", {
  result <- intv_union(
    interval(yr(100, "BP"), yr(50, "BP")),
    interval(yr(75, "BP"), yr(25, "BP"))
  )
  expect_s3_class(result, "tempora_interval_era_yr")
  expect_equal(intv_start(result), yr(100, "BP"))
  expect_equal(intv_end(result), yr(25, "BP"))
})

test_that("intv_intersection() preserves yr subclass", {
  result <- intv_intersection(
    interval(yr(100, "BP"), yr(50, "BP")),
    interval(yr(75, "BP"), yr(25, "BP"))
  )
  expect_s3_class(result, "tempora_interval_era_yr")
  expect_equal(intv_start(result), yr(75, "BP"))
  expect_equal(intv_end(result), yr(50, "BP"))
})

test_that("intv_difference() errors for yr-backed intervals", {
  expect_error(intv_difference(
    interval(yr(100, "BP"), yr(50, "BP")),
    interval(yr(75, "BP"), yr(25, "BP"))
  ))
})

# Unbounded intervals ------------------------------------------------------

test_that("intv_union() supports wholly unbounded intervals", {
  expect_equal(intv_union(eternity(), interval(10, 20)), eternity())
  expect_equal(intv_union(eternity("BP"), before(1000, "BP")), eternity("BP"))
})

test_that("intv_intersection() with eternity() acts as an identity", {
  expect_equal(
    intv_intersection(eternity(), interval(10, 20)),
    interval(10, 20)
  )
  expect_equal(intv_intersection(eternity(), before(10)), before(10))
  expect_equal(
    intv_intersection(eternity("BP"), after(1000, "BP")),
    after(1000, "BP")
  )
})

test_that("intv_union() spans opposite unbounded directions", {
  expect_equal(intv_union(before(0), after(10)), eternity())
  expect_equal(
    intv_union(before(1000, "BP"), after(900, "BP")),
    eternity("BP")
  )
})

test_that("intv_intersection() intersects overlapping unbounded constraints", {
  expect_equal(intv_intersection(before(30), after(20)), interval(20, 30))
  expect_equal(
    intv_intersection(before(1000, "BP"), after(1100, "BP")),
    interval(1100, 1000, "BP")
  )
})

test_that("intv_intersection() retains finite touching intersections", {
  expect_equal(intv_intersection(before(10), after(10)), interval(10, 10))
  expect_equal(
    intv_intersection(before(1000, "BP"), after(1000, "BP")),
    interval(1000, 1000, "BP")
  )
})

test_that("intv_intersection() raises tempora_empty_intersection", {
  expect_error(
    intv_intersection(interval(0, 10), interval(20, 30)),
    class = "tempora_empty_intersection"
  )
  expect_error(
    intv_intersection(before(0), after(10)),
    class = "tempora_empty_intersection"
  )
  expect_error(
    intv_intersection(before(1000, "BP"), after(900, "BP")),
    class = "tempora_empty_intersection"
  )
})

test_that("set operations raise tempora_invalid_argument for empty inputs", {
  expect_error(intv_union(), class = "tempora_invalid_argument")
  expect_error(intv_union(interval()), class = "tempora_invalid_argument")
  expect_error(intv_intersection(), class = "tempora_invalid_argument")
  expect_error(
    intv_intersection(interval()),
    class = "tempora_invalid_argument"
  )
})

test_that("set operations propagate missing unbounded-compatible intervals", {
  missing <- interval(NA_real_, NA_real_)

  expect_equal(intv_union(missing, before(10)), missing)
  expect_equal(intv_intersection(missing, eternity()), missing)
})

test_that("set operations combine integer and unbounded intervals", {
  expect_equal(intv_union(interval(1L, 5L), before(3)), interval(-Inf, 5))
  expect_equal(intv_intersection(interval(1L, 5L), after(3)), interval(3, 5))
})
