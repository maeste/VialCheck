# Third-party notices and redistributed-component inventory

This package contains the VialCheck reference tool. VialCheck is licensed
under the Apache License 2.0; the full text ships with the package as
`LICENSE`.

## Redistributed components

| component | what it is | license | source |
|---|---|---|---|
| `vialcheck` | the native CLI built from the pinned VialCheck revision; embeds the Lean proof driver, tactics and audit assets, the capture validation script, the capture contract and project frontend assets, and the policy decision table | Apache-2.0 (`LICENSE`) | built by `packaging/native/build.sh` from this repository |
| `toml` | the Blood `toml` dependency, linked into `vialcheck` (package.lock: v0.1.0, `refs/tags/v0.0.26`, commit `5e39bf1df33b6f948a10ad29dc8060682bf0233d`) | Apache-2.0 as distributed by the blood project | https://github.com/anomalyco/blood |
| `empty.wasm` | the README example fixture (`share/vialcheck/examples/empty.wasm`) | Apache-2.0 (`LICENSE`) | `tests/acceptance/foundation/empty.wasm` |

## Required external components (not distributed — obtain separately)

These are required at runtime but are **not** part of this package. Each
entry names where to obtain it; the license is the one declared upstream.

| component | used for | obtain | license (declared upstream) |
|---|---|---|---|
| `blood` 0.0.26 with the extracted std-store | pinned compiler and standard store for capture, proofs and the pipeline | https://github.com/anomalyco/blood/releases/tag/v0.0.26 | Apache-2.0 (blood project) |
| `wasm-tools` 1.251.0 | WASM parsing, printing and validation | https://github.com/bytecodealliance/wasm-tools/releases | Apache-2.0 WITH LLVM exceptions |
| `lean` (Lean 4) | proof checking; version pinned by the toolchain lock | https://leanprover-community.github.io/getstarted.html | Apache-2.0 (Lean project) |
| `clang`/`lld` and the GCC development runtime (`crtbeginS.o`, `crtendS.o`, `libgcc`, `libgcc_s`) | native builds during capture | https://releases.llvm.org or the distribution compiler packages | Apache-2.0 WITH LLVM exceptions (LLVM); GPL with runtime exception (libgcc) |
| `wasmtime` | WASM execution for differential replay | https://wasmtime.dev | Apache-2.0 WITH LLVM exceptions |
| Endive JARs (optional replay engine) | optional third replay engine | provided by the replay qualification environment | per the Endive distribution |

## Verification of this inventory

`inventory/manifest.json` records the components above with their SHA-256
digests, every package file, the linked runtime libraries of `bin/vialcheck`
and the obtaining instructions. `inventory/SHA256SUMS` hashes every file.
`packaging/notices.py audit` re-verifies both inside the extracted package
and blocks the archive on an unlisted file, a digest mismatch or a missing
required notice.
