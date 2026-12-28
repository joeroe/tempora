unbounded_constructors <- list(
  before = before,
  after = after,
  ante_quem = ante_quem,
  post_quem = post_quem
)

# nolint start: object_usage_linter.
expect_eternity_in_era <- function(era, start, end) {
  intv <- eternity(era)
  expected_era <- era::era(era)

  expect_s3_class(intv, "tempora_interval_era_yr")
  expect_length(intv, 1)
  expect_equal(intv_start(intv), yr(start, expected_era))
  expect_equal(intv_end(intv), yr(end, expected_era))
}
# nolint end: object_usage_linter.

test_that("before() constructs lower-unbounded numeric intervals", {
  intv <- before(c(10, 20))

  expect_s3_class(intv, "tempora_interval_numeric")
  expect_length(intv, 2)
  expect_equal(intv_start(intv), c(-Inf, -Inf))
  expect_equal(intv_end(intv), c(10, 20))
  expect_equal(before(10), interval(-Inf, 10))
})

test_that("after() constructs upper-unbounded numeric intervals", {
  intv <- after(c(10, 20))

  expect_s3_class(intv, "tempora_interval_numeric")
  expect_length(intv, 2)
  expect_equal(intv_start(intv), c(10, 20))
  expect_equal(intv_end(intv), c(Inf, Inf))
  expect_equal(after(10), interval(10, Inf))
})

test_that("ante_quem() and post_quem() are one-sided constructor aliases", {
  expect_equal(ante_quem(c(100, 200)), before(c(100, 200)))
  expect_equal(post_quem(c(100, 200)), after(c(100, 200)))
  expect_equal(ante_quem(1000, "BCE"), before(1000, "BCE"))
  expect_equal(post_quem(1000, "BP"), after(1000, "BP"))
})

test_that("eternity() constructs a wholly unbounded numeric interval", {
  intv <- eternity()

  expect_s3_class(intv, "tempora_interval_numeric")
  expect_length(intv, 1)
  expect_equal(intv, interval(-Inf, Inf))
  expect_equal(intv_start(intv), -Inf)
  expect_equal(intv_end(intv), Inf)
})

test_that("before() constructs era-aware lower-unbounded intervals", {
  ce <- before(1000, "CE")
  bp <- before(1000, era("BP"))

  expect_s3_class(ce, "tempora_interval_era_yr")
  expect_equal(intv_start(ce), yr(-Inf, "CE"))
  expect_equal(intv_end(ce), yr(1000, "CE"))
  expect_equal(intv_start(bp), yr(Inf, "BP"))
  expect_equal(intv_end(bp), yr(1000, "BP"))
})

test_that("after() constructs era-aware upper-unbounded intervals", {
  ce <- after(1000, "CE")
  bp <- after(1000, era("BP"))

  expect_s3_class(ce, "tempora_interval_era_yr")
  expect_equal(intv_start(ce), yr(1000, "CE"))
  expect_equal(intv_end(ce), yr(Inf, "CE"))
  expect_equal(intv_start(bp), yr(1000, "BP"))
  expect_equal(intv_end(bp), yr(-Inf, "BP"))
})

test_that("before() retains and transforms era_yr bounds", {
  bound <- yr(c(1000, 1100), "CE")
  retained <- before(bound)
  transformed <- before(bound, "BP")

  expect_equal(yr_era(intv_start(retained)), era("CE"))
  expect_equal(intv_start(retained), yr(c(-Inf, -Inf), "CE"))
  expect_equal(intv_end(retained), bound)
  expect_equal(intv_end(transformed), yr_transform(bound, era("BP")))
  expect_equal(intv_start(transformed), yr(c(Inf, Inf), "BP"))
})

test_that("after() retains and transforms era_yr bounds", {
  bound <- yr(c(1000, 1100), "BCE")
  retained <- after(bound)
  transformed <- after(bound, "CE")

  expect_equal(yr_era(intv_start(retained)), era("BCE"))
  expect_equal(intv_start(retained), bound)
  expect_equal(intv_end(retained), yr(c(-Inf, -Inf), "BCE"))
  expect_equal(intv_start(transformed), yr_transform(bound, era("CE")))
  expect_equal(intv_end(transformed), yr(c(Inf, Inf), "CE"))
})

