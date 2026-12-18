# Curia State

Last updated: 2026-12-18  
Branch: feat/curia-001-trusted-resolution-court  
Milestone: CURIA-001 — Trusted Resolution-DAG Court

## Current status

- [x] Repository identity established: Curia is the trusted verification/adjudication system.
- [x] Initial architecture boundary documented.
- [x] CURIA-001 threat model drafted.
- [x] CURIA-001 verification contract drafted.
- [ ] Canonical Resolution-DAG v1 wire format frozen.
- [ ] Shared RMC/Curia fixtures imported and reviewed.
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

This milestone is specification-first. No implementation percentage is claimed until work items have objective acceptance criteria and evidence. Draft documents are not implementation completion.

## Next actions

1. Review threat model and verification contract.
2. Freeze the wire schema and canonical byte rules.
3. Import and reconcile RMC-PRA-004 fixtures.
4. Implement bounded parser/admission before the checker.
5. Formalize and prove resolution soundness.
