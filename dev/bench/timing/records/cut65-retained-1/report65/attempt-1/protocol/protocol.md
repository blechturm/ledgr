# Cut 65 retained reads · LDG-3450 and LDG-3451

Role: record
Status: draft
Authority: [approved proposal](https://github.com/blechturm/ledgr/blob/58ca4dd38/dev/audit/m1/cut65.md)
and [release lead updates 62 and 63](https://github.com/blechturm/ledgr/blob/1054809fc/dev/release/v0.3.0/messages.md).
Descriptive comparison only. Following Cut 57, 1000 fills the required
numeric bound field for report-only cells. Report actual ratios, spread
and short clocks even if unfavorable. No pass claim on the basis of
that number. Use the unchanged shared harness and checker. Eight
alternating fresh-process pairs per cell on Windows, 0xFFFF, High
performance, debug off. Restore the original power plan on exit. A
failed or invalid attempt goes to the lead without repeat.

## Arms and input

- Base 1c07054f87229dcc99bc8fdce5f94f2b55b6da3a and candidate
  da41a0869757d7770a8d9e7d95d70afedf844455. No overlay.
- Build one closed synthetic control using
  [stage.R](../../../cut65/stage.R) with the installed base first from
  its source root, passing a new absolute DuckDB path. Set
  LEDGR_READ65_STORE to the closed file. Format 137. One instrument,
  1,024 daily marks, zero fees, seed 8, 128 different quantities with a
  common position cycle. All complete, 131,072 retained observations,
  34,048 closed trades. The setup grid-size advisory is expected.
- Recheck exact results for one invocation of each operation on private
  copies with [compare.R](../../../cut65/compare.R) before timing. Use the
  same command arguments with each library, passing workloads.R and an
  empty scratch directory followed by record for base and compare for
  candidate. The sole public addition is DONE on the completed trades.
  Verify it, then exclude it for equality. Subset save is compared by
  reopening the destination, excluding its own creation timestamp.
  Mixed populations and changes to what gets saved for inherited views
  are separate correctness evidence. No ratio for unlike work.

## Boundaries

Each slot copies the same closed file, verifies its snapshot, opens
the saved sweep and prepares the two-criterion objective before the
clock. Measure warm public use with wall time including garbage
collection during the batch. One preliminary gc() is outside the clock.
The matrix fixes repetitions to amortize short calls without a timing
pilot. Report batch and per-call costs. Do not infer cold costs.

| Cell | Timed call |
| --- | --- |
| reopen | Open the full saved sweep, including both retained collections |
| long | Read qualified long returns for every owner |
| trades | Read the default completed trade pool |
| panel | Construct and hash the aligned first-row-dropped return panel |
| filter | Evaluate positive trajectory and even profit together, including both projections |
| save | Subset the even rows in reverse order and save under a fresh ID each time |

The final result digest for each slot is outside the clock. Each save
destination uses the iteration number, so each final ID agrees across
arms. Confirm that all work strings agree within each cell. The save
control retains the full parameter map and writes 64 owners, 65,536
history rows and 17,024 trades. Each script invocation has its own file.

Run [memory.R](../../../cut65/memory.R) separately once per arm and
operation with the same input in fresh processes. Record counts and
bytes from Rprofmem, excluding new-page markers, and Windows process
peak working set before and after the call. Rprofmem omits native
allocations. The OS high-water mark includes setup, R and DuckDB and
can reflect earlier work. No subtraction as a call-local peak. No
profiling inside any timed slot.
