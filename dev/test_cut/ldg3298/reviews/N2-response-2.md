# N2 response to round 2

## Speed (target 8.3 -> 6.5 s)

Measured with one N2 R process at a time on a shared host. After round 2, N2's
23 fast blocks take 7.8 s in whole-file runs (8.3 s in the integrator's
census). The 6.5 s target is not reached. Changing an oracle, dropping a case
or adding a narrowing would be needed, and the brief forbids all three.

| Block | Census s | After | What was done |
| --- | --- | --- | --- |
| LTB-0134 (run-lifecycle) | 1.39 | about 1.1 in a suite run (1.3 to 1.4 alone, which includes building the fixture master) | Shared setup: the run reads a fresh copy of the shared tight_cash fixture and buys one A, instead of sealing its own compact bars through the data-first wrapper and reopening the snapshot. The tag assertions are unchanged, and the preview credits the same seven faults. Its remaining cost is the one durable run its claim needs. No other fast block detects LCL-0134, so the run cannot move. |
| LTB-0130 (current-format) | 1.24 | unchanged | Every store it creates or copies is a case (creation and repeated opens, copy, weakened check, second store, memory store, view, rewritten marker, replaced store, changed and dropped columns). Sharing would merge cases, and LCL-0130 has no other fast detector. |
| LTB-0131 (connections) | 1.22 | unchanged | The census counts the opens of snapshot creation, experiment and run, so it must build them itself. LCL-0131 has no other fast detector. |
| LTB-0260 (current-format) | 1.10 | unchanged | About 25 marker stores, each the input of one recorded cause, plus the create refusals and the gate/validator boundary merged in round 1. Each is an in-memory store of about 0.02 to 0.06 s; sharing them would mutate one store across causes. |
| LTB-0262 (current-format) | 1.03 | unchanged | Source scan, two current file stores for the ATTACH refusal (about 0.1 s each), and one legacy store shared by eight entries (already one store). A copied template saves about 0.05 s. Not done. |

The rest of N2's fast time is in blocks under 0.5 s, none of which builds a
durable run.

## Round-1 items closed

- Narrowings LCL-0034 and LCL-0531: the ledger notes now say "accepted by the
  maintainer, 2026-12-02" (rows test-schema.R:123, :141, :195 and
  test-strategy-sizing-evidence.R:460).
- R2-5 (LTB-0072 and LCL-0072): restored in round 1; the integrator's ledger
  now records LCL-0072 as declared. Nothing left for N2.
- R2-9 (LTB-1527's anchor): still open for the maintainer. No round-2 decision
  covers it, and N2 cannot settle it.

## Preview

Rerun for the block whose input changed (LTB-0134): clean runs and the seven
faults on test-persistence-run-lifecycle.R (outputs
`C:/Users/maxth/ledgr-wt/l98-out/N2/preview_r2/`). The detections are
unchanged, `dev/test_cut/ldg3298/preview/N2.csv` is regenerated with the
same content, and declarations are unchanged. All N2 files pass debug off;
test-persistence-run-lifecycle.R passes debug on. The claims index
regenerates clean.

## For the integrator

- N2's fast time stays about 1.3 s above its 6.5 s target, for the reasons in
  the table.
- The ws42_* helpers LTB-0407 calls are left for your suite-wide rename
  (decision 4).