test_that("eternity() chooses infinite signs from era direction", {
  expect_eternity_in_era("CE", -Inf, Inf)
  expect_eternity_in_era("BCE", Inf, -Inf)
  expect_eternity_in_era("BP", Inf, -Inf)
})

test_that("unbounded constructors handle empty bounds", {
  numeric_interval <- before(numeric())
  era_interval <- after(yr(numeric(), "BP"))

  expect_s3_class(numeric_interval, "tempora_interval_numeric")
  expect_s3_class(era_interval, "tempora_interval_era_yr")
  expect_length(numeric_interval, 0)
  expect_length(era_interval, 0)
})

test_that("unbounded constructors propagate typed missing bounds", {
  earlier <- before(c(100, NA_real_))
  later <- after(c(100, NA_real_))

  expect_equal(earlier, interval(c(-Inf, NA_real_), c(100, NA_real_)))
  expect_equal(later, interval(c(100, NA_real_), c(Inf, NA_real_)))
  expect_equal(before(yr(NA_real_, "BP")), interval(yr(NA_real_, "BP")))
  expect_true(all(is.na(format(before(NaN)))))
  expect_true(are_na(intv_start(after(NaN))))
  expect_true(are_na(intv_end(after(NaN))))
})

test_that("unbounded constructors reject Inf with tempora_invalid_argument", {
  purrr::walk(unbounded_constructors, function(constructor) {
    expect_error(constructor(Inf), class = "tempora_invalid_argument")
    expect_error(constructor(-Inf), class = "tempora_invalid_argument")
    expect_error(
      constructor(c(100, Inf)),
      class = "tempora_invalid_argument"
    )
  })
})

test_that("unbounded constructors reject types with tempora_invalid_argument", {
  expect_error(before("1000"), class = "tempora_invalid_argument")
  expect_error(after(TRUE), class = "tempora_invalid_argument")
  expect_error(ante_quem(list(1000)), class = "tempora_invalid_argument")
  expect_error(
    post_quem(as.Date("2020-01-01")),
    class = "tempora_invalid_argument"
  )
})

test_that("interval() does not treat unmatched NA as an unbounded alias", {
  expect_error(interval(NA_real_, 100), class = "tempora_invalid_interval")
  expect_error(interval(100, NA_real_), class = "tempora_invalid_interval")
})

test_that("format() describes unbounded intervals in plain English", {
  expect_equal(format(before(1000)), "before 1000")
  expect_equal(format(after(1000)), "after 1000")
  expect_equal(format(eternity()), "eternity")
  expect_equal(format(before(1000, "CE")), "before 1000 CE")
  expect_equal(format(after(1000, "CE")), "after 1000 CE")
  expect_equal(format(eternity("CE")), "eternity CE")
  expect_equal(format(before(1000, "BP")), "before 1000 BP")
  expect_equal(format(after(1000, "BP")), "after 1000 BP")
  expect_equal(format(eternity("BP")), "eternity BP")
})

test_that("format() describes direct infinite constructors in plain English", {
  numeric_interval <- interval(c(-Inf, 0, -Inf), c(0, Inf, Inf))
  era_interval <- interval(
    yr(c(Inf, 1000, Inf), "BCE"),
    yr(c(1000, -Inf, -Inf), "BCE")
  )

  expect_equal(
    format(numeric_interval),
    c("before 0", "after 0", "eternity")
  )
  expect_equal(
    format(era_interval),
    c("before 1000 BCE", "after 1000 BCE", "eternity BCE")
  )
  expect_false(any(grepl("Inf|∞", format(numeric_interval), fixed = FALSE)))
  expect_false(any(grepl("Inf|∞", format(era_interval), fixed = FALSE)))
})
