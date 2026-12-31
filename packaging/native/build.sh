#!/usr/bin/env bash
set -euo pipefail

# Build a versioned native VialCheck release archive.
#
# usage: build.sh VERSION PLATFORM OUT_DIR
#   VERSION   the tag candidate stamped into the package (e.g. 0.1.0)
#   PLATFORM  linux-x86_64 | darwin-arm64
#   OUT_DIR   where the archive and its checksum land
#
# linux-x86_64 builds the CLI on this host. darwin-arm64 assembles the
# supported macOS package from VIALCHECK_DARWIN_BIN, a macOS arm64 CLI built
# on a macOS arm64 host; this script never claims native macOS qualification
# it cannot measure.

version=${1:?usage: build.sh VERSION PLATFORM OUT_DIR}
platform=${2:?usage: build.sh VERSION PLATFORM OUT_DIR}
out_dir=${3:?usage: build.sh VERSION PLATFORM OUT_DIR}
root=$(cd -- "$(dirname -- "$0")/../.." && pwd)

case "$platform" in
  linux-x86_64)
    build_host=linux-x86_64
    ;;
  darwin-arm64)
    if [ -z "${VIALCHECK_DARWIN_BIN:-}" ] || [ ! -f "${VIALCHECK_DARWIN_BIN:-}" ]; then
        echo "QUALIFICATION BLOCKER: darwin-arm64 packaging requires VIALCHECK_DARWIN_BIN," >&2
        echo "a vialcheck binary built on a native macOS arm64 host. This host" >&2
        echo "($(uname -s)-$(uname -m)) cannot produce or measure it; native Apple" >&2
        echo "Silicon qualification is pending (README Requirements)." >&2
        exit 3
    fi
    ;;
  *)
    echo "unknown platform: $platform (expected linux-x86_64 or darwin-arm64)" >&2
    exit 2
    ;;
esac

mkdir -p "$out_dir"
out_dir=$(cd -- "$out_dir" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

pkgname="vialcheck-$version-$platform"
pkg="$work/$pkgname"
mkdir -p "$pkg/bin" "$pkg/share/vialcheck/examples" "$pkg/share/doc" "$pkg/inventory"

if [ "$platform" = "linux-x86_64" ]; then
    (cd "$root" && sh build.sh "$work/bin-build")
    cp "$work/bin-build/vialcheck" "$pkg/bin/vialcheck"
else
    cp "${VIALCHECK_DARWIN_BIN:?}" "$pkg/bin/vialcheck"
    printf 'This darwin-arm64 binary was produced on a macOS arm64 host and supplied\nvia VIALCHECK_DARWIN_BIN. Native macOS arm64 installation is not yet\nqualified; see docs/reference/native.md for the qualification status.\n' \
        > "$pkg/share/doc/DARWIN-PROVENANCE.txt"
fi
chmod +x "$pkg/bin/vialcheck"

cp "$root/tests/acceptance/foundation/empty.wasm" "$pkg/share/vialcheck/examples/empty.wasm"
cp "$root/LICENSE" "$pkg/LICENSE"
cp "$root/THIRD-PARTY-NOTICES.md" "$pkg/THIRD-PARTY-NOTICES.md"
printf '%s\n' "$version" > "$pkg/VERSION"

cat > "$pkg/share/doc/INSTALL.md" <<EOF
# Installing vialcheck $version ($platform)

1. Extract this archive anywhere.
2. Put \`$pkgname/bin\` on your PATH.
3. Run the README example from the package root:

   $pkgname/bin/vialcheck validate wasm $pkgname/share/vialcheck/examples/empty.wasm

The validator prints its verdict and exits zero on a valid module.

## Required external components (not distributed; see THIRD-PARTY-NOTICES.md)

- blood 0.0.26 with the extracted std-store: https://github.com/anomalyco/blood/releases/tag/v0.0.26
- wasm-tools 1.251.0: https://github.com/bytecodealliance/wasm-tools/releases
- Lean 4 (version per the toolchain lock): https://leanprover-community.github.io/getstarted.html
- clang/lld and the GCC development runtime: https://releases.llvm.org or the distribution compiler packages
- wasmtime (differential replay): https://wasmtime.dev

The validate-wasm example above needs none of them; the full pipeline does.
EOF

python3 "$root/packaging/notices.py" inventory "$pkg" --version "$version" --platform "$platform"
python3 "$root/packaging/notices.py" audit "$pkg"

tar -czf "$out_dir/$pkgname.tar.gz" -C "$work" "$pkgname"
(cd "$out_dir" && sha256sum "$pkgname.tar.gz" > "$pkgname.tar.gz.sha256")
echo "built $out_dir/$pkgname.tar.gz"
