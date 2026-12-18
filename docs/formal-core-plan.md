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

The predicate is deliberately not named a complete checker. It does not yet
validate pivot polarity, exact resolvents, derived tautologies, empty root,
or graph reachability.

## Required proof sequence

1. **Resolution semantics:** define exact pivot-complement conditions and
   canonical resolvent construction.
2. **DAG evaluation:** evaluate nodes in topological order, rejecting invalid
   references and invalid inferences.
3. **Root and closure:** require the final node to derive the empty clause
   and establish that every node is reachable from it.
4. **Soundness:** prove by induction over the ordered node list that every
   accepted node denotes a clause derivable from the embedded input CNF.
   Conclude that an accepted empty root makes the CNF unsatisfiable.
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
