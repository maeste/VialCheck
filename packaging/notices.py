#!/usr/bin/env python3
"""Inventory and audit a native VialCheck release package.

inventory: walk the assembled package, hash every file, and write
    inventory/SHA256SUMS plus inventory/manifest.json (components, embedded
    assets, external dependencies with their obtaining instructions, and the
    linked runtime libraries).
audit: verify the package against its inventory. Every file must be listed
    and match its recorded digest, the required third-party notice file must
    be present and must name every required component. Any violation is
    reported with a distinct diagnostic and blocks the archive check.
"""

import argparse
import hashlib
import json
import platform
import subprocess
import sys
from pathlib import Path

COMPONENT_LICENSE = "Apache-2.0 (LICENSE, shipped with the package)"

COMPONENTS = [
    {
        "name": "vialcheck",
        "path": "bin/vialcheck",
        "kind": "native executable",
        "license": COMPONENT_LICENSE,
        "source": "built from the pinned VialCheck revision by packaging/native/build.sh",
        "embeds": [
            "Lean proof driver, tactics and audit assets",
            "capture validation script (validate_capture.py)",
            "capture contract and project frontend assets",
            "policy decision table (evaluate)",
        ],
    },
    {
        "name": "toml",
        "path": "bin/vialcheck (linked in)",
        "digest_of": "bin/vialcheck",
        "kind": "blood dependency",
        "license": COMPONENT_LICENSE + " as distributed by the blood project",
        "source": "package.lock: blood toml dependency v0.1.0, refs/tags/v0.0.26, "
                  "commit 5e39bf1df33b6f948a10ad29dc8060682bf0233d",
    },
    {
        "name": "example-fixture",
        "path": "share/vialcheck/examples/empty.wasm",
        "kind": "data",
        "license": COMPONENT_LICENSE,
        "source": "tests/acceptance/foundation/empty.wasm",
    },
]

EXTERNALS = [
    {"name": "blood 0.0.26 (pinned compiler and std-store)",
     "obtain": "https://github.com/anomalyco/blood/releases/tag/v0.0.26"},
    {"name": "wasm-tools 1.251.0",
     "obtain": "https://github.com/bytecodealliance/wasm-tools/releases"},
    {"name": "lean (Lean 4 prover, version per the toolchain lock)",
     "obtain": "https://leanprover-community.github.io/getstarted.html"},
    {"name": "clang/LLD and the GCC development runtime",
     "obtain": "https://releases.llvm.org or the distribution compiler packages"},
    {"name": "wasmtime (WASM execution for differential replay)",
     "obtain": "https://wasmtime.dev"},
    {"name": "endive JARs (explicitly optional third replay engine)",
     "obtain": "provided by the replay qualification environment; license per the Endive distribution"},
]

REQUIRED_NOTICE_PATTERNS = ["toml", "blood", "wasm-tools", "lean", "wasmtime", "endive"]
REQUIRED_FILES = ["bin/vialcheck", "THIRD-PARTY-NOTICES.md", "LICENSE", "VERSION",
                  "share/doc/INSTALL.md",
                  "inventory/manifest.json", "inventory/SHA256SUMS",
                  "share/vialcheck/examples/empty.wasm"]


def sha256(path):
    digest = hashlib.sha256()
    with open(path, "rb") as handle:
        for chunk in iter(lambda: handle.read(65536), b""):
            digest.update(chunk)
    return digest.hexdigest()


def package_files(pkg):
    for path in sorted(pkg.rglob("*")):
        if path.is_file() and "inventory" not in path.relative_to(pkg).parts:
            yield path


def linked_libraries(binary):
    """Inspect the linked libraries with the native tool of the host:
    ldd on Linux, otool -L on macOS (Mach-O)."""
    system = platform.system()
    if system == "Linux":
        tool, args = "ldd", [str(binary)]
    elif system == "Darwin":
        tool, args = "otool", ["-L", str(binary)]
    else:
        return ["linked-library inspection is recorded on the qualifying host"]
    try:
        out = subprocess.run([tool] + args, capture_output=True,
                             text=True, timeout=30)
    except (OSError, subprocess.TimeoutExpired):
        return [f"{tool} unavailable on this host"]
    return [line.strip() for line in out.stdout.splitlines() if line.strip()]


