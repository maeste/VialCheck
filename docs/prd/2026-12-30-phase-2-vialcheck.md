# VialCheck — Phase 2 requirements for daily development

**Approved scope · 30 December 2026**

[Design](../superpowers/specs/2026-12-30-phase-2-vialcheck-design.md)

## Problem and goal

A developer needs fast feedback on a real program. A release reviewer needs
evidence for the bytes they receive. Existing research demonstrates one bounded
rollback property on two artifact models. The release must let a developer
apply this workflow to a supported project with its own tests and specification.

Success requires all mandatory outcomes, including partial automation for
supported programs. Each experiment must produce a reproducible assessment,
negative control, limitations and decision. A demonstrated obstacle can complete
a feasibility study. It cannot satisfy a separate delivery requirement. The
owner must approve any reduction in scope.

## Approved decisions

| ID | Decision and reason |
| --- | --- |
| 01 | Require extensibility and supported-profile automation. E1 measures the hard mappings early. |
| 02 | Ship an independent Apache-2.0 product so users can build from a clean public checkout. |
| 03 | Default to development verification and make full release checks explicit to keep iteration fast. |
| 04 | Combine discovery, declarative settings and initialization to support gradual adoption. |
| 05 | Accept existing artifacts, project builds and native Blood builds through a common manifest. |
| 06 | Manage isolated Blood instrumentation and detect stock capabilities to retire patches safely. |
| 07 | Test the frontend contract independently and probe Rust early to catch Blood-specific assumptions. |
| 08 | Accept manual and generated specifications. Keep approved Lean authoritative and study higher-level input. |
| 09 | Review weak statements independently and bind human approval to exact premises to prevent silent weakening. |
| 10 | Support manual, declarative, inferred and agent-assisted correspondence with visible trust status. |
| 11 | Generate obligations and use deterministic tactics before external repair. Study solver witnesses separately. |
| 12 | Cover pure code, bounded state machines and typed effects. Assess readiness and study advanced constructs. |
| 13 | Permit partial verification with tested contracts and indirect trust dependencies. Study formal composition. |
| 14 | Audit both translation paths and study a BIR correspondence certificate to reduce trust. |
| 15 | Deliver minimal and portable bundles with independent verification. Study offline delivery and reserve signatures. |
| 16 | Reuse by artifact, function and obligation with conservative invalidation. Study proved equivalence. |
| 17 | Calibrate absolute and relative limits so latency and automation are measurable. |
| 18 | Supply a standalone CLI and watch stream. Measure a daemon before committing to its cost. |
| 19 | Give external agents selective diagnostics and portable skills. Qualify cloud and local repairs. |
| 20 | Keep evidence, policy and certification distinct and detect lost guarantees against a baseline. |
| 21 | Isolate the external Talos toolchain behind a replaceable backend and assess separate distribution. |
| 22 | Import tests, generate and shrink cases. Study property extraction with explicit review of lost constraints. |
| 23 | Support source, binaries, managed tools and OCI on the required platform matrix. |
| 24 | Run PR, scheduled and release checks. Prove the policy and certification engine to exercise the product. |
| 25 | Deliver eight milestones and fourteen investigations with explicit dependencies and independent evidence. |

## Measurement contract

These candidate limits apply to fixed, versioned workloads. E5 must publish the
fixtures, hardware, software, concurrency, repetitions and cache states before
qualification. Record the owner's confirmation or revised limits with rationale.
Until then the approved candidates are the comparison baseline.

| End-to-end operation | Candidate P95 |
| --- | ---: |
| Assess | 2 s |
| Unchanged verification | 1 s |
| Quick after a local edit | 3 s |
| Development after a local edit | 10 s |
| Full cold BIR check | 60 s |
| Complete CI profile | 5 min |
| Complete release profile | 15 min |

Measure pure functions, a complete reference machine and a modular application
with external effects. Publish sorted raw samples, run counts, failures and the
nearest-rank 95th percentile per workload and host. Pair a local edit with a
fresh full run on the same resulting inputs. Measure reuse as valid reused
obligations divided by required obligations. Measure reduction as one minus
incremental time divided by full time. Candidate floors are 90% reuse and 80%
time reduction. Measure deterministic proofs divided by all required obligations
for each supported class. Candidate floors are 95% for A, 80% for B and 60%
for C. Report external assistance separately. An empty denominator must be
reported as unavailable. Require 100% verdict agreement and zero invalid reuse
under every calibration.

