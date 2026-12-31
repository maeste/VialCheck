#!/usr/bin/env bash
set -euo pipefail

root=$(cd -- "$(dirname -- "$0")/../../.." && pwd)
output=${1:-$(mktemp -d)}
unset PYTHONOPTIMIZE
mkdir -p "$output"
output=$(cd -- "$output" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

version=0.0.0-acceptance

# The verifier selects and asserts the actual host platform; it does not
# hardcode one. Only the two supported native platforms are verifiable.
os=$(uname -s)
machine=$(uname -m)
case "$os-$machine" in
  Linux-x86_64)  platform=linux-x86_64 ;;
  Darwin-arm64)  platform=darwin-arm64 ;;
  *) echo "unsupported verification host: $os-$machine" >&2; exit 3 ;;
esac
printf '%s\n' "$os-$machine" > "$output/host-platform.txt"
if [ "$platform" = "darwin-arm64" ]; then
    : "${VIALCHECK_DARWIN_BIN:?darwin-arm64 verification requires VIALCHECK_DARWIN_BIN (a macOS arm64 vialcheck binary built on that host)}"
    : "${VIALCHECK_DARWIN_WASMTOOLS:?darwin-arm64 verification requires VIALCHECK_DARWIN_WASMTOOLS (a macOS arm64 wasm-tools binary for the README example)}"
fi

# --- build the versioned native archive -------------------------------------
bash "$root/packaging/native/build.sh" "$version" "$platform" "$output" > "$output/build.log" 2>&1
archive="$output/vialcheck-$version-$platform.tar.gz"
test -f "$archive"
test -f "$archive.sha256"

# --- the audit passes on the intact archive contents ------------------------
mkdir -p "$work/intact"
tar -xzf "$archive" -C "$work/intact"
pkgdir="$work/intact/vialcheck-$version-$platform"
python3 "$root/packaging/notices.py" audit "$pkgdir" > "$output/audit-intact.log" 2>&1

# The built package must declare exactly the selected platform and carry a
# binary in the matching format (ELF on Linux, Mach-O on macOS).
python3 - "$pkgdir" "$platform" <<'PYTHON'
import sys
from pathlib import Path

pkg, platform_name = Path(sys.argv[1]), sys.argv[2]
import json
manifest = json.loads((pkg / "inventory/manifest.json").read_text(encoding="utf-8"))
assert manifest["platform"] == platform_name, manifest["platform"]
magic = (pkg / "bin/vialcheck").read_bytes()[:4]
expected = {"linux-x86_64": b"\x7fELF", "darwin-arm64": b"\xcf\xfa\xed\xfe"}[platform_name]
assert magic == expected, f"unexpected binary format: {magic!r}"
print(f"platform asserted: {platform_name}")
PYTHON

# --- install on a clean target and run the README example -------------------
mkdir -p "$work/install"
tar -xzf "$archive" -C "$work/install"
installed="$work/install/vialcheck-$version-$platform"
test -x "$installed/bin/vialcheck"
# The clean-host run: the installed bin, a fresh HOME, and the external
# prerequisites a host obtains per the packaged INSTALL.md guide (the
# checkout itself is not on the path). The example needs wasm-tools per the
# README requirements.
mkdir -p "$work/home"
if [ "$platform" = "darwin-arm64" ]; then
    lipo "$installed/bin/vialcheck" -verify_arch arm64
    wasmtools_dir=$(dirname -- "$VIALCHECK_DARWIN_WASMTOOLS")
else
    wasmtools_dir=$(dirname -- "$(command -v wasm-tools)")
fi
env -i PATH="$installed/bin:$wasmtools_dir:/usr/bin:/bin" HOME="$work/home" \
    "$installed/bin/vialcheck" validate wasm "$installed/share/vialcheck/examples/empty.wasm" \
    > "$output/readme-example.log" 2>&1
grep -q '"ok":true' "$output/readme-example.log"
grep -q '"verdict":"valid"' "$output/readme-example.log"

# --- negative controls: the audit blocks both manipulations -----------------
mkdir -p "$work/tampered" "$work/missing-notice" "$work/unlisted"
tar -xzf "$archive" -C "$work/tampered"
printf 'x' >> "$work/tampered/vialcheck-$version-$platform/share/vialcheck/examples/empty.wasm"
if python3 "$root/packaging/notices.py" audit \
    "$work/tampered/vialcheck-$version-$platform" > "$output/audit-tampered.log" 2>&1; then
    echo "the audit accepted a tampered archive" >&2
    exit 1
