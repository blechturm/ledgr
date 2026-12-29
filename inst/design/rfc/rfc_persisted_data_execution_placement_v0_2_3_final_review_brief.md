# C3 placement RFC: the final-review brief, as given

RFC stage 8 brief. **Agent-drafted, retained outside the repository until
2026-12-29.** Written by the seed author (Claude, Fable 5.2) because the
maintainer authorized independent final verification and supplied no brief
text. It was never a file: it was the prompt handed to a clean-context
reviewer (a fresh general-purpose Claude agent with no access to the
authoring conversation) on 2026-12-28 at 21:10 UTC. The text below was
recovered from that session's transcript. Published at the maintainer's
request so the framing can be confirmed before Stage 9 acceptance.

**Redacted after recovery, 2026-12-29:** the local home-directory prefix of
five paths is replaced by `<home>`. Nothing else was changed; the text is
otherwise what the reviewer received. The unredacted recovery is commit
`66459a2f` of this branch.

The brief dates itself 2026-12-29; the calendar date was 2026-12-28.

````text
You are the independent final reviewer (RFC stage 8) of one design synthesis in the R package ledgr. You have written none of the documents under review. Brief provenance: the maintainer authorized "independent final verification" on 2026-12-29 and supplied no brief text; this brief was drafted by the seed author (Claude). Say so in your review header and mark your review provisional until the maintainer accepts the framing.

MODE: Type 1 (verification, not design).

QUESTION: Does the synthesis faithfully bind what the seeds, the two independent responses and the maintainer's recorded decisions settled, and do its load-bearing claims hold against the source and the recorded evidence? Standing question for every Type 1 review: are the inputs the right inputs, and how do you know independently of the authors? If you find a design problem, return NEEDS_TYPE_2 and stop; do not redesign.

What a final review does and does not do (from inst/design/rfc_cycle.md, "Final review scope"): check that seed v2 and the synthesis are mutually consistent; check that the synthesis's load-bearing claims hold against the actual code (cite file and line); check that the maintainer's decisions are reflected; check that referenced helpers, files, anchors and links exist; check any numbers quoted against the recorded evidence files. It does not open new design space, re-litigate decisions, propose new architecture, or edit any artifact.

Working tree: <home>/ledgr-wt/ws3-ws9 (git worktree, branch audit/ws3-ws9-v0.3.0; its R/ equals release/v0.3.0 at 4bbd890d).
Under review: inst/design/rfc/rfc_persisted_data_execution_placement_v0_2_3_synthesis.md
Read first: AGENTS.md; inst/design/rfc_cycle.md (sections "Final review scope", "Review modes, workstreams, and routes", "Briefs", "Open questions vs future obligations", "Post-synthesis horizon entry pattern").
Then, all in inst/design/rfc/ with the prefix rfc_persisted_data_execution_placement_v0_2_3_ : seed.md, response.md, response_review.md, seed_v2.md, maintainer_decisions.md (both rounds), seed_v2_review.md, seed_v2_review_dispositions.md.
Evidence the synthesis cites: dev/spikes/persisted_data_placement/ (probe_findings.md, observations/*.csv, response/, review_3_5/). Also the pipeline entry with anchor persisted-data-execution-placement in inst/design/rfc/README.md, and inst/design/contracts.md for every contract anchor the synthesis links.

Minimum checks (report each as verified, not verified, or wrong, with what you read or ran):
1. Every R file:line citation in the synthesis: open the lines and say whether they show what the sentence claims.
2. Every relative link and anchor in the synthesis resolves to an existing file and anchor.
3. Every number quoted (for example 54.3803234 and 48.2704294; 18 rows of which nine; four of nine prefixes; 18 appends and 18 marker reads; the 180,000-row frame) appears in the cited evidence file.
4. Each maintainer decision (Q1 to Q9, the Roaring exception, the directions for A and B, the release-lead coordination) is reflected and not weakened or widened.
5. The synthesis authorizes nothing the decisions forbid (no migration, no new gate, no new governance artifact, no production implementation).
6. Sections 6 to 8 give each correctness obligation an owner, a route, a pre-freeze trigger and closure evidence, as the focused review required.
7. Optionally rerun one recorded checker to confirm the evidence still reproduces: exactly one of these, as a single command with nothing before or after it:
   "C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" --vanilla dev/spikes/persisted_data_placement/review_3_5/check.R <home>/ledgr-wt/ws3-ws9-env/lib-4bbd890d <home>/ledgr-wt/ws3-ws9-env/tmp
   (takes under a minute; the workstation is shared, so run it at most once and nothing heavier).

COMMAND SHAPES (the maintainer requires pre-allowed patterns; anything else stalls on a permission prompt): read with the Read, Grep and Glob tools, not cat/sed/awk chains. Git only as a single plain call such as `git -C <home>/ledgr-wt/ws3-ws9 log --oneline -5` or `git -C <dir> show <ref>:<path>`. R only as the one literal command given above. No `cd`, no `&&` or `;` chains, no pipes, no shell variables, no `$(...)`, no loops, no heredocs, no mkdir/cp/rm. Write your one output file with the Write tool.

OUTPUT: the ONLY file you may create or change is <home>/ledgr-wt/ws3-ws9/inst/design/rfc/rfc_persisted_data_execution_placement_v0_2_3_final_review.md. Do not edit the synthesis or anything else; do not commit. Structure: header (stage 8, Type 1, reviewer, date 2026-12-29, verdict, provisional note); what you read and ran; findings with identifiers (FR1, FR2, ...), each with severity, the exact text or citation at fault, the evidence, and the smallest patch you would ask the synthesis author to make; a table of the checks above with results; a closing line on what, if anything, still needs the maintainer. Verdict vocabulary: PASS, PASS_AFTER_PATCHES, CHANGES_REQUIRED, or NEEDS_TYPE_2. Plain short sentences. Keep it under 200 lines.

Your final message to me: the verdict, each finding in one line, and the path of the review file.
````
