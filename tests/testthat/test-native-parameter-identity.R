# contracts.md#contract-native-parameter-identity
# Independent references: literal XDR v2 fields, raw SHA-256, exact R values.
# PARAM-1 (LDG-3393): different strategy inputs used to share one identity.

test_that("only argument roots sort, and supported metadata is rebuilt in fixed order", {
  construct <- ledgr:::ledgr_parameter_value
  stamp <- structure(c(1L, NA_integer_), names = c("b", ""), tzone = "UTC",
                     class = c("POSIXct", "POSIXt"))
  f <- structure(c(2L, NA_integer_), class = "factor", levels = c("unused", NA_character_))
  inside <- list(z = NULL, a = list(), a = c(a = 2L, a = 1L), NA, 0)
  x <- list(z = inside, d = structure(-0, class = "Date"), a = stamp, f = f)
  for (role in c("strategy", "feature", "indicator")) {
    y <- construct(x, role)
    expect_identical(names(y), c("a", "d", "f", "z"))
    expect_identical(y$z, inside)
    expect_identical(attributes(y$a), list(class = c("POSIXct", "POSIXt"),
                                          tzone = "UTC", names = c("b", "")))
    expect_identical(typeof(y$a), "integer")
    expect_identical(1 / unclass(y$d), -Inf)
    expect_identical(attributes(y$f), list(levels = c("unused", NA_character_), class = "factor"))
    expect_identical(is.na(y$f), c(FALSE, TRUE))
    expect_identical(construct(y, role), y)
    expect_identical(construct(structure(list(), names = character()), role), list())
  }
  expect_identical(construct(), list())
  expect_identical(construct(inside, "capture", "settings"), inside)
  expect_identical(construct(NULL, "capture", "limit"), NULL)
  expect_identical(construct(stamp, "capture", "when"), stamp, ignore_attr = FALSE)
})

test_that("UTF-8 byte order is stable and captures cannot silently change text bytes", {
  construct <- ledgr:::ledgr_parameter_value
  marked <- intToUtf8(233L)
  accent <- intToUtf8(c(101L, 769L))
  other <- intToUtf8(26085L)
  plain <- rawToChar(charToRaw(marked))
  latin <- rawToChar(as.raw(233))
  Encoding(latin) <- "latin1"
  keys <- c(other, marked, "z", accent, "e", "ea", "a")
  y <- construct(stats::setNames(as.list(1:7), keys))
  expect_identical(names(y), c("a", "e", "ea", accent, "z", marked, other))
  expect_identical(unlist(y, use.names = FALSE), c(7L, 5L, 6L, 4L, 3L, 2L, 1L))
  text <- function(s) stats::setNames(list(structure(1L, levels = s, class = "factor"),
                                            stats::setNames(c(s, NA_character_), c(s, ""))), c(s, "x"))
  expect_identical(serialize(construct(text(latin)), NULL, version = 2L),
                   serialize(construct(text(marked)), NULL, version = 2L))
  if (l10n_info()[["UTF-8"]]) {
    expect_identical(Encoding(construct(text(plain))$x), c("UTF-8", "unknown"))
    expect_identical(construct(plain, "capture", "label"), marked)
  } else {
    expect_error(construct(text(plain)), class = "ledgr_invalid_parameter_value")
  }
  broken <- rawToChar(as.raw(255))
  bytes <- rawToChar(charToRaw(marked))
  Encoding(broken) <- "UTF-8"
  Encoding(bytes) <- "bytes"
  for (s in list(broken, bytes)) {
    expect_error(construct(list(x = s)), class = "ledgr_invalid_parameter_value")
  }
  expect_error(construct(stats::setNames(list(1, 2), c(latin, marked))),
               class = "ledgr_invalid_parameter_value")
  for (x in list(latin, text(latin), matrix(1), data.frame(x = 1), new.env())) {
    err <- expect_error(construct(x, "capture", "threshold"), class = "ledgr_invalid_parameter_capture")
    expect_true(inherits(err, "ledgr_config_non_deterministic"))
    expect_match(conditionMessage(err), "threshold.*params.*causal input")
  }
})

