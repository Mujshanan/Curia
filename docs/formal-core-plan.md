# CURIA-002 — Bounded Admission and Formal Core

Status: implementation scaffold; not yet a trusted checker.

## Toolchain

Curia pins Lean 4.37.0 to match the RMC-PRA-004 producer repository's
declared Lean toolchain. This is a compatibility choice, not evidence that
the Curia project builds or that producer code is trusted.

The initial project uses Lean core only. A Mathlib dependency may be added
only when a concrete theorem or library need justifies pinning it.

## Current formal model

`Curia/Resolution.lean` defines:

- zero-based variables with a Boolean polarity;
- clauses and ordered CNFs;
- input and resolution node forms;
- a decoded certificate structure;
- signed v1 wire-literal interpretation;
- local predicates for literal range, canonical clause ordering,
  backward parent references, input-clause references, and pivot range;
- an explicitly partial decoded-shape predicate.

The initial partial predicate remains available for specification-level use. The module now also contains an executable decoded-data path: canonical set union, pivot orientation checks, tautological-resolvent rejection, topological node evaluation, backward dependency closure, root-final/empty-root checks, and two small regression theorems (unit-conflict accepted; same-polarity pivot parents rejected). These are authored Lean declarations, not yet confirmed by a Lean build.

## Required proof sequence

1. **Review and compile:** verify the decoded evaluator against Lean 4.37.0 and the wire contract; add adversarial examples for both pivot orientations, duplicate collapse, and tautological resolvents.
2. **Soundness:** define the derivability relation and prove by induction over the ordered node list that every evaluated node denotes a clause derivable from the embedded input CNF. Conclude that an accepted empty root makes the CNF unsatisfiable.
3. **Resource accounting:** prove or establish explicit bounds for evaluator operations; the current fuel-bounded closure traversal is not a complete deployment resource policy.
5. **Admission separation:** specify a raw-byte parser boundary, duplicate-key
   rejection, exact JCS-byte equality, and independently computed multidimensional
   resource accounting. Lean's decoded model does not prove those properties.
6. **Runtime correspondence:** connect the executable checker to the formal
   semantics through differential fixtures and a reviewed refinement argument.

## Security boundary

The Lean model receives already-decoded values. It cannot certify that a JSON
parser preserved duplicate keys, that the original bytes were canonical, that
the input was bounded before allocation, or that receipt/signature checks were
performed correctly.

No COMMIT decision may rely on this scaffold. No soundness theorem or build
success is claimed by this commit.
