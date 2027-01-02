ledgr_seed_normalize <- function(seed, arg = "seed", allow_null = TRUE) {
  if (is.null(seed)) {
    if (isTRUE(allow_null)) {
      return(NULL)
    }
    rlang::abort(sprintf("`%s` must be an integer-like scalar.", arg), class = "ledgr_invalid_args")
  }

  if (!is.numeric(seed) || length(seed) != 1L || is.na(seed) || !is.finite(seed) || (seed %% 1) != 0) {
    expected <- if (isTRUE(allow_null)) "NULL or an integer-like scalar" else "an integer-like scalar"
    rlang::abort(sprintf("`%s` must be %s.", arg, expected), class = "ledgr_invalid_args")
  }

  out <- suppressWarnings(as.integer(seed))
  if (is.na(out)) {
    rlang::abort(sprintf("`%s` must be a valid R integer seed.", arg), class = "ledgr_invalid_args")
  }
  out
}

ledgr_candidate_seed_contract <- function() {
  paste0("ledgr_candidate_seed_v", ledgr_candidate_seed_rule_version)
}

ledgr_hash_bytes <- function(hex) {
  if (!is.character(hex) || length(hex) != 1L || is.na(hex) ||
      !grepl("^[0-9a-f]{64}$", hex)) {
    rlang::abort("Invalid candidate fingerprint.", class = "ledgr_seed_rule_mismatch")
  }
  i <- seq.int(1L, 63L, 2L)
  as.raw(strtoi(substring(hex, i, i + 1L), 16L))
}

ledgr_grid_seeds <- function(seed, mapping, fold = NULL, window = NULL) {
  if (is.null(seed)) return(rep.int(NA_integer_, nrow(mapping)))
  strategy <- mapping$params_hash
  feature <- mapping$feature_params_hash
  vapply(seq_len(nrow(mapping)), function(i) {
    ledgr_candidate_seed(seed, ledgr_hash_bytes(strategy[[i]]),
                         ledgr_hash_bytes(feature[[i]]), fold, window)
  }, 0L)
}

# Pulse-seed rule v2 (v0.2.3 cut 4, LDG-3159; ws2_rng_design.md Section 2).
#
# pulse_seed(s, p) = fmix32(fmix32(u32(s)) xor u32(p)) mod (2^31 - 1) + 1,
# with fmix32 the MurmurHash3 finalizer. Every value is an unsigned 32-bit
# integer held in a double. The 16-bit splits keep every intermediate below
# 2^33, so the arithmetic is exact on any IEEE-754 platform, and bitwXor only
# ever sees non-negative values below 2^16. The one constant names the rule
# in sweep attributes, candidate provenance, seeded run configurations and
# validation.
ledgr_pulse_seed_rule_version <- 2L

ledgr_seed_contract_current <- function() {
  paste0("ledgr_seed_v", ledgr_pulse_seed_rule_version)
}

ledgr_rng_u32 <- function(x) x %% 4294967296

ledgr_rng_xor32 <- function(a, b) {
  bitwXor(as.integer(a %/% 65536), as.integer(b %/% 65536)) * 65536 +
    bitwXor(as.integer(a %% 65536), as.integer(b %% 65536))
}

ledgr_rng_mul32 <- function(a, b) {
  al <- a %% 65536
  ah <- a %/% 65536
  bl <- b %% 65536
  bh <- b %/% 65536
  (al * bl + ((ah * bl + al * bh) %% 65536) * 65536) %% 4294967296
}

ledgr_rng_fmix32 <- function(h) {
  h <- ledgr_rng_xor32(h, h %/% 65536)
  h <- ledgr_rng_mul32(h, 2246822507)
  h <- ledgr_rng_xor32(h, h %/% 8192)
  h <- ledgr_rng_mul32(h, 3266489909)
  ledgr_rng_xor32(h, h %/% 65536)
}

# The one owner of the rule. Vectorised over `pulse_idx`, the positions on the
# run's own pulse calendar; the seed's mix is computed once per call. The fold
# calls it once per fold over the whole calendar and reads by index. A NULL
# execution seed returns NULL.
ledgr_pulse_seeds <- function(execution_seed, pulse_idx) {
  if (is.null(execution_seed)) {
    return(NULL)
  }
  execution_seed <- ledgr_seed_normalize(
    execution_seed,
    arg = "execution_seed",
    allow_null = FALSE
  )
  if (!is.numeric(pulse_idx) ||
      anyNA(pulse_idx) ||
      any(!is.finite(pulse_idx)) ||
      any(pulse_idx < 1) ||
      any(pulse_idx > 2147483647) ||
      any(pulse_idx %% 1 != 0)) {
    rlang::abort(
      "`pulse_idx` must hold positive integer-like values no larger than 2147483647.",
      class = "ledgr_invalid_args"
    )
  }
  seed_mix <- ledgr_rng_fmix32(ledgr_rng_u32(as.numeric(execution_seed)))
  mixed <- ledgr_rng_fmix32(ledgr_rng_xor32(seed_mix, ledgr_rng_u32(as.numeric(pulse_idx))))
  as.integer(mixed %% 2147483647 + 1)
}


ledgr_seed_mismatch <- function() {
  rlang::abort("Candidate seed evidence is missing, stale or inconsistent. Rerun the sweep or session.",
               class = c("ledgr_seed_rule_mismatch", "ledgr_invalid_args"))
}

ledgr_check_seed_markers <- function(x) {
  if (!identical(x[["candidate_seed_contract"]], ledgr_candidate_seed_contract()) ||
      !identical(x[["pulse_seed_contract"]], ledgr_seed_contract_current())) ledgr_seed_mismatch()
}

