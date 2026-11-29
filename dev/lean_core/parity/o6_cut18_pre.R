# O6 (LDG-3292): sourced by cut18_witness.R --pre=<this file> after the
# candidate loads. Installs the registered fault named by --o6-mutation with
# o6_mutate.R (its --sites, --commit and --repo options are passed through).
# cut18_witness.R itself still refuses --mutation.
arg <- function(n, d = NULL) opt(if (identical(n, "mutation")) "o6-mutation" else n, d)
source(file.path(here, "o6_mutate.R"), local = FALSE)
o6_reset()
