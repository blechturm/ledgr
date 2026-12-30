# Sizing of the LDG-3458 history-read correction, by replay. One process on
# an installed candidate build and the stored run of localize.R:
#   1. one later history read per request with the two per-pulse functions
#      wrapped, to count how often each input repeats from pulse to pulse and
#      to capture the inputs as the objects the read hands over;
#   2. the captured inputs replayed through the built functions and through
#      prototype variants, the loop timed alone.
# Variants: r = reuse across consecutive identical parts of the view (the
# approved mechanism); a = per-ID digest frames reused within the read;
# b = flag names taken from the axis when they are the axis vector itself;
# c = held flags against positions as one sweep per run of pulses, after the
# loop. Every variant must return the built functions' flags on every pulse.
# A diagnostic: the prototypes live in this file only and prove nothing.
#
#   Rscript sizing_replay.R --lib= --inputs=<registry csv> --protocol=<Cut 43 protocol folder>
#     --store=<store of localize.R> --requests=<its requests csv> --out=<folder> [--reps=15]
a <- commandArgs(TRUE)
opt <- function(name) sub(paste0("^--", name, "="), "", grep(paste0("^--", name, "="), a, value = TRUE))
Sys.setenv(CUT43_INPUTS = normalizePath(opt("inputs"), winslash = "/", mustWork = TRUE))
suppressPackageStartupMessages(library(ledgr, lib.loc = opt("lib")))
options(ledgr.debug = FALSE)
source(file.path(opt("protocol"), "workloads.R"))
input <- cut43_input("sharadar")
reps <- if (length(opt("reps"))) as.integer(opt("reps")) else 15L
out_dir <- opt("out")
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
requests <- utils::read.csv(opt("requests"), stringsAsFactors = FALSE, colClasses = "character")
requests <- requests[requests$read == "history", , drop = FALSE]
ids <- c(one = requests$instrument_id[[1L]], other = requests$instrument_id[requests$step == "other"][[1L]])
snapshot <- cut43_open(opt("store"), input)
bt <- ledgr::ledgr_run_open(snapshot, "cut43")
ns <- asNamespace("ledgr")
built <- list(require = get("ledgr_availability_require_view", envir = ns), flags = get("ledgr_availability_view_flags", envir = ns),
  digest = get("ledgr_member_digest", envir = ns))
refuse <- get("ledgr_diagnostic_require_axis", envir = ns)
tag <- get("ledgr_member_digest_tag", envir = ns)
set <- function(name, value) {
  unlockBinding(name, ns)
  assign(name, value, envir = ns)
  lockBinding(name, ns)
}

