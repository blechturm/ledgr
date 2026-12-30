# Cut 73 independent cut review (WS137, LDG-3469 and LDG-3470)

Role: record
Reviewer: independent clean-context Claude reviewer, did not draft the proposal. Read only; nothing was run.

## Operative brief (quoted)

> **Type 1:** Does every accepted requirement for the measured floor have an owner in this proposal, and are its inputs right? [...] Check that each of these has an owner and a witness that can fail: exact versions and sources; install into a clean library; fail on any installed difference; an unavailable source reported as unavailable and blocking, never substituted; the plain check and README cold start on the restored library; Ubuntu with R 4.6.0; the local Windows proof; the `check_only` set; floors written to `DESCRIPTION`; integration and qualification before freeze.
> **Then Type 2:** Are the grouping (two tickets), the restore design [...], the two failure witnesses as designed, the sequencing against the freeze, and the review points appropriate? Challenge from concrete evidence.

## Verdicts

- **Type 1: PASS_AFTER_PATCHES.** Every listed requirement has an owner. The measured inputs in section 2 are true as stated. Two ownership gaps about which archive and which commit the evidence covers need one sentence each (F1, F2).
- **Type 2: PASS_AFTER_PATCHES.** Two tickets, one `--restore` mode and the freeze order are appropriate. One maintainer decision is missing (F3). The rest is advisory.

## Inputs checked (all true)

- The builder resolves from the dated index and the root `DESCRIPTION` (`M4/build_library.R:39-93`). It writes the manifest and coherence CSV to the `--manifest` path and its folder (`:33-34,129-130`). It installs by name from the snapshot, using Windows binaries where usable (`:150-185`). It rewrites the manifest with `installed_type` (`:187-188`). It stops on a missing or different version (`:189-191`). It never reads `source_url`. `--manifest` is an output path. Without `--snapshot` it stops before writing (`:36`).
- `verify.R` checks membership and versions only: missing, wrong version, extra (ledgr exempt) (`M4/verify.R:28-53`).
- The runner probes the library paths, installs ledgr **from the checkout**, checks the tarball and runs the README check (`M4/run_floor_checks.R:51-63`). The README check also installs ledgr from the checkout (`tools/check-readme-example.R:38-41`).
- The manifest has 108 rows, 90 `check_only`, and a stale `yyjsonr` row at line 9. It has six columns because the last install added `installed_type`. `coherence.csv` has 216 rows.
- `DESCRIPTION:21-30` has six unversioned hard dependencies. The six proposed floors (`M4/proposed_description_floors.md:8-26`) are unapplied. `DESCRIPTION` and the floor tooling are identical at `1c07054f8`, `8459f56b0` and the integration HEAD `5bec69a3e`.

## Findings

**F1. The runner tests the checkout, not the archive (blocks registration).**
Evidence: `run_floor_checks.R:54-56` and `check-readme-example.R:38-41` install ledgr from `--root`. Only step 2 uses the tarball (`:57-59`). The fifth message requires checks "adapted to consume the certified archive" (`maintainer_decisions_2026-12-30.md:388`). `ws13_design.md:22` (correction 3) gives that adaptation to certification. The proposal says "as written" (`cut73_proposal.md:41`) and "on ... the integrated candidate archive" (`:69`). The runner records HEAD and the tarball hash (`:69-73`) but never compares them. So two of three steps can pass on bytes the archive does not contain.
Patch, after the first sentence of section 5: "`--root` must be a clean checkout (`git status --porcelain` empty) whose HEAD is the commit the archive was built from. The qualification record states both and their equality. Adapting the runner and the README check to install from the archive is correction 3 and belongs to the certification cut, not here." Add "at the archive's source commit" to LDG-3470's first acceptance line.

