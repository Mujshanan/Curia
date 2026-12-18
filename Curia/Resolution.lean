/-!
# Curia Resolution-DAG Core

This module formalizes the decoded mathematical layer of Resolution-DAG v1.

Trust boundary: values here are already-decoded. This module does not parse
JSON, establish JCS canonicality, authenticate receipts, or enforce raw-byte
and runtime resource limits. Those remain separate admission obligations.
-/

namespace Curia.Resolution

/-- A propositional literal over a zero-based variable index. -/
structure Literal where
  variable : Nat
  positive : Bool
  deriving BEq, DecidableEq, Repr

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

/-- Insert a literal into a strictly sorted list, collapsing duplicates. -/
def insertCanonical (lit : Literal) : Clause → Clause
  | [] => [lit]
  | head :: tail =>
      if lit = head then
        head :: tail
      else if lit.wireValue < head.wireValue then
        lit :: head :: tail
      else
        head :: insertCanonical lit tail

/-- Canonical set union of two clauses under signed wire-literal ordering. -/
def canonicalUnion (left right : Clause) : Clause :=
  right.foldl (fun acc lit => insertCanonical lit acc) left

/-- Remove both polarities of the selected pivot variable. -/
def withoutPivot (pivot : Nat) (clause : Clause) : Clause :=
  clause.filter (fun lit => lit.variable != pivot)

/-- A clause contains both polarities of at least one variable. -/
def tautological (clause : Clause) : Bool :=
  clause.any (fun lit =>
    clause.contains { variable := lit.variable, positive := !lit.positive })

/--
Compute the v1 resolvent. Exactly one parent orientation must hold:
left-positive/right-negative or left-negative/right-positive. Each parent
must contain only one polarity of the pivot. The result is canonical and
tautological resolvents are rejected.
-/
def resolveClause? (pivot : Nat) (left right : Clause) : Option Clause := do
  let positive : Literal := { variable := pivot, positive := true }
  let negative : Literal := { variable := pivot, positive := false }
  let leftPos := left.contains positive
  let leftNeg := left.contains negative
  let rightPos := right.contains positive
  let rightNeg := right.contains negative
  let orientationA := leftPos && !leftNeg && rightNeg && !rightPos
  let orientationB := leftNeg && !leftPos && rightPos && !rightNeg
  if orientationA || orientationB then
    let result := canonicalUnion (withoutPivot pivot left) (withoutPivot pivot right)
    if tautological result then
      none
    else
      some result
  else
    none

/-! ## Explicit certificate derivability

The relation below records proof provenance relative to the input CNF.
Its resolution constructor is tied to the executable v1 inference function,
so a derivation step cannot silently use a different pivot convention or
resolvent implementation. This is a provenance relation, not yet the
semantic theorem that every such derivation preserves truth.
-/

/-- Clauses derivable from the input CNF by input leaves and v1 resolution. -/
inductive Derives (base : CNF) : Clause → Prop where
  | input {index : Nat} {clause : Clause} :
      base[index]? = some clause → Derives base clause
  | resolve {left right result : Clause} {pivot : Nat} :
      Derives base left →
      Derives base right →
      resolveClause? pivot left right = some result →
      Derives base result

/-- A checked v1 resolution step preserves derivation provenance. -/
theorem resolutionStepPreservesDerivability
    {base : CNF} {left right result : Clause} {pivot : Nat}
    (hleft : Derives base left)
    (hright : Derives base right)
    (hstep : resolveClause? pivot left right = some result) :
    Derives base result :=
  Derives.resolve hleft hright hstep

/-- Evaluate nodes in order; a resolution node can only read prior results. -/
def evaluateNodes (cert : Certificate) : Option (List Clause) :=
  cert.nodes.foldlM (fun evaluated node =>
    match node with
    | .input clauseIndex =>
        cert.clauses[clauseIndex]?
    | .resolve left right pivot => do
        let leftClause ← evaluated[left]?
        let rightClause ← evaluated[right]?
        if pivot < cert.variables then
          resolveClause? pivot leftClause rightClause
        else
          none
  ) []

/-- Backward dependency closure, bounded by an explicit recursion fuel. -/
def dependencyClosureFuel (nodes : List Node) : Nat → List Nat → List Nat → List Nat
  | 0, _, seen => seen
  | fuel + 1, [], seen => seen
  | fuel + 1, index :: pending, seen =>
      if seen.contains index then
        dependencyClosureFuel nodes fuel pending seen
      else
        let seen' := index :: seen
        let pending' :=
          match nodes[index]? with
          | some (.resolve left right _) => left :: right :: pending
          | some (.input _) => pending
          | none => pending
        dependencyClosureFuel nodes fuel pending' seen'

/-- All node indices are in the root's backward dependency closure. -/
def allNodesReachable (cert : Certificate) : Bool :=
  let seen := dependencyClosureFuel cert.nodes (2 * cert.nodes.length + 1)
    [cert.root] []
  (List.range cert.nodes.length).all seen.contains

/-- Complete semantic check over already-decoded certificate data. -/
def checkDecoded (cert : Certificate) : Bool :=
  if cert.variables > 1_000_000 then
    false
  else if cert.nodes.isEmpty then
    false
  else if cert.root != cert.nodes.length - 1 then
    false
  else
    let inputValid := cert.clauses.all (fun clause =>
      clause.all (fun lit => lit.variable < cert.variables) &&
      clause.Pairwise (fun left right => left.wireValue < right.wireValue))
    let structuralValid := cert.nodes.zipIdx.all (fun pair =>
      let node := pair.1
      let index := pair.2
      match node with
      | .input clauseIndex => clauseIndex < cert.clauses.length
      | .resolve left right pivot =>
          left < index && right < index && pivot < cert.variables)
    if !inputValid || !structuralValid || !allNodesReachable cert then
      false
    else
      match evaluateNodes cert with
      | none => false
      | some evaluated =>
          match evaluated[cert.root]? with
          | some rootClause => rootClause.isEmpty
          | none => false

