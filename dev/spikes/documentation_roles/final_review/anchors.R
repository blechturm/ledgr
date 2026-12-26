# Stage 8: dump every line range the R2 synthesis cites, for reading.
root <- "C:/Users/maxth/ledgr-wt/r2-docs"
out <- file.path(root, "dev/spikes/documentation_roles/final_review/anchors.txt")
d <- "inst/design/"
r <- "inst/design/rfc/"
m <- "inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md"
cites <- list(
  c(paste0(r, "rfc_documentation_roles_v0_2_3_synthesis_brief.md"), 3, 13),
  c(paste0(d, "rfc_cycle.md"), 28, 43),
  c(paste0(d, "ledgr_roadmap.md"), 101, 131),
  c(m, 4043, 4056), c(m, 3912, 3917), c(m, 3976, 3984),
  c(paste0(d, "vignette_styleguide.md"), 97, 118),
  c(m, 1817, 1834),
  c(paste0(d, "contracts.md"), 4080, 4114),
  c("_pkgdown.yml", 85, 92),
  c(m, 1864, 1886),
  c(paste0(r, "rfc_inspection_reporting_api_v0_2_3_synthesis.md"), 138, 155),
  c(m, 3947, 3955),
  c("dev/spikes/documentation_roles/response/evidence.csv", 1, 40),
  c(paste0(r, "rfc_snapshot_portability_v0_2_3_synthesis.md"), 25, 47),
  c(m, 1942, 1966), c(m, 2066, 2082),
  c(paste0(r, "rfc_inspection_reporting_api_v0_2_3_synthesis.md"), 56, 95),
  c(paste0(r, "rfc_snapshot_portability_v0_2_3_synthesis.md"), 175, 183),
  c(paste0(r, "rfc_inspection_reporting_api_v0_2_3_synthesis.md"), 185, 192),
  c(paste0(r, "rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md"), 117, 133),
  c(m, 2028, 2035),
  c(paste0(r, "rfc_inspection_reporting_api_v0_2_3_synthesis.md"), 157, 174),
  c("vignettes/walk-forward.qmd", 128, 147),
  c("man/ledgr_opening.Rd", 10, 20),
  c(m, 1952, 1957),
  c("DESCRIPTION", 30, 54),
  c("tools/check-readme-example.R", 37, 55),
  c("README.Rmd", 9, 23),
  c("dev/spikes/documentation_roles/probe_findings.md", 15, 50),
  c(paste0(r, "README.md"), 170, 190),
  c(paste0(r, "README.md"), 324, 410),
  c(m, 1556, 1578),
  c(paste0(d, "release_ci_playbook.md"), 90, 104),
  c(paste0(d, "release_ci_playbook.md"), 203, 216),
  c(paste0(d, "audits/v0_2_2_teaching_reference_audit.md"), 185, 258),
  c(m, 3622, 3671), c(m, 1802, 1815), c(m, 1964, 1979),
  c(m, 2007, 2016),
  c(paste0(r, "rfc_documentation_roles_v0_2_3_response.md"), 96, 180),
  c("dev/spikes/documentation_roles/evidence/verify.csv", 1, 12),
  c("tests/README.md", 60, 76),
  c(m, 1918, 1949), c(m, 1992, 2001),
  c(paste0(d, "vignette_styleguide.md"), 683, 702),
  c(paste0(d, "vignette_styleguide.md"), 13, 20),
  c(paste0(d, "vignette_styleguide.md"), 312, 336),
  c(paste0(d, "vignette_styleguide.md"), 531, 570),
  c(m, 1888, 1916)
)
con <- file(out, "w", encoding = "UTF-8")
for (x in cites) {
  f <- file.path(root, x[[1]])
  lines <- readLines(f, warn = FALSE, encoding = "UTF-8")
  a <- as.integer(x[[2]]); b <- min(as.integer(x[[3]]), length(lines))
  writeLines(sprintf("==== %s L%d-L%d (file has %d lines)", x[[1]], a, b, length(lines)), con)
  writeLines(sprintf("%5d| %s", a:b, lines[a:b]), con)
}
close(con)
cat("wrote", out, "\n")
