# Executable article code and public rendering
# contracts.md#contract-documentation-example-style
#
# Reference: literal style rules, chunk options and local image targets.
#
# Not tested here: help discovery (test-documentation-discovery.R); terminal release disclosure
# (test-release-claim-boundary.R).

ledgr_doc_idiom_violations <- function(root) {
  sources <- c(
    file.path(root, "README.Rmd"),
    list.files(file.path(root, "vignettes"), pattern = "[.]qmd$", full.names = TRUE, recursive = TRUE)
  )
  disclosure <- "ctx$vec$feature(\"alias\")"
  squish <- function(x) gsub("\\s+", " ", x)
  out <- character()
  for (path in sources) {
    lines <- readLines(path, warn = FALSE, encoding = "UTF-8")
    name <- basename(path)
    old_header <- grep("^```\\{r[ ,]", lines)
    out <- c(out, sprintf("%s:%d old chunk header", name, old_header))

    opens <- grep("^```\\{r", lines)
    closes <- grep("^```\\s*$", lines)
    in_chunk <- logical(length(lines))
    for (open in opens) {
      close <- closes[closes > open][1L]
      if (!is.na(close) && close > open + 1L) in_chunk[(open + 1L):(close - 1L)] <- TRUE
    }
    code <- ifelse(in_chunk, lines, "")
    id_source <- grep(
      "(run_id|snapshot_id)\\b.*(Sys\\.getpid|Sys\\.time|Sys\\.Date|sample\\(|runif\\(|rnorm\\()",
      code
    )
    out <- c(out, sprintf("%s:%d run or snapshot ID from process, clock or random draw", name, id_source))

    loops <- grep("for \\(\\w+ in ctx\\$universe\\)", code)
    reads_aliases <- FALSE
    for (start in loops) {
      depth <- 0L
      end <- start
      for (i in start:length(code)) {
        depth <- depth + lengths(regmatches(code[[i]], gregexpr("\\{", code[[i]]))) -
          lengths(regmatches(code[[i]], gregexpr("\\}", code[[i]])))
        end <- i
        if (i > start && depth <= 0L) break
      }
      body <- code[start:end]
      if (any(grepl("ctx\\$feature\\(", body))) {
        out <- c(out, sprintf("%s:%d ctx$feature() inside a loop over ctx$universe", name, start))
      }
      if (any(grepl("ctx\\$features\\(", body))) reads_aliases <- TRUE
    }
    if (reads_aliases && !grepl(disclosure, squish(paste(lines, collapse = " ")), fixed = TRUE)) {
      out <- c(out, sprintf("%s: ctx$features(id) loop without the active-alias disclosure sentence", name))
    }
  }

  # House rule 1: no strategy helper, in prose or code, before Strategy Basics.
  before_basics <- file.path(root, c(
    "README.Rmd",
    "vignettes/articles/who-ledgr-is-for.qmd",
    "vignettes/quickstart.qmd",
    "vignettes/data-input-and-snapshots.qmd"
  ))
  helper_pattern <- paste0(
    "\\bledgr_(signal_strategy|signal|signal_return|signal_feature|selection|select_top_n|",
    "weight_equal|weights|target|target_rebalance|target_quantity)\\b"
  )
  for (path in before_basics[file.exists(before_basics)]) {
    lines <- readLines(path, warn = FALSE, encoding = "UTF-8")
    hit <- grep(helper_pattern, lines, perl = TRUE)
    out <- c(out, sprintf("%s:%d strategy helper before Strategy Basics", basename(path), hit))
  }
  out
}

ledgr_doc_stray_output <- function(root) {
  rendered <- c(
    file.path(root, "README.md"),
    list.files(file.path(root, "vignettes"), pattern = "[.]md$", full.names = TRUE, recursive = TRUE)
  )
  patterns <- c(
    "Attaching package",
    "The following object is masked",
    "The following objects are masked",
    "Loading required package",
    "Registered S3 method",
    "was built under R version"
  )
  out <- character()
  for (path in rendered) {
    lines <- readLines(path, warn = FALSE, encoding = "UTF-8")
    for (pattern in patterns) {
      hit <- grep(pattern, lines, fixed = TRUE)
      out <- c(out, sprintf("%s:%d %s", basename(path), hit, pattern))
    }
  }
  out
}

ledgr_doc_maintainer_term_patterns <- c(
  "fold core" = "(?i)\\bfold core\\b",
  "oracle" = "(?i)\\boracles?\\b",
  "touchpoint" = "(?i)\\btouchpoints?\\b",
  "accelerator" = "(?i)\\baccelerators?\\b",
  "legacy" = "(?i)\\blegacy\\b",
  "pre-provenance" = "(?i)\\bpre-provenance\\b",
  "parity contract" = "(?i)\\bparity contracts?\\b",
  "composable bundle" = "(?i)\\bcomposable bundles?\\b",
  "B2" = "\\bB2\\b",
  "ticket or test ID" = "\\b(LDG|LTB|LCL)-[0-9]"
)

