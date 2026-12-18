# CURIA-001 Verification Contract

Status: draft specification; not yet implemented or machine-checked  
Version: 0.1.0-draft

## 1. Purpose

Specify the conditions under which Curia may commit acceptance of a resolution-DAG certificate. This document is normative for CURIA-001 implementation unless superseded by a versioned specification change.

## 2. Input envelope

A submission contains:

- raw certificate bytes;
- claim identity and statement digest;
- certificate format/schema version;
- requested policy identifier and policy version;
- resource budget;
- receipt or receipt reference when required by policy;
- optional producer metadata, which is untrusted and non-authoritative.

The certificate's exact digest is computed by Curia under the specified digest and canonicalization rules. Producer-supplied digests and costs are never authoritative.

## 3. Resolution-DAG v1 semantic model

The initial target is propositional resolution refutation.

- A literal is a nonzero signed variable identifier. Positive and negative values denote complementary literals.
- An input node cites a clause from the bound problem instance.
- A resolution node cites two earlier nodes and a pivot variable.
- Both parent clauses must contain complementary occurrences of the pivot.
- The child clause must equal the canonical resolvent under the specified rule.
- Tautological resolvents are rejected in v1.
- The graph must be acyclic by construction through strict earlier-node references.
- The designated root must be the empty clause.
- Every certificate node must be in the dependency closure of the root; unreachable nodes are rejected.
- The input clauses and claim/problem digest must be bound to the submission envelope.

The exact wire encoding, ordering rules, integer bounds, and canonical byte representation must be frozen in a separate versioned schema before a parser is considered conformant.

## 4. Admission order

The implementation must follow this order. Later stages must not run when an earlier stage has rejected the submission.

1. **Raw-size gate:** check raw byte length against the configured maximum before decoding.
2. **Bounded parse:** parse within explicit parser limits; reject duplicate keys, malformed encodings, unsupported versions, unknown fields, and excessive nesting/collections.
3. **Canonicality and structural admission:** verify canonical representation, node topology, reference ranges, literal constraints, root designation, and reachability.
4. **Cost computation:** calculate deterministic verification work from the admitted representation using Curia's accounting version. Do not use producer-reported cost.
5. **Budget decision:** if required work exceeds the request budget or policy ceiling, return OVERBUDGET without invoking the resolution checker.
6. **Receipt verification:** authenticate and verify required receipt bindings. If invalid, stale, or mismatched, return ABSTAIN; if receipt checking itself exceeds its budget, return OVERBUDGET.
7. **Fuel-bounded checking:** execute the independent resolution checker under the admitted fuel limit.
8. **Decision record:** emit a record bound to the exact input, claim, policy, accounting, checker, and receipt context.

The implementation may move receipt authentication earlier only if it preserves the rule that no unbounded or expensive operation is performed before its own resource admission. Any revised order requires a specification change.

## 5. Decision semantics

### COMMIT

Emit COMMIT only if all required gates succeed and the complete checker returns acceptance within its authorized fuel/work budget.

### ABSTAIN

Emit ABSTAIN when Curia cannot establish a valid decision, including malformed or unsupported input, noncanonical input, invalid structure, claim mismatch, failed receipt authentication/binding, checker rejection, timeout, interrupted execution, or incomplete checking. A checker rejection is not a successful proof.

### OVERBUDGET

Emit OVERBUDGET when a configured raw-size, parser, admission, receipt, hashing, checker, or total-work limit is exceeded. The decision record must identify the exhausted budget dimension where safely possible.

No error path, panic, exception, cancellation, or resource exhaustion may be translated into COMMIT.

## 6. Required soundness statement

For a well-formed problem instance P and certificate C, the formal development must establish:

If Curia's resolution checker accepts C, then the empty clause is derivable from the clauses of P by the specified resolution inference rule; therefore P is unsatisfiable under the formal semantics of the encoding.

This is a resolution soundness theorem, not a claim that every unsatisfiable instance has a certificate of a particular bounded size, nor a claim about P versus NP.

The theorem must state all assumptions about:
- variable and literal encoding;
- clause and resolvent semantics;
- input-clause binding;
- DAG parent ordering;
- local inference validation;
- root and reachability requirements.

## 7. Resource contract

Resource accounting must be deterministic and versioned. It must cover at least:

- raw input bytes;
- parser work and parser memory limits;
- number of nodes;
- total literals;
- total dependency references;
- canonicalization work;
- digest/hash work;
- receipt verification work;
- checker steps/fuel;
- decision-record serialization.

A scalar verificationWork may be used only if its derivation and units are specified and all relevant dimensions are bounded. Multi-dimensional limits are preferred where a single scalar would hide memory or parser exposure.

The cost calculation itself must be bounded by pre-check limits. It must not traverse an unbounded certificate before deciding whether the certificate is affordable.

## 8. Decision record

A committed decision record must include:

- decision identifier;
- claim identifier and statement digest;
- canonical certificate digest and format version;
- decision (COMMIT, ABSTAIN, or OVERBUDGET);
- reason/subtype;
- policy identifier and version;
- accounting-rule version and computed cost/limits;
- checker implementation/version and result;
- receipt identity, issuer/key identifier, and verification result where applicable;
- relevant revision/nonce and decision timestamp;
- provenance linkage sufficient to audit the exact execution.

The record's encoding and signature policy are to be specified separately. A record must not imply cryptographic guarantees that have not been established.

## 9. Conformance tests

Before acceptance, the test suite must include:
- valid resolution refutation;
- invalid input-clause reference;
- forward and self dependency;
- missing or incorrect pivot;
- incorrect resolvent;
- tautological resolvent;
- duplicate and noncanonical literals;
- zero and out-of-range literal;
- nonempty root;
- unreachable node;
- duplicate JSON keys and unknown fields;
- oversized raw input and excessive nesting;
- producer-cost understatement;
- digest and claim substitution;
- receipt replay, wrong-key, wrong-claim, and wrong-certificate cases;
- exact-budget boundary and one-unit-over-budget cases;
- parser, hashing, receipt, and checker fuel exhaustion;
- interrupted or partial traversal.

## 10. Specification status

This contract is a design baseline only. It is not evidence that a parser, checker, cryptographic integration, or Lean theorem exists or passes. Any implementation claim must cite reproducible build and test evidence.
