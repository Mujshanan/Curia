# Curia

**Formal verification and adjudication system.**

Curia is the trusted verification boundary for submitted proof certificates. It independently admits, prices, authenticates, and checks certificate evidence under explicit resource limits.

## CURIA-001 — Trusted Resolution-DAG Court

The first milestone specifies a resource-bounded propositional resolution-DAG certificate checker and its Energy Court admission path.

### Security order

1. Raw byte-size cap before decoding.
2. Bounded parsing and canonical structural admission.
3. Independent verification-cost calculation.
4. Required receipt authentication and exact claim/certificate binding.
5. Budget rejection before checker invocation.
6. Fuel-bounded certificate checking.
7. Version-bound decision record.

Energy Court decisions are **COMMIT**, **ABSTAIN**, and **OVERBUDGET**. They are distinct from CAL's PASS/FAIL/ABSTAIN vocabulary.

## Repository boundaries

- **RMC** generates untrusted proof candidates and provenance.
- **Curia** independently verifies certificate evidence.
- **CAP** supports broader proof construction, formalization, and composition.
- **Contracta** defines and evaluates executable contracts.
- **GATTS** allocates computation; it does not determine truth.
- **CAL** independently assures engineering and computational evidence.

## CURIA-001 specifications and status

- [Architecture](docs/architecture.md)
- [Threat model](docs/threat-model.md)
- [Verification contract](docs/verification-contract.md)
- [Resolution-DAG v1 canonical wire contract](docs/resolution-dag-v1.md)
- [Resolution-DAG v1 JSON Schema](schemas/resolution-dag-v1.schema.json)
- [Project state](state.md)
- [CURIA-002 formal-core plan](docs/formal-core-plan.md)
- [Fixture directory](fixtures/resolution_dag/)

These documents are drafts, not implemented guarantees. CURIA-002 now adds a pinned Lean 4.37.0 project, a decoded resolution evaluator with root/reachability checks, and small regression theorems. Compilation and soundness remain unverified; this is not yet an accepted trusted checker. No raw-byte parser, complete semantic checker, receipt integration, soundness theorem, or CI assurance is claimed complete.
