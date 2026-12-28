# Completed-record probe

Rscript --vanilla dev/spikes/terminal_publication/probe.R from the root,
installed d22beb29, debug off. The installed body recompiled with one
observation before its original terminal call produced 87 fills on 90
pulses in both a committed run and a one-candidate sweep. 130 frame names.
A 37-element list took just the record dependencies, including a close
matrix reference, projected facts and mark fields and a boolean presence
marker for marked runs. The handler stays a separate argument. The six
tracemem identities for fl, dr, szr, rj, hd_recon and hd_nfill agreed
with the owner's objects on both calls. No relabelling or deep copy
needed at construction. The diagnostic keep function belongs to the sink.
No fold-local closure or mutable plan needs to cross. The executing transaction
itself still keeps the fold live. This probe cannot establish allocation
neutrality or post-return collection. Proceed to the bounded comparison.
