# R2 synthesis checks

The checks used the installed `2b5a36fd` archives and dependency library on Windows R 4.6.1.
Run from the worktree root.

```powershell
& "C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" --vanilla dev/spikes/documentation_roles/synthesis/check.R
```

[Runner](probe.R) · [Diff checker](check.R) · [Recorded values](evidence.csv)

- The bundled-data strategy produced 1,463 fill rows and 16 cash refusals. A recipient process
  read a funded buy and a refused buy from a writable, renamed copy after removal of the
  original. File bytes agreed before and after the read.
- The built archive exposed 26 guides, while the other install exposed zero. Both source
  tarballs contained the checked site-only source. The checked package help supplied no
  vignette-build instruction.
- pkgdown 2.2.1 with Quarto 1.6.42 rendered the scratch setup in expandable HTML. Turning off
  `code-fold` left execution intact and made the folded-setup check false. This checks the
  HTML structure independently of the chunk's execution result.

The synthesis can use the separate sender recipe and recipient procedure, and optional visible
folding. The scratch check covers one site article, no candidate-wide site or Markdown build,
and no second host or callback instrumentation. The final API, discovery routes, full output
and receipt still need the existing WS12 and WS13 checks.