# --- prototype variants -------------------------------------------------
digest_frames <- function(members, last) {
  ids <- enc2utf8(members)
  at <- match(ids, last$frame_ids)
  if (anyNA(at)) {
    new <- unique(ids[is.na(at)])
    last$frame_ids <- c(last$frame_ids, new)
    last$frames <- c(last$frames, paste0(nchar(new, type = "bytes"), ":", new))
    at <- match(ids, last$frame_ids)
  }
  digest::digest(paste0(c(tag, "\n", last$frames[at]), collapse = ""), algo = "sha256", serialize = FALSE)
}
make_flags <- function(r, b, c) function(view, positions, last) {
  axis <- as.character(view$axis)
  given_member <- view$member
  given_held <- view$held
  if (b && identical(names(given_member), axis) && identical(names(given_held), axis)) {
    position_names <- names(positions)
    if (!identical(axis, last$direct_axis) || !identical(position_names, last$position_names)) {
      last$direct_axis <- axis
      last$position_names <- position_names
      last$ids <- NULL
      last$position_at <- match(axis, position_names)
      last$unambiguous <- anyDuplicated(axis) == 0L
      last$given_member <- NULL
      last$run <- length(last$at_of) + 1L
      last$at_of[[last$run]] <- last$position_at
    }
    if (r) {
      if (!identical(given_member, last$given_member)) {
        last$given_member <- given_member
        last$member <- unname(given_member)
        last$member_sound <- !anyNA(given_member)
      }
      member <- last$member
      member_sound <- last$member_sound
      axis <- last$direct_axis
    } else {
      member <- unname(given_member)
      member_sound <- !anyNA(member)
    }
    held <- unname(given_held)
  } else {
    ids <- list(axis, names(given_member), names(given_held), names(positions))
    if (!identical(ids, last$ids)) {
      last$ids <- ids
      last$direct_axis <- NULL
      last$member_at <- match(axis, ids[[2L]])
      last$held_at <- match(axis, ids[[3L]])
      last$position_at <- match(axis, ids[[4L]])
      last$unambiguous <- anyDuplicated(ids[[2L]]) == 0L && anyDuplicated(ids[[3L]]) == 0L
      last$given_member <- NULL
      last$run <- length(last$at_of) + 1L
      last$at_of[[last$run]] <- last$position_at
    }
    if (r) {
      if (!identical(given_member, last$given_member)) {
        last$given_member <- given_member
        last$member <- unname(given_member)[last$member_at]
        last$member_sound <- !anyNA(last$member)
      }
      member <- last$member
      member_sound <- last$member_sound
      axis <- last$ids[[1L]]
    } else {
      member <- unname(given_member)[last$member_at]
      member_sound <- !anyNA(member)
    }
    held <- unname(given_held)[last$held_at]
  }
  if (c) {
    last$pulse <- last$pulse + 1L
    last$run_of[[last$pulse]] <- last$run
    sound <- last$unambiguous && member_sound
  } else {
    quantity <- as.numeric(positions)[last$position_at]
    sound <- last$unambiguous && member_sound && !anyNA(held) &&
      identical(held, !is.na(quantity) & quantity != 0)
  }
  list(axis = axis, member = member, held = held, sound = sound)
}
make_require <- function(r, a) function(flags, cells, digest, last, run_id, ts_utc) {
  if (!flags$sound) refuse(ts_utc, run_id)
  axis <- flags$axis
  member <- flags$member
  if (r) {
    if (!identical(member, last$checked_member) || !identical(axis, last$axis)) {
      last$checked_member <- member
      last$axis <- axis
      after <- seq_along(axis) > sum(member)
      last$after_at <- which(after)
      last$shaped <- anyDuplicated(axis) == 0L && all(member[!after]) &&
        identical(axis[after], sort(axis[after], method = "radix"))
      members <- axis[!after]
      if (!identical(members, last$members)) {
        last$members <- members
        last$digest <- if (a) digest_frames(members, last) else built$digest(members)
      }
    }
    proved <- last$shaped && identical(last$digest, digest) && length(axis) == cells && all(flags$held[last$after_at])
  } else {
    n <- sum(member)
    if (!identical(n, last$n) || !identical(axis, last$axis)) {
      last$n <- n
      last$axis <- axis
      last$after <- seq_along(axis) > n
      last$shaped <- anyDuplicated(axis) == 0L &&
        identical(axis[last$after], sort(axis[last$after], method = "radix"))
      members <- axis[!last$after]
      if (!identical(members, last$members)) {
        last$members <- members
        last$digest <- if (a) digest_frames(members, last) else built$digest(members)
      }
    }
    after <- last$after
    proved <- last$shaped && all(member[!after]) && identical(last$digest, digest) &&
      length(axis) == cells && all(flags$held[after])
  }
  if (!proved) refuse(ts_utc, run_id)
  invisible(TRUE)
}
# c: the held flags of every pulse against the positions matrix, one
# comparison per run of pulses with the same position indexes.
sweep_held <- function(flags, quantity, last) {
  n <- length(flags)
  run_of <- last$run_of[seq_len(n)]
  starts <- which(c(TRUE, run_of[-1L] != run_of[-n]))
  ends <- c(starts[-1L] - 1L, n)
  for (k in seq_along(starts)) {
    block <- starts[[k]]:ends[[k]]
    held <- unlist(lapply(flags[block], `[[`, "held"), use.names = FALSE)
    q <- quantity[last$at_of[[run_of[[starts[[k]]]]]], block]
    if (!identical(held, as.vector(!is.na(q) & q != 0))) refuse(NULL, "run")
  }
  invisible(TRUE)
}

