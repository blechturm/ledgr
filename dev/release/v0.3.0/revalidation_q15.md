# Revalidation of Cuts 63, 65 and 68 and of the WS11b list on the integrated candidate

Candidate `ebc9cb24a`, installed from the archive of
[qualification q15](qualification_q15.md). Runs of 2027-01-01, recorded by the
release lead on 2027-01-02. The package code has not changed since; `NEWS.md` has.

**Result: everything owed was checked. One line fails, on the wording of a refusal.**

| What was owed | Result |
| --- | --- |
| Cuts 63, 65 and 68, line by line: 149 statements ([map](revalidation_q15/map.md)) | 113 covered by existing tests and runs; 32 needed a new check; 4 belong elsewhere (three to WS12, one to the separate cost measurement) |
| The 32 new checks, debug on and off ([results](revalidation_q15/results.md)) | 31 pass, 1 fails, the same in both modes |
| Two of them against an earlier build, to show that the check can fail | Both fail there as expected, and pass on the candidate |
| M1's 11 witness scripts, debug on and off | 22 of 22 exit 0 |
| The six WS11b research tasks | All exit 0; against the trial on `a919d16d1` only timestamps and random sweep ids differ |
| The WS11b inventory of the public surface | Regenerated. 184 exported functions, unchanged. 109 registered methods instead of 107, all of them found by dispatch: candidates from a sweep review (Cut 63) and a print method for the corporate-action summary. Three more documented conditions. No unresolved help alias |

## The line that fails (68.47)

`ledgr_dsr()` on a sweep whose candidates are so similar that ledgr counts them
as one independent trial. The function refuses, which is right: the measure
needs at least two trials. The message says that `effective_trials` must be at
least 2, but the user never set that argument; ledgr derived it.

No wrong number is returned. WS11b had already observed this on the Cut 58
product, so no later cut introduced it. The disposition is the maintainer's.

## Limits

- The 32 new checks use the package's own synthetic test fixtures.
- The inventory ran without the private adapter, so its use of ledgr functions
  was not counted again. The private comparison exercises the adapter.
- The scripts in [revalidation_q15](revalidation_q15/) are the ones that ran.
  Only the home path was replaced by `<home>`, so they need it put back to run.