**F2. Which later candidate the evidence covers is not declared (blocks registration).**
Evidence: `cut73_proposal.md:77` says only "A later dependency change invalidates this evidence." Procedure step 2 still edits `DESCRIPTION` when the candidate is prepared, and step 6 is the Windows floor proof in the candidate procedure (`rfc_..._v0_3_0_maintainer_decisions.md:368,372`). Under D5, local evidence crosses commits only with an owner, a declared invalidation set and a disposition at close (`rfc_..._v0_2_3_synthesis.md:146-154`).
Patch, in section 6 item 4: "This evidence discharges T6. On the final candidate, procedure step 6 reruns restore, verify and the runner on Windows against the same manifest, and G3 covers Ubuntu (Part B). No cross-commit reuse is claimed." If the maintainer prefers D5 reuse instead, the proposal must declare the full D5 set.

**F3. Section 10 does not say what happens when the measured floor rises (blocks registration).**
Evidence: decision 1 covers only "if the refreshed graph qualifies" (`cut73_proposal.md:106`). Section 4 stops only when a raised floor needs a product or test change (`:48`). Neither covers this case: the 2026-10-24 graph fails to build or check on Ubuntu R 4.6.0 or on Windows, or the new search lands on a later snapshot, with no product change needed. The builder's coherence check also hardcodes `r_floor <- "4.6.0"` (`build_library.R:37`).
Patch: add decision 4. "If the historical snapshot cannot qualify, (a) the agent moves to the earliest later snapshot that qualifies, raises the affected floors and reports them at close, or (b) the agent stops and returns the failing package and log before changing any floor." Add to decision 2: "Raising R also changes `r_floor` in `build_library.R`."

**F4. The restore rationale rests on the weaker sentence (advisory).**
The unchanged builder, with a scratch `--manifest`, a diff against the committed CSV and `verify.R`, already meets "fails if any installed version differs". It also cannot substitute current versions, because its repository is fixed to the snapshot (`build_library.R:39,166-184`). LDG-3462 used exactly that route (`dev/audit/ws134/floor_witness/README.md:5-6`). A failed fetch already exits nonzero at `:191`. So "unavailable" versus a generic failure is a matter of labels, and it does not decide the question. Two things do. D4 says "G3 installs that manifest" (`synthesis:138-139`). Correction 2 says "the committed manifest is a read-only input, its versions are installed ... from the recorded sources" (`ws13_design.md:21`). The builder installs a re-resolution, and on Windows it uses binaries the manifest does not record. Hosted nightly G3 (Part B) needs the same consumer. So `--restore` is the smallest change that meets these sentences.
Patch: cite those two sentences in section 2. In restore mode, refuse `--snapshot` and `--resolve-only`, and never write.

**F5. The unavailable witness checks "no replacement" and "checks blocked" by log reading only (advisory).**
The library check is good: the package and version stay in the index, and `FLOOR_UNAVAILABLE` must name the row. But no command can fail if a replacement was installed. "Checks blocked" is a procedure step in Part A, because no driver chains restore and the checks.
Patch to the `ubuntu/unavailable` row: "Make the 404 by pointing the row at a file that does not exist on the same host, and record the HTTP status. Then run `verify.R` on the refused library: `VERIFY_FAIL` with every row `missing` and no package installed." The wrong-version witness can fail for the right reason and cannot pass vacuously, because it requires `differences=1` and the cpp11 row. Record the URL that cpp11 0.5.4 came from.

**F6. Extra files and stale neighbours (advisory).**
The proposal regenerates `manifest.csv` and `coherence.csv` in place (`cut73_proposal.md:39`). But it adds `cut73_snapshot_search.csv` beside the historical `snapshot_search.csv`. It keeps `closeout.md` and `proposed_description_floors.md` (`:41`), which then describe a manifest that is no longer beside them. They still list `yyjsonr` (`closeout.md:22`; `proposed_description_floors.md:22`). The location of the "release evidence bundle `cut73/<sha>/`" (`:62`) is undefined in Part A. `M4/cut73_close_review.md` breaks the precedent of `dev/audit/ws13x/close_review.md` (`tickets.yml:14753,14761`).
Patch: overwrite `snapshot_search.csv` in place, because Git keeps the old one. Add a one-line status header to `closeout.md` and `proposed_description_floors.md` that points to `cut73_qualification.md`. Name the evidence location, or keep raw logs local and cite their hashes. Put the close review beside this review or under `dev/audit/ws137/`.