test_that("declared Latin-1 preserves R text and refuses ambiguous byte translations", {
  construct <- ledgr:::ledgr_parameter_value
  euro <- rawToChar(as.raw(128))
  Encoding(euro) <- "latin1"
  expect_identical(charToRaw(construct(list(x = euro))$x), as.raw(c(226, 130, 172)))
  expect_error(construct(stats::setNames(list(1, 2), c(euro, intToUtf8(8364L)))),
               class = "ledgr_invalid_parameter_value")
  for (byte in c(129, 141, 143, 144, 157)) {
    x <- rawToChar(as.raw(c(97, byte, 98)))
    Encoding(x) <- "latin1"
    expect_error(construct(list(x = x)), class = "ledgr_invalid_parameter_value")
  }
})

test_that("argument order is independent of the current collation", {
  original <- Sys.getlocale("LC_COLLATE")
  on.exit(suppressWarnings(Sys.setlocale("LC_COLLATE", original)), add = TRUE)
  orders <- character()
  for (locale in c("C", "en_US.UTF-8", "English_United States.utf8")) {
    active <- suppressWarnings(Sys.setlocale("LC_COLLATE", locale))
    if (is.na(active) || !nzchar(active)) next
    orders <- c(orders, paste(sort(c("a", "B")), collapse = ","))
    expect_identical(ledgr:::ledgr_parameter_value(list(a = 1, B = 2)), list(B = 2, a = 1))
  }
  expect_gte(length(unique(orders)), 2L)
})

test_that("refusals identify ambiguous paths without printing the input", {
  construct <- ledgr:::ledgr_parameter_value
  for (x in list(NULL, list(1), list(x = 1, x = 2), data.frame(x = 1),
                 structure(list(1), names = " \t"), structure(list(1), names = NA_character_))) {
    expect_error(construct(x, "indicator"), class = "ledgr_invalid_parameter_value")
  }
  err <- expect_error(construct(list(group = list(x = 1, x = list(Inf))), "feature"),
                      class = "ledgr_invalid_parameter_value")
  expect_identical(err$path, 'feature_params[["group"]][[2]][[1]]')
  expect_true(inherits(err, "ledgr_invalid_feature_params"))
  expect_false(grepl("Inf", conditionMessage(err)))
  conn <- rawConnection(raw())
  on.exit(close(conn), add = TRUE)
  for (bad in list(Inf, -Inf, NaN, 1i, raw(1), quote(a), quote(f()), identity, new.env(),
                   conn, methods::new("externalptr"), methods::new("envRefClass"),
                   ordered("a"), array(1, c(1, 1, 1)), matrix(1), data.frame(x = 1),
                   structure(1, dim = 1L), structure(1, class = "other"), structure(1, unit = "m"),
                   structure(1L, names = NA_character_), structure(2L, levels = "x", class = "factor"),
                   structure(1L, levels = c("x", "x"), class = "factor"),
                   structure(0.5, class = "Date"), as.POSIXlt("2025-01-01", tz = "UTC"),
                   structure(0, class = c("POSIXct", "POSIXt")),
                   structure(0, class = c("POSIXct", "POSIXt"), tzone = "GMT"),
                   structure(0.5, class = c("POSIXct", "POSIXt"), tzone = "UTC"))) {
    err <- expect_error(construct(list(key = bad)), class = "ledgr_invalid_parameter_value")
    expect_identical(err$path, 'params[["key"]]')
    expect_true(inherits(err, "ledgr_invalid_strategy_params"))
  }
})

test_that("list depth, total nodes and atomic element counts have inclusive limits", {
  construct <- ledgr:::ledgr_parameter_value
  x <- 1
  for (i in seq_len(16L)) x <- list(x)
  expect_identical(construct(list(k = x))$k, x)
  expect_error(construct(list(k = list(x))), class = "ledgr_invalid_parameter_value")
  expect_length(construct(list(k = vector("list", 65534L)))$k, 65534L)
  expect_error(construct(list(k = vector("list", 65534L), tail = NULL)),
               class = "ledgr_invalid_parameter_value")
  expect_length(construct(list(k = seq_len(16777216L)))$k, 16777216L)
  expect_error(construct(list(first = 1, k = seq_len(16777216L))),
               class = "ledgr_invalid_parameter_value")
})

