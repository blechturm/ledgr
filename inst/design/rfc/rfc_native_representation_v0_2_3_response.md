# Native representation, experiment identity and provenance · Type 2 response

RFC stage 3 · Independent adversarial response to [seed v1](rfc_native_representation_v0_2_3_seed.md) · Claude Fable 5.2 · Record date 2026-12-22 · `release/v0.3.0` at `c4393f9c` plus the uncommitted seed, evidence reconciliation and planning changes. Brief drafted by Codex for the maintainer. Framing stays provisional until the maintainer accepts brief and response together. Nothing here changes production code, contracts or ticket order.

## Disposition

**REVISE before synthesis. Direction supported.** The defect is real, the repair gate is right and native bytes beat typed JSON for identity. Six things should change first.

1. The seed does not name three different field-order behaviours across grid routes (F2).
2. PARAM-1 has an entry nobody listed: custom indicator parameters and captured values (F3).
3. The value domain pays for factor, signed zero and unlimited nesting without a supported workflow. It also removes timestamp parameters that are accepted today without saying so (F4).
4. Candidate seeds should lose the label coordinate and gain one version constant (F7).
5. Sections 6 and 7 rest on an inventory. No spike executed them (F8).
6. The work needs three cuts and a named answer for a late snapshot cut (F9).

Seven product choices go to the maintainer, marked **Choice**. Everything else is engineering. A seed v2 is unnecessary if the choices are settled first.

## What I ran

| Probe | Result on this checkout |
| --- | --- |
| `dev/spikes/parameter_identity/probe.R` | Both pairs: equal parameter hash and config hash. Fresh A 1,003, fresh B 1,006. B under A's ID returned 1,003 without refusal. |
| `dev/spikes/native_persistence/probe.R` | After reopen `front` promoted 1,003 → 1,006 and `pair` 1,006 → 1,003. Seeds and saved scores unchanged. |
| `dev/spikes/native_persistence/probe_extension.R` | Named list reordered, 1,002 → 1,004. `n = c(window = 2L)` returned as `list(window = 2L)` and refused with `ledgr_param_non_scalar`. Both plain scalar controls exact. |
| `dev/spikes/canonical_bytes/probe.R` | Two list orders gave equal encoded bytes and equal config hash, 1,002 against 1,004. Raw-byte SHA-256 differs from the stored hash. Five JSON-labelled fields remain in the projection. |

Windows R 4.6.1, ledgr 0.3.0, DuckDB 2.0.1, yyjsonr 0.1.22. Each ran once. All four agree with the recorded findings.

## Findings

### F1 · The repair gate is right, and the default path is exposed · Defect, confirmed

- **Workflow.** Run, repeat a run, save a sweep, reopen, promote.
- **Failure.** Different inputs share bytes at `R/config-canonical-json.R:169-189`. The repeat check compares that lossy hash at `R/run-registration.R:81-84`. Reopen rebuilds parameters from the lossy text at `R/sweep-persistence.R:568-569` and promotion executes them at `R/sweep.R:860-866`. The promotion audit compares the same lossy strings at `R/promotion-context.R:84-86`.
- **Promise.** Promotion applies the selected parameters (`inst/design/contracts.md:1015-1018`) and replays stochastic candidates exactly (`inst/design/contracts.md:989-993`).
- **Addition.** With `run_id` omitted, the ID derives from the same lossy hash at `R/run-registration.R:24-27`. By code reading, the second request then returns the first run with no ID reuse by the user. I did not execute this case. The probes use explicit IDs. Add it to the PARAM-1 evidence.

I agree with the seed that admission and the saved-candidate path must be proven together.

### F2 · One authored grid, three order behaviours · Defect class plus **Choice 1**

- A data frame or `ledgr_strategy_grid()` passed to a sweep has its field names radix-sorted before execution (`R/param-grid.R:402-407`).
- The same strategy grid routed through `ledgr_grid_cross()` keeps declared order (`R/param-grid.R:88-91`, `R/param-grid.R:139-143`).
- A direct run keeps declared order (`R/strategy-provenance.R:52-53`).

The seed says to preserve top-level order and also says a direct list and a grid row with equal values compare equal. Those two sentences collide with this code. Under the seed as written, one authored grid gets two identities and two sets of draws depending on the route. Read from code, not executed.

