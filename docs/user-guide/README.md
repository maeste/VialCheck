# User guide

VialCheck checks compiled artifacts against an approved model. Begin with the [native install and WASM example](../../README.md#build-and-install).

- [Configure a project and select a profile](configuration.md). Profiles choose settings and observation scope for a run.
- [Capture Blood BIR and WASM from the same build](../reference/capture.md) and [check the frontend levels](../reference/frontend.md). Valid WASM is a structural observation. Runtime comparisons and formal proofs add separate evidence.
- [Create and review a Lean specification](../reference/spec.md), [record owner approval](../reference/approval.md) and [check a proof obligation](../reference/tactics.md). Keep assumptions and trust dependencies visible in the [trust graph](../reference/trust.md).
- [Inspect verification, policy and certification outcomes](../reference/policy.md). Certification depends on evidence and approvals.
- [Replay a received proof bundle](independent-verification.md) with an independently obtained checker and verify the artifact and specification bindings.

The supported capture paths, tools and measured platforms are listed in the [capture guide](../reference/capture.md).
