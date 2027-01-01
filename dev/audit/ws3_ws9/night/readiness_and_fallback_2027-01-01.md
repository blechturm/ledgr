# Readiness and fallback report, 2027-01-01, 02:15

Role: WS3/WS9's input to the release lead and the maintainer. It answers
update 95 item 3, update 96 item 3 and the maintainer's request to assess
one extended exclusive window (January 1, 22:30, to January 2, 12:00). It
replaces the readiness table of 01:30 where the two differ. Nothing here is
authorized by it. Minutes are estimated unless marked (m) for measured.
"Candidate" is the retained product commit, which does not exist yet.

## Short answers

- **Both campaigns consecutively (A): not tonight.** Night 2 is not
  complete: two protocols are unregistered, two rows are pending, the three
  private rows have no real descriptors, the synthetic grids need a build
  pair that is not in place, and the public read, walk-forward and
  reconstruction drivers still name the stand-in build.
- **Night 1 plus part of night 2 (B): possible for three public rows**
  (reads, walk-forward with promotion, reconstruction peak), if you
  authorize moving their build pins to the candidate today and that change
  is confirmed. They took 10 minutes in the rehearsal against 65 booked.
- **Night 1 plus rehearsal (C): the private grid row** is the most useful
  addition, if its descriptors are ready by the evening. That is my work
  today and it comes after the night 1 steps.
- **The 07:00 cutoff is operational, not methodological.** No protocol
  names it. No code change is needed for B or C: the runner only refuses to
  *start* a row at or after 07:00, and a started row runs to its end.
  I recommend no runner change today.
- **Night 1 tonight is more credible than at 01:30.** The runner is
  corrected and confirmed, the verified-opening blocker is resolved and
  registered, and the labels agree on the stand-in. It now depends on the
  candidate, on one confirmation of the sheet and launch environment, and on
  the Schur repeat.
- **The memory record** is not ready and moves to the reserve night under
  your decision 2 of the thirty-third message.

## 1. Night 1 since 01:30

| Item | State |
| --- | --- |
| Runner corrections | Done, independently confirmed (`9e1553a27`) |
| Schur repeat, 22:00 to 22:30 | Sheet and launch line committed; dry run passed; opens by numbered update |
| Verified-opening pair | The registered content check refused the real private pair on identifiers that each store format generates in its own way. Corrected under your forty-eighth message, confirmed, registered again (`5117f2abc`). The eight real stores agree; a preflight takes 15 to 20 seconds (m) |
| Gate row inputs | On the stand-in `ac9083936` all ten cells run and carry the calibration record's labels; the existing stores open (m) |
| Version-comparison rows | New finding: the protocol refuses every slot unless five thread variables are set, and the runner does not set them. Both rows would have failed in their first slot. The launch now declares one environment for all rows. **Added 02:49: BLOCKED.** The sheet's independent confirmation found two defects in the registered protocol: it demands 24 DuckDB threads where the runner's processor mask gives 16 (every slot refused), and it names sidecars by process id (silent overwrite on reuse). A draft correction is prepared and exercised under the mask on both arms (8 of 8 cells, labels equal); changing the registered protocol needs the maintainer |
| Sheet without the memory record | Prepared (`night1_no_memory.csv`, 257 estimated, 514 maximum); goes to its confirmation with the launch environment |

Still to do after the candidate exists: install (3), rerun both label
checks on the candidate (10 to 15, and 10), dry run (1), then the go-ahead.
The verified-opening stores do not need the candidate: the protocol binds a
store by format, and the format is unchanged.

Five of the seven rows have still never run under the night runner. That
risk stays until the night itself.

## 2. The 07:00 cutoff

