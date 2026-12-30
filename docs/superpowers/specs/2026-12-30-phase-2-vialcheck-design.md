# VialCheck — Phase 2 design for daily development

**Approved · 30 December 2026**

[Phase 2 acceptance](../../prd/2026-12-30-phase-2-vialcheck.md)

A developer can check a change to a Blood project, give a specific open goal to
an external agent and verify the resulting release. A recipient can check the
evidence in a clean environment with an independently obtained verifier.
The human owner decides which behavior the program must satisfy.

## Architecture and data flow

```mermaid
flowchart TD
    Client["Developer, CI or external agent"] --> CLI["CLI and watch stream"]
    CLI --> Config["Resolved configuration and toolchain lock"]
    Config --> Build["Existing artifacts, project build or native frontend"]
    Build --> Intake["Validate manifest, provenance and capabilities"]
    Direct["Standalone WASM"] --> Intake
    Intake --> BIR["Checked BIR"]
    Intake --> WASM["Final WASM"]
    BIR --> Eval["BIR evaluator"]
    WASM --> Engines["Wasmtime and Endive"]
    Eval --> Compare["Compare scenarios, state and ordered effects"]
    Engines --> Compare
    Ref["Approved Lean specification"] --> Compare
    BIR --> IRProof["IR semantics and correspondence"]
    WASM --> WProof["WASM proof backend with external Talos"]
    IRProof --> Goals["Obligations per property and artifact"]
    WProof --> Goals
    Ref --> Goals
    Graph["Dependency graph and cache"] <--> Goals
    Goals --> Kernel["Lean kernel and axiom audit"]
    Kernel --> Evidence["Evidence, gaps and trust dependencies"]
    Compare --> Evidence
    Evidence --> Policy["Policy decision and baseline comparison"]
    Evidence --> Certificate["Certification and proof bundle"]
```

The graph describes the product boundary. Each stage preserves the input
identity, tool versions, observed results and failures. A new run gets its own
evidence directory. Publish a cache entry only after validating all outputs.
A cancelled or obsolete run cannot replace a newer result. Store references to
immutable inputs so that the original failure remains reproducible after a fix.

## Foundation and migration

Submit product changes through pull requests to RisorseArtificiali/VialCheck.
Maintain a migration map from source revision and paths to product paths.
Move each runtime dependency with its consumer. Replace research-relative
paths, private fixtures and phase-specific wrappers with product commands,
public examples and regression tests. Retain the reviewed contributor guide
with the first project layout and README.

Use `src/` for the CLI and shared engine, `frontends/` for language integration,
`runtimes/` for execution adapters, `lean/` for semantics and proofs, and
`schemas/` for public contracts. Keep examples, tests, benchmarks, integrations,
tools, packaging and documentation discoverable at the root. Keep local agent
settings and research ledgers outside public history.

Use Blood when its added complexity is low or moderate. Justify Rust per
component when its benefit exceeds the extra interface, build and maintenance
cost. Use Lean 4 for formal work. Keep errors observable across language
boundaries. Qualify Linux x86_64 and macOS Apple Silicon from the first build.
Run regression tests against both reference profiles and both public examples.
The external pilot inputs remain private. Compare the migration against the
Phase 1 evidence, including the partial extraction study.

## Project and frontend contract

`vialcheck` implies `verify` and the `development` profile. Support `quick`,
`ci`, `release` and named project profiles. `--release` selects `--profile release`.
Resolve explicit CLI choices over project settings over deterministic discovery.
Reject ambiguous selections. Show resolved values and their origin through
`config show`. Ordinary verification leaves project sources and settings intact.
`init` previews changes and supports unattended setup. `doctor` diagnoses
missing tools. `assess` reports supported, conditional and unsupported operations
with paths, locations and required contracts before proof work begins.

| Input | Meaning |
| --- | --- |
| `vialcheck.toml` | User intent, scope, build command, scenarios, references, profiles and policies |
| `vialcheck.lock` | Exact tool identities, versions, targets and digests needed to repeat a run |
| Artifact manifest | Actual artifact kinds, digests, compiler identity, flags, target, metadata origin and capture evidence |

