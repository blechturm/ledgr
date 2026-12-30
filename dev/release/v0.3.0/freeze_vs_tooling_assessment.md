# ledgr v0.3.0 freeze and certification tooling
Role: decision paper for the maintainer. Drafted and revised by Codex sessions; independently checked twice (verdicts NOT SOUND then SOUND AFTER CORRECTIONS for the assessment; SOUND AFTER CORRECTIONS twice for the plan); the corrections of the last check are applied in this text.

Use one freeze for ledgr v0.3.0 unless both certification helpers that ship in the source archive and all site inputs can be finalized by the proposed product freeze. A split can preserve an earlier product milestone, but the forecast shows no demonstrated publication gain, and the scaffold’s terminal-evidence helper still awaits LDG-3463.

## What freezes

Certification binds one exact commit, **C**, to a successful run and final G10 gate, the G0 source archive, the G7 site content identity, and a terminal-evidence commit whose sole parent is C. Publication requires `github.workflow_sha` to equal C and runs directly invoked helpers from that checkout. See the accepted v0.3.0 certification amendment, items 5, 8, 10 and 11.

- **Inside the product freeze.** Freeze `.Rbuildignore`, `.gitattributes`, and every shipped input, including `README.md`, `NEWS.md`, vignette sources and their rendered companions, shipped `inst/`, `man/`, and every archive member under `tools/`. The two Cut 74 tooling changes that ship are `tools/check-readme-example.R` and `tools/check-terminal-evidence.R`. G0 runs the normal package build, and `.Rbuildignore` leaves both scripts in scope. CI runs both, and the README helper installs and exercises ledgr. It reads `README.Rmd` from the checkout during candidate qualification. `README.Rmd` is excluded from the archive and stays fixed under B as a qualification input.
- **Site inputs inside the freeze.** Freeze `_pkgdown.yml`, `pkgdown/` assets, `_quarto.yml`, the published `README.md`, `NEWS.md`, vignette and article sources and rendered companions, and the tracked `docs/` tree. G7 hashes and packs the entire `docs/` tree without an explicit clean step, so account for `docs/AGENTS.md` in the packaged site. The root `AGENTS.md` is excluded from the source archive and is separate from `docs/AGENTS.md`.
- **Outside both artifacts, eligible to stay open under B.** The four workflows `.github/workflows/{R-CMD-check,certify,pkgdown,publish}.yaml`; `dev/release_tooling/{check-minimal.R,finalize.R,witnesses.md,expected-jobs.txt}`; and `dev/bench/v0_2_3_install_floor/run_floor_checks.R`. The workflow files control G0 and G7, and the excluded floor runner changes what the floor gate proves. At `f49bb3fb7`, the finalizer reads `dev/release_tooling/expected-jobs.txt`. Cut 74 §3 proposes `.github/workflows/certify-expected-jobs.txt`, which is absent from the scaffold. `.Rbuildignore` excludes both parent directories, and neither list location is a site content input by inspection. Use the scaffold path for B’s allowlist. If implementation adopts the proposal path, record that path and verify the finalizer reads it before approving B.
- **Release records outside both artifacts.** Limit changes to `inst/design/release_ci_playbook.md`, the release-gates clause in `inst/design/contracts.md`, `inst/design/ledgr_v0_2_3_spec_packet/{qualification_record_template.md,tickets.yml}`, the obsolete Pages instruction in `AGENTS.md`, `dev/bench/v0_2_2_long_window_regression/README.md`, and the Cut 74 witness, census, rehearsal, implementation and close records under `dev/audit/ws138/`. The other scaffold changes in `inst/design/{decisions,horizon}.md` and `inst/design/rfc/rfc_release_candidate_ci_evidence_v0_3_0_maintainer_decisions.md` are earlier records and need no Cut 74 exception.
- **Terminal evidence.** `dev/release_evidence/terminal/**` stays outside both artifacts and arrives on its separate, write-once, additions-only commit parented by C. See `cut74_proposal.md` §§3, 7–8 and the accepted amendment, item 11.

I verified branch `tooling/ws13-workflows` at `f49bb3fb7` and the `1c07054f8..f49bb3fb7` diff. Artifact membership follows from the scaffold’s build rules. An actual archive listing, installed-output equality and built site output are **unverified** here. Use `tar -tf` on the normal built source archive to verify membership mechanically.

## The two options

**A. One freeze.** Freeze C once the product is ready and the reviewed and rehearsed Cut 74 tooling, including the reviewed publisher bootstrap, is in C’s ancestry. January **8** is the supported clean date. January **9–11** and **16** are estimates from expected and adverse tooling readiness, respectively, if all other prerequisites are ready. A tooling review, bootstrap or rehearsal slip moves the freeze even if the product is ready. A’s downstream dates are unpriced.

**B. Product freeze first.** Freeze the archive and site inputs at commit **P**, allow only the named candidate-side paths outside both artifacts to change under review, then freeze and certify C with the completed, rehearsed tooling and reviewed bootstrap. For the clean, expected and adverse scenarios, the forecast gives January **5 / 6–7 / 12–13** for P, **8 / 9–11 / 16** for reviewed and rehearsed tooling, **10 / 12–14 / 20** for certification, and **11–12 / 13–15 / 21–23** for publication. These dates depend on closing the stricter archive and site boundary and pricing any repeats. January 4 is unsupported. January 5 needs every dependency to hold, with one reserve night for one day’s slip or one invalid night. The main risk is reopening P for a shipped-helper or site-input fix, or discovering an unpriced qualification repeat. See `forecast_2026-12-30.md` §§2 and 7 and `freeze_dependencies_2026-12-30.md` lines 9–35. The January 5 feasibility of this stricter boundary is **unverified**.

