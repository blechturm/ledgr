# Focused confirmation: snapshot hash rule 5

**Reviewer:** Claude Opus, fresh read-only CLI session, 2026-12-07.
**Reviewed draft SHA-256 (checked by Codex):** `c523ec80f5dd9d68157ab70e2de5cea9376f71e7e61aad0e9adb9a88339648e0`.

Codex drafted the brief from the maintainer request. The confirmation
is provisional until the maintainer accepts its framing and response.

**Verdict: PASS_AFTER_PATCHES.** All eight findings are closed in the amendment. Nothing needs `NEEDS_TYPE_2`, and the two maintainer decisions are bound faithfully. The patches below are small document fixes.

**Caveats:**
- I couldn't compute a SHA-256 with my tools, so I didn't confirm the file is `C523EC80…48E0`. I reviewed the file as it is in the working tree now.
- I made no edits and ran no benchmarks or scripts. I read no E: or private inputs.

## F1–F8

| # | Status | Evidence |
|---|---|---|
| F1 DuckDB byte drift | **Closed** | `amendment.md:249-270` adds a once-per-process check before the first rule-5 seal or verify. It compares raw bytes and a digest against pins written from the independent R oracle and covers every field type used. A mismatch refuses with `ledgr_snapshot_hash_engine_incompatible` (parent `ledgr_invalid_state`), establishes no proof and never falls back to R. The test of an injected wrong byte is at `:293-297`. The tiny gate includes the check (`:317`). |
| F2 Gate doesn't test the speed claim | **Closed** | The Sharadar gate compares installed rule 5 with installed rule 4 at default threads, on cold time and peak memory (`:323-332`). Any one-thread loss goes to the maintainer and the R hybrid result can't stand in (`:332-335`). |
| F3 Row order depends on instance settings | **Closed** | `:96-105` requires bytewise UTF-8 BLOB comparison and explicit `ASC NULLS LAST` on every ordering term, and checks keys unless constraints are confirmed. Built-in binding is at `:265-270`. The hostile-settings test on a borrowed connection is at `:297-300`. |
| F4 Growth and memory gates dropped | **Closed** | The growth exponent limit of 1.10 is gated for instrument-major and date-major order, plus a fact table run at three sizes with one above 400k rows (`:303-312`). Peak RSS is reported against rule 4 and spill is disclosed. The batching source is listed (`:80-81`). |
| F5 Superseded parent clauses not listed | **Closed** | The supersession map is at `:366-371`, and the stricter value identity is stated at `:9-14`. One gap remains (P2). |
| F6 Thread policy is three rules | **Closed** | One rule ("never sets `threads`") is at `:214-225`. The probe's limits are stated at `:222-224`. The source-inspection, sibling-connection and split-mode checks plus the worker witness are at `:337-343`. The parallel-process note is at `:220-221`. |
| F7 Evidence sources and settings | **Closed, one residual (P1)** | The prototype settings are at `:53-57`. The same host and store via `/mnt/e` is at `:64-66`. The partial sample (four of eight tables) is at `:62-64`. macOS and arm64 are not claimed (`:66`, `:285-286`). |
| F8 Grammar details | **Closed** | The seven-double limit for the zero-sign byte is at `:148-149`. Exact error-message matching and pass-through of other DuckDB errors is at `:154-157`. Domains are renamed to `LEDGR-R5-*` at `:165-199`. The amendment consistently says "snapshot hash rule 5". |

## How the maintainer decisions are bound

- **Binary SQL, conditional on the runtime refusal:** `:30-32` and §3. Faithful.
- **Installed rule-4 cold Sharadar win with no higher peak RSS:** `:33-35` and `:326-332`.
  - "Meaningful" is defined as a median paired saving above the median absolute A/A difference. This matches the decision's own wording, "by more than measured timing noise".
  - Please confirm that is the margin you meant, rather than a larger material one. A tie, an inconclusive result or a miss does not pass.
- **Tiny gate kept:** `:313-321`.
- **One-thread loss returned for disposition:** `:35-36`, `:332-335`, the map row at `:369` and `rfc/README.md:43`. Faithful, with no thread minimum.
- **No ledgr thread override:** faithful.

## Patches

- **P1 (F7 residual).** The R comparator's hybrid arm parses `ws14-hybrid-hash-spike/spike.R` (`ws14-hybrid-backend-spike/run.R:35`), but `:86-87` doesn't list it. The tiny fixture input `ws14-openssl-dense-spike/tiny.duckdb` (`ws14-duckdb-binary/bench.R:36`) also isn't identified, although the tiny-root agreement claim at `:65` relies on it.
- **P2 (supersession map).** Parent §6 gate 3 also bound a one-thread cap of 1.5 µs per bar plus an encoder-share report (`rfc_snapshot_verification_policy_v0_2_2_synthesis.md:262-266`).
  - The prototype's one-thread run works out to about 2.2 µs per bar.
  - Row `:370` supersedes this cap only implicitly. Name it as superseded by the one-thread disposition the maintainer decided.
- **P3 (minor).** §4.3 doesn't state which thread setting the growth gate runs at; the parent ran it at one thread. Make it part of the preregistration.
- **P4 (minor).** The reused instrument query (`R/snapshots-hash.R:474`, `ORDER BY instrument_id`) and the quarantine sort fall under the ordering rule too.
  - Shipped rule 4 checks key order and refuses an out-of-order stream (`R/snapshots-hash.R:161-215`).
  - So under hostile settings it would refuse, while `:297-300` requires a canonical root. State that `:96-105` also covers these R-section reads.

## Outside the amendment, for the acceptance step

- `macro_plan.md:1767-1772` still says "for focused Type 2 review" and "unless an explicit budget applies… sweep workers' budgets". That is the F6 wording the amendment removed. Update it as part of the WS14 plan update already planned at `:373-374`.
- The pre-CRAN reassessment of the DuckDB encoder dependency (`:32-33`, `:374-375`) has no owner yet. Record it as an owned obligation when the amendment is accepted.

**Observation, no change needed:** the prototype batching code (`bounded_select`) only handles bars and tables keyed by `fact_id`. Range-splitting the composite-key fact tables (families, membership sets, sessions) is untested. The cut's required demonstration (`:208-209`) should cover a composite-key table if any can exceed 400k rows.

**New maintainer decisions:** none. The only open question is the confirmation above on what "meaningful" means.

## Paired installed one-thread comparison

**It doesn't exist yet.**
- The one-thread records compare two prototypes, native-packer R against binary SQL: `ws14-verification-thread-budget/summary.csv:2` (7.41 s vs 12.24 s) and `ws14-duckdb-binary/summary.csv:2-3`.
- The amendment says so itself (`:56-57`).
- The Cut 28 figure of 10.4 s for a shipped cold open plus verification came from a different harness and isn't paired.

The installed one-thread arm in §4.4 is still to be run.
