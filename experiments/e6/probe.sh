#!/bin/sh
# E6 probe: capture host arch, tool versions, file checks, wrong-arch control,
# wasm replay and blood bootstrap. Outputs to OUT_DIR (default /tmp/e6-probe).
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

command -v file >/dev/null 2>&1 || record_missing "file"
command -v wasm-tools >/dev/null 2>&1 || record_missing "wasm-tools"
command -v wasmtime >/dev/null 2>&1 || record_missing "wasmtime"
command -v blood >/dev/null 2>&1 || record_missing "blood"
command -v lean >/dev/null 2>&1 || record_missing "lean"
command -v llvm-config >/dev/null 2>&1 || record_missing "llvm-config"
command -v java >/dev/null 2>&1 || record_missing "java"
command -v talos >/dev/null 2>&1 || record_missing "talos"

# Host identity
{
  echo "date: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  echo "uname -s: $(uname -s)"
  echo "uname -m: $(uname -m)"
  echo "uname -a: $(uname -a)"
  echo "expected_arch: ${EXPECTED_ARCH:-unset}"
} > "$OUT/host.txt"

# Tool versions
{
  for t in blood lean wasm-tools wasmtime java llvm-config; do
    if command -v "$t" >/dev/null 2>&1; then
      echo "tool $t: $(command -v "$t")"
      case "$t" in
        blood) blood --version 2>&1 | head -1 ;;
        lean) lean --version 2>&1 | head -1 ;;
        wasm-tools) wasm-tools --version 2>&1 | head -1 ;;
        wasmtime) wasmtime --version 2>&1 | head -1 ;;
        java) java -version 2>&1 | head -1 ;;
        llvm-config) llvm-config --version 2>&1 | head -1 ;;
      esac
    fi
  done
} > "$OUT/versions.txt"

# Wrong-arch control: validate fixture with file, never execute it.
WRONG_OUT="$OUT/wrong-arch-file.txt"
WRONG_CHECK="$OUT/wrong-arch-check.txt"
if [ -n "$WRONG_ARCH_BINARY" ]; then
  if [ -f "$WRONG_ARCH_BINARY" ]; then
    file "$WRONG_ARCH_BINARY" > "$WRONG_OUT" 2>&1
    if [ -n "$EXPECTED_ARCH" ]; then
      if grep -qi "$EXPECTED_ARCH" "$WRONG_OUT"; then
        echo "FAIL: wrong-arch binary reports expected arch ($EXPECTED_ARCH)" > "$WRONG_CHECK"
        record_failure "wrong-arch control: binary reports expected arch"
      else
        echo "ok: wrong-arch binary does not report expected arch" > "$WRONG_CHECK"
      fi
    else
      echo "ok: wrong-arch binary present (no expected arch set)" > "$WRONG_CHECK"
    fi
  else
    echo "FAIL: WRONG_ARCH_BINARY not found: $WRONG_ARCH_BINARY" > "$WRONG_CHECK"
    record_failure "wrong-arch control: binary missing"
  fi
else
  echo "skipped: WRONG_ARCH_BINARY not set" > "$WRONG_CHECK"
fi

# Local WASM fixture: build a tiny module with wasm-tools (no /pairs dependency).
WASM_DIR="$OUT/wasm"
mkdir -p "$WASM_DIR"
WASM_BUILD="$OUT/wasm-build.txt"
WASM_RUN="$OUT/wasm-run.txt"
WASM_SRC="$WASM_DIR/module.wat"
WASM_OUT="$WASM_DIR/module.wasm"
cat > "$WASM_SRC" <<'WAT'
(module
  (func (export "add") (param i32 i32) (result i32)
    local.get 0
    local.get 1
    i32.add))
WAT
if command -v wasm-tools >/dev/null 2>&1; then
  if wasm-tools component embed --help >/dev/null 2>&1; then :; fi
  if wasm-tools parse "$WASM_SRC" -o "$WASM_OUT" 2>"$WASM_BUILD"; then
    echo "ok: wasm-tools produced $WASM_OUT" >> "$WASM_BUILD"
  else
    echo "FAIL: wasm-tools parse failed" >> "$WASM_BUILD"
    record_failure "wasm build"
  fi
else
  echo "skipped: wasm-tools missing" > "$WASM_BUILD"
fi
if command -v wasmtime >/dev/null 2>&1 && [ -f "$WASM_OUT" ]; then
  if wasmtime run "$WASM_OUT" 2>"$WASM_RUN"; then
    echo "ok: wasmtime ran module" >> "$WASM_RUN"
  else
    echo "FAIL: wasmtime run failed" >> "$WASM_RUN"
    record_failure "wasmtime run"
  fi
else
  echo "skipped: wasmtime missing or module missing" > "$WASM_RUN"
fi

# Blood bootstrap probe (compile a trivial fixture if blood is present)
BLOOD_OUT="$OUT/blood-bootstrap.txt"
if command -v blood >/dev/null 2>&1; then
  BLOOD_SRC="$OUT/blood-fixture.bl"
  cat > "$BLOOD_SRC" <<'BL'
fn main() -> i32 { 42 }
BL
  if blood build "$BLOOD_SRC" -o "$OUT/blood-fixture" 2>"$BLOOD_OUT"; then
    echo "ok: blood build succeeded" >> "$BLOOD_OUT"
  else
    echo "FAIL: blood build failed" >> "$BLOOD_OUT"
    record_failure "blood build"
  fi
else
  echo "skipped: blood missing" > "$BLOOD_OUT"
fi

# Lean proof probe
LEAN_OUT="$OUT/lean-proof.txt"
if command -v lean >/dev/null 2>&1; then
  LEAN_SRC="$OUT/lean-fixture.lean"
  cat > "$LEAN_SRC" <<'LEAN'
theorem add_zero (n : Nat) : n + 0 = n := by
  induction n with
  | zero => rfl
  | succ k ih => simp [ih]
LEAN
  if lean "$LEAN_SRC" 2>"$LEAN_OUT"; then
    echo "ok: lean proof compiled" >> "$LEAN_OUT"
  else
    echo "FAIL: lean proof failed" >> "$LEAN_OUT"
    record_failure "lean proof"
  fi
else
  echo "skipped: lean missing" > "$LEAN_OUT"
fi

# Summary
{
  echo "=== E6 probe summary ==="
  echo "missing tools:"
  cat "$MISSING"
  echo "failures:"
  cat "$FAILURES"
} > "$OUT/summary.txt"

echo "probe complete"
