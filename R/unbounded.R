# unbounded.R
# Constructors for unbounded temporal intervals

# nolint start: object_usage_linter.

#' Unbounded temporal intervals
#'
#' @description
#' Construct intervals without a chronological start or end. `before()` and
#' `after()` create lower- and upper-unbounded intervals respectively.
#' `ante_quem()` and `post_quem()` are aliases for archaeological terminus ante
#' quem and terminus post quem constraints. `eternity()` creates an interval
#' unbounded in both directions.
#'
#' @details
#' Unbounded bounds are represented by `Inf` and `-Inf`; see [interval()] for
#' their interpretation in forward- and backwards-counted eras. These
#' constructors choose the appropriate signs from the target era. If `bound`
#' is an [era::yr()] vector and `era` is supplied, the bound is transformed to
#' that era before the unbounded bound is added.
#'
#' One-sided intervals are formatted as `"before ..."` and `"after ..."`;
#' wholly unbounded intervals are formatted as `"eternity"`.
#'
#' `bound` must contain finite or missing values. Infinite bounds are rejected.
#' Missing bounds propagate to paired-`NA` missing intervals; they are not
#' interpreted as unbounded bounds. `before()` and `after()` return an empty
#' interval vector for an empty `bound`.
#'
#' @param bound A numeric or [era::yr()] vector containing the finite bound.
#'   Missing values are allowed and propagated as missing intervals.
#' @param era Optional era label or [era::era()] object specifying the target
#'   era.
#'
#' @return
#' `before()`, `after()`, `ante_quem()` and `post_quem()` return an [interval()]
#' vector the same length as `bound`. `eternity()` returns a length-one
#' [interval()].
#'
#' @name unbounded
#'
#' @examples
#' before(1000)
#' after(1000)
#'
#' ante_quem(1200, "BCE")
#' post_quem(1000, "BP")
#'
#' eternity()
#' eternity("BP")
NULL

#' @rdname unbounded
#' @export
before <- function(bound, era = NULL) {
  one_sided_interval(bound, era, "before")
}

#' @rdname unbounded
#' @export
after <- function(bound, era = NULL) {
  one_sided_interval(bound, era, "after")
}

#' @rdname unbounded
#' @export
ante_quem <- function(bound, era = NULL) {
  before(bound, era)
}

#' @rdname unbounded
#' @export
post_quem <- function(bound, era = NULL) {
  after(bound, era)
}

#' @rdname unbounded
#' @export
eternity <- function(era = NULL) {
  if (is.null(era)) {
    return(interval(-Inf, Inf))
  }

  infinities <- chronological_infinities(era::era(era))
  interval(
    yr(infinities[[1]], era),
    yr(infinities[[2]], era)
  )
}

one_sided_interval <- function(bound, era, side) {
  validate_unbounded_bound(bound)
  bound <- resolve_unbounded_bound(bound, era)
  target_era <- if (inherits(bound, "era_yr")) yr_era(bound) else NULL
  infinities <- chronological_infinities(target_era)

  if (identical(side, "before")) {
    return(interval(
      unbounded_endpoint(bound, infinities[[1]]),
      bound
    ))
  }

  interval(bound, unbounded_endpoint(bound, infinities[[2]]))
}

validate_unbounded_bound <- function(bound) {
  if (!is.numeric(bound) && !inherits(bound, "era_yr")) {
    abort(
      "`bound` must be a numeric or `era::yr()` vector.",
      class = "tempora_invalid_argument"
    )
  }
  if (any(is.infinite(vec_data(bound)), na.rm = TRUE)) {
    abort(
      "`bound` must contain only finite or missing values.",
      class = "tempora_invalid_argument"
    )
  }
}

resolve_unbounded_bound <- function(bound, era) {
  if (inherits(bound, "era_yr")) {
    if (!is.null(era)) {
      bound <- yr_transform(bound, era)
    }
    return(bound)
  }
  if (!is.null(era)) {
    return(yr(bound, era))
  }
  bound
}

chronological_infinities <- function(era = NULL) {
  if (!is.null(era) && era_direction(era) < 0) {
    return(c(Inf, -Inf))
  }
  c(-Inf, Inf)
}

unbounded_endpoint <- function(bound, infinity) {
  endpoint <- rep(infinity, vec_size(bound))
  if (inherits(bound, "era_yr")) {
    endpoint <- yr(endpoint, yr_era(bound))
  }
  endpoint[is.na(vec_data(bound))] <- NA_real_
  endpoint
}

# nolint end: object_usage_linter.