# --- capture ------------------------------------------------------------
cap <- new.env()
for (id in ids) invisible(ledgr::ledgr_run_explain(bt, id))
set("ledgr_availability_view_flags", function(view, positions, last) {
  cap$i <- cap$i + 1L
  cap$view[[cap$i]] <- view
  cap$positions[[cap$i]] <- positions
  built$flags(view, positions, last)
})
set("ledgr_availability_require_view", function(flags, cells, digest, last, run_id, ts_utc) {
  cap$cells[[cap$i]] <- cells
  cap$digest[[cap$i]] <- digest
  built$require(flags, cells, digest, last, run_id, ts_utc)
})
replay <- function(flags_fn, require_fn, swept = FALSE, quantity = NULL) {
  last <- new.env(parent = emptyenv())
  view <- cap$view; positions <- cap$positions; cells <- cap$cells; digest <- cap$digest
  last$pulse <- 0L
  last$run_of <- integer(length(view))
  last$at_of <- list()
  out <- vector("list", length(view))
  for (i in seq_along(view)) {
    f <- flags_fn(view[[i]], positions[[i]], last)
    require_fn(f, cells[[i]], digest[[i]], last, "run", NULL)
    out[[i]] <- f
  }
  if (swept) sweep_held(out, quantity, last)
  out
}
variants <- list(
  "as built" = c(r = FALSE, a = FALSE, b = FALSE, c = FALSE),
  "r: reuse across identical parts (approved)" = c(r = TRUE, a = FALSE, b = FALSE, c = FALSE),
  "a: digest frames" = c(r = FALSE, a = TRUE, b = FALSE, c = FALSE),
  "b: names from the axis" = c(r = FALSE, a = FALSE, b = TRUE, c = FALSE),
  "c: held sweep" = c(r = FALSE, a = FALSE, b = FALSE, c = TRUE),
  "r + a" = c(r = TRUE, a = TRUE, b = FALSE, c = FALSE),
  "r + a + b" = c(r = TRUE, a = TRUE, b = TRUE, c = FALSE),
  "r + a + b + c" = c(r = TRUE, a = TRUE, b = TRUE, c = TRUE),
  "as built, again" = c(r = FALSE, a = FALSE, b = FALSE, c = FALSE))
