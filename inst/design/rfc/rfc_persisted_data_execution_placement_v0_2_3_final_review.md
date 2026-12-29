# Persisted-data execution placement · final review

RFC stage 8 · Type 1 (verification, not design) · Claude (Fable 5.2), clean
context · 2026-12-29 · **PASS_AFTER_PATCHES**

Under review: the [synthesis](rfc_persisted_data_execution_placement_v0_2_3_synthesis.md)
(Codex) as committed at `6319abde`. I wrote none of the documents in this cycle.

**Provisional.** The maintainer authorized independent final verification on
2026-12-29 and supplied no brief text. The seed author (Claude) drafted this
review's brief. Under [Briefs](../rfc_cycle.md#briefs) the review stays
provisional until the maintainer has reread brief and review together and
accepted the framing. Two things for that reading. The brief listed seven
minimum checks; it named no expected conclusion. And I was started by the seed
author's session as a fresh agent: same model family as the seed author, no
shared working context beyond the brief and two maintainer messages passed
along as background. Whether that counts as an independent invocation is the
maintainer's call.

## What I read and ran

- All seven cycle files (seed v1, response, response review, seed v2, both
  rounds of maintainer decisions, focused review, dispositions), the
  synthesis, `AGENTS.md` and the five named sections of `rfc_cycle.md`.
- Every `R/` range the synthesis cites, in this worktree.
- The three probe findings, and the eight CSVs and two scripts the synthesis
  links.
- Every linked contract group, the two macro-plan anchors, the pipeline row,
  the rule-5 amendment section, both spike closeouts, investigations A and B.
- The synthesis brief, found outside the repository at
  `../ws3-ws9-env/briefs/c3_synthesis.md`. It is short, names its mode and
  enumerates no conclusions.
- Ran once: `Rscript --vanilla dev/spikes/persisted_data_placement/review_3_5/check.R <lib-4bbd890d> <tmp>`.
  Result: "Reproduced recorded observations and gut. Scope unchanged." All
  four CSVs matched; the gut changed only the interleaved row (9 to 18,
  TRUE to FALSE).

**Are the inputs the right inputs?** Checked independently of the authors:

- `git diff --stat 4bbd890d -- R` is empty. The cited source is the baseline.
- The installed library's `SOURCE_COMMIT.txt` reads `4bbd890dea8b...`; the
  checker printed the same commit, R 4.6.1, DuckDB 2.0.1, DBI 1.3.0.
- The second-round decision record matches the maintainer's own message as
  relayed to me (the Roaring sentence is word for word).

Not checked independently: the first-round decision record (written by the
seed author from the maintainer's text; I have only the record); the M1
branch behind the Cut 61 and Cut 62 sentences (compared with the focused
review P4 and seed v2 only); the seed and response probes (not rerun; their
CSVs were read).

## Findings

All are small document patches. None reopens design.

**FR1 · Low · Section 3 paraphrases the accepted Section 3.5 and loses force
twice.** The maintainer accepted seed v2 Section 3.5 "adopted as written".

- Synthesis line 190: "Account for writes, visibility, settings and
  interpretation through any connection." Accepted text (seed v2 lines
  199-200): "Show why relevant writes or changes in visibility, settings or
  interpretation cannot affect the result." "Account for" asks for less than
  a shown reason.
- Dropped from the accepted notes (seed v2 lines 218-221): "A handle, a
  successful detector or an earlier returned result confers no authority by
  itself" and "membership checks for review do not imply promotion's pair
  and draw checks".

Patch: restore the "Show why ... cannot affect the result" sentence, keeping
"through any connection". Add the two dropped sentences, or one line saying
seed v2 Section 3.5 as accepted governs where this section is shorter.

**FR2 · Low · Section 6B hardens a conditional decision.** Synthesis line
305: "Reject blanket exclusion and indiscriminate rewriting." Stage 6, B:
"No categorical exclusion without showing that narrower protections are
insufficient." The maintainer left exclusion open on a showing. The
synthesis closes it.

