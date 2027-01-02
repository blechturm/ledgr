#' Inspect supported TTR warmup inference rules
#'
#' @return A tibble with columns:
#'   - `ttr_fn`: TTR function name.
#'   - `input`: ledgr input shape.
#'   - `formula`: human-readable warmup formula.
#'   - `required_args`: list column of arguments required for inference.
#'   - `id_args`: list column giving deterministic ID argument order.
#'
#' @examples
#' ledgr_ind_ttr_warmup_rules()
#' @export
ledgr_ind_ttr_warmup_rules <- function() {
  rules <- tibble::tibble(
    ttr_fn = c(
      "RSI", "SMA", "EMA", "ATR", "MACD",
      "WMA", "ROC", "momentum", "CCI", "BBands",
      "aroon", "DonchianChannel", "MFI", "CMF",
      "runMean", "runSD", "runVar", "runMAD"
    ),
    input = c(
      "close", "close", "close", "hlc", "close",
      "close", "close", "close", "hlc", "close",
      "hl", "hl", "hlcv", "hlcv",
      "close", "close", "close", "close"
    ),
    formula = c(
      "n + 1", "n", "n", "n + 1", "max(nFast, nSlow) + nSig - 1",
      "n", "n + 1", "n + 1", "n", "n",
      "n + 1", "n", "n + 1", "n",
      "n", "n", "n", "n"
    )
  )
  rules$required_args <- list(
    "n", "n", "n", "n", c("nFast", "nSlow", "nSig"),
    "n", "n", "n", "n", "n",
    "n", "n", "n", "n",
    "n", "n", "n", "n"
  )
  rules$id_args <- list(
    "n", "n", "n", "n", c("nFast", "nSlow", "nSig"),
    "n", "n", "n", "n", "n",
    "n", "n", "n", "n",
    "n", "n", "n", "n"
  )
  rules
}

