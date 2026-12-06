# Cut 32 draft review

Role: record.
Status: working; retained until Cut 32 closes.
Authority: non-binding independent review evidence for Cut 32.

**CHANGES_REQUIRED**, independent clean-context Claude CLI, Type 1 authority
and input check plus ticket-grain review, draft based on `83c8d5ad`
(2026-12-06). Source-only: no edits, tests or private data. One workstream
with two small tickets is appropriate; no Type 2 redesign is needed.

1. **R1, certification conflict unrouted (LDG-3327).** The accepted
   release-candidate synthesis still binds D3 G5/G8, the D5 fast-profile
   example and D6's completeness, coverage-threshold and local timing
   clauses. The macro WS13 list and decision bridge still point at that
   design despite the plain-suite synthesis and current release gates.
   Name the disagreement and its owner before cutting WS13, without
   silently amending the synthesis or choosing replacement gates here.
2. **R2, live references missed (LDG-3327).** The playbook points at the
   deleted LTB-0181 test rather than its surviving documentation-contract
   test. The reporter README treats the LTB-0273 fixtures and revert demo
   as current. The packet front door points at the executed M4 brief,
   whose live command was retired, instead of its closeout. The benchmark
   manual still teaches the fast-profile gate; name its WS14-preparation
   owner rather than editing optimization guidance in this cut.
3. **R3, contradictory deferral wording (LDG-3326).** `AGENTS.md` permits
   a named skip by maintainer disposition; `tests/README.md` says never
   skipped. The reviewer requested a maintainer choice before resolving it.
   Draft disposition: Cut 30 decision (1) and the maintainer's explicit
   LDG-3311 wording decision (2026-12-04) already distinguish an author's
   prohibited skip from a case-specific maintainer deferral. Preserve that
   decision, with only a wording clarification in `tests/README.md`.
4. **R4, inconsistent local suite command (LDG-3326).** `AGENTS.md` loads
   the package before setting debug and conditions the full suite on
   change type. Refer to the documented debug-on-before-load procedure,
   topic iteration and whole-suite-before-push guidance within the
   existing AGENTS line limit.

Clean on source: the Cut 31 suite and parity record applies to unchanged
executables; claim ingestion and campaign tools are gone; active CI runs
the whole suite and debug comparison and reports coverage without gating
on its percentage. No new tool, lane, recurring campaign or WS14 design is
needed. Follow-up wording locates the separate test-cost/CRAN item, asks
the implementer to record the example traces, names the current macro
revision with its governing amendment and describes the reporter's
existing report mode. Unrelated drift and historical test IDs are not
new work.