## Acceptance and evidence

Each criterion has one primary issue. Each issue includes tests, user or
contributor instructions and an executable verifier with negative controls.
Record the full tested revision, command, prerequisites, exit code, relevant
input identities and evidence for each check. Validate the integrated revision.
A missing mandatory check prevents an unconditional release verdict.

The platform matrix requires native Linux x86_64 and macOS Apple Silicon.
Linux ARM64 and WSL2 are desirable. Apply native checks on both required
hosts and record container host and target architectures separately.

## 2.0 Product foundation and migration

Install VialCheck from an independent checkout and reproduce the qualified behavior. Start E1–E6 in parallel. Use the product on a clean host and establish the migration baseline.

**Inputs.** Phase 1 results, reference programs and the pinned capture toolchain.

### Establish the product checkout and first executable example

- [ ] **2.0-01** A clean checkout builds and installs vialcheck and validates a public WASM example using only the README.
- [ ] **2.0-02** A truncated module fails with a diagnostic. Removing the research checkout leaves the example usable.
- [ ] **2.0-03** The root documents purpose, minimum use, component relationships, license, governance, contribution steps and agent conventions.

### E1 Measure automatic correspondence on both targets

- [ ] **2.0-04** The study compares inferred and reviewed BIR and WASM mappings for both profiles and records recovery rates and cost.
- [ ] **2.0-05** A swapped field or lost optimized layout is detected or explicitly reported as unresolved.
- [ ] **2.0-06** The report gives separate reproducible recovery decisions for BIR and WASM and identifies blockers to required automation.

### E2 Assess stock Blood and prepare upstream proposals

- [ ] **2.0-07** A pinned stock compiler and an instrumented compiler have a repeatable capability matrix for both build profiles.
- [ ] **2.0-08** An unsupported capture request exposes the missing capability and cannot claim a common build.
- [ ] **2.0-09** The study supplies proposal drafts, patch retirement tests and a comparison of emitted WASM bytes.

### E3 Test the frontend boundary with Rust MIR and Anneal

- [ ] **2.0-10** The study records MIR and WASM capture provenance, crate coverage and Anneal compatibility or the exact obstacle for each.
- [ ] **2.0-11** A mismatched module is rejected wherever pairing succeeds. Missing dependency coverage is visible.
- [ ] **2.0-12** The report records manifest interoperability, Wasmtime and Endive observations and the effort to reuse the Lean property.

### E4 Determine the external Talos integration boundary

- [ ] **2.0-13** The study records the pinned Talos and Lean versions, attempted replay and exact integration inputs and outputs.
- [ ] **2.0-14** An archive audit detects a seeded unapproved compiled module.
- [ ] **2.0-15** A distribution recommendation identifies what may ship, what remains external and which questions require review.

### E5 Calibrate daily development workloads and thresholds

- [ ] **2.0-16** A repeatable protocol identifies the reference workstation, limited CI runner, workload digests, resources, repetitions and cache state.
- [ ] **2.0-17** Invalid samples and unavailable checks remain visible. A replay of raw timings reproduces the reported percentiles.
- [ ] **2.0-18** The study records baseline data, each candidate limit and a proposed confirmation or adjustment for owner review.

### E6 Probe the native Apple Silicon toolchain

- [ ] **2.0-19** The report distinguishes native Apple Silicon execution from emulation and records each tool result.
- [ ] **2.0-20** A wrong-architecture binary or absent dependency produces a targeted diagnostic.
- [ ] **2.0-21** The report lists reproducible blockers and remediation for full macOS support.

### Run pull request checks on both required platforms

- [ ] **2.0-22** Each pull request runs applicable checks on both native platforms and records actual architecture and versions.
- [ ] **2.0-23** A broken README command and an invalid schema fail their respective checks.
- [ ] **2.0-24** A contributor can run the same checks from the published guide and identify the failing job.

### Migrate capture, manifest validation and the BIR evaluator

