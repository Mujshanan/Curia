# Curia State

Last updated: 2026-12-18  
Branch: feat/curia-001-trusted-resolution-court  
Active work: CURIA-002 — Bounded Admission Core

## Current status

- [x] Repository identity established: Curia is the trusted verification/adjudication system.
- [x] Initial architecture boundary documented.
- [x] CURIA-001 threat model drafted.
- [x] CURIA-001 verification contract drafted.
- [x] Resolution-DAG v1 canonical wire contract drafted.
- [x] Curia-owned JSON Schema added.
- [x] Two RMC-PRA-004 compatibility fixtures imported.
- [x] Five additional structural negative fixtures added.
- [x] CURIA-002 Lean project scaffold added.
- [x] Lean toolchain pinned to 4.37.0 to match RMC's declared toolchain.
- [x] Minimal Lake manifest added after CI exposed the missing-manifest prerequisite.
- [x] Initial decoded Resolution-DAG data model and partial structural predicates added.
- [x] Formal-core scope and proof obligations documented.
- [ ] Wire contract reviewed and formally frozen.
- [ ] Duplicate-key and noncanonical-byte raw fixtures added.
- [ ] Missing-pivot and tautological-derived-clause fixtures added.
- [ ] Resource-boundary fixture suite added.
- [ ] Raw-byte-bounded parser implemented.
- [ ] Independent canonical admission and cost accounting implemented.
- [x] Decoded resolution inference and topological evaluator scaffold implemented.
- [x] Decoded root reachability and empty-root checks implemented.
- [x] Positive unit-conflict and negative missing-pivot Lean regression examples added.
- [x] Reverse-orientation, duplicate-collapse, tautological-resolvent, nonempty-root, and unreachable-node Lean regression theorems authored.
- [ ] Resolution soundness theorem proved.
- [ ] Receipt binding/authentication profile specified and implemented.
- [ ] Energy Court decision record implemented.
- [ ] Adversarial and differential tests passing.
- [ ] CI and release controls established.

## Verified baseline

The initial main branch contained only README.md and one initial commit. CURIA-001 added specifications and fixtures. CURIA-002 has now added a Lean project scaffold and formal data model on this feature branch.

The first GitHub Actions run installed Lean 4.37.0 but stopped before compilation because `lake-manifest.json` was missing. A minimal manifest was added, and the subsequent run for commit `c2175e3` completed successfully, establishing that the then-current Lean project compiled. Five additional regression theorems were authored afterward; CI for the latest source commit is queued, so those new declarations are not yet build-verified. The decoded evaluator's resource bounds and soundness theorem remain unverified; it is not an accepted trusted checker.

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

## Estimated progress

These are adjustable planning estimates, not measured test results or implementation completion.

| Workstream | Estimate | Evidence |
|---|---:|---|
| Architecture and threat model | 100% | Drafts committed |
| Verification contract | 85% | Draft aligned to wire spec; review pending |
| Resolution-DAG v1 format | 75% | Canonical contract and schema drafted; freeze pending |
| Shared fixtures | 55% | Seven fixtures present; more adversarial cases needed |
| Lean project and decoded evaluator | 30% | Base source compiled at `c2175e3`; five additional regression theorems authored on later commits, awaiting CI confirmation |
| Parser and admission | 0% | Not implemented |
| Complete DAG checker and soundness | 12% | Decoded evaluator scaffold and regression suite authored; soundness theorem remains unproved |
| Energy Court runtime | 0% | Not implemented |
| CI and cross-language verification | 0% | Not implemented |

**CURIA-001 planning estimate: 18%.**  
**CURIA-002 planning estimate: 12%.**

These estimates are not measured test results. No executable trusted path exists yet.

## Next actions

1. Confirm CI for the expanded Lean regression suite.
2. Define an explicit derivability relation for input clauses and resolution steps.
3. Prove that every evaluated node is derivable from the input CNF, then derive unsatisfiability from an empty root.
4. Add raw-byte parser/admission design and adversarial fixtures independently of Lean semantics.
5. Add bounded accounting before receipt and checker integration.