**Choice 1 · Top-level field order.**
- **A · Sort top-level names at admission on every route.** `list(threshold = 1, qty = 2)` reaches the strategy as `list(qty = 2, threshold = 1)`. Column order and argument order never change identity, labels or draws. `params[[1]]` at top level returns the radix-first field. Storage keys on field name with no ordinal.
- **B · Preserve declared order everywhere and delete the sort.** `data.frame(qty, threshold)` and `data.frame(threshold, qty)` become different experiments with different labels and draws. A repeat run with reordered arguments refuses.

I recommend A for the two top-level records only. They already require unique nonblank names, so they are the "genuine unordered mapping" the seed describes. Below the top level, preserve order exactly as the seed proposes.

### F3 · PARAM-1 has an unlisted entry: indicator parameters and captures · Hypothesis, needs a probe

`ledgr_indicator(params = )` admits a named list (`R/indicator.R:125-136`). Its fingerprint passes the values through `ledgr_stable_payload()` and canonical JSON (`R/indicator.R:308-310`). Named vectors survive the first step (`R/determinism.R:97-102`) and are sorted into lists by the second. Captured values take the same route (`R/determinism.R:151-171`). `series_fn` receives the parameters (`R/features-engine.R:217`).

- **Workflow.** A custom indicator with a weights vector.
- **Failure.** Two indicators with the same ID that differ only in named order, or vector against list, would share a fingerprint, feature-set hash and config hash. Run reuse and precomputed features could then return the other indicator's values.
- **Promise.** Feature identity distinguishes what was computed.

Not executed. No authorized command reaches it. This has the status Spike 1 review F4 had before it was confirmed. Neither the seed's Section 3 table nor the macro plan's trace list names this record. Probe it before synthesis and put it under the same value rule. Indicator admission also refuses Date today (`R/determinism.R:37`, `R/determinism.R:65-70`) while the seed admits Date for strategies. Use one value rule with stricter consumer checks, not two domains.

### F4 · Q1 · The domain is too wide in three places and silent about one removal

Taught usage is flat named lists of plain scalars. Every `params$` read in the vignettes is a top-level scalar, for example `vignettes/quickstart.qmd:85-87` and `vignettes/minimum-variance.qmd:215-228`. Every probe shape has at most two levels.

| Element | Seed | Response |
| --- | --- | --- |
| Integer against double, typed NA, NULL against absent, partial names, empty containers | Distinguish | Keep. One tag each. Retires the concession at `inst/design/contracts.md:2771-2773`. |
| Text and names | Transcode to UTF-8 before hashing and execution, refuse bytes and ambiguous input | Keep. The checks are vectorized. Unmarked non-ASCII text refuses under a C locale. ASCII always passes. |
| Factor | Admit with codes, levels and unused levels | **Drop.** No grid route produces one (`R/param-grid.R:128`, `R/param-grid.R:342-347`). Today a factor silently becomes character (`R/config-canonical-json.R:157-159`). Refuse with "use `as.character()`". Date then remains the only class a reader ever constructs. |
| Date | Admit whole days | Keep. Store as DATE. |
| Signed zero | Distinguish | **Choice 2.** |
| POSIXct | Refuse | **Choice 3.** |
| Nesting | Unlimited | **Choice 4.** |
| Named scalar feature parameter | Preserve the name | **Choice 5.** |

**Choice 2 · Signed zero.**
- **A · Distinguish (seed).** `c(-1, 0, 1) * -1` yields −0. A run with 0 and a run with −0 print identically and refuse each other with a mismatch nobody can see. Sign evidence must survive DuckDB and every comparator must use `num.eq = FALSE`.
- **B · Normalize −0 to +0 at admission.** The strategy never receives −0 from parameters, so `1 / params$x` gives `Inf`. Recorded equals executed. No storage or comparator burden.

I recommend B. Market data keeps its own sign handling in the snapshot hash (`R/snapshot-hash-sql.R:97-100`).

**Choice 3 · Timestamp parameters.** Today POSIXct is accepted and collapsed to text (`R/config-canonical-json.R:145-148`), so the seed's refusal removes an accepted input.
- **A · Refuse with a corrective message (seed).** Users pass UTC text and call `ledgr_utc()` in the strategy, the pattern already taught at `vignettes/execution-semantics.qmd:163`.
- **B · Admit whole-second UTC POSIXct.** Requires a time-zone attribute rule and a second class in the reader.