Patch: "Reject indiscriminate rewriting. Exclude shared instances
categorically only if narrower protections are shown insufficient."

**FR3 · Low · One range does not show what its sentence says.** Synthesis
lines 94-96: "Inspection and fold preparation re-sort tied IDs by locale
(... `R/availability-provider-prepared.R:54–71,566–574`)". Line 59 carries
the claim (`order()` without `method = "radix"`). Lines 566-574 are
`decision_view()` building the axis; the only sort there is
`ledgr_availability_stable_ids()`, which is radix
(`R/availability-provider.R:9–13`).

Patch: drop `,566–574` here, or move it to the next sentence as the place
where the strategy's axis is taken from the plan.

**FR4 · Informational · The header names a file that is not in the
repository.** Synthesis line 8: "drafted `c3_synthesis.md`". The brief lives
outside the checkout. Briefs are not durable artifacts, so no link is owed,
but the bare name reads as a repository file.

Patch: "drafted the synthesis brief (kept outside the repository)".

**FR5 · Low · Two items of seed v2 Sections 4 and 5 are not carried.**
Seed v2 line 239 routes the drawdown and total-return duplication (R kernel
and two SQL forms) to a parity review. Seed v2 lines 253-255 say each
measured lead "returns as an unnumbered proposal or a recorded decision to
keep the code". Section 7 of the synthesis keeps "measurement of
duplication, transfer and reader peaks" and names neither.

Patch: one sentence in Section 7 naming the drawdown and total-return parity
review as a retained lead and the return form of each lead.

**FR6 · Low · Seed v2 still says a decision is open (for the seed author).**
Seed v2 lines 13 and 271-275: "Next: one maintainer decision (Section 5a)"
and "One decision is open and blocks synthesis". The second round answered
it. The synthesis reflects the answer; seed v2 does not, so the two disagree
on their face.

Patch: a dated note in seed v2 that the Roaring question was answered on
2026-12-29 (Cut 42 is the sole contracted exception).

**Read and not flagged.** Section 2.1 adds "run" to the identity list.
Section 2.3 adds "distinctness" and "writes" to the Q3 list; Stage 6 covers
"any other setting-sensitive operation". Section 2.3 says "Bind the ordered
axis at commit and on read"; Section 6A leaves "the precise runtime binding"
to A's RFC, so the mechanism stays under review as decided. Two ranges
support their sentences indirectly and need no patch:
`R/fold-loop.R:431–460` (the strategy call, beside the header claim) and
`R/snapshot-hash-sql.R:458–477` (other hash queries the witness does not test).

## Citations opened (check 1)

| Range | Shows the claim |
| --- | --- |
| `backtest-runner.R:695–696`, `sweep.R:1805–1811`, `fold-engine.R:190–192` | Yes. Both call `ledgr_execute_fold()`. |
| `snapshot-hash-sql.R:289–311`, `snapshots-hash.R:57–73` | Yes. SQL block and section digests; R assembles the root. |
| `snapshot-native.R:5–19,116–128` | Yes. Private connection; `ledgr_fact_ids()` uses it. |
| `availability-provider.R:73–85,124–150` | Yes. Locale `order()`; `omitted_from_complete_set`. |
| `availability-facts.R:1172–1189` | Yes. Radix at admission. |
| `availability-provider-prepared.R:54–71` | Yes (line 59). `566–574`: see FR3. |
| `fold-loop.R:905–921`, `db-schema-current.R:483–490` | Yes. Header has `cells` and `holds` only; clean holds are not rows. |
| `diagnostic-decoder.R:227–244,470–498,634–675` | Yes. Validation (line 471) and hold producer (line 642) call the same `ledgr_diagnostic_axis_cte()`. |
| `diagnostic-decoder.R:449–468` | Yes. The anchor bound and its refusal. |
| `diagnostic-decoder.R:94–126,553–615` | Yes. State token has no settings; coverage and summary reread; explicit transaction blocks a hit. |
| `store-gate.R:240–266` | Yes. Roaring added before create or validate, other exclusions kept, failure closes the open. |
| `store-gate.R:129–201`, `snapshot-source.R:161–207` | Yes. Catalogue-qualified gate; read-only attach; only the owned alias is detached. |
| `rng.R:225–242`, `output-handler.R:75–93` | Yes. Seed or its absence restored; first error kept; interrupt re-raised. |
| `snapshot-hash-sql.R:150–183` | Yes. Witness, pins, `ledgr_snapshot_hash_engine_incompatible`. |
| `snapshots-seal.R:208–216`, `snapshot-verification.R:3–42,119–166`, `snapshots-list.R:197–205` | Yes. Entry after commit; rechecks before a hit; invalidation; forced verify. |
| `public-api.R:220–236`, `derived-state.R:22–33` | Yes. Rechecks inside the transaction, `force = TRUE`. |
| `backtest-handle.R:215–219`, `snapshot-source.R:138–143`, `backtest-results.R:1–12,1472–1482,1513–1517` | Yes. Two separate `run_id = ?` predicates; the requested label is stamped on every row. |
| `snapshot.R:54–74,110–124` | Yes. Gate at each acquisition and at registration. |
| `public-api.R:118–133` | Yes. `ledgr_db_init()` hands the raw connection to the caller. |
| `backtest-results.R:1–29,276–290` | Yes. `ORDER BY ts_utc` with no direction; R computes returns and `cummax` in that order. |

