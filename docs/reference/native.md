# Native release packaging

`packaging/native/build.sh` builds a versioned native archive of the vialcheck
CLI with its inventory, checksums, license and third-party notices. The
archive runs the README example on a clean host after the documented external
prerequisites are obtained. The decision on what ships stays with
[the policy decision table](policy.md); packaging never promotes evidence.

## Build

```sh
bash packaging/native/build.sh VERSION PLATFORM OUT_DIR
# e.g. bash packaging/native/build.sh 0.1.0 linux-x86_64 ./dist
```

- `linux-x86_64` builds the CLI on this host through the standard `build.sh`.
- `darwin-arm64` assembles the supported macOS package from
  `VIALCHECK_DARWIN_BIN`, a CLI binary built on a macOS arm64 host. Without
  it the builder exits 3 with the precise qualification blocker; a supplied
  binary is packaged with `share/doc/DARWIN-PROVENANCE.txt` recording that
  native macOS installation is not yet qualified.

The acceptance verifier selects and asserts the actual host platform — it
verifies `linux-x86_64` on an x86_64 Linux host and `darwin-arm64` on an
Apple Silicon macOS host, asserting the manifest platform and the binary
format (ELF versus Mach-O) in both cases. The macOS run needs the two
environment prerequisites above plus `VIALCHECK_DARWIN_WASMTOOLS`, a macOS
arm64 `wasm-tools` binary for the README example:

```sh
VIALCHECK_DARWIN_BIN=/path/to/vialcheck-darwin-arm64 \
VIALCHECK_DARWIN_WASMTOOLS=/path/to/wasm-tools-darwin-arm64 \
    bash tests/acceptance/native/verify.sh OUT
```

On macOS the inventory inspects the Mach-O linked libraries with the native
`otool -L`; on Linux it uses `ldd`. The checksum, unlisted-file,
missing-notice and clean-install checks run in both paths.

The archive `vialcheck-VERSION-PLATFORM.tar.gz` and its `.sha256` checksum
land in `OUT_DIR`. The package contains `bin/vialcheck`, the README example
fixture (`share/vialcheck/examples/empty.wasm`), `LICENSE`,
`THIRD-PARTY-NOTICES.md`, `VERSION`, the install guide
(`share/doc/INSTALL.md`) and `inventory/` (`manifest.json` + `SHA256SUMS`).

## Install and run the README example

On a clean host, after obtaining the external prerequisites listed in
`share/doc/INSTALL.md` (the validate example itself needs none of them beyond
`wasm-tools`), extract the archive and run:

```sh
vialcheck-VERSION-PLATFORM/bin/vialcheck validate wasm \
    vialcheck-VERSION-PLATFORM/share/vialcheck/examples/empty.wasm
```

The validator prints `"verdict":"valid"` and exits zero.

## Inventory, checksums and notices

`packaging/notices.py inventory` hashes every package file into
`inventory/SHA256SUMS`, records the components (the CLI with its embedded
Lean, capture and policy assets; the blood `toml` dependency per
`package.lock`; the example fixture), the linked runtime libraries and the
required external components with their obtaining instructions.
`packaging/notices.py audit` re-verifies inside the extracted package:

- every file must be listed and match its recorded digest;
- `THIRD-PARTY-NOTICES.md` must be present and must name every required
  component;
- an unlisted file, a digest mismatch or a missing notice blocks the archive
  check with a distinct diagnostic.

## Acceptance

```sh
bash tests/acceptance/native/verify.sh OUT
```

builds the archive, audits it, installs it into a clean environment and runs
the README example, then manipulates two separate copies — a changed digest
and a removed required notice — plus an unlisted library, and requires the
audit to block each one with its own diagnostic.

## Limits

- Verified on Linux x86_64 (the full acceptance ran on an x86_64 Linux
  host). macOS arm64: the packaging and verification paths are implemented
  and the builder and verifier state their qualification blockers; the macOS
  run is not measured on this host and no macOS success is claimed. The
  exact runner invocation and prerequisites are the block above.
- The clean-host acceptance runs in a fresh environment on the build host
  (fresh extraction, empty environment, new home, checkout off the path); a
  separate-machine run is the coordinator's release step.
- The inventory records what the package ships and links; it is not a
  build-time SBOM of the compiler toolchain itself.
