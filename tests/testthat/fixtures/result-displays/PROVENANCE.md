# Result displays

Expected text of `print(bt)`, `summary(bt)` and
`summary(bt, what = "completion")`, compared line by line.

- **Content:** `displays.txt`. Each case starts with `@@ <name>`; the test
  that builds the run names the case. Runs, prices and seeds are in the
  tests.
- **Authority:** the maintainer's layouts and wording of 2026-12-31
  (Cut 72 amendment, LDG-3467 and LDG-3468), with WS12's stop sentences.
- **Review:** old and new text are listed in
  `dev/audit/ws136/expectation_changes.md`.
- **Update:** a change is a reviewed text difference with its authority.
  Never overwrite the file with current output to make a test pass.
