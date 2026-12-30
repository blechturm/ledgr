#!/usr/bin/env bash
set -euo pipefail

gate=$1
shift
output="$RUNNER_TEMP/cert-output"
capture="$RUNNER_TEMP/cert-$gate.log"
mkdir -p "$output"

if "$@" 2>&1 | tee "$capture"; then
  exit 0
else
  status=$?
  mkdir -p "$output/failure"
  cp "$capture" "$output/failure/$gate.log"
  exit "$status"
fi
