# Each arm is installed from its own disposable extraction outside the checkout.
pins <- c(ws90 = "226135504704105d11bc15ce0f10b995aad04ef9",
          fork = "proto:strategy-bytecode",
          base = "19c05266c99693b8524e58fd34af0d61e86d17bb")
build <- function(arm, root, here, dir, gut = FALSE) {
  stopifnot(arm %in% names(pins))
  pin <- if (arm == "base") pins[["base"]] else pins[["ws90"]]
  path <- file.path(dir, arm)
  src <- file.path(path, "src")
  lib <- file.path(path, "lib")
  stopifnot(dir.create(path), dir.create(lib))
  zip <- file.path(dir, paste0(pin, ".zip"))
  if (!file.exists(zip)) {
    stopifnot(system2("git", c("-C", shQuote(root), "archive", "--format=zip",
      "-o", shQuote(zip), pin, "DESCRIPTION", "NAMESPACE", "LICENSE", "R", "src", "man", "inst")) == 0L)
  }
  utils::unzip(zip, exdir = src)
  if (arm == "fork") {
    patch <- file.path(here, "admit.patch")
    if (gut) {
      # Disable the ordinary path only. Keep the inner signal intervention intact.
      lines <- readLines(patch)
      i <- which(lines == "+    prepared$fn <- compiler::cmpfun(prepared$fn)")
      stopifnot(length(i) == 1L)
      lines[i] <- "+    prepared$fn <- prepared$fn"
      patch <- file.path(path, "gut.patch")
      writeLines(lines, patch)
    }
    stopifnot(system2("git", c("-C", shQuote(src), "apply", "--whitespace=error",
      shQuote(patch))) == 0L)
  }
  log <- file.path(path, "install.log")
  rc <- system2(file.path(R.home("bin"), "R"), c("CMD", "INSTALL", "--no-docs", "--no-html",
    "-l", shQuote(lib), shQuote(src)), stdout = log, stderr = log)
  if (rc != 0L) stop(paste(tail(readLines(log), 12), collapse = "\n"))
  writeLines(pins[[arm]], file.path(lib, "timing_arm.txt"))
  message("Installed ", arm)
}
