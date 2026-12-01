# N1 response, review round 1

- N1-1: fixed in `test-snapshot-bar-validation.R` (fast LTB-1447, review LTB-0222). The cheap hash relations and off-session serializer witness also remain fast. Six other cheap merge targets retain fast coverage under decision 4.
- N1-2: fixed in `ledger/N1.csv` and `tests/claims.yml`. Every merged/absorbed row names a surviving assertion; removed duplicate transfers point at their current destinations. LTB-0042 consolidates the full LCL-0035 oracle, including restored call counts, under LCL-1411. LCL-0247 covers the identity/corruption assertions in both LTB-0249 and LTB-0048. LTB-0226 restores the single-NDJSON-write witness; LCL-1420 explicitly includes silent matching promotions and non-current-record refusal. The two split scopes are recorded below rather than claimed as whole-scope absorptions.
- N1-3: fixed throughout the six owned files. Every remaining review marker has its own true reason; disposition-selected reader cases say why that specific case is in review.
- N1-4: stopped at LTB-0245 in `test-snapshot-open-and-trust.R`. The work input assigns no receiving owner. F5 owns the required target, so N1 cannot implement or verify that merge in its file. The complete source remains pending integrator assignment.
- N1-5: fixed in the owned files and N1's section of `helper-shared-fixtures.R`. Dead PIT helpers and duplicate config helpers are removed; repeated snapshot/PIT helpers are shared. Calls into the read-only legacy fact-oracle helpers use named adapters in N1's section.
- N1-6: fixed in all six headers: actual declared anchors, actual oracle kinds/inputs and existing neighbouring files only. The timestamp refusal's claim source follows its bar-validation anchor.
- N1-7: fixed in fast LTB-1447, the two restored child-probe guards and LTB-0256's original invocation without the added `--vanilla`. Referential validation appends ZZZ beside the original bars; low-above-high mutates BBB. `snapshot-validation.R`, its capture digest, extracted refusal fixture and PROVENANCE record the restored inputs on the pin.
- N1-8: fixed in LCL-0025 and LCL-0247: plain sentences, no stale ticket references or removed-claim pointer in the scopes.
- N1-9: fixed in `preview/N1.csv` and `reports/N1.md`: only current N1 blocks receive credit; changed assertions have fresh previews. Four faults have no remaining N1 detector. The deleted integration source's `reused_lookup` detector survives as N3 LTB-0196 in `test-scoring-boundary.R`.
- N1-10: fixed in the five negative declarations and corresponding claim oracle kinds, plain helper/run names and comments in the owned files. LTB-1423 retains its original class assertion and adds the pin-recorded literal message required for its negative declaration.

## For the integrator

- Assign F5 the LTB-0245 merge and verify its assertion/claim coverage, then remove N1's source and unused restart helper. F5's ledger retires the historical target LTB-0202 into current LTB-0809 and LTB-0810 in `test-fold-finalisation.R`; the review's named target no longer exists as a block. N1 cannot choose or edit that destination for F5.
- N1's LCL-0252 scope already contains the handle-level diagnostic clauses discussed in N3-1. N1's two decoder ledger rows now record `LCL-0547:absorbed>LCL-0252`; N3 and integrator ledgers require the corresponding correction by their owners.
- N6 LTB-1913 covers LCL-0023's activation half; it is currently heavy-profile. Its owner must resolve that half's fast membership under decision 4. N1 records the existing detector without editing N6.
- The two child probes are intact but excluded from local verification using their restored pkgload guard: the user requires one R process at a time and the brief forbids load_all. This is recorded as one skip per affected file and debug mode, not a fully executed pass.
- Retained scratch scripts and outputs are under N1. Early R invocations used R's default session temporary directory; later invocations explicitly redirected TMPDIR to N1.
- The measured fast-budget exception and current N1 detection losses are explicit in `reports/N1.md`; integrated run 2 remains required.
- The two original stopped partial prunings remain: LTB-0028 retains current-store reopening, and LTB-0351 retains once-per-family counters. Their claim clauses are still checked.

## Narrowing table

These are scope splits, with surviving detectors for every clause. They require the maintainer's disposition of the narrowed claim records.

| Old claim | Narrowed end | Clause outside that end | Surviving detector |
| --- | --- | --- | --- |
| LCL-0023 | LCL-1410 | Corporate-action facts remain runtime-inert. | N6 LTB-1913 / LCL-1913 (activation half); N1 LTB-0027 keeps constructor validation. |
| LCL-0220 | LCL-1447 | Fact-bearing ingest refusal/quarantine and zero-volume fills. | Review LTB-0222 / LCL-1439; direct seal refusals stay fast in LTB-1447. |
| LCL-0220 | LCL-1439 | Direct seal refusal of non-positive prices. | Fast LTB-1447 / LCL-1447. |

The previously lost per-row preparation and NDJSON-write clauses are restored, so they are not proposed narrowings. LCL-0222, LCL-0232 and LCL-0233 retain review membership because their own assertions require multiple durable executions; the ledger and report disclose these profile changes.
