predicate_comparison_operators <- list(
  `<` = quote(`<`),
  `<=` = quote(`<=`),
  `>` = quote(`>`),
  `>=` = quote(`>=`),
  `==` = quote(`==`),
  `!=` = quote(`!=`)
)

evaluate_predicate_comparisons <- function(x, y) {
  purrr::map_lgl(predicate_comparison_operators, function(op) {
    tempora:::compare_boundaries(x, y, op)
  })
}

expected_earlier_comparisons <- c(
  `<` = TRUE,
  `<=` = TRUE,
  `>` = FALSE,
  `>=` = FALSE,
  `==` = FALSE,
  `!=` = TRUE
)

expected_equal_comparisons <- c(
  `<` = FALSE,
  `<=` = TRUE,
  `>` = FALSE,
  `>=` = TRUE,
  `==` = TRUE,
  `!=` = FALSE
)

test_that("compare_boundaries() applies all numeric comparison operators", {
  expect_equal(
    evaluate_predicate_comparisons(0, 1),
    expected_earlier_comparisons
  )
  expect_equal(
    evaluate_predicate_comparisons(1, 1),
    expected_equal_comparisons
  )
})

test_that("compare_boundaries() compares forward eras chronologically", {
  expect_equal(
    evaluate_predicate_comparisons(yr(100, "CE"), yr(200, "CE")),
    expected_earlier_comparisons
  )
  expect_equal(
    evaluate_predicate_comparisons(yr(100, "CE"), yr(100, "CE")),
    expected_equal_comparisons
  )
})

test_that("compare_boundaries() compares BCE boundaries chronologically", {
  expect_equal(
    evaluate_predicate_comparisons(yr(1100, "BCE"), yr(1000, "BCE")),
    expected_earlier_comparisons
  )
  expect_equal(
    evaluate_predicate_comparisons(yr(1000, "BCE"), yr(1000, "BCE")),
    expected_equal_comparisons
  )
})

test_that("compare_boundaries() compares BP boundaries chronologically", {
  expect_equal(
    evaluate_predicate_comparisons(yr(1100, "BP"), yr(1000, "BP")),
    expected_earlier_comparisons
  )
  expect_equal(
    evaluate_predicate_comparisons(yr(1000, "BP"), yr(1000, "BP")),
    expected_equal_comparisons
  )
})

test_that("compare_boundaries() harmonises eras before ordering comparisons", {
  x <- yr(1000, "CE")
  y <- yr_transform(yr(1100, "CE"), era("BP"))

  expect_equal(
    evaluate_predicate_comparisons(x, y),
    expected_earlier_comparisons
  )
})

test_that("compare_boundaries() harmonises eras before equality comparisons", {
  x <- yr(1000, "CE")
  y <- yr_transform(x, era("BP"))

  expect_equal(
    evaluate_predicate_comparisons(x, y),
    expected_equal_comparisons
  )
  expect_equal(
    evaluate_predicate_comparisons(y, x),
    expected_equal_comparisons
  )
})

test_that("compare_boundaries() vectorises backwards-era comparisons", {
  x <- yr(c(1200, 1000, 800), "BCE")
  y <- yr(c(1000, 1000, 900), "BCE")

  expect_equal(
    compare_boundaries(x, y, quote(`<`)),
    c(TRUE, FALSE, FALSE)
  )
  expect_equal(
    compare_boundaries(x, y, quote(`<=`)),
    c(TRUE, TRUE, FALSE)
  )
  expect_equal(
    compare_boundaries(x, y, quote(`>`)),
    c(FALSE, FALSE, TRUE)
  )
  expect_equal(
    compare_boundaries(x, y, quote(`>=`)),
    c(FALSE, TRUE, TRUE)
  )
  expect_equal(
    compare_boundaries(x, y, quote(`==`)),
    c(FALSE, TRUE, FALSE)
  )
  expect_equal(
    compare_boundaries(x, y, quote(`!=`)),
    c(TRUE, FALSE, TRUE)
  )
})

test_that("compare_boundaries() recycles scalar era boundaries", {
  x <- yr(1000, "BCE")
  y <- yr(c(1200, 1000, 800), "BCE")

  expect_equal(
    compare_boundaries(x, y, quote(`<`)),
    c(FALSE, FALSE, TRUE)
  )
})