def inventory(pkg, version, platform_name):
    files = sorted(package_files(pkg))
    sums = []
    entries = []
    for path in files:
        rel = path.relative_to(pkg).as_posix()
        digest = sha256(path)
        sums.append(f"{digest}  {rel}")
        entries.append({"path": rel, "sha256": digest})
    binary = pkg / "bin/vialcheck"
    manifest = {
        "schema_version": 1,
        "package": f"vialcheck-{version}-{platform_name}",
        "version": version,
        "platform": platform_name,
        "components": [dict(c, sha256=sha256(pkg / c.get("digest_of", c["path"])))
                       for c in COMPONENTS],
        "externals": EXTERNALS,
        "runtime": {
            "host_platform": f"{platform.system()}-{platform.machine()}",
            "target_platform": platform_name,
            "linked_libraries": linked_libraries(binary)
            if binary.is_file() else ["binary not present"],
        },
        "files": entries,
    }
    inventory_dir = pkg / "inventory"
    inventory_dir.mkdir(exist_ok=True)
    (inventory_dir / "SHA256SUMS").write_text("\n".join(sums) + "\n",
                                              encoding="utf-8")
    (inventory_dir / "manifest.json").write_text(
        json.dumps(manifest, indent=2, sort_keys=True) + "\n", encoding="utf-8")


def audit(pkg):
    problems = []
    pkg = Path(pkg)
    for required in REQUIRED_FILES:
        if not (pkg / required).is_file():
            problems.append(f"missing required file: {required}")
    notice = pkg / "THIRD-PARTY-NOTICES.md"
    if notice.is_file():
        text = notice.read_text(encoding="utf-8").lower()
        for pattern in REQUIRED_NOTICE_PATTERNS:
            if pattern.lower() not in text:
                problems.append(f"missing required notice component: {pattern}")
    sums_path = pkg / "inventory/SHA256SUMS"
    if not sums_path.is_file():
        problems.append("missing required file: inventory/SHA256SUMS")
    else:
        recorded = {}
        for line in sums_path.read_text(encoding="utf-8").splitlines():
            if not line.strip():
                continue
            digest, rel = line.split("  ", 1)
            recorded[rel] = digest
        actual = {p.relative_to(pkg).as_posix(): p for p in package_files(pkg)}
        for rel in sorted(set(actual) - set(recorded)):
            problems.append(f"unlisted file blocks the archive: {rel}")
        for rel in sorted(set(recorded) - set(actual)):
            problems.append(f"listed file is gone: {rel}")
        for rel in sorted(set(recorded) & set(actual)):
            if sha256(actual[rel]) != recorded[rel]:
                problems.append(f"digest mismatch blocks the archive: {rel}")
    manifest_path = pkg / "inventory/manifest.json"
    if manifest_path.is_file():
        manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
        components = {c["name"]: c for c in manifest.get("components", [])}
        binary = components.get("vialcheck")
        if binary and (pkg / binary["path"]).is_file():
            if sha256(pkg / binary["path"]) != binary["sha256"]:
                problems.append("digest mismatch blocks the archive: bin/vialcheck")
        for external in manifest.get("externals", []):
            if not external.get("obtain"):
                problems.append(f"missing obtaining guide for: {external.get('name')}")
    if problems:
        print("audit failed:")
        for problem in problems:
            print(f"  {problem}")
        return 1
    print("package audit passed")
    return 0


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="command", required=True)
    inv = sub.add_parser("inventory")
    inv.add_argument("package")
    inv.add_argument("--version", required=True)
    inv.add_argument("--platform", required=True)
    aud = sub.add_parser("audit")
    aud.add_argument("package")
    args = parser.parse_args()
    if args.command == "inventory":
        inventory(Path(args.package), args.version, args.platform)
        print(f"inventory written for {args.package}")
        return 0
    return audit(Path(args.package))


if __name__ == "__main__":
    sys.exit(main())
