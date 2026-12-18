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

The partial predicate remains available for specification-level use. The executable decoded-data path includes canonical set union, pivot orientation checks, tautological-resolvent rejection, topological node evaluation, backward dependency closure, and root-final/empty-root checks. Regression theorems cover unit conflict, missing pivot, reverse orientation, duplicate collapse, tautological resolvent rejection, nonempty root, and unreachable nodes. The expanded regression suite compiled successfully under Lean 4.37.0 at commit `077b1c3`. An explicit `Derives` relation now records input leaves and resolution steps using the exact executable `resolveClause?` function. Its generic provenance-closure lemma has been added; the full semantic soundness theorem is still open.

## Required proof sequence

1. **Evaluator verification:** expanded regression suite compiles under Lean 4.37.0; continue checking the decoded evaluator against the wire contract.
2. **Derivation provenance:** `Derives` now captures input leaves and exact v1 resolution steps. Prove by induction over the ordered node list that every evaluated node has a derivation from the embedded CNF.
3. **Evaluated-node provenance:** prove by induction over the ordered node list that every evaluated node has a derivation from the embedded CNF.
4. **Semantic soundness:** prove each resolution step preserves satisfiability/entailment, then conclude that an accepted empty root makes the input CNF unsatisfiable. The current provenance relation alone does not establish this.
5. **Resource accounting:** establish explicit bounds for evaluator operations; the current fuel-bounded closure traversal is not a complete deployment resource policy.
6. **Admission separation:** specify a raw-byte parser boundary, duplicate-key rejection, exact JCS-byte equality, and independently computed multidimensional resource accounting. Lean's decoded model does not prove those properties.
7. **Runtime correspondence:** connect the executable checker to the formal semantics through differential fixtures and a reviewed refinement argument.

## Security boundary

The Lean model receives already-decoded values. It cannot certify that a JSON
parser preserved duplicate keys, that the original bytes were canonical, that
the input was bounded before allocation, or that receipt/signature checks were
performed correctly.

No COMMIT decision may rely on this scaffold. Lean builds are verified for the expanded regression suite at `077b1c3`
and for the `Derives` relation at `282a465`. No general resolution soundness theorem is claimed.
