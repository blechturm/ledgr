# R6 review: bundles N1 and N3 (Type 1), integrated state 3f9082e1

Verdict: CHANGES_REQUIRED

What I checked: every ledger row of both bundles by script (each delete absent from the suite;
each converted or merged row's block present in `new_file` with the ledgered claim; claim and
profile agreement with `tests/claims.yml`; each absorbed end against the old and new scopes), then
old against new text of all 66 N1 and 53 N3 converted keeps (normalised diff), and every merge
source's `expect_*` calls against its target. I read by hand all named deviations and about 30
further rows per bundle (seal, hash, CSV, PIT, decoder, metric, validation, doc and census
blocks). I ran one file under R: `test-documentation-example-style.R` at debug 0 gives 4 failures
in this state.

## Findings

**N1-1 (major)** `test-snapshot-bar-validation.R:925-1037` (LTB-0222). Nine seal refusals used to
run in the fast lane, about 0.1 s each on `:memory:` DuckDB: `test-snapshots-seal.R:73/92/131/164/197/258`,
`test-snapshot-from-csv.R:85`, `test-acceptance-v0.1.1.R:379` and `test-pit-consistency.R:179`.
They were merged into one block, and the merged pit-consistency arm builds five durable snapshots
and runs once. Because of that arm, N1 moved the whole block to review. The disposition said
`keep` (fast). Only the durable arm meets the pre-approved rule. The cheap seal cases do not.
- Consequence: the fast lane no longer checks that sealing refuses invalid OHLC, sub-second,
  referential or empty bars. Sealing is a core rule.
- N1 used 12.9 s of its 14 s budget, so this loss was not needed to stay in budget.
- Fix: split the block. Keep the in-memory seal cases fast under their own claim (decision 4:
  "a block moved to review whose claim keeps fast detectors needs its own claim"). Leave the
  durable ingest/zero-volume arm in review.

**N1-2 (major)** `ledger/N1.csv`, converted rows with `absorbed` ends: lines 12, 15-18, 32-35 and 65
(LTB-0027, 0042-0044, 0048, 0224, 0226, 0234, 0235, 0222).
- The `assertion` field is empty on all of these rows.
- On the 67 merged rows, the field copies the source's own `expect_*` text. For 24 rows that text
  does not occur in the target (script check). Most of those are restructured. Some are really
  dropped.
- The report says "split old scopes remain covered by the union of the named assertions in the
  ledger". The ledger does not support that.
- Four of these absorptions narrow the old claim (table below): LCL-0023, LCL-0035, LCL-0224 and
  LCL-0233. Each absorbing scope (LCL-1410, LCL-1411/1412/1413, LCL-1418, LCL-1420) drops a
  clause that none of the absorbing claims states.
- LCL-0035 is split across three claims, and no one of them covers the old scope. The brief
  allows only one absorbing claim whose scope covers the old one.
- Fix: for each absorbed end, name the surviving detecting assertion. Grow the absorbing scope or
  record the narrowing for the maintainer. LCL-0023's activation half is detected by N6's
  LTB-1913, so record `LCL-0023:absorbed>LCL-1913` for that half.

**N1-3 (minor)** All 43 review blocks in N1's files carry the same comment, "Several durable
executions or the accepted review campaign.", for example `test-snapshot-bar-validation.R:149`
(LTB-1402), `:400` (LTB-1406), `:804` (LTB-1418) and `test-snapshot-open-and-trust.R:452` (LTB-1426).
The brief counts generic move comments that state no actual reason. For these blocks the comment is
also false: they are CSV-reader, BOM and load-refusal checks with no durable runs, in review by the
disposition. Fix: give one true reason per block, or none where the disposition set the profile.

