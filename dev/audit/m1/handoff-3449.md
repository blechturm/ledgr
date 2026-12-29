# M1 overnight checkpoint · LDG-3449 ready for combined qualification

Role: record
Status: draft
Authority: [Updates 55 and 56](https://github.com/blechturm/ledgr/blob/f76ce177f/dev/release/v0.3.0/messages.md)
and the [accepted Cut 64 proposal](https://github.com/blechturm/ledgr/blob/80151a712/dev/audit/m1/cut64.md).
Provisional technical review pending acceptance. No freeze or formal close.

**Lead action now.** Use candidate/v0.3.0-cut64 at
[7bdc7dc8ba1052624fc52b4d08b5dccd4d24d294](https://github.com/blechturm/ledgr/commit/7bdc7dc8ba1052624fc52b4d08b5dccd4d24d294).
Single direct child of the reviewed joint candidate 6a24b6bd. Published
without rewriting. M1 releases the machine and has no R job pending.
Please start combined qualification and the independent WS132 close.
M1 will run no R during exclusive timing. No M1 blocker or new decision.

## Independent review

Provisional operative brief, Type 1 — Does WS126 on the joint Cut 64
pin implement the accepted direction and preserve existing guarantees?
Independently challenge the inputs and evidence. Return NEEDS_TYPE_2
for design issues.

Independent reviewer reviewjoint, **PASS** for the WS126 technical
handoff on 7bdc7dc8b including [LDG-3448](handoff-3448.md). No material
finding. Checked actual merge, rate paths, Q1 and Q6, scoring failure
precedence, full-session count and key checks, compact alternative
evidence and retries. No new WS126 query, candidate loop or metric pass.
Independently reversed the two fixture insertions and position shifts.
All 5,054 old catalogue properties matched the common baseline after
version normalization. Only the six column and seven constraint properties
agreed in the [independent delta](https://github.com/blechturm/ledgr/blob/497f4c89/dev/audit/ws3_ws9/ws132_delta.md)
were added. The reviewer independently hashed 173 staged R, src,
DESCRIPTION and NAMESPACE files per build against all three Git pins
after line-ending normalization, no differences. Confirmed the logs
and witnesses below read-only. No second R campaign.

## Installed verification

Windows 11 x64, R 4.6.1 UCRT, ledgr 0.3.0, DBI 1.3.0, DuckDB 2.0.1.
Private libraries under E:/ledgr-tmp/M1-WS126. Use R CMD INSTALL
from each pin with separate library first and LEDGR_INTERNAL_DEBUG set
before loading. Checked closures with dev/audit/m1/common.R verify().
common136 = 9fbe68cba, joint136 = 6a24b6bd, joint137 = 7bdc7dc8b.
No original research stores.

- Before transition, both joint constructors still marked 136 but
  already using codec 4 produced 13 more properties than the 136
  reference (joint-red.log). After transition both matched the two
  independently amended fixtures exactly. Table, column, constraint
  and index counts are 46, 4428, 539 and 54. All 46 typed bindings
  compared. Only experiment_store_schema_version (136 to 137) and
  ledgr_diagnostic_codec_rule_version (3 to 4) changed from common136.
  The latter was already applied by WS132. The sole LDG-3449 R change
  is the experiment-store integer. Cut 68 cleanup preserved. Updated
  the split source test to keep older 136, future 138 and corrupt
  current 137 distinct.
- Debug on, testthat edition 3 installed topics (format137.log and
  rates137.log). **1,958 passed**, zero failures, errors, warnings or
  skips. This includes independent damage to membership evidence and
  persisted rates with the other evidence intact.

| Topic | Passed |
| --- | ---: |
| persistence-current-format | 507 |
| persistence-fold-evidence | 594 |
| snapshot-open-and-trust | 83 |
| state-reconstruction | 497 |
| verification-store-and-codebase-gates | 44 |
| persistence-completion-evidence | 150 |
| return-panels-and-retained-evidence | 83 |

Debug off, run the following with Rscript --vanilla from each source
root. Use private scratch paths. First common136 then joint137.

- [boundary.R](research/boundary.R) with the same fresh directory path
  on both calls. Genuine 136 embedded, closed copy, split run store
  and attachment all refused with ledgr_store_rebuild_required,
  cause older, recorded 136. Unchanged file hashes, no leaked attachment.
- [matrix.R](research/matrix.R) with record then compare and one fresh
  RDS path. All-DONE bars and declared sessions, seeded and unseeded,
  serial versus two workers. An initial harness comparison included
  elapsed engine time. Exclude only the three live duration fields from
  that comparison. Equal evidence on both builds including by-ID audit,
  closed copy, equity, roots, config, metric context, draws, panel,
  candidate key and saved order. Remove only independent creation and
  promotion timestamps for cross-build equality.
- [rates.R](research/rates.R) likewise with its own RDS. Separate seeded
  and unseeded mixed session-clock sweep and walk-forward comparison.
  Stopped volatility and Sharpe became missing and training state became
  withheld. Assert those differences before comparing all remaining
  records, including scores, run and session identities and promotion
  evidence. Same-store retry retained the original timestamp. This is
  not a stopped-case cross-product. Production edge and retry probes
  also confirmed missing, duplicate and mistyped rate refusal, unchanged
  panel and winner key under a modified alternative, selection conflict
  and exact retry. Local logs store136/137, common/joint-matrix2,
  common/joint-rates, joint-edge and joint-retry.

## Critical path and decisions

Combined debug suite, debug comparison, build and both checks are
lead-owned. Require independent WS132 close including the advisory
dispositions in update 56. Confirm WS126 close on the qualified pin.
After clean qualification and close review WS3/WS9 rebuilds stores.
Only after explicit lead handover may WS3/WS9 run the authorized single Cut 43 attempt under update 55.
Retain all host checks, power plan restoration, ten cells, eight pairs
and eight gates. Defer on any failed prerequisite. Invalid attempt or
miss goes to Max, no repeat. No third correction requested of M1.
[Cut 65 amendments](handoff-54.md) are ready. Reconcile only after
the numbered Cut 64 integration notice. No shared register edit.
