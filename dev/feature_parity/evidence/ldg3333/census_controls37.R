# Cut 37 scratch controls: writes two wrong census tables.
#   Rscript census_controls37.R <census.csv> <out dir>
a <- commandArgs(TRUE)
c0 <- utils::read.csv(a[[1L]], stringsAsFactors = FALSE)
dir.create(a[[2L]], recursive = TRUE, showWarnings = FALSE)
infra <- unique(c0$binding[c0$category == "infrastructure"])
x <- c0; x$binding[x$helper == "ledgr_hydrate"] <- infra
utils::write.csv(x, file.path(a[[2L]], "engine_as_excluded.csv"), row.names = FALSE)
y <- c0; y$binding[y$helper == "ledgr_history_membership_mixed_count"] <- "engine version"
utils::write.csv(y, file.path(a[[2L]], "excluded_as_engine.csv"), row.names = FALSE)
