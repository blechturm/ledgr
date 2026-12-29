# Pure data construction copied for the four fixture workloads.
# Source: git show b4d4a680^:tests/testthat/helper-availability-v0-2-0-1-witnesses.R

availability_v201_at <- function(day, time = "00:00:00") {
  date <- as.Date("2021-01-04") + as.integer(day) - 1L
  as.POSIXct(paste(date, time), tz = "UTC")
}

availability_v201_na_time <- function(n = 1L) {
  as.POSIXct(rep(NA_real_, n), origin = "1970-01-01", tz = "UTC")
}

availability_v201_fold_fixture <- function() {
  ids <- c("AAA", "BBB", "CCC", "DDD", "EEE", "FFF")
  dates <- as.Date("2021-01-04") + 0:11
  sessions <- ledgr_facts_sessions(
    data.frame(
      session_date = dates,
      status = "open",
      session_open = "14:30:00",
      session_close = "21:00:00",
      knowledge_time = availability_v201_at(rep(0L, length(dates))),
      stringsAsFactors = FALSE
    ),
    venue_id = "SYNTH"
  )
  membership <- data.frame(
    effective_from = availability_v201_at(c(1L, 5L, 7L)),
    knowledge_time = availability_v201_at(c(0L, 4L, 6L)),
    set_id = c("L1", "L2", "P1"),
    members = I(list(
      c("AAA", "BBB", "CCC", "DDD"),
      c("AAA", "CCC", "DDD", "EEE"),
      "FFF"
    )),
    source = "witness",
    stringsAsFactors = FALSE
  )
  status <- data.frame(
    instrument_id = c(ids, "AAA", "CCC", "CCC"),
    effective_from = c(
      availability_v201_at(rep(1L, length(ids))),
      availability_v201_at(c(3L, 6L, 6L))
    ),
    effective_to = c(
      availability_v201_na_time(length(ids)),
      availability_v201_at(5L),
      availability_v201_na_time(2L)
    ),
    knowledge_time = c(
      availability_v201_at(rep(0L, length(ids))),
      availability_v201_at(c(2L, 5L, 8L))
    ),
    status = c(rep("active", length(ids)), "halted", "halted", "active"),
    source = c(rep("base", length(ids)), "venue", "venue", "venue"),
    precedence = c(rep(0L, length(ids)), 5L, 5L, 5L),
    fact_id = c(
      paste0("base_", ids),
      "aaa_halt",
      "ccc_halt",
      "ccc_lift"
    ),
    supersedes_fact_id = c(
      rep(NA_character_, length(ids) + 2L),
      "ccc_halt"
    ),
    stringsAsFactors = FALSE
  )
  lifetime <- rbind(
    data.frame(
      instrument_id = setdiff(ids, "EEE"),
      effective_from = availability_v201_at(1L),
      effective_to = availability_v201_na_time(length(ids) - 1L),
      knowledge_time = availability_v201_at(0L),
      assertion = "known_active",
      terminal_event = NA_character_,
      source = "witness",
      stringsAsFactors = FALSE
    ),
    data.frame(
      instrument_id = c("EEE", "EEE"),
      effective_from = availability_v201_at(c(1L, 10L)),
      effective_to = c(
        availability_v201_at(10L),
        availability_v201_na_time()
      ),
      knowledge_time = availability_v201_at(c(0L, 10L)),
      assertion = c("known_active", "known_inactive"),
      terminal_event = c(NA_character_, "delisted"),
      source = "witness",
      stringsAsFactors = FALSE
    )
  )
  facts <- ledgr_facts(
    sessions,
    ledgr_facts_membership_snapshots(
      membership,
      "U",
      complete = c(TRUE, TRUE, FALSE)
    ),
    ledgr_facts_trading_status(status),
    ledgr_facts_lifetime(lifetime)
  )
  bars <- do.call(rbind, lapply(seq_along(dates), function(k) {
    close <- 100 + seq_along(ids) + k / 10
    data.frame(
      ts_utc = as.POSIXct(paste(dates[[k]], "21:00:00"), tz = "UTC"),
      instrument_id = ids,
      open = close,
      high = close + 1,
      low = close - 1,
      close = close,
      volume = 1e5,
      stringsAsFactors = FALSE
    )
  }))
  missing <- bars$instrument_id == "BBB" &
    bars$ts_utc == availability_v201_at(4L, "21:00:00")
  bars <- bars[!missing, , drop = FALSE]
  list(
    ids = ids,
    dates = dates,
    bars = bars,
    instruments = data.frame(instrument_id = ids),
    facts = facts
  )
}