- [ ] **2.0-25** Both profiles yield checked BIR and final WASM from one invocation each with independently validated digests.
- [ ] **2.0-26** Stale artifacts, conflicting capture records and unknown BIR operations fail the affected checks explicitly.
- [ ] **2.0-27** The guide reproduces the reference capture and identifies which type and effect data came from the caller.

### Migrate stateful comparison and replay on both WASM engines

- [ ] **2.0-28** BIR, Wasmtime and Endive reproduce both public examples with exact comparison by default and visible versioned exceptions.
- [ ] **2.0-29** A changed argument, reversed request or missing reply identifies the first affected step. An internal bypass stays unverified.
- [ ] **2.0-30** The report retains independent references, raw errors, exclusions and the configured effect coverage outcome.

### Qualify migration against the Phase 1 baseline

- [ ] **2.0-31** Both profiles reproduce 49 cases each on all three engines. Both public examples and lightweight and portable replay pass.
- [ ] **2.0-32** The reference rollback proofs replay with external tools and reject the changed property. The accepted partial D2 result stays explicit.
- [ ] **2.0-33** The migration map accounts for the Phase 1 evidence and documents clean builds without research paths on both required platforms.

## 2.1 CLI, toolchains and frontend contract

Assess a user project, resolve its toolchain and verify a reproducible build through a versioned frontend. Support project adoption and independently testable frontend boundaries.

**Inputs.** Migrated intake and runtime interfaces plus the early frontend and toolchain findings.

### Version the frontend contract and conformance suite

- [ ] **2.1-01** Blood and an independent minimal frontend pass the same contract tests and distinguish L0 through L4 capabilities from actual coverage.
- [ ] **2.1-02** An incompatible schema or unknown mandatory capability is rejected with a field location.
- [ ] **2.1-03** A standalone WASM run succeeds without Blood and reports the unavailable IR path.

### Manage pinned toolchains and isolated Blood instrumentation

- [ ] **2.1-04** A clean install restores the locked toolchain and shows versions, target, capabilities and integration strategy.
- [ ] **2.1-05** A bad digest or interrupted update preserves the last usable installation. The system compiler remains intact.
- [ ] **2.1-06** The qualification suite compares stock and instrumented WASM for both profiles and reports any difference before acceptance.

### Resolve project settings and verification profiles

- [ ] **2.1-07** Bare vialcheck selects development and verify. The release shortcut matches the release profile. Quick, CI and custom profiles resolve deterministically.
- [ ] **2.1-08** Ambiguous discovery and conflicting options fail with actionable diagnostics. Verification preserves project files.
- [ ] **2.1-09** An unattended initialization and a second run preserve existing choices and show their origins.

### Unify prebuilt, delegated and native Blood builds

- [ ] **2.1-10** Native Blood is the default for detected projects. Prebuilt inputs, a delegated command and a native build yield comparable reports.
- [ ] **2.1-11** A failed rebuild cannot reuse stale artifacts. Reuse-only mode refuses an incompatible pair.
- [ ] **2.1-12** The guide demonstrates build-only, forced rebuild and reuse-only execution with recorded invocation identities.

### Report verification readiness and boundary calls

- [ ] **2.1-13** Assess identifies supported operations, contract requirements and unsupported constructs by location before proof search.
- [ ] **2.1-14** A dynamic operation outside the supported profile is reported with the affected entry point.
- [ ] **2.1-15** A mixed project has matching human and structured counts and a reproducible documented assessment.

## 2.2 Specification and verification framework

Check user-defined and automatically generated obligations against a reviewed Lean specification. Extend verification to user programs and approved contracts.

**Inputs.** The versioned frontend, assessment output and capture evidence.

### Generate editable Lean specifications for user projects

- [ ] **2.2-01** A pure function, a state machine and a typed-effect project accept handwritten and generated Lean specifications.
- [ ] **2.2-02** Repeated generation preserves user edits and reports an unsupported type with its source location.
- [ ] **2.2-03** Generated declarations remain drafts and expose their source and assumptions for review.

### Review, approve and invalidate specification revisions

- [ ] **2.2-04** A reviewer exposes an unwanted behavior and an impossible precondition in a weak proposal before a human approves a corrected revision.
- [ ] **2.2-05** A changed premise or statement invalidates affected approvals. Provisional checks remain usable in development and excluded from release.
- [ ] **2.2-06** Both manual and agent proposals follow the same auditable path with optional Git and CI enforcement.

