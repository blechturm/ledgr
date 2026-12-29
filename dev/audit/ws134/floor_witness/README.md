# LDG-3462 floor-runner witness (2026-12-29)

Repaired `run_floor_checks.R` run end to end on the diagnostic candidate
`f305e6fc` (integration `3c64111e` plus this cut), from a clean clone. It
used a provisional floor library rebuilt with `build_library.R
--snapshot=2026-10-24`, with the manifest kept outside the historical
evidence folder. The original M4 library no longer exists.

| Step | Exit | Time |
| --- | --- | --- |
| 0 library paths | 0 | 0.3 s |
| 1 `R CMD INSTALL` | 0 | 32.8 s |
| 2 `R CMD check --no-manual --no-build-vignettes` on the isolated floor library | 0 | 2,131 s |
| 3 README cold start | 0 | 31.7 s |

Result: **`FLOOR_CHECKS_OK`**. Tarball SHA-256 `75bac50e…` (see `driver.log`).

**What this proves:** the command wiring only. T6 owns the frozen-manifest
floor qualification; the manifest is known to be stale and still lists
yyjsonr. This run used the pre-finding-5 runner. The close review judged
finding 5's root and tarball fix sufficiently covered by its wiring probes,
so no fresh witness is needed.

Logs are bundled here with the home-directory prefix redacted.
