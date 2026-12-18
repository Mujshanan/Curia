# Resolution-DAG v1 — Canonical Wire Contract

Status: draft candidate for freeze  
Format identifier: `resolution-dag/v1`  
Owner: Curia  
Producer compatibility target: RMC-PRA-004

This document resolves the wire-level ambiguities between the RMC-PRA-004 schema and its prose. It is a proposed normative contract; it becomes frozen only after review and a versioned approval commit.

## 1. Encoding and canonical bytes

1. The transport representation is UTF-8 JSON with no byte-order mark.
2. A parser MUST reject invalid UTF-8, duplicate object keys, trailing non-whitespace data, non-integer numeric values in integer fields, and integers outside the safe range `[-(2^53-1), 2^53-1]`.
3. The canonical representation is JSON Canonicalization Scheme (JCS), RFC 8785, applied to the parsed JSON value.
4. An accepted wire input MUST already equal its JCS byte representation. Curia MUST reject noncanonical input rather than silently normalize it before digesting.
5. The canonical certificate digest is computed over the exact accepted JCS UTF-8 bytes using the digest algorithm selected by the Curia policy. The algorithm identifier is part of the policy and decision record; this document does not assert cryptographic security.
6. Object keys are exactly those in the schema. Unknown keys are rejected at every object level.
7. Array order is semantically significant except that clause literals are required to be sorted as specified below.

JCS canonicalization does not replace semantic validation. In particular, it does not sort arrays, reject duplicate array entries, or establish graph validity.

## 2. Top-level object

The top-level object has exactly these fields:

- `schema`: the string `resolution-dag/v1`.
- `variables`: integer in the inclusive range 0 through 1,000,000.
- `clauses`: the ordered CNF input, represented as an array of clauses.
- `nodes`: a nonempty ordered array of certificate nodes.
- `root`: the zero-based index of the designated root node.

The CNF is embedded in the certificate. The submission envelope MUST separately bind the certificate to the intended claim/problem identity and statement digest. A producer-supplied digest is never authoritative.

## 3. Literal and clause representation

A literal is a nonzero signed integer.

- Variable index `i` is represented by `+(i+1)` or `-(i+1)`.
- Therefore valid literal magnitudes are in the inclusive range 1 through `variables`.
- Literal variable indices are one-based in the wire encoding.
- Pivot variable indices are zero-based; this distinction is intentional.

Each clause is an array of literals in strictly increasing signed numeric order. Duplicate literals are forbidden. A clause may be empty. Input clauses that contain both polarities of a variable are permitted as tautological CNF clauses; they remain exactly part of the admitted input. A derived resolvent that is tautological is rejected in v1.

The clauses array preserves the exact order of the input CNF. An input node refers to a clause by its zero-based array index.

## 4. Node representation

Each node is one of two closed object forms.

### Input node

Exactly:

- `kind`: `input`
- `clause_index`: zero-based index into `clauses`

The index MUST be in range. The node denotes exactly the referenced input clause.

### Resolution node

Exactly:

- `kind`: `resolve`
- `left`: zero-based index of the left parent node
- `right`: zero-based index of the right parent node
- `pivot`: zero-based variable index

Both parent indices MUST be strictly smaller than the current node index. Self references and forward references are invalid. The pivot MUST be less than `variables`.

## 5. Resolution inference

Let the zero-based pivot be `p`; its positive and negative wire literals are `p+1` and `-(p+1)`.

Exactly one of the following orientations MUST hold:

- left parent contains `+(p+1)` and does not contain `-(p+1)`; right parent contains `-(p+1)` and does not contain `+(p+1)`; or
- left parent contains `-(p+1)` and does not contain `+(p+1)`; right parent contains `+(p+1)` and does not contain `-(p+1)`.

The child clause MUST equal the sorted set union of both parent clauses after removing their respective pivot literals. No other literal may be added or removed. Duplicate literals in the union collapse to one set element. If the resulting clause contains both polarities of any variable, the inference is invalid in v1.

A node's clause is defined by its input reference or by this inference. It is not separately serialized.

## 6. Root and graph closure

- `nodes` MUST contain at least one node.
- `root` MUST equal `nodes.length - 1`.
- The root node's derived clause MUST be empty.
- Every node MUST be reachable by following parent edges backward from the root. This rejects uncharged/unreferenced certificate baggage.
- Strictly decreasing parent indices establish acyclicity.

Requiring the root to be the final node follows from the combination of strictly earlier parent references and the requirement that every node be reachable from the root. It is made explicit to simplify independent validation.

## 7. Resource limits

The format's semantic bounds do not replace deployment resource policy. Before parsing, Curia MUST enforce a configured raw-byte cap. The bounded parser MUST enforce explicit limits for at least:

- nesting depth;
- total JSON tokens or equivalent parser work;
- number of clauses;
- total input literals;
- number of nodes;
- total dependency references;
- total derived-literal operations;
- canonicalization and digest work;
- memory/allocation.

The parser and structural admission pass MUST themselves be bounded. A limit discovered only after an unbounded allocation or traversal does not satisfy this contract.

The initial schema's `variables <= 1,000,000` is a format ceiling, not a promise that every deployment accepts a certificate at that size. Policy may impose stricter limits. The companion [JSON Schema](../schemas/resolution-dag-v1.schema.json) checks local shape and coarse ceilings; it cannot express the cross-field semantic requirements above and is not the trusted checker.

## 8. Admission and checking separation

The required sequence is:

1. raw byte cap;
2. bounded UTF-8/JSON parse with duplicate-key rejection;
3. JCS canonical-byte equality;
4. schema and semantic validation under structural limits;
5. Curia-computed cost and budget decision;
6. required receipt authentication and exact binding;
7. fuel-bounded resolution verification;
8. decision record.

An over-budget result MUST be returned before the resolution checker is invoked. Producer-reported cost, digest, validity, and statistics are non-authoritative.

## 9. Required fixture behavior

- `valid_unit_conflict.json` is a valid refutation: input clauses `[1]` and `[-1]`, resolved on zero-based pivot 0, yielding the empty root.
- `invalid_forward_dependency.json` is invalid because node 0 refers to nodes 1 and 1, which are not strictly earlier.
- `invalid_bad_pivot.json` uses pivot 1 with only one declared variable.
- `invalid_nonempty_root.json` derives `[2]`, not the empty clause.
- `invalid_unreachable_node.json` includes a node outside the root's dependency closure.
- `invalid_duplicate_literal.json` repeats a literal in an input clause.
- `invalid_literal_out_of_range.json` uses literal 2 when only one variable is declared.

These fixtures are compatibility vectors, not a complete conformance suite. Additional adversarial fixtures are required for canonical JSON, duplicate keys, missing pivot polarities, tautological derived clauses, raw-byte limits, and budget boundaries.

## 10. Compatibility and versioning

Any change to field names, integer conventions, canonicalization, ordering, inference semantics, root/closure rules, or accepted syntax requires a new format version (for example, `resolution-dag/v2`). A policy may tighten resource ceilings without changing the certificate format, provided the policy version is recorded.

This contract does not establish proof-search completeness, polynomial certificate bounds, or any result concerning P versus NP.
