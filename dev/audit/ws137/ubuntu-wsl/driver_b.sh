#!/usr/bin/env bash
# WS137 / LDG-3470, Ubuntu part B: floor checks under WSL with R 4.6.0 on the archive built once on Windows.
set -u
OUT=/mnt/e/ledgr-tmp/ws137/wsl
ROOT=$HOME/ws137-floor-328df2cdb-a2
LOG=$OUT/driver_b.log
F=dev/bench/v0_2_3_install_floor
TAR_SRC=/mnt/e/ledgr-tmp/ws137/step4/archive/ledgr_0.3.0.tar.gz
EXPECT=08c7691eb93463384c27f8038e056e5eec372eaf36beb4da9542042cf4f5aa2c
export LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8
echo "started=$(date -Is)" > "$LOG"
{ R --version | head -1; echo "locale=$(locale | grep LC_COLLATE)"; } >> "$LOG" 2>&1
cd "$ROOT/src" || { echo "STOP no source" >> "$LOG"; exit 3; }
echo "commit=$(git rev-parse HEAD)" >> "$LOG"
mkdir -p "$ROOT/archive"; cp "$TAR_SRC" "$ROOT/archive/"
got=$(sha256sum "$ROOT/archive/ledgr_0.3.0.tar.gz" | cut -d' ' -f1)
echo "archive_sha256=$got" >> "$LOG"
[ "$got" = "$EXPECT" ] || { echo "STOP archive digest differs" >> "$LOG"; exit 4; }
Rscript --vanilla $F/verify.R --lib="$ROOT/lib" > "$OUT/ubuntu-verify-before-checks.log" 2>&1; echo "ubuntu-verify-before-checks exit=$?" >> "$LOG"
rm -rf "$ROOT/lib-checks" "$ROOT/checks"; cp -a "$ROOT/lib" "$ROOT/lib-checks"
s=$(date +%s)
Rscript --vanilla $F/run_floor_checks.R --lib="$ROOT/lib-checks" --tarball="$ROOT/archive/ledgr_0.3.0.tar.gz" --out="$ROOT/checks" --root="$ROOT/src" > "$OUT/ubuntu-floor-checks.stdout.log" 2>&1
rc=$?
echo "ubuntu-floor-checks exit=$rc, seconds=$(( $(date +%s)-s ))" >> "$LOG"
mkdir -p "$OUT/checks"; cp "$ROOT"/checks/*.csv "$ROOT"/checks/*.log "$OUT/checks/" 2>/dev/null
[ -f "$ROOT/checks/ledgr.Rcheck/00check.log" ] && cp "$ROOT/checks/ledgr.Rcheck/00check.log" "$OUT/checks/00check.log"
[ -d "$ROOT/checks/ledgr.Rcheck/tests" ] && tail -n 60 "$ROOT"/checks/ledgr.Rcheck/tests/testthat.Rout* > "$OUT/checks/testthat.tail.log" 2>/dev/null
echo "worktree_changes=$(git status --short | wc -l)" >> "$LOG"
echo "finished=$(date -Is)" >> "$LOG"
