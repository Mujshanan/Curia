# Curia Architecture

Status: proposed specification for CURIA-001  
Version: 0.1.0-draft  
Scope: trusted, resource-bounded verification of resolution-DAG certificates.

## 1. Mission

Curia is the trusted verification and adjudication boundary for submitted proof certificates. It independently parses, admits, prices, authenticates, and checks certificates. Producers and orchestration systems are untrusted with respect to Curia's verdict.

Curia does not search for proofs, decide which solver to run, or establish that arbitrary mathematical claims have polynomial-size certificates.

## 2. System boundaries

- **RMC** produces candidate certificates and execution/provenance records. Its validators are convenience checks, not trusted acceptance authorities.
- **Curia** independently checks submitted certificates and emits a bounded decision record.
- **CAP** organizes broader computer-assisted proof construction, formalization, and composition.
- **Comparator** checks theorem/statement identity and permitted-axiom policy. Curia may consume its authenticated result, but must bind it to the exact claim and policy version.
- **Contracta** specifies and evaluates executable contracts; it is not a substitute for proof-certificate checking.
- **GATTS** allocates computation and proposes strategies. It cannot influence the truth of a Curia verdict.
- **CAL** independently assures engineering/computational evidence using its own admission policy. Curia does not replace CAL.

## 3. Trust boundary

Treat certificate bytes, producer metadata, claimed costs, receipts, solver output, execution logs, and remote-agent messages as untrusted until independently validated.

The trusted path is:

1. Enforce a raw byte-size cap before parsing or decoding.
2. Parse with bounded resource use and reject malformed or noncanonical encodings.
3. Validate structural limits and calculate cost from the parsed object using Curia-owned accounting rules.
4. Authenticate a receipt, if the selected policy requires one, and bind it to the exact claim, certificate digest, policy, and relevant revision.
5. Reject over-budget submissions before invoking the certificate checker.
6. Run the checker with an explicit fuel/work bound.
7. Produce a decision record that binds the decision to the input digest, claim identity, policy version, accounting version, and checker version.

No producer-supplied cost field may reduce Curia's independently computed cost.

## 4. CURIA-001 component plan

- Core: verdicts, claim identity, policy identifiers, and decision records.
- Certificate: canonical representation, parser boundary, and admission.
- Resolution: resolution-DAG structure, local inference checking, global reachability, and soundness.
- EnergyCourt: resource accounting, receipt binding/authentication interface, fuel policy, and final bounded decision.
- Comparator: interface for statement identity and axiom-policy evidence.
- ClaimCourt: later claim-admissibility composition; not required to certify the first resolution-DAG checker.

Lean is the initial formal specification and proof environment. A Rust runtime may be added after the format and semantics stabilize. Cross-language implementations must consume the same versioned fixtures and must not share trusted status merely because they share code or a schema.

## 5. Non-goals

CURIA-001 does not:
- discover proofs or run untrusted proof search;
- prove P versus NP or any general complexity separation;
- establish cryptographic primitive security;
- certify arbitrary solver execution;
- replace Lean's kernel or claim that a custom checker is equivalent to kernel checking without a proved bridge;
- accept certificates whose parser, cost, or checker work is unbounded.

## 6. Decision vocabulary

Energy Court decisions are COMMIT, ABSTAIN, and OVERBUDGET. These are not interchangeable with CAL's PASS, FAIL, and ABSTAIN.

A COMMIT means only that the configured checker accepted the exact admitted certificate under the stated policy and resource envelope. It does not by itself certify a broader scientific or engineering claim.

## 7. Implementation order

1. Freeze the threat model and verification contract.
2. Freeze canonical certificate format and shared adversarial fixtures.
3. Implement byte-bounded parsing and canonical admission.
4. Implement independent cost calculation.
5. Define receipt authentication and exact binding.
6. Implement fuel-bounded resolution checking.
7. Prove local and global resolution soundness in Lean.
8. Integrate Energy Court decision records.
9. Add differential, property-based, and adversarial resource tests.
10. Only then consider a Rust runtime and selective Aeneas verification.