#' Construct a ledgr indicator from a supported TTR indicator
#'
#' `ledgr_ind_ttr()` requires the suggested `TTR` package at construction time.
#' Install TTR before creating TTR-backed indicators. For interactive debugging
#' with `ledgr_pulse_snapshot()`, pass an active snapshot handle and the same
#' TTR-backed feature declarations used by the experiment. For multi-column TTR
#' functions where you want several outputs, prefer
#' `ledgr_ind_ttr_outputs()`.
#'
#' @param ttr_fn TTR function name, for example `"RSI"`, `"ATR"`, or `"MACD"`.
#' @param input ledgr input shape. Supported values are `"close"`, `"hl"`,
#'   `"hlc"`, `"ohlc"`, and `"hlcv"`.
#' @param output Output column for multi-column TTR functions. Vector outputs
#'   use `NULL`. For common multi-output functions, use TTR's column names:
#'   `BBands` exposes `dn`, `mavg`, `up`, and `pctB`; `MACD` exposes `macd`
#'   and `signal`, and ledgr also supports derived `histogram`.
#' @param id Optional indicator identifier. If omitted, ledgr builds a stable ID
#'   from the TTR function, explicit arguments, and output column.
#' @param requires_bars Explicit warmup length. Required for unknown TTR
#'   functions. For known functions this is inferred from explicit arguments.
#' @param stable_after First eligible row, which can still be missing. Defaults to `requires_bars`.
#' @param history_class Optional history class for a TTR form that is not a
#'   registered package catalogue row. Registered forms take their class from
#'   the catalogue; a contradicting declaration refuses. An undeclared
#'   unregistered form is disclosed as `"history_dependent"`.
#' @param tolerance Optional comparison tolerance for an unregistered form
#'   declared `"bounded"`; see [ledgr_indicator()]. Registered rows have no
#'   runtime tolerance.
#' @param input_carry Optional input-carry declaration for an unregistered
#'   form; see [ledgr_indicator()]. Registered rows take it from the catalogue
#'   and refuse a declaration.
#' @param ... Explicit arguments forwarded to the TTR function.
#'
#' @details Registered forms declare their required fields, carry policy and
#' history by function, output and arguments. Other forms, including a changed
#' `requires_bars`, follow the custom rules of [ledgr_indicator()]. Verification
#' checks input selection and agreement with TTR. It does not establish that
#' a provider formula is correct or that all versions agree.
#'
#' Each period has minimum 1. MACD uses `max(nFast, nSlow) + nSig - 1` for
#' all outputs in either order. For history-dependent forms this is a readiness
#' minimum. Earlier bars in the same available segment can affect the value.
#' A gap in required inputs or an inactive interval restarts the segment.
#' This includes SMA, runMean, EMA, RSI, MACD, BBands, CCI, MFI, CMF,
#' the ATR `atr` column and WMA at period 1. The first ready value can be
#' missing. An ordinary `NA` is calculation-invalid. A post-warmup `NaN` or
#' infinity stops preparation.
#'
#' Bounded forms use a fixed window. ATR's other columns use the current bar
#' and previous close. ROC and momentum use a pair of closes. Aroon uses the
#' positions of extrema over `n + 1` rows and DonchianChannel uses window
#' extremes. For runSD, runVar, runMAD and WMA from period 2 the bounded
#' claim rests on comparisons with isolated TTR windows alone.
#'
#' Both constructors refuse DPO, SAR and ZigZag because they can use future
#' bars. Use [ledgr_indicator()] for an explicitly causal calculation.
#' A concrete adapter records the TTR version at resolution. Rebuild the
#' definition after changing TTR versions before calculating again.
#'
#' @return A `ledgr_indicator` object.
#' @examples
#' if (requireNamespace("TTR", quietly = TRUE)) {
#'   rsi_14 <- ledgr_ind_ttr("RSI", input = "close", n = 14)
#'   rsi_14$id
#'
#'   atr_20 <- ledgr_ind_ttr("ATR", input = "hlc", output = "atr", n = 20)
#'   atr_20$id
#'
#'   bb_up <- ledgr_ind_ttr("BBands", input = "close", output = "up", n = 20)
#'   ledgr_feature_id(bb_up)
#'
#'   macd <- ledgr_ind_ttr(
#'     "MACD",
#'     input = "close",
#'     output = "macd",
#'     nFast = 12,
#'     nSlow = 26,
#'     nSig = 9,
#'     percent = FALSE
#'   )
#'   macd_signal <- ledgr_ind_ttr(
#'     "MACD",
#'     input = "close",
#'     output = "signal",
#'     nFast = 12,
#'     nSlow = 26,
#'     nSig = 9,
#'     percent = FALSE
#'   )
#'   ledgr_feature_id(list(macd, macd_signal))
#' }
#'
#' @section Articles:
#' Indicators, feature IDs, and warmup:
#' `vignette("indicators", package = "ledgr")`
#' `system.file("doc", "indicators.html", package = "ledgr")`
#' @export
ledgr_ind_ttr <- function(ttr_fn,
                          input,
                          output = NULL,
                          id = NULL,
                          requires_bars = NULL,
                          stable_after = requires_bars,
                          history_class = NULL,
                          tolerance = NULL,
                          input_carry = NULL,
                          ...) {
  ledgr_assert_no_param_refs(
    list(
      ttr_fn = ttr_fn,
      input = input,
      output = output,
      id = id,
      requires_bars = requires_bars,
      stable_after = stable_after,
      history_class = history_class,
      tolerance = tolerance,
      input_carry = input_carry
    ),
    "ledgr_ind_ttr()"
  )
  if (!requireNamespace("TTR", quietly = TRUE)) {
    rlang::abort(
      "Package 'TTR' is required for ledgr_ind_ttr(). Install TTR or use ledgr_indicator() directly.",
      class = "ledgr_missing_optional_dependency"
    )
  }

  ttr_fn <- ledgr_ttr_normalize_fn(ttr_fn)
  input <- ledgr_ttr_normalize_input(input)
  output <- ledgr_ttr_normalize_output(output)
  args <- ledgr_ttr_normalize_args(list(...))
  if (ledgr_contains_param_ref(args)) {
    if (!is.null(requires_bars) || !is.null(stable_after)) {
      rlang::abort(
        "`requires_bars` and `stable_after` must be concrete when `ledgr_ind_ttr()` uses `ledgr_param()`.",
        class = c("ledgr_unsupported_param_placement", "ledgr_invalid_args")
      )
    }
    return(ledgr_new_parameterized_indicator(
      "ledgr_ind_ttr",
      c(
        list(ttr_fn = ttr_fn, input = input, output = output),
        ledgr_ttr_declaration_args(history_class, tolerance, input_carry),
        args
      ),
      names(args)
    ))
  }
  rule <- ledgr_ttr_match_rule(ttr_fn, input)

  if (!is.null(rule)) {
    missing_args <- setdiff(rule$required_args[[1]], names(args))
    if (length(missing_args) > 0) {
      rlang::abort(
        sprintf(
          "TTR::%s requires explicit `%s` for ledgr warmup inference and stable indicator IDs.\nExample: %s",
          ttr_fn,
          paste(missing_args, collapse = "`, `"),
          ledgr_ttr_example_call(ttr_fn, input, rule$required_args[[1]])
        ),
        class = "ledgr_invalid_args"
      )
    }
    inferred_requires <- ledgr_ttr_infer_requires_bars(ttr_fn, args, output = output)
    id_args <- rule$id_args[[1]]
  } else {
    known_rule_inputs <- ledgr_ttr_inputs_for_known_function(ttr_fn)
    if (length(known_rule_inputs) > 0L) {
      rlang::abort(
        sprintf(
          "TTR::%s is a known ledgr TTR function but does not support input = \"%s\". Use input = %s.",
          ttr_fn,
          input,
          paste(sprintf("\"%s\"", known_rule_inputs), collapse = " or ")
        ),
        class = "ledgr_invalid_args"
      )
    }
    if (is.null(requires_bars)) {
      rlang::abort(
        sprintf(
          paste0(
            "No deterministic ledgr warmup rule is available for TTR::%s with input = \"%s\". ",
            "Provide `requires_bars` explicitly. To measure it, run the TTR function on 50+ bars ",
            "and count the leading NA values in the selected output, then add one."
          ),
          ttr_fn,
          input
        ),
        class = "ledgr_invalid_args"
      )
    }
    inferred_requires <- requires_bars
    id_args <- sort(names(args) %||% character(), method = "radix")
  }

  if (is.null(requires_bars)) {
    requires_bars <- inferred_requires
  }
  requires_bars <- ledgr_ttr_validate_positive_integer(requires_bars, "`requires_bars`")
  if (is.null(stable_after)) {
    stable_after <- requires_bars
  }
  stable_after <- ledgr_ttr_validate_positive_integer(stable_after, "`stable_after`")
  if (stable_after < requires_bars) {
    rlang::abort("`stable_after` must be an integer >= `requires_bars`.", class = "ledgr_invalid_args")
  }

  if (is.null(id)) {
    id <- ledgr_ttr_default_id(ttr_fn, id_args, args, output)
  }

  params <- list(
    ttr_fn = ttr_fn,
    ttr_version = as.character(utils::packageVersion("TTR")),
    input = input,
    output = output,
    args = args
  )
  ledgr_ttr_validate_output_contract(params, requires_bars)
  functions <- ledgr_ttr_functions(params)
  catalogue_row <- ledgr_ttr_catalogue_row(ttr_fn, input, output, args, requires_bars)
  if (!is.null(catalogue_row)) {
    if (!is.null(history_class) &&
        !identical(history_class, catalogue_row$history_class[[1L]])) {
      ledgr_indicator_abort_declaration(
        sprintf(
          "Registered TTR form `%s` is catalogued as `%s`; it cannot be declared `%s`.",
          id,
          catalogue_row$history_class[[1L]],
          as.character(history_class)[[1L]]
        ),
        contradiction = TRUE
      )
    }
    if (!is.null(tolerance) && !identical(as.numeric(tolerance), 0)) {
      ledgr_indicator_abort_declaration(
        sprintf(
          "Registered TTR form `%s` is certified by package tests and takes no runtime tolerance.",
          id
        ),
        contradiction = TRUE
      )
    }
    if (!is.null(input_carry)) {
      ledgr_indicator_abort_declaration(
        sprintf(
          "Registered TTR form `%s` takes its input-carry family from the package catalogue; it cannot declare `input_carry`.",
          id
        ),
        contradiction = TRUE
      )
    }
    history_class <- NULL
    tolerance <- NULL
  }

  indicator <- ledgr_indicator(
    id = id,
    fn = functions$fn,
    series_fn = functions$series_fn,
    requires_bars = requires_bars,
    stable_after = stable_after,
    params = params,
    source = "TTR",
    history_class = history_class,
    required_fields = ledgr_ttr_required_fields(input),
    tolerance = tolerance,
    input_carry = input_carry
  )
  if (is.null(catalogue_row)) {
    return(indicator)
  }
  ledgr_indicator_apply_catalogue(indicator, catalogue_row)
}

# Keep the emitted functions identical across construction and recognition,
# including definitions serialized before this check. No provider evaluation.
ledgr_ttr_functions <- function(indicator_params) {
  force(indicator_params)
  list(
    fn = function(window, params = indicator_params) {
      selected <- ledgr_ttr_call(window, params)
      as.numeric(utils::tail(selected, 1L))
    },
    series_fn = function(bars, params = indicator_params) {
      ledgr_ttr_call(bars, params)
    }
  )
}

# Registration uses the closure test in ledgr_feature_adapter_ttr_candidates()
# without rebuilding the candidate or checking its installed version. Keep the
# certification body intact because it binds the feature-engine version.
ledgr_ttr_attests_provider <- function(def) {
  params <- def$params
  if (!(is.list(params) && is.character(params$ttr_fn) &&
        length(params$ttr_fn) == 1L && is.list(params$args %||% list()))) {
    return(FALSE)
  }
  functions <- ledgr_ttr_functions(params)
  identical(def$fn, functions$fn, ignore.environment = TRUE) &&
    identical(def$series_fn, functions$series_fn, ignore.environment = TRUE)
}

