# proto: a private write-only slice of a live configuration.
source(file.path(here, "../parameter_identity/encoding.R"))
same <- function(a, b) identical(a, b, num.eq = FALSE, single.NA = FALSE)
project <- function(cfg) {
  p <- ledgr:::config_hash_payload(cfg)
  list(universe = p$universe$instrument_ids, cash = p$backtest$initial_cash,
       pulse = p$backtest$pulse, seed = p$engine$seed, timing = p$timing_model$type_id,
       strategy = p$strategy_params, feature = p$feature_params)
}
opts <- yyjsonr::opts_write_json(pretty = FALSE, auto_unbox = FALSE, digits = -1L,
                                  null = "null", num_specials = "null")
json_node <- function(x) {
  if (is.null(x)) return(list(type = "NULL"))
  stopifnot(!length(setdiff(names(attributes(x)), "names")))
  v <- if (is.list(x)) lapply(unname(x), json_node) else unname(x)
  if (is.character(v)) v <- enc2utf8(v)
  list(type = typeof(x), size = length(x),
       labels = if (!is.null(names(x))) enc2utf8(names(x)), data = v)
}
json_write <- function(x) {
  charToRaw(enc2utf8(yyjsonr::write_json_str(json_node(x), opts = opts)))
}
writers <- list(json = json_write, native = typed_write)