I recommend A, disclosed in NEWS as a removal.

**Choice 4 · Depth.**
- **A · Unlimited (seed).** `list(risk = list(limits = list(max = 1)))` works. Needs parent links, tree validation on hostile files and recursive writer and reader.
- **B · Two levels in v0.3.0.** A field holds an atomic vector or a flat list of atomic vectors. Deeper input refuses with its path. Keep a nullable parent column so widening later is not a format break.

I recommend B.

**Choice 5 · Named scalar feature parameters.** Feature arguments go to ledgr-owned constructors that need one scalar (`R/feature-parameters.R:128-135`, `R/feature-parameters.R:243-244`, `R/feature-parameters.R:290-293`).
- **A · Preserve the name (seed).** `c(window = 2L)` is stored with its label.
- **B · Strip names from scalar feature parameters at admission.** The feature record becomes a flat list of plain scalars, one row per field.

I recommend B. Strategy parameters keep names, since user code can read them.

With factor dropped and choices 2, 4 and 5 taken as recommended, the domain is not too expensive. Without them the cost sits where no workflow needs it.

### F5 · Q2 · One relation is enough, and the fingerprint check should carry the reader · Engineering

- The Spike 2 relation (`dev/spikes/native_persistence/projection.R:12-17`) with two ordinals, kind tags and typed value columns covers the recommended domain. Under choice 1A it keys on owner, role and field name.
- Store one fingerprint per parameter record. The reader rebuilds values, re-encodes them and compares before returning or promoting. The seed states this check. Make it the primary defence. Ordinary sweep rows have no parameter check on reopen today (`R/sweep-persistence.R:568-569`). Count bounds still come first.
- Build rows in bulk per sweep. The prototype built a data frame per field (`projection.R:5-19`) and prepared eight candidates in 4.988 ms against 0.197 ms (`dev/spikes/native_persistence/README.md:32-35`).
- Evidence still missing for this relation: named lists, typed NA, NULL, empty containers, Date, text and decimals such as 0.1 through DuckDB (`dev/spikes/native_persistence/README.md:65-67`).
- DuckDB list columns might cut row counts. I could not test them here. Do not adopt them without a probe.

### F6 · Q3 · Prefer native bytes, and replace readability with a named difference · Engineering

- **Why native.** Spike 3 found no JSON advantage. The stronger reason is absent from the seed: JSON number text is delegated to "the current yyjsonr surface" (`inst/design/contracts.md:2192-2195`) and was tested on one version. Eight binary64 bytes have no formatter.
- **One hash rule.** Three idioms exist today: a serialized string with an attribute (`R/config-hash.R:2`, `R/strategy-provenance.R:55`), `as.character()` then serialization (`R/walk-forward-identity.R:5`) and raw text (`R/rng.R:24`, `R/strategy-identity.R:41-43`). The Spike 3 probe confirms they disagree. SHA-256 over raw bytes everywhere is right.
- **Readable bytes.** The only practical need is "why do these two differ". Today the refusal says only that hashes differ (`R/run-registration.R:82-84`). Require the mismatch refusal to name the differing field paths. That serves the need better than readable hash input.
- **Independent JSON parsing.** No core need remains once three readers move. Instrument `meta_json` is already stored unparsed (`R/snapshot_adapters.R:216-218`). Fact provenance already has a list input (`R/availability-facts.R:1793-1794`). The engine error needs a typed outcome (`R/snapshot-hash-sql.R:50-61`).
- **Composition.** Not justified. One config hash per run and none per sweep (`dev/spikes/canonical_bytes/cost.md:28`). Keep the existing component fingerprints only because seeds and walk-forward keys read them.
- **Bind once.** The config carries value, JSON and hash for each parameter record (`R/backtest-config.R:289-294`). The new projection should bind each record once.
- **Layout.** The faster lengths-first variant changes bytes (`dev/spikes/canonical_bytes/serialization_notes.md:39-41`). Choose the layout before pinning examples. I treat that note as exploratory.
- **Scale.** The JSON helpers appear 170 times in 55 files under `R/`. These are source matches, not invocations.

### F7 · Q4 · Candidate seeds: one rule, no label, one version constant · Engineering plus **Choice 6**

