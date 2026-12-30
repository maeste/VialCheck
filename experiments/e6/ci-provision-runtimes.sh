#!/bin/bash
set -euo pipefail

# Resolve platform suffix
OS="$(uname -s)"
ARCH="$(uname -m)"
if [[ "$OS" == "Linux" && "$ARCH" == "x86_64" ]]; then
  SUFFIX="x86_64-linux"
elif [[ "$OS" == "Darwin" && "$ARCH" == "arm64" ]]; then
  SUFFIX="aarch64-macos"
else
  echo "Unsupported platform: $OS $ARCH" >&2
  exit 1
fi

TMP="${RUNNER_TEMP:?RUNNER_TEMP must be set}"
WORK="$TMP/tools"
mkdir -p "$WORK"

case "$SUFFIX" in
  aarch64-macos)
    WASMTIME_SHA=3b4db97627b6f58737f9fda994a861a49a38044382eaf357625233361fa57ef3
    WASM_TOOLS_SHA=ed0fdbdaa80a5c7ef434ac583e1d8df0b8e45d718b08edf28ec27a74e4029897
    ;;
  x86_64-linux)
    WASMTIME_SHA=d9ba28a44c5eef07c6ca9290264433087895a601aef48ba7ea37d92922fdca9b
    WASM_TOOLS_SHA=08d523676ec71d9afbae05aa4255041ce91bf2d325d87b7e722d190d558be689
    ;;
esac

# wasmtime
curl -fsSL "https://github.com/bytecodealliance/wasmtime/releases/download/v52.0.1/wasmtime-v52.0.1-${SUFFIX}.tar.xz" -o "$WORK/wasmtime.tar.xz"
printf "%s  %s\n" "$WASMTIME_SHA" "$WORK/wasmtime.tar.xz" | shasum -a 256 -c -
tar -xJf "$WORK/wasmtime.tar.xz" -C "$WORK"
WASMTIME_DIR="$(find "$WORK" -type d -name "wasmtime-v52.0.1-${SUFFIX}" | head -n1)"
[[ -n "$WASMTIME_DIR" ]] || { echo "wasmtime archive layout unexpected" >&2; exit 1; }

# wasm-tools
curl -fsSL "https://github.com/bytecodealliance/wasm-tools/releases/download/v1.251.0/wasm-tools-1.251.0-${SUFFIX}.tar.gz" -o "$WORK/wasm-tools.tar.gz"
printf "%s  %s\n" "$WASM_TOOLS_SHA" "$WORK/wasm-tools.tar.gz" | shasum -a 256 -c -
tar -xzf "$WORK/wasm-tools.tar.gz" -C "$WORK"
WASM_TOOLS_DIR="$(find "$WORK" -type d -name "wasm-tools-1.251.0-${SUFFIX}" | head -n1)"
[[ -n "$WASM_TOOLS_DIR" ]] || { echo "wasm-tools archive layout unexpected" >&2; exit 1; }

# Endive jars
curl -fsSL "https://repo.maven.apache.org/maven2/run/endive/runtime/1.3.1/runtime-1.3.1.jar" -o "$WORK/runtime-1.3.1.jar"
curl -fsSL "https://repo.maven.apache.org/maven2/run/endive/wasm/1.3.1/wasm-1.3.1.jar" -o "$WORK/wasm-1.3.1.jar"

printf "%s  %s\n"   d9889352be59100bcdd6ecc698ee7dc0ab3a5722f370b64905f320958796741c "$WORK/runtime-1.3.1.jar"   eed805eb469f3cc52d02228908a4fcccb95a6518c0bd3ad202fd0d3077a37737 "$WORK/wasm-1.3.1.jar" | shasum -a 256 -c -
WASMTIME_BIN="$(find "$WASMTIME_DIR" -type f -name wasmtime | sed -n '1p')"
WASM_TOOLS_BIN="$(find "$WASM_TOOLS_DIR" -type f -name wasm-tools | sed -n '1p')"
test -x "$WASMTIME_BIN"
test -x "$WASM_TOOLS_BIN"

# Append executable dirs to GITHUB_PATH
{
  dirname "$WASMTIME_BIN"
  dirname "$WASM_TOOLS_BIN"
} >> "${GITHUB_PATH:?GITHUB_PATH must be set}"

# Export jars via GITHUB_ENV
{
  echo "JARS=$WORK"
} >> "${GITHUB_ENV:?GITHUB_ENV must be set}"

# BLOOD_STD_STORE from installed blood
BLOOD_BIN="$(command -v blood || true)"
if [[ -n "$BLOOD_BIN" ]]; then
  BLOOD_DIR="$(cd "$(dirname "$BLOOD_BIN")" && pwd)"
  STD_STORE="$BLOOD_DIR/std-store"
  if [[ -d "$STD_STORE" ]]; then
    echo "BLOOD_STD_STORE=$STD_STORE" >> "${GITHUB_ENV:?GITHUB_ENV must be set}"
  else
    echo "blood found but std-store not adjacent: $STD_STORE" >&2
    exit 1
  fi
else
  echo "blood not found in PATH" >&2
  exit 1
fi

echo "Tool setup complete."