**N1-4 (minor)** `test-snapshot-open-and-trust.R:477-549` (LTB-0245, LCL-0243). This is a
fold-finalisation restart witness. The disposition merges it into `test-run-continuity.R:71`
[LTB-0202], now in `test-fold-finalisation.R`. The integrator dropped ten of N1's eleven stopped
transfers, but not this one. Cause: `work/N1.csv:93` has `dest_owner` NA, so no bundle was assigned
to write it (an input defect). It now sits in a snapshot file under
`contract-persistence-completion-evidence`. Fix: assign the merge to F5, or record a maintainer
decision to keep it here.

**N1-5 (minor)** Dead and duplicated helpers.
- `pit_consistency_stored` has no caller in `test-snapshot-bar-validation.R:58`,
  `test-snapshot-identity.R:86`, `test-snapshot-off-session-bars.R:11` or
  `test-snapshot-point-in-time-facts.R:19`.
- `pit_consistency_ca` has no caller at `test-snapshot-point-in-time-facts.R:54`.
- Most of these became dead when the integrator dropped the duplicate transfers.
- `pit_consistency_days` is defined in all five N1 PIT files.
- `make_snapshot_with_data_seal` is defined twice (`test-snapshot-bar-validation.R:119`,
  `test-snapshot-identity.R:283`).

Fix: delete the dead helpers. Move the repeated ones into N1's helper section.

**N1-6 (minor)** Headers that are not true.
- `test-json-durable-bytes.R:3` lists `contract-strategy-outputs`, and
  `test-snapshot-open-and-trust.R:2` lists `contract-result-completion-and-valuation`. No block in
  either file declares that anchor any more.
- `test-snapshot-bar-validation.R:6-7` names `fixtures/snapshot-evidence/`, which no block there
  uses.
- `test-snapshot-point-in-time-facts.R:9-10` names `fixtures/snapshot-validation/`, which no block
  there uses.
- The oracle-kind lines are the same boilerplate in all six files.

Fix: list only the anchors and fixtures each file really uses.

**N1-7 (minor)** Setup changes that the brief does not allow.
- In LTB-0222 (`test-snapshot-bar-validation.R:937`), the referential case used to append a ZZZ bar
  next to AAA (`test-snapshots-seal.R:92`). It now renames AAA's bar to ZZZ.
- The low > high case moved from instrument BBB to AAA (`:935`, was `test-snapshots-seal.R:131`).
- The two child probes, LTB-0266 at `test-json-durable-bytes.R:250` and LTB-0256 at
  `test-snapshot-identity.R:1763`, lost `testthat::skip_if_not_installed("pkgload")`. LTB-0256 also
  gained `--vanilla`.
- The integrator restored only the `load_all` line.

Fix: restore the old inputs and the skip guard. Drop the added `--vanilla`, or state a reason for it.

