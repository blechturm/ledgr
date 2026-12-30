# Cut 65 · preflight at the reviewed joint candidate

Role: record
Status: draft
Authority: [Decision 3](https://github.com/blechturm/ledgr/blob/a43e33477/dev/release/v0.3.0/maintainer_decisions_2026-12-30.md).
Waiting for update 59 and the lead's registration before product changes.

**Test coordination for LDG-3451, per update 54.** The [native inputs
topic](https://github.com/blechturm/ledgr/blob/1c07054f/tests/testthat/test-native-sweep-inputs.R#L312-L350)
also reads a failed-only sweep with trade retention. Its loop calls the
default trade export three times on live and reopened evidence. Each must
now warn. Please confirm the approved failed-only disposition also covers
adding explicit ledgr_sweep_trades_excluded assertions here. Preserve the
fixture, zero rows, identical live/reopened output and long-return checks.
No warning suppression. This does not block LDG-3450.

**Reproduction.** The [proposal witness](https://github.com/blechturm/ledgr/blob/58ca4dd38/dev/audit/m1/exports65.R)
on installed 1c07054f (fresh format 137, Windows R 4.6.1, DuckDB 2.0.1,
debug off, closure check passed) confirmed mixed default wide exports,
the stopped owner's sole pooled win, refused explicit access and missing
status silently becoming DONE. Filter and slice each saved 13 histories
and one trade instead of eight histories and zero trades. Moving one
owner's stored rows to absent row 77 silently lost five histories or the
only trade at open. Private synthetic stores only.

**Machine.** M1 uses light topic checks and isolated E: scratch until a
reservation. Please coordinate the retained-read measurement window
with M1 before close and combined qualification with WS136 where feasible.
No measurement during the WS132 correction or an exclusive booking.
Cut 64 integration remains required for reconciliation and closure.