counts <- list()
rows <- list()
for (which in names(ids)) {
  cap$i <- 0L; cap$view <- list(); cap$positions <- list(); cap$cells <- list(); cap$digest <- list()
  invisible(ledgr::ledgr_run_explain(bt, ids[[which]]))
  n <- cap$i
  v <- cap$view; p <- cap$positions
  same <- function(f) c(FALSE, vapply(2:n, function(i) f(i), NA))
  axis_same <- same(function(i) identical(v[[i]]$axis, v[[i - 1L]]$axis))
  member_same <- same(function(i) identical(v[[i]]$member, v[[i - 1L]]$member))
  held_same <- same(function(i) identical(v[[i]]$held, v[[i - 1L]]$held))
  positions_same <- same(function(i) identical(p[[i]], p[[i - 1L]]))
  header_same <- c(FALSE, unlist(cap$cells)[-1L] == unlist(cap$cells)[-n] & unlist(cap$digest)[-1L] == unlist(cap$digest)[-n])
  lists <- list(); prev <- NULL
  for (x in v) { m <- x$axis[x$member]; if (!identical(m, prev)) { lists[[length(lists) + 1L]] <- m; prev <- m } }
  names_are_axis <- all(vapply(v, function(x) identical(names(x$member), x$axis) && identical(names(x$held), x$axis), NA))
  counts[[which]] <- data.frame(request = which, pulses = n, headers = length(cap$digest),
    axis_median = stats::median(lengths(lapply(v, `[[`, "axis"))), positions_length = length(p[[1L]]),
    held_median = stats::median(vapply(v, function(x) sum(x$held), 0L)),
    axis_same = sum(axis_same), member_same = sum(member_same), held_same = sum(held_same), positions_same = sum(positions_same),
    whole_view_same = sum(axis_same & member_same & held_same & positions_same), header_same = sum(header_same),
    member_lists = length(lists), distinct_header_digests = length(unique(unlist(cap$digest))),
    flag_names_are_the_axis_vector = names_are_axis, stringsAsFactors = FALSE)
  quantity <- do.call(cbind, p)
  reference <- replay(built$flags, built$require)
  digest_seconds <- vapply(seq_len(reps), function(i) { t0 <- cut43_clock(); for (m in lists) built$digest(m); cut43_clock() - t0 }, 0)
  frames_seconds <- vapply(seq_len(reps), function(i) {
    last <- new.env(parent = emptyenv()); t0 <- cut43_clock(); for (m in lists) digest_frames(m, last); cut43_clock() - t0
  }, 0)
  last <- new.env(parent = emptyenv())
  stopifnot(identical(vapply(lists, built$digest, ""), vapply(lists, digest_frames, "", last = last)))
  for (name in names(variants)) {
    k <- variants[[name]]
    flags_fn <- if (!k[["r"]] && !k[["b"]] && !k[["c"]]) built$flags else make_flags(k[["r"]], k[["b"]], k[["c"]])
    require_fn <- if (!k[["r"]] && !k[["a"]]) built$require else make_require(k[["r"]], k[["a"]])
    got <- replay(flags_fn, require_fn, k[["c"]], quantity)
    # With c the held part of `sound` is proved by the sweep, not per pulse.
    equal <- identical(lapply(got, `[`, c("axis", "member", "held")), lapply(reference, `[`, c("axis", "member", "held"))) &&
      all(vapply(got, `[[`, NA, "sound"))
    s <- vapply(seq_len(reps), function(i) {
      gc(FALSE)
      t0 <- cut43_clock()
      replay(flags_fn, require_fn, k[["c"]], quantity)
      cut43_clock() - t0
    }, 0)
    rows[[length(rows) + 1L]] <- data.frame(request = which, variant = name, median_s = stats::median(s), min_s = min(s), max_s = max(s),
      reps = reps, flags_equal_built = equal, stringsAsFactors = FALSE)
  }
  rows[[length(rows) + 1L]] <- data.frame(request = which, variant = "the member digests alone, as built", median_s = stats::median(digest_seconds),
    min_s = min(digest_seconds), max_s = max(digest_seconds), reps = reps, flags_equal_built = NA, stringsAsFactors = FALSE)
  rows[[length(rows) + 1L]] <- data.frame(request = which, variant = "the member digests alone, frames reused", median_s = stats::median(frames_seconds),
    min_s = min(frames_seconds), max_s = max(frames_seconds), reps = reps, flags_equal_built = NA, stringsAsFactors = FALSE)
}
set("ledgr_availability_require_view", built$require)
set("ledgr_availability_view_flags", built$flags)
close(bt)
ledgr::ledgr_snapshot_close(snapshot)
counts <- do.call(rbind, counts)
rows <- do.call(rbind, rows)
options(width = 200)
print(counts, row.names = FALSE)
print(rows, row.names = FALSE, digits = 3)
utils::write.csv(counts, file.path(out_dir, "sizing_counts.csv"), row.names = FALSE)
utils::write.csv(rows, file.path(out_dir, "sizing_replay.csv"), row.names = FALSE)