### Select verification boundaries and exercise external contracts

- [ ] **2.2-07** Selecting the core finds both direct and indirect boundary calls and lists each assumption by property.
- [ ] **2.2-08** An out-of-profile call without a contract blocks full certification. A violating provider fails the contract test.
- [ ] **2.2-09** The guide and report distinguish assumed, tested, proved and unresolved contract status for explicit effects, internal providers and imports.

### Translate explicit and declarative mappings into Lean

- [ ] **2.2-10** Both mapping forms yield checked range obligations and the same approved ledger interpretation.
- [ ] **2.2-11** A swapped field, out-of-range value or missing operation blocks the affected correspondence.
- [ ] **2.2-12** The report identifies the mapping revision and distinguishes proved links from trusted assumptions.

### Infer mappings and expose ambiguous links to agents

- [ ] **2.2-13** The supported examples automatically recover concrete BIR and WASM correspondences on both profiles with recorded evidence.
- [ ] **2.2-14** An ambiguous layout remains open until an explicit mapping is validated. An agent proposal cannot approve itself.
- [ ] **2.2-15** A fresh external client can retrieve, repair and validate a missing link with the same versioned CLI contract.

### Generate proof obligations across supported program classes

- [ ] **2.2-16** Pure functions, bounded machines and effectful programs produce traceable obligations on the declared profile.
- [ ] **2.2-17** An unbounded operation without a contract leaves an explicit coverage gap. No goal disappears silently.
- [ ] **2.2-18** Two runs with identical inputs generate the same obligations and preserve goal IDs across independent edits.

### Resolve obligations and audit residual goals

- [ ] **2.2-19** Manual and generated proofs pass the kernel. Identical inputs and declared limits yield the same residual goals.
- [ ] **2.2-20** Timeout, memory exhaustion, open goal, rejected proof and validated counterexample produce distinct reasons and evidence.
- [ ] **2.2-21** The CLI lists, explains, exports and checks an individual goal and records deterministic automation separately from assistance.

### Qualify extensible and automated user verification

- [ ] **2.2-22** A developer checks a separate project using supplied contracts and mappings and repeats the supported path with automated extraction and goal generation.
- [ ] **2.2-23** A seeded overflow or duplicate effect is caught and the corrected program passes with the approved specification unchanged.
- [ ] **2.2-24** The report separates automated work, manual mappings and residual assumptions for each supported class and target.

### E7 Evaluate declarative property input

- [ ] **2.2-25** The study compares the generated and handwritten statements and records semantic differences.
- [ ] **2.2-26** An ambiguous numeric type or inconsistent domain is rejected or identified as a limitation.
- [ ] **2.2-27** The report gives an adoption decision and confirms that Lean approval governs certification.

### E8 Evaluate external counterexample search

- [ ] **2.2-28** The study records search cost and independent replay for candidate counterexamples or a reproducible blocker.
- [ ] **2.2-29** An assignment outside the input domain cannot refute the property. Solver timeout leaves it open.
- [ ] **2.2-30** The report distinguishes a reproduced witness from solver output and defers external proof reconstruction.

### E9 Test advanced constructs and component composition

- [ ] **2.2-31** The study records supported operations and gaps for each selected construct with a reproducible fixture.
- [ ] **2.2-32** A weaker provider guarantee fails to discharge the stronger client assumption.
- [ ] **2.2-33** The report assesses separate component proofs and records which dependencies remain trusted.

## 2.3 Reference proofs and trust

Prove reference safety and conditional progress on both artifacts and expose the trust graph. Check both target models under explicit assumptions.

**Inputs.** Approved specifications, mappings, obligations and the external backend study.

### Provide a replaceable formal WASM backend with external Talos

- [ ] **2.3-01** External Talos checks a pinned reference module. A second test backend exercises the same interface.
- [ ] **2.3-02** A missing tool, unsupported import and proof rejection have distinguishable results without changing runtime observations.
- [ ] **2.3-03** The guide identifies which components the user supplies and records the separate integration decision.

### Prove ledger and terminal safety on both targets

