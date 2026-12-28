# WS11b agent A: public API inventory, export census and extension inventory

Agent-drafted by Claude from the maintainer's brief. Read
`E:/ledgr-tmp/ws11b/briefs/common.md` (binding) and the maintainer brief.

You own maintainer-brief **Section 5 (Investigation A)**, **E1 (export
census)** and **E4 (public extension inventory)**. Area folder:
`dev/audit/ws11b/inventory/`; scratch `E:/ledgr-tmp/ws11b/inventory/`.

Deliver:

1. A reproducible inventory script (`inventory.R`) that reads the worktree's
   NAMESPACE, `man/*.Rd` aliases and examples, `_pkgdown.yml` reference and
   article navigation, and the installed package's namespace and S3 method
   table, and writes `exports.csv` with one row per public surface: name,
   kind (exported function, S3 generic, registered method, result class,
   condition class, documented attribute, documented component/table schema,
   recovery or low-level interface, teaching/fixture helper, extension or
   adapter interface, projection of another public result), help topic,
   pkgdown section, research workflow(s) served (the six tasks), adjacent
   operations, whether it owns unique semantics/validation/evidence, and
   known callers (vignettes, README, tests, other exports, `dev/` scripts,
   and the private adapters' call sites as counts only).
2. Verify independently the maintainer's figures: 184 explicit exports and
   107 S3 registrations. Report the verified numbers and how they were counted.
3. Agreement checks: exported but undocumented; documented but not exported;
   registered methods without an exported generic or help; Rd aliases that
   name nothing; examples that call non-exported functions; pkgdown entries
   missing or stale (the Cut 47 note in the macro plan's `ws12-site-repair`
   section names two). Separate discoverability problems from missing
   functionality.
4. Include `ledgr_sweep_strategy()` and the Cut 58 surfaces
   (`summary(bt)` value and `what =`, `ledgr_run_preparation()`,
   `ledgr_walk_forward_list()`, `wf$candidate_comparison`, `run_id` columns,
   the print changes) explicitly.
5. E1: group the exports by responsibility and research workflow
   (`census.md`).
6. E4: the supported public extension mechanisms for each area the brief
   lists, distinguishing supported extension points (documented, contracted,
   tested) from accidental access to implementation details
   (`extension_points.md`).
7. `README.md`: findings table first (per common rules), then the counts,
   the agreement-check results and the evidence index.

Reuse `inst/design/audits/v0_2_2_export_shape_audit.md` and
`inst/design/ledgr_v0_2_3_spec_packet/ws11_surface_audit.md`: credit them and
record what changed since.