It is an implementation of the original overnight assumption (`night.R`,
"An overnight session belongs to the evening date; 07:00 through 21:59 is
closed"). No accepted protocol, threshold or calibration rule refers to it.
Your forty-fifth message left it unchanged for v0.3.0.

What it does: a launch is refused from 07:00 to 21:59, and no row is
started at or after 07:00. A row that started before 07:00 runs to its end
or to its own time limit. The runner does not check whether a row fits.

Existing mechanism, no code change: launch at 22:30 and order the rows so
that everything starts before 07:00. Night 1 ends at about 02:47 on its
estimates, which leaves more than four hours in which further rows can
start. The noon limit then only has to cover the last row in progress.
This is enough for B and C below.

It is not enough for a full night 2 after night 1: 591 estimated minutes
would have rows starting after 07:00, and those would be skipped (not
failed) and left for another window.

If you want a deadline instead, the smallest change is one option
`--until=<local time>` that replaces the computed 07:00 for that launch
only. The launch itself must still fall into the open hours, the deadline
must lie after the launch and at most 14 hours later, and without the
option nothing changes. About 8 lines in `night.R` and three dry-run
self-test cases; the cutoff logic is fully covered by the dry-run self-test.
Cost: one implementation session, one confirmation, about one hour. But the
Schur repeat must run on the confirmed runner, so the change would have to
be confirmed before 21:20 and would put today's two first priorities behind
a third runner confirmation. I advise against it today.

## 3. Rows by readiness

| Row | Night | Booked | State |
| --- | --- | ---: | --- |
| `cut43_gate` | 1 | 70 | Awaiting the candidate. 71.5 (m) at the calibration |
| `schur_fold` | 1 | 12 | Awaiting the candidate and tonight's repeat |
| `verified_open_calibration` | 1 | 27 | Qualified and executable (comparator on both arms); never run |
| `verified_open_comparison` | 1 | 27 | Awaiting the candidate; never run |
| `verified_open_v2` | 1 | 8 | Awaiting the candidate. 1.9 (m) |
| `b_aa` | 1 | 26 | Awaiting the candidate; never run in the harness |
| `b_compare` | 1 | 87 | Awaiting the candidate; never run in the harness |
| `h1_record` | 1 | 45 | Awaiting substantive qualification: installs with the private adapter, input builds for both arms, state files, qualification commands, registration, night row. Reserve night |
| `reads` | 2 | 25 | Awaiting a qualification step: the driver's build pins and manifest digests name the stand-in; moving them is separate authorized work. 7.8 (m) |
| `walk_forward` | 2 | 20 | As `reads`. 1.2 (m) |
| `reconstruction_peak` | 2 | 20 | As `reads`; the second, realistic size is also owed. 0.8 (m) |
| `short_book_split` | 2 | 30 | Awaiting registration of its protocol and its independent qualification; never run |
| `synthetic_grids` | 2 | 94 | Awaiting the qualified Cut 56 build pair on the candidate and protocol registration |
| `synthetic_grids_remaining` | 2 | 4 | Pending: private profile inputs |
| `sampler_neutrality` | 2 | 2 | Pending: observer and unsampled range |
| `reads_private` | 2 | 15 | Awaiting private input preparation (descriptors) and rehearsal |
| `walk_forward_private` | 2 | 10 | As above |
| `sharadar_grids` | 2 | 114 | As above; the large slots against the 30-minute inner limit are unpriced |

No row waits only for a scheduling decision.

## 4. The three scenarios for 22:30 to 12:00

The two campaigns do not depend on each other's results. Both bind to the
candidate: a night 1 result that leads to a product change voids whatever
was measured on that candidate afterwards. Running on consecutively spends
only host time that is otherwise idle.

| | A: both campaigns | B: night 1, then public night 2 rows | C: night 1, then rehearsal |
| --- | --- | --- | --- |
| What runs after night 1 | All of night 2 | `reads`, `walk_forward`, `reconstruction_peak`, binding | `sharadar_grids` on real inputs, rehearsal |
| Ready tonight | No (section 3) | Only if the pin move is authorized this morning, done and confirmed after the candidate exists: one session, one confirmation, my reruns; 2 to 3 hours elapsed | Only if I write the preparation script and the two grid descriptors today: 2 to 3 hours of my own work, after the night 1 steps |
| Start and expected end | not applicable | 22:30 to 03:52 on estimates; earlier if the three rows repeat their rehearsal times | 22:30 to about 04:40 on estimates (114 for the grid row, never measured) |
| Conservative end | not applicable | Night 1 at its maxima ends 07:04; then nothing further starts. Otherwise the last row to start before 07:00 ends by 07:50 | The grid row started just before 07:00 and stopped at its maximum: 10:48 |
| Unpriced risks | not applicable | First run of five night 1 rows; the version-comparison rows (128 and 48 slots) | The same, plus the large private slots; a slot over 30 minutes is stopped and then tells us the one-token timeout correction is needed |
| Exclusive time saved | not applicable | 65 booked minutes of night 2 (10 measured) | The separate private rehearsal window, 2 to 4 hours, and a priced night 2 |
| Left for a later window | not applicable | Night 2 without those three rows: 269 booked, plus 32 of accepted additions | All of night 2, but priced |
| Splitting harm | not applicable | None found: the three rows have their own inputs, manifests and checks; no pair, calibration or memory comparison spans them and the private rows | None: rehearsal records sit in their own report folder |

B and C can be combined: night 1, the three public rows, then the private
grid rehearsal, about 436 estimated minutes, ending near 05:45.

Short books, synthetic grids, the sampler row and the private reads and
walk-forward rows cannot be made ready today without displacing night 1.

## 5. Unattended execution and the transition

- One PowerShell window, one pasted line: the declared environment, then
  the runner call for night 1, then the runner call for the second sheet.
  Two launches, two sheets, two report folders; no wrapper file and no
  runner change. The second call starts when the first has ended, if that is
  before 07:00.
- Inside a launch a failed row stops only its own campaign; other rows go
  on. A failed host check ends the launch and restores the plan. Nothing is
  retried. Nothing needs a decision at night.
- The runner exits 0 when rows failed and 2 only when the host check or the
  preflight failed. So the second launch can be made conditional on a
  healthy host, not on night 1's results.

Decisions that can be settled beforehand:

1. The go-ahead for night 1 (after the Schur repeat, as you said).
2. Whether the second launch runs at all, and with which rows, each named
   as binding or rehearsal in advance. A row cannot change status
   afterwards.
3. Whether the second launch should run regardless of night 1's row
   results (my recommendation: yes; they are independent) or only if the
   first launch's host checks held.
4. For B: the authorization to move the three public drivers' build pins to
   the candidate, with one implementation round and one confirmation.
5. For C: real private inputs for the confirmed private drivers in a
   rehearsal, aggregates only, as already ruled.

## 6. Fallback if night 1 cannot start tonight

Every item is an exclusive period under the usual host procedure.
Minutes: expected / maximum.

| | Work | Prerequisites | Minutes | Status of the result | Unlocks | You must authorize |
| --- | --- | --- | --- | --- | --- | --- |
| c | The five night 1 rows that never ran under the runner, on the stand-in: gate, verified-opening pair, both version-comparison rows | None beyond today's work | 237 / 474 | Rehearsal. I would record completion, verdict class, slot counts, wall time and the guard line, and leave ratios unread, so that no binding result is previewed | Removes the largest remaining risk of night 1 and prices 237 of its 257 minutes | One window; the reading rule |
| a1 | Private grid row on real inputs | Preparation script and two descriptors (2 to 3 hours, mine) | 114 / 228 | Rehearsal | Prices the longest night 2 row and the 30-minute limit | One window; real private inputs, aggregates only |
| a2 | Private reads and walk-forward rows | Their descriptors (2 to 3 further hours) | 25 / 50 | Rehearsal | First real run of both | As a1 |
| b1, b2 | Memory record: input build, one per arm | Installs with the two private adapter packages; b2 needs the candidate. The build script sets affinity itself | not measured; book 30 each | Preparation of an input | One item of the memory record's list per arm | A slot in which a script outside the runner sets affinity |
| b3 | Memory record: three sustained controls | In place | book 15 | Qualification of the observer on that day | One further item | A 15-minute slot, one attempt |

The memory record's slots do not make the record ready by themselves: its
state files, qualification commands and night row are still to be written
and confirmed.

## 7. Night 2 preparation: what must move to the candidate

Added 02:35. None of this is started; every item changes a confirmed or
draft file and needs its authorization, one implementation round and one
confirmation. "Stand-in" is `5bec69a3e7e5846789bbb221d46d12dae865450d`.

Build pins, public driver set (`night/measure/`), nine literals of the
stand-in commit:

| File | Lines | What the literal does |
| --- | --- | --- |
| `reads.R` | 8 | the build the driver accepts as installed |
| `reads.R` | 79, 187 | the build written into each manifest and observation |
| `reads.R` | 124, 152 | the build the checks require in a record |
| `read-counts.R` | 48 | as above, in the counts check |
| `reconstruction-peak.R` | 19 | as above, in the reconstruction check |
| `walk-forward.R` | 41, 128 | required in the check; written into the record |

Private set (`night/measure_private/`, frozen at `2ff9c5a20`): `reads.R`
takes the commit from the launch and only defaults to the stand-in (line 6),
so the private reads and walk-forward rows need no edit.
`reconstruction-peak.R` line 19 carries the literal, but no private
reconstruction row is on either sheet.

Manifest digests: none is hard-coded. The six read manifests, their digests
and the independent answers are produced inside the `reads` row by its build
commands, and `reads_inventory.R` checks them before they are used. They
regenerate when the row runs on the candidate. What has to be redone by hand
is the qualification that rests on them: one shared-mode trial of the three
rows on the candidate (reads 108 commands, walk-forward 5, reconstruction
8; 10 minutes measured) and the morning replay of each published
observation in check mode.

Also bound to the stand-in:

| File | What |
| --- | --- |
| `protocol_draft/ws3-short-split-1/workloads.R` lines 29, 30, 39 and `protocol.md` lines 5, 6 | the list of qualified builds (v0.2.2 and the stand-in) |
| `protocol_draft/ws3-assembly-1/workloads.R` lines 22, 23 | the build map (Cut 56 base, "replacement" = the stand-in) |
| the same file, lines 53, 54 | expected tree ids of `R`, `src`, `DESCRIPTION` and `NAMESPACE` per build |
| the same file, lines 100 to 103 | expected root and engine digests per arm |

The two protocol registrations that remain:

| Protocol | For the row | Prerequisites |
| --- | --- | --- |
| `ws3-short-split-1` | `short_book_split` | The candidate named as qualified build in its two files; its independent qualification; then the four files copied unchanged to `dev/bench/timing/protocols/` and one confirmation. The launch needs `short-base-library` (the v0.2.2 install) and the same environment as night 1 |
| `ws3-assembly-1` | `synthetic_grids` (its paired assembly part) | The candidate as the replacement build with its four tree ids and its expected root and engine digests, which only exist after a provisioned install of the candidate; the Cut 56 base and candidate installs and their dependency library; the pre-window archive check per build; then registration and one confirmation |

Carried over from today: the binding private grid row should run under the
same launch environment as its rehearsal, so that the rehearsal's prices
transfer.

Added 02:49, from the sheet confirmation's two findings on
`ws3-integrated-1` (24 DuckDB threads demanded where the night's mask gives
16; evidence files named by process id). The same patterns in the night 2
drafts, found by search, not changed:

| Draft | Defect | Effect at night |
| --- | --- | --- |
| `ws3-short-split-1/workloads.R` line 42 (value observed at line 127) | requires `default_threads == 24` | `short_book_split` refused under the mask |
| `ws3-short-split-1/workloads.R` line 5 | pins the SHA-256 of the draft `ws3-integrated-1/workloads.R` as its helper file | refuses once that draft changes (it changed today); the pin moves with the requalification |
| `ws3-assembly-1/workloads.R` line 231 | sidecar `slot_<process id>.csv`, no existence check | a reused process id silently overwrites a slot's sidecar in `synthetic_grids`' assembly part |

`ws3-short-split-1` also names its output by process id (line 117) but
refuses an existing file, and its manifest step requires distinct process
ids, so a reuse stops the row instead of losing evidence.

## 8. What I do today, in order

1. Candidate steps for night 1 as soon as the commit exists; the sheet and
   its launch environment to confirmation before that.
2. The Schur repeat: dry run on the quiet host from 21:20, launch at 22:00
   on the numbered update.
3. Only then, if you choose B: the pin move (needs your authorization and
   a Codex slot). If you choose C: the grid descriptors.