ledgr_ttr_declaration_args <- function(history_class, tolerance, input_carry = NULL) {
  out <- list(history_class = history_class, tolerance = tolerance, input_carry = input_carry)
  out[!vapply(out, is.null, logical(1))]
}

ledgr_ttr_required_fields <- function(input) {
  switch(
    input,
    close = "close",
    hl = c("high", "low"),
    hlc = c("high", "low", "close"),
    ohlc = c("open", "high", "low", "close"),
    hlcv = c("high", "low", "close", "volume")
  )
}

# Registered TTR forms: per function, the arguments that never change the
# algorithm (`allowed`), argument values equivalent to the default form
# (`neutral`) and the algorithm-changing variants that are catalogued.
ledgr_ttr_catalogue_spec <- function(ttr_fn) {
  ma <- function(value) {
    stats::setNames(list(list(maType = value)), paste0("maType=", value))
  }
  no_cumulative <- list(cumulative = FALSE)
  switch(
    ttr_fn,
    RSI = list(variants = ma("SMA")),
    SMA = list(),
    EMA = list(
      neutral = list(wilder = FALSE),
      variants = list("wilder=TRUE" = list(wilder = TRUE))
    ),
    ATR = list(variants = ma("SMA")),
    MACD = list(allowed = "percent", variants = ma("SMA")),
    WMA = list(),
    ROC = list(allowed = "type"),
    momentum = list(),
    CCI = list(allowed = "c", variants = ma("EMA")),
    BBands = list(allowed = "sd", variants = ma("EMA")),
    aroon = list(),
    DonchianChannel = list(neutral = list(include.lag = FALSE)),
    MFI = list(),
    CMF = list(),
    runMean = list(neutral = no_cumulative),
    runSD = list(allowed = "sample", neutral = no_cumulative),
    runVar = list(allowed = "sample", neutral = no_cumulative),
    runMAD = list(
      allowed = c("stat", "constant", "non.unique"),
      neutral = no_cumulative
    ),
    NULL
  )
}

ledgr_ttr_catalogue_variant <- function(ttr_fn, args) {
  spec <- ledgr_ttr_catalogue_spec(ttr_fn)
  rules <- ledgr_ind_ttr_warmup_rules()
  if (is.null(spec) || !ttr_fn %in% rules$ttr_fn) return(NULL)
  required <- rules$required_args[[match(ttr_fn, rules$ttr_fn)]]
  rest <- args[setdiff(names(args), c(required, spec$allowed))]
  for (name in names(spec$neutral)) {
    if (name %in% names(rest) && identical(rest[[name]], spec$neutral[[name]])) {
      rest[[name]] <- NULL
    }
  }
  if (length(rest) == 0L) {
    if (ttr_fn == "WMA" && args$n == 1) return("n=1")
    return("default")
  }
  for (variant in names(spec$variants)) {
    wanted <- spec$variants[[variant]]
    if (setequal(names(rest), names(wanted)) &&
        all(vapply(names(wanted), function(name) {
          identical(rest[[name]], wanted[[name]])
        }, logical(1)))) {
      return(variant)
    }
  }
  NULL
}

ledgr_ttr_catalogue_row <- function(ttr_fn, input, output, args, requires_bars) {
  # Single-output functions are catalogued with `output = NULL`; the row
  # label "value" is not a selectable TTR column.
  if (identical(output, "value")) return(NULL)
  if (is.null(ledgr_ttr_match_rule(ttr_fn, input))) return(NULL)
  variant <- ledgr_ttr_catalogue_variant(ttr_fn, args)
  if (is.null(variant)) return(NULL)
  width <- tryCatch(
    ledgr_ttr_infer_requires_bars(ttr_fn, args, output = output),
    error = function(e) NA_integer_
  )
  if (is.na(width) || !identical(as.integer(requires_bars), as.integer(width))) {
    return(NULL)
  }
  ledgr_indicator_catalogue_row(
    "TTR",
    ttr_fn,
    if (is.null(output)) "value" else output,
    variant
  )
}