- [ ] **2.3-04** Both targets prove conservation, monotonic spending, atomic emission, correct retry charges, success only after a positive result and absorbing terminal states under one approved revision.
- [ ] **2.3-05** Refund on rollback, double debit on retransmission and success without a positive result each fail a targeted control.
- [ ] **2.3-06** The audit records arithmetic bounds, allowed transitions and the exact theorem types for both artifacts.

### Prove prefix reconstruction and branch safety

- [ ] **2.3-07** Both models reconstruct every allowed prefix without re-emitting effects or reversing prior charges.
- [ ] **2.3-08** A duplicate emission and a restored abandoned request violate the property even when cancellation fails.
- [ ] **2.3-09** The proof report exposes the checkpoint, branch and history assumptions used on each path.

### Prove effect order and response identity across restart

- [ ] **2.3-10** Both proofs cover ordered effects, persistent suspension and exactly one accepted response for the active branch and request.
- [ ] **2.3-11** A stale or duplicate response preserves state and emits no new effects. A reordered trace fails the control.
- [ ] **2.3-12** Evidence identifies each environmental premise and the observed and proved parts of the protocol.

### Prove conditional progress and termination

- [ ] **2.3-13** The kernel accepts progress and termination on both paths with explicit environmental premises.
- [ ] **2.3-14** A trace with neither reply nor timeout exposes the missing assumption. An infinite rollback trace falls outside the declared domain.
- [ ] **2.3-15** The report links each progress premise to its property, bound and negative example.

### Expose the transitive trust graph and validate both mappings

- [ ] **2.3-16** The CLI exposes direct and indirect assumptions, trusted tools and actual axioms for each property and artifact.
- [ ] **2.3-17** A reversed debit operand and a substituted WASM rollback branch fail separate independent checks.
- [ ] **2.3-18** The audit identifies the Phase 1 trusted steps now checked and documents the remaining manual correspondences.

### E10 Test per-artifact translation certificates

- [ ] **2.3-19** The study reports what the checker establishes and the premises it still trusts for one captured translation.
- [ ] **2.3-20** Reversing debit operands or substituting a model is rejected or documented as a concrete obstacle.
- [ ] **2.3-21** The report assesses WASM feasibility and identifies the additional proof required to remove trust in the translator.

## 2.4 Incremental verification and performance

Return correct incremental results with reproducible latency and resource measurements. Qualify selective reuse under measured edits.

**Inputs.** Versioned goals, trust dependencies and calibrated workloads.

### Cache complete artifacts and individual checked proofs

- [ ] **2.4-01** The standalone CLI reuses an unchanged run and an independent function proof after restarting.
- [ ] **2.4-02** A corrupt digest, partial write or competing producer cannot publish invalid evidence.
- [ ] **2.4-03** The cache report distinguishes a complete artifact result from a reused individual obligation.

### Invalidate transitive dependencies and explain reuse

- [ ] **2.4-04** Changing an indirect premise invalidates every affected proof and preserves a disjoint verified function.
- [ ] **2.4-05** Unknown dependencies force conservative recomputation. A clean rerun agrees on all regression verdicts.
- [ ] **2.4-06** Cache status, per-goal explanations and a run without cache are available from the CLI.

### Stream consistent incremental results in watch mode

- [ ] **2.4-07** A watched change emits start, affected results and completion events tied to the correct revision.
- [ ] **2.4-08** A slow prior run cannot overwrite the latest result. A broken input recovers on the next valid edit.
- [ ] **2.4-09** An external reader reconstructs the same final verdict as a clean one-shot run.

### Qualify incremental correctness and daily latency

- [ ] **2.4-10** All regression verdicts agree with clean runs. The count of invalid reuses is zero.
- [ ] **2.4-11** Measured latency, reuse, time reduction and automation satisfy every owner-confirmed limit on the declared workloads.
- [ ] **2.4-12** The report records resources, cache and bundle sizes when available, interventions, failures and sample identities.

### E11 Test reuse after a proved refactoring

- [ ] **2.4-13** The report measures equivalence proof cost and reuse scope for each transformation.
- [ ] **2.4-14** A changed boundary condition prevents reuse without a valid proof.
- [ ] **2.4-15** The study documents residual assumptions and keeps uncertain dependencies conservative.