Accept prebuilt artifacts, invoke an explicit project command or use the native
Blood frontend by default. Support build-only, reuse-only and forced rebuilds.
A standalone WASM module can use the shared WASM checks without Blood.
Validate the final WASM and checked BIR from one invocation per build profile.
Reject stale bytes and contradictory capture records. Preserve usable independent
checks when the common origin cannot be established.

A versioned frontend declares its capabilities, detects projects, resolves a
compatible toolchain and emits a manifest. Keep each IR's decoder, semantics,
layout and source mapping specific to its frontend. Share scenarios, diagnostics,
evidence and the WASM path. Exercise a minimal independent frontend in conformance
tests. Describe support from L0 (WASM), L1 (behavior), L2 (capture), L3 (IR proof)
to L4 (dual proof). Report actual coverage separately.

Prefer a suitable stock compiler. Supply a pinned isolated Blood toolchain for
missing capabilities. Compare its WASM against the original compiler across
the qualification suite. Record patch origin, limitations and the path to
retire each patch. Prepare upstream proposals early. External acceptance is
outside the release gate. Investigate MIR capture with the Rust WASM target,
dependency coverage, Anneal and the same approved Lean property in E3.

## Specification and proof lifecycle

Select functions, entry points or modules and compute their transitive closure.
A boundary call requires a contract or a coverage gap. Support pure deterministic
functions (A), bounded state machines (B) and typed effects with environment
contracts (C). Include checked integer arithmetic, calls, branches, bounded
iteration, structures, enums, bounded collections, memory, suspension and replay.
Expose the precise supported operations. E9 studies selected advanced constructs.

A person or an agent can write Lean or start from generated types, operations,
effects and goals. Display examples, edge cases, satisfiable preconditions,
vacuity checks and a diff of assumptions. An independent reviewer must expose
an unwanted behavior admitted by a deliberately weak specification. Record
human approval of the exact specification and assumption digests. A change
makes the affected results provisional until renewed approval. Integrate this
process with optional Git review and CI rules. Draft work never qualifies for
release. Generated mappings and agent proposals cannot grant approval.

Map concrete state into the approved domain through explicit Lean functions,
declarative mappings, deterministic inference or model-independent agent input.
For example, relate a u32 balance to a natural number with a range obligation.
Track source field, IR operation, WASM memory location, mapping version and
justification. Surface ambiguous and optimized layouts. A mapping needs proof
or an explicit trusted assumption. Both extensibility and supported-profile
automation are required. E1 measures how much each target can recover.

Generate initialization, step preservation, arithmetic, protocol and progress
goals. Each identifies a property, target digest, location, dependencies,
assumptions and resource limits. Try deterministic tactics, then expose residual
goals for external work. Repeating a check with the same inputs and resources
must reproduce the residual set. Check manual and generated proofs in Lean and
audit actual theorem types and axiom dependencies. Preserve a rejected proof,
an open goal, a resource limit and a verified counterexample as distinct results.

## Reference proofs and trust

Prove each required property on the captured BIR and final WASM models against
one approved revision. The Phase 1 ledger projection covered budget 10.
Extend the state relation to the required protocol fields and document all bounds.

- Preserve the budget, charge once at emission and keep spending monotonic.
  Commit ledger, state and outbox changes atomically in the model. A retry
  incurs a new charge. Retransmission retains its identity and cost.
- Require a positive outcome for success and keep terminal states absorbing.
  Preserve the audited branch history through rollback. Reconstruct the
  checkpoint prefix from replies without reissuing effects. Invalidate abandoned
  requests even if cancellation fails.
- Preserve effect order and suspend across restart. Match the active branch
  and request exactly once. A duplicate or stale reply leaves state unchanged
  and emits no effect.
- Prove progress and termination assuming replies or timeouts, fair execution
  of enabled progress steps, positive cost per retry cycle and no infinite
  rollback sequence without progress. Remove a reply and timeout to exhibit
  the required environmental premise.

Build a per-property trust graph over artifacts, contracts, mappings, tools,
assumptions and axioms. Distinguish assumed, tested, proved and unresolved
contracts. Propagate indirect dependencies. Contract tests check concrete
implementations. E9 studies formal discharge and composition.