#' Construct a bundle from all or selected outputs of a TTR indicator
#'
#' `ledgr_ind_ttr_outputs()` is an authoring convenience for multi-column TTR
#' functions such as `BBands`, `MACD`, `ATR`, `aroon`, and
#' `DonchianChannel`. It returns a `ledgr_indicator_bundle` containing ordinary
#' single-output `ledgr_indicator` objects. The bundle is flattened before
#' runtime feature computation, so strategies still read scalar feature IDs.
#' Default bundle IDs are shorter than equivalent hand-written
#' `ledgr_ind_ttr(output = ...)` IDs; use `naming` or hand-written
#' single-output calls when exact legacy IDs matter.
#' When adding a bundle to [ledgr_feature_map()], pass it as an unnamed entry.
#' A named outer entry is refused because bundle output names come from
#' `prefix` or `naming`; the outer name would otherwise be discarded.
#'
#' @param ttr_fn TTR function name, for example `"BBands"` or `"MACD"`.
#' @param input ledgr input shape. Supported values are `"close"`, `"hl"`,
#'   `"hlc"`, `"ohlc"`, and `"hlcv"`.
#' @param outputs Optional character vector of backend output columns to keep.
#'   `NULL` keeps all discovered outputs. For `MACD`, ledgr also exposes a
#'   derived `histogram` output.
#' @param prefix Feature-ID prefix. The default derives a normalized prefix from
#'   `ttr_fn`, for example `"BBands"` becomes `bbands_`. Use a character scalar
#'   such as `"bb"` for concise IDs, or `NULL` to opt into raw output names.
#' @param naming Optional advanced rename escape hatch. Supply a named character
#'   vector whose names are backend outputs and whose values are feature IDs.
#'   `naming` renames selected outputs; it does not filter outputs. Use
#'   `outputs = names(naming)` when renaming a subset.
#' @param requires_bars Explicit warmup length. Required for unknown TTR
#'   functions. For known functions this is inferred from explicit arguments.
#' @param stable_after First eligible row, which can still be missing. Defaults to `requires_bars`.
#' @param history_class,tolerance,input_carry Optional declarations for unregistered TTR
#'   forms, forwarded to [ledgr_ind_ttr()] for every output.
#' @param ... Explicit arguments forwarded to the TTR function.
#'
#' @return A `ledgr_indicator_bundle` object.
#' @examples
#' if (requireNamespace("TTR", quietly = TRUE)) {
#'   bb <- ledgr_ind_ttr_outputs("BBands", input = "close", n = 20)
#'   ledgr_feature_id(bb)
#'
#'   bb_short <- ledgr_ind_ttr_outputs(
#'     "BBands",
#'     input = "close",
#'     outputs = c("dn", "up"),
#'     prefix = "bb",
#'     n = 20
#'   )
#'   ledgr_feature_id(bb_short)
#' }
#'
#' @section Articles:
#' Indicators, feature IDs, and warmup:
#' `vignette("indicators", package = "ledgr")`
#' `system.file("doc", "indicators.html", package = "ledgr")`
#' @export
ledgr_ind_ttr_outputs <- function(ttr_fn,
                                  input,
                                  ...,
                                  outputs = NULL,
                                  prefix = ledgr_ttr_id_token(ttr_fn),
                                  naming = NULL,
                                  requires_bars = NULL,
                                  stable_after = requires_bars,
                                  history_class = NULL,
                                  tolerance = NULL,
                                  input_carry = NULL) {
  ledgr_assert_no_param_refs(
    list(
      ttr_fn = ttr_fn,
      input = input,
      outputs = outputs,
      prefix = prefix,
      naming = naming,
      requires_bars = requires_bars,
      stable_after = stable_after,
      history_class = history_class,
      tolerance = tolerance,
      input_carry = input_carry
    ),
    "ledgr_ind_ttr_outputs()"
  )
  if (!requireNamespace("TTR", quietly = TRUE)) {
    rlang::abort(
      "Package 'TTR' is required for ledgr_ind_ttr_outputs(). Install TTR or use ledgr_indicator() directly.",
      class = "ledgr_missing_optional_dependency"
    )
  }

  ttr_fn <- ledgr_ttr_normalize_fn(ttr_fn)
  input <- ledgr_ttr_normalize_input(input)
  args <- ledgr_ttr_normalize_args(list(...))
  if (ledgr_contains_param_ref(args)) {
    if (!is.null(requires_bars) || !is.null(stable_after)) {
      rlang::abort(
        "`requires_bars` and `stable_after` must be concrete when `ledgr_ind_ttr_outputs()` uses `ledgr_param()`.",
        class = c("ledgr_unsupported_param_placement", "ledgr_invalid_args")
      )
    }
    available_outputs <- ledgr_ttr_known_outputs(ttr_fn)
    selected_outputs <- ledgr_ttr_normalize_outputs(outputs, available_outputs, ttr_fn)
    ids <- ledgr_ttr_bundle_ids(
      ttr_fn = ttr_fn,
      outputs = selected_outputs,
      prefix = prefix,
      naming = naming
    )
    return(ledgr_new_parameterized_bundle(
      "ledgr_ind_ttr_outputs",
      c(
        list(
          ttr_fn = ttr_fn,
          input = input,
          outputs = selected_outputs,
          prefix = prefix,
          naming = naming
        ),
        ledgr_ttr_declaration_args(history_class, tolerance, input_carry),
        args
      ),
      names(args),
      output_aliases = ids
    ))
  }
  rule <- ledgr_ttr_match_rule(ttr_fn, input)

  if (!is.null(rule)) {
    missing_args <- setdiff(rule$required_args[[1]], names(args))
    if (length(missing_args) > 0) {
      rlang::abort(
        sprintf(
          "TTR::%s requires explicit `%s` for ledgr warmup inference and stable indicator IDs.\nExample: %s",
          ttr_fn,
          paste(missing_args, collapse = "`, `"),
          ledgr_ttr_example_call(ttr_fn, input, rule$required_args[[1]])
        ),
        class = "ledgr_invalid_args"
      )
    }
    inferred_requires <- ledgr_ttr_infer_requires_bars(ttr_fn, args, output = NULL)
  } else {
    known_rule_inputs <- ledgr_ttr_inputs_for_known_function(ttr_fn)
    if (length(known_rule_inputs) > 0L) {
      rlang::abort(
        sprintf(
          "TTR::%s is a known ledgr TTR function but does not support input = \"%s\". Use input = %s.",
          ttr_fn,
          input,
          paste(sprintf("\"%s\"", known_rule_inputs), collapse = " or ")
        ),
        class = "ledgr_invalid_args"
      )
    }
    if (is.null(requires_bars)) {
      rlang::abort(
        sprintf(
          paste0(
            "No deterministic ledgr warmup rule is available for TTR::%s with input = \"%s\". ",
            "Provide `requires_bars` explicitly."
          ),
          ttr_fn,
          input
        ),
        class = "ledgr_invalid_args"
      )
    }
    inferred_requires <- requires_bars
  }

  if (is.null(requires_bars)) {
    requires_bars <- inferred_requires
  }
  requires_bars <- ledgr_ttr_validate_positive_integer(requires_bars, "`requires_bars`")
  if (is.null(stable_after)) {
    stable_after <- requires_bars
  }
  stable_after <- ledgr_ttr_validate_positive_integer(stable_after, "`stable_after`")
  if (stable_after < requires_bars) {
    rlang::abort("`stable_after` must be an integer >= `requires_bars`.", class = "ledgr_invalid_args")
  }

  params <- list(
    ttr_fn = ttr_fn,
    ttr_version = as.character(utils::packageVersion("TTR")),
    input = input,
    output = NULL,
    args = args
  )
  available_outputs <- ledgr_ttr_discover_outputs(params, requires_bars)
  selected_outputs <- ledgr_ttr_normalize_outputs(outputs, available_outputs, ttr_fn)
  ids <- ledgr_ttr_bundle_ids(
    ttr_fn = ttr_fn,
    outputs = selected_outputs,
    prefix = prefix,
    naming = naming
  )

  indicators <- Map(function(output, id) {
    do.call(
      ledgr_ind_ttr,
      c(
        list(
          ttr_fn = ttr_fn,
          input = input,
          output = output,
          id = id,
          requires_bars = requires_bars,
          stable_after = stable_after,
          history_class = history_class,
          tolerance = tolerance,
          input_carry = input_carry
        ),
        args
      )
    )
  }, selected_outputs, ids)

  ledgr_new_indicator_bundle(
    indicators,
    metadata = list(
      source = "TTR",
      family = ttr_fn,
      input = input,
      outputs = selected_outputs,
      prefix = if (is.null(prefix)) NULL else ledgr_ttr_id_token(prefix)
    )
  )
}

ledgr_ttr_normalize_fn <- function(ttr_fn) {
  if (!is.character(ttr_fn) || length(ttr_fn) != 1L || is.na(ttr_fn) || !nzchar(ttr_fn)) {
    rlang::abort("`ttr_fn` must be a non-empty character scalar.", class = "ledgr_invalid_args")
  }
  exports <- getNamespaceExports("TTR")
  matched <- exports[exports == ttr_fn]
  if (!length(matched)) matched <- exports[tolower(exports) == tolower(ttr_fn)]
  if (length(matched) != 1L) {
    rlang::abort(sprintf("TTR does not export a function named `%s`.", ttr_fn), class = "ledgr_invalid_args")
  }
  ledgr_ttr_check_causal(matched)
  matched
}

