#!/bin/bash
# E6 probe: capture host arch, tool versions, file checks, wrong-arch control,
# wasm replay and blood bootstrap. Outputs to OUT_DIR.
set -uo pipefail

OUT="${1:?usage: probe.sh <output-dir>}"
mkdir -p "$OUT"

EXPECTED_ARCH="${EXPECTED_ARCH:-}"
WRONG_ARCH_BINARY="${WRONG_ARCH_BINARY:-}"

MISSING="$OUT/missing-tools.txt"
FAILURES="$OUT/failures.txt"
: > "$MISSING"
: > "$FAILURES"

record_missing() { echo "$1" >> "$MISSING"; }
record_failure() { echo "$1" >> "$FAILURES"; }

HOST_OS="$(uname -s)"
HOST_ARCH="$(uname -m)"

# --- expected arch gate (before expensive compilation) ---
if [ -n "$EXPECTED_ARCH" ] && [ "$EXPECTED_ARCH" != "$HOST_ARCH" ]; then
  echo "FAIL: EXPECTED_ARCH='$EXPECTED_ARCH' does not match host arch '$HOST_ARCH' (uname -m). Refusing to run." >&2
  echo "expected arch: $EXPECTED_ARCH" > "$OUT/arch-gate.txt"
  echo "actual host arch: $HOST_ARCH" >> "$OUT/arch-gate.txt"
  echo "actual host os: $HOST_OS" >> "$OUT/arch-gate.txt"
  exit 2
fi

# --- tool availability ---
for t in file blood lean wasm-tools wasmtime clang java javac; do
  if command -v "$t" >/dev/null 2>&1; then
    echo "$t: $(command -v "$t")" >> "$OUT/tools.txt"
  else
    record_missing "$t"
  fi
done

# --- host info ---
{
  echo "uname -s: $HOST_OS"
  echo "uname -m: $HOST_ARCH"
  echo "uname -a: $(uname -a)"
} > "$OUT/host.txt"

# --- wrong-arch negative control ---
WRONG_RC=0
classify_file() {
  # $1 = file -b output; echoes "match", "mismatch", or "unrecognized"
  local out="$1"
  local os_ok=0 arch_ok=0
  if [ "$HOST_OS" = "Linux" ]; then
    echo "$out" | grep -qiE '^ELF' && os_ok=1
  elif [ "$HOST_OS" = "Darwin" ]; then
    echo "$out" | grep -qiE '^Mach-O' && os_ok=1
  fi
  if [ "$HOST_ARCH" = "x86_64" ] || [ "$HOST_ARCH" = "amd64" ]; then
    echo "$out" | grep -qiE 'x86-64|x86_64|AMD64' && arch_ok=1
  elif [ "$HOST_ARCH" = "arm64" ] || [ "$HOST_ARCH" = "aarch64" ]; then
    echo "$out" | grep -qiE 'arm64|aarch64' && arch_ok=1
  fi
  if [ "$os_ok" -eq 1 ] && [ "$arch_ok" -eq 1 ]; then
    echo "match"
  elif echo "$out" | grep -qiE 'ELF|Mach-O|PE32|executable|binary'; then
    echo "mismatch"
  else
    echo "unrecognized"
  fi
}

if [ -n "$WRONG_ARCH_BINARY" ]; then
  if [ -f "$WRONG_ARCH_BINARY" ]; then
    file -b "$WRONG_ARCH_BINARY" > "$OUT/wrong-arch-file.txt" 2>&1
    WRONG_FILE_OUT="$(cat "$OUT/wrong-arch-file.txt")"
    echo "$WRONG_FILE_OUT"
    CLASS="$(classify_file "$WRONG_FILE_OUT")"
    if [ "$CLASS" = "match" ]; then
      echo "wrong-arch binary: matches host OS/arch (same-host control)" >> "$OUT/wrong-arch.txt"
      echo "match" > "$OUT/wrong-arch-result.txt"
    elif [ "$CLASS" = "mismatch" ]; then
      echo "wrong-arch binary rejected (incompatible OS format or architecture)" >> "$OUT/wrong-arch.txt"
      echo "rejected" > "$OUT/wrong-arch-result.txt"
    else
      echo "wrong-arch binary: unrecognized file type" >> "$OUT/wrong-arch.txt"
      echo "unrecognized" > "$OUT/wrong-arch-result.txt"
      record_failure "wrong-arch binary: unrecognized file type"
    fi
  else
    echo "wrong-arch binary not found: $WRONG_ARCH_BINARY" >> "$OUT/wrong-arch.txt"
    echo "missing" > "$OUT/wrong-arch-result.txt"
    record_failure "wrong-arch binary not found: $WRONG_ARCH_BINARY"
  fi
else
  echo "no wrong-arch binary provided" >> "$OUT/wrong-arch.txt"
  echo "missing" > "$OUT/wrong-arch-result.txt"
  record_failure "no wrong-arch binary provided"
fi

# --- blood bootstrap ---
BLOOD_RC=0
if command -v blood >/dev/null 2>&1; then
  if [ -d experiments/e6/fixture ]; then
    (cd experiments/e6/fixture && blood build --dev e6probe.main -o "$OUT/e6probe" 2>&1) > "$OUT/blood-build.txt"
    BLOOD_RC=$?
    echo "blood build rc=$BLOOD_RC" >> "$OUT/blood-result.txt"
    if [ "$BLOOD_RC" -ne 0 ]; then
      record_failure "blood build failed (rc=$BLOOD_RC)"
    fi
  else
    echo "fixture directory missing" > "$OUT/blood-build.txt"
    record_failure "fixture directory missing"
    BLOOD_RC=1
  fi
else
  echo "blood not on PATH" > "$OUT/blood-build.txt"
  record_failure "blood not on PATH"
  BLOOD_RC=1
fi

# --- lean ---
if command -v lean >/dev/null 2>&1; then
  lean --version > "$OUT/lean-version.txt" 2>&1 || echo "lean --version failed" > "$OUT/lean-version.txt"
else
  echo "lean not on PATH" > "$OUT/lean-version.txt"
fi

# --- wasm replay ---
if command -v wasm-tools >/dev/null 2>&1 && command -v wasmtime >/dev/null 2>&1; then
  echo "wasm-tools and wasmtime available" > "$OUT/wasm-result.txt"
else
  echo "wasm tools missing" > "$OUT/wasm-result.txt"
fi

# --- final summary (after probes) ---
{
  echo "=== E6 probe summary ==="
  echo "host: $HOST_OS $HOST_ARCH"
  echo "expected arch: ${EXPECTED_ARCH:-<unset>}"
  echo "wrong-arch binary: ${WRONG_ARCH_BINARY:-<unset>}"
  echo "missing tools: $(wc -l < "$MISSING" | tr -d ' ')"
  cat "$MISSING"
  echo "failures: $(wc -l < "$FAILURES" | tr -d ' ')"
  cat "$FAILURES"
  echo "wrong-arch result: $(cat "$OUT/wrong-arch-result.txt" 2>/dev/null)"
  echo "blood build rc: $BLOOD_RC"
} > "$OUT/summary.txt"

cat "$OUT/summary.txt"

if [ -s "$FAILURES" ] || [ -s "$MISSING" ]; then
  exit 1
fi
exit 0