**Today.** An ordinary sweep salts with the label and `identity_params` (`R/sweep.R:1319`). That value is the strategy row on one route (`R/param-grid.R:420`) and the full feature-and-strategy spec on another (`R/param-grid.R:276`). The label is a truncated JSON hash (`R/param-grid.R:144-146`, `R/param-grid.R:370-375`), a pasted pair (`R/param-grid.R:87`) or a user name (`R/param-grid.R:99-109`). Equal inputs therefore draw differently by route and by name. Walk-forward already uses hashes only (`R/walk-forward-identity.R:106-114`).

**Proposed derivation, both scopes.** Hash these fixed-width fields in order.

1. Domain text `ledgr.candidate_seed` and the rule version.
2. Scope: ordinary sweep or walk-forward.
3. Master seed as a signed 32-bit integer.
4. Walk-forward only: fold sequence and train or test role.
5. Strategy parameter fingerprint, 32 bytes.
6. Feature parameter fingerprint, 32 bytes.

Take the first four bytes of the SHA-256 as an unsigned integer held in doubles, then `mod 2147483647 + 1`. This replaces the six-chunk weighted sum at `R/rng.R:25-29`. It uses only integers and SHA-256, so it is platform independent.

**Choice 6 · Is the label a coordinate?**
- **A · No.** Same parameters and master seed give the same draws under any name or route. Renaming never moves trades. Two named candidates with identical parameters produce identical rows.
- **B · Yes (today).** A label can act as a replicate index. Renaming a candidate changes its trades, although the seed treats labels as presentation elsewhere.

I recommend A.

**Coordinates that must stay out.** Candidate row, strategy digest, cost, risk and snapshot. That keeps the walk-forward property at `inst/design/contracts.md:2652-2656` and extends it to ordinary sweeps. Compute both fingerprints from admitted values after normalization, so live, worker and reopened candidates agree.

**Versioning.**
- Ordinary sweeps have no derivation marker. Their `seed_contract` names the pulse rule (`R/rng.R:44-46`, `R/rng.R:137`, `R/sweep.R:691-692`). Add one integer `ledgr_candidate_seed_rule_version` for both scopes, recorded on the sweep parent, candidate provenance and session.
- Leave pulse rule 2 alone (`R/rng.R:42`). It does not change.
- The store fingerprint discovers constants by name pattern (`R/store-gate.R:4-5`). That pattern misses the walk-forward seed contract (`R/walk-forward-identity.R:2`), promotion v4 (`R/promotion-context.R:1`) and provenance v3 and reproduction key v3 (`R/experiment-store-schema.R:3-4`). The typed bindings in Section 7 should enumerate constants explicitly.

**Verifying replay.**
- Pin seed vectors computed outside the package.
- Show each coordinate moves the seed and that label and row do not.
- Run a stochastic strategy that reads `ctx$pulse_seed`. Sweep with one and several workers, save, copy, verify, reopen and promote. Fills and equity must match the live promotion on the same calendar.
- Repeat for a walk-forward test window on its own calendar.
- Unseeded candidates stay `NA` (`R/sweep.R:1316-1317`).
- NEWS states that the same master seed now gives different draws.

### F8 · Q5 · What is missing

1. **F3 probe.** Indicator parameters and captures.
2. **Sections 6 and 7 were never executed.** `inst/design/spike_protocol.md:14-18` allows design prose to cite only executed behaviour or contracts. No spike touched sealed facts, diagnostic details, completion or promotion records. Synthesis can bind Sections 3 to 5 and the parameter relation. Sections 6 and 7 should bind as direction until each has a probe.
3. **Sealed facts need a narrower rule than parameters.** Use typed columns for what ledgr interprets, such as source, knowledge and civil labels. Keep verbatim text for the rest. Put no nested value relation inside sealed tables. Fact provenance is built per row in R today (`R/availability-facts.R:1783-1808`), which the ingest coding style forbids, so typed columns also remove a loop. The snapshot hash already works on engine-native rows (`R/snapshot-hash-sql.R:75-108`). Its successor is a layout change at `R/snapshot-hash-sql.R:3-32` that changes every snapshot hash.
4. **Contracts the synthesis must also name.**
   - Durable bytes (`inst/design/contracts.md:2186-2201`).
   - Rectangular grids, which need a column-order sentence under choice 1 (`inst/design/contracts.md:971-975`).
   - Seed markers (`inst/design/contracts.md:2650-2664`).
   - Public `completion_json` (`inst/design/contracts.md:1056-1060`).
   - Macro rule 14 (`inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md:358`).
   - The walk-forward grid hash, which sorts row text (`R/walk-forward-identity.R:170-188`).