fi
grep -q 'digest' "$output/audit-tampered.log"

tar -xzf "$archive" -C "$work/missing-notice"
rm "$work/missing-notice/vialcheck-$version-$platform/THIRD-PARTY-NOTICES.md"
if python3 "$root/packaging/notices.py" audit \
    "$work/missing-notice/vialcheck-$version-$platform" > "$output/audit-notice.log" 2>&1; then
    echo "the audit accepted a missing required notice" >&2
    exit 1
fi
grep -q 'THIRD-PARTY-NOTICES.md' "$output/audit-notice.log"

tar -xzf "$archive" -C "$work/unlisted"
touch "$work/unlisted/vialcheck-$version-$platform/libunlisted.so"
if python3 "$root/packaging/notices.py" audit \
    "$work/unlisted/vialcheck-$version-$platform" > "$output/audit-unlisted.log" 2>&1; then
    echo "the audit accepted an unlisted library" >&2
    exit 1
fi
grep -q 'unlisted' "$output/audit-unlisted.log"

# --- required files: VERSION and the install guide block their removal -----
mkdir -p "$work/missing-version" "$work/missing-install"
tar -xzf "$archive" -C "$work/missing-version"
rm "$work/missing-version/vialcheck-$version-$platform/VERSION"
if python3 "$root/packaging/notices.py" audit \
    "$work/missing-version/vialcheck-$version-$platform" > "$output/audit-version.log" 2>&1; then
    echo "the audit accepted a missing VERSION file" >&2
    exit 1
fi
grep -q 'VERSION' "$output/audit-version.log"

tar -xzf "$archive" -C "$work/missing-install"
rm "$work/missing-install/vialcheck-$version-$platform/share/doc/INSTALL.md"
if python3 "$root/packaging/notices.py" audit \
    "$work/missing-install/vialcheck-$version-$platform" > "$output/audit-install.log" 2>&1; then
    echo "the audit accepted a missing install guide" >&2
    exit 1
fi
grep -q 'INSTALL.md' "$output/audit-install.log"

# --- SBOM, checksums, license inventory and dependency guide (2.6-15) -------
python3 - "$pkgdir" "$platform" <<'PYTHON'
import hashlib
import json
import sys
from pathlib import Path

pkg, platform_name = Path(sys.argv[1]), sys.argv[2]
manifest = json.loads((pkg / "inventory/manifest.json").read_text(encoding="utf-8"))
assert manifest["schema_version"] == 1, manifest
components = {c["name"]: c for c in manifest["components"]}
assert "vialcheck" in components, components
assert components["vialcheck"]["sha256"] == hashlib.sha256(
    (pkg / "bin/vialcheck").read_bytes()).hexdigest()
assert "toml" in "".join(c["name"] for c in manifest["components"]), components
for required in ("runtime",):
    assert required in manifest, manifest
externals = manifest["externals"]
for name in ("blood", "wasm-tools", "lean", "clang", "wasmtime", "endive"):
    matches = [e for e in externals if name in e["name"].lower()]
    assert matches, f"external {name} missing from the inventory"
    assert all(e.get("obtain") for e in matches), externals
assert any("explicitly optional" in e["name"] or "explicitly optional" in e.get("obtain", "")
           for e in externals if "endive" in e["name"].lower()), \
    "endive must be recorded as explicitly optional"
import platform as host_platform
assert manifest["runtime"]["host_platform"] == (
    f"{host_platform.system()}-{host_platform.machine()}")
assert manifest["runtime"]["target_platform"] == platform_name
linked = " ".join(manifest["runtime"]["linked_libraries"])
assert linked.strip(), "linked-library inventory is empty"
if platform_name == "linux-x86_64":
    assert "libc" in linked, linked
if platform_name == "darwin-arm64":
    assert " (compatibility version " in linked, linked
sums = (pkg / "inventory/SHA256SUMS").read_text(encoding="utf-8").splitlines()
assert len(sums) >= 5
for line in sums:
    digest, name = line.split("  ", 1)
    actual = hashlib.sha256((pkg / name).read_bytes()).hexdigest()
    assert digest == actual, name
assert "Apache License" in (pkg / "LICENSE").read_text(encoding="utf-8")[:200]
assert "wasm-tools" in (pkg / "THIRD-PARTY-NOTICES.md").read_text(encoding="utf-8")
print("package contents verified")
PYTHON

echo "NATIVE PACKAGING ACCEPTANCE VERIFIED"
