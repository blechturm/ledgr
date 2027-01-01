# Cut 43 gate: does the calibration of 2026-12-31 still apply?

Role: record, release lead, 2027-01-01. The independent statement that the
night 1 launch note asks for. It compares declarations; it accepts no limit
and authorizes no run.

**Answer: yes, for a gate run of `ebc9cb24a` against `1c07054f8`, if the
window capture on the evening shows the values listed at the end.**

## Method

Own script over three local files: the calibration's precheck and window
capture (2026-12-31) and the candidate's precheck (SHA-256
`56a8fcd6d120e7094752e0451223f39b9dc695ea6f3a95d460e242e2298e5312`). It
prints field names and equal or different, never a path, a host name or
anything about a store. WS3/WS9 had compared the same files separately; the
two results agree.

## Result

| Subject | Calibration against candidate precheck |
| --- | --- |
| R version, compiler, compiler settings, `Makevars` | equal |
| Installed packages | 174 of 174 equal |
| Loaded packages: version and location | 27 of 27 equal |
| Library that each of the eight required packages loads from | equal |
| Debug and thread variables | equal |
| Input registry (SHA-256) | equal |
| Input stores (path, size, modification time) | 12 of 12 entries equal |
| Host name, Git attribute rules | equal |
| Base arm `1c07054f8`: commit, trees, file counts | 16 of 16 entries equal |
| Ten measurement files (six harness, four protocol) | byte-equal to the copies frozen in the calibration |
| Windows | build 26300, last started on 2026-12-11, before the calibration |

Different, all by design:

- **Candidate arm.** The calibration compared the base build with itself.
  Now the arm is `ebc9cb24a`: commit, `R`, `inst`, `DESCRIPTION` and
  `NAMESPACE` trees and two file counts differ. `src` is equal. All recorded
  object ids match the repository.
- **Run labels:** label, output folder, attempt, checkout folder.
- **Shared mode against window.** The precheck was taken by day: processor
  mask `0xFFFFFF`, 24 DuckDB threads, plan Balanced. The calibration's own
  precheck has the same three values; its window capture has `0xFFFF`, 16
  threads and the High performance plan.

The raised dependency floors in `DESCRIPTION` change no installed version on
this host.

## Limits

- Stores are compared by path, size and modification time, not by content
  hash. The content evidence is WS3/WS9's untimed run on the candidate: the
  work labels of all ten cells equal the calibration's.
- The Windows build is read from the running system. The declaration does not
  record it.
- The five limits before the maintainer (compiled file, package loading inside
  timed processes, harness archives, moment of the capture, third check by
  hand) are not decided here.

## Needed on the evening

The window capture must show mask 65535, 16 DuckDB threads and otherwise the
precheck's values. The plan reads Balanced at that moment, because the runner
switches it afterwards; the harness samples the plan in every slot. Any other
difference, or a new candidate commit, voids this statement until it has been
compared again.
