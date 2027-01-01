# LDG-3463 terminal identity transition: independent Type 1 review

Reviewer: fresh Codex session (gpt-6.3-astra, high), not involved in the work, 2027-01-02,
00:07 to 00:14. Reviewed: `ea9957074..34027d357` on `fix/ws134-identity-transition`.
Maintainer acceptance is not part of this record.

**Release lead's own check, 00:15:** the record holds 25 entries; paths, old values and new values
equal `terminal_diff.csv` exactly. All 17 evidence files have the recorded SHA-256. Build
commit, compiled outputs and compiler in the record equal `build.json` (this covers minor
point 2 for the committed record). The reviewer's output of `witness.R` equals the committed
log in all 100 lines. The reviewer's fresh build in the accepted state shows no difference.
No file under `R/` or `src/`, no contract and no original reference changed.

**Minor points:** 1 and 2 need no change for this record. 3 (full Git history is needed)
goes into the certification playbook of Cut 74.

The report follows unchanged.

---

PASS

All 25 differences are explained. The shared target preserves exact comparison, and the accepted-state rehearsal passed independently. I found no release-blocking defect or reason to reopen the design. **Maintainer acceptance remains outstanding.**

## Review results

| Question | Answer | Evidence |
|---|---|---|
| 1. Attribution | All 25 paths have continuous old-to-new chains. Independently reproduced all six families. Normalized economics and schema match exactly. All 16 stages completed, 27 assertions passed, rollback counts were zero and recovery parity held. | `scratch/verify.py`, `scratch/spot.R`, `moves.csv:2–22`, `terminal_diagnostic.json:5–25,198–269` |
| 2. Target | Correct. Only the original pin and record supply target values. Evidence verifies the edits. The constructor checks the historical, HEAD and working pin blobs, exactly 25 distinct allowed paths, old values, new values and responsible commits. Both callers use the existing exact `identical()` comparison. | `check_terminal_record.R:1–50,55–128,200–206`, `terminal_release.R:528–549` |
| 3. Refusals | `witness.R` exited 0 and matched all 100 lines of `witness.log`. Independent mutations refused as detailed below. Actual child `--accept` exited 1 without changing the pin. | `scratch/witness.txt`, `scratch/attempts.py`, `scratch/attempts.txt`, `terminal_release.R:144` |
| 4. After acceptance | Fresh scratch build of the accepted rehearsal passed both normal commands, exit 0, both markers, zero differences. Adding a date and decision reference preserved the target. Pending normal mode exits 1, matching review mode exits 2 without a success marker. Accepted review mode exits 1. | `scratch/normal/terminal_diagnostic.json`, `scratch/dated.R`, `check_terminal_record.R:59–65,226–230`, `terminal_release.R:549–555` |
| 5. Reuse and size | One 74-line constructor follows the LDG-3363 pattern. Existing provenance, exact comparison, economic assertions and mutation checks remain. No migration framework or second release comparison. The witness harness replays the actual child expressions. | `git diff ea9957074..34027d357`, `check_terminal_record.R:130–182,207–225`, `witness.R:9–43` |
| 6. Unchanged | Base and reviewed Git contents are byte-identical for the pin, rebaseline and historical control. Their blob prefixes are `f2563a8c`, `9abe4da7`, `6155cb7e`. No package code, contract or stored-format change. | `git rev-parse`, `git hash-object`, binary comparison of `git show` at both commits, `git diff --stat` |

The operative scope is the widened requirement in `tickets.yml:30229`, confirmed by the maintainer’s message at lines 641–664.

## Independently reproduced identities

Straight arm, abbreviated SHA-256 values. Full values matched. I ran the old and new fixtures on installed `bdf950b9d`, then checked `e8287b3bd` and `1f6825de9` under R 4.6.1.

| Family | Paths | Reproduced old → new | Cause confirmed |
|---|---:|---|---|
| Strategy source | 4 | `42b0662cfe89` → `233c69d5b8c5` | LDG-3462, `32e1d8f13`, `getOption()` changed to `findRestart()` |
| Strategy parameters | 4 | `e38c4b72ccb6` → `8a45561fda07` | Cut 54, `b41c7aeea`, typed parameter fingerprints |
| Feature set | 4 | `0a88f6f723b5` → `ce8aa03ebd26` | Cut 55, `2b5a36fd6`, typed empty feature set |
| Risk chain | 4 | `71863d276abf` → `ce0aa2d6f312` | Cut 55, `2b5a36fd6`, typed default risk plan |
| Snapshot | 5 | `871b5668471f` → `f336f523b6fc` | Cut 57, `e8287b3bd`, snapshot rule 5 → 6 |
| Configuration | 4 | `9fcd4065b56a` → `91e2cec2297d` | Fixture edit and Cuts 52, 54, 55 and 57. Strategy key, parameter representation, typed plans and snapshot root. Feature-set hash is excluded. |

The same-R source comparison is established experimentally. On the pin build, changing the fixture moved only source and configuration identities. I also recomputed both configuration arms and compared all 140 input rows between Cut 57 and the integrated product code. They matched byte-for-byte.

## Refusal results

Independent scratch copies established the following.

- Changing an equity value in `expected.json` failed the original-blob check.
- Swapping the straight and interrupted configuration replacements, reversing responsible commits, or changing `family.log` failed in both checkers.
- Reordering two intact entries correctly preserved the target. The path-to-value mapping was unchanged.
- Changing equity, adding an output field, changing snapshot status, or replacing all five snapshot roots consistently failed both comparisons. A changed record commit failed provenance.
- The accepted rehearsal’s normal standalone checker also passed against its supplied original build.

## Findings

**No blocking findings.** Three minor points merit recording.

| Severity | Route and consequence | Remedy |
|---|---|---|
| Minor | `config_inputs.py:15` labels a separate `q15/lib` installation as the candidate without independently binding that installation to its commit. This weakens reproducibility of the historical input comparison. My independent recomputation closes the gap for this review. | Record the installation’s build provenance alongside future probes. |
| Minor | Changing `integrated_build.commit` in a scratch transition still produced a pending match. Descriptive metadata is trusted through review. The actual build and target checks remained effective, and the committed metadata matches definitive evidence. | Check descriptive metadata against the bound build and diagnostic during acceptance. |
| Minor | A shallow checkout lacking historical objects can fail `rev-parse` in the constructor, preventing qualification. It fails closed. | Document the history requirement for G9 and release checkouts. |

**Schema qualification.** The normalized payload schema is identical. The historical raw reader schema differs in two known places. Equity gained `run_id` under LDG-3436, and diagnostic JSON columns became typed list columns under `2d08ee697`. I reproduced both differences using the historical readers. The fixture checks equity IDs before removing them for parity (`terminal_release.R:329–345`). Neither change introduces an unexplained difference in the compared payload.

## Not checked

I did not repeat the full bisection, run the whole test suite, perform final two-clone certification or execute G9. The original December runtime version is supported by same-version reproduction rather than a contemporaneous runtime field in `expected.json`.

All review writes stayed in `scratch/`. No input was changed, committed or pushed.
