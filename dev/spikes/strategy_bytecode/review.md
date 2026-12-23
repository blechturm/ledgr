# Independent execution review, round 1

Role: Type 1 review record for [the spike](README.md) at `4b141492`.
Codex condensed the fresh Claude CLI review (claude-fable-5-2, high effort).
The brief asked for an independent rerun and diff, deliberate fault, B1
and execution witnesses, and a cost and disposition assessment.

**Accept with corrections.** Claude upheld **inconclusive** under
[charter lines 125–126](charter_v2.md#one-disposition). No Type 2 escalation.
The reviewer ran `check.R` independently. All six tables matched outside
declared variable fields. `check.R --gut` removed first-call bytecode for
the four ordinary paths, leaving signal compiled and work and identities
unchanged. Both scope checks passed. No compiler diagnostic was observed.
The reviewer verified the two daemons, interpreted recovery and single
compile at re-admission. No kill condition was observed.

## Findings and executor disposition

Line references below address the frozen record. The executor corrected
the closeout and retained the frozen tables, checker and intervention.

1. **Signal attribution** (README.md:4–5,63). Reviewer medians for first
   construction were 55 ms on base and 85 on the fork. Unchanged WS90
   also took 85. Track the existing M1 concern separately.
2. **Worker uncertainty** (README.md:70–72). Sweep medians were 1,050 →
   1,040 ms against base and 1,030 → 1,035 against WS90. The original
   consistent +30 ms against WS90 did not repeat. No confirmed regression.
3. **Construction** (README.md:60,68–69). Against WS90, large rose
   50 → 55.3 ms and transition 53 → 56.3 in review. Added all shape
   comparisons. Large stayed below its base. Transition is close to the
   inline reference. Maintainer to decide which construction work is
   comparable before any formal measurement. Direct script medians in
   µs were 4.92 → 4.17 against WS90 and 4.00 → 4.08 against base.
4. **Resolution** (run.R:68, cost.R:22–45). Recorded collection order,
   fixed second position and 10 ms tick. Two pairs cannot resolve small
   adverse differences. The independent replay does not extend an M1 gate.
5. **Profiles** (check.R:39–40,58–62). Counts vary. Claude recomputed
   2 → 27 from the frozen CSV only. The checker does not verify that trend.
6. **Sizes** (R/sweep.R:1406). Corrected the distinction between serialized
   callback bytes and the in-memory invariant. Wire cost remains unknown.
7. **Notes** (run.R:11, common.R:15). Warnings stop execution. Printed notes
   were visible to both runs but lack a durable log. Retain console output
   if pursuing promotion.

Claude used the supplied gut and read checkout sources. Build pins were
exercised by the checker. The review did not independently verify pilot
chronology. No refusal, compiler diagnostic, non-default schedule or quantity,
walk-forward or promotion case was exercised. The spike grants no gate retry.