## Checks

| # | Check | Result |
| --- | --- | --- |
| 1 | Every R file:line citation | **Verified**, one range wrong for its sentence (FR3). |
| 2 | Every relative link and anchor | **Verified.** 14 contract anchors, 2 pipeline anchors, 2 macro-plan anchors, 2 `rfc_cycle.md` anchors, the rule-5 heading, and every linked file and directory exist. `c3_synthesis.md` is not a link and is not in the repository (FR4). |
| 3 | Every number | **Verified.** 54.3803234 and 48.2704294: `holds-4bbd890d.csv` row 11, sequence 2. Nine BBB calls, nine AAA records: rows 11-19. Four of nine prefixes: `prefix-4bbd890d.csv` rows 7-10. 18 rows, nine from `alpha`, same transaction: `transaction.csv` row 3. Warm and cold both wrong under nocase: `diagnostics.csv` rows 4-5. 18 appends and 18 marker reads: `summary_database_time.csv`, 12x90 first and warm run. 10,000 fetched, 180,000 retained: `fetch-4bbd890d.csv` row 5. Unequal widths, refusal and two sweep equities: `tie_4bbd890d.csv` rows 7, 12, 13. DESC and drawdown: `settings-4bbd890d.csv` row 3. Append timing stops before commit: `append.R:36–40`. The reduction weights by row number and reads one column: `retrieval.R:48–49`. |
| 4 | Each maintainer decision reflected | **Verified** for Q1-Q9, the Roaring exception (all five preserved properties are stated), A, and coordination. **Not faithful in two places:** Q7 wording (FR1) and B's conditional (FR2). |
| 5 | Nothing forbidden is authorized | **Verified.** Section 1 excludes production work, migration, redesign, a new execution path, a governance system, a ceremony and a gate. Section 5 changes no contract. Section 8 adds no ADR or register. |
| 6 | Sections 6-8: owner, route, trigger, closure evidence | **Verified** for both. Owner: WS3/WS9 preparation agent. Route: A to the authorized Type 2 RFC, B to a reviewed cut. Trigger: before the v0.3.0 product, identity and format freeze. Evidence: the focused review's R2 list is carried, including the retained substitution control for A and the tie-free books for B. Routing waits for acceptance, as R2 asked. |
| 7 | Rerun one checker | **Verified.** See above. |

Seed v2 against synthesis: consistent except FR5 and FR6.

## Still needs the maintainer

1. Acceptance of the framing of two agent-drafted briefs (synthesis and this
   review), and a decision on whether this review counts as independent.
2. Acceptance of the synthesis after FR1-FR5 are patched in place with a
   revision note. FR6 is the seed author's.
3. Nothing else from this review. No design question arose.
