# Final switch_check (LDG-3287 acceptance)

LDG-3285's checker rerun on the final code: candidate build at `aeeb87d7`
(`C:/Users/maxth/ledgr-wt/cut28-lib-final`; the later R/ commits are
documents and tests only), candidate tree at the workstream head, and pin `7f65733f`.

    Rscript dev/lean_core/parity/switch_list/switch_check.R \
      --baseline=dev/lean_core/parity/evidence/ldg3285 \
      --pin=C:/Users/maxth/ledgr-wt/pin-lib-7f65733f \
      --candidate=C:/Users/maxth/ledgr-wt/cut28-lib-final \
      --candidate-tree=C:/Users/maxth/ledgr-wt/cut28-switch

It reports 33 differences from the frozen baseline (`switch_check_final.log`).
`explained_differences.csv` gives each one an explanation and its authority.
28 follow from a ticket acceptance, an accepted design or a dated maintainer
decision. Five (four items) are implementation consequences that the frozen
list did not foresee; `needs_maintainer_approval` marks them.