**N1-8 (minor)** Text slop in grown scopes in `tests/claims.yml`.
- LCL-0247 (`claims.yml:1351`) joins the absorbed scopes with no sentence breaks ("...fact tables
  Rule-4 snapshot identity...form Vectorized session...").
- LCL-0025 (`:91`) still says "the LDG-3012 refusal ... superseded by LDG-3013, see LCL-0230".
  LCL-0230 no longer exists.

Fix: rewrite both as plain sentences, without ticket IDs or references to removed claims.

**N1-9 (minor)** `preview/N1.csv` still credits blocks the integrator dropped: LTB-0218, 0227, 0228,
0230, 0233, 0246, 0356, 0029 and 0229.
- Four faults are credited only to those blocks: `wrong_origin`, `zv_metrics_not_withheld`,
  `disposition_skipped` and `lifetime_after_blocked_scheduled`. N1's remaining files no longer
  detect them.
- The deleted `test-integration-full.R:2` used to detect `reused_lookup`. N1's files no longer do,
  and the report does not say so.

Fix: re-state the preview for the integrated files. Name `reused_lookup` with LTB-0196 as its
surviving detector.

**N1-10 (minor)** Form problems.
- Refusal-only blocks are declared `kind = "reference"`: LTB-1402, 1405, 1406, 1423 and 1426.
- Some comments use history words: `test-snapshot-point-in-time-facts.R:1088,1098` ("used to
  accept/refuse") and `test-snapshot-identity.R:1254` ("now keeps").
- Helper names keep workstream tags: `ws45_*`, `ws14_*`, `ws10_*` in
  `test-snapshot-point-in-time-facts.R`.

**N3-1 (major)** LCL-0547 is lost. `ledger/N3.csv:9-10` and `integrator.csv:6` record
`LCL-0547:absorbed>LCL-1604;absorbed>LCL-1605`.
- LCL-1604 says "Diagnostic query preserves caller memory setting". LCL-1605 says "Every diagnostic
  query maps real DuckDB exhaustion".
- Neither covers LCL-0547: one durable handle validates diagnostic coverage at most once across all
  readers; in-memory stores and explicit transactions stay cold; a changed or fresh handle refuses
  corrupt evidence.
- Those assertions survive in `test-snapshot-identity.R:1984-2300`. They are inside LTB-0254, which
  N1 merged from decoder `:802` and `:1038`. LTB-0254 declares LCL-0252 (`claims.yml:1399`), whose
  scope covers only snapshot-hash verification counts.
- Consequence: the registry has no claim for handle-level diagnostic validation. The absorption
  argument is wrong.
- Fix: grow LCL-0252's scope to cover LCL-0547's clauses and record `absorbed>LCL-0252`. Or keep
  LCL-0547 and have LTB-0254 declare it.

**N3-2 (major)** `test-verification-store-and-codebase-gates.R:32-89` (LTB-0270, absorbing
LTB-0269/LCL-0267) and `fixtures/schema-version-literal-census.csv`. The recorded fixture was
edited: two columns were added. The oracle procedure also changed.
- Old: `grep` over every line of every `R/` file, compared by `file:line`.
- New: only the top-level `<-` assignments of a cached parse, deparsed, compared by
  `file:function`.
- A schema-version literal outside a top-level `<-` assignment is now invisible. That case is part
  of LCL-0267's smallest violating change ("add ... one inline schema-version occurrence").
- The old block passes on the frozen product, so the report's "line-key repair" repairs no failure.
- Fix: restore the old fixture and line scan, or bring the change to the maintainer as a stated
  test change with a reason. Report the narrowed population.

**N3-3 (major)** `test-documentation-example-style.R:141` (LTB-0126) fails on the frozen product:
4 failures at debug 0, from ten `#| eval: false` chunks in four articles (listed in N3's report).
- N3 reported the failure, as the brief requires. The defect is in the input.
- The disposition took the rule of `test-history-teaching.R:23` (no `eval: false`, every chunk
  executes) and applied it to all articles.
- LTB-0126 declares `contract-documentation-example-style` (`contracts.md:3425`). That section
  states no such rule. The same is true of the stray-output, shorthand, image and local-path rules
  in LCL-0126's grown scope.
- Consequence: the review lane is red, and the claim cites an anchor that does not hold its rule.
- Fix (maintainer): add the rule to contracts.md and fix the articles in a product cut, or narrow
  LTB-0126 back to the rules the contract states.

**N3-4 (minor)** Wrong end states in `ledger/N3.csv:6-8`. These rows record
`LCL-0543:absorbed>LCL-1601` and `LCL-0545:absorbed>LCL-1602/1603`, but both claims are still in
`claims.yml`, declared by F2's LTB-0554 and LTB-0556 (`test-fold-publication.R:713,805`). The end
state is `kept`. The new subclaims are single sentences of the old scopes, not absorbers. Fix:
record `kept`.

**N3-5 (minor)** Broken "Not tested here" pointers.
- `test-verification-store-and-codebase-gates.R:7-8` names `test-store-gate-contracts.R` and
  `test-snapshot-verification-reuse.R`. Neither file exists any more.
- `test-result-validation-diagnostics.R:9-10` names `test-sweep-retention.R`, which N5 folded into
  `test-result-fills-and-sweep-restoration.R`.

Fix: point at the current files.

**N3-6 (minor)** Form slop.
- New scopes in `claims.yml` have mangled capitals: LCL-1607 "Ledgr_run stores...", LCL-1619
  "Plot.ledgr_backtest...", LCL-1621 "Ledgr result table...", and LCL-1622/1623
  "Ledgr_run_compare...".
- The title at `test-result-validation-diagnostics.R:746` says "matches the spike reference
  fixture".
- The comment at `test-scoring-boundary.R:244` says "Fixed baskets now use...".

**N3-7 (minor)** LTB-0011 (`test-result-standard-metrics.R:866`) is `heavy_protocol` and runs
outside both ordinary lanes. Three sources merged into it:
- `test-setwise-scale-repairs.R:107` (LTB-0485, fast, LCL-0475).
- `test-metric-oracles.R:241` and `:276` (both review).

Their assertions now run only in the heavy protocol. LCL-0475's promised profile drops from fast to
heavy_protocol. The disposition picked this target, but the report discloses the change only
through the ledger's profile column. Fix: name it for the maintainer, or keep the fast part fast
under its own claim.

**N3-8 (minor)** The deleted LTB-0016 (`test-peer-benchmark-boundary.R:38`) was the detector of
`write_in_loop`. No N3 file detects that fault now, and the report does not name it. Its claim,
LCL-0014, is suspended by the integrator. Fix: name it.

**N3-9 (note)** Items for the maintainer:
- Fast time is 11.44 s at debug 0, against a budget of 7 s.
- LTB-0331's move to review (`test-verification-store-and-codebase-gates.R:148`) is a budget move,
  outside the pre-approved rule.

N3 named both; they need a maintainer decision. Also, at debug 1 the review block LTB-0196 takes
141 s (15.9 s at debug 0), and the fast block LTB-0194 takes 6 s (0.47 s at debug 0).

**Input note (no finding against N1).** The disposition merged `test-snapshots-hash.R:61/117/161`,
which were fast, into the review corpus LTB-0249. The fast lane now has no witness that a bar or
instrument change moves the snapshot hash.

## Narrowing table

| Old claim | Clause lost | Block | Named in report |
| --- | --- | --- | --- |
| LCL-0023 | "remain runtime-inert" (activation half), not in absorbing LCL-1410; detected by N6 LTB-1913, not recorded | LTB-0027 | no |
| LCL-0035 | "restore a per-row slice or encoding" (call-count half dropped by disposition); split over LCL-1411/1412/1413 | LTB-0043 | no |
| LCL-0224 | rows serialized in one NDJSON write (per-row serializer mock dropped by disposition) | LTB-0226 | no |
| LCL-0233 | scope text drops "stays silent for the same experiment" and "refuses a non-current promotion record" (assertions kept) | LTB-0235 | no |
| LCL-0026 | store-schema reopening section (disposition drop; N1 kept it pending) | LTB-0028 | yes |
| LCL-0341 | once-per-family call counts (disposition drop; N1 kept it pending) | LTB-0351 | yes |
| LCL-0220, 0222, 0224, 0232, 0233 | promised profile fast to review (all detectors now review) | LTB-0222, 0224, 0226, 0234, 0235 | yes (generic) |
| LCL-0547 | handle-level single validation, cold in-memory/transaction paths, fresh-handle refusal; absorbing LCL-1604/1605 cover none | LTB-0563, 0565 (assertions in N1 LTB-0254) | no |
| LCL-0543, LCL-0545 | split into one-sentence subclaims LCL-1601..1603 (old claims survive through F2) | LTB-0557, 0558, 0560 | yes |
| LCL-0381 | plan keeps only read columns; memo keeps one barrier plane per mask (disposition drop) | LTB-0391 | no |
| LCL-0267 | census population narrowed to top-level `<-` assignments | LTB-0270 | yes, as "no change" |
| LCL-0475 | promised profile fast to heavy_protocol | LTB-0011 | ledger only |
| LCL-0404 | causal-history article content and committed-output pins (disposition drop) | LTB-0126 | no |
| LCL-0321 | promised profile fast to review (budget) | LTB-0331 | yes |
