# Workstream 60 close review

Role: record.
Status: working; retained until Cut 32 closes.
Authority: non-binding independent review evidence for Cut 32.

**PASS_AFTER_PATCHES**, independent clean-context Claude CLI, Type 1,
`beb06c0f..8b6241df`, 2026-12-06. Source-only; no tests, writes or private
data. The accepted test warrant and maintainer-only deferral hold, and
the ten governance documents are the right inputs. Current CI and its
ordinary suite are unchanged; coverage remains advisory. The exact
release-claim sentence, surviving test, terminal fixture gate, M4 closeout,
and separate WS13 and WS14 responsibilities are preserved. The report's
existing advisory boundary holds. No design decision is needed.

1. **`AGENTS.md`, setup and fixture guard.** "Preserve contracted
   expectations" no longer expressly prevented weakening the arrangement
   of a failing test while leaving the expected value intact. Restore
   protection for setup, fixture and expectation, within the line limit.
2. **`inst/design/release_ci_playbook.md`, local debug mode.** The local
   release gate and WSL test examples did not turn on the same assertions
   as package check. State the fresh-session debug-on procedure and set
   `LEDGR_INTERNAL_DEBUG=1` before loading for both WSL commands.

Optional record improvements: retain the undisputed WS13 job list;
clarify the trigger for removing the plain-suite bridge; record the exact
candidate report and show the Windows locale fallback; cite LDG-3314 for
the no-new-test deletion example, and clarify that reusing ticket evidence
does not relax the push rule. No additional machinery or gates proposed.