test_that("fingerprints agree with independent exact comparison in both directions", {
  grown <- integer()
  for (i in 1:100) grown[i] <- i
  cases <- list(NULL, list(), integer(), structure(integer(), names = character()),
                structure(list(), names = character()), NA, NA_integer_, NA_real_,
                NA_real_ + 0, NA_character_, 0, -0, 0L, list(0), c(0, 1), c(1, 0),
                c(a = 1, a = 0), c(a = 0, a = 1), c(0, a = 1), list(a = 1, a = 0),
                structure(0L, class = "Date"), structure(0, class = "Date"),
                structure(0, class = c("POSIXct", "POSIXt"), tzone = "UTC"),
                structure(0L, class = c("POSIXct", "POSIXt"), tzone = "UTC"),
                structure(0L, tzone = "UTC", class = c("POSIXct", "POSIXt")),
                structure(NA_integer_, levels = NA_character_, class = "factor"),
                structure(1L, levels = NA_character_, class = "factor"),
                factor("a"), factor("a", levels = c("a", "b")), 1:100, grown)
  inputs <- c(list(list()), lapply(cases, function(x) list(k = x)))
  values <- lapply(inputs, ledgr:::ledgr_parameter_value)
  hashes <- lapply(values, ledgr:::ledgr_parameter_fingerprint, role = "strategy")
  for (i in seq_along(inputs)) {
    same <- vapply(inputs, identical, logical(1), y = inputs[[i]], num.eq = FALSE, single.NA = TRUE)
    expect_identical(vapply(hashes, identical, logical(1), y = hashes[[i]]), same)
    expect_identical(vapply(values, identical, logical(1), y = values[[i]], num.eq = FALSE,
                            single.NA = FALSE, attrib.as.set = FALSE), same)
  }
  roles <- c("strategy", "feature", "indicator", "capture")
  expect_identical(anyDuplicated(lapply(roles, function(role) {
    ledgr:::ledgr_parameter_fingerprint(list(), role)
  })), 0L)
})

test_that("XDR bodies match independently assembled type tags, lengths and attributes", {
  # XDR words are big endian. 0x402 is a tagged pairlist cell, 1 a symbol,
  # 0xfe the NIL terminator, 0x200 attributes and 0x100 the object bit.
  bytes <- function(...) {
    hex <- gsub(" ", "", paste0(...))
    i <- seq.int(1L, nchar(hex), 2L)
    as.raw(strtoi(substring(hex, i, i + 1L), base = 16L))
  }
  body <- function(x) serialize(x, NULL, version = 2L)[-(1:14)]
  tags <- "00000402 00000001 00040009"
  class_tag <- paste0(tags, "00000005 636c617373 00000010")
  expect_identical(body(NULL), bytes("000000fe"))
  expect_identical(body(list()), bytes("00000013 00000000"))
  expect_identical(body(NA), bytes("0000000a 00000001 80000000"))
  expect_identical(body(NA_integer_), bytes("0000000d 00000001 80000000"))
  expect_identical(body(c(-0, NA_real_)), bytes("0000000e 00000002 8000000000000000 7ff00000000007a2"))
  expect_identical(body(c(intToUtf8(233L), NA_character_)),
                   bytes("00000010 00000002 00008009 00000002 c3a9 00000009 ffffffff"))
  expect_identical(body(structure(1L, class = "Date")),
                   bytes("0000030d 00000001 00000001", class_tag,
                         "00000001 00040009 00000004 44617465 000000fe"))
  expect_identical(body(structure(1, class = c("POSIXct", "POSIXt"), tzone = "UTC")),
                   bytes("0000030e 00000001 3ff0000000000000", class_tag,
                         "00000002 00040009 00000007 504f5349586374 00040009 00000006 504f53495874",
                         tags, "00000005 747a6f6e65 00000010 00000001 00040009 00000003 555443 000000fe"))
  expect_identical(body(structure(c(NA_integer_, 2L), levels = c("u", NA_character_), class = "factor")),
                   bytes("0000030d 00000002 80000000 00000002", tags, "00000006 6c6576656c73",
                         "00000010 00000002 00040009 00000001 75 00000009 ffffffff",
                         class_tag, "00000001 00040009 00000006 666163746f72 000000fe"))
  # Four fields, including a named list with a single integer field.
  param <- bytes("00000013 00000004 00000010 00000001 00040009 0000000f",
                 "6c656467722e706172616d65746572 0000000d 00000001 00000001",
                 "00000010 00000001 00040009 00000008 7374726174656779",
                 "00000213 00000001 0000000d 00000001 00000001", tags,
                 "00000005 6e616d6573 00000010 00000001 00040009 00000001 61 000000fe")
  expect_identical(body(ledgr:::ledgr_parameter_envelope(list(a = 1L), "strategy")), param)
  hash <- digest::digest(param, algo = "sha256", serialize = FALSE, raw = TRUE)
  expect_identical(hash, bytes("2142142f1a37b877423736fd78b4c1f8cb24713e191346c144f4e694b1ec7a20"))
  expect_identical(ledgr:::ledgr_parameter_fingerprint(list(a = 1L), "strategy"), hash)

  prefix <- bytes("00000013 00000008 00000010 00000001 00040009 00000014",
                  "6c656467722e63616e6469646174655f73656564 0000000d 00000001 00000001",
                  "00000010 00000001 00040009")
  a <- as.raw(0:31)
  b <- as.raw(32:63)
  pair <- c(bytes("00000018 00000020"), a, bytes("00000018 00000020"), b)
  sweep <- c(prefix, bytes("00000005 7377656570 0000000d 00000001 0000002a 000000fe 000000fe"), pair)
  train <- c(prefix, bytes("0000000c 77616c6b5f666f7277617264 0000000d 00000001 0000002a",
                           "0000000d 00000001 00000003 00000010 00000001 00040009 00000005 747261696e"), pair)
  expect_identical(body(ledgr:::ledgr_candidate_envelope(42L, a, b)), sweep)
  expect_identical(body(ledgr:::ledgr_candidate_envelope(42L, a, b, 3L, "train")), train)
  for (x in list(sweep, train)) {
    expected <- digest::digest(x, algo = "sha256", serialize = FALSE, raw = TRUE)
    envelope <- if (identical(x, sweep)) ledgr:::ledgr_candidate_envelope(42L, a, b) else
      ledgr:::ledgr_candidate_envelope(42L, a, b, 3L, "train")
    expect_identical(ledgr:::ledgr_identity_hash(envelope), expected)
  }
})

