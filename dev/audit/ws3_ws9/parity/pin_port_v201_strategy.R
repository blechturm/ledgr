# Source: git show b4d4a680^:tests/testthat/helper-availability-v0-2-0-1-witnesses.R
availability_v201_fold_strategy <- function(ctx, params) {
  if (identical(ctx$ts_utc, getOption("ledgr.v201.interrupt_at", ""))) {
    rlang::interrupt()
  }
  if (identical(ctx$ts_utc, getOption("ledgr.v201.fail_at", ""))) {
    stop("injected v0.2.0.1 witness failure")
  }
  target <- ctx$hold()
  member <- ctx$member
  positions <- ctx$position
  pulse <- as.integer(substr(ctx$ts_utc, 9L, 10L))
  target[ctx$buyable] <- 5 + pulse
  reduce <- !member & positions != 0
  target[reduce] <- floor(positions[reduce] / 2)

  increase_at <- getOption("ledgr.v201.increase_nonmember_at", "")
  if (
    nzchar(increase_at) &&
      ctx$ts_utc >= increase_at &&
      any(!member & positions != 0)
  ) {
    index <- which(!member & positions != 0)[[1L]]
    target[[index]] <- positions[[index]] + 1
  }
  exit_from <- getOption("ledgr.v201.exit_eee_from", "")
  if (
    nzchar(exit_from) &&
      ctx$ts_utc >= exit_from &&
      "EEE" %in% names(target)
  ) {
    target[["EEE"]] <- 0
  }
  target
}