### E12 Measure a persistent verifier against disk cache

- [ ] **2.4-16** The study gives comparable latency and memory measurements or identifies the exact blocker.
- [ ] **2.4-17** A toolchain change and an interrupted request cannot present a stale result as current.
- [ ] **2.4-18** The recommendation weighs measured benefit against invalidation and recovery costs.

## 2.5 Agent and testing ecosystem

Import and minimize failures and qualify autonomous repairs by cloud and local agents. Make project tests and autonomous repairs reproducible.

**Inputs.** Validated artifacts, scenarios, proof diagnostics and specification review.

### Convert supported Blood unit tests into canonical scenarios

- [ ] **2.5-01** The documented subset imports repeatably and preserves IDs and observed expectations on BIR, Wasmtime and Endive.
- [ ] **2.5-02** A case that requires an unavailable fixture is reported with its source location and excluded explicitly.
- [ ] **2.5-03** A changed expected value yields the first divergence and replays with the same original case.

### Generate, shrink and save differential regressions

- [ ] **2.5-04** A fixed seed produces the same cases across supported runs and exposes a seeded boundary defect.
- [ ] **2.5-05** Shrinking retains the same divergence and never admits an input outside a dependent generator bound.
- [ ] **2.5-06** The reduced case replays after restart and passes on the corrected implementation.

### Expose selective diagnostics and stable machine output

- [ ] **2.5-07** A consumer reconstructs each terminal verdict from versioned JSON and retrieves one goal without the full project history.
- [ ] **2.5-08** A stale goal ID is detected. A timeout and a checked counterexample have separate causes and actionable next steps.
- [ ] **2.5-09** An unrelated edit preserves stable identifiers and the response excludes unrelated source context.

### Ship portable agent workflows and examples

- [ ] **2.5-10** Four portable skills and the agent guide exercise verification, repair, divergence analysis and specification review.
- [ ] **2.5-11** A proposed relaxation goes through human approval and cannot silently replace the accepted property.
- [ ] **2.5-12** An external harness can follow the examples with public interfaces and no embedded orchestration.

### Qualify independent cloud and local agent repairs

- [ ] **2.5-13** Each agent independently identifies and repairs the defect using public tools and reruns the affected checks successfully.
- [ ] **2.5-14** The approved specification and assumptions have the same digest before and after each repair. A weakened candidate is rejected.
- [ ] **2.5-15** The report separates provider token counts, context limits, actions, retries and human interventions without publishing private transcripts.

### E13 Revisit property extraction from restricted Blood generators

- [ ] **2.5-16** The study compares fidelity and effort on the same restricted domain across deterministic and assisted approaches.
- [ ] **2.5-17** Budgets and costs (11, 3) and (10, 11) expose widened domains. Missing generator metadata stays explicit.
- [ ] **2.5-18** A reviewer can trace every candidate to its test and see that each remains provisional.

## 2.6 Certification and distribution

Package verifiable evidence and prepare native and OCI release candidates with distinct policy decisions. Distinguish policy from assurance and distribute the evidence.

**Inputs.** Checked proofs, trust graph, baseline comparisons and verified runtime evidence.

### Separate verification, policy and certification decisions

- [ ] **2.6-01** A development policy can pass with an unresolved WASM goal while certification stays incomplete.
- [ ] **2.6-02** Refutation, an unapproved premise, a missing proof or a rejected proof prevents full certification even under a permissive policy.
- [ ] **2.6-03** The report retains conflicting observations, tested versus assumed dependencies and causes for skipped or unavailable checks.

### Detect regressions in verification guarantees

- [ ] **2.6-04** A configured baseline blocks a newly open proof or new unapproved assumption and shows the affected property.
- [ ] **2.6-05** Removing a property or changing its target cannot hide a regression. A missing baseline is diagnosed.
- [ ] **2.6-06** A clean improvement reports added guarantees without modifying historical evidence.

### Produce a minimal proof bundle and independent replay

- [ ] **2.6-07** The default bundle includes the trust graph and can be verified in a clean environment with independently obtained tools and identified external inputs.
- [ ] **2.6-08** A different valid WASM module, missing proof and kernel-rejected theorem each prevent certification.
- [ ] **2.6-09** The recipient reproduces both target decisions and traces every required property to the approved revision and assumptions.

