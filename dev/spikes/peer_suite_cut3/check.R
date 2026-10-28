root <- "C:/Users/maxth/ledgr-wt/ws3-peer-oracle"
base <- file.path(root, "dev/spikes/peer_suite_cut3")
git <- "C:/Program Files/Git/cmd/git.exe"
r <- "C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe"
paths <- c("R", "src", "tests", "NAMESPACE", "DESCRIPTION", "man", "inst/design")
scope <- function() system2(git, c("-C", shQuote(root), "diff", "HEAD", "--", paths), stdout = TRUE)
before <- scope()
scratch <- tempfile("cut3-check-")
status <- system2(r, c("--vanilla", shQuote(file.path(base, "probe.R")), shQuote(scratch)))
stopifnot(status == 0L)
for (name in c("rank.rds", "pit.rds")) {
  stopifnot(identical(readRDS(file.path(base, "evidence", name)), readRDS(file.path(scratch, name))))
}
gut <- tempfile("cut3-gut-")
status <- system2(r, c("--vanilla", shQuote(file.path(base, "probe.R")), shQuote(gut), "--gut"))
stopifnot(status != 0L, nrow(readRDS(file.path(gut, "rank.rds"))$fills) == 0L,
  identical(before, scope()))
cat("Planning probe: exact scratch diff PASS; executed flat-target gut removes rank fills and fails.\n")

if ("--scaling" %in% commandArgs(TRUE)) {
  scaling <- tempfile("cut3-scaling-check-")
  status <- system2(r,c("--vanilla",shQuote(file.path(base,"scaling_probe.R")),shQuote(scaling)))
  stopifnot(status==0L,identical(readRDS(file.path(base,"evidence/scaling_inputs.rds")),
    readRDS(file.path(scaling,"scaling_inputs.rds"))),identical(before,scope()))
  cat("Scaling input qualification: exact scratch summary diff PASS.\n")
}
