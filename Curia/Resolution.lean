/-!
# Curia Resolution-DAG Core

This module begins the formal model for Resolution-DAG v1.

Trust boundary: these are decoded mathematical data structures. This module
does not parse JSON, establish JCS canonicality, authenticate receipts, or
enforce runtime resource limits. Those remain separate admission obligations.
-/

namespace Curia.Resolution

/-- A propositional literal over a zero-based variable index. -/
structure Literal where
  variable : Nat
  positive : Bool
  deriving DecidableEq, Repr

/-- Clauses are represented as lists; v1 admission requires canonical order. -/
abbrev Clause := List Literal

/-- A CNF is an ordered list of input clauses. -/
abbrev CNF := List Clause

/-- Certificate nodes refer only to input clauses or earlier certificate nodes. -/
inductive Node where
  | input (clauseIndex : Nat)
  | resolve (left right pivot : Nat)
  deriving DecidableEq, Repr

/-- Decoded certificate model. The wire root is a zero-based node index. -/
structure Certificate where
  variables : Nat
  clauses : CNF
  nodes : List Node
  root : Nat
  deriving Repr

/-- Signed integer value corresponding to the v1 wire literal encoding. -/
def Literal.wireValue (lit : Literal) : Int :=
  let magnitude : Int := Int.ofNat (lit.variable + 1)
  if lit.positive then magnitude else -magnitude

/-- A literal is within the declared variable universe. -/
def Literal.inRange (variables : Nat) (lit : Literal) : Prop :=
  lit.variable < variables

/-- Strictly increasing signed wire values imply sortedness and uniqueness. -/
def canonicalClause (clause : Clause) : Prop :=
  List.Pairwise (fun left right => left.wireValue < right.wireValue) clause

/-- Every literal in a clause is within the declared variable universe. -/
def clauseInRange (variables : Nat) (clause : Clause) : Prop :=
  ∀ lit ∈ clause, lit.inRange variables

/-- A node's direct references must point strictly backward in the node list. -/
def nodeReferencesEarlier : Nat → Node → Prop
  | _, .input _ => True
  | index, .resolve left right _ => left < index ∧ right < index

/-- Input references must identify an existing CNF clause. -/
def inputReferenceValid (clauses : CNF) : Node → Prop
  | .input clauseIndex => clauseIndex < clauses.length
  | .resolve _ _ _ => True

/-- Pivot variables must be inside the declared variable universe. -/
def pivotInRange (variables : Nat) : Node → Prop
  | .input _ => True
  | .resolve _ _ pivot => pivot < variables

/--
A first structural predicate over decoded data.

This intentionally does not yet claim complete v1 validity: exact pivot
polarity, resolvent equality, derived-tautology rejection, root emptiness,
reachability, raw-byte parsing, canonical JSON, and resource admission are
subsequent obligations.
-/
def decodedShapeValid (cert : Certificate) : Prop :=
  cert.variables ≤ 1_000_000 ∧
  (∀ clause ∈ cert.clauses,
    clauseInRange cert.variables clause ∧ canonicalClause clause) ∧
  cert.nodes.length > 0 ∧
  cert.root = cert.nodes.length - 1 ∧
  (∀ index node, cert.nodes[index]? = some node →
    nodeReferencesEarlier index node ∧
    inputReferenceValid cert.clauses node ∧
    pivotInRange cert.variables node)

end Curia.Resolution
