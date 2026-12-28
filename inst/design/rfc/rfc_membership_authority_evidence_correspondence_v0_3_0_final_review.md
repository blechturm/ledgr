# Membership authority and evidence correspondence: final review

**Role** — RFC stage 8, final review · Type 1 (verification, not design).
**Reviewer** — clean-context Claude (Opus 5.5). I wrote none of the seeds,
the response or the synthesis.
**Date** — 2026-12-29.
**Under review** — [synthesis](rfc_membership_authority_evidence_correspondence_v0_3_0_synthesis.md)
at `c837ac8f` on `plan/release-v0.3.0`.
**Verdict** — **PASS_AFTER_PATCHES.** Six findings, all minor or editorial.
None reopens design.
**Provisional** — The release lead (Claude) drafted this review's brief,
not the maintainer. The review stays provisional until the maintainer has
reread brief and review together and accepted the framing.

## What I read and ran

Read:
- the synthesis, the response and its runner, checker, findings and CSV;
- seed v2, seed v1, the representation addendum, investigation A and the
  seed v2 runners and CSVs, all at `f357e3ad`;
- the WS3 placement probe findings and `summary_database_time.csv` at
  `f357e3ad`;
- Brief 3 at `57628104`, the release coordination note, and
  `maintainer_decisions_2026-12-29.md`;
- AGENTS.md and the `rfc_cycle.md` sections "Open questions vs future
  obligations", "Final review scope" and "Briefs";
- the Cut 43 timing protocol gates and workloads;
- every cited `R/` line in the integration worktree.

Ran, serially, on the approved install of `a6fe82d0`, debug on, scratch
outside the repository:
- `git` blob comparison: all 15 cited `R/` files are byte-identical in
  `a6fe82d0`, the integration worktree and `plan/release-v0.3.0`;
- [vectors.R](../../../dev/spikes/membership_axis/final_review/vectors.R):
  my own framing, hashed with `openssl::sha256` in R and with DuckDB 2.0.1
  `sha256(unhex(...))`;
- the response probe, baseline and gutted, directly through `probe.R`.

## Findings

**FR1 · minor · §3, "Earlier executed evidence covers the per-header
candidate".** This says more than the record shows. For layout P, seed v2's
`commitment.R` ran full comparisons, a point comparison at the last header,
and two kinds of digest damage (`commitment_4bbd890d_duckdb2.0.1.csv`, rows
`P list` and `P sum`). It ran no selective read and no empty selective read.
The test showing that a filter guard is elided while a UNION branch still
refuses ran on a scratch view, not on the decoder. MA3 does show the
selective and point requirements for the column by argument: every header
in scope gets its full prefix checked, through a branch that does not depend
on the output predicate. Witness 2 in §5 then owes the executed proof.
*Patch:* "Seed v2 executed the per-header candidate on full and point
comparisons and on damaged digests. The filter-versus-branch guard ran on a
scratch statement. Selective and empty-selective reads for the column are
owed by witness 2."

**FR2 · minor · §3, "about 21–24 ms versus 57–79 ms".** These figures come
from seed v2's prose. Its recorded CSVs give 20.93 and 21.79 ms (epoch) and
57.18 and 55.89 ms (column) on DuckDB 2.0.1 and 2.0.0. The upper bounds of
79 and 24 ms appear in no recorded file, and 55.89 ms falls below the quoted
range. The direction holds. *Patch:* quote the recorded values, or write
"seed v2 reports 21–24 versus 57–79 ms; its CSVs record 21–22 versus
56–57 ms."

**FR3 · minor, for the maintainer · routing of the commit-time check.**
The release coordination note proposes that Cut 69 (WS131, LDG-3457) carry
the commit-time axis comparison and Cut 64 (WS132, LDG-3458) the stored
commitment. The synthesis puts commit verification in Cut 64, because it
compares against the stored digest (MA3 "Commit", §5 witness 2). That is
consistent with A4. But it leaves Cut 69 with authority only, and the
equal-width write path stays open until Cut 64 lands. The synthesis does
not say this. *Patch:* one sentence in §6. It should say that commit
verification moves to Cut 64 / WS132, and that the maintainer or release
lead decides whether LDG-3457 is withdrawn or kept as an interim check
without storage.

**FR4 · minor · §3, "warrants a cut gate", and §5.4, "the applicable Cut 43
limits".** "Cut gate" can read as a new gate. The obligation in §5.4 is in
fact a qualification against Cut 43 limits that already exist, which is what
this review's check 9 asks for. "Applicable" also leaves open which of the
eight Cut 43 gates bind. Only the two absolute validation limits are named.
The 1.05 first-read ratio gates and the 1.00 s and 2.00 s point gates would
measure read-side hashing most directly. *Patch:* replace "warrants a cut
gate" with "is qualified against the retained Cut 43 limits (§5.4)". Then
either list the gates that bind, or say that all eight bind on the
registered cells.