5. **What users will see break.** Record these in NEWS.
   - Every identity value changes, including derived run IDs.
   - Generated candidate labels change, so scripts selecting `strategy_<hex>` stop matching.
   - Bundle feature IDs carry a hash suffix of the arguments (`R/feature-parameters.R:283`). Those IDs are readable from a strategy (`inst/design/contracts.md:2784-2785`), so a strategy reading one by engine ID breaks.
   - Timestamp, factor and deeply nested parameters refuse.
   - Strategies receive normalized values.
   - All stores and the lake rebuild.
6. **Public columns.** Removing `params_json`, `completion_json` and `config_json` is a public change. The inspection RFC owns their replacement names. Settle those names before the cut that removes the columns, or users face two breaks.
7. **Performance.** No identity speed gate is warranted at 0.5 ms per run. All cost evidence is debug-on (`dev/spikes/canonical_bytes/review.md:26-28`). Measure once, debug off, on the integrated workloads: sweep save and reopen at 1,000 candidates (`R/sweep-persistence-schema.R:109-167`), publication after the per-pulse reconciliation writer (`R/fold-engine.R:59-89`) is removed, and file size.
8. **Refusals.** Every new refusal carries the field path and a correction. The `digest` import stays for SHA-256 (`DESCRIPTION:25`).

### F9 · Q5 · Split into three cuts · Engineering plus **Choice 7**

- **Cut A · Parameters, identity and seeds. Closes PARAM-1.**
  - One value rule at every entry, including indicators.
  - Native fingerprints, the seed rule and the parameter relation for runs and candidates.
  - Promotion audit on native values and the named-difference refusal.
  - Run parameters are in scope, since the stored config is read back from lossy text (`R/run-registration.R:16`, `R/run-registration.R:63`).
  - Existing ledgr-owned projections bind the new fingerprints. Other JSON stays, with one writer and one reader per field.
- **Cut B · Experiment-store records and results.** Completion, diagnostics, sweep and walk-forward records, promotion records, the two redundant copies and typed store bindings. The config projection moves to native bytes here.
- **Cut C · Snapshot.** Civil labels, provenance, family metadata, quarantine, the snapshot hash successor, external inputs and the engine error outcome. Then remove `yyjsonr` (`DESCRIPTION:29`).

Each cut is complete at its boundary and bumps its versions once. Start the Cut C probe alongside Cut A so its risk is known early.

**Choice 7 · If Cut C is not closed at format freeze.**
- **A · Hold the release.** One lake rebuild and no later snapshot format break.
- **B · Ship A and B.** `yyjsonr` stays for sealed-fact text as the recorded exception. A later snapshot change costs a second lake rebuild and a format break after release.

I recommend A.

## Answers to Section 9

| Question | Answer |
| --- | --- |
| Q1 | Too wide for factor, signed zero and unlimited nesting. Silent about removing timestamps. Text and name rules are sound. See F2 and F4. |
| Q2 | Yes. One element relation with a stored fingerprint that the reader re-encodes and compares. See F5. |
| Q3 | Yes, prefer native bytes. Replace readable bytes with refusals that name the differing fields. No JSON parser need remains in core. No new composition. See F6. |
| Q4 | One rule for both scopes over master seed, scope coordinates and the two parameter fingerprints. No label. One version constant. Replay verified through save, copy, reopen and promote. See F7. |
| Q5 | An indicator probe, execution evidence for Sections 6 and 7, a narrower sealed-fact rule, six more contract sites and three cuts. See F3, F8 and F9. |

## Verification limits

- I ran only the four authorized probes, once each, on one Windows host and one R version. I did not rerun the spike checkers, gutted paths or profiles.
- F1's omitted-ID case, F2 and F3 come from reading code. None was executed.
- I did not test DuckDB behaviour for negative zero, list columns or typed missing values.
- I did not test the proposed seed arithmetic or any byte layout.
- I read the snapshot, diagnostic and promotion writers only at the cited lines. Section 6's table was not checked field by field against the 45-column audit.
- Counts of source matches are from search, not from tracing calls.
- I did not consult external sources.