### Export portable proof bundles with explicit inclusion rules

- [ ] **2.6-10** Portable verification reproduces the minimal bundle verdict with all required external inputs declared.
- [ ] **2.6-11** An omitted mandatory file, mismatched digest or unsafe path fails verification. A restricted fixture stays outside the archive.
- [ ] **2.6-12** The recipient guide and inventory distinguish included, optional and externally resolved inputs.

### Package native releases and inventory redistributed components

- [ ] **2.6-13** Both native packages install and run the README example on clean native machines.
- [ ] **2.6-14** An unlisted library or missing required notice blocks the archive check.
- [ ] **2.6-15** Each archive has a verified SBOM, checksums, license inventory and a guide to obtaining external dependencies.

### Build and check OCI distributions

- [ ] **2.6-16** The documented OCI command runs the public verification example from a clean mounted project.
- [ ] **2.6-17** A missing required tool produces a specific diagnostic. No private checkout or unapproved Talos component appears in the image.
- [ ] **2.6-18** The image has a repeatable build recipe, identity, component inventory and toolchain instructions.

### Automate tagged releases and scheduled qualification

- [ ] **2.6-19** A tag rehearsal produces the complete version-matched release inventory and a repeatable deep-check report.
- [ ] **2.6-20** A failed mandatory check or absent human approval prevents publication.
- [ ] **2.6-21** A maintainer can inspect every artifact and reproduce the release decision without publishing the rehearsal.

### E14 Evaluate isolated offline verification

- [ ] **2.6-22** The study records offline results, external inputs and archive size with a reproducible procedure.
- [ ] **2.6-23** An absent pinned input fails explicitly and never triggers a hidden network download.
- [ ] **2.6-24** The report evaluates an offline archive and OCI delivery and lists blockers to self-contained verification.

## 2.7 Product qualification and release

Verify the policy engine, rehearse the user journey and audit all evidence before release approval. Establish technical readiness and retain the publication decision.

**Inputs.** The integrated release candidate and all study records.

### Prove VialCheck policy and certification safety

- [ ] **2.7-01** The kernel checks that invalid cache entries, provisional specifications, refutations and changed artifacts cannot justify full certification.
- [ ] **2.7-02** A permissive policy preserves unresolved proof status. A mutated decision that promotes an open goal fails the check.
- [ ] **2.7-03** An independent audit links proofs to actual engine bytes and states the residual circular trust assumptions.

### Qualify clean installation and contributor documentation

- [ ] **2.7-04** A new user follows the README alone to install, run, interpret a failure and replay a correction on Linux x86_64 and Apple Silicon.
- [ ] **2.7-05** A missing dependency points to the exact recovery instruction. All public examples and internal links pass automated checks.
- [ ] **2.7-06** The documentation explains why the product exists, its technical relationships, supported profiles, contribution workflow and limits.

### Rehearse the complete verification and distribution workflow

- [ ] **2.7-07** A reviewer reproduces the complete user journey on both required platforms with exact source and artifact identities.
- [ ] **2.7-08** An unapproved assumption change, a substituted module and a missing response each produce the expected distinct outcome.
- [ ] **2.7-09** The report includes calibrated performance, final bundle sizes, platform parity, dependency inventory and agent evidence.

### Audit all Phase 2 requirements and record release readiness

- [ ] **2.7-10** The machine index covers all eight milestones and fourteen investigations with no missing or duplicate criterion IDs.
- [ ] **2.7-11** Removing a mandatory receipt or substituting a study for a required feature blocks unconditional readiness.
- [ ] **2.7-12** The report separates technical readiness from the owner's authorization to publish and records the exact release candidate.

## Scope and owner decisions

The quantitative pilot is in Phase 3. The full Rust/MIR frontend is in Phase 4.
Later work includes general trace equivalence, signed bundles, formal translator
correctness, solver proof reconstruction, native WASM semantics, LSP and native
Windows support. External agents own orchestration. The product certifies
specific properties under stated assumptions.

The product owner resolves material obstacles to required automation, confirms
calibrated limits and authorizes publication. The release lead records the
distribution boundary from E4 before packaging. The pilot lead selects the
external component in Phase 3.
