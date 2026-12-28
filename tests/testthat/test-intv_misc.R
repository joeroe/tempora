test_that("intv_duration() returns end minus start", {
  intv <- interval(c(10, 20), c(30, 50))
  expect_equal(intv_duration(intv), c(20, 30))
})

test_that("intv_duration() returns zero for point intervals", {
  intv <- interval(10, 10)
  expect_equal(intv_duration(intv), 0)
})

test_that("intv_duration() handles NA", {
  intv <- interval(c(10, NA), c(30, NA))
  expect_equal(intv_duration(intv), c(20, NA))
})

test_that("intv_duration() works for empty intervals", {
  expect_equal(intv_duration(interval()), numeric())
})

test_that("intv_duration() returns numeric for yr-backed intervals", {
  intv <- interval(yr(c(100, 200), "BP"), yr(c(50, 100), "BP"))
  result <- intv_duration(intv)
  expect_type(result, "double")
  expect_false(inherits(result, "era_yr"))
  expect_equal(result, c(50, 100))
})

test_that("intv_seq() generates sequences within intervals", {
  intv <- interval(c(0, 10), c(10, 20))
  result <- intv_seq(intv, by = 5)
  expect_type(result, "list")
  expect_length(result, 2)
  expect_equal(result[[1]], seq(0, 10, by = 5))
  expect_equal(result[[2]], seq(10, 20, by = 5))
})

test_that("intv_seq() returns list of correct length for empty intervals", {
  result <- intv_seq(interval())
  expect_type(result, "list")
  expect_length(result, 0)
})

test_that("seq.tempora_interval works for length-1 intervals", {
  intv <- interval(0, 10)
  expect_equal(seq(intv, by = 5), seq(0, 10, by = 5))
})

test_that("seq.tempora_interval errors for length > 1", {
  intv <- interval(c(0, 10), c(10, 20))
  expect_error(seq(intv), class = "tempora_no_method")
})

# Unbounded intervals ------------------------------------------------------

test_that("intv_duration() returns infinity for unbounded numeric intervals", {
  intv <- interval(c(-Inf, 0, -Inf), c(0, Inf, Inf))

  expect_equal(intv_duration(intv), c(Inf, Inf, Inf))
  expect_equal(intv_duration(eternity()), Inf)
})

test_that("intv_duration() returns infinity for unbounded era intervals", {
  forward <- c(before(1000, "CE"), after(1000, "CE"), eternity("CE"))
  backward <- c(before(1000, "BP"), after(1000, "BP"), eternity("BP"))

  expect_equal(intv_duration(forward), rep(Inf, 3))
  expect_equal(intv_duration(backward), rep(Inf, 3))
})

test_that("seq() raises tempora_unbounded_interval", {
  expect_error(seq(before(10)), class = "tempora_unbounded_interval")
  expect_error(seq(after(10)), class = "tempora_unbounded_interval")
  expect_error(seq(eternity()), class = "tempora_unbounded_interval")
  expect_error(seq(eternity("BP")), class = "tempora_unbounded_interval")
})

test_that("intv_seq() raises tempora_unbounded_interval", {
  expect_error(intv_seq(before(10)), class = "tempora_unbounded_interval")
  expect_error(intv_seq(after(10)), class = "tempora_unbounded_interval")
  expect_error(intv_seq(eternity()), class = "tempora_unbounded_interval")
  expect_error(
    intv_seq(c(interval(0, 10), after(20)), by = 5),
    class = "tempora_unbounded_interval"
  )
})

test_that("intv_seq() retains bounded behaviour alongside unbounded support", {
  expect_equal(intv_seq(interval(0, 10), by = 5), list(c(0, 5, 10)))
  expect_equal(intv_seq(interval()), list())
})