test_that("candidate coordinates and the unsigned seed reduction are separate", {
  seed <- ledgr:::ledgr_candidate_seed
  envelope <- ledgr:::ledgr_candidate_envelope
  a <- as.raw(0:31)
  b <- as.raw(32:63)
  expect_identical(seed(NULL, a, b), NA_integer_)
  expect_identical(seed(42L, a, b), 143987753L)
  expect_identical(seed(42L, a, b, 3L, "train"), 451317150L)
  expect_identical(seed(42L, a, b, 3L, "test"), 1589150391L)
  expect_identical(anyDuplicated(list(
    envelope(42L, a, b), envelope(42L, a, b, 3L, "train"),
    envelope(43L, a, b, 3L, "train"), envelope(42L, b, b, 3L, "train"),
    envelope(42L, a, a, 3L, "train"), envelope(42L, a, b, 4L, "train"),
    envelope(42L, a, b, 3L, "test")
  )), 0L)
  for (x in list(c(0, 0, 0, 0), c(127, 255, 255, 255), c(255, 255, 255, 254))) {
    expect_identical(ledgr:::ledgr_seed_from_hash(as.raw(x)), 1L)
  }
  expect_identical(ledgr:::ledgr_seed_from_hash(as.raw(c(255, 255, 255, 255))), 2L)
})

test_that("a missing digest interface or changed bytes refuse before identity use", {
  expect_true(ledgr:::ledgr_identity_check_writer())
  local({
    testthat::local_mocked_bindings(digest = function(object, ...) stop("missing interface"),
                                    .package = "digest")
    expect_error(ledgr:::ledgr_identity_check_writer(), class = "ledgr_identity_encoding_unsupported")
  })
  local({
    testthat::local_mocked_bindings(.ledgr_identity_check = new.env(parent = emptyenv()),
                                    .package = "ledgr")
    testthat::local_mocked_bindings(
      digest = function(object, algo, serialize, serializeVersion, skip, raw) base::raw(32),
      .package = "digest"
    )
    expect_error(ledgr:::ledgr_parameter_fingerprint(list(), "feature"),
                 class = "ledgr_identity_encoding_unsupported")
    expect_error(ledgr:::ledgr_candidate_seed(2L, raw(32L), raw(32L)),
                 class = "ledgr_identity_encoding_unsupported")
  })
})
