args <- commandArgs(trailingOnly = TRUE)

if (length(args) == 3L && identical(args[[1L]], "floor-archive")) {
  result <- read.csv(args[[2L]], colClasses = "character")
  for (step in c("1_r_cmd_install", "2_r_cmd_check", "3_readme_cold_start")) {
    command <- result$command[result$step == step]
    if (length(command) != 1L || !grepl(args[[3L]], command, fixed = TRUE)) {
      stop("Measured floor command does not use the verified archive: ", step)
    }
  }
  quit(status = 0L)
}

if (identical(args, "collation")) {
  x <- c("b", "A", "a", "B", "_z")
  invisible(Sys.setlocale("LC_COLLATE", "C"))
  c_order <- sort(x)
  locales <- c("en_US.UTF-8", "en-US", "English_United States.utf8")
  for (locale in locales) {
    used <- suppressWarnings(Sys.setlocale("LC_COLLATE", locale))
    if (nzchar(used) && !identical(sort(x), c_order)) {
      cat("C order:", c_order, "\n", used, "order:", sort(x), "\n")
      quit(status = 0L)
    }
  }
  stop("No supported collation locale orders differently from C.")
}

if (identical(args, "libraries")) {
  cat(R.version.string, "\n")
  for (lib in .libPaths()) {
    cat(lib, "\n")
    cat(sort(rownames(installed.packages(lib.loc = lib))), sep = "\n")
  }
  installed <- installed.packages()
  desc <- read.dcf("DESCRIPTION")
  packages <- function(fields) {
    entries <- unlist(strsplit(desc[1L, fields], ",", fixed = TRUE), use.names = FALSE)
    sub("[[:space:]]*\\(.*$", "", trimws(entries))
  }
  hard <- c("Depends", "Imports", "LinkingTo")
  required <- c(setdiff(packages(hard), "R"), "testthat")
  dependencies <- tools::package_dependencies(required, db = installed, which = hard,
                                              recursive = TRUE)
  allowed <- c(required, unlist(dependencies, use.names = FALSE))
  stray <- setdiff(intersect(packages("Suggests"), rownames(installed)), allowed)
  if (length(stray)) {
    stop("Suggested packages visible in the minimal job: ", paste(stray, collapse = ", "))
  }
} else {
  stop("Expected a collation, libraries or floor-archive probe.")
}
