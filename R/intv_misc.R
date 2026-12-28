# intv_misc.R
# Miscellaneous interval methods

#' Interval durations
#'
#' `intv_duration()` calculates the duration of each temporal interval.
#' `intv_seq()` generates sequences of values within each temporal interval.
#'
#' @details
#' Unbounded intervals have infinite duration. Sequences cannot be generated
#' within unbounded intervals: `intv_seq()` and `seq()` raise an error with
#' class `tempora_unbounded_interval` if any interval has an infinite endpoint.
#'
#' @param x A temporal interval vector (see [interval()]).
#' @param ... Passed to [seq()].
#'
#' @return
#' `intv_duration()` returns a numeric vector of durations (even for
#' [era::yr()]-backed intervals, since durations are not expressed relative to
#' an epoch).
#' `intv_seq()` returns a list of numeric vectors (or [era::yr()] vectors for
#' yr-backed intervals), one per interval.
#'
#' @name intv_duration
#' @examples
#' x <- interval(c(10, 20), c(30, 40))
#' intv_duration(x)
#' intv_seq(x, by = 5)
#'
#' intv_duration(eternity())
NULL

#' @rdname intv_duration
#' @export
intv_duration <- function(x) {
  UseMethod("intv_duration")
}

#' @rdname intv_duration
#' @export
intv_duration.tempora_interval_numeric <- function(x) {
  intv_end(x) - intv_start(x)
}

#' @rdname intv_duration
#' @export
intv_duration.tempora_interval_era_yr <- function(x) {
  yr_difference(intv_end(x), intv_start(x))
}

#' @rdname intv_duration
#' @export
intv_seq <- function(x, ...) {
  validate_bounded_interval(x)
  purrr::map(x, seq, ...)
}

#' @rdname intv_duration
#' @export
seq.tempora_interval <- function(x, ...) {
  validate_bounded_interval(x)
  if (vec_size(x) > 1) {
    abort(
      c(
        "no method `seq` for interval vectors with length > 1",
        i = "Use `intv_seq()` instead"
      ),
      class = "tempora_no_method"
    )
  }

  # TODO: yr class is dropped when it shouldn't be
  seq(from = intv_start(x), to = intv_end(x), ...)
}

# nolint start: object_usage_linter.
validate_bounded_interval <- function(x) {
  unbounded <- is.infinite(vec_data(intv_start(x))) |
    is.infinite(vec_data(intv_end(x)))
  if (any(unbounded, na.rm = TRUE)) {
    abort(
      "Sequences cannot be generated within unbounded intervals.",
      class = "tempora_unbounded_interval"
    )
  }
  invisible(x)
}
# nolint end: object_usage_linter.
