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
- [x] Explicit input/resolution derivability relation and generic provenance-closure lemma added.
- [ ] Every evaluated node proved derivable from the input CNF.
- [ ] Semantic resolution soundness theorem proved.
- [ ] Receipt binding/authentication profile specified and implemented.
- [ ] Energy Court decision record implemented.
- [ ] Adversarial and differential tests passing.
- [ ] CI and release controls established.

## Verified baseline

The initial main branch contained only README.md and one initial commit. CURIA-001 added specifications and fixtures. CURIA-002 has now added a Lean project scaffold and formal data model on this feature branch.

The first GitHub Actions run stopped before compilation because `lake-manifest.json` was missing. After adding the minimal manifest, CI passed at `c2175e3`; the expanded seven-case regression suite also passed at `077b1c3` under Lean 4.37.0. The `Derives` provenance relation and generic resolution-step closure lemma were added at `eaf7896`; CI passed at `282a465`, which includes that Lean source. A later documentation-only commit reordered the proof gates. Neither the provenance relation nor the evaluator currently establishes semantic resolution soundness, deployment resource bounds, or a trusted end-to-end checker.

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
| Lean project and decoded evaluator | 38% | Expanded seven-case regression suite compiled at `077b1c3`; explicit derivability relation and closure lemma compiled at `282a465` |
| Parser and admission | 0% | Not implemented |
| Complete DAG checker and soundness | 15% | Decoded evaluator, expanded regression suite, and provenance relation; evaluated-node derivability and semantic soundness remain open |
| Energy Court runtime | 0% | Not implemented |
| CI and cross-language verification | 0% | Not implemented |

**CURIA-001 planning estimate: 18%.**  
**CURIA-002 planning estimate: 12%.**

These estimates are not measured test results. No executable trusted path exists yet.

## Next actions

1. Prove every evaluated node is derivable from the input CNF.
2. Prove semantic resolution soundness and derive unsatisfiability from an empty root.
3. Add raw-byte parser/admission design and adversarial fixtures independently of Lean semantics.
4. Add bounded accounting before receipt and checker integration.