ledgr_ttr_check_causal <- function(name) {
  if (tolower(name) %in% c("dpo", "sar", "zigzag")) {
    rlang::abort(
      sprintf("TTR::%s can use future bars. For an explicitly causal calculation use ledgr_indicator().", name),
      class = "ledgr_invalid_args"
    )
  }
}

ledgr_ttr_normalize_input <- function(input) {
  allowed <- c("close", "hl", "hlc", "ohlc", "hlcv")
  if (!is.character(input) || length(input) != 1L || is.na(input) || !nzchar(input)) {
    rlang::abort("`input` must be one of: close, hl, hlc, ohlc, hlcv.", class = "ledgr_invalid_args")
  }
  input <- tolower(input)
  if (!input %in% allowed) {
    rlang::abort("`input` must be one of: close, hl, hlc, ohlc, hlcv.", class = "ledgr_invalid_args")
  }
  input
}

ledgr_ttr_normalize_output <- function(output) {
  if (is.null(output)) return(NULL)
  if (!is.character(output) || length(output) != 1L || is.na(output) || !nzchar(output)) {
    rlang::abort("`output` must be NULL or a non-empty character scalar.", class = "ledgr_invalid_args")
  }
  output
}

ledgr_ttr_normalize_args <- function(args) {
  if (!is.list(args)) {
    rlang::abort("TTR arguments must be supplied as named arguments.", class = "ledgr_invalid_args")
  }
  if (length(args) == 0L) return(list())
  nms <- names(args)
  if (is.null(nms) || any(is.na(nms)) || any(!nzchar(nms))) {
    rlang::abort("All TTR arguments must be explicitly named.", class = "ledgr_invalid_args")
  }
  args
}

ledgr_ttr_match_rule <- function(ttr_fn, input) {
  rules <- ledgr_ind_ttr_warmup_rules()
  idx <- which(rules$ttr_fn == ttr_fn & rules$input == input)
  if (length(idx) != 1L) return(NULL)
  rules[idx, , drop = FALSE]
}

ledgr_ttr_inputs_for_known_function <- function(ttr_fn) {
  rules <- ledgr_ind_ttr_warmup_rules()
  unique(rules$input[rules$ttr_fn == ttr_fn])
}

ledgr_ttr_known_outputs <- function(ttr_fn) {
  out <- switch(
    ttr_fn,
    ATR = c("tr", "atr", "trueHigh", "trueLow"),
    BBands = c("dn", "mavg", "up", "pctB"),
    MACD = c("macd", "signal", "histogram"),
    aroon = c("aroonUp", "aroonDn", "oscillator"),
    DonchianChannel = c("high", "low", "mid"),
    NULL
  )
  if (is.null(out)) {
    rlang::abort(
      sprintf(
        "Parameterized `ledgr_ind_ttr_outputs()` currently supports ATR, BBands, MACD, aroon, and DonchianChannel; `%s` is not supported in this path. Use concrete bundles or pre-resolve parameter values before calling.",
        ttr_fn
      ),
      class = c("ledgr_unsupported_param_placement", "ledgr_invalid_args")
    )
  }
  out
}

ledgr_ttr_infer_requires_bars <- function(ttr_fn, args, output = NULL) {
  integer_arg <- function(name) ledgr_ttr_validate_positive_integer(args[[name]], sprintf("`%s`", name))
  switch(
    ttr_fn,
    RSI = integer_arg("n") + 1L,
    SMA = integer_arg("n"),
    EMA = integer_arg("n"),
    ATR = integer_arg("n") + 1L,
    WMA = integer_arg("n"),
    ROC = integer_arg("n") + 1L,
    momentum = integer_arg("n") + 1L,
    CCI = integer_arg("n"),
    BBands = integer_arg("n"),
    aroon = integer_arg("n") + 1L,
    DonchianChannel = integer_arg("n"),
    MFI = integer_arg("n") + 1L,
    CMF = integer_arg("n"),
    runMean = integer_arg("n"),
    runSD = integer_arg("n"),
    runVar = integer_arg("n"),
    runMAD = integer_arg("n"),
    MACD = {
      # Add in double precision before checking the final integer width.
      period <- max(integer_arg("nFast"), integer_arg("nSlow"))
      ledgr_ttr_validate_positive_integer(as.double(period) + integer_arg("nSig") - 1, "MACD width")
    },
    rlang::abort(sprintf("No warmup rule for TTR::%s.", ttr_fn), class = "ledgr_invalid_args")
  )
}

ledgr_ttr_validate_positive_integer <- function(value, label) {
  if (!is.numeric(value) || length(value) != 1L || is.na(value) || !is.finite(value) || value < 1 ||
      value > .Machine$integer.max || (value %% 1) != 0) {
    rlang::abort(sprintf("%s must be an integer >= 1.", label), class = "ledgr_invalid_args")
  }
  as.integer(value)
}

ledgr_ttr_example_call <- function(ttr_fn, input, required_args) {
  examples <- c(
    RSI = "ledgr_ind_ttr(\"RSI\", input = \"close\", n = 14)",
    SMA = "ledgr_ind_ttr(\"SMA\", input = \"close\", n = 20)",
    EMA = "ledgr_ind_ttr(\"EMA\", input = \"close\", n = 20)",
    ATR = "ledgr_ind_ttr(\"ATR\", input = \"hlc\", output = \"atr\", n = 20)",
    MACD = "ledgr_ind_ttr(\"MACD\", input = \"close\", output = \"macd\", nFast = 12, nSlow = 26, nSig = 9, percent = FALSE)",
    WMA = "ledgr_ind_ttr(\"WMA\", input = \"close\", n = 10)",
    ROC = "ledgr_ind_ttr(\"ROC\", input = \"close\", n = 10)",
    momentum = "ledgr_ind_ttr(\"momentum\", input = \"close\", n = 10)",
    CCI = "ledgr_ind_ttr(\"CCI\", input = \"hlc\", n = 20)",
    BBands = "ledgr_ind_ttr(\"BBands\", input = \"close\", output = \"up\", n = 20)",
    aroon = "ledgr_ind_ttr(\"aroon\", input = \"hl\", output = \"oscillator\", n = 20)",
    DonchianChannel = "ledgr_ind_ttr(\"DonchianChannel\", input = \"hl\", output = \"mid\", n = 20)",
    MFI = "ledgr_ind_ttr(\"MFI\", input = \"hlcv\", n = 14)",
    CMF = "ledgr_ind_ttr(\"CMF\", input = \"hlcv\", n = 20)",
    runMean = "ledgr_ind_ttr(\"runMean\", input = \"close\", n = 20)",
    runSD = "ledgr_ind_ttr(\"runSD\", input = \"close\", n = 20)",
    runVar = "ledgr_ind_ttr(\"runVar\", input = \"close\", n = 20)",
    runMAD = "ledgr_ind_ttr(\"runMAD\", input = \"close\", n = 20)"
  )
  if (ttr_fn %in% names(examples)) return(examples[[ttr_fn]])
  arg_bits <- paste(sprintf("%s = ?", required_args), collapse = ", ")
  sprintf("ledgr_ind_ttr(\"%s\", input = \"%s\", %s)", ttr_fn, input, arg_bits)
}

