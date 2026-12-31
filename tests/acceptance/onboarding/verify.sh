#!/usr/bin/env bash
set -euo pipefail

root=$(cd -- "$(dirname -- "$0")/../../.." && pwd)
revision=$(git -C "$root" rev-parse HEAD)
output=${1:-$(mktemp -d)}
mkdir -p "$output"
output=$(cd -- "$output" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
unset PYTHONOPTIMIZE

host="$(uname -s)-$(uname -m)"
case "$host" in
    Linux-x86_64|Darwin-arm64) ;;
    *) echo "Unsupported onboarding qualification host: $host" >&2; exit 3 ;;
esac
: "${BLOOD_STD_STORE:?Set BLOOD_STD_STORE to the std-store directory from the pinned Blood release}"
if ! wasm_tools=$(command -v wasm-tools); then
    echo "Install the pinned wasm-tools and add its directory to PATH as described in README.md" >&2
    exit 2
fi
wasm_tools="$(cd -- "$(dirname -- "$wasm_tools")" && pwd)/$(basename -- "$wasm_tools")"
{
    printf 'revision %s\nplatform %s\n' "$revision" "$host"
    blood --version
    wasm-tools --version
} > "$output/environment.txt"

mkdir "$work/source" "$work/home" "$work/tmp" "$work/tools"
git -C "$root" archive "$revision" | tar -xf - -C "$work/source"

python3 - "$work/source" "$work/journey.sh" > "$output/links.txt" <<'PYTHON'
import re
import sys
from pathlib import Path
from urllib.parse import unquote

source, journey = map(Path, sys.argv[1:])
source = source.resolve()
pages = [
    "README.md",
    "docs/getting-started/README.md",
    "docs/user-guide/README.md",
    "docs/contributors/README.md",
    "docs/agents/README.md",
    "docs/reference/onboarding.md",
]
for relative in pages:
    page = source / relative
    text = page.read_text(encoding="utf-8")
    markdown = re.sub(r"^\x60{3}[^\n]*\n.*?^\x60{3}\s*$", "", text, flags=re.MULTILINE | re.DOTALL)
    targets = re.findall(r"\]\(([^\s)]+)\)", markdown)
    internal_links = 0
    for target in targets:
        if ":" in target or target.startswith("//"):
            continue
        file_path, _, _ = target.partition("#")
        linked = (page.parent / unquote(file_path)).resolve() if file_path else page
        if not linked.is_relative_to(source) or not linked.exists():
            raise SystemExit(f"{relative}: missing internal link {target}")
        internal_links += 1
    print(f"{relative}: {internal_links} internal links verified")

readme = (source / "README.md").read_text(encoding="utf-8")
blocks = []
for marker in ("install", "example", "replay"):
    pattern = rf"^<!-- onboarding:{marker} -->\n\x60{{3}}sh\n(.*?)^\x60{{3}}$"
    matches = re.findall(pattern, readme, flags=re.MULTILINE | re.DOTALL)
    if len(matches) != 1:
        raise SystemExit(f"README.md: expected one marked {marker} block")
    blocks.append(matches[0])
journey.write_text("".join(blocks), encoding="utf-8")
PYTHON

(
    cd "$work/source"
    export HOME="$work/home" TMPDIR="$work/tmp"
    bash -eu "$work/journey.sh"
) > "$output/readme.log" 2>&1 || {
    cat "$output/readme.log" >&2
    exit 1
}

installed="$work/home/.local/bin"
artifact="$work/source/tests/acceptance/foundation/empty.wasm"
status=0
env -i HOME="$work/home" PATH="$installed" \
    "$installed/vialcheck" validate wasm "$artifact" > "$output/missing-validator.json" || status=$?
if [ "$status" -ne 2 ]; then
    echo "Expected exit 2 with no validator on PATH, observed $status" >&2
    exit 1
fi
ln -s "$wasm_tools" "$work/tools/wasm-tools"
env -i HOME="$work/home" PATH="$installed:$work/tools" \
    "$installed/vialcheck" validate wasm "$artifact" > "$output/restored-validator.json"

python3 - "$output" <<'PYTHON'
import json
import sys
from pathlib import Path

output = Path(sys.argv[1])
lines = (output / "readme.log").read_text().splitlines()
actual = [(result["ok"], result["verdict"]) for result in
          (json.loads(line) for line in lines if line.startswith("{"))]
expected = [(True, "valid"), (False, "invalid"), (True, "valid")]
if actual != expected:
    raise SystemExit(f"README example and replay: expected {expected}, observed {actual}")
for filename, expected in {
    "missing-validator.json": (False, "validator_unavailable"),
    "restored-validator.json": (True, "valid"),
}.items():
    result = json.loads((output / filename).read_text())
    actual = (result["ok"], result["verdict"])
    if actual != expected:
        raise SystemExit(f"{filename}: expected {expected}, observed {actual}")
PYTHON

printf 'ONBOARDING README VERIFIED on %s at %s\n' "$host" "$revision"
