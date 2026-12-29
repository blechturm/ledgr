# ledgr v0.3.0 release rehearsal

Status: draft by a Codex session for the release lead, 2026-12-29. Not yet checked by the release lead; no step has been run. Preparation only.


Draft. Run steps 1–8 on a disposable checkout of the integrated candidate for practice, then repeat against the frozen release SHA. Only frozen runs supply final evidence. Step 9 belongs to the maintainer after certification. The current CI dispatches in step 7 are pre-certification evidence. T7 is proposed and its workflow and inputs are **source not found** on this checkout. Stop on any nonzero command exit, SHA mismatch, missing required result or unexplained check NOTE. Run R commands in sequence. Keep logs and artifacts outside the release checkout.

1. **Pin the source and build once.** Open PowerShell in a new empty evidence directory. Substitute the approved 40-character SHA and use a local clone URL under `<home>/` if needed. Record SHA, source status, R, toolchain, command, package version and SHA-256. A build error or dirty source invalidates this archive.
   ```powershell
   $sha = '<approved-40-character-SHA>'
   $out = (Get-Location).Path
   $src = Join-Path $out 'source'
   $r = 'C:/Program Files/R/R-4.6.1/bin/x64/R.exe'
   $rs = 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe'
   git -C $out clone https://github.com/blechturm/ledgr.git $src
   git -C $src switch --detach $sha
   if ((git -C $src rev-parse HEAD) -ne $sha -or (git -C $src status --porcelain)) { throw 'Source mismatch or dirty checkout' }
   & $rs --vanilla -e 'cat(R.version.string, "\n")'
   & $r CMD build $src 2>&1 | Tee-Object "$out/build.log"
   if ($LASTEXITCODE) { throw 'Build failed' }
   $tar = Join-Path $out 'ledgr_0.3.0.tar.gz'
   $digest = (Get-FileHash -LiteralPath $tar -Algorithm SHA256 -ErrorAction Stop).Hash.ToLowerInvariant()
   "$sha $digest ledgr_0.3.0.tar.gz" | Set-Content "$out/archive-identity.txt" -Encoding ascii
   ```
2. **Windows check with the whole suite.** Record R/DuckDB and compiler versions, result, skips and all notes. Expect `Status: OK`. Investigate errors, warnings or unexpected notes before proceeding. Hosted Windows also passes `--as-cran` in step 7.
   ```powershell
   $env:NOT_CRAN = 'true'
   $env:LEDGR_INTERNAL_DEBUG = '1'
   New-Item -ItemType Directory -Path "$out/windows" | Out-Null
   & $r CMD check --no-manual --no-build-vignettes "--output=$out/windows" $tar 2>&1 | Tee-Object "$out/windows-check.log"
   ```
3. **Linux check in WSL Ubuntu on the same tarball.** Run in WSL with the evidence directory mapped to its Linux path. Verify the copied hash before checking. Record Ubuntu, R and DuckDB versions, library and locale, and both check results. Debug-off is a separate suite leg. A platform failure or digest mismatch blocks qualification.
   ```bash
   evidence='<WSL path to the evidence directory>'
   linux_out="$(mktemp -d)"
   cp "$evidence/ledgr_0.3.0.tar.gz" "$linux_out/"
   tarball="$linux_out/ledgr_0.3.0.tar.gz"
   test "$(sha256sum "$tarball" | cut -d ' ' -f 1)" = "$(cut -d ' ' -f 2 "$evidence/archive-identity.txt")" || exit 1
   cat /etc/os-release
   Rscript --vanilla -e 'cat(R.version.string, "\n"); print(packageVersion("duckdb"))'
   locale -a
   mkdir "$linux_out/debug-on" "$linux_out/debug-off"
   set -o pipefail
   NOT_CRAN=true LEDGR_INTERNAL_DEBUG=1 R CMD check --no-manual --no-build-vignettes --output="$linux_out/debug-on" "$tarball" 2>&1 | tee "$evidence/wsl-debug-on.log" || exit 1
   NOT_CRAN=true LEDGR_INTERNAL_DEBUG=0 R CMD check --no-manual --no-build-vignettes --output="$linux_out/debug-off" "$tarball" 2>&1 | tee "$evidence/wsl-debug-off.log" || exit 1
   ```
4. **Compare debug modes on both platforms.** Use the library installed by the successful check. Save both outputs and exit codes. Expect `DEBUG_COMPARISON_IDENTICAL`. An output/refusal difference blocks certification. A skipped comparison is missing evidence.
   ```powershell
   & $rs --vanilla "$src/tools/debug-comparison.R" "--lib=$out/windows/ledgr.Rcheck" 2>&1 | Tee-Object "$out/windows-debug.log"
   ```
   ```bash
   Rscript --vanilla "$evidence/source/tools/debug-comparison.R" --lib="$linux_out/debug-on/ledgr.Rcheck" 2>&1 | tee "$evidence/wsl-debug.log"
   ```
5. **Run the README cold-start check.** Use the scratch source checkout for the tool’s fresh install and README.Rmd execution. Record installed version, exit status and log. A failure means the installed entry path or example requires investigation.
   ```powershell
   & $rs --vanilla "$src/tools/check-readme-example.R" 2>&1 | Tee-Object "$out/readme-check.log"
   ```