ledgr_ttr_default_id <- function(ttr_fn, id_args, args, output) {
  id_args <- c(id_args, sort(setdiff(names(args) %||% character(), id_args), method = "radix"))
  arg_values <- character(0)
  if (length(id_args) > 0L) {
    arg_values <- vapply(id_args, function(name) {
      if (!name %in% names(args)) {
        rlang::abort(sprintf("Missing `%s` for deterministic TTR indicator ID.", name), class = "ledgr_invalid_args")
      }
      value <- args[[name]]
      if (!is.atomic(value) || length(value) != 1L || is.na(value)) {
        rlang::abort(sprintf("`%s` must be a scalar value for deterministic TTR indicator IDs.", name), class = "ledgr_invalid_args")
      }
      ledgr_ttr_id_token(value)
    }, character(1))
  }
  parts <- c("ttr", tolower(ttr_fn), arg_values)
  if (!is.null(output)) parts <- c(parts, ledgr_ttr_id_token(output))
  paste(parts, collapse = "_")
}

ledgr_ttr_id_token <- function(value) {
  out <- tolower(as.character(value))
  out <- gsub("[^a-z0-9]+", "_", out)
  out <- gsub("^_+|_+$", "", out)
  if (!nzchar(out)) "x" else out
}

ledgr_ttr_build_input <- function(bars, input) {
  if (!is.data.frame(bars)) {
    rlang::abort("TTR input bars must be a data.frame.", class = "ledgr_invalid_feature_input")
  }
  required <- switch(
    input,
    close = "close",
    hl = c("high", "low"),
    hlc = c("high", "low", "close"),
    ohlc = c("open", "high", "low", "close"),
    hlcv = c("high", "low", "close", "volume")
  )
  missing <- setdiff(required, names(bars))
  if (length(missing) > 0L) {
    rlang::abort(
      sprintf("TTR input `%s` requires bars columns: %s.", input, paste(missing, collapse = ", ")),
      class = "ledgr_invalid_feature_input"
    )
  }
  switch(
    input,
    close = as.numeric(bars$close),
    hl = structure(
      cbind(as.numeric(bars$high), as.numeric(bars$low)),
      dimnames = list(NULL, c("High", "Low"))
    ),
    hlc = structure(
      cbind(as.numeric(bars$high), as.numeric(bars$low), as.numeric(bars$close)),
      dimnames = list(NULL, c("High", "Low", "Close"))
    ),
    ohlc = structure(
      cbind(as.numeric(bars$open), as.numeric(bars$high), as.numeric(bars$low), as.numeric(bars$close)),
      dimnames = list(NULL, c("Open", "High", "Low", "Close"))
    ),
    hlcv = structure(
      cbind(as.numeric(bars$high), as.numeric(bars$low), as.numeric(bars$close), as.numeric(bars$volume)),
      dimnames = list(NULL, c("High", "Low", "Close", "Volume"))
    )
  )
}

ledgr_ttr_call <- function(bars, params) {
  result <- ledgr_ttr_raw_call(bars, params)
  ledgr_ttr_select_output(result, params$output, params$ttr_fn)
}

# The one TTR call site. Certified catalogue segments pass the TTR function
# resolved at certification (`ttr_fn`) and, for close input, the numeric
# close vector (`x`) instead of a bars frame.
ledgr_ttr_raw_call <- function(bars, params, ttr_fn = NULL, x = NULL) {
  if (is.null(ttr_fn) && !requireNamespace("TTR", quietly = TRUE)) {
    rlang::abort("Package 'TTR' is required to compute this TTR indicator.", class = "ledgr_missing_optional_dependency")
  }
  if (is.null(x)) x <- ledgr_ttr_build_input(bars, params$input)
  if (is.null(ttr_fn)) ttr_fn <- getExportedValue("TTR", params$ttr_fn)
  if (identical(params$input, "hlcv") && params$ttr_fn %in% c("MFI", "CMF")) {
    do.call(ttr_fn, c(list(x[, c("High", "Low", "Close"), drop = FALSE], x[, "Volume"]), params$args))
  } else {
    do.call(ttr_fn, c(list(x), params$args))
  }
}

ledgr_ttr_validate_output_contract <- function(params, requires_bars) {
  bars <- ledgr_ttr_synthetic_bars(requires_bars)
  invisible(ledgr_ttr_call(bars, params))
}

ledgr_ttr_synthetic_bars <- function(requires_bars) {
  if (requires_bars > .Machine$integer.max - 5L) {
    rlang::abort("The TTR validation sample exceeds the integer size limit.", class = "ledgr_invalid_args")
  }
  n <- max(50L, as.integer(requires_bars) + 5L)
  x <- seq_len(n)
  data.frame(
    ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * (x - 1L),
    instrument_id = "TTR_CHECK",
    open = 100 + x,
    high = 101 + x,
    low = 99 + x,
    close = 100 + x,
    volume = 1000 + x,
    stringsAsFactors = FALSE
  )
}

ledgr_ttr_discover_outputs <- function(params, requires_bars) {
  bars <- ledgr_ttr_synthetic_bars(requires_bars)
  result <- ledgr_ttr_raw_call(bars, params)
  if (is.null(dim(result))) {
    rlang::abort(
      sprintf("TTR::%s returned a vector; use ledgr_ind_ttr() for single-output TTR indicators.", params$ttr_fn),
      class = "ledgr_invalid_args"
    )
  }
  cols <- colnames(result)
  if (is.null(cols) || any(!nzchar(cols))) {
    cols <- as.character(seq_len(ncol(result)))
  }
  cols <- as.character(cols)
  if (identical(params$ttr_fn, "MACD") && all(c("macd", "signal") %in% cols)) {
    cols <- c(cols, "histogram")
  }
  cols
}

ledgr_ttr_normalize_outputs <- function(outputs, available, ttr_fn) {
  if (is.null(outputs)) {
    return(available)
  }
  if (!is.character(outputs) || length(outputs) < 1L || anyNA(outputs) || any(!nzchar(outputs))) {
    rlang::abort("`outputs` must be NULL or a non-empty character vector.", class = "ledgr_invalid_args")
  }
  if (anyDuplicated(outputs)) {
    dup <- unique(outputs[duplicated(outputs)])
    rlang::abort(sprintf("`outputs` must be unique; duplicate output: %s.", dup[[1L]]), class = "ledgr_invalid_args")
  }
  missing <- setdiff(outputs, available)
  if (length(missing) > 0L) {
    rlang::abort(
      sprintf(
        "Unknown `outputs` for TTR::%s: %s. Available outputs: %s.",
        ttr_fn,
        paste(missing, collapse = ", "),
        paste(available, collapse = ", ")
      ),
      class = "ledgr_invalid_args"
    )
  }
  outputs
}

