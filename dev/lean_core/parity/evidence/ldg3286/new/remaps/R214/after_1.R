      {
        scale <- abs(c(fractional$net_by_inst[[1L]], live))
        4 * .Machine$double.eps * max(c(1, scale[is.finite(scale)]))
      }
