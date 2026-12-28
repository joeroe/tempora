#' Set operations for temporal intervals
#'
#' Calculate the union, intersection or difference of vectors of temporal
#' intervals.
#'
#' @details
#' `intv_union()` returns the bounding interval of all inputs and
#' `intv_intersection()` returns their common overlap; both support unbounded
#' intervals. Intersecting disjoint intervals raises an error with class
#' `tempora_empty_intersection`. Calling `intv_union()` or `intv_intersection()`
#' with no interval elements raises `tempora_invalid_argument` rather than
#' manufacturing infinite extrema from an empty input.
#'
#' @param ... Vectors of temporal intervals.
#'
#' @return
#' [interval] vector representing the union, intersection or difference of all
#' the intervals passed to `...`. `intv_union()` and `intv_intersection()`
#' always return a vector of length 1. `intv_difference()` can return more
#' elements, representing a disjoint interval.
#'
#' @name intv_sets
#' @examples
#' x <- interval(10, 30)
#' y <- interval(20, 50)
#'
#' intv_union(x, y)
#' intv_intersection(x, y)
#'
#' intv_union(before(20), after(30))
#' intv_intersection(before(30), after(20))
NULL

#' @rdname intv_sets
#' @export
intv_union <- function(...) {
  intervals <- c(...)
  validate_nonempty_intervals(intervals)
  UseMethod("intv_union", intervals)
}

# nolint start: object_usage_linter.
#' @rdname intv_sets
#' @export
intv_union.tempora_interval_numeric <- function(...) {
  intervals <- c(...)
  interval(
    min(intv_start(intervals)),
    max(intv_end(intervals))
  )
}

#' @rdname intv_sets
#' @export
intv_union.tempora_interval_era_yr <- function(...) {
  intervals <- c(...)
  interval(
    yr_earliest(intv_start(intervals)),
    yr_latest(intv_end(intervals))
  )
}

#' @rdname intv_sets
#' @export
intv_intersection <- function(...) {
  intervals <- c(...)
  validate_nonempty_intervals(intervals)
  UseMethod("intv_intersection", intervals)
}

#' @rdname intv_sets
#' @export
intv_intersection.tempora_interval_numeric <- function(...) {
  intervals <- c(...)
  intersection_interval(
    max(intv_start(intervals)),
    min(intv_end(intervals))
  )
}

#' @rdname intv_sets
#' @export
intv_intersection.tempora_interval_era_yr <- function(...) {
  intervals <- c(...)
  intersection_interval(
    yr_latest(intv_start(intervals)),
    yr_earliest(intv_end(intervals))
  )
}

validate_nonempty_intervals <- function(intervals) {
  if (length(intervals) == 0) {
    abort(
      "Set operations require at least one interval element.",
      class = "tempora_invalid_argument"
    )
  }
  invisible(intervals)
}

intersection_interval <- function(start, end) {
  if (isTRUE(compare_boundaries(start, end, quote(`>`)))) {
    abort(
      "The intervals have no common intersection.",
      class = "tempora_empty_intersection"
    )
  }
  interval(start, end)
}
# nolint end: object_usage_linter.

#' @rdname intv_sets
#' @export
intv_difference <- function(...) {
  intervals <- c(...)
  UseMethod("intv_difference", intervals)
}

#' @rdname intv_sets
#' @export
intv_difference.tempora_interval_numeric <- function(...) {
  abort("`intv_difference()` is not yet implemented!")
}

#' @rdname intv_sets
#' @export
intv_difference.tempora_interval_era_yr <- function(...) {
  abort("`intv_difference()` is not yet implemented!")
}
