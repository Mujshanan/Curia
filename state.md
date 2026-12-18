# Curia State

Last updated: 2026-12-18  
Branch: feat/curia-001-trusted-resolution-court  
Milestone: CURIA-001 — Trusted Resolution-DAG Court

## Current status

- [x] Repository identity established: Curia is the trusted verification/adjudication system.
- [x] Initial architecture boundary documented.
- [x] CURIA-001 threat model drafted.
- [x] CURIA-001 verification contract drafted.
- [x] Resolution-DAG v1 canonical wire contract drafted.
- [x] RMC-PRA-004 valid and forward-reference fixtures imported.
- [ ] Wire contract reviewed and formally frozen.
- [ ] Full adversarial fixture suite added.
- [ ] Raw-byte-bounded parser implemented.
- [ ] Independent canonical admission and cost accounting implemented.
- [ ] Receipt binding/authentication profile specified and implemented.
- [ ] Fuel-bounded Lean resolution checker implemented.
- [ ] Resolution soundness theorem proved.
- [ ] Energy Court decision record implemented.
- [ ] Adversarial and differential tests passing.
- [ ] CI and release controls established.

## Verified baseline

At the start of this milestone, main contained only README.md and one initial commit. No implementation, Lean project configuration, CI workflow, or pull requests were present.

## Architecture

- RMC is an untrusted certificate producer.
- Curia independently parses, admits, prices, authenticates, and checks certificates.
- CAP remains the broader proof-construction/composition framework.
- Contracta remains the contract-semantics/execution-validation project.
- GATTS manages adaptive computation, not truth.
- CAL remains independent engineering/computational assurance.

## Security invariants

1. Raw input byte cap precedes decoding.
2. Cost is computed independently; producer-reported cost is non-authoritative.
3. Receipt evidence is bound to the exact claim, certificate, policy, and revision context.
4. No checker invocation after failed admission or an over-budget decision.
5. No COMMIT after fuel exhaustion, timeout, unsupported input, or incomplete checking.
6. Every committed decision binds exact artifact and implementation versions.
7. Cryptographic security assumptions are stated, not claimed as Lean theorems.

## Progress accounting

Percentages below are estimates of milestone scope, not measured runtime or test completion. Specification work must not be mistaken for implementation.

- Wire-format specification: drafted; pending review/freeze.
- Shared fixtures: two imported; broader adversarial suite pending.
- Parser/checker/proofs: not started.
- Energy Court runtime integration: not started.

## Next actions

1. Review and freeze Resolution-DAG v1.
2. Add adversarial fixtures for canonicalization, inference, reachability, and resource boundaries.
3. Implement raw-byte-bounded parsing and admission before the checker.
4. Formalize and prove resolution soundness.
