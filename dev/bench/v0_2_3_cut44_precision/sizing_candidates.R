# Cut 44, LDG-3348: candidate rules for fractional sizing in plain R, for the
# checker (sizing_check.R). `exact` is the rule as the product is to compute
# it; the others are planted faults that the case tables must catch:
#
#   quotient          the largest grid value no higher than fl(A / P), with no
#                     look at the cost
#   one_neighbour     the quotient guess repaired by one step each way, with
#                     no search when that does not bracket the answer
#   no_upper_bound    no refusal above the range and no bound K on the search
#   nominal_increment add_value priced on the nominal grid increment g(k)
#                     and not on the represented delta fl(fl(H + g(k)) - H)
#
# step_size(budget, price, digits, holding = NULL, variant = "exact") takes
# equal-length vectors (digits 1 to 7) and returns list(value, refuse): the
# target of each element (the weighted target, or with `holding` the new
# position of an add) and whether the element is refused. A refused element
# has no value.
step_k_max <- 2^52 - 2

# The largest k with k / n <= q, by the scaled floor and its two represented
# neighbours (the numeric spike's quantity grid).
step_grid_floor <- function(q, n) {
  k <- floor(q * n)
  high <- k / n > q
  k[high] <- k[high] - 1
  low <- (k + 1) / n <= q
  k[low] <- k[low] + 1
  k
}

step_size <- function(budget, price, digits, holding = NULL, variant = "exact") {
  m <- length(budget)
  add <- !is.null(holding)
  n <- 10^digits
  k_max <- if (identical(variant, "no_upper_bound")) 2^53 else step_k_max
  valid <- is.finite(budget) & budget >= 0 & is.finite(price) & price > 0
  if (add) valid <- valid & is.finite(holding)
  q <- budget / price
  refuse <- !valid
  if (!identical(variant, "no_upper_bound")) refuse <- refuse | (valid & budget > 0 & !(q <= step_k_max / n))
  value <- if (add) holding else numeric(m)
  value[refuse] <- NA_real_
  act <- which(!refuse & budget > 0)
  if (length(act) == 0L) return(list(value = value, refuse = refuse))
  b <- budget[act]
  p <- price[act]
  nn <- n[act]
  h <- if (add) holding[act] else NULL
  cost <- if (!add || identical(variant, "nominal_increment")) {
    function(k, i = TRUE) (k / nn[i]) * p[i]
  } else {
    function(k, i = TRUE) ((h[i] + k / nn[i]) - h[i]) * p[i]
  }
  if (identical(variant, "quotient")) {
    k <- pmin(step_grid_floor(q[act], nn), k_max)
  } else {
    k <- pmin(floor(q[act] * nn), k_max)
    k[!is.finite(k)] <- k_max
    high <- cost(k) > b
    k[high] <- k[high] - 1
    room <- k < k_max & cost(k + 1) <= b
    k[room] <- k[room] + 1
    if (!identical(variant, "one_neighbour")) {
      tricky <- which(cost(k) > b | (k < k_max & cost(k + 1) <= b))
      if (length(tricky) > 0L) {
        lo <- numeric(length(tricky))
        hi <- rep(k_max + 1, length(tricky))
        while (any(hi - lo > 1)) {
          mid <- lo + floor((hi - lo) / 2)
          fits <- cost(mid, tricky) <= b[tricky]
          lo[fits] <- mid[fits]
          hi[!fits] <- mid[!fits]
        }
        k[tricky] <- lo
      }
    }
  }
  if (add) {
    target <- h + k / nn
    same <- target == h
    target[same] <- h[same]
  } else {
    target <- k / nn
  }
  value[act] <- target
  list(value = value, refuse = refuse)
}