**FR5 · editorial · §6 heading.** It puts dispositions, routing and one
future obligation (a vendor-priority feature needs its own Type 2 RFC) in
one list. "Open questions vs future obligations" says to keep these apart.
*Patch:* move the vendor-priority sentence under a "Future obligations
recorded" line.

**FR6 · editorial · citation precision.** Three citations land beside the
construct the sentence names, not on it:
- `diagnostic-decoder.R:274` is inside `mspans`; `dict` and `hx` are at
  280–286;
- `diagnostic-decoder.R:202` closes `hdr`; `aslot` is at 203;
- `availability-provider.R:68` is the function head; the locale-ordered
  `order()` the sentence describes is at 79–83.

Each claim still holds. *Patch:* retarget these three.

## Checks

| # | Check | Result | What I read or ran |
| --- | --- | --- | --- |
| 1 | R file:line citations | **Verified** (FR6 precision) | All 41 citations read in the integration `R/`, which equals `a6fe82d0`. The claims hold. Snapshot settle sorts headers by radix with no ambiguity check (availability-facts 1172–1184). Both R resolvers use locale `order()` (provider 79–83, prepared 59, 75). SQL ranks by `ROW_NUMBER() OVER (ORDER BY ...)` under connection defaults. The axis validator checks extent, orphan, order, sequence and closes only (decoder 470–521). DONE recovery replays without decoding, while INCOMPLETE decodes through `ledgr_run_completion_require_stop` (derived-state 49–90, run-finalize 129). Codec constant `3L`; schema `136L`; the codec is in the store-gate bindings; class `ledgr_store_rebuild_required` exists. |
| 2 | Links and anchors | **Verified** | The response, runner, CSV, findings, release note and Cut 43 protocol `#gates` all exist. All eight `contracts.md` anchors exist. The GitHub blobs at `f357e3ad` and `57628104` are on `origin`; their paths exist, and the slugs for Brief 3 and seed v2 §6 match their headings. |
| 3 | Numbers | **Verified** (FR2) | WS3: 18 appends, 0.2193 and 0.248 s. Seed v2: 0.64–0.72 and 0.97–1.14 s; 15 `ledgr_store_append` calls at 0.138 and 0.161 s; 22.35/34.82, 30.74/35.71 and 25.15/38.60 ms; 0.753 s and 912.5 MiB, sum 0.02 s and 405.1 MiB, counts 0.006 s and 384 MiB (3,000 × 2,500 = 7.5 M rows); 1.75 MiB = 7 extra 256 KiB blocks. Cut 43: 0.75 s and 1,536 MiB. Investigation A: six fixtures refuse, three are admitted. Gut: four rows, `BBB+AAA`. |
| 4 | Digest vectors | **Verified** | All five frames and digests reproduce, both in R (`openssl`) and in DuckDB `sha256`. The response probe baseline reproduced its observations byte for byte. The gut diverged exactly as stated: `verified`, 4 rows, `BBB+AAA`, empty point. |
| 5 | Maintainer decisions | **Verified** | A4: commit check plus a stored commitment, checked at every reconstruction, on the R view and on recovery. The maintainer left the representation open (decisions file, 2026-12-29), so a per-header column does not widen "per-epoch", and §6 returns the choice to him. The selective and point requirements are shown by argument, with executed proof owed by witness 2 (FR1). A6: rebuild, no migration, backfill or inference. One Cut 64 transition with WS126. Order-independent rule in MA1. Cost assessed under both layouts with full correctness kept. |
| 6 | Incremental publication cost | **Verified** | Column: zero extra appends, +0.3–1.3 ms inside the header append. Epoch: one extra append, 5.9–8.7 ms, about 1 % of a short book. Both fold into the existing commit statement, so neither adds a validation query. Read work is the own header versus the covering row plus successor. This matches seed v2 §6 and its publication CSV. |
| 7 | Nothing forbidden | **Verified** (FR4 wording) | Stored holds, a second fold and execution on read are rejected. No migration. No production change. The only gating reuses existing Cut 43 limits. |
| 8 | Owners and routes | **Verified** (FR3) | MA1 goes to Cut 69 (§5.1, §6). MA2–MA4 go to Cut 64 / WS132, with WS126 owning the marker, version set and fixtures (MA4). §5 witnesses 1–4 give closure evidence. |
| 9 | Read-cost risk qualified before freeze | **Verified** (FR4) | §5.4 asks for a bounded reduction plan and its working-set limit at the spec cut. It asks for measurement on the shared harness, on DuckDB 2.0.0 and on the qualification engine, against Cut 43 limits on the registered cells, which use a membership universe. If those bounds are missed, the result returns to the maintainer before the version freezes. |

The response's inputs are the right ones, and I checked that without relying
on the authors. Every cited file matches the build the probes ran on. I
reran the response probe and recomputed the vectors myself. Every figure the
synthesis uses traces to a committed CSV, with the one exception in FR2.

**Still needs the maintainer:** accept the framing of this brief and review;
dispose of the column-plus-list-digest combination and the proof boundary
(§6); decide LDG-3457's fate (FR3) and which Cut 43 gates bind (FR4).