ledgr_candidate_validate_seed_rule <- function(candidate) {
  p <- candidate$provenance
  ledgr_check_seed_markers(p)
  meta <- candidate$sweep_meta
  if (!is.null(meta)) ledgr_check_seed_markers(meta)
  if (!all(c("master_seed", "params_hash", "feature_params_hash") %in% names(p)) ||
      !identical(ledgr_parameter_hash(candidate$params, "strategy"), p$params_hash) ||
      !identical(ledgr_parameter_hash(candidate$feature_params, "feature"), p$feature_params_hash)) {
    ledgr_seed_mismatch()
  }
  seed <- p$master_seed
  if (!is.null(meta) && !identical(seed, meta$master_seed)) ledgr_seed_mismatch()
  wf <- identical(p$evaluation_scope, "walk_forward")
  fold <- if (wf) p$walk_forward$fold_seq
  if (wf && is.null(fold)) ledgr_seed_mismatch()
  expected <- if (is.null(seed) || (wf && identical(seed, NA_integer_))) {
    NA_integer_
  } else {
    ledgr_candidate_seed(ledgr_seed_normalize(seed), ledgr_hash_bytes(p$params_hash),
                         ledgr_hash_bytes(p$feature_params_hash), fold, if (wf) "test")
  }
  if (!identical(expected, candidate$execution_seed)) ledgr_seed_mismatch()
  invisible(TRUE)
}

# RNG isolation (v0.2.3 cut 4, LDG-3158; ws2_rng_design.md Sections 3-5).
#
# One seeding helper sets the seed and pins the kind in the same call. The
# state helpers capture and restore the caller's RNG kind and `.Random.seed`,
# or its absence. A pending Box-Muller normal is not part of that state.

ledgr_rng_seed_pinned <- function(seed) {
  set.seed(seed, kind = "Mersenne-Twister", normal.kind = "Inversion", sample.kind = "Rejection")
}

ledgr_rng_caller_state <- function() {
  had_seed <- exists(".Random.seed", envir = globalenv(), inherits = FALSE)
  list(
    had_seed = had_seed,
    seed = if (had_seed) get(".Random.seed", envir = globalenv(), inherits = FALSE) else NULL,
    kind = RNGkind()
  )
}

# A present seed carries its kind in its first element. An absent seed is
# restored by setting the kind and then removing the seed the kind change
# created. That kind change is made from this function's own frame (the
# recursion only installs the warning muffler for a Rounding sample kind), so
# the mutation's immediate caller is always `ledgr_rng_restore`.
ledgr_rng_restore <- function(state, muffled = FALSE) {
  if (isTRUE(state$had_seed)) {
    assign(".Random.seed", state$seed, envir = globalenv())
    return(invisible(NULL))
  }
  if (!isTRUE(muffled)) {
    return(withCallingHandlers(
      ledgr_rng_restore(state, muffled = TRUE),
      warning = function(w) invokeRestart("muffleWarning")
    ))
  }
  RNGkind(state$kind[[1L]], state$kind[[2L]], state$kind[[3L]])
  if (exists(".Random.seed", envir = globalenv(), inherits = FALSE)) {
    rm(".Random.seed", envir = globalenv())
  }
  invisible(NULL)
}

# Step 2 of a wrapped export: save the caller's state, evaluate the
# implementation, restore after every inner cleanup on success, error and
# interrupt. Visibility of the implementation's value is kept.
ledgr_rng_preserve_caller <- function(expr) {
  state <- ledgr_rng_caller_state()
  on.exit(ledgr_rng_restore(state), add = TRUE)
  value <- withVisible(expr)
  if (isTRUE(value$visible)) value$value else invisible(value$value)
}

# Step 1 of a wrapped export (decision (15)): force the caller-supplied
# ordinary arguments and dots in the export's own frame, before the caller's
# state is saved, so draws in arguments are the caller's own. Missing
# arguments keep their lazy defaults; formals named in `lazy` (captured
# service expressions) are never forced.
ledgr_rng_force_args <- function(lazy = character(), env = parent.frame()) {
  frames <- sys.frames()
  at <- Position(function(frame) identical(frame, env), frames, right = TRUE)
  if (is.na(at)) {
    rlang::abort("`env` must be the frame of a calling function.", class = "ledgr_invalid_args")
  }
  for (name in names(formals(sys.function(at)))) {
    if (name %in% lazy) {
      next
    }
    if (identical(name, "...")) {
      if (eval(quote(...length()), env) > 0L) {
        eval(quote(list(...)), env)
      }
      next
    }
    if (!eval(call("missing", as.name(name)), env)) {
      get(name, envir = env, inherits = FALSE)
    }
  }
  invisible(NULL)
}

# Every DuckDB append goes through here (decision (3)). duckdb's nonempty
# dbAppendTable() names a temporary view with sample(), so the append keeps
# `.Random.seed`, or its absence, on normal and error exits. An append never
# changes the kind.
ledgr_store_append <- function(con, name, value, temporary = FALSE) {
  had <- exists(".Random.seed", envir = globalenv(), inherits = FALSE)
  old <- if (had) get(".Random.seed", envir = globalenv(), inherits = FALSE)
  on.exit(
    if (had) {
      assign(".Random.seed", old, envir = globalenv())
    } else if (exists(".Random.seed", envir = globalenv(), inherits = FALSE)) {
      rm(".Random.seed", envir = globalenv())
    },
    add = TRUE
  )
  if (!temporary) name <- DBI::Id(catalog = ledgr_run_database(con)$name, schema = "main", table = name)
  DBI::dbAppendTable(con, name, value)
}
