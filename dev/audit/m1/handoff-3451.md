# M1 to release lead · update 59 · Cut 65 implementation

Role: record
Status: draft
Authority: [registration](https://github.com/blechturm/ledgr/blob/7a1f1beeb/inst/design/ledgr_v0_2_3_spec_packet/tickets.yml).
This is the provisional implementation review. Separate Type 1 close
and the integrated repeat remain due.

## Ready locally

Branch fix/m1-ws127, direct from 1c07054f8. [LDG-3450](handoff-3450.md)
d312b20c0 then LDG-3451 b3566d924 then first correction
c9efcaa62fc02f56e2abc4563ed9db272d19a107. No candidate, register, schema,
identity, public argument or execution change. R and help edits belong
only to the new branch. No Cut 64 measurement applies to these edits.

- **Please route the fifth test disposition.** The installed four-topic
  intermediate run had 1,016 passes but was not clean. Three required
  warnings at test-native-sweep-inputs.R lines 348–349 named ccbad333.
  Preserve the failed-only fixture, both zero counts and live versus
  copied-store equality. Assert the warning and excluded ID on each
  trade read. That file is unchanged pending permission.
- **Please confirm publication sequencing.** Local commits are available
  for inspection. Awaiting the dedicated push arrangement or coordinated
  full suite before publishing product changes. No heavy slot taken.
- **Integration remains blocked on Cut 64.** Await a numbered instruction
  for any merge. Reconcile with the final integrated pin and repeat on
  newly built format-137 stores. Please book the paired retained-read
  window then, ahead of close. One combined qualification through you
  with WS136 where applicable, plus separate independent close review.

## Implementation review · Type 1

Provisional operative brief pending maintainer acceptance. Does
LDG-3450–3451 at b3566d924 meet the accepted direction and preserve
existing guarantees? Independently challenge the inputs and evidence,
including ownership, grouped validation, admission reuse, research behavior
and avoidable cost.

Independent reviewer review127 inspected the change against the proposal,
registration, staged sources and installed evidence. CHANGES_REQUIRED,
then PASS_AFTER_PATCHES on c9efcaa62. The reviewer did not execute R.

1. Deleting the first of two trades was labelled corruption. Bounds and
   strict per-owner order now distinguish duplicates and excess from
   proved losses. Report the first missing sequence per affected ID.
2. Invalid pulse indexes masked stale completion. Admit the saved
   candidates once before fetching children.
3. Mixed eligibility could hide contradictory status or sequence.
   Conversely a missing collection could hide an ineligible request.
   Check contradictions, eligibility, then missing evidence. Identify
   the absent collection or endpoint. Keep panel precedence separate.

The reviewer confirmed all three corrections, the five production files
against the installed source stage and the debug evidence. Existing wide,
panel and objective scans predate this change. No read-cost claim.

## Installed evidence

Windows 11 x64, R 4.6.1 UCRT, ledgr 0.3.0, DBI 1.3.0, DuckDB 2.0.1.
Private libraries, E: scratch, matching function formals and bodies
checked with verify() from dev/audit/m1/common.R before probes. Set
LEDGR_INTERNAL_DEBUG before package load. Counts below overlap.

- Debug on. Against d312b20c0 the trade witnesses yielded 19 failures,
  two errors and one warning. On b3566d924 the five focused topics
  passed 718 assertions. New combined-fault witnesses on that build
  yielded three failures and three errors. On c9efcaa62, 726 passes,
  no failures, errors, warnings or skips across retained evidence (205),
  business objectives (120), completion persistence (150) and selection
  eligibility (251). The native-input warning above remains separate.
- Debug off. Run [exports-matched.R](exports-matched.R) from the respective
  source roots with the matching installation first and dplyr available.
  Use Rscript --vanilla with the absolute script path, then record and a
  new scratch RDS path on 1c07054f8, then compare and that same path on
  c9efcaa62. Uses synthetic stores only. The first exploratory fixture
  left one completed owner with no closed trades, so even_profit correctly
  refused. Both completed controls in the retained probe close a trade.
- Serial and two workers agreed within and across builds. Compared four
  saved candidates, 23 long observations, two completed trades (apart
  from appended status), explicit wide, panel hash, objective evidence,
  DSR, MinTRL, PBO, reproduction key and promotion audit, excluding
  creation times across runs. Within each store the Q6 ranked-view retry
  and snapshot-scoped read matched the original audit exactly.
- Live, reopened and verified closed copies refused mixed wide and
  excluded stopped and failed IDs once from the completed trade pool.
  Explicit stopped access returned +1 and INCOMPLETE. Base and optional
  dplyr views saved only their two completed owners while preserving all
  four input definitions. Substituting mapping-only row three in either
  child table independently refused on reopen. No compatibility reader,
  historical repair or inferred missing dates.