ledgr_ttr_bundle_ids <- function(ttr_fn, outputs, prefix, naming = NULL) {
  if (!is.null(naming)) {
    if (!is.character(naming) || length(naming) < 1L || anyNA(naming) || any(!nzchar(naming))) {
      rlang::abort("`naming` must be NULL or a named character vector of feature IDs.", class = "ledgr_invalid_args")
    }
    nms <- names(naming)
    if (is.null(nms) || anyNA(nms) || any(!nzchar(nms))) {
      rlang::abort("`naming` must be named by backend output.", class = "ledgr_invalid_args")
    }
    missing <- setdiff(outputs, nms)
    if (length(missing) > 0L) {
      rlang::abort(
        sprintf(
          "`naming` is missing feature ID(s) for output(s): %s. `naming` renames selected outputs; it does not filter outputs. Use `outputs = names(naming)` when renaming a subset.",
          paste(missing, collapse = ", ")
        ),
        class = "ledgr_invalid_args"
      )
    }
    ids <- unname(as.character(naming[outputs]))
    ledgr_abort_duplicate_feature_ids(ids)
    return(ids)
  }

  output_tokens <- vapply(outputs, ledgr_ttr_id_token, character(1))
  if (is.null(prefix)) {
    ids <- output_tokens
  } else {
    prefix <- ledgr_ttr_id_token(prefix)
    ids <- paste(prefix, output_tokens, sep = "_")
  }
  ledgr_abort_duplicate_feature_ids(ids)
  ids
}

ledgr_ttr_select_output <- function(result, output, ttr_fn) {
  if (is.null(dim(result))) {
    if (!is.null(output)) {
      rlang::abort(
        sprintf("TTR::%s returned a vector; `output` must be NULL.", ttr_fn),
        class = "ledgr_invalid_args"
      )
    }
    return(as.numeric(result))
  }

  cols <- colnames(result)
  if (is.null(cols) || any(!nzchar(cols))) {
    cols <- as.character(seq_len(ncol(result)))
  }
  if (is.null(output)) {
    if (ncol(result) == 1L) return(as.numeric(result[, 1L]))
    rlang::abort(
      sprintf(
        "TTR::%s returned multiple columns; choose `output`. Available outputs: %s.",
        ttr_fn,
        paste(cols, collapse = ", ")
      ),
      class = "ledgr_invalid_args"
    )
  }
  if (identical(ttr_fn, "MACD") && identical(output, "histogram") && all(c("macd", "signal") %in% cols)) {
    return(as.numeric(result[, "macd"] - result[, "signal"]))
  }
  if (!output %in% cols) {
    available <- cols
    if (identical(ttr_fn, "MACD") && all(c("macd", "signal") %in% cols)) {
      available <- c(available, "histogram")
    }
    rlang::abort(
      sprintf(
        "Unknown `output` for TTR::%s: %s. Available outputs: %s.",
        ttr_fn,
        output,
        paste(available, collapse = ", ")
      ),
      class = "ledgr_invalid_args"
    )
  }
  as.numeric(result[, output])
}

# The TTR adapter (R/feature-adapters.R): the registered TTR catalogue rows,
# constructors, certification candidate, raw-call identity and segment
# calculation. The constructors carry the input mapping (close, hl, hlc,
# ohlc, hlcv and the separate volume argument of MFI and CMF), the forwarded
# arguments, the warmup and width rules, the algorithm variants and output
# discovery; the segment carries the raw call, output selection and
# derivation (MACD histogram), normalisation and raw sharing.
ledgr_feature_adapter_ttr <- function() {
  list(
    name = "TTR",
    package = "TTR",
    catalogue_rows = ledgr_feature_adapter_ttr_rows,
    constructors = list(
      ledgr_ind_ttr = ledgr_ind_ttr,
      ledgr_ind_ttr_outputs = ledgr_ind_ttr_outputs
    ),
    candidates = ledgr_feature_adapter_ttr_candidates,
    certified = ledgr_feature_adapter_ttr_certified,
    segment = ledgr_feature_adapter_ttr_segment,
    bind = c(
      "ledgr_feature_adapter_ttr", "ledgr_feature_adapter_ttr_rows", "ledgr_feature_adapter_ttr_candidates",
      "ledgr_feature_adapter_ttr_certified", "ledgr_feature_adapter_ttr_segment",
      "ledgr_ttr_build_input", "ledgr_ind_ttr", "ledgr_ind_ttr_warmup_rules", "ledgr_ttr_declaration_args",
      "ledgr_ttr_functions", "ledgr_ttr_check_causal",
      "ledgr_ttr_required_fields", "ledgr_ttr_catalogue_spec", "ledgr_ttr_catalogue_variant",
      "ledgr_ttr_catalogue_row", "ledgr_ttr_normalize_fn", "ledgr_ttr_normalize_input",
      "ledgr_ttr_normalize_output", "ledgr_ttr_normalize_args", "ledgr_ttr_match_rule",
      "ledgr_ttr_inputs_for_known_function", "ledgr_ttr_infer_requires_bars",
      "ledgr_ttr_validate_positive_integer", "ledgr_ttr_example_call", "ledgr_ttr_default_id",
      "ledgr_ttr_id_token", "ledgr_ttr_validate_output_contract", "ledgr_ttr_synthetic_bars",
      "ledgr_ttr_call", "ledgr_ttr_raw_call", "ledgr_ttr_select_output"
    )
  )
}

