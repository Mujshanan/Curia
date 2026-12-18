# CURIA-001 Threat Model

Status: draft; security review required  
Version: 0.1.0-draft

## 1. Security objective

Curia must not emit COMMIT unless the exact submitted certificate has passed canonical admission, independent resource accounting, required receipt authentication, and the configured bounded checker. Failure to establish any required condition must fail closed.

## 2. Adversaries

Assume any of the following may be malicious, compromised, buggy, or mutually colluding:

- proof generators, including RMC;
- LLMs, agents, MCP servers, and remote orchestration services;
- certificate submitters and repository contributors;
- solver binaries and their output;
- receipt issuers or transport layers, subject to the cryptographic trust assumptions below;
- malformed or adversarial certificate inputs;
- compromised or malicious dependencies outside the minimal trusted computing base.

A malicious engineer or administrator may attempt to weaken policy, replace artifacts, replay receipts, or misrepresent verification results. Repository controls and release governance are part of the operational security boundary.

## 3. Protected assets

- correctness of accepted certificate decisions;
- integrity of claim identity and theorem statement binding;
- integrity of canonical certificate bytes and digest binding;
- resource availability and configured work limits;
- receipt authenticity, freshness, and scope;
- decision-record integrity and auditability;
- version integrity of checker, policy, schema, and accounting rules.

## 4. Attack surfaces

- raw byte streams and decoding;
- duplicate keys, ambiguous encodings, integer overflow, oversized arrays, and deeply nested data;
- malformed DAG topology, forward/self references, invalid pivots, duplicate/noncanonical literals, tautological resolvents, unreachable nodes, and invalid roots;
- attacker-controlled claimed cost or certificate statistics;
- receipt substitution, replay, truncation, cross-claim reuse, and version mismatch;
- fuel accounting omissions and work hidden in parsing, hashing, allocation, or canonicalization;
- dependency compromise, build compromise, CI workflow compromise, and artifact substitution;
- inconsistent interpretations across Lean, Python, and Rust implementations.

## 5. Required controls

### C1 — Pre-decode byte cap

Reject inputs exceeding the configured maximum raw byte length before parsing, decoding, allocation proportional to attacker-controlled lengths, or semantic inspection.

### C2 — Bounded parser

Parser work and memory must be bounded by explicit limits. Reject duplicate object keys, unknown fields where the schema is closed, invalid integer ranges, noncanonical encodings, excessive nesting, and excess collection sizes.

### C3 — Canonical representation

Define one canonical representation for each accepted certificate. Hash the canonical bytes, not an ambiguous or lossy reserialization. Reject noncanonical input rather than silently normalizing it where normalization could create identity ambiguity.

### C4 — Independent cost

Compute verification work from the admitted representation with a versioned, deterministic accounting function. Ignore or cross-check producer-reported cost; never trust it as the admission basis.

### C5 — Receipt binding

If receipts are required, authenticate the receipt and bind it to at least the claim identifier/digest, certificate digest, schema version, policy version, and relevant revision or nonce. Replay/freshness policy must be explicit. Key management and revocation are operational requirements.

### C6 — Check-before-commit ordering

Do not invoke the expensive checker if admission or receipt validation fails, or if the independently computed cost exceeds the authorized budget. Never issue COMMIT after timeout, fuel exhaustion, parser ambiguity, or incomplete checking.

### C7 — Explicit fuel and complete work accounting

Checker fuel must cover all checker-controlled work. The overall request budget must separately account for pre-check work, including raw-byte handling, parsing, canonical validation, hashing, receipt processing, allocation, and decision serialization. A bound on recursive checker steps alone is insufficient.

### C8 — Fail-closed outcomes

Any missing, malformed, unauthenticated, stale, inconsistent, unsupported, or over-budget evidence must not produce COMMIT. Use ABSTAIN for inability to establish a valid decision and OVERBUDGET for an exceeded configured resource limit.

### C9 — Version and provenance binding

Decision records must bind the exact input digest, claim identity, checker build/version, schema version, policy version, accounting version, budget, and receipt identity/status.

### C10 — Independent implementation tests

Lean, Python, and Rust implementations must share versioned fixtures but independently parse and check them. Differential agreement is evidence, not a proof of correctness. The Lean theorem and its assumptions remain explicit.

## 6. Trust assumptions and limitations

- Hash collision resistance and signature unforgeability are cryptographic assumptions, not theorems established by the Lean development.
- Key custody, signing authority, revocation, trusted build infrastructure, and CI provenance require operational controls.
- The compiler, Lean kernel, runtime, operating system, and hardware remain part of the trusted computing base according to the deployment model.
- Formal proofs establish only the stated model and theorem assumptions; they do not prove that deployed binaries match the model without a verified refinement/build chain.
- Denial of service cannot be eliminated; the objective is to bound per-request resource exposure and reject over-budget work predictably.

## 7. Security invariants

1. No COMMIT without successful canonical admission.
2. No COMMIT without independent cost calculation.
3. No COMMIT when required receipt authentication or binding fails.
4. No checker invocation after a known admission failure or over-budget result.
5. No COMMIT on fuel exhaustion, timeout, unsupported syntax, or partial traversal.
6. Every accepted node is locally valid and every required node is included in the checked dependency closure.
7. The decision record identifies the exact claim, certificate, policy, and checker version.
8. Producer-side validation never grants trusted status.

## 8. Open questions before implementation

- Exact raw-byte, nesting, node, literal, dependency, and total-work limits.
- Canonical byte encoding and duplicate-key behavior.
- Receipt format, issuer trust, nonce/freshness, key rotation, and revocation.
- Whether receipt verification is mandatory for all deployment profiles.
- Precise accounting formula and how allocation/hash/parser work is measured.
- Required threat-model review and release-signing process.