6. **Check article freshness and build the documentation.** Open PowerShell at the disposable source root. Record toolchain output, freshness, completed build and site bundle digest. Expect `--check: toolchain OK`, fresh articles and `=== build_site DONE ===`. A toolchain pass alone leaves the build outstanding. Home-page or index errors go to WS12.
   ```powershell
   $rs = 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe'
   $logs = Split-Path -Parent (Get-Location).Path
   & $rs --vanilla dev/build-site.R --check 2>&1 | Tee-Object "$logs/site-toolchain.log"
   & $rs --vanilla tools/render-vignettes-gfm.R --check --all 2>&1 | Tee-Object "$logs/article-freshness.log"
   & $rs --vanilla dev/build-site.R 2>&1 | Tee-Object "$logs/site-build.log"
   Compress-Archive -LiteralPath docs -DestinationPath "$logs/site.zip"
   Get-FileHash -LiteralPath "$logs/site.zip" -Algorithm SHA256 | Out-File "$logs/site-sha256.txt"
   ```
7. **Dispatch current minimal and full CI.** Use one unused write-once branch per candidate. Wait for the quick dispatch before dispatching full on that ref. A push-triggered quick run can be superseded by the explicit dispatch. Record dispatch run IDs, head SHA, URLs, job/skip results, lint artifact, coverage percentage and least-covered files. Quick runs Ubuntu release, minimal dependencies and lint. Full adds Windows, Ubuntu at the DESCRIPTION R floor and coverage. Minimal also runs in full. Require the no-TTR copy witness and a clean library census. A red or cancelled binding job needs a valid result on the same SHA. Retry a coverage abort only under the playbook’s retry rule.
   ```powershell
   $ref = 'cert/v0.3.0-<unused-number>'
   git -C $src push origin "${sha}:refs/heads/$ref"
   gh workflow run R-CMD-check.yaml --repo blechturm/ledgr --ref $ref -f tier=quick
   gh run list --repo blechturm/ledgr --workflow R-CMD-check.yaml --branch $ref --event workflow_dispatch --json databaseId,headSha,url,status,conclusion
   gh run watch '<quick-run-id>' --repo blechturm/ledgr --exit-status
   gh workflow run R-CMD-check.yaml --repo blechturm/ledgr --ref $ref -f tier=full
   gh run list --repo blechturm/ledgr --workflow R-CMD-check.yaml --branch $ref --event workflow_dispatch --json databaseId,headSha,url,status,conclusion
   gh run watch '<full-run-id>' --repo blechturm/ledgr --exit-status
   gh run view '<full-run-id>' --repo blechturm/ledgr --json headSha,url,jobs,conclusion
   ```
8. **Exercise D12 before certification.** Run the amendment’s candidate-keyed certification and non-public publication path once T7 is implemented. Use deliberately altered artifacts and a deliberately failed gate, exercise the protected prompt and bootstrap, verify production refs/Pages/Releases stayed untouched, and record queue, caches, transfer, total/attended time and exact proposed mutations. A missing proof leaves D12 open. The independent installed second-host portability rehearsal is also owed. Record candidate linkage to the terminal evidence and G0 archive before G10. This is the boundary of the rehearsal.
9. **Maintainer only, not in the rehearsal.** With approved certification, the approved workflow performs these ref operations under the accepted T7 procedure. The commands show the exact ref updates for the current playbook path if the maintainer authorizes it. Run from an approved maintenance clone `$src`. After pushing `main`, record its full R-CMD-check and automatic `pkgdown.yaml` build/deploy run IDs and wait for both green before creating the tag. Then require full tag CI green before releasing under the in-force contract. T7 instead deploys the certified bundle through the approved publication workflow. Stop at any failed command, failed gate, non-fast-forward or existing tag.
   ```powershell
   git -C $src fetch origin main release/v0.3.0
   if ((git -C $src rev-parse origin/release/v0.3.0) -ne $sha) { throw 'Release branch SHA mismatch' }
   git -C $src switch main
   if (git -C $src status --porcelain) { throw 'Dirty main checkout' }
   git -C $src merge --ff-only origin/main
   git -C $src merge --ff-only origin/release/v0.3.0
   if ((git -C $src rev-parse HEAD) -ne $sha) { throw 'Main SHA mismatch' }
   git -C $src push origin refs/heads/main:refs/heads/main
   gh run list --repo blechturm/ledgr --branch main --commit $sha --event push
   # Continue after green main check and Pages deployment at the certified SHA.
   git -C $src tag v0.3.0 $sha
   git -C $src push origin refs/tags/v0.3.0:refs/tags/v0.3.0
   gh run list --repo blechturm/ledgr --branch v0.3.0 --commit $sha --event push
   git -C $src ls-remote origin refs/heads/main refs/tags/v0.3.0
   gh release view v0.3.0 --repo blechturm/ledgr
   ```
   After green tag CI, create the approved Release through the publication procedure. Record refs, tag CI, Pages URL and deployment SHA, Release URL and asset hashes. Install the released archive in a clean library and execute the README example for the smoke record.

Sources are the WS13 amendment §§2–5, forecast §1, release playbook, current CI workflows, q9 and the v0.2.2 release gate closeout.