**On C under either option.** Run the local closing checks in both debug modes, the installed debug comparison, package build and check, README exercise, article freshness, coverage and local site checks. Complete the independent second-machine handoff with the installed candidate. Run the applicable release-candidate parity comparison and obtain its disposition. Run hosted package checks against C’s one verified G0 archive, the local Windows floor proof, hosted Ubuntu G3, and C’s own G7 site build and content identity. Run fresh two-clone terminal qualification, verify the separately accepted LDG-3463 reference bound to the exact integrated build, and bind C’s own evidence commit through G9 and G10. See `cut74_proposal.md` lines 62–76 and 131–139 and the accepted amendment §2.3.

**Carryover under either option.** Campaign nights establish results for the build measured. The path review grants **zero evidence reuse**. D5 allows only eligible registered records to cross commits under their recorded owning disposition, with declared inputs, provenance, reproduction and a checker. Eligibility for the actual records is **unverified**. Confirm recorded dispositions and price any uncovered repeat before relying on B. Cut 73’s qualified floors and manifest can stand while their inputs hold. The final floor proofs still run on C. See synthesis D5 and `cut73_proposal.md` lines 187–193.

## How B would be checked

The release lead and independent reviewer verify that P is an ancestor of C and inspect `git diff --raw --no-renames -z P C`. Check blob IDs, modes and both paths of any move, shown as a deletion and an addition. Review each integration if the freeze is meant to hold throughout. Check checkout settings, effective modes, generated and ignored files, and what the allowed workflows actually build.

List both built archives with `tar -tf` and compare every member’s contents and mode. Require identical member lists and contents, allowing only the build-generated `Packaged` stamp in `ledgr/DESCRIPTION` to differ if present. Independently built tarballs can differ in bytes because the build stamps metadata. The archive used for certification and publication must be C’s original G0 bytes. The Git diff alone proves committed endpoint equality outside the allowlist. It cannot see reverted intermediate edits, checkout conversions or generated files. The archive comparison leaves site identity, installed behavior and evidence validity to separate checks. See synthesis D2 and the accepted amendment, item 8.

The release lead and independent reviewer use the existing G7 site build at P and C to verify that the allowed workflow edits preserve the frozen site inputs and the complete contents G7 packages. Review what the workflows read and generate, and compare the ordered relative paths and file hashes in both site packages, including dotfiles and files carried through from tracked `docs/`. Retain C’s own G7 content identity for certification and publication.

**Accepted text.** No certification amendment is needed if C remains the sole frozen candidate. “The candidate is one commit of `blechturm/ledgr`; its full SHA is the key” (synthesis D1, lines 79–80). The macro plan freezes the product after its last product and identity change (line 468), and Cut 74 says to bring the bootstrap into candidate ancestry “before freezing the candidate” (line 124). The maintainer still has to approve the split (`maintainer_decisions_2026-12-30.md` lines 1208–1218 and 1674–1675).

## Decisions

1. **Freeze timing.** Use A by default. A required edit to either shipped helper after P breaks B’s boundary. B’s strongest case is preserving the January 5 product milestone while workflow review and rehearsal continue. Do you approve B only after the release lead verifies both the archive and site boundaries and confirms that the earlier milestone is worth the added review and any repeats, with A as the default otherwise?

## Release lead's note (2026-12-30)

This note is mine. A first version was checked independently (SOUND AFTER
CORRECTIONS, four corrections); this text is the corrected one.

1. **The larger schedule risk is the same under A and B, and neither option
   settles it.** In the forecast the campaign nights are complete on
   January 4 (clean), 5 to 6 (expected) or 11 (adverse); reviewed tooling,
   and with it the certified commit C, exists on January 8, 9 to 11 or 16.
   So the nights measure a commit that is not C under either option. Their
   records count for C only through the accepted rule D5, record by record:
   "Registered-host timing and private real-data records may cross commits
   only with a named owner, a declared invalidation set, source commit,
   environment and reproduction command, a corruption-detecting checker, and
   an explicit disposition at the owning workstream close. An undeclared
   dependency means rerun." Whether each campaign output meets these
   conditions has not been established. Owed before either schedule is
   relied on: an inventory of the campaign outputs against D5, and the price
   of any repeat on C. I commission it with WS3/WS9, which owns the records.
2. **The comparison between P and C under option B verifies B's freeze
   boundary and nothing else.** It grants no carry-over of evidence. Fresh
   candidate-bound qualification on C stays as listed above in both options.
3. **B's boundary can be made to hold at low cost.** Of the archive members
   the scaffold changes, the tooling ones are `tools/check-readme-example.R`
   and `tools/check-terminal-evidence.R`. No caller reads them from inside
   the archive: not the build, `DESCRIPTION`, package code, tests, checked
   documentation or vignettes; workflows run them from the checkout, and no
   accepted text requires them to ship. Excluding them from the archive
   before the product freeze removes them from the archive lint's scope, so
   blocking lint must then cover them from the checkout. Archive membership,
   check results and site contents were not built and listed for this note;
   that verification comes before the boundary is relied on.
4. **Recommendation, consistent with the paper:** one freeze (A) is the
   default. B is offered for approval only once point 3 is done and
   verified, with C the sole certified commit. What B buys is a named,
   earlier product milestone; the forecast shows no publication gain from it.
