# Who owns a pulse

R/fold-loop.R lines below. E denotes setup, orchestration and return. The
[fold contract](../../../inst/design/contracts.md#contract-execution-fold-core)
and [event staging](../../../inst/design/contracts.md#contract-execution-event-staging)
govern. The single transaction calls run_loop (776-793,1150-1165).
Run Rscript --vanilla dev/audit/m1/stages.R for the lexical inventory.
It follows local helpers, including settle and the record growers. A
replacement assignment can look local to codetools. The table includes
manual tracing of environment fields, callback mutations and indexed
superassignments. A reference can be a write. No source test proposed.

| State, owner and initializer | Authority and derived views | Writers, readers and transfer rule | Normal stop |
| --- | --- | --- | --- |
| Fold cash, imported at 69,144 | cash, separate from virtual affordability and recorded reconciliation | P1 settle installs posted cash (300-335,358), P2 sizes, P3 plans only, P4 applies cash_delta by ordered scan (671), P5 checks plan and finiteness before state update (729-746) | Includes accepted P1 settlements, never the stopped plan |
| Fold FIFO and holdings, 143-146 | book lots and net_by_inst, pos indexed mirror, position_facts history, decision slice pos_start | P1 installs all together via carrier and records mv. P4 applies lots once, derives facts using fill axis, refreshes touched pos and fl$net_after from book (631-671). P1 values, P2-P3 read starting quantities, P5 reads updated quantities. Return at 1178 | Installed balances survive. A proposal is never a holding |
| Action plan, 112-116 | Entitled quantities and pending rights inside facts_state$plan, distinct from current holdings | E binds first boundary at 779. P4 binds next before fills even on skip (610). P1 post and quantity checks use holder of record, including sold holdings | No advance to next boundary on stopped pulse |
| Settlement capture, 116,160 | facts_state blocks, event_seq and movement anchors | P1 post/dispose calls capture, settle imports and records moved nets, advances sequence only on accepted events. P4 interleaves fill sequences, P5 updates nfc for capacity. Terminal merges by event_seq. R/fold-facts.R:82-153,197-244,267-316,328-380 | Accepted rows before stop retained, last phase net wins per cell even for net zero |
| Valuation owner, 94-97 | marks_state state, frozen set, affected exposure, xr. Derived full or held view, ctx_pos, facts_state axis/cx | P1 marks after posting, rereads on disposal, freezes or stops before equity (339-386). P2 reads decision marks and adds skip, stale or risk rows and stop. P3/P4 use view, P5 grosses at decision marks. No execution open substituted | P1 or P2 records stop details. No forward marking |
| Fold equity, 161-165 | eq typed columns and n_eq, last_fully_valued | P1 only (384-395), at decision before next fills. E returns used prefix for finalization (1168-1181). No publisher equity reconstruction | P1 excludes stop, P2/P3 include it |
| Declared state, 147-155,285-290 | strategy_state on aligned axis, defaults and field lookup derived | E aligns if pulses. P1 realigns on context change via facts_align (379-382), P2 proposes, P5 applies reset, patch or replacement after reconciliation (747-761), E returns view | Alignment can survive, no stopped proposal applied |
| Fold fill records, 166-176 | fl, nf, hd_fill_start/nfill, last_executed | P4 writes indexed rows and sequence, P5 checks capacity and reconciliation. Terminal reads nf and headers. fl$planned_position_after describes plan, net_after anchors actual book | Only prior successful P4/P5 fills |
| Fold rejections, 188-195 | rj, nrj, hd_nrej | P3 plans, P4 alone grows and records prices, reasons and unchanged positions (675-695). Terminal lays out before fills | P3 reconciliation stop does not publish proposed batch |
| Fold diagnostics, 126-138,177-207 | hd_*, szr, dr, xr plus above. pulse_notes is shared sizing scratch | P1-P3 header and stop paths. P2 sets intent and one-time notice, invokes sizing and decision helpers. P3 stop writes partial hd_recon and explicit decisions. P4 residual decisions. P5 complete reconciliation. Helpers 794-834. Terminal derives offsets, logical rows, holds, anchors and filter projection | Explicit stopped evidence. No synthetic decisions on P1 stop or scheduled skip |
| Progress and status, 140-142,156-165,207-210 | processed, n_done, full_run, status/reason, two clocks. live tracks exception location | P1 advances header even on stop. E increments processed after P5, P2/P3 increment on their stops. P1-P3 set INCOMPLETE. P4 advances execution clock only on fill. E sets full_run false at limit. Terminal uses n_done for layout | A limit after P5 publishes prefix without completion. Zero pulses drain and validate only |
| Publication, handler initialized 109-111 | Fold records remain authoritative, writer and sink own materialized evidence | 843-1149 inside transaction. parts <<- in add writes only loop_expand local scratch. Writes split at 65,536, including single wide pulse. Validate before transaction returns | Full stop writes completion. Exceptions unwind transaction, no partial fold commit |

## Review deltas

* No unowned economic write found. P1 settlement and P4 fills deliberately
  share balances. P1 equity precedes fills, P5 actual exposure uses updated
  holdings at decision marks. P5 n_committed is assigned but not read by
  publication. Sequence capacity checks and the control edge after P5
  actually protect the prefix. Do not remove the checks.
* Header corrections for a subsequent touched-file review only. At 401-406
  include ids_attr, ids_ok and quantity_digits in P2 reads. At 540 add
  **hd_recon** to P3 writes (579), remove pos from reads (uses v2$pos_start).
  At 705 add ids and ids_attr to P5 reads. P3 and P5 never publish both
  reconciliation forms for one pulse. No runtime change or new authority.
* R/fold-loop.R:1155-1164 attempts a separate exception diagnostic after
  rollback. R/backtest-runner.R:288-315 guards attempt status. Opening rows
  belong to the earlier transaction, and a failure after successful fold
  commit has different recovery semantics. Do not infer empty stores from FAILED.
* Installed debug witnesses in tests/testthat/test-valuation-and-terminal-outcomes.R:90-132
  (P1 day two, one counted and valued, P2 day two, two counted and valued),
  test-fold-core.R:422-455 (P3 one counted, no fill, versus P5 exception),
  713-805 (skips and sold entitlement), test-event-staging-and-parallel-sweeps.R:90-160
  and test-persistence-telemetry-and-recovery.R:38-102 passed.
  Cut 27's explicit_state/README.md showed P5-only copying up to 1.40x,
  hashed_frame/closeout.md documents the retained frame. Neither is a
  current-build benchmark. Keep the hashed loop and fold-owned buffers.
