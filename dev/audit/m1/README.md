# M1 · Stage D Type 2 audit for maintainer review

**Hold product freeze for the two evidence checks and a decision on stopped
run reopening.** Correct the README before publication. Keep the hashed
fold, its state ownership and its terminal transaction. No changes proposed
to execution economics, identity definitions, stored formats or APIs.

## Findings and disposition

Local finding labels only. The linked records contain the commands, line
references and witness details. Contract names refer to
[contracts.md](../../../inst/design/contracts.md).

| Finding and severity | Workflow and promise | Installed observation and reproduction | Disposition, minimum remedy and verification | Receiver and dependency |
| --- | --- | --- | --- | --- |
| A2 · High | Screening candidates, objective provenance | [research.R](research.R), [A2](evidence.md#a2--diagnostic-threshold-provenance). Spliced evidence changed eligibility for both DSR and MinTRL under the first hash. Unaltered foreign panel correctly refused. | Fix before freeze. Reject inconsistent or missing row sources at snapshot creation. Keep independent filter comparison. Run both families and foreign controls. | Research evidence, before relying on filtered results. WS11a should not infer integrity from the recorded hash alone. |
| A1 · Medium | Comparing candidates, ordered return panels | [A1](evidence.md#a1--ordered-identity). All five diagnostics accepted contradictory IDs. PBO and effective trials repeated them in summaries. Matrix-based rows and winners stayed correctly keyed. | Fix before freeze. Require field and ordered columns to agree before subsetting. Verify correct reversed selection and singletons. | Same cut as A2, distinct validator and witness. No identity change. |
| D1 · High impact on affected runs | Reopening an achieved prefix, fold evidence and run lifecycle | [reopen.R](reopen.R) with --ordinary, [details](residual.md). Fully funded bar-native rotation stopped correctly at P3. Repeat worked, read-only open wrongly classified evidence as invalid. Declared P1/P2 controls worked. | Resolve scope before freeze. Verify bound calendar on both axes with the existing prefix checks. Keep corruption refusals. | Maintainer Type 2 and WS11a. Public contract language conflicts. Coordinate with run-store changes. |
| B · Medium | Getting started, targets and completion | [execution.R](execution.R), [six cases and wording](evidence.md#b--execution). Both calendars fail shorts and reject unaffordable purchases without failing the run. | Correct README.Rmd and regenerate in a reviewed follow-up. Rerun on integrated reader. No engine fix. | WS11a caller migration, WS12 site check. |
| C · Low | Deterministic accounting, fold core | [stages.R](stages.R), [ownership](ownership.md). P1 and P4 sharing is deliberate. P3 writes partial reconciliation omitted by header. No rogue writer found. | Keep carrier. Align comments on next authorized edit. Keep stop and rollback witnesses. | H114 for other cleanup. No new architecture cut. |
| D2 · Counted cost, impact unknown | Short books, diagnostic durability | [lifecycle.R](lifecycle.R), [counts](lifecycle.md). Fresh empty trace initialized twice, restart once, post-fold recovery zero. | Measure second fresh write only. Protect CREATED and atomic replacement. Verify failure on either side of commit. | WS3 short books, WS9a resource attribution. Requires material cost. |
| D3 · Counted cost, impact unknown | Reusable verified store and sweep setup | [Same probe](lifecycle.md). 18 fresh and 20 sweep marker checks on one open. Repeated catalogue helpers usually hit cached attributes. Recovery forces a new proof. | Profile adjacent hold/register checks and discarded diagnostic work separately. Preserve independent reads, user-code boundaries, recovery and split source proof. | WS3 and WS9a, after Cut 58. No broad cache. |
| E · Inconclusive | Single fold transaction, event staging | [Publication checker](../../spikes/terminal_publication/inventory.md) and [verdict](../../spikes/terminal_publication/closeout.md). Eight cases identical, removed publisher caught, run timing unresolved. | Retain current implementation. No production extraction. Require independent review before using the experiment for a later decision. | WS3 receives phase measurements. H114 remains parked. |
| F · Low | Numerical reproducibility, store refusal and maintainability | [defensive.R](defensive.R), [assessment](residual.md). Distinct tolerance roles, bounded connection retry and classed marker refusal. No material case for splitting tests or functions. | Keep economic comparisons and proof gates. Profile permanent connection failure only on a demonstrated problem. Extend existing witnesses. | WS9a driver work if triggered. WS14a remains closed. |

**Research impact.** The filter defect can change a published shortlist
when classed diagnostic rows have been combined or damaged. Recompute
affected screens from intact panels. There is no evidence native producers
mix panels spontaneously. For contradictory candidate metadata, check
downstream positional joins. The reopen failure blocks inspection of a valid
prefix. No evidence it changes trades or turns an incomplete run into a
complete one. None of these probes estimates prevalence in user data.

## Smallest follow-up sequence

1. **Research validation, small.** Implement the two already specified
   checks in one reviewed cut with separate topic cases and Type 1
   verification of accepted scope. Test numeric and status criteria,
   retained and user panels, valid hash stability, foreign refusal and
   --require-refusal. A changed authority or hash definition would need
   Type 2 and a full RFC. Recheck affected research measurements. H110
   has no integrated trigger here. No filter timing experiment performed.
2. **Stopped prefix, medium.** Start the focused Type 2 decision alongside
   the first repair. Use a full RFC for the public evidence boundary.
   On acceptance, reuse calendar proof, then Type 1 verify direct, repeat,
   recovery, copy, split store, corrupt evidence and WS11a reader agreement.
   No migration. Do not mask the refusal with a tolerance change or
   allow an unverified prefix. Coordinate edits after the relevant Cut 58
   run-store work. Neither reader work nor audit acceptance fixes this.
3. **Teaching, small.** After reader migration, verify the claims under
   Type 1, use the [replacement paragraph](evidence.md#b--execution),
   render README and check site and examples in WS12. Keep failed status
   distinct from rejected purchases.
4. **No architecture or performance cut now.** Carry counts and publication
   observations into the existing integrated measurements. Only a material
   result opens a scoped follow-up. A later fold change needs the accepted
   [plumbing rules](../../../inst/design/rfc/rfc_lean_core_pulse_plumbing_v0_2_3_synthesis.md),
   module properties, debug suite and off/on comparison. Keep the full
   [lean fold](../../../inst/design/rfc/rfc_lean_fold_core_v0_2_3_synthesis.md)
   as the single engine. No new test machinery.

These are proposals, not operative briefs. The maintainer owns framing,
review assignments and sequencing. The assignment is Type 2. The spike's
agent-drafted charter and executor assessment are provisional. No independent
spike review, ticket closure, ratio denominator or maintainer waiver claimed.
Third correction goes back to the maintainer. No edits to shared planning.

## Source and execution record

2026-12-27, Windows 11 x64 build 26300, Europe/Vienna, R 4.6.1 UCRT,
system code page 65001. R startup could not set C.UTF-8 in this shell and
reported locale C. Fixtures use ASCII. ledgr 0.3.0, DBI 1.3.0, duckdb 2.0.1,
tibble 3.3.1, rlang 1.3.0, collapse 2.1.9, digest 0.6.39, cpp11 0.5.5,
testthat 3.3.2 and ps 1.9.3. No default ledgr install. The checkout's
lib held 0.1.7.9 and was not used for ledgr. Installed a private archive
and verified library, version, parsed top-level R function formals and
bodies against the loaded namespace. Native code compiled from that archive.

* Fetched origin/release/v0.3.0 at e2caaa789d530a2b021454393116bb0c0d1ec779,
  closing Cut 57 by exception for verified opens. Local release/v0.3.0 at
  **d22beb2919bb5a42877c6dc43789cefa0fb8d1b7** added 16 commits of WS11a
  audit and Cut 58 records only. Pinned that local tip for all execution.
  No separate behavioral claim on a later product. Revision 60,
  [M1](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#readme-execution-checks),
  [scope freeze](../../../inst/design/ledgr_roadmap.md#scope-freeze) and
  [review routes](../../../inst/design/rfc_cycle.md#briefs) apply.
* Handoff fetch found the same integration tips. Unmerged tracks inspected
  by diff only. 29152b8c removes ledgr_run_completion, f02379e6 changes
  preparation provenance and schema, 6a9f6ccb addresses WS115. Migrate
  **these pinned scripts** to summary(bt, what = "completion") in an
  integrated rerun, rebuild disposable stores, rerun A/B/D and the
  publication comparison if relying on it. Recheck counts on the new
  candidate. Do not transplant the private install or assume track parity.

### Reproduce from the audit worktree root

Use a fresh scratch directory and a library containing the dependencies.
The commands use PowerShell with R and Rscript on PATH. The local equivalent
uses C:/Program Files/R/R-4.6.1/bin/x64. No source loading of ledgr.

```powershell
$tmp = Join-Path $env:TEMP ([guid]::NewGuid().ToString())
New-Item -ItemType Directory $tmp,"$tmp/lib","$tmp/source"
git archive -o "$tmp/source.tar" d22beb29
tar -xf "$tmp/source.tar" -C "$tmp/source"
$env:R_LIBS = "$tmp/lib;$env:R_LIBS"
& R.exe CMD INSTALL --no-multiarch -l "$tmp/lib" "$tmp/source"
$env:LEDGR_INTERNAL_DEBUG = "0"
Rscript --vanilla -e "source('dev/audit/m1/common.R'); verify()"
foreach ($case in 'research','execution','stages','lifecycle','reopen','defensive') {
  Rscript --vanilla "dev/audit/m1/$case.R"
}
Rscript --vanilla dev/audit/m1/reopen.R --ordinary
Rscript --vanilla dev/spikes/terminal_publication/check.R
```

The deliberately failing options --require-refusal on research.R,
--require-reopen on reopen.R and --gut on check.R are separate runs.
See the [spike inventory](../../spikes/terminal_publication/inventory.md)
for the measurement protocol. For installed topic tests set
LEDGR_INTERNAL_DEBUG=1 **before** a new Rscript process, load common.R,
then run the following in that process.

```r
topics <- c("fold-core", "valuation-and-terminal-outcomes",
  "persistence-telemetry-and-recovery", "event-staging-and-parallel-sweeps",
  "return-panels-and-retained-evidence", "business-objectives",
  "persistence-completion-evidence", "verification-store-and-codebase-gates")
testthat::test_dir("tests/testthat", package = "ledgr", load_package = "installed",
  filter = paste0("^(", paste(topics, collapse = "|"), ")$"), reporter = "summary")
```

All eight topics passed in two groups. Existing green tests coexist with
the new red witnesses. No full-suite, cross-platform or release certification
claim. No product, format, identity or shared documentation changes.