ledgr_doc_maintainer_terms <- function(root) {
  documents <- c(
    file.path(root, c("README.Rmd", "README.md")),
    list.files(file.path(root, "vignettes"), pattern = "[.](qmd|md)$", full.names = TRUE, recursive = TRUE)
  )
  terms <- ledgr_doc_maintainer_term_patterns
  out <- character()
  for (path in documents) {
    lines <- readLines(path, warn = FALSE, encoding = "UTF-8")
    if (grepl("^sweeps[.]", basename(path))) {
      start <- grep("^## Compiled Accounting And Workers\\s*$", lines)
      if (length(start) == 1L) {
        later <- grep("^## ", lines)
        end <- later[later > start][1L]
        if (is.na(end)) end <- length(lines) + 1L
        lines[start:(end - 1L)] <- ""
      }
    }
    for (term in names(terms)) {
      hit <- grep(terms[[term]], lines, perl = TRUE)
      out <- c(out, sprintf("%s:%d %s", basename(path), hit, term))
    }
  }
  out
}

# Source and rendered article lints run in review because execution cannot detect disabled chunks.
# ledgr-test-profile: review
testthat::test_that("Checked article sources execute every chunk and published text follows the documentation style", {
  ledgr_test_claim("LCL-0126", block = "LTB-0126",
    rule = "contract-documentation-example-style", kind = "reference")
  root <- testthat::test_path("..", "..")
  testthat::skip_if_not(file.exists(file.path(root, "README.Rmd")), "article sources not available during installed-package tests")
  testthat::expect_identical(ledgr_doc_stray_output(root), character(), info = "contract-documentation-example-style: quiet rendered output")
  testthat::expect_identical(ledgr_doc_idiom_violations(root), character(), info = "contract-documentation-example-style: authored code idioms")
  testthat::expect_identical(ledgr_doc_maintainer_terms(root), character(), info = "contract-documentation-example-style: public terminology")
  sources <- c(file.path(root, "README.Rmd"), list.files(file.path(root, "vignettes"),
    pattern = "[.](Rmd|qmd)$", full.names = TRUE, recursive = TRUE))
  rendered <- c(file.path(root, "README.md"), list.files(file.path(root, "vignettes"),
    pattern = "[.]md$", full.names = TRUE, recursive = TRUE))
  articles <- file.path(root, "vignettes", c(
    "causal-history.qmd", "survivorship-bias.qmd",
    "corporate-action-cash.qmd", "corporate-action-adapter-authoring.qmd"
  ))
  for (path in articles) {
    lines <- readLines(path, warn = FALSE, encoding = "UTF-8")
    testthat::expect_false(any(grepl("eval:\\s*false|error:\\s*true|eval\\s*=\\s*FALSE|error\\s*=\\s*TRUE", lines)),
      info = paste("contract-documentation-example-style: every chunk executes", path))
  }
  for (path in c(sources, rendered)) {
    text <- paste(readLines(path, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
    for (pattern in c("C:\\Users", "custom-indicators.md", "no DISPLAY variable", "Total Trades")) {
      testthat::expect_no_match(text, pattern, fixed = TRUE, info = path)
    }
  }
  capture_targets <- function(pattern, text) {
    matches <- regmatches(text, gregexpr(pattern, text, perl = TRUE))[[1L]]
    sub(pattern, "\\1", matches, perl = TRUE)
  }
  for (path in rendered) {
    text <- paste(readLines(path, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
    targets <- c(capture_targets("!\\[[^]]*\\]\\(<?([^[:space:])>]+)>?[^)]*\\)", text),
      capture_targets("<img\\b[^>]*\\bsrc\\s*=\\s*[\"']([^\"']+)[\"'][^>]*>", text))
    targets <- targets[!grepl("^(?:[[:alpha:]][[:alnum:]+.-]*:|//|#|/)", targets, perl = TRUE)]
    resolved <- file.path(dirname(path), utils::URLdecode(sub("[?#].*$", "", targets)))
    testthat::expect_identical(resolved[!file.exists(resolved)], character(), info = paste("contract-documentation-example-style: local images", path))
    testthat::expect_no_match(text, "duckdb is storing downloaded extensions and secrets", fixed = TRUE, info = path)
  }
  html <- list.files(file.path(root, "docs", "articles"), pattern = "[.]html$", full.names = TRUE)
  for (path in html) {
    testthat::expect_no_match(paste(readLines(path, warn = FALSE), collapse = "\n"),
      "duckdb is storing downloaded extensions and secrets", fixed = TRUE, info = path)
  }
})