test_that("compare_boundaries() vectorises numeric comparisons", {
  expect_equal(
    compare_boundaries(c(0, 2, 3), c(1, 2, 2), quote(`<`)),
    c(TRUE, FALSE, FALSE)
  )
  expect_equal(
    compare_boundaries(c(0, 2, 3), c(1, 2, 2), quote(`==`)),
    c(FALSE, TRUE, FALSE)
  )
})

test_that("compare_boundaries() propagates missing boundaries", {
  x <- yr(c(1000, NA), "BCE")
  y <- yr(c(900, 900), "BCE")

  expect_equal(
    compare_boundaries(x, y, quote(`<`)),
    c(TRUE, NA)
  )
  expect_equal(
    compare_boundaries(x, y, quote(`==`)),
    c(FALSE, NA)
  )
})

test_that("rewrite_to_strict() rewrites ordering operators only", {
  expect_equal(rewrite_to_strict(quote(`<=`)), quote(`<`))
  expect_equal(rewrite_to_strict(quote(`>=`)), quote(`>`))
  expect_equal(rewrite_to_strict(quote(`<`)), quote(`<`))
  expect_equal(rewrite_to_strict(quote(`>`)), quote(`>`))
  expect_equal(rewrite_to_strict(quote(`==`)), quote(`==`))
  expect_equal(rewrite_to_strict(quote(`!=`)), quote(`!=`))
})

# Unbounded boundaries -----------------------------------------------------

expected_later_comparisons <- c(
  `<` = FALSE,
  `<=` = FALSE,
  `>` = TRUE,
  `>=` = TRUE,
  `==` = FALSE,
  `!=` = TRUE
)

test_that("compare_boundaries() compares infinite numeric boundaries", {
  expect_equal(
    evaluate_predicate_comparisons(-Inf, 0),
    expected_earlier_comparisons
  )
  expect_equal(
    evaluate_predicate_comparisons(Inf, 0),
    expected_later_comparisons
  )
  expect_equal(
    evaluate_predicate_comparisons(-Inf, -Inf),
    expected_equal_comparisons
  )
  expect_equal(
    evaluate_predicate_comparisons(Inf, Inf),
    expected_equal_comparisons
  )
})

test_that("compare_boundaries() compares infinite forward-era boundaries", {
  expect_equal(
    evaluate_predicate_comparisons(yr(-Inf, "CE"), yr(1000, "CE")),
    expected_earlier_comparisons
  )
  expect_equal(
    evaluate_predicate_comparisons(yr(Inf, "CE"), yr(1000, "CE")),
    expected_later_comparisons
  )
})

test_that("compare_boundaries() compares infinite backwards-era boundaries", {
  expect_equal(
    evaluate_predicate_comparisons(yr(Inf, "BCE"), yr(1000, "BCE")),
    expected_earlier_comparisons
  )
  expect_equal(
    evaluate_predicate_comparisons(yr(-Inf, "BCE"), yr(1000, "BCE")),
    expected_later_comparisons
  )
  expect_equal(
    evaluate_predicate_comparisons(yr(Inf, "BP"), yr(1000, "BP")),
    expected_earlier_comparisons
  )
  expect_equal(
    evaluate_predicate_comparisons(yr(-Inf, "BP"), yr(1000, "BP")),
    expected_later_comparisons
  )
})

test_that("compare_boundaries() harmonises infinite boundaries across eras", {
  past_ce <- yr(-Inf, "CE")
  future_ce <- yr(Inf, "CE")
  past_bp <- yr_transform(past_ce, era("BP"))
  future_bp <- yr_transform(future_ce, era("BP"))

  expect_equal(
    evaluate_predicate_comparisons(past_ce, past_bp),
    expected_equal_comparisons
  )
  expect_equal(
    evaluate_predicate_comparisons(future_ce, future_bp),
    expected_equal_comparisons
  )
})

test_that("compare_boundaries() separates infinite and missing bounds", {
  x <- yr(c(-Inf, NA), "CE")
  y <- yr(c(-Inf, -Inf), "CE")

  expect_equal(compare_boundaries(x, y, quote(`==`)), c(TRUE, NA))
  expect_equal(compare_boundaries(x, y, quote(`<=`)), c(TRUE, NA))
})