ledgr_feature_adapter_ttr_rows <- function(row) {
  close <- "close"
  hl <- "high,low"
  hlc <- "high,low,close"
  hlcv <- "high,low,close,volume"
  rows <- list(
    row("TTR", "RSI", "value", "default", "history_dependent", close, "excluded", "n + 1"),
    row("TTR", "RSI", "value", "maType=SMA", "history_dependent", close, "excluded", "n + 1"),
    row("TTR", "SMA", "value", "default", "history_dependent", close, "eligible", "n"),
    row("TTR", "EMA", "value", "default", "history_dependent", close, "eligible", "n"),
    row("TTR", "EMA", "value", "wilder=TRUE", "history_dependent", close, "eligible", "n")
  )
  for (output in c("tr", "trueHigh", "trueLow")) {
    rows[[length(rows) + 1L]] <- row("TTR", "ATR", output, "default", "bounded", hlc, "excluded", "n + 1")
    rows[[length(rows) + 1L]] <- row("TTR", "ATR", output, "maType=SMA", "bounded", hlc, "excluded", "n + 1")
  }
  rows[[length(rows) + 1L]] <- row("TTR", "ATR", "atr", "default", "history_dependent", hlc, "excluded", "n + 1")
  rows[[length(rows) + 1L]] <- row("TTR", "ATR", "atr", "maType=SMA", "history_dependent", hlc, "excluded", "n + 1")
  for (output in c("macd", "signal", "histogram")) {
    rows[[length(rows) + 1L]] <- row("TTR", "MACD", output, "default", "history_dependent", close, "eligible", "max(nFast, nSlow) + nSig - 1")
    rows[[length(rows) + 1L]] <- row("TTR", "MACD", output, "maType=SMA", "history_dependent", close, "eligible", "max(nFast, nSlow) + nSig - 1")
  }
  rows <- c(rows, list(
    row("TTR", "WMA", "value", "n=1", "history_dependent", close, "eligible", "n"),
    row("TTR", "WMA", "value", "default", "bounded", close, "eligible", "n"),
    row("TTR", "ROC", "value", "default", "bounded", close, "excluded", "n + 1"),
    row("TTR", "momentum", "value", "default", "bounded", close, "excluded", "n + 1"),
    row("TTR", "CCI", "value", "default", "history_dependent", hlc, "excluded", "n"),
    row("TTR", "CCI", "value", "maType=EMA", "history_dependent", hlc, "excluded", "n")
  ))
  for (output in c("dn", "mavg", "up", "pctB")) {
    carry <- if (identical(output, "mavg")) "eligible" else "excluded"
    rows[[length(rows) + 1L]] <- row("TTR", "BBands", output, "default", "history_dependent", close, carry, "n")
    rows[[length(rows) + 1L]] <- row("TTR", "BBands", output, "maType=EMA", "history_dependent", close, carry, "n")
  }
  for (output in c("aroonUp", "aroonDn", "oscillator")) {
    rows[[length(rows) + 1L]] <- row("TTR", "aroon", output, "default", "bounded", hl, "eligible", "n + 1")
  }
  for (output in c("high", "mid", "low")) {
    rows[[length(rows) + 1L]] <- row("TTR", "DonchianChannel", output, "default", "bounded", hl, "eligible", "n")
  }
  c(rows, list(
    row("TTR", "MFI", "value", "default", "history_dependent", hlcv, "excluded", "n + 1"),
    row("TTR", "CMF", "value", "default", "history_dependent", hlcv, "eligible", "n"),
    row("TTR", "runMean", "value", "default", "history_dependent", close, "eligible", "n"),
    row("TTR", "runSD", "value", "default", "bounded", close, "excluded", "n"),
    row("TTR", "runVar", "value", "default", "bounded", close, "excluded", "n"),
    row("TTR", "runMAD", "value", "default", "bounded", close, "excluded", "n")
  ))
}

# The definition's TTR row rebuilt by the public constructor, synthetic
# output validation included; a construction error or a non-catalogue form
# yields no candidate.
ledgr_feature_adapter_ttr_candidates <- function(def) {
  params <- def$params
  if (!(is.list(params) && is.character(params$ttr_fn) &&
        length(params$ttr_fn) == 1L && is.list(params$args %||% list()))) {
    return(list())
  }
  # Only adapter closures attest a provider. A custom author's params, ID
  # and source label make no such claim. Keep canonical identity matching
  # below even for a definition whose functions have been substituted.
  functions <- ledgr_ttr_functions(params)
  adapter <- identical(def$fn, functions$fn, ignore.environment = TRUE) &&
    identical(def$series_fn, functions$series_fn, ignore.environment = TRUE)
  if (!requireNamespace("TTR", quietly = TRUE)) {
    if (!adapter) return(list())
    rlang::abort("Package 'TTR' is required to compute this TTR indicator.", class = "ledgr_missing_optional_dependency")
  }
  if (adapter) {
    ledgr_ttr_check_causal(params$ttr_fn)
    installed <- as.character(utils::packageVersion("TTR"))
    if (!identical(params$ttr_version, installed)) {
      rlang::abort(
        sprintf("Feature %s requires TTR %s. Installed TTR is %s. Rebuild the indicator.",
                def$id, params$ttr_version, installed),
        class = "ledgr_indicator_provider_version_mismatch"
      )
    }
  }
  indicator <- tryCatch(
    do.call(
      ledgr_ind_ttr,
      c(
        list(
          ttr_fn = params$ttr_fn,
          input = params$input,
          output = params$output,
          id = def$id,
          requires_bars = def$requires_bars,
          stable_after = def$stable_after
        ),
        params$args %||% list()
      )
    ),
    error = function(e) NULL
  )
  # A saved form can leave or enter the catalogue when a width changes.
  # Its effective rules must agree on both clocks regardless of whether
  # the original author or the catalogue supplied them.
  registered <- inherits(indicator, "ledgr_indicator") && identical(indicator$history_source, "catalogue")
  conflict <- if (registered) {
    !identical(def$history_class, indicator$history_class) ||
      !identical(def$input_carry, indicator$input_carry) ||
      !identical(def$required_fields, indicator$required_fields) ||
      !identical(def$tolerance, indicator$tolerance)
  } else {
    identical(def$history_source, "catalogue")
  }
  if (adapter && conflict) {
    ledgr_indicator_abort_declaration(
      sprintf("Feature %s no longer matches the TTR catalogue. Rebuild the indicator.", def$id),
      contradiction = TRUE
    )
  }
  if (registered) {
    return(list(list(adapter = "TTR", certification = "catalogue", kind = "ttr", indicator = indicator)))
  }
  list()
}

# Outputs of one TTR call share inputs, segments and the raw result: the key
# is the call's params without the selected output, then the declarations.
ledgr_feature_adapter_ttr_certified <- function(canonical, declarations) {
  call_params <- canonical$params
  call_params$output <- NULL
  list(
    # The TTR function, resolved once per definition.
    ttr_fn = getExportedValue("TTR", canonical$params$ttr_fn),
    ttr_call_key = paste(
      ledgr_parameter_hash(call_params, "indicator"),
      paste(declarations$required_fields, collapse = ","),
      declarations$input_carry,
      declarations$history_class,
      sep = "|"
    )
  )
}

ledgr_feature_adapter_ttr_segment <- function(cert, inputs, fields, rows, cache = NULL) {
  if (!is.environment(cache)) {
    return(ledgr_history_feature_segment_general(cert, inputs, fields, rows))
  }
  def <- cert$def
  params <- def$params %||% list()
  m <- length(rows)
  key <- paste(cert$ttr_call_key, rows[[1L]], rows[[m]], sep = "|")
  raw <- cache[[key]]
  # On a miss TTR gets the selected close vector directly, or the segment
  # frame for other inputs; a hit builds nothing.
  if (is.null(raw)) {
    raw <- if (identical(params$input, "close")) {
      ledgr_ttr_raw_call(NULL, params, cert$ttr_fn, as.numeric(fields$close[rows]))
    } else {
      ledgr_ttr_raw_call(ledgr_history_feature_frame(inputs, fields, rows), params, cert$ttr_fn)
    }
    cache[[key]] <- raw
  }
  ledgr_normalize_feature_series_output(
    ledgr_ttr_select_output(raw, params$output, params$ttr_fn),
    m,
    as.integer(def$stable_after),
    def$id, inputs, rows
  )
}
