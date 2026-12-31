# Onboarding verifier

Run from a clean checkout with Git, make, Python 3 and the pinned native Blood and wasm-tools prerequisites in the [root README](../../README.md#requirements).

```sh
bash tests/acceptance/onboarding/verify.sh
```

Pass a separate output directory as the first argument to retain the logs in a chosen location. The verifier records the revision, native platform and exact tool versions. It executes the marked README install, example and replay blocks from a tracked source copy with a fresh HOME. It checks the local file links in the README and onboarding guides.

The valid module returns exit 0. The truncated module returns exit 1 before the example restores the valid bytes and replays the same command. With a PATH that contains the installed CLI alone, validation returns `validator_unavailable` and exit 2. Adding the pinned wasm-tools back to that PATH restores exit 0.

The output directory contains the README transcript, the missing-tool and recovered JSON envelopes, and the revision and platform record. A successful run qualifies this exercise on the host recorded by the verifier. Native distribution and the release rehearsal have separate acceptance checks.