# Source: git show b8dcb68e:dev/feature_parity/corpus.R
# The builders stop before snapshot/experiment construction; those public calls
# are in pin_port_all_adapters.R. The input construction is copied verbatim.

pin_inputs_fx_bar_native <- function(db_path, strategy, features, opening_date = NULL, prices = "full") {
  days <- as.Date("2021-02-01") + 0:29
  k <- seq_along(days)
  bars <- do.call(rbind, lapply(1:3, function(j) {
    close <- 20 * j + k + 2 * sin(k * j)
    data.frame(instrument_id = c("AAA", "BBB", "CCC")[[j]],
               ts_utc = as.POSIXct(paste(days, "21:00:00"), tz = "UTC"),
               open = close - 0.3, high = close + 1 + cos(k)^2, low = close - 1 - sin(k)^2,
               close = close, volume = 1000 * j + 10 * k, stringsAsFactors = FALSE)
  }))
  list(bars = bars, facts = NULL, days = days)
}

pin_inputs_fx_declared <- function(db_path, strategy, features, opening_date = NULL, prices = "full") {
  calendar <- seq(as.Date("2021-01-04"), by = "day", length.out = 34)
  days <- calendar[!weekdays(calendar) %in% c("Saturday", "Sunday")][1:24]
  utc <- function(d) as.POSIXct(paste(d, "21:00:00"), tz = "UTC")
  k <- seq_along(days)
  gaps <- c(5L, 6L, 11L)
  bars <- rbind(
    data.frame(instrument_id = "AAA", ts_utc = utc(days), close = 10 + k + sin(k)),
    data.frame(instrument_id = "BBB", ts_utc = utc(days[-gaps]), close = 20 + k[-gaps] + cos(k[-gaps])),
    data.frame(instrument_id = "CCC", ts_utc = utc(days[1:13]), close = 30 + k[1:13]))
  bars$open <- bars$close - 0.25
  bars$high <- bars$close + 0.75
  bars$low <- bars$close - 0.5
  bars$volume <- 100 + seq_len(nrow(bars))
  span <- seq(min(days), max(days), by = "day")
  open <- span %in% days
  sessions <- data.frame(session_date = span, status = ifelse(open, "open", "closed"),
                         session_open = ifelse(open, "14:30:00", NA), session_close = ifelse(open, "21:00:00", NA))
  membership <- data.frame(effective_from = utc(days[[1]] - 1), knowledge_time = utc(days[[1]] - 1), source = "t")
  membership$members <- I(list(c("AAA", "BBB", "CCC")))
  facts <- ledgr::ledgr_facts(
    ledgr::ledgr_facts_sessions(sessions, venue_id = "V", knowledge = "assume_effective"),
    ledgr::ledgr_facts_membership_snapshots(membership, universe_id = "u", complete = TRUE,
                                             knowledge = "assume_effective"),
    ledgr::ledgr_facts_lifetime(data.frame(
      instrument_id = "CCC", effective_from = utc(days[[14]]) - 6.5 * 3600,
      knowledge_time = utc(days[[16]]) - 6.5 * 3600, assertion = "known_inactive",
      terminal_event = NA_character_)))
  list(bars = bars, facts = facts, days = days)
}