Check both paths independently. Mutate BIR operands and WASM branch mappings
to test the checks. The capture record supplies compiler identity. The kernel
checks the theorem on its declared model. Keep the remaining translation and
projection assumptions visible. E10 evaluates per-instance certificates for
BIR-to-Lean translation and assesses WASM feasibility.

Use a replaceable formal WASM backend with a pinned external Talos checkout.
Evaluate a separate VialCheck-Talos integration and review actual source,
binary and bundle contents before distribution. Keep the formal backend
independent of Wasmtime and Endive, which have equal runtime status.

## Incremental execution and measurement

Key results by artifact or obligation, dependency digests, specification,
mapping, contracts, semantics, tactics, policies where relevant and toolchain.
Track direct and transitive changes. Retain independent verified entries.
Invalidate uncertain dependencies and corrupt entries. Reuse scoped evidence
only for the corresponding claim. Re-evaluate the release decision on current
inputs. Explain reuse and invalidation and provide a clean rerun.

The standalone CLI uses persistent disk storage. Watch mode coalesces changes,
identifies each run in JSONL and prevents obsolete results from becoming current.
Benchmark cold, unchanged, localized, transitive and unrelated changes on the
reference workstation and a resource-limited CI runner. Record workload hashes,
platform, version pins, CPU, peak memory, cache and bundle size. Separate
end-to-end time from proof time and deterministic from agent-assisted results.
Use the [calibration protocol](../../prd/2026-12-30-phase-2-vialcheck.md#measurement-contract).

## Scenarios and external agents

Import supported Blood tests and preserve IDs, preconditions, initial state,
ordered effects and expectations. Retain seeds, shrink with the same failure
predicate and save a replayable regression. Compare BIR, Wasmtime and Endive
step by step against each selected reference. Use exact equality by default.
Show equivalence rules, versions and exclusions. Preserve divergences even
when observation coverage is incomplete. Keep effect coverage policy distinct
from the chosen CLI profile.

Publish versioned JSON, watch JSONL and human views from the same result.
Expose stable goal IDs, minimal context, locations, assumptions, lemmas,
the last diagnostic, a reproducer and permitted next actions. Support selective
queries, affected checks and run differences. Ship portable skills for verification,
proof repair, divergence analysis and specification review. External harnesses
own model selection and scheduling. Qualify a cloud agent and a local Thinkingless agent
in separate empty sessions with the same defect and public tools. Measure
tokens by provider, interactions, retries and human interventions.

## Decisions and release evidence

Preserve three independent outputs. The verification result describes what
happened. The policy decides whether the run is usable for a profile.
Certification requires every required proof on each target, approved inputs,
valid artifact links and declared trust assumptions. A development pass can
coexist with incomplete certification. A baseline can reject lost proofs,
new assumptions, missing coverage or behavioral regressions.

Minimal bundles identify externally supplied artifacts and dependencies.
Portable bundles include permitted artifacts, models and tools. Both include
the approved revision, proofs, correspondence records, coverage, dependency
versions, trust graph and reproducible instructions. Verify in a clean environment
using independently obtained tools. Reject a substituted valid module, missing
proof or kernel rejection. Reserve versioned extension points for attestations.

Run PR builds and scheduled deep checks. Produce native archives, OCI images,
checksums, SBOM, third-party notices, notes and reference bundles from a tag.
Inspect actual contents including linked libraries, JARs and copied adapters.
Hold publication for human approval. Test clean installation using only the
README. Apply the same formal workflow to the policy and certification engine.
An independent verifier checks the resulting evidence to expose circular trust.

## Delivery sequence

Start E1–E6 with migration. Milestone 2.1 consumes the migrated interfaces.
Start independent test integration once intake works. After 2.2, proof work,
incremental execution and agent integration can proceed concurrently. Join
these paths in 2.6. Qualify the integrated release in 2.7. A study may document
a reproducible obstacle. Changing a mandatory outcome requires explicit owner
approval. The quantitative application pilot follows in Phase 3 and the full
Rust frontend in Phase 4.