/--
A first structural predicate over decoded data. Kept as a proposition for
specification-level use; checkDecoded is the executable semantic path.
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


/-! ## Executable regression examples -/

def unitConflictExample : Certificate where
  variables := 1
  clauses := [
    [{ variable := 0, positive := true }],
    [{ variable := 0, positive := false }]
  ]
  nodes := [.input 0, .input 1, .resolve 0 1 0]
  root := 2

/-- The basic unit-conflict refutation is accepted by the decoded checker. -/
theorem unitConflictExampleAccepted :
    checkDecoded unitConflictExample = true := by
  decide

def missingPivotExample : Certificate where
  variables := 1
  clauses := [
    [{ variable := 0, positive := true }],
    [{ variable := 0, positive := true }]
  ]
  nodes := [.input 0, .input 1, .resolve 0 1 0]
  root := 2

/-- Two same-polarity parents cannot resolve on the selected pivot. -/
theorem missingPivotExampleRejected :
    checkDecoded missingPivotExample = false := by
  decide


/-! ## Additional resolution-rule regression examples -/

/-- The reverse parent orientation is accepted by the resolution rule. -/
theorem oppositeOrientationAccepted :
    resolveClause? 0
      [{ variable := 0, positive := false }]
      [{ variable := 0, positive := true }] = some [] := by
  decide

/-- Duplicate non-pivot literals from both parents collapse in the union. -/
theorem duplicateResolventLiteralCollapsed :
    resolveClause? 0
      [{ variable := 0, positive := true }, { variable := 1, positive := true }]
      [{ variable := 0, positive := false }, { variable := 1, positive := true }] =
        some [{ variable := 1, positive := true }] := by
  decide

/-- A resolvent containing complementary non-pivot literals is rejected. -/
theorem tautologicalResolventRejected :
    resolveClause? 0
      [{ variable := 0, positive := true }, { variable := 1, positive := true }]
      [{ variable := 0, positive := false }, { variable := 1, positive := false }] =
        none := by
  decide

def nonemptyRootExample : Certificate where
  variables := 2
  clauses := [
    [{ variable := 0, positive := true }, { variable := 1, positive := true }],
    [{ variable := 0, positive := false }]
  ]
  nodes := [.input 0, .input 1, .resolve 0 1 0]
  root := 2

/-- A correctly formed but nonempty final resolvent is not a refutation. -/
theorem nonemptyRootRejected :
    checkDecoded nonemptyRootExample = false := by
  decide

def unreachableNodeExample : Certificate where
  variables := 1
  clauses := [
    [{ variable := 0, positive := true }],
    [{ variable := 0, positive := false }],
    []
  ]
  nodes := [
    .input 0,
    .input 1,
    .resolve 0 1 0,
    .input 2
  ]
  root := 3

/-- A final empty input clause cannot hide an earlier unreachable node. -/
theorem unreachableNodeRejected :
    checkDecoded unreachableNodeExample = false := by
  decide


/-! ## Semantic interpretation

This layer gives clauses a direct propositional meaning. It is intentionally
separate from the decoded evaluator: the next proof obligation is to connect
each executable resolution step to preservation of this meaning.
-/

/-- A Boolean valuation of the zero-based variable universe. -/
abbrev Valuation := Nat → Bool

/-- The truth value of a literal under a valuation. -/
def Literal.eval (valuation : Valuation) (lit : Literal) : Bool :=
  if lit.positive then valuation lit.variable else !(valuation lit.variable)

/-- A clause is satisfied when at least one of its literals is true. -/
def Clause.eval (valuation : Valuation) (clause : Clause) : Bool :=
  clause.any (Literal.eval valuation)

/-- A CNF is satisfied when every input clause is satisfied. -/
def CNF.eval (valuation : Valuation) (base : CNF) : Bool :=
  base.all (Clause.eval valuation)

/-- The empty clause is false under every valuation. -/
theorem emptyClauseFalse (valuation : Valuation) :
    Clause.eval valuation [] = false := by
  rfl

/-- The unit-conflict fixture has an explicit derivation of the empty clause. -/
theorem unitConflictExampleDerivesEmpty :
    Derives unitConflictExample.clauses [] := by
  have hpos :
      Derives unitConflictExample.clauses
        [{ variable := 0, positive := true }] :=
    Derives.input (by decide)
  have hneg :
      Derives unitConflictExample.clauses
        [{ variable := 0, positive := false }] :=
    Derives.input (by decide)
  exact Derives.resolve hpos hneg (by decide)

/-- The concrete unit-conflict input CNF is propositionally unsatisfiable. -/
theorem unitConflictExampleUnsatisfiable :
    ∀ valuation : Valuation,
      CNF.eval valuation unitConflictExample.clauses = false := by
  intro valuation
  cases h : valuation 0 <;>
    simp [unitConflictExample, CNF.eval, Clause.eval, Literal.eval, h]

/-- The concrete empty-clause derivation agrees with the unsatisfiability result. -/
theorem unitConflictDerivationAndSemantics :
    Derives unitConflictExample.clauses [] ∧
    (∀ valuation : Valuation,
      CNF.eval valuation unitConflictExample.clauses = false) :=
  ⟨unitConflictExampleDerivesEmpty, unitConflictExampleUnsatisfiable⟩

end Curia.Resolution