**F7. Register text (advisory).**
The shape matches Cut 71, WS134 and LDG-3462 (`tickets.yml:12457-12472,14732-14737,30097-30109`).
Patch: LDG-3469 `scope`: "LDG-3469 in the accepted Cut 73 proposal." Add an acceptance line: "Restore leaves the committed manifest byte-identical; the manifest is exactly the closure of the settled `DESCRIPTION` (no `yyjsonr`) with zero unmet constraints in `coherence.csv`."

**F8. The environment record omits Quarto and Pandoc (advisory).**
D4 lists "Quarto/Pandoc where used" (`synthesis:129`). `DESCRIPTION:20` declares the quarto vignette builder.
Patch: add "Quarto and Pandoc presence and versions" to the record list in section 5.

## What was verified and what was not

I read the proposal. I read the fifth and eighth messages (`maintainer_decisions_2026-12-30.md:359-531,819-862`), D4, D5 and section 5 of the synthesis, and rows 14-18, procedure steps 1-15 and T5-T8 of the v0.3.0 decisions. I read `build_library.R`, `verify.R`, `run_floor_checks.R`, `find_snapshot.R`, `gut_verify.R`, `closeout.md`, `proposed_description_floors.md`, the manifest (with row and role counts), `DESCRIPTION` and `tools/check-readme-example.R`. I also read `ws13_design.md` section 1, the third review's restore finding, the LDG-3462 floor witness, `rfc_cycle.md:267-334`, and the Cut 71, WS134, WS135, WS136 and LDG-3462 entries in `tickets.yml`. I compared `DESCRIPTION` and the floor folder across `1c07054f8`, `8459f56b0` and HEAD with `git diff`. I did not check the Cut 65 diff, the WS136 or lint file lists, the forecast, `coordination.md` or the CI workflow lines. I did not check whether P3M still serves the 2026-10-24 archives, whether cpp11 0.5.4 is fetchable, or whether WSL can provide R 4.6.0 and its toolchain. I ran nothing.

## Focused confirmation of the amendments

Read only. I checked section 12 of `cut73_proposal.md` (lines 170-233) against F1-F8, and did not re-review the rest.

- F1: resolved. Clean checkout at the archive's source commit, recorded with the SHA-256. The adaptation is assigned to the certification cut. The LDG-3470 line is amended (`:179-186`).
- F2: resolved. The evidence discharges T6 and is not the final candidate's proof. Step 6 reruns on the final candidate and G3 covers Ubuntu (`:187-193`).
- F3: resolved. Decision 4 has both options and their consequences (`:227-233`). The `r_floor` line is tied to decision 2 (`:194-196`).
- F4: resolved. The rationale rests on the two deciding sentences. Restore mode refuses `--snapshot` and `--resolve-only` and writes no manifest (`:200-209`).
- F5: resolved. One small note. `verify.R:21` stops on a library that does not exist, and that output is not `VERIFY_FAIL`. So create the witness library empty before running restore.
- F6: resolved. One note. Logs are now kept under `dev/audit/ws137/`. Redact the home-directory prefix as the LDG-3462 witness did (`dev/audit/ws134/floor_witness/README.md:24`).
- F7: resolved (`:219-223`).
- F8: resolved (`:224-225`).
- New problems: none. Section 12 governs over the earlier mentions of `M4/cut73_close_review.md` and `cut73_snapshot_search.csv`. Those mentions are stale but harmless.

**Verdict: PASS.**
