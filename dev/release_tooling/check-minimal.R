hard <- c("Depends", "Imports", "LinkingTo")
dependencies <- function(fields) {
  desc <- read.dcf("DESCRIPTION", fields = fields)
  values <- desc[!is.na(desc)]
  entries <- unlist(strsplit(values, ",", fixed = TRUE), use.names = FALSE)
  sub("[[:space:]]*\\(.*$", "", trimws(entries))
}
for (lib in .libPaths()) {
  cat(lib, "\n")
  cat(sort(rownames(installed.packages(lib.loc = lib))), sep = "\n")
}
installed <- installed.packages()
roots <- c(setdiff(dependencies(hard), "R"), "testthat")
closure <- tools::package_dependencies(roots, db = installed, which = hard, recursive = TRUE)
stray <- setdiff(intersect(dependencies("Suggests"), rownames(installed)), c(roots, unlist(closure)))
if (length(stray)) stop("Suggested packages visible in the minimal job: ", toString(stray))
