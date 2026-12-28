# WS11b baseline

- Audit branch `audit/ws11b-v0.3.0`, worktree `ledgr-wt/ws11b`, created 2026-12-28
  from `origin/release/v0.3.0` at `4bbd890dea8bb6af5346f38cb29ade6b1a1013da`.
- That commit is the Cut 58 integration `e062efe08ef4a68d31067c208581dc96acd0332d`
  plus one planning note (`inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md`,
  the Cut 58 WS12 handoff). Package code, tests, help and vignettes are
  identical to `e062efe0` (`git diff --stat e062efe0 4bbd890d` lists only that file).
- Installed package: the worktree installed with `R CMD INSTALL --no-test-load
  --no-docs --no-multiarch` from a staged copy into a dedicated audit library;
  `ledgr 0.3.0`. Versions in [environment.md](environment.md).
- M1 work outside the baseline, read only and not merged:

  | Branch | Commit |
  | --- | --- |
  | `audit/m1-v0.3.0` | `a6da27b75f6ff4fa2d3ec64150925ad8bb072d2d` |
  | `fix/m1-direct-source` | `37ec38dd820c6370332116c05205b09d64ce16cf` |
  | `fix/m1-incomplete-reopen` | `52456ee419e33dd0a7c7c63fb78e1cf2432691fc` |
  | `rfc/m1-performance-eligibility` | `70ff12a2f838259e6275f419eaf74ebb42efe30c` |

- Identifiers reserved by M1 and not used here: Cuts 59–65, WS120–127,
  LDG-3440–3451. WS11b proposals are unnumbered.
- The operative brief is the maintainer's (2026-12-28). Briefs for the
  investigation agents are drafted by the orchestrator (Claude) from it and
  are marked as such.
