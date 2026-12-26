# Compare the two independent posting.R runs, including the Section 15 exception.
args <- commandArgs(TRUE)
stopifnot(length(args) == 2L)
terms <- c("parent_instrument_id", "subtype", "effective_time", "knowledge_time",
           "gross_cash_per_parent_unit")
normalize <- function(x) {
  key <- do.call(paste, c(x$rows[terms], sep = "|"))
  stopifnot(!anyDuplicated(key), !anyDuplicated(x$rows$fact_id))
  e <- x$ledger
  refs <- e$source_fact_id
  mapped <- key[match(refs, x$rows$fact_id)]
  stopifnot(identical(is.na(mapped), is.na(refs)), setequal(na.omit(mapped), key),
            all(e$event_seq == seq_len(nrow(e))),
            !anyDuplicated(e$event_id))
  e$source_fact_id <- mapped
  e$event_id <- e$run_id <- NULL
  x$diagnostics$run_id <- NULL
  keep <- !grepl("^(provenance$|t_)", names(x$sweep))
  list(ledger = e, diagnostics = x$diagnostics, direct = x$equity, replay = x$replay, sweep = x$sweep[keep])
}
pull <- function(i, file) normalize(readRDS(file.path(args[i], file)))
files <- list.files(args[1], "\\.rds$")
stopifnot(length(files) == 9L, identical(files, list.files(args[2], "\\.rds$")))
for (file in files) {
  b <- pull(1, file)
  d <- pull(2, file)
  if (startsWith(file, "reverse")) {
    reference <- sub("reverse", "forward", file)
    # Metadata alone cannot change any successor result. The first changed
    # posting on the old version explains both sales on the next pulse.
    stopifnot(identical(d, pull(2, reference)), identical(d, pull(1, reference)))
    old <- b$ledger
    new <- d$ledger
    fields <- setdiff(names(old), "event_seq")
    stopifnot(identical(old[1:2, ], new[1:2, ]), nrow(new) == 4L, nrow(old) == 6L,
              all(vapply(fields, function(k) identical(old[[k]][4:3], new[[k]][3:4]), logical(1))),
              identical(old$cash_delta[3:6], c(.12, .01, 10, 10)),
              all(old$ts_utc[5:6] > old$ts_utc[4]),
              identical(old$instrument_id[5:6], c("AAA", "BBB")),
              (1 + .12) + .01 > 1.13, (1 + .01) + .12 <= 1.13,
              identical(b$direct$cash, b$replay$cash), identical(d$direct$cash, d$replay$cash))
  } else stopifnot(identical(b, d))
  message(file, " exact or explained")
}
