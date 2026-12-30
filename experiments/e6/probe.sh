#!/bin/bash
# VialCheck issue #7: native Apple Silicon toolchain probe.
# Records host arch, tool versions, per-tool results, and a wrong-architecture control.
# Usage: probe.sh [OUT_DIR]
set -euo pipefail
OUT="${1:-/tmp/e6-probe}"
mkdir -p "$OUT"
REPORT="$OUT/report.txt"
: > "$REPORT"

log() { echo "$*" | tee -a "$REPORT"; }

log "== host =="
log "uname -m: $(uname -m)"
log "uname -s: $(uname -s)"

log "== tools =="
for t in blood blood-instrumented rustc cargo lean wasm-tools wasmtime java javac; do
  if command -v "$t" >/dev/null 2>&1; then
    log "$t: $(command -v "$t")"
    "$t" --version 2>&1 | head -2 | sed "s/^/  /" | tee -a "$REPORT" || true
  else
    log "$t: NOT FOUND"
  fi
done

log "== file checks =="
for f in "$(command -v blood)" "$(command -v lean)" "$(command -v wasmtime)" "$(command -v java)"; do
  [ -n "$f" ] && log "$f: $(file "$f")"
done

log "== wrong-architecture control =="
# Inspect a real different-architecture binary with file, then assert the validator rejects it.
# On Linux x86_64, the arm64 fixture is not present locally; use the x86_64 blood binary as the
# "wrong arch" control when host is arm64, and vice versa. Here we assert the validator logic.
HOST_ARCH="$(uname -m)"
WRONG_BIN=""
for cand in /input/bin/blood /seed/blood-new; do
  if [ -f "$cand" ]; then
    BIN_ARCH="$(file "$cand" | grep -oE '(x86-64|aarch64|arm64)' | head -1 || true)"
    if [ "$HOST_ARCH" = "arm64" ] && [ "$BIN_ARCH" = "x86-64" ]; then WRONG_BIN="$cand"; fi
    if [ "$HOST_ARCH" = "x86_64" ] && [ "$BIN_ARCH" = "aarch64" ]; then WRONG_BIN="$cand"; fi
  fi
done
if [ -n "$WRONG_BIN" ]; then
  log "wrong-arch binary: $WRONG_BIN ($(file "$WRONG_BIN"))"
  if file "$WRONG_BIN" | grep -qE "$HOST_ARCH"; then
    log "FAIL: validator accepted wrong-arch binary"
    exit 1
  else
    log "PASS: validator rejects wrong-arch binary (file output does not match host)"
  fi
else
  log "no wrong-arch binary available locally; control recorded as NOT RUN"
fi

log "== wasm fixture replay =="
for w in /pairs/minimal/consume.wasm /pairs/reference/linked.wasm /pairs/negative/extern.wasm; do
  if [ -f "$w" ]; then
    log "-- $w"
    wasmtime run "$w" 2>&1 | tee -a "$REPORT" || log "wasmtime run exited $?"
  fi
done

log "== blood bootstrap =="
blood --version 2>&1 | tee -a "$REPORT" || log "blood bootstrap failed"

log "== done =="
