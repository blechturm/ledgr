# Config rule 8. Only role fingerprints cross the residual JSON boundary.
ledgr_parameter_hash <- function(value, role) {
  ledgr_parameter_hex(ledgr_parameter_fingerprint(value, role))
}

ledgr_parameter_residual <- function(cfg) {
  cfg <- unclass(cfg)
  attr(cfg, "ledgr_feature_indicators") <- NULL
  cfg$params <- cfg$feature_params <- NULL
  if (length(cfg$features$defs)) {
    cfg$features$defs <- lapply(cfg$features$defs, function(def) {
      def$params <- NULL
      def
    })
  }
  cfg
}

ledgr_run_parameter_write <- function(con, id, cfg) {
  ledgr_parameter_write(con, "run", id, c(1L, 1L), c("strategy", "feature"),
                        c(cfg$strategy_params_hash, cfg$feature_params_hash),
                        list(cfg$params, cfg$feature_params))
  defs <- cfg$features$defs
  if (length(defs)) {
    ledgr_parameter_write(con, "run_indicator", id, seq_along(defs),
                          rep.int("indicator", length(defs)),
                          vapply(defs, `[[`, "", "params_hash"), lapply(defs, `[[`, "params"))
  }
}

# The config is the parent. Never treat a missing role as an empty record.
# Keep definition ordinals in storage order, before identity's ID sort.
ledgr_run_parameters <- function(con, id, cfg) {
  read <- function() {
    if (!ledgr_binding_text(cfg[["strategy_params_hash"]]) ||
        !ledgr_binding_text(cfg[["feature_params_hash"]]) ||
        !is.list(cfg$features) || !is.list(cfg$features[["defs"]]) ||
        !identical(cfg$features[["enabled"]], length(cfg$features[["defs"]]) > 0L)) {
      ledgr_parameter_invalid("run", "Missing or inconsistent parameter bindings.")
    }
    hashes <- c(cfg[["strategy_params_hash"]], cfg[["feature_params_hash"]])
    pair <- ledgr_parameter_read(con, "run", id, c(1L, 1L), c("strategy", "feature"), hashes)
    cfg$params <- pair[[1L]]
    cfg$feature_params <- pair[[2L]]
    defs <- cfg$features$defs
    if (length(defs)) {
      hashes <- vapply(defs, function(def) {
        if (!is.list(def) || !ledgr_binding_text(def[["params_hash"]])) {
          ledgr_parameter_invalid("run_indicator", "Missing definition binding.")
        }
        def[["params_hash"]]
      }, "")
      values <- ledgr_parameter_read(con, "run_indicator", id, seq_along(defs),
                                     rep.int("indicator", length(defs)), hashes)
      for (i in seq_along(defs)) defs[[i]]$params <- values[[i]]
      cfg$features$defs <- defs
    }
    cfg
  }
  if (ledgr_diagnostic_explicit_transaction(con)) read() else ledgr_store_transaction(con, read)
}

# Only reached on conflict. No value text is included in the diagnostic.
ledgr_parameter_differences <- function(x, y, path, root = TRUE) {
  if (identical(x, y, num.eq = FALSE)) return(character())
  changed <- function(reason) paste0(path, " (", reason, ")")
  if (is.null(x) || is.null(y)) return(changed("NULL"))
  if (is.list(x) != is.list(y)) return(changed("container"))
  if (!identical(attr(x, "class"), attr(y, "class"))) return(changed("class"))
  if (typeof(x) != typeof(y)) return(changed(if (is.object(x)) "storage type" else "type"))
  if (!identical(attr(x, "levels"), attr(y, "levels"))) return(changed("levels"))
  a <- names(x)
  b <- names(y)
  if (root) {
    keys <- union(a, b)
    left <- match(keys, a)
    right <- match(keys, b)
    return(unlist(lapply(seq_along(keys), function(i) {
      key <- keys[[i]]
      here <- paste0(path, "[[", encodeString(key, quote = '"'), "]]")
      if (is.na(left[[i]]) || is.na(right[[i]])) return(paste0(here, " (presence)"))
      ledgr_parameter_differences(x[[left[[i]]]], y[[right[[i]]]], here, FALSE)
    }), use.names = FALSE))
  }
  if (length(x) != length(y)) return(changed("length"))
  if (!identical(a, b)) {
    return(changed(if (!is.null(a) && !is.null(b) &&
      identical(sort(a, method = "radix"), sort(b, method = "radix"))) "order" else "names"))
  }
  if (is.list(x)) {
    repeated <- duplicated(a) | duplicated(a, fromLast = TRUE)
    return(unlist(lapply(seq_along(x), function(i) {
      ledgr_parameter_differences(x[[i]], y[[i]], paste0(path, ledgr_parameter_step(a, repeated, i)), FALSE)
    }), use.names = FALSE))
  }
  if (identical(x, y)) return(changed("zero sign"))
  if (!identical(is.na(x), is.na(y))) return(changed("missingness"))
  changed("value")
}

ledgr_run_conflict <- function(stored, cfg) {
  differences <- c(
    ledgr_parameter_differences(stored$params, cfg$params, "params"),
    ledgr_parameter_differences(stored$feature_params, cfg$feature_params, "feature_params")
  )
  ids <- function(x) vapply(x$features$defs, `[[`, "", "id")
  at <- match(ids(cfg), ids(stored))
  for (i in which(!is.na(at))) {
    differences <- c(differences, ledgr_parameter_differences(
      stored$features$defs[[at[[i]]]]$params, cfg$features$defs[[i]]$params,
      paste0("indicator params #", i)
    ))
  }
  message <- "Existing run config_hash does not match this invocation."
  if (length(differences)) message <- paste(message, paste(differences, collapse = ", "))
  rlang::abort(message, class = "ledgr_run_hash_mismatch", differences = differences)
}
