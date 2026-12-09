import Mathlib

/-!
# Coalgebraic Bisimulation Quotients, Kalman Observability & Switched Hankel Realization

Self-contained Lean 4 formalization (`0 sorry`, standard axioms `{Classical.choice, Quot.sound, propext}`)
unifying deterministic coalgebraic behavioral minimization, right-adjoint future closure,
category-theoretic idempotent reflection, exact product quotients with exponential horizon gaps,
continuous-state Kalman observability via Cayley–Hamilton, dimension-independent horizon-1
collapse for rank-1 Householder / Gated DeltaNet transitions, and Carlyle–Paz–Fliess switched
linear Hankel realization and finite shift-block identification certificates:

1. **Part I — Typed Deterministic Transition Systems & Complete Finite Futures:**
   Totalized outcome doctrines (`OutcomeDoctrine`), constructor-exact functorial mapping
   (`Outcome.map`) and relation lifting (`Outcome.Rel`, `rel_kernel_iff_map_eq`), typed
   deterministic systems (`DeterministicSystem`, `Hom`), finite-horizon signatures (`Horizon`,
   `depthSignature`, `truncate`), finite-depth equivalence towers (`DepthRelation`,
   `finiteDepthKernel`), and maximal sound future congruence (`FutureEquivalent`,
   `futureEquivalent_iff_step`, `futureEquivalent_sound`, `soundCongruence_le_futureEquivalent`).
2. **Part II — Effective Behavioral Quotient & Terminal Universal Property:**
   Choice-free complete-future quotient (`CrystalState`, `crystalQuotient`, `crystalSystem`,
   `crystalProjection`), naturality of depth and complete signatures (`depthSignature_naturality`,
   `completeSignature_naturality`), future separation (`FutureSeparated`,
   `crystalSystem_futureSeparated`), universal reflection (`reflectionFactor`,
   `crystal_reflector_universal`), canonical bijection with the realized signature range
   (`crystalToRealizedSignature_bijective`, `crystalSignatureEquiv`), and terminality among
   effective deterministic quotients (`realizedQuotientTerminalFactor_unique`,
   `crystal_terminal_effective_quotient`).
3. **Part III — Right-Adjoint Future Closure & Structural Congruence Meets:**
   Pointwise inclusion partial orders on `EquivalenceFamily` and `StructuralCongruence`, relative
   continuation depth towers (`RelativeDepth`), right-adjoint future closure (`futureClosure`,
   `inclusion_le_iff_le_futureClosure`), characterization `E = Γ(PresentEquivalent)`
   (`completeFutureCongruence_eq_futureClosure_present`), internal meets (`structuralMeet`),
   arbitrary meet preservation (`futureClosure_meet`), and explicit nonempty raw pointwise
   intersection formulas (`structuralMeet_rel_iff`, `futureClosure_rawMeet_iff`).
4. **Part IV — Idempotent Category-Theoretic Reflector, Exact Product Quotients & Exponential Horizon Gap:**
   Finite-carrier Moore/Hopcroft stabilization bounds (`finite_carrier_stabilization_exact`,
   `finite_carrier_moore_bound`, `finite_carrier_moore_bound_of_obs_split`, `moore_bound_tight`),
   strict idempotence (`crystalQuotient_bijective_of_futureSeparated`, `crystalIdempotentIso`,
   `crystalIdempotent_naturality`) packaged as a Mathlib `CategoryTheory.Functor` and
   `CategoryTheory.Iso` (`crystalFunctor`, `crystalUnit`, `crystalIdempotentNatIso`), exact product
   minimization (`prodSystem_depthRelation_iff`, `prodSystem_futureEquivalent_iff`,
   `prodCrystalEquiv`, `prodSystem_futureSeparated`, `prodCrystalSystemIso`), and the literal
   exponential product horizon gap (`prodSystem_stabilizes_at_max`, `prodSystem_finite_moore_gap`,
   `delaySystem_prod_tight_gap`, `exponential_product_horizon_gap`).
5. **Part V — Continuous-State Kalman Observability, Cayley–Hamilton Collapse & Horizon-1 Householder Law:**
   Embedding of arbitrary linear state-space models `(A, C)` over any commutative ring `K`
   (including the infinite continuous state space `Fin d → ℝ`, `ssmSystem_infinite_real`),
   exact polynomial-annihilator collapse (`monic_annihilator_obs_collapse`,
   `ssm_stabilizes_of_monic_annihilator`), Cayley–Hamilton depth `d - 1` collapse and nilpotent
   shift sharpness (`cayley_hamilton_obs_collapse`, `ssm_stabilizes_at_dim_sub_one`,
   `ssm_horizon_dim_sub_one_sharp`), Kalman observability quotient isomorphism and rank condition
   (`unobsSubspace`, `ssm_crystal_equiv_obsQuotient`, `ssm_futureSeparated_iff_obsMatrix_rank_eq_dim`,
   `obsQuotient_finrank_eq_obsMatrix_rank`), parallel-SSM product stabilization at
   `max (d₁ - 1) (d₂ - 1)` (`ssm_prod_stabilizes_at_max`), and dimension-independent horizon-1
   crystallization for rank-1 Householder / Gated DeltaNet transitions
   (`deltaTransitionMatrix_quadratic_annihilator`, `householder_ssm_stabilizes_at_one`,
   `householder_unobsSubspace_eq_horizon1`, `householder_horizon_one_sharp`).
6. **Part VI — Switched Linear Hankel Realization & Finite Shift-Block Identification Certificates:**
   Carlyle–Paz–Fliess switched linear realization theorem (`realizes_iff_hankel_finrank`),
   dimension-bounded witnessing words (`exists_short_nonzero_word`), invertible Hankel minor
   minimum-width certificate (`width_ge_of_invertible_block`), similarity and full-language
   identification from one-letter shifted Hankel blocks (`similarity_of_shifted_blocks`,
   `response_eq_of_shifted_blocks`), and existence of short invertible minors for reachable
   observable machines (`exists_short_invertible_block`).

## Prior Art & Attribution
- **Provenance Badge:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample` + `Conditional Reduction / Cross-Domain Bridge`.
- **Behavioral Minimization, Coalgebraic Reflection & Finite-State Bounds:**
  - Edward F. Moore (1956), *"Gedanken-experiments on sequential machines"*, in *Automata Studies*
    (C. E. Shannon & J. McCarthy, eds., Princeton Univ. Press), pp. 129–153 — state
    distinguishability bound `N - 1` (and `N - 2` with non-constant observations) for `N`-state
    deterministic finite machines.
  - John Myhill (1957) and Anil Nerode (1958), *"Linear automaton transformations"*, *Proceedings of
    the AMS* 9(4), pp. 541–544 — canonical minimal behavioral quotient.
  - Jan J. M. M. Rutten (2000), *"Universal coalgebra: a theory of systems"*, *Theoretical Computer
    Science* 249(1), pp. 3–80 — bisimulation quotients and final/minimal coalgebraic reflection.
- **Continuous-State Kalman Observability, Hankel Realization & Rank-1 Transitions:**
  - Rudolf E. Kalman (1960), *"On the General Theory of Control Systems"*, *Proceedings of the 1st
    IFAC World Congress*, Moscow, pp. 481–492 — linear state-space observability matrix,
    Cayley–Hamilton `d`-step observability collapse, and observability quotient.
  - Jack W. Carlyle and Azaria Paz (1971), *"Realizations by stochastic finite automata"*, *Journal
    of Computer and System Sciences* 5(1), pp. 26–40 — Hankel rank realization characterization.
  - Michel Fliess (1974), *"Matrices de Hankel"*, *Journal de Mathématiques Pures et Appliquées*
    53, pp. 197–222 — finite Hankel rank characterization of weighted rational series and bilinear
    realizations.
  - Stefan Kiefer (2020), *"Notes on Equivalence and Minimization of Weighted Automata"*,
    `arXiv:2009.01217` — concise modern presentation of Hankel matrix rank and short distinguishing
    words.
  - Songlin Yang, Jan Kautz, and Ali Hatamizadeh (ICLR 2025), *"Gated Delta Networks: Improving
    Mamba2 with Delta Rule"* — rank-1 generalized Householder / delta-rule state transitions
    (`A = α (I - β k kᵀ)`), shown here to satisfy a universal degree-2 annihilator giving
    dimension-independent horizon-1 observability collapse.

## Scope & Non-Claims
- Parts I–IV apply to deterministic typed transition systems with declared generator rosters and
  observation maps. They prove universal existence, idempotence, exact product minimization, and
  sharp horizon bounds for behavioral quotients; they do not prove algorithmic time complexity
  (e.g., `O(n log n)` Hopcroft partition refinement) or cover nondeterministic/probabilistic
  bisimulation.
- Parts V–VI apply to finite-dimensional exact linear (and finitely switched linear) state-space
  systems over commutative rings or fields. The Cayley–Hamilton horizon-`d - 1` collapse,
  rank-1 Householder horizon-1 collapse, and Hankel rank characterizations rely on exact linearity;
  nonlinear recurrent activations and noisy state observations are outside the scope of these exact
  algebraic collapses.
-/

set_option autoImplicit false

namespace StandaloneProofs.AutomataAndObservability.CoalgebraicBisimulationAndObservabilityQuotient

open scoped BigOperators Matrix
open Finset Polynomial

/-! ## Part I — Typed Deterministic Transition Systems & Complete Finite Futures -/

section OutcomeDoctrineSection

universe uDoctrine uState uState' uState''

/-- Ambient typed outcome doctrine. Structural exclusion is an explicit two-valued declaration whose
constructor witness remains proof-irrelevant. -/
structure OutcomeDoctrine where
  Color : Type uDoctrine
  Generator : Color → Type uDoctrine
  LiveTag : {c : Color} → Generator c → Type uDoctrine
  target : {c : Color} → (a : Generator c) → LiveTag a → Color
  LiveLabel : {c : Color} → (a : Generator c) → LiveTag a → Type uDoctrine
  NonliveTag : {c : Color} → Generator c → Type uDoctrine
  NonlivePayload : {c : Color} → (a : Generator c) → NonliveTag a → Type uDoctrine
  hasExclusion : {c : Color} → Generator c → Bool

namespace OutcomeDoctrine

/-- Totalized outcome of one primitive generator on a color-indexed carrier. -/
inductive Outcome (D : OutcomeDoctrine.{uDoctrine}) (X : D.Color → Type uState)
    {c : D.Color} (a : D.Generator c) : Type (max uDoctrine uState) where
  | live (tag : D.LiveTag a) (label : D.LiveLabel a tag) (next : X (D.target a tag))
  | nonlive (tag : D.NonliveTag a) (payload : D.NonlivePayload a tag)
  | excluded (witness : D.hasExclusion a = true)

namespace Outcome

variable {D : OutcomeDoctrine.{uDoctrine}} {X : D.Color → Type uState}
  {Y : D.Color → Type uState'} {c : D.Color} {a : D.Generator c}

/-- Functorial action on live successor states. -/
def map (f : (d : D.Color) → X d → Y d) : D.Outcome X a → D.Outcome Y a
  | .live tag label next => .live tag label (f _ next)
  | .nonlive tag payload => .nonlive tag payload
  | .excluded witness => .excluded witness

@[simp] theorem map_live (f : (d : D.Color) → X d → Y d) (tag : D.LiveTag a)
    (label : D.LiveLabel a tag) (next : X (D.target a tag)) :
    map f (.live tag label next) = .live tag label (f _ next) := rfl

@[simp] theorem map_nonlive (f : (d : D.Color) → X d → Y d) (tag : D.NonliveTag a)
    (payload : D.NonlivePayload a tag) :
    map f (.nonlive tag payload) = .nonlive tag payload := rfl

@[simp] theorem map_excluded (f : (d : D.Color) → X d → Y d) (witness : D.hasExclusion a = true) :
    map f (.excluded witness) = .excluded witness := rfl

@[simp] theorem map_id (u : D.Outcome X a) : map (fun _ x => x) u = u := by
  cases u <;> rfl

@[simp] theorem map_comp {Z : D.Color → Type uState''} (f : (d : D.Color) → X d → Y d)
    (g : (d : D.Color) → Y d → Z d) (u : D.Outcome X a) :
    map (fun d x => g d (f d x)) u = map g (map f u) := by
  cases u <;> rfl

/-- Constructor-exact heterogeneous lifting of a color-indexed relation. -/
inductive Rel (R : (d : D.Color) → X d → Y d → Prop) :
    D.Outcome X a → D.Outcome Y a → Prop where
  | live (tag : D.LiveTag a) (label : D.LiveLabel a tag)
      {x : X (D.target a tag)} {y : Y (D.target a tag)} (related : R _ x y) :
      Rel R (.live tag label x) (.live tag label y)
  | nonlive (tag : D.NonliveTag a) (payload : D.NonlivePayload a tag) :
      Rel R (.nonlive tag payload) (.nonlive tag payload)
  | excluded (left right : D.hasExclusion a = true) :
      Rel R (.excluded left) (.excluded right)

theorem Rel.mono {R S : (d : D.Color) → X d → Y d → Prop}
    (h : ∀ d x y, R d x y → S d x y) {u : D.Outcome X a} {v : D.Outcome Y a} :
    Rel R u v → Rel S u v
  | .live tag label related => .live tag label (h _ _ _ related)
  | .nonlive tag payload => .nonlive tag payload
  | .excluded left right => .excluded left right

/-- Graph relations are preserved by the outcome map. -/
theorem rel_graph (f : (d : D.Color) → X d → Y d) (u : D.Outcome X a) :
    Rel (fun d x y => f d x = y) u (map f u) := by
  cases u with
  | live tag label next => exact .live tag label rfl
  | nonlive tag payload => exact .nonlive tag payload
  | excluded witness => exact .excluded witness witness

/-- Exact kernel law for constructor-indexed relation lifting. -/
theorem rel_kernel_iff_map_eq (f : (d : D.Color) → X d → Y d) (u v : D.Outcome X a) :
    Rel (fun d x y => f d x = f d y) u v ↔ map f u = map f v := by
  constructor
  · intro huv
    cases huv with
    | live tag label related =>
        exact congrArg (fun next => (.live tag label next : D.Outcome Y a)) related
    | nonlive _ _ => rfl
    | excluded _ _ => rfl
  · intro h
    cases u <;> cases v <;> simp only [map_live, map_nonlive, map_excluded] at h
    · injection h with hTag hLabel hNext; subst hTag; subst hLabel
      exact .live _ _ (eq_of_heq hNext)
    · cases h
    · cases h
    · cases h
    · injection h with hTag hPayload; subst hTag; subst hPayload
      exact .nonlive _ _
    · cases h
    · cases h
    · cases h
    · exact .excluded _ _

/-- Equality is the special case of the exact relation lifting. -/
theorem rel_eq_iff_eq (u v : D.Outcome X a) :
    Rel (fun _ x y => x = y) u v ↔ u = v := by
  simpa using rel_kernel_iff_map_eq (f := fun _ x => x) u v

end Outcome
end OutcomeDoctrine

end OutcomeDoctrineSection

section DeterministicSystemDef

universe uDoctrine uObservation uState

/-- A selected generator grammar inside an ambient outcome doctrine. -/
structure GeneratorRoster (D : OutcomeDoctrine.{uDoctrine}) where
  Admitted : {c : D.Color} → D.Generator c → Prop

namespace GeneratorRoster

/-- Proof-irrelevant subtype of generators admitted by a roster. -/
abbrev Generator {D : OutcomeDoctrine.{uDoctrine}} (G : GeneratorRoster D) (c : D.Color) :=
  {a : D.Generator c // G.Admitted a}

end GeneratorRoster

/-- Names and value types for distinguished present observations of an outcome doctrine. -/
structure ObservationDoctrine (D : OutcomeDoctrine.{uDoctrine}) where
  Name : D.Color → Type uObservation
  Value : {c : D.Color} → Name c → Type uObservation

/-- Deterministic transition system for fixed typed outcome, generator, and observation doctrines. -/
structure DeterministicSystem (D : OutcomeDoctrine.{uDoctrine}) (G : GeneratorRoster D)
    (O : ObservationDoctrine D) where
  State : D.Color → Type uState
  observe : {c : D.Color} → (i : O.Name c) → State c → O.Value i
  evaluate : {c : D.Color} → (a : G.Generator c) → State c → D.Outcome State a.1

namespace DeterministicSystem

variable {D : OutcomeDoctrine} {G : GeneratorRoster D} {O : ObservationDoctrine D}
  {X : DeterministicSystem D G O} {Y : DeterministicSystem D G O}
  {Z : DeterministicSystem D G O} {W : DeterministicSystem D G O}

/-- A system morphism preserves every observation and commutes with every totalized evaluator. -/
structure Hom (X : DeterministicSystem D G O) (Y : DeterministicSystem D G O) where
  toState : (c : D.Color) → X.State c → Y.State c
  observe_naturality : ∀ {c : D.Color} (i : O.Name c) (x : X.State c),
    Y.observe i (toState c x) = X.observe i x
  evaluate_naturality : ∀ {c : D.Color} (a : G.Generator c) (x : X.State c),
    OutcomeDoctrine.Outcome.map toState (X.evaluate a x) = Y.evaluate a (toState c x)

/-- System morphisms are equal when their state maps agree pointwise. -/
theorem Hom.ext {f g : Hom X Y} (h : ∀ c x, f.toState c x = g.toState c x) : f = g := by
  cases f with | mk f _ _ =>
  cases g with | mk g _ _ =>
  have hfg : f = g := funext fun c => funext (h c)
  cases hfg; rfl

/-- Identity deterministic-system morphism. -/
def Hom.id (X : DeterministicSystem D G O) : Hom X X where
  toState := fun _ x => x
  observe_naturality := fun _ _ => rfl
  evaluate_naturality := fun a x => OutcomeDoctrine.Outcome.map_id (X.evaluate a x)

/-- Composition of deterministic-system morphisms. -/
def Hom.comp (g : Hom Y Z) (f : Hom X Y) : Hom X Z where
  toState := fun c x => g.toState c (f.toState c x)
  observe_naturality := fun i x => (g.observe_naturality i _).trans (f.observe_naturality i x)
  evaluate_naturality := fun a x => by
    rw [OutcomeDoctrine.Outcome.map_comp, f.evaluate_naturality, g.evaluate_naturality]

@[simp] theorem Hom.id_toState (c : D.Color) (x : X.State c) :
    (Hom.id X).toState c x = x := rfl

@[simp] theorem Hom.comp_toState (g : Hom Y Z) (f : Hom X Y) (c : D.Color) (x : X.State c) :
    (Hom.comp g f).toState c x = g.toState c (f.toState c x) := rfl

theorem Hom.comp_assoc (h : Hom Z W) (g : Hom Y Z) (f : Hom X Y) :
    Hom.comp h (Hom.comp g f) = Hom.comp (Hom.comp h g) f :=
  Hom.ext fun _ _ => rfl

theorem Hom.id_comp (f : Hom X Y) : Hom.comp (Hom.id Y) f = f :=
  Hom.ext fun _ _ => rfl

theorem Hom.comp_id (f : Hom X Y) : Hom.comp f (Hom.id X) = f :=
  Hom.ext fun _ _ => rfl

/-- Graph fiber of one declared live branch. -/
structure LiveFiber (X : DeterministicSystem D G O) {c : D.Color}
    (a : G.Generator c) (tag : D.LiveTag a.1) where
  source : X.State c
  label : D.LiveLabel a.1 tag
  next : X.State (D.target a.1 tag)
  realizes : X.evaluate a source = .live tag label next

/-- Graph fiber of one nonlive disposition tag. -/
structure NonliveFiber (X : DeterministicSystem D G O) {c : D.Color}
    (a : G.Generator c) (tag : D.NonliveTag a.1) where
  source : X.State c
  payload : D.NonlivePayload a.1 tag
  realizes : X.evaluate a source = .nonlive tag payload

/-- Graph fiber of structural exclusion. -/
structure ExcludedFiber (X : DeterministicSystem D G O) {c : D.Color} (a : G.Generator c) where
  source : X.State c
  witness : D.hasExclusion a.1 = true
  realizes : X.evaluate a source = .excluded witness

/-- Choice-free attempted domain containing live and semantic nonlive graph fibers. -/
inductive AttemptedDomain (X : DeterministicSystem D G O) {c : D.Color} (a : G.Generator c) where
  | live (tag : D.LiveTag a.1) (entry : LiveFiber X a tag)
  | nonlive (tag : D.NonliveTag a.1) (entry : NonliveFiber X a tag)

namespace AttemptedDomain

variable {c : D.Color} {a : G.Generator c}

def source (entry : AttemptedDomain X a) : X.State c :=
  match entry with
  | .live _ fiber => fiber.source
  | .nonlive _ fiber => fiber.source

def outcome (entry : AttemptedDomain X a) : D.Outcome X.State a.1 :=
  match entry with
  | .live tag fiber => .live tag fiber.label fiber.next
  | .nonlive tag fiber => .nonlive tag fiber.payload

theorem realizes (entry : AttemptedDomain X a) :
    X.evaluate a entry.source = entry.outcome := by
  cases entry with
  | live _ fiber => exact fiber.realizes
  | nonlive _ fiber => exact fiber.realizes

end AttemptedDomain

/-- Exhaustive choice-free classification of a source state as attempted or excluded. -/
inductive AttemptClassification (X : DeterministicSystem D G O) {c : D.Color} (a : G.Generator c) where
  | attempted (entry : AttemptedDomain X a)
  | excluded (entry : ExcludedFiber X a)

def classifyAttempt (X : DeterministicSystem D G O) {c : D.Color} (a : G.Generator c)
    (x : X.State c) : AttemptClassification X a := by
  cases h : X.evaluate a x with
  | live tag label next => exact .attempted (.live tag ⟨x, label, next, h⟩)
  | nonlive tag payload => exact .attempted (.nonlive tag ⟨x, payload, h⟩)
  | excluded witness => exact .excluded ⟨x, witness, h⟩

end DeterministicSystem

end DeterministicSystemDef

section FiniteHorizonFutures

universe uSemantic uState uIndex

namespace DeterministicSystem

variable {D : OutcomeDoctrine.{uSemantic}} {G : GeneratorRoster D}
  {O : ObservationDoctrine.{uSemantic, uSemantic} D} {X : DeterministicSystem D G O}

/-- Product of all distinguished present observation values at one color. -/
abbrev PresentObservation (O : ObservationDoctrine.{uSemantic, uSemantic} D)
    (c : D.Color) : Type uSemantic :=
  (i : O.Name c) → O.Value (c := c) i

/-- Present observation tuple of a state. -/
def presentSignature (X : DeterministicSystem D G O) {c : D.Color}
    (x : X.State c) : PresentObservation O c :=
  fun i => X.observe i x

/-- Recursive finite-horizon signature carrier. -/
def Horizon (D : OutcomeDoctrine.{uSemantic}) (G : GeneratorRoster D)
    (O : ObservationDoctrine.{uSemantic, uSemantic} D) : Nat → D.Color → Type uSemantic
  | 0, c => PresentObservation O c
  | Nat.succ n, c =>
      Prod (PresentObservation O c) ((a : G.Generator c) → D.Outcome (Horizon D G O n) a.1)

@[simp] theorem horizon_zero (c : D.Color) :
    Horizon D G O 0 c = PresentObservation O c := rfl

@[simp] theorem horizon_succ (n : Nat) (c : D.Color) :
    Horizon D G O (Nat.succ n) c =
      Prod (PresentObservation O c) ((a : G.Generator c) → D.Outcome (Horizon D G O n) a.1) := rfl

/-- Depth-`n` future signature of a state. -/
def depthSignature (X : DeterministicSystem D G O) :
    (n : Nat) → (c : D.Color) → X.State c → Horizon D G O n c
  | 0, _, x => presentSignature X x
  | Nat.succ n, _, x =>
      (presentSignature X x, fun a => OutcomeDoctrine.Outcome.map (depthSignature X n) (X.evaluate a x))

@[simp] theorem depthSignature_zero (X : DeterministicSystem D G O) (c : D.Color) (x : X.State c) :
    depthSignature X 0 c x = presentSignature X x := rfl

@[simp] theorem depthSignature_succ (X : DeterministicSystem D G O) (n : Nat)
    (c : D.Color) (x : X.State c) :
    depthSignature X (Nat.succ n) c x =
      (presentSignature X x, fun a => OutcomeDoctrine.Outcome.map (depthSignature X n) (X.evaluate a x)) := rfl

/-- Canonical truncation from horizon `n + 1` to horizon `n`. -/
def truncate (D : OutcomeDoctrine.{uSemantic}) (G : GeneratorRoster D)
    (O : ObservationDoctrine.{uSemantic, uSemantic} D) :
    (n : Nat) → (c : D.Color) → Horizon D G O (Nat.succ n) c → Horizon D G O n c
  | 0, _, signature => signature.1
  | Nat.succ n, _, signature =>
      (signature.1, fun a => OutcomeDoctrine.Outcome.map (truncate D G O n) (signature.2 a))

@[simp] theorem truncate_zero (c : D.Color) (signature : Horizon D G O 1 c) :
    truncate D G O 0 c signature = signature.1 := rfl

@[simp] theorem truncate_succ (n : Nat) (c : D.Color)
    (signature : Horizon D G O (Nat.succ (Nat.succ n)) c) :
    truncate D G O (Nat.succ n) c signature =
      (signature.1, fun a => OutcomeDoctrine.Outcome.map (truncate D G O n) (signature.2 a)) := rfl

@[simp] theorem truncate_depthSignature (X : DeterministicSystem D G O) (n : Nat)
    (c : D.Color) (x : X.State c) :
    truncate D G O n c (depthSignature X (Nat.succ n) c x) = depthSignature X n c x := by
  induction n generalizing c with
  | zero => rfl
  | succ n ih =>
      refine Prod.ext rfl (funext fun a => ?_)
      change OutcomeDoctrine.Outcome.map (truncate D G O n)
          (OutcomeDoctrine.Outcome.map (depthSignature X (Nat.succ n)) (X.evaluate a x)) =
        OutcomeDoctrine.Outcome.map (depthSignature X n) (X.evaluate a x)
      rw [← OutcomeDoctrine.Outcome.map_comp]
      have hfn : (fun d y => truncate D G O n d (depthSignature X (Nat.succ n) d y)) =
          depthSignature X n := funext fun d => funext fun y => ih d y
      rw [hfn]

/-- Countable product of all finite-horizon signature carriers. -/
def CompleteFiniteFuture (D : OutcomeDoctrine.{uSemantic}) (G : GeneratorRoster D)
    (O : ObservationDoctrine.{uSemantic, uSemantic} D) (c : D.Color) : Type uSemantic :=
  (n : Nat) → Horizon D G O n c

/-- Complete finite-future signature `τ(x) = (σ_n(x))_{n < ω}`. -/
def completeSignature (X : DeterministicSystem D G O) (c : D.Color) (x : X.State c) :
    CompleteFiniteFuture D G O c :=
  fun n => depthSignature X n c x

@[simp] theorem completeSignature_apply (X : DeterministicSystem D G O) (c : D.Color)
    (x : X.State c) (n : Nat) :
    completeSignature X c x n = depthSignature X n c x := rfl

@[simp] theorem completeSignature_compatible (X : DeterministicSystem D G O) (c : D.Color)
    (x : X.State c) (n : Nat) :
    truncate D G O n c (completeSignature X c x (Nat.succ n)) = completeSignature X c x n :=
  truncate_depthSignature X n c x

/-- A color-indexed binary relation on one deterministic system. -/
abbrev RelationFamily (X : DeterministicSystem D G O) :=
  (c : D.Color) → X.State c → X.State c → Prop

/-- Equality of every distinguished present observation. -/
def PresentEquivalent (X : DeterministicSystem D G O) (c : D.Color) (x y : X.State c) : Prop :=
  ∀ i : O.Name c, X.observe i x = X.observe i y

/-- One future-refinement step comparing outcomes via `Outcome.Rel`. -/
def FutureStep (X : DeterministicSystem D G O) (R : RelationFamily X) : RelationFamily X :=
  fun c x y =>
    PresentEquivalent X c x y ∧
      ∀ a : G.Generator c, OutcomeDoctrine.Outcome.Rel R (X.evaluate a x) (X.evaluate a y)

/-- Finite-depth relation tower, starting at present observation equality. -/
def DepthRelation (X : DeterministicSystem D G O) : Nat → RelationFamily X
  | 0 => PresentEquivalent X
  | Nat.succ n => FutureStep X (DepthRelation X n)

/-- Complete future equivalence across all finite horizons. -/
def FutureEquivalent (X : DeterministicSystem D G O) : RelationFamily X :=
  fun c x y => ∀ n, DepthRelation X n c x y

@[simp] theorem depthRelation_zero (c : D.Color) (x y : X.State c) :
    DepthRelation X 0 c x y ↔ PresentEquivalent X c x y := Iff.rfl

@[simp] theorem depthRelation_succ (n : Nat) (c : D.Color) (x y : X.State c) :
    DepthRelation X (Nat.succ n) c x y ↔ FutureStep X (DepthRelation X n) c x y := Iff.rfl

theorem futureStep_mono {R S : RelationFamily X} (h : ∀ c x y, R c x y → S c x y) :
    ∀ c x y, FutureStep X R c x y → FutureStep X S c x y :=
  fun _ _ _ hxy => ⟨hxy.1, fun a => OutcomeDoctrine.Outcome.Rel.mono h (hxy.2 a)⟩

private theorem outcomeRel_iff_map_eq_gen {Y : D.Color → Type uSemantic}
    (R : (c : D.Color) → X.State c → X.State c → Prop) (f : (c : D.Color) → X.State c → Y c)
    (hR : ∀ c x y, R c x y ↔ f c x = f c y) {c : D.Color} {a : D.Generator c}
    (u v : D.Outcome X.State a) :
    OutcomeDoctrine.Outcome.Rel R u v ↔
      OutcomeDoctrine.Outcome.map f u = OutcomeDoctrine.Outcome.map f v :=
  ⟨fun huv => (OutcomeDoctrine.Outcome.rel_kernel_iff_map_eq f u v).1
      (OutcomeDoctrine.Outcome.Rel.mono (fun d x y hxy => (hR d x y).1 hxy) huv),
   fun huv => OutcomeDoctrine.Outcome.Rel.mono (fun d x y hxy => (hR d x y).2 hxy)
      ((OutcomeDoctrine.Outcome.rel_kernel_iff_map_eq f u v).2 huv)⟩

theorem outcomeRel_iff_map_eq (R : (c : D.Color) → X.State c → X.State c → Prop)
    (f : (c : D.Color) → X.State c → Horizon D G O 0 c)
    (hR : ∀ c x y, R c x y ↔ f c x = f c y) {c : D.Color} {a : D.Generator c}
    (u v : D.Outcome X.State a) :
    OutcomeDoctrine.Outcome.Rel R u v ↔
      OutcomeDoctrine.Outcome.map f u = OutcomeDoctrine.Outcome.map f v :=
  outcomeRel_iff_map_eq_gen R f hR u v

/-- Finite-depth relation is exactly the kernel of the depth signature. -/
theorem finiteDepthKernel (n : Nat) (c : D.Color) (x y : X.State c) :
    DepthRelation X n c x y ↔ depthSignature X n c x = depthSignature X n c y := by
  induction n generalizing c x y with
  | zero => exact ⟨fun h => funext h, fun h i => congrFun h i⟩
  | succ n ih =>
      constructor
      · intro h
        exact Prod.ext (funext h.1) (funext fun a =>
          (outcomeRel_iff_map_eq_gen _ (depthSignature X n) ih _ _).1 (h.2 a))
      · intro h
        exact ⟨fun i => congrFun (congrArg Prod.fst h) i, fun a =>
          (outcomeRel_iff_map_eq_gen _ (depthSignature X n) ih _ _).2
            (congrFun (congrArg Prod.snd h) a)⟩

theorem depthRelation_refl (n : Nat) (c : D.Color) (x : X.State c) :
    DepthRelation X n c x x :=
  (finiteDepthKernel n c x x).2 rfl

theorem depthRelation_symm (n : Nat) {c : D.Color} {x y : X.State c}
    (h : DepthRelation X n c x y) : DepthRelation X n c y x :=
  (finiteDepthKernel n c y x).2 ((finiteDepthKernel n c x y).1 h).symm

theorem depthRelation_trans (n : Nat) {c : D.Color} {x y z : X.State c}
    (hxy : DepthRelation X n c x y) (hyz : DepthRelation X n c y z) :
    DepthRelation X n c x z :=
  (finiteDepthKernel n c x z).2
    (((finiteDepthKernel n c x y).1 hxy).trans ((finiteDepthKernel n c y z).1 hyz))

/-- Every successor horizon refines the preceding horizon. -/
theorem depthRelation_succ_implies (n : Nat) {c : D.Color} {x y : X.State c}
    (h : DepthRelation X (Nat.succ n) c x y) : DepthRelation X n c x y := by
  induction n generalizing c x y with
  | zero => exact h.1
  | succ n ih => exact ⟨h.1, fun a => OutcomeDoctrine.Outcome.Rel.mono (fun _ _ _ => ih) (h.2 a)⟩

theorem futureEquivalent_refl (c : D.Color) (x : X.State c) : FutureEquivalent X c x x :=
  fun n => depthRelation_refl n c x

theorem futureEquivalent_symm {c : D.Color} {x y : X.State c}
    (h : FutureEquivalent X c x y) : FutureEquivalent X c y x :=
  fun n => depthRelation_symm n (h n)

theorem futureEquivalent_trans {c : D.Color} {x y z : X.State c}
    (hxy : FutureEquivalent X c x y) (hyz : FutureEquivalent X c y z) :
    FutureEquivalent X c x z :=
  fun n => depthRelation_trans n (hxy n) (hyz n)

/-- Constructor-exact outcome lifting commutes with any nonempty pointwise intersection. -/
theorem outcomeRel_forall_iff {ι : Type uIndex} (i0 : ι)
    (R : ι → (c : D.Color) → X.State c → X.State c → Prop) {c : D.Color} {a : D.Generator c}
    (u v : D.Outcome X.State a) :
    OutcomeDoctrine.Outcome.Rel (fun d x y => ∀ i, R i d x y) u v ↔
      ∀ i, OutcomeDoctrine.Outcome.Rel (R i) u v := by
  refine ⟨fun huv i => OutcomeDoctrine.Outcome.Rel.mono (fun _ _ _ hxy => hxy i) huv, fun h => ?_⟩
  cases h0 : h i0 with
  | live tag label _ => exact .live tag label fun i => by cases h i with | live _ _ hi => exact hi
  | nonlive tag payload => exact .nonlive tag payload
  | excluded left right => exact .excluded left right

theorem futureStep_forall_iff {ι : Type uIndex} (i0 : ι) (R : ι → RelationFamily X)
    (c : D.Color) (x y : X.State c) :
    FutureStep X (fun d u v => ∀ i, R i d u v) c x y ↔ ∀ i, FutureStep X (R i) c x y :=
  ⟨fun h i => ⟨h.1, fun a => OutcomeDoctrine.Outcome.Rel.mono (fun _ _ _ huv => huv i) (h.2 a)⟩,
   fun h => ⟨(h i0).1, fun a =>
     (outcomeRel_forall_iff i0 R (X.evaluate a x) (X.evaluate a y)).2 fun i => (h i).2 a⟩⟩

/-- Complete future equivalence is a fixed point of one-step future refinement. -/
theorem futureEquivalent_iff_step (c : D.Color) (x y : X.State c) :
    FutureEquivalent X c x y ↔ FutureStep X (FutureEquivalent X) c x y := by
  refine ⟨fun h => ⟨h 0, fun a =>
    (outcomeRel_forall_iff 0 (fun n => DepthRelation X n) (X.evaluate a x) (X.evaluate a y)).2
      fun n => (h (Nat.succ n)).2 a⟩, fun h n => ?_⟩
  cases n with
  | zero => exact h.1
  | succ n => exact ⟨h.1, fun a => OutcomeDoctrine.Outcome.Rel.mono (fun _ _ _ huv => huv n) (h.2 a)⟩

/-- Complete finite-future signature equality coincides with future equivalence. -/
theorem futureEquivalent_iff_completeSignature_eq (c : D.Color) (x y : X.State c) :
    FutureEquivalent X c x y ↔ completeSignature X c x = completeSignature X c y :=
  ⟨fun h => funext fun n => (finiteDepthKernel n c x y).1 (h n),
   fun h n => (finiteDepthKernel n c x y).2 (congrFun h n)⟩

/-- A structural congruence (stable under all generators, without observation constraints). -/
structure IsStructuralCongruence (X : DeterministicSystem D G O) (R : RelationFamily X) : Prop where
  refl : ∀ c x, R c x x
  symm : ∀ c x y, R c x y → R c y x
  trans : ∀ c x y z, R c x y → R c y z → R c x z
  stable : ∀ {c : D.Color} (a : G.Generator c) {x y : X.State c},
    R c x y → OutcomeDoctrine.Outcome.Rel R (X.evaluate a x) (X.evaluate a y)

/-- A sound future congruence (bisimulation): structural congruence refining present equality. -/
structure IsSoundFutureCongruence (X : DeterministicSystem D G O) (R : RelationFamily X) : Prop
    extends IsStructuralCongruence X R where
  observes : ∀ {c : D.Color} {x y : X.State c}, R c x y → PresentEquivalent X c x y

/-- Complete future equivalence is a sound future congruence. -/
theorem futureEquivalent_sound : IsSoundFutureCongruence X (FutureEquivalent X) where
  refl := futureEquivalent_refl
  symm := fun _ _ _ => futureEquivalent_symm
  trans := fun _ _ _ _ => futureEquivalent_trans
  stable := fun {_} a {_ _} hxy => ((futureEquivalent_iff_step _ _ _).1 hxy).2 a
  observes := fun {_ _ _} hxy => hxy 0

/-- Maximality: every sound future congruence lies inside complete future equivalence. -/
theorem soundCongruence_le_futureEquivalent {R : RelationFamily X}
    (hR : IsSoundFutureCongruence X R) :
    ∀ c x y, R c x y → FutureEquivalent X c x y := by
  intro c x y hxy n
  induction n generalizing c x y with
  | zero => exact hR.observes hxy
  | succ n ih =>
      exact ⟨hR.observes hxy,
        fun a => OutcomeDoctrine.Outcome.Rel.mono (fun d u v => ih d u v) (hR.stable a hxy)⟩

end DeterministicSystem

end FiniteHorizonFutures

/-! ## Part II — Effective Behavioral Quotient & Terminal Universal Property -/

section EffectiveQuotient

universe uSemantic uState

namespace DeterministicSystem

variable
    {D : OutcomeDoctrine.{uSemantic}}
    {G : GeneratorRoster D}
    {O : ObservationDoctrine.{uSemantic, uSemantic} D}

/-- The setoid whose classes are complete deterministic futures. -/
def futureSetoid
    (X : DeterministicSystem D G O)
    (c : D.Color) :
    Setoid (X.State c) where
  r := FutureEquivalent X c
  iseqv := {
    refl := futureEquivalent_refl c
    symm := fun h => futureEquivalent_symm h
    trans := fun hxy hyz => futureEquivalent_trans hxy hyz
  }

/-- The minimal behavioral quotient carrier `X_c / FutureEquivalent`. -/
def CrystalState
    (X : DeterministicSystem D G O)
    (c : D.Color) :
    Type uState :=
  Quotient (futureSetoid X c)

/-- Canonical effective-quotient projection. -/
def crystalQuotient
    (X : DeterministicSystem D G O)
    (c : D.Color) :
    X.State c → CrystalState X c :=
  Quotient.mk (futureSetoid X c)

theorem crystalQuotient_surjective
    (X : DeterministicSystem D G O)
    (c : D.Color) :
    Function.Surjective (crystalQuotient X c) := by
  intro q
  refine Quotient.inductionOn q ?_
  intro x
  exact ⟨x, rfl⟩

/-- Effectiveness: two states share a quotient class iff they are future equivalent. -/
theorem crystalQuotient_eq_iff
    (X : DeterministicSystem D G O)
    (c : D.Color)
    (x y : X.State c) :
    crystalQuotient X c x = crystalQuotient X c y ↔
      FutureEquivalent X c x y := by
  constructor
  · exact Quotient.exact
  · intro hxy
    change Quotient.mk (futureSetoid X c) x = Quotient.mk (futureSetoid X c) y
    exact Quotient.sound hxy

/-- Distinguished observations descended through complete-future classes. -/
def crystalObserve
    (X : DeterministicSystem D G O)
    {c : D.Color}
    (i : O.Name c) :
    CrystalState X c → O.Value i :=
  Quotient.lift (X.observe i) (fun _ _ hxy => hxy 0 i)

@[simp] theorem crystalObserve_mk
    (X : DeterministicSystem D G O)
    {c : D.Color}
    (i : O.Name c)
    (x : X.State c) :
    crystalObserve X i (crystalQuotient X c x) = X.observe i x :=
  rfl

/-- Primitive evaluator descended through complete-future classes. -/
def crystalEvaluate
    (X : DeterministicSystem D G O)
    {c : D.Color}
    (a : G.Generator c) :
    CrystalState X c → D.Outcome (CrystalState X) a.1 :=
  Quotient.lift
    (fun x => OutcomeDoctrine.Outcome.map (crystalQuotient X) (X.evaluate a x))
    (fun x y hxy => by
      apply (OutcomeDoctrine.Outcome.rel_kernel_iff_map_eq (crystalQuotient X)
        (X.evaluate a x) (X.evaluate a y)).1
      exact OutcomeDoctrine.Outcome.Rel.mono
        (fun _ _ _ huv => Quotient.sound huv)
        (futureEquivalent_sound.stable a hxy))

@[simp] theorem crystalEvaluate_mk
    (X : DeterministicSystem D G O)
    {c : D.Color}
    (a : G.Generator c)
    (x : X.State c) :
    crystalEvaluate X a (crystalQuotient X c x) =
      OutcomeDoctrine.Outcome.map (crystalQuotient X) (X.evaluate a x) :=
  rfl

/-- The deterministic system carried by the effective behavioral quotient. -/
def crystalSystem
    (X : DeterministicSystem D G O) :
    DeterministicSystem D G O where
  State := CrystalState X
  observe := crystalObserve X
  evaluate := crystalEvaluate X

/-- The quotient projection is a typed deterministic-system morphism. -/
def crystalProjection
    (X : DeterministicSystem D G O) :
    Hom X (crystalSystem X) where
  toState := crystalQuotient X
  observe_naturality := fun _ _ => rfl
  evaluate_naturality := fun _ _ => rfl

/-- Every deterministic-system morphism preserves every finite-horizon signature. -/
theorem depthSignature_naturality
    {X Y : DeterministicSystem D G O}
    (f : Hom X Y)
    (n : Nat)
    (c : D.Color)
    (x : X.State c) :
    depthSignature Y n c (f.toState c x) = depthSignature X n c x := by
  induction n generalizing c with
  | zero =>
      funext i
      exact f.observe_naturality i x
  | succ n ih =>
      apply Prod.ext
      · funext i
        exact f.observe_naturality i x
      · funext a
        change OutcomeDoctrine.Outcome.map (depthSignature Y n) (Y.evaluate a (f.toState c x)) =
          OutcomeDoctrine.Outcome.map (depthSignature X n) (X.evaluate a x)
        rw [← f.evaluate_naturality a x, OutcomeDoctrine.Outcome.map_comp]
        cases h : X.evaluate a x with
        | live tag label next =>
            simp only [OutcomeDoctrine.Outcome.map_live]
            rw [ih]
        | nonlive tag payload =>
            simp only [OutcomeDoctrine.Outcome.map_nonlive]
        | excluded witness =>
            simp only [OutcomeDoctrine.Outcome.map_excluded]

/-- Every deterministic-system morphism preserves the complete finite-future signature. -/
theorem completeSignature_naturality
    {X Y : DeterministicSystem D G O}
    (f : Hom X Y)
    (c : D.Color)
    (x : X.State c) :
    completeSignature Y c (f.toState c x) = completeSignature X c x := by
  funext n
  exact depthSignature_naturality f n c x

/-- System morphisms preserve complete-future equivalence. -/
theorem Hom.preservesFutureEquivalent
    {X Y : DeterministicSystem D G O}
    (f : Hom X Y)
    {c : D.Color}
    {x y : X.State c}
    (hxy : FutureEquivalent X c x y) :
    FutureEquivalent Y c (f.toState c x) (f.toState c y) := by
  apply (futureEquivalent_iff_completeSignature_eq _ _ _).2
  rw [completeSignature_naturality f, completeSignature_naturality f]
  exact (futureEquivalent_iff_completeSignature_eq _ _ _).1 hxy

/-- A system is future-separated (minimal/observable) when future equivalence implies equality. -/
def FutureSeparated (Y : DeterministicSystem D G O) : Prop :=
  ∀ c (y y' : Y.State c), FutureEquivalent Y c y y' → y = y'

/-- The effective behavioral quotient is future-separated. -/
theorem crystalSystem_futureSeparated
    (X : DeterministicSystem D G O) :
    FutureSeparated (crystalSystem X) := by
  intro c q q' hqq'
  revert hqq'
  refine Quotient.inductionOn q ?_
  intro x
  refine Quotient.inductionOn q' ?_
  intro y hqq'
  apply Quotient.sound
  apply (futureEquivalent_iff_completeSignature_eq c x y).2
  rw [← completeSignature_naturality (crystalProjection X) c x]
  rw [← completeSignature_naturality (crystalProjection X) c y]
  exact (futureEquivalent_iff_completeSignature_eq
    (X := crystalSystem X) c (crystalQuotient X c x) (crystalQuotient X c y)).1 hqq'

/-- Functorial action of behavioral minimization on system morphisms. -/
def crystallizeHom
    {X Y : DeterministicSystem D G O}
    (f : Hom X Y) :
    Hom (crystalSystem X) (crystalSystem Y) where
  toState := fun c =>
    Quotient.lift
      (fun x => crystalQuotient Y c (f.toState c x))
      (fun _ _ hxy => Quotient.sound (f.preservesFutureEquivalent hxy))
  observe_naturality := by
    intro c i q
    refine Quotient.inductionOn q ?_
    intro x
    exact f.observe_naturality i x
  evaluate_naturality := by
    intro c a q
    refine Quotient.inductionOn q ?_
    intro x
    change OutcomeDoctrine.Outcome.map
        (fun d q => Quotient.lift (fun u => crystalQuotient Y d (f.toState d u))
          (fun _ _ huv => Quotient.sound (f.preservesFutureEquivalent huv)) q)
        (OutcomeDoctrine.Outcome.map (crystalQuotient X) (X.evaluate a x)) =
      OutcomeDoctrine.Outcome.map (crystalQuotient Y) (Y.evaluate a (f.toState c x))
    rw [← f.evaluate_naturality a x, OutcomeDoctrine.Outcome.map_comp]
    cases X.evaluate a x <;> rfl

@[simp] theorem crystallizeHom_mk
    {X Y : DeterministicSystem D G O}
    (f : Hom X Y)
    (c : D.Color)
    (x : X.State c) :
    (crystallizeHom f).toState c (crystalQuotient X c x) =
      crystalQuotient Y c (f.toState c x) :=
  rfl

theorem crystallizeHom_id (X : DeterministicSystem D G O) :
    crystallizeHom (Hom.id X) = Hom.id (crystalSystem X) := by
  apply Hom.ext
  intro c q
  exact Quotient.inductionOn q fun _ => rfl

theorem crystallizeHom_comp
    {X Y Z : DeterministicSystem D G O}
    (g : Hom Y Z) (f : Hom X Y) :
    crystallizeHom (Hom.comp g f) = Hom.comp (crystallizeHom g) (crystallizeHom f) := by
  apply Hom.ext
  intro c q
  exact Quotient.inductionOn q fun _ => rfl

theorem crystallizeHom_projection_naturality
    {X Y : DeterministicSystem D G O} (f : Hom X Y) :
    Hom.comp (crystallizeHom f) (crystalProjection X) = Hom.comp (crystalProjection Y) f := by
  apply Hom.ext
  intro _ _
  rfl

/-- Direct factorization of any morphism into a future-separated system. -/
def reflectionFactor
    {X Y : DeterministicSystem D G O}
    (f : Hom X Y) (hY : FutureSeparated Y) :
    Hom (crystalSystem X) Y where
  toState := fun c =>
    Quotient.lift (f.toState c) (fun _ _ hxy => hY c _ _ (f.preservesFutureEquivalent hxy))
  observe_naturality := by
    intro c i q
    exact Quotient.inductionOn q fun x => f.observe_naturality i x
  evaluate_naturality := by
    intro c a q
    refine Quotient.inductionOn q ?_
    intro x
    change OutcomeDoctrine.Outcome.map
        (fun d q => Quotient.lift (f.toState d)
          (fun _ _ huv => hY d _ _ (f.preservesFutureEquivalent huv)) q)
        (OutcomeDoctrine.Outcome.map (crystalQuotient X) (X.evaluate a x)) =
      Y.evaluate a (f.toState c x)
    rw [← f.evaluate_naturality a x]
    cases X.evaluate a x <;> rfl

theorem reflectionFactor_comp_projection
    {X Y : DeterministicSystem D G O} (f : Hom X Y) (hY : FutureSeparated Y) :
    Hom.comp (reflectionFactor f hY) (crystalProjection X) = f := by
  apply Hom.ext
  intro _ _
  rfl

theorem reflectionFactor_unique
    {X Y : DeterministicSystem D G O}
    (f : Hom X Y) (hY : FutureSeparated Y)
    (g : Hom (crystalSystem X) Y)
    (hg : Hom.comp g (crystalProjection X) = f) :
    g = reflectionFactor f hY := by
  apply Hom.ext
  intro c q
  refine Quotient.inductionOn q ?_
  intro x
  exact congrArg (fun k : Hom X Y => k.toState c x) hg

/-- Universal property of behavioral minimization as reflector into future-separated systems. -/
theorem crystal_reflector_universal
    {X Y : DeterministicSystem D G O}
    (hY : FutureSeparated Y) (f : Hom X Y) :
    ∃ g : Hom (crystalSystem X) Y,
      Hom.comp g (crystalProjection X) = f ∧
      ∀ g' : Hom (crystalSystem X) Y,
        Hom.comp g' (crystalProjection X) = f → g' = g := by
  refine ⟨reflectionFactor f hY, reflectionFactor_comp_projection f hY, ?_⟩
  intro g hg
  exact reflectionFactor_unique f hY g hg

/-- Injective leg from the behavioral quotient into the complete-signature carrier. -/
def crystalSignatureInclusion
    (X : DeterministicSystem D G O) (c : D.Color) :
    CrystalState X c → CompleteFiniteFuture D G O c :=
  Quotient.lift (completeSignature X c)
    (fun x y hxy => (futureEquivalent_iff_completeSignature_eq c x y).1 hxy)

@[simp] theorem crystalSignature_factorization
    (X : DeterministicSystem D G O) (c : D.Color) (x : X.State c) :
    crystalSignatureInclusion X c (crystalQuotient X c x) = completeSignature X c x :=
  rfl

theorem crystalSignatureInclusion_injective
    (X : DeterministicSystem D G O) (c : D.Color) :
    Function.Injective (crystalSignatureInclusion X c) := by
  intro q q' h
  revert h
  refine Quotient.inductionOn q fun x => Quotient.inductionOn q' fun y hxy => ?_
  exact Quotient.sound ((futureEquivalent_iff_completeSignature_eq c x y).2 hxy)

theorem crystalSignatureInclusion_range_iff
    (X : DeterministicSystem D G O) (c : D.Color) (s : CompleteFiniteFuture D G O c) :
    (∃ q : CrystalState X c, crystalSignatureInclusion X c q = s) ↔
      ∃ x : X.State c, completeSignature X c x = s := by
  constructor
  · rintro ⟨q, hq⟩
    revert hq
    exact Quotient.inductionOn q fun x hx => ⟨x, hx⟩
  · rintro ⟨x, hx⟩
    exact ⟨crystalQuotient X c x, hx⟩

/-- Literal realized complete-signature range of `X`. -/
def RealizedCompleteSignature
    (X : DeterministicSystem D G O) (c : D.Color) : Type uSemantic :=
  {s : CompleteFiniteFuture D G O c // ∃ x : X.State c, completeSignature X c x = s}

def realizedSignatureInclusion
    (X : DeterministicSystem D G O) (c : D.Color) :
    RealizedCompleteSignature X c → CompleteFiniteFuture D G O c :=
  Subtype.val

def completeSignatureCorestriction
    (X : DeterministicSystem D G O) (c : D.Color) :
    X.State c → RealizedCompleteSignature X c :=
  fun x => ⟨completeSignature X c x, ⟨x, rfl⟩⟩

@[simp] theorem realizedSignature_factorization
    (X : DeterministicSystem D G O) (c : D.Color) (x : X.State c) :
    realizedSignatureInclusion X c (completeSignatureCorestriction X c x) =
      completeSignature X c x :=
  rfl

def crystalToRealizedSignature
    (X : DeterministicSystem D G O) (c : D.Color) :
    CrystalState X c → RealizedCompleteSignature X c :=
  fun q => ⟨crystalSignatureInclusion X c q, (crystalSignatureInclusion_range_iff X c _).1 ⟨q, rfl⟩⟩

@[simp] theorem crystalToRealizedSignature_val
    (X : DeterministicSystem D G O) (c : D.Color) (q : CrystalState X c) :
    realizedSignatureInclusion X c (crystalToRealizedSignature X c q) =
      crystalSignatureInclusion X c q :=
  rfl

@[simp] theorem crystalToRealizedSignature_factorization
    (X : DeterministicSystem D G O) (c : D.Color) (x : X.State c) :
    crystalToRealizedSignature X c (crystalQuotient X c x) =
      completeSignatureCorestriction X c x :=
  Subtype.ext (crystalSignature_factorization X c x)

theorem crystalToRealizedSignature_injective
    (X : DeterministicSystem D G O) (c : D.Color) :
    Function.Injective (crystalToRealizedSignature X c) := fun _ _ h =>
  crystalSignatureInclusion_injective X c (congrArg Subtype.val h)

theorem crystalToRealizedSignature_surjective
    (X : DeterministicSystem D G O) (c : D.Color) :
    Function.Surjective (crystalToRealizedSignature X c) := by
  intro s
  rcases s.property with ⟨x, hx⟩
  exact ⟨crystalQuotient X c x, Subtype.ext ((crystalSignature_factorization X c x).trans hx)⟩

theorem crystalToRealizedSignature_bijective
    (X : DeterministicSystem D G O) (c : D.Color) :
    Function.Bijective (crystalToRealizedSignature X c) :=
  ⟨crystalToRealizedSignature_injective X c, crystalToRealizedSignature_surjective X c⟩

noncomputable def crystalSignatureEquiv
    (X : DeterministicSystem D G O) (c : D.Color) :
    CrystalState X c ≃ RealizedCompleteSignature X c :=
  Equiv.ofBijective (crystalToRealizedSignature X c) (crystalToRealizedSignature_bijective X c)

@[simp] theorem crystalSignatureEquiv_apply
    (X : DeterministicSystem D G O) (c : D.Color) (q : CrystalState X c) :
    crystalSignatureEquiv X c q = crystalToRealizedSignature X c q :=
  rfl

noncomputable def realizedSignatureToCrystal
    (X : DeterministicSystem D G O) (c : D.Color) :
    RealizedCompleteSignature X c → CrystalState X c :=
  (crystalSignatureEquiv X c).symm

@[simp] theorem realizedSignatureToCrystal_forward
    (X : DeterministicSystem D G O) (c : D.Color) (q : CrystalState X c) :
    realizedSignatureToCrystal X c (crystalToRealizedSignature X c q) = q :=
  (crystalSignatureEquiv X c).symm_apply_apply q

@[simp] theorem crystalToRealizedSignature_backward
    (X : DeterministicSystem D G O) (c : D.Color) (s : RealizedCompleteSignature X c) :
    crystalToRealizedSignature X c (realizedSignatureToCrystal X c s) = s :=
  (crystalSignatureEquiv X c).apply_symm_apply s

theorem crystalToRealizedSignature_unique
    (X : DeterministicSystem D G O) (c : D.Color)
    (f : CrystalState X c → RealizedCompleteSignature X c)
    (hf : ∀ x : X.State c, f (crystalQuotient X c x) = completeSignatureCorestriction X c x) :
    f = crystalToRealizedSignature X c := by
  funext q
  refine Quotient.inductionOn q fun x => ?_
  change f (crystalQuotient X c x) = crystalToRealizedSignature X c (crystalQuotient X c x)
  rw [hf x, crystalToRealizedSignature_factorization]

/-- Universal quotient elimination rule for a color-indexed surjection. -/
structure EffectiveQuotientMap
    (Source Target : D.Color → Type uState)
    (q : (c : D.Color) → Source c → Target c) where
  surjective : ∀ c, Function.Surjective (q c)
  descend :
    ∀ (P : D.Color → Type uState) (f : (c : D.Color) → Source c → P c),
      (∀ c x y, q c x = q c y → f c x = f c y) → (c : D.Color) → Target c → P c
  descend_comp :
    ∀ (P : D.Color → Type uState) (f : (c : D.Color) → Source c → P c)
      (h : ∀ c x y, q c x = q c y → f c x = f c y) (c : D.Color) (x : Source c),
      descend P f h c (q c x) = f c x

def crystalEffectiveQuotient (X : DeterministicSystem D G O) :
    EffectiveQuotientMap X.State (CrystalState X) (crystalQuotient X) where
  surjective := crystalQuotient_surjective X
  descend := fun _ f h c => Quotient.lift (f c) (fun x y hxy => h c x y (Quotient.sound hxy))
  descend_comp := fun _ _ _ _ _ => rfl

/-- An effective deterministic quotient of a fixed source system `X`. -/
structure DeterministicRealizedQuotient (X : DeterministicSystem D G O) where
  target : DeterministicSystem D G O
  projection : Hom X target
  effective : EffectiveQuotientMap X.State target.State projection.toState

def crystalRealizedQuotient (X : DeterministicSystem D G O) :
    DeterministicRealizedQuotient X where
  target := crystalSystem X
  projection := crystalProjection X
  effective := crystalEffectiveQuotient X

/-- The kernel of every deterministic-system morphism is a sound future congruence. -/
theorem homKernel_sound {X Y : DeterministicSystem D G O} (f : Hom X Y) :
    IsSoundFutureCongruence X (fun c x y => f.toState c x = f.toState c y) where
  refl := fun _ _ => rfl
  symm := fun _ _ _ h => h.symm
  trans := fun _ _ _ _ hxy hyz => hxy.trans hyz
  stable := by
    intro c a x y hxy
    apply (OutcomeDoctrine.Outcome.rel_kernel_iff_map_eq f.toState
      (X.evaluate a x) (X.evaluate a y)).2
    rw [f.evaluate_naturality, f.evaluate_naturality, hxy]
  observes := by
    intro c x y hxy i
    rw [← f.observe_naturality i x, ← f.observe_naturality i y]
    exact congrArg (Y.observe i) hxy

theorem realizedQuotient_kernel_le_future
    {X : DeterministicSystem D G O} (Z : DeterministicRealizedQuotient X) :
    ∀ c x y, Z.projection.toState c x = Z.projection.toState c y → FutureEquivalent X c x y :=
  soundCongruence_le_futureEquivalent (homKernel_sound Z.projection)

def realizedQuotientTerminalState
    {X : DeterministicSystem D G O} (Z : DeterministicRealizedQuotient X) :
    (c : D.Color) → Z.target.State c → CrystalState X c :=
  Z.effective.descend (CrystalState X) (crystalQuotient X)
    (fun c x y hxy => Quotient.sound (realizedQuotient_kernel_le_future Z c x y hxy))

@[simp] theorem realizedQuotientTerminalState_projection
    {X : DeterministicSystem D G O} (Z : DeterministicRealizedQuotient X)
    (c : D.Color) (x : X.State c) :
    realizedQuotientTerminalState Z c (Z.projection.toState c x) = crystalQuotient X c x :=
  Z.effective.descend_comp _ _ _ c x

/-- Canonical factor from any effective deterministic quotient to the behavioral quotient. -/
def realizedQuotientTerminalFactor
    {X : DeterministicSystem D G O} (Z : DeterministicRealizedQuotient X) :
    Hom Z.target (crystalSystem X) where
  toState := realizedQuotientTerminalState Z
  observe_naturality := by
    intro c i z
    rcases Z.effective.surjective c z with ⟨x, rfl⟩
    rw [realizedQuotientTerminalState_projection]
    exact (Z.projection.observe_naturality i x).symm
  evaluate_naturality := by
    intro c a z
    rcases Z.effective.surjective c z with ⟨x, rfl⟩
    change OutcomeDoctrine.Outcome.map (realizedQuotientTerminalState Z)
        (Z.target.evaluate a (Z.projection.toState c x)) =
      crystalEvaluate X a (realizedQuotientTerminalState Z c (Z.projection.toState c x))
    rw [realizedQuotientTerminalState_projection, crystalEvaluate_mk, ← Z.projection.evaluate_naturality a x]
    cases X.evaluate a x with
    | live _ _ _ =>
        simp only [OutcomeDoctrine.Outcome.map_live]
        rw [realizedQuotientTerminalState_projection]
    | nonlive _ _ => rfl
    | excluded _ => rfl

theorem realizedQuotientTerminalFactor_comp
    {X : DeterministicSystem D G O} (Z : DeterministicRealizedQuotient X) :
    Hom.comp (realizedQuotientTerminalFactor Z) Z.projection = crystalProjection X := by
  apply Hom.ext
  intro c x
  exact Z.effective.descend_comp _ _ _ c x

theorem realizedQuotientTerminalFactor_unique
    {X : DeterministicSystem D G O} (Z : DeterministicRealizedQuotient X)
    (h : Hom Z.target (crystalSystem X))
    (hh : Hom.comp h Z.projection = crystalProjection X) :
    h = realizedQuotientTerminalFactor Z := by
  apply Hom.ext
  intro c z
  rcases Z.effective.surjective c z with ⟨x, rfl⟩
  have hx := congrArg (fun k : Hom X (crystalSystem X) => k.toState c x) hh
  exact hx.trans (realizedQuotientTerminalState_projection Z c x).symm

/-- Terminal/coarsest effective deterministic-quotient theorem. -/
theorem crystal_terminal_effective_quotient
    {X : DeterministicSystem D G O} (Z : DeterministicRealizedQuotient X) :
    ∃ h : Hom Z.target (crystalSystem X),
      Hom.comp h Z.projection = crystalProjection X ∧
      ∀ h' : Hom Z.target (crystalSystem X),
        Hom.comp h' Z.projection = crystalProjection X → h' = h := by
  refine ⟨realizedQuotientTerminalFactor Z, realizedQuotientTerminalFactor_comp Z, ?_⟩
  intro h hh
  exact realizedQuotientTerminalFactor_unique Z h hh

end DeterministicSystem

end EffectiveQuotient

/-! ## Part III — Right-Adjoint Future Closure & Structural Congruence Meets -/

section FutureClosureSection

universe uSemantic uState uIndex

namespace DeterministicSystem

variable
    {D : OutcomeDoctrine.{uSemantic}}
    {G : GeneratorRoster D}
    {O : ObservationDoctrine.{uSemantic, uSemantic} D}
    {X : DeterministicSystem D G O}

/-- A color-indexed equivalence relation on `X`. -/
structure EquivalenceFamily (X : DeterministicSystem D G O) where
  rel : RelationFamily X
  refl : ∀ c x, rel c x x
  symm : ∀ c x y, rel c x y → rel c y x
  trans : ∀ c x y z, rel c x y → rel c y z → rel c x z

namespace EquivalenceFamily

@[ext] theorem ext {R S : EquivalenceFamily X}
    (h : ∀ c x y, R.rel c x y ↔ S.rel c x y) : R = S := by
  cases R with
  | mk r _ _ _ =>
      cases S with
      | mk s _ _ _ =>
          have hrs : r = s := by funext c x y; exact propext (h c x y)
          cases hrs; rfl

instance : PartialOrder (EquivalenceFamily X) where
  le R S := ∀ c x y, R.rel c x y → S.rel c x y
  le_refl := fun _ _ _ _ h => h
  le_trans := fun _ _ _ hRS hST c x y hxy => hST c x y (hRS c x y hxy)
  le_antisymm := fun _ _ hRS hSR => ext fun c x y => ⟨hRS c x y, hSR c x y⟩

/-- Pointwise intersection of an arbitrary family of equivalence relations. -/
def meet {ι : Type uIndex} (K : ι → EquivalenceFamily X) : EquivalenceFamily X where
  rel := fun c x y => ∀ i, (K i).rel c x y
  refl := fun c x i => (K i).refl c x
  symm := fun c x y h i => (K i).symm c x y (h i)
  trans := fun c x y z hxy hyz i => (K i).trans c x y z (hxy i) (hyz i)

theorem meet_le {ι : Type uIndex} (K : ι → EquivalenceFamily X) (i : ι) :
    meet K ≤ K i := fun _ _ _ h => h i

theorem le_meet {ι : Type uIndex} {K : ι → EquivalenceFamily X} {R : EquivalenceFamily X}
    (h : ∀ i, R ≤ K i) : R ≤ meet K := fun c x y hxy i => h i c x y hxy

end EquivalenceFamily

/-- A structural congruence, independent of observation soundness. -/
structure StructuralCongruence (X : DeterministicSystem D G O) where
  rel : RelationFamily X
  isStructural : IsStructuralCongruence X rel

namespace StructuralCongruence

@[ext] theorem ext {C B : StructuralCongruence X}
    (h : ∀ c x y, C.rel c x y ↔ B.rel c x y) : C = B := by
  cases C with
  | mk c _ =>
      cases B with
      | mk b _ =>
          have hcb : c = b := by funext d x y; exact propext (h d x y)
          cases hcb; rfl

instance : PartialOrder (StructuralCongruence X) where
  le C B := ∀ c x y, C.rel c x y → B.rel c x y
  le_refl := fun _ _ _ _ h => h
  le_trans := fun _ _ _ hCB hBA c x y hxy => hBA c x y (hCB c x y hxy)
  le_antisymm := fun _ _ hCB hBC => ext fun c x y => ⟨hCB c x y, hBC c x y⟩

/-- Inclusion of structural congruences into equivalence families. -/
def inclusion (C : StructuralCongruence X) : EquivalenceFamily X where
  rel := C.rel
  refl := C.isStructural.refl
  symm := C.isStructural.symm
  trans := C.isStructural.trans

@[simp] theorem inclusion_rel (C : StructuralCongruence X) (c : D.Color) (x y : X.State c) :
    (inclusion C).rel c x y ↔ C.rel c x y := Iff.rfl

theorem inclusion_mono {C B : StructuralCongruence X} (h : C ≤ B) :
    inclusion C ≤ inclusion B := h

end StructuralCongruence

/-- Structural one-step preservation, without an observation bound. -/
def StructuralStep (X : DeterministicSystem D G O) (R : RelationFamily X) : RelationFamily X :=
  fun c x y => ∀ a : G.Generator c, OutcomeDoctrine.Outcome.Rel R (X.evaluate a x) (X.evaluate a y)

/-- Finite continuation tests relative to an arbitrary equivalence family `K`. -/
def RelativeDepth (X : DeterministicSystem D G O) (K : EquivalenceFamily X) :
    Nat → RelationFamily X
  | 0 => K.rel
  | Nat.succ n => fun c x y => K.rel c x y ∧ StructuralStep X (RelativeDepth X K n) c x y

private theorem outcomeRel_refl {R : RelationFamily X} (hR : ∀ c x, R c x x)
    {c : D.Color} {a : D.Generator c} (u : D.Outcome X.State a) :
    OutcomeDoctrine.Outcome.Rel R u u := by
  cases u with
  | live tag label next => exact .live tag label (hR _ next)
  | nonlive tag payload => exact .nonlive tag payload
  | excluded witness => exact .excluded witness witness

private theorem outcomeRel_symm {R : RelationFamily X} (hR : ∀ c x y, R c x y → R c y x)
    {c : D.Color} {a : D.Generator c} {u v : D.Outcome X.State a}
    (huv : OutcomeDoctrine.Outcome.Rel R u v) : OutcomeDoctrine.Outcome.Rel R v u := by
  cases huv with
  | live tag label related => exact .live tag label (hR _ _ _ related)
  | nonlive tag payload => exact .nonlive tag payload
  | excluded left right => exact .excluded right left

private theorem outcomeRel_trans {R : RelationFamily X}
    (hR : ∀ c x y z, R c x y → R c y z → R c x z)
    {c : D.Color} {a : D.Generator c} {u v w : D.Outcome X.State a}
    (huv : OutcomeDoctrine.Outcome.Rel R u v) (hvw : OutcomeDoctrine.Outcome.Rel R v w) :
    OutcomeDoctrine.Outcome.Rel R u w := by
  cases huv with
  | live tag label hxy =>
      cases hvw with
      | live _ _ hyz => exact .live tag label (hR _ _ _ _ hxy hyz)
  | nonlive tag payload =>
      cases hvw with
      | nonlive _ _ => exact .nonlive tag payload
  | excluded left _ =>
      cases hvw with
      | excluded _ right => exact .excluded left right

theorem relativeDepth_refl (K : EquivalenceFamily X) (n : Nat) (c : D.Color) (x : X.State c) :
    RelativeDepth X K n c x x := by
  induction n generalizing c x with
  | zero => exact K.refl c x
  | succ n ih =>
      exact ⟨K.refl c x, fun a =>
        outcomeRel_refl (R := RelativeDepth X K n) (fun d y => ih d y) (X.evaluate a x)⟩

theorem relativeDepth_symm (K : EquivalenceFamily X) (n : Nat) {c : D.Color} {x y : X.State c}
    (hxy : RelativeDepth X K n c x y) : RelativeDepth X K n c y x := by
  induction n generalizing c x y with
  | zero => exact K.symm c x y hxy
  | succ n ih =>
      exact ⟨K.symm c x y hxy.1, fun a =>
        outcomeRel_symm (fun d u v huv => ih (c := d) (x := u) (y := v) huv) (hxy.2 a)⟩

theorem relativeDepth_trans (K : EquivalenceFamily X) (n : Nat) {c : D.Color} {x y z : X.State c}
    (hxy : RelativeDepth X K n c x y) (hyz : RelativeDepth X K n c y z) :
    RelativeDepth X K n c x z := by
  induction n generalizing c x y z with
  | zero => exact K.trans c x y z hxy hyz
  | succ n ih =>
      exact ⟨K.trans c x y z hxy.1 hyz.1, fun a =>
        outcomeRel_trans (fun d u v w huv hvw => ih (c := d) (x := u) (y := v) (z := w) huv hvw)
          (hxy.2 a) (hyz.2 a)⟩

/-- Right-adjoint future closure: the greatest structural congruence contained in `K`. -/
def futureClosure (X : DeterministicSystem D G O) (K : EquivalenceFamily X) :
    StructuralCongruence X where
  rel := fun c x y => ∀ n, RelativeDepth X K n c x y
  isStructural := {
    refl := fun c x n => relativeDepth_refl K n c x
    symm := fun c x y hxy n => relativeDepth_symm K n (hxy n)
    trans := fun c x y z hxy hyz n => relativeDepth_trans K n (hxy n) (hyz n)
    stable := by
      intro c a x y hxy
      exact (outcomeRel_forall_iff (X := X) 0 (fun n => RelativeDepth X K n)
        (X.evaluate a x) (X.evaluate a y)).2 (fun n => (hxy (Nat.succ n)).2 a)
  }

theorem futureClosure_le (K : EquivalenceFamily X) :
    StructuralCongruence.inclusion (futureClosure X K) ≤ K :=
  fun _ _ _ hxy => hxy 0

private theorem structural_le_relativeDepth (C : StructuralCongruence X) (K : EquivalenceFamily X)
    (hCK : StructuralCongruence.inclusion C ≤ K) :
    ∀ n c x y, C.rel c x y → RelativeDepth X K n c x y := by
  intro n
  induction n with
  | zero => exact fun c x y hxy => hCK c x y hxy
  | succ n ih =>
      intro c x y hxy
      exact ⟨hCK c x y hxy, fun a =>
        OutcomeDoctrine.Outcome.Rel.mono (fun d u v huv => ih d u v huv) (C.isStructural.stable a hxy)⟩

/-- Exact order adjunction: `inclusion C ≤ K ↔ C ≤ futureClosure X K`. -/
theorem inclusion_le_iff_le_futureClosure
    (C : StructuralCongruence X) (K : EquivalenceFamily X) :
    StructuralCongruence.inclusion C ≤ K ↔ C ≤ futureClosure X K := by
  constructor
  · intro hCK c x y hxy n
    exact structural_le_relativeDepth C K hCK n c x y hxy
  · intro hCK
    exact le_trans (StructuralCongruence.inclusion_mono hCK) (futureClosure_le K)

theorem futureClosure_mono {K L : EquivalenceFamily X} (hKL : K ≤ L) :
    futureClosure X K ≤ futureClosure X L :=
  (inclusion_le_iff_le_futureClosure (futureClosure X K) L).1 (le_trans (futureClosure_le K) hKL)

/-- The present-observation kernel as an equivalence family. -/
def presentEquivalence (X : DeterministicSystem D G O) : EquivalenceFamily X where
  rel := PresentEquivalent X
  refl := fun _ _ _ => rfl
  symm := fun _ _ _ h i => (h i).symm
  trans := fun _ _ _ _ hxy hyz i => (hxy i).trans (hyz i)

/-- Complete future equivalence as a structural congruence. -/
def completeFutureCongruence (X : DeterministicSystem D G O) : StructuralCongruence X where
  rel := FutureEquivalent X
  isStructural := futureEquivalent_sound.toIsStructuralCongruence

/-- Complete future congruence is the right-adjoint future closure of present observation equality. -/
theorem completeFutureCongruence_eq_futureClosure_present :
    completeFutureCongruence X = futureClosure X (presentEquivalence X) := by
  apply le_antisymm
  · exact (inclusion_le_iff_le_futureClosure (completeFutureCongruence X)
      (presentEquivalence X)).1 (fun _ _ _ hxy => hxy 0)
  · intro c x y hxy
    exact soundCongruence_le_futureEquivalent
      { (futureClosure X (presentEquivalence X)).isStructural with
        observes := fun h => futureClosure_le (presentEquivalence X) _ _ _ h }
      c x y hxy

/-- Internal meet of an arbitrary family of structural congruences. -/
def structuralMeet {ι : Type uIndex} (C : ι → StructuralCongruence X) : StructuralCongruence X :=
  futureClosure X (EquivalenceFamily.meet (fun i => StructuralCongruence.inclusion (C i)))

theorem structuralMeet_le {ι : Type uIndex} (C : ι → StructuralCongruence X) (i : ι) :
    structuralMeet C ≤ C i := fun c x y hxy =>
  (futureClosure_le (EquivalenceFamily.meet (fun i => StructuralCongruence.inclusion (C i))))
    c x y hxy i

theorem le_structuralMeet {ι : Type uIndex} {C : ι → StructuralCongruence X}
    {B : StructuralCongruence X} (h : ∀ i, B ≤ C i) : B ≤ structuralMeet C :=
  (inclusion_le_iff_le_futureClosure B
    (EquivalenceFamily.meet (fun i => StructuralCongruence.inclusion (C i)))).1
    (EquivalenceFamily.le_meet (fun i => StructuralCongruence.inclusion_mono (h i)))

/-- Right-adjoint future closure preserves arbitrary meets. -/
theorem futureClosure_meet {ι : Type uIndex} (K : ι → EquivalenceFamily X) :
    futureClosure X (EquivalenceFamily.meet K) =
      structuralMeet (fun i => futureClosure X (K i)) := by
  apply le_antisymm
  · exact le_structuralMeet fun i => futureClosure_mono (EquivalenceFamily.meet_le K i)
  · apply (inclusion_le_iff_le_futureClosure
      (structuralMeet (fun i => futureClosure X (K i))) (EquivalenceFamily.meet K)).1
    exact EquivalenceFamily.le_meet fun i c x y hxy =>
      futureClosure_le (K i) c x y (structuralMeet_le (fun i => futureClosure X (K i)) i c x y hxy)

/-- For an explicitly nonempty family, raw pointwise intersection is a structural congruence. -/
def rawNonemptyStructuralMeet {ι : Type uIndex} (i0 : ι) (C : ι → StructuralCongruence X) :
    StructuralCongruence X where
  rel := fun c x y => ∀ i, (C i).rel c x y
  isStructural := {
    refl := fun c x i => (C i).isStructural.refl c x
    symm := fun c x y hxy i => (C i).isStructural.symm c x y (hxy i)
    trans := fun c x y z hxy hyz i => (C i).isStructural.trans c x y z (hxy i) (hyz i)
    stable := by
      intro c a x y hxy
      exact (outcomeRel_forall_iff (X := X) i0 (fun i => (C i).rel)
        (X.evaluate a x) (X.evaluate a y)).2 (fun i => (C i).isStructural.stable a (hxy i))
  }

theorem structuralMeet_eq_rawNonempty {ι : Type uIndex} (i0 : ι)
    (C : ι → StructuralCongruence X) :
    structuralMeet C = rawNonemptyStructuralMeet i0 C := by
  apply le_antisymm
  · intro c x y hxy i
    exact structuralMeet_le C i c x y hxy
  · exact le_structuralMeet fun i c x y hxy => hxy i

theorem structuralMeet_rel_iff {ι : Type uIndex} (i0 : ι)
    (C : ι → StructuralCongruence X) (c : D.Color) (x y : X.State c) :
    (structuralMeet C).rel c x y ↔ ∀ i, (C i).rel c x y := by
  rw [structuralMeet_eq_rawNonempty i0 C]; rfl

theorem futureClosure_rawMeet_iff {ι : Type uIndex} (i0 : ι)
    (K : ι → EquivalenceFamily X) (c : D.Color) (x y : X.State c) :
    (futureClosure X (EquivalenceFamily.meet K)).rel c x y ↔
      ∀ i, (futureClosure X (K i)).rel c x y := by
  rw [futureClosure_meet K]
  exact structuralMeet_rel_iff i0 _ c x y

end DeterministicSystem

end FutureClosureSection

/-! ## Part IV — Idempotent Category-Theoretic Reflector, Exact Product Quotients & Exponential Horizon Gap -/

section FiniteHorizonStabilization

open DeterministicSystem

section GeneralStabilization

universe uSemantic uState

variable
    {D : OutcomeDoctrine.{uSemantic}}
    {G : GeneratorRoster D}
    {O : ObservationDoctrine.{uSemantic, uSemantic} D}

/-- Monotonicity of the finite-depth relation tower: deeper horizons refine shallower ones. -/
theorem depthRelation_le_of_le
    (X : DeterministicSystem D G O)
    {m n : ℕ} (hmn : m ≤ n)
    {c : D.Color} {x y : X.State c}
    (h : DepthRelation X n c x y) :
    DepthRelation X m c x y := by
  obtain ⟨d, rfl⟩ := Nat.exists_eq_add_of_le hmn
  clear hmn
  induction d with
  | zero => simpa using h
  | succ d ih => exact ih (depthRelation_succ_implies (m + d) h)

/-- If one refinement step adds no new separations, every deeper horizon coincides with depth `n`. -/
theorem depthRelation_stabilizes_of_step
    (X : DeterministicSystem D G O)
    (n : ℕ)
    (hstep : ∀ c (x y : X.State c),
      DepthRelation X n c x y → DepthRelation X (n + 1) c x y) :
    ∀ m, n ≤ m → ∀ c (x y : X.State c),
      DepthRelation X m c x y ↔ DepthRelation X n c x y := by
  intro m hnm
  obtain ⟨d, rfl⟩ := Nat.exists_eq_add_of_le hnm
  clear hnm
  induction d with
  | zero => intro c x y; simp
  | succ d ih =>
      intro c x y
      constructor
      · intro h; exact depthRelation_le_of_le X (Nat.le_add_right n (d + 1)) h
      · intro hn
        have hstep_n : DepthRelation X (n + 1) c x y := hstep c x y hn
        exact futureStep_mono (fun d' u v huv => (ih d' u v).mpr huv) c x y hstep_n

/-- Stabilization fixed-point theorem: once depth `n` implies depth `n + 1`, depth `n` captures
complete future equivalence. -/
theorem futureEquivalent_iff_depthRelation_of_step
    (X : DeterministicSystem D G O)
    (n : ℕ)
    (hstep : ∀ c (x y : X.State c),
      DepthRelation X n c x y → DepthRelation X (n + 1) c x y)
    (c : D.Color) (x y : X.State c) :
    FutureEquivalent X c x y ↔ DepthRelation X n c x y := by
  constructor
  · intro hfe; exact hfe n
  · intro hn m
    by_cases hnm : n ≤ m
    · exact (depthRelation_stabilizes_of_step X n hstep m hnm c x y).mpr hn
    · exact depthRelation_le_of_le X (Nat.le_of_lt (Nat.lt_of_not_ge hnm)) hn

theorem strict_refinement_before_stabilization
    (X : DeterministicSystem D G O)
    (n : ℕ)
    (hnot : ¬ ∀ c (x y : X.State c),
      DepthRelation X n c x y → DepthRelation X (n + 1) c x y) :
    ∀ j ≤ n, ∃ (c : D.Color) (x y : X.State c),
      DepthRelation X j c x y ∧ ¬ DepthRelation X (j + 1) c x y := by
  intro j hjn
  by_contra hall
  push Not at hall
  apply hnot
  intro c x y hn
  have hj : DepthRelation X j c x y := depthRelation_le_of_le X hjn hn
  exact (depthRelation_stabilizes_of_step X j hall (n + 1) (Nat.le_succ_of_le hjn) c x y).mpr hj

end GeneralStabilization

section DelayWitnessAndMooreBound

/-- Single-color, single-generator pure-live outcome doctrine (deterministic Moore machines). -/
def delayDoctrine : OutcomeDoctrine.{0} where
  Color := Unit
  Generator := fun _ => Unit
  LiveTag := fun _ => Unit
  target := fun _ _ => ()
  LiveLabel := fun _ _ => Unit
  NonliveTag := fun _ => PEmpty
  NonlivePayload := fun _ t => PEmpty.elim t
  hasExclusion := fun _ => false

def delayRoster : GeneratorRoster delayDoctrine where
  Admitted := fun _ => True

def delayObservation : ObservationDoctrine.{0, 0} delayDoctrine where
  Name := fun _ => Unit
  Value := fun _ => Bool

/-- Saturating countdown step `s ↦ s - 1` on `Fin m`. -/
def countdownStep {m : ℕ} (s : Fin m) : Fin m :=
  ⟨s.val - 1, Nat.lt_of_le_of_lt (Nat.sub_le _ _) s.isLt⟩

/-- Explicit `(k + 3)`-state countdown system whose behavioral stabilization depth is `k + 1`. -/
def delaySystem (k : ℕ) :
    DeterministicSystem.{0, 0, 0} delayDoctrine delayRoster delayObservation where
  State := fun _ => Fin (k + 3)
  observe := fun _ s => decide (s.val = 0)
  evaluate := fun _ s => OutcomeDoctrine.Outcome.live () () (countdownStep s)

instance : Unique delayDoctrine.Color := inferInstanceAs (Unique Unit)

instance (k : ℕ) (c : delayDoctrine.Color) : Fintype ((delaySystem k).State c) :=
  inferInstanceAs (Fintype (Fin (k + 3)))

theorem delaySystem_depthRelation_iff (k n : ℕ) (x y : Fin (k + 3)) :
    DepthRelation (delaySystem k) n () x y ↔
      ∀ m ≤ n, decide (x.val ≤ m) = decide (y.val ≤ m) := by
  induction n generalizing x y with
  | zero =>
      constructor
      · intro h m hm
        have hm0 : m = 0 := Nat.eq_zero_of_le_zero hm
        subst hm0
        have h0 : decide (x.val = 0) = decide (y.val = 0) := h ()
        simpa [Nat.le_zero] using h0
      · intro h _
        have h0 : decide (x.val ≤ 0) = decide (y.val ≤ 0) := h 0 le_rfl
        change decide (x.val = 0) = decide (y.val = 0)
        simpa [Nat.le_zero] using h0
  | succ n ih =>
      constructor
      · intro h m hm
        cases m with
        | zero =>
            have h0 : decide (x.val = 0) = decide (y.val = 0) := h.1 ()
            simpa [Nat.le_zero] using h0
        | succ m =>
            have hstep := h.2 ⟨(), trivial⟩
            cases hstep with
            | live _ _ hrel =>
                have hsub := (ih (countdownStep x) (countdownStep y)).mp hrel m
                  (Nat.le_of_succ_le_succ hm)
                simpa [countdownStep, Nat.sub_le_iff_le_add] using hsub
      · intro h
        refine ⟨?_, ?_⟩
        · intro _
          have h0 : decide (x.val ≤ 0) = decide (y.val ≤ 0) := h 0 (Nat.zero_le _)
          change decide (x.val = 0) = decide (y.val = 0)
          simpa [Nat.le_zero] using h0
        · intro a
          rcases a with ⟨u, _⟩
          cases u
          have hrel : DepthRelation (delaySystem k) n () (countdownStep x) (countdownStep y) := by
            apply (ih (countdownStep x) (countdownStep y)).mpr
            intro m hm
            simpa [countdownStep, Nat.sub_le_iff_le_add] using h (m + 1) (Nat.succ_le_succ hm)
          exact OutcomeDoctrine.Outcome.Rel.live (D := delayDoctrine) (a := ()) () () hrel

theorem delaySystem_depth_k (k : ℕ) :
    DepthRelation (delaySystem k) k () ⟨k + 1, by omega⟩ ⟨k + 2, by omega⟩ := by
  rw [delaySystem_depthRelation_iff]
  intro m hm
  have h1 : ¬ (k + 1 ≤ m) := by omega
  have h2 : ¬ (k + 2 ≤ m) := by omega
  simp [h1, h2]

theorem delaySystem_not_depth_succ (k : ℕ) :
    ¬ DepthRelation (delaySystem k) (k + 1) () ⟨k + 1, by omega⟩ ⟨k + 2, by omega⟩ := by
  rw [delaySystem_depthRelation_iff]
  intro h
  have hbad := h (k + 1) le_rfl
  have h2 : ¬ (k + 2 ≤ k + 1) := by omega
  simp [h2] at hbad

theorem delaySystem_not_futureEquivalent (k : ℕ) :
    ¬ FutureEquivalent (delaySystem k) () ⟨k + 1, by omega⟩ ⟨k + 2, by omega⟩ :=
  fun hfe => delaySystem_not_depth_succ k (hfe (k + 1))

theorem delaySystem_futureEquivalent_iff_eq (k : ℕ) (x y : Fin (k + 3)) :
    FutureEquivalent (delaySystem k) () x y ↔ x = y := by
  constructor
  · intro hfe
    apply Fin.ext
    have hx := (delaySystem_depthRelation_iff k x.val x y).mp (hfe x.val) x.val le_rfl
    have hy := (delaySystem_depthRelation_iff k y.val x y).mp (hfe y.val) y.val le_rfl
    have hxy : y.val ≤ x.val := of_decide_eq_true (by simpa using hx.symm)
    have hyx : x.val ≤ y.val := of_decide_eq_true (by simpa using hy)
    omega
  · rintro rfl
    exact futureEquivalent_refl (X := delaySystem k) () x

def delaySystem_crystalEquiv (k : ℕ) : CrystalState (delaySystem k) () ≃ Fin (k + 3) where
  toFun := Quotient.lift id (fun x y hfe => (delaySystem_futureEquivalent_iff_eq k x y).mp hfe)
  invFun := crystalQuotient (delaySystem k) ()
  left_inv q := Quotient.inductionOn q (fun _ => rfl)
  right_inv _ := rfl

open scoped Classical in
noncomputable def eqClass {α : Type*} [Fintype α] (R : α → α → Prop) (x : α) : Finset α :=
  Finset.univ.filter (fun y => R x y)

open scoped Classical in
noncomputable def eqClasses {α : Type*} [Fintype α] (R : α → α → Prop) : Finset (Finset α) :=
  Finset.univ.image (eqClass R)

noncomputable def numClasses {α : Type*} [Fintype α] (R : α → α → Prop) : ℕ :=
  (eqClasses R).card

private theorem mem_eqClass_iff {α : Type*} [Fintype α] (R : α → α → Prop) (x y : α) :
    y ∈ eqClass R x ↔ R x y := by
  classical
  simp [eqClass]

private theorem eqClass_eq_of_rel {α : Type*} [Fintype α] {R : α → α → Prop} (hR : Equivalence R)
    {x y : α} (hxy : R x y) : eqClass R x = eqClass R y := by
  ext z; simp only [mem_eqClass_iff]
  exact ⟨fun hxz => hR.trans (hR.symm hxy) hxz, fun hyz => hR.trans hxy hyz⟩

private theorem eqClass_ne_of_not_rel {α : Type*} [Fintype α] {R : α → α → Prop}
    (hR : Equivalence R) {x y : α} (hxy : ¬ R x y) : eqClass R x ≠ eqClass R y := by
  intro heq
  have hy : y ∈ eqClass R y := (mem_eqClass_iff R y y).mpr (hR.refl y)
  rw [← heq, mem_eqClass_iff] at hy
  exact hxy hy

private theorem numClasses_le_card {α : Type*} [Fintype α] (R : α → α → Prop) :
    numClasses R ≤ Fintype.card α := by
  classical
  unfold numClasses eqClasses
  exact Finset.card_image_le.trans (le_of_eq Finset.card_univ)

private theorem one_le_numClasses {α : Type*} [Fintype α] (R : α → α → Prop) (x : α) :
    1 ≤ numClasses R := by
  classical
  unfold numClasses eqClasses
  exact Finset.card_pos.mpr ⟨eqClass R x, Finset.mem_image_of_mem _ (Finset.mem_univ x)⟩

private theorem two_le_numClasses_of_not_rel {α : Type*} [Fintype α] {R : α → α → Prop}
    (hR : Equivalence R) {x y : α} (hxy : ¬ R x y) : 2 ≤ numClasses R := by
  classical
  unfold numClasses eqClasses
  have hne : eqClass R x ≠ eqClass R y := eqClass_ne_of_not_rel hR hxy
  have hsub : ({eqClass R x, eqClass R y} : Finset (Finset α)) ⊆ Finset.univ.image (eqClass R) := by
    intro C hC
    simp only [Finset.mem_insert, Finset.mem_singleton] at hC
    rcases hC with rfl | rfl <;> exact Finset.mem_image_of_mem _ (Finset.mem_univ _)
  exact (Finset.card_pair hne) ▸ Finset.card_le_card hsub

private theorem numClasses_lt_of_strict_refinement {α : Type*} [Fintype α]
    {R S : α → α → Prop} (hR : Equivalence R) (hS : Equivalence S)
    (hle : ∀ u v, S u v → R u v) {x y : α} (hRxy : R x y) (hSxy : ¬ S x y) :
    numClasses R < numClasses S := by
  classical
  let coarsen : Finset α → Finset α := fun C => Finset.univ.filter (fun z => ∃ w ∈ C, R w z)
  have hcoarsen : ∀ u : α, coarsen (eqClass S u) = eqClass R u := by
    intro u; ext z
    simp only [coarsen, Finset.mem_filter, Finset.mem_univ, true_and, mem_eqClass_iff]
    exact ⟨fun ⟨w, huw, hwz⟩ => hR.trans (hle u w huw) hwz, fun huz => ⟨u, hS.refl u, huz⟩⟩
  have hmem_y : eqClass S y ∈ eqClasses S := Finset.mem_image_of_mem _ (Finset.mem_univ y)
  have hne_xy : eqClass S x ≠ eqClass S y := eqClass_ne_of_not_rel hS hSxy
  have himg_eq : ((eqClasses S).erase (eqClass S y)).image coarsen = eqClasses R := by
    ext C
    simp only [Finset.mem_image, eqClasses, Finset.mem_erase, Finset.mem_univ, true_and]
    constructor
    · rintro ⟨_, ⟨_, ⟨u, rfl⟩⟩, rfl⟩; exact ⟨u, (hcoarsen u).symm⟩
    · rintro ⟨u, rfl⟩
      by_cases hu : eqClass S u = eqClass S y
      · refine ⟨eqClass S x, ⟨hne_xy, ⟨x, rfl⟩⟩, ?_⟩
        have huy : S u y := by
          have hy : y ∈ eqClass S y := (mem_eqClass_iff S y y).mpr (hS.refl y)
          rw [← hu, mem_eqClass_iff] at hy; exact hy
        rw [hcoarsen x]
        exact eqClass_eq_of_rel hR (hR.trans hRxy (hR.symm (hle u y huy)))
      · refine ⟨eqClass S u, ⟨hu, ⟨u, rfl⟩⟩, hcoarsen u⟩
  have hle_erase : numClasses R ≤ ((eqClasses S).erase (eqClass S y)).card := by
    rw [numClasses, ← himg_eq]; exact Finset.card_image_le
  exact Nat.lt_of_le_of_lt hle_erase (Finset.card_erase_lt_of_mem hmem_y)

universe uSemantic uState

variable
    {D : OutcomeDoctrine.{uSemantic}}
    {G : GeneratorRoster D}
    {O : ObservationDoctrine.{uSemantic, uSemantic} D}

/-- Combined depth-`n` equivalence relation on the total color-indexed state carrier. -/
def TotalDepthRel (X : DeterministicSystem D G O) (n : ℕ)
    (p q : Σ c : D.Color, X.State c) : Prop :=
  ∃ h : p.1 = q.1, DepthRelation X n q.1 (h ▸ p.2) q.2

theorem totalDepthRel_mk_iff (X : DeterministicSystem D G O) (n : ℕ)
    (c : D.Color) (x y : X.State c) :
    TotalDepthRel X n ⟨c, x⟩ ⟨c, y⟩ ↔ DepthRelation X n c x y :=
  ⟨fun ⟨_, hrel⟩ => by simpa using hrel, fun hrel => ⟨rfl, hrel⟩⟩

theorem totalDepthRel_equivalence (X : DeterministicSystem D G O) (n : ℕ) :
    Equivalence (TotalDepthRel X n) where
  refl p := ⟨rfl, depthRelation_refl n p.1 p.2⟩
  symm := by
    rintro ⟨c₁, x₁⟩ ⟨c₂, x₂⟩ ⟨h, hrel⟩
    cases h
    exact ⟨rfl, depthRelation_symm n hrel⟩
  trans := by
    rintro ⟨c₁, x₁⟩ ⟨c₂, x₂⟩ ⟨c₃, x₃⟩ ⟨h12, hr12⟩ ⟨h23, hr23⟩
    cases h12
    cases h23
    exact ⟨rfl, depthRelation_trans n hr12 hr23⟩

theorem totalDepthRel_succ_implies (X : DeterministicSystem D G O) (n : ℕ)
    (p q : Σ c : D.Color, X.State c) (h : TotalDepthRel X (n + 1) p q) :
    TotalDepthRel X n p q := by
  rcases h with ⟨hEq, hrel⟩; exact ⟨hEq, depthRelation_succ_implies n hrel⟩

theorem numClasses_totalDepthRel_ge_of_not_stabilized
    (X : DeterministicSystem D G O) [Fintype (Σ c : D.Color, X.State c)] (n : ℕ)
    (hnot : ¬ ∀ c (x y : X.State c), DepthRelation X n c x y → DepthRelation X (n + 1) c x y) :
    ∀ j ≤ n + 1, numClasses (TotalDepthRel X 0) + j ≤ numClasses (TotalDepthRel X j) := by
  intro j
  induction j with
  | zero => intro _; simp
  | succ j ih =>
      intro hj
      have hjn : j ≤ n := Nat.le_of_succ_le_succ hj
      have hih := ih (Nat.le_succ_of_le hjn)
      rcases strict_refinement_before_stabilization X n hnot j hjn with ⟨c, x, y, hDj, hNotDsucc⟩
      have hlt : numClasses (TotalDepthRel X j) < numClasses (TotalDepthRel X (j + 1)) :=
        numClasses_lt_of_strict_refinement
          (totalDepthRel_equivalence X j) (totalDepthRel_equivalence X (j + 1))
          (totalDepthRel_succ_implies X j)
          ((totalDepthRel_mk_iff X j c x y).mpr hDj)
          (fun h => hNotDsucc ((totalDepthRel_mk_iff X (j + 1) c x y).mp h))
      omega

theorem finite_carrier_step_stabilizes_exact
    (X : DeterministicSystem D G O) [Fintype (Σ c : D.Color, X.State c)] :
    let N := Fintype.card (Σ c : D.Color, X.State c)
    let c₀ := numClasses (TotalDepthRel X 0)
    ∀ c (x y : X.State c), DepthRelation X (N - c₀) c x y → DepthRelation X (N - c₀ + 1) c x y := by
  intro N c₀
  by_contra hnot
  have hge := numClasses_totalDepthRel_ge_of_not_stabilized X (N - c₀) hnot (N - c₀ + 1) le_rfl
  have hle : numClasses (TotalDepthRel X (N - c₀ + 1)) ≤ N := numClasses_le_card _
  have hc0_le : c₀ ≤ N := numClasses_le_card _
  omega

/-- Exact finite-carrier stabilization theorem (`N - c₀`). -/
theorem finite_carrier_stabilization_exact
    (X : DeterministicSystem D G O) [Fintype (Σ c : D.Color, X.State c)]
    (c : D.Color) (x y : X.State c) :
    FutureEquivalent X c x y ↔
      DepthRelation X
        (Fintype.card (Σ c : D.Color, X.State c) - numClasses (TotalDepthRel X 0)) c x y :=
  futureEquivalent_iff_depthRelation_of_step X _ (finite_carrier_step_stabilizes_exact X) c x y

/-- General Moore/Hopcroft finite-carrier upper bound (`N - 1`). -/
theorem finite_carrier_moore_bound
    (X : DeterministicSystem D G O) [Fintype (Σ c : D.Color, X.State c)]
    (c : D.Color) (x y : X.State c) :
    FutureEquivalent X c x y ↔
      DepthRelation X (Fintype.card (Σ c : D.Color, X.State c) - 1) c x y := by
  have hc0 : 1 ≤ numClasses (TotalDepthRel X 0) := one_le_numClasses _ ⟨c, x⟩
  have hle := Nat.sub_le_sub_left hc0 (Fintype.card (Σ c : D.Color, X.State c))
  exact ⟨fun hfe => hfe _, fun hN1 =>
    (finite_carrier_stabilization_exact X c x y).mpr (depthRelation_le_of_le X hle hN1)⟩

/-- Moore split-observation upper bound (`N - 2`). -/
theorem finite_carrier_moore_bound_of_obs_split
    (X : DeterministicSystem D G O) [Fintype (Σ c : D.Color, X.State c)]
    (hsplit : ∃ (c₀ : D.Color) (u v : X.State c₀), ¬ PresentEquivalent X c₀ u v)
    (c : D.Color) (x y : X.State c) :
    FutureEquivalent X c x y ↔
      DepthRelation X (Fintype.card (Σ c : D.Color, X.State c) - 2) c x y := by
  rcases hsplit with ⟨c₀, u, v, hne⟩
  have hc0 : 2 ≤ numClasses (TotalDepthRel X 0) :=
    two_le_numClasses_of_not_rel (totalDepthRel_equivalence X 0)
      (fun h => hne ((totalDepthRel_mk_iff X 0 c₀ u v).mp h))
  have hle := Nat.sub_le_sub_left hc0 (Fintype.card (Σ c : D.Color, X.State c))
  exact ⟨fun hfe => hfe _, fun hN2 =>
    (finite_carrier_stabilization_exact X c x y).mpr (depthRelation_le_of_le X hle hN2)⟩

theorem single_color_moore_bound_of_obs_split
    [Unique D.Color] (X : DeterministicSystem D G O) [Fintype (X.State default)]
    (hsplit : ∃ u v : X.State default, ¬ PresentEquivalent X default u v)
    (x y : X.State default) :
    FutureEquivalent X default x y ↔
      DepthRelation X (Fintype.card (X.State default) - 2) default x y := by
  letI : Fintype D.Color := Fintype.ofSubsingleton default
  letI : ∀ c : D.Color, Fintype (X.State c) := fun c =>
    (Unique.eq_default c).symm ▸ (inferInstance : Fintype (X.State default))
  have hcard : Fintype.card (Σ c : D.Color, X.State c) = Fintype.card (X.State default) := by
    rw [Fintype.card_sigma, Fintype.sum_unique]
  rcases hsplit with ⟨u, v, hne⟩
  simpa [hcard] using finite_carrier_moore_bound_of_obs_split X ⟨default, u, v, hne⟩ default x y

/-- Tightness of the `N - 2` Moore bound via `delaySystem k`. -/
theorem moore_bound_tight (k : ℕ) :
    Fintype.card ((delaySystem k).State ()) = k + 3 ∧
      (∀ x y : (delaySystem k).State (),
        FutureEquivalent (delaySystem k) () x y ↔
          DepthRelation (delaySystem k) (Fintype.card ((delaySystem k).State ()) - 2) () x y) ∧
      (∃ x y : (delaySystem k).State (),
        DepthRelation (delaySystem k) (Fintype.card ((delaySystem k).State ()) - 3) () x y ∧
          ¬ FutureEquivalent (delaySystem k) () x y) := by
  have hcard : Fintype.card ((delaySystem k).State ()) = k + 3 := Fintype.card_fin (k + 3)
  refine ⟨hcard, ?_, ?_⟩
  · intro x y
    apply single_color_moore_bound_of_obs_split (delaySystem k)
    refine ⟨⟨0, by omega⟩, ⟨1, by omega⟩, ?_⟩
    intro h
    have h0 := h ()
    simp [delaySystem] at h0
  · refine ⟨⟨k + 1, by omega⟩, ⟨k + 2, by omega⟩, ?_, delaySystem_not_futureEquivalent k⟩
    rw [hcard]
    exact delaySystem_depth_k k

end DelayWitnessAndMooreBound

section IdempotentReflector

universe uSemantic uState uState'

variable
    {D : OutcomeDoctrine.{uSemantic}}
    {G : GeneratorRoster D}
    {O : ObservationDoctrine.{uSemantic, uSemantic} D}

/-- An isomorphism between two deterministic systems over the same doctrine. -/
structure HomIso
    (X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O)
    (Y : DeterministicSystem.{uSemantic, uState', uSemantic} D G O) where
  toHom : Hom X Y
  invHom : Hom Y X
  left_inv : Hom.comp invHom toHom = Hom.id X
  right_inv : Hom.comp toHom invHom = Hom.id Y

def HomIso.toEquiv
    {X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O}
    {Y : DeterministicSystem.{uSemantic, uState', uSemantic} D G O}
    (e : HomIso X Y) (c : D.Color) :
    X.State c ≃ Y.State c where
  toFun := e.toHom.toState c
  invFun := e.invHom.toState c
  left_inv x := by simpa using congrArg (fun k : Hom X X => k.toState c x) e.left_inv
  right_inv y := by simpa using congrArg (fun k : Hom Y Y => k.toState c y) e.right_inv

theorem crystallizeHom_unique
    {X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O}
    {Y : DeterministicSystem.{uSemantic, uState', uSemantic} D G O}
    (f : Hom X Y)
    (g : Hom (crystalSystem X) (crystalSystem Y))
    (hg : Hom.comp g (crystalProjection X) = Hom.comp (crystalProjection Y) f) :
    g = crystallizeHom f := by
  apply Hom.ext
  intro c q
  refine Quotient.inductionOn q fun x => congrArg (fun k : Hom X (crystalSystem Y) => k.toState c x) hg

/-- Every morphism out of a future-separated system is injective on every color. -/
theorem futureSeparated_hom_injective
    {X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O}
    {Y : DeterministicSystem.{uSemantic, uState', uSemantic} D G O}
    (hX : FutureSeparated X) (f : Hom X Y) (c : D.Color) :
    Function.Injective (f.toState c) := by
  intro x y hxy
  apply hX c x y
  apply (futureEquivalent_iff_completeSignature_eq c x y).mpr
  rw [← completeSignature_naturality f c x, ← completeSignature_naturality f c y, hxy]

/-- On any future-separated system, the canonical behavioral quotient map is bijective. -/
theorem crystalQuotient_bijective_of_futureSeparated
    {X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O}
    (hX : FutureSeparated X) (c : D.Color) :
    Function.Bijective (crystalQuotient X c) :=
  ⟨futureSeparated_hom_injective hX (crystalProjection X) c, crystalQuotient_surjective X c⟩

/-- Constructive system isomorphism `X ≅ crystalSystem X` whenever `FutureSeparated X`. -/
def crystalIsoOfFutureSeparated
    {X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O}
    (hX : FutureSeparated X) :
    HomIso X (crystalSystem X) where
  toHom := crystalProjection X
  invHom := reflectionFactor (Hom.id X) hX
  left_inv := reflectionFactor_comp_projection (Hom.id X) hX
  right_inv := by
    apply Hom.ext
    intro c q
    exact Quotient.inductionOn q fun _ => rfl

def crystalEquivOfFutureSeparated
    {X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O}
    (hX : FutureSeparated X) (c : D.Color) :
    X.State c ≃ CrystalState X c :=
  (crystalIsoOfFutureSeparated hX).toEquiv c

/-- Strict idempotence of behavioral minimization as a system isomorphism. -/
def crystalIdempotentIso
    (X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O) :
    HomIso (crystalSystem X) (crystalSystem (crystalSystem X)) :=
  crystalIsoOfFutureSeparated (crystalSystem_futureSeparated X)

/-- Strict idempotence of behavioral minimization as a state bijection. -/
def crystalIdempotentEquiv
    (X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O) (c : D.Color) :
    CrystalState (crystalSystem X) c ≃ CrystalState X c :=
  ((crystalIdempotentIso X).toEquiv c).symm

theorem crystalIdempotent_naturality
    {X : DeterministicSystem.{uSemantic, uState, uSemantic} D G O}
    {Y : DeterministicSystem.{uSemantic, uState', uSemantic} D G O}
    (f : Hom X Y) :
    Hom.comp (crystalIdempotentIso Y).invHom (crystallizeHom (crystallizeHom f)) =
      Hom.comp (crystallizeHom f) (crystalIdempotentIso X).invHom := by
  apply Hom.ext
  intro c qq
  exact Quotient.inductionOn qq fun q => Quotient.inductionOn q fun _ => rfl

/-- Object wrapper packaging `DeterministicSystem D G O` into a `CategoryTheory.Category`. -/
structure DetSysObj
    (D : OutcomeDoctrine.{uSemantic})
    (G : GeneratorRoster D)
    (O : ObservationDoctrine.{uSemantic, uSemantic} D) where
  sys : DeterministicSystem.{uSemantic, uState, uSemantic} D G O

instance detSysCategory :
    CategoryTheory.Category (DetSysObj.{uSemantic, uState} D G O) where
  Hom X Y := Hom X.sys Y.sys
  id X := Hom.id X.sys
  comp f g := Hom.comp g f
  id_comp f := Hom.comp_id f
  comp_id f := Hom.id_comp f
  assoc f g h := (Hom.comp_assoc h g f).symm

/-- Behavioral minimization as a `CategoryTheory.Functor`. -/
def crystalFunctor
    (D : OutcomeDoctrine.{uSemantic})
    (G : GeneratorRoster D)
    (O : ObservationDoctrine.{uSemantic, uSemantic} D) :
    CategoryTheory.Functor
      (DetSysObj.{uSemantic, uState} D G O)
      (DetSysObj.{uSemantic, uState} D G O) where
  obj X := ⟨crystalSystem X.sys⟩
  map f := crystallizeHom f
  map_id X := crystallizeHom_id X.sys
  map_comp f g := crystallizeHom_comp g f

/-- Unit natural transformation `η : Id ⟶ crystalFunctor`. -/
def crystalUnit
    (D : OutcomeDoctrine.{uSemantic})
    (G : GeneratorRoster D)
    (O : ObservationDoctrine.{uSemantic, uSemantic} D) :
    CategoryTheory.NatTrans
      (CategoryTheory.Functor.id (DetSysObj.{uSemantic, uState} D G O))
      (crystalFunctor.{uSemantic, uState} D G O) where
  app X := crystalProjection X.sys
  naturality _ _ f := (crystallizeHom_projection_naturality f).symm

/-- Idempotent reflector natural isomorphism `crystalFunctor ⋙ crystalFunctor ≅ crystalFunctor`. -/
def crystalIdempotentNatIso
    (D : OutcomeDoctrine.{uSemantic})
    (G : GeneratorRoster D)
    (O : ObservationDoctrine.{uSemantic, uSemantic} D) :
    CategoryTheory.Iso
      (CategoryTheory.Functor.comp
        (crystalFunctor.{uSemantic, uState} D G O)
        (crystalFunctor.{uSemantic, uState} D G O))
      (crystalFunctor.{uSemantic, uState} D G O) where
  hom :=
    { app := fun X => (crystalIdempotentIso X.sys).invHom
      naturality := fun _ _ f => crystalIdempotent_naturality f }
  inv :=
    { app := fun X => (crystalIdempotentIso X.sys).toHom
      naturality := fun _ _ f => (crystallizeHom_projection_naturality (crystallizeHom f)).symm }
  hom_inv_id := by ext X; exact (crystalIdempotentIso X.sys).right_inv
  inv_hom_id := by ext X; exact (crystalIdempotentIso X.sys).left_inv

end IdempotentReflector

section ProductCrystallization

universe uSemantic uState₁ uState₂

/-- Product outcome doctrine with color pairs and componentwise generators. -/
def prodDoctrine
    (D₁ : OutcomeDoctrine.{uSemantic}) (D₂ : OutcomeDoctrine.{uSemantic}) :
    OutcomeDoctrine.{uSemantic} where
  Color := D₁.Color × D₂.Color
  Generator := fun c => D₁.Generator c.1 ⊕ D₂.Generator c.2
  LiveTag := fun {_} a => match a with | .inl a₁ => D₁.LiveTag a₁ | .inr a₂ => D₂.LiveTag a₂
  target := fun {c} a tag => match a, tag with
    | .inl a₁, t₁ => (D₁.target a₁ t₁, c.2)
    | .inr a₂, t₂ => (c.1, D₂.target a₂ t₂)
  LiveLabel := fun {_} a tag => match a, tag with
    | .inl a₁, t₁ => D₁.LiveLabel a₁ t₁
    | .inr a₂, t₂ => D₂.LiveLabel a₂ t₂
  NonliveTag := fun {_} a => match a with | .inl a₁ => D₁.NonliveTag a₁ | .inr a₂ => D₂.NonliveTag a₂
  NonlivePayload := fun {_} a tag => match a, tag with
    | .inl a₁, t₁ => D₁.NonlivePayload a₁ t₁
    | .inr a₂, t₂ => D₂.NonlivePayload a₂ t₂
  hasExclusion := fun {_} a => match a with | .inl a₁ => D₁.hasExclusion a₁ | .inr a₂ => D₂.hasExclusion a₂

def prodRoster {D₁ D₂ : OutcomeDoctrine.{uSemantic}}
    (G₁ : GeneratorRoster D₁) (G₂ : GeneratorRoster D₂) :
    GeneratorRoster (prodDoctrine D₁ D₂) where
  Admitted := fun {_} a => match a with | .inl a₁ => G₁.Admitted a₁ | .inr a₂ => G₂.Admitted a₂

def prodObservation {D₁ D₂ : OutcomeDoctrine.{uSemantic}}
    (O₁ : ObservationDoctrine.{uSemantic, uSemantic} D₁)
    (O₂ : ObservationDoctrine.{uSemantic, uSemantic} D₂) :
    ObservationDoctrine.{uSemantic, uSemantic} (prodDoctrine D₁ D₂) where
  Name := fun c => O₁.Name c.1 ⊕ O₂.Name c.2
  Value := fun {_} i => match i with | .inl i₁ => O₁.Value i₁ | .inr i₂ => O₂.Value i₂

def liftOutcomeLeft {D₁ D₂ : OutcomeDoctrine.{uSemantic}}
    {XState : D₁.Color → Type uState₁} {YState : D₂.Color → Type uState₂}
    {c₁ : D₁.Color} {c₂ : D₂.Color} {a₁ : D₁.Generator c₁} (y : YState c₂) :
    D₁.Outcome XState a₁ →
      (prodDoctrine D₁ D₂).Outcome (c := (c₁, c₂)) (fun c => XState c.1 × YState c.2) (.inl a₁)
  | .live tag label next => .live tag label (next, y)
  | .nonlive tag payload => .nonlive tag payload
  | .excluded w => .excluded w

def liftOutcomeRight {D₁ D₂ : OutcomeDoctrine.{uSemantic}}
    {XState : D₁.Color → Type uState₁} {YState : D₂.Color → Type uState₂}
    {c₁ : D₁.Color} {c₂ : D₂.Color} {a₂ : D₂.Generator c₂} (x : XState c₁) :
    D₂.Outcome YState a₂ →
      (prodDoctrine D₁ D₂).Outcome (c := (c₁, c₂)) (fun c => XState c.1 × YState c.2) (.inr a₂)
  | .live tag label next => .live tag label (x, next)
  | .nonlive tag payload => .nonlive tag payload
  | .excluded w => .excluded w

theorem outcomeRel_liftOutcomeLeft_iff {D₁ D₂ : OutcomeDoctrine.{uSemantic}}
    {XState : D₁.Color → Type uState₁} {YState : D₂.Color → Type uState₂}
    {c₁ : D₁.Color} {c₂ : D₂.Color} {a₁ : D₁.Generator c₁}
    (R : (c : (prodDoctrine D₁ D₂).Color) →
      (XState c.1 × YState c.2) → (XState c.1 × YState c.2) → Prop)
    (y y' : YState c₂) (u v : D₁.Outcome XState a₁) :
    OutcomeDoctrine.Outcome.Rel R (liftOutcomeLeft y u) (liftOutcomeLeft y' v) ↔
      OutcomeDoctrine.Outcome.Rel (fun d₁ x x' => R (d₁, c₂) (x, y) (x', y')) u v := by
  constructor
  · intro h
    cases u with
    | live tag label _ => cases v <;> cases h; exact .live tag label ‹_›
    | nonlive tag payload => cases v <;> cases h; exact .nonlive tag payload
    | excluded w => cases v <;> cases h; exact .excluded w _
  · intro h
    cases h with
    | live tag label rel =>
        exact OutcomeDoctrine.Outcome.Rel.live (D := prodDoctrine D₁ D₂)
          (c := (c₁, c₂)) (a := Sum.inl a₁) tag label rel
    | nonlive tag payload =>
        exact OutcomeDoctrine.Outcome.Rel.nonlive (D := prodDoctrine D₁ D₂)
          (c := (c₁, c₂)) (a := Sum.inl a₁) tag payload
    | excluded l r =>
        exact OutcomeDoctrine.Outcome.Rel.excluded (D := prodDoctrine D₁ D₂)
          (c := (c₁, c₂)) (a := Sum.inl a₁) l r

theorem outcomeRel_liftOutcomeRight_iff {D₁ D₂ : OutcomeDoctrine.{uSemantic}}
    {XState : D₁.Color → Type uState₁} {YState : D₂.Color → Type uState₂}
    {c₁ : D₁.Color} {c₂ : D₂.Color} {a₂ : D₂.Generator c₂}
    (R : (c : (prodDoctrine D₁ D₂).Color) →
      (XState c.1 × YState c.2) → (XState c.1 × YState c.2) → Prop)
    (x x' : XState c₁) (u v : D₂.Outcome YState a₂) :
    OutcomeDoctrine.Outcome.Rel R (liftOutcomeRight x u) (liftOutcomeRight x' v) ↔
      OutcomeDoctrine.Outcome.Rel (fun d₂ y y' => R (c₁, d₂) (x, y) (x', y')) u v := by
  constructor
  · intro h
    cases u with
    | live tag label _ => cases v <;> cases h; exact .live tag label ‹_›
    | nonlive tag payload => cases v <;> cases h; exact .nonlive tag payload
    | excluded w => cases v <;> cases h; exact .excluded w _
  · intro h
    cases h with
    | live tag label rel =>
        exact OutcomeDoctrine.Outcome.Rel.live (D := prodDoctrine D₁ D₂)
          (c := (c₁, c₂)) (a := Sum.inr a₂) tag label rel
    | nonlive tag payload =>
        exact OutcomeDoctrine.Outcome.Rel.nonlive (D := prodDoctrine D₁ D₂)
          (c := (c₁, c₂)) (a := Sum.inr a₂) tag payload
    | excluded l r =>
        exact OutcomeDoctrine.Outcome.Rel.excluded (D := prodDoctrine D₁ D₂)
          (c := (c₁, c₂)) (a := Sum.inr a₂) l r

/-- Product deterministic system `X × Y` with componentwise observations and transitions. -/
def prodSystem
    {D₁ D₂ : OutcomeDoctrine.{uSemantic}}
    {G₁ : GeneratorRoster D₁} {G₂ : GeneratorRoster D₂}
    {O₁ : ObservationDoctrine.{uSemantic, uSemantic} D₁}
    {O₂ : ObservationDoctrine.{uSemantic, uSemantic} D₂}
    (X : DeterministicSystem.{uSemantic, uState₁, uSemantic} D₁ G₁ O₁)
    (Y : DeterministicSystem.{uSemantic, uState₂, uSemantic} D₂ G₂ O₂) :
    DeterministicSystem.{uSemantic, max uState₁ uState₂, uSemantic}
      (prodDoctrine D₁ D₂) (prodRoster G₁ G₂) (prodObservation O₁ O₂) where
  State := fun c => X.State c.1 × Y.State c.2
  observe := fun {_} i p => match i with | .inl i₁ => X.observe i₁ p.1 | .inr i₂ => Y.observe i₂ p.2
  evaluate := fun {_} a p => match a with
    | ⟨.inl a₁, h₁⟩ => liftOutcomeLeft p.2 (X.evaluate ⟨a₁, h₁⟩ p.1)
    | ⟨.inr a₂, h₂⟩ => liftOutcomeRight p.1 (Y.evaluate ⟨a₂, h₂⟩ p.2)

theorem prodSystem_presentEquivalent_iff
    {D₁ D₂ : OutcomeDoctrine.{uSemantic}}
    {G₁ : GeneratorRoster D₁} {G₂ : GeneratorRoster D₂}
    {O₁ : ObservationDoctrine.{uSemantic, uSemantic} D₁}
    {O₂ : ObservationDoctrine.{uSemantic, uSemantic} D₂}
    (X : DeterministicSystem.{uSemantic, uState₁, uSemantic} D₁ G₁ O₁)
    (Y : DeterministicSystem.{uSemantic, uState₂, uSemantic} D₂ G₂ O₂)
    (c₁ : D₁.Color) (c₂ : D₂.Color) (p q : X.State c₁ × Y.State c₂) :
    PresentEquivalent (prodSystem X Y) (c₁, c₂) p q ↔
      PresentEquivalent X c₁ p.1 q.1 ∧ PresentEquivalent Y c₂ p.2 q.2 :=
  ⟨fun h => ⟨fun i₁ => h (.inl i₁), fun i₂ => h (.inr i₂)⟩,
   fun ⟨h₁, h₂⟩ i => match i with | .inl i₁ => h₁ i₁ | .inr i₂ => h₂ i₂⟩

/-- Exact product depth-relation factorization across all finite horizons `n`. -/
theorem prodSystem_depthRelation_iff
    {D₁ D₂ : OutcomeDoctrine.{uSemantic}}
    {G₁ : GeneratorRoster D₁} {G₂ : GeneratorRoster D₂}
    {O₁ : ObservationDoctrine.{uSemantic, uSemantic} D₁}
    {O₂ : ObservationDoctrine.{uSemantic, uSemantic} D₂}
    (X : DeterministicSystem.{uSemantic, uState₁, uSemantic} D₁ G₁ O₁)
    (Y : DeterministicSystem.{uSemantic, uState₂, uSemantic} D₂ G₂ O₂)
    (n : ℕ) (c₁ : D₁.Color) (c₂ : D₂.Color) (p q : X.State c₁ × Y.State c₂) :
    DepthRelation (prodSystem X Y) n (c₁, c₂) p q ↔
      DepthRelation X n c₁ p.1 q.1 ∧ DepthRelation Y n c₂ p.2 q.2 := by
  induction n generalizing c₁ c₂ p q with
  | zero => exact prodSystem_presentEquivalent_iff X Y c₁ c₂ p q
  | succ n ih =>
      constructor
      · intro h
        rcases (prodSystem_presentEquivalent_iff X Y c₁ c₂ p q).mp h.1 with ⟨hobs1, hobs2⟩
        refine ⟨⟨hobs1, fun a₁ => ?_⟩, ⟨hobs2, fun a₂ => ?_⟩⟩
        · exact OutcomeDoctrine.Outcome.Rel.mono
            (fun d₁ u v huv => ((ih d₁ c₂ (u, p.2) (v, q.2)).mp huv).1)
            ((outcomeRel_liftOutcomeLeft_iff (R := DepthRelation (prodSystem X Y) n) p.2 q.2
              (X.evaluate a₁ p.1) (X.evaluate a₁ q.1)).mp (h.2 ⟨.inl a₁.1, a₁.2⟩))
        · exact OutcomeDoctrine.Outcome.Rel.mono
            (fun d₂ u v huv => ((ih c₁ d₂ (p.1, u) (q.1, v)).mp huv).2)
            ((outcomeRel_liftOutcomeRight_iff (R := DepthRelation (prodSystem X Y) n) p.1 q.1
              (Y.evaluate a₂ p.2) (Y.evaluate a₂ q.2)).mp (h.2 ⟨.inr a₂.1, a₂.2⟩))
      · rintro ⟨hX, hY⟩
        have hXn := depthRelation_succ_implies n hX
        have hYn := depthRelation_succ_implies n hY
        refine ⟨(prodSystem_presentEquivalent_iff X Y c₁ c₂ p q).mpr ⟨hX.1, hY.1⟩, ?_⟩
        rintro ⟨a₁ | a₂, hadm⟩
        · exact (outcomeRel_liftOutcomeLeft_iff (R := DepthRelation (prodSystem X Y) n) p.2 q.2
              (X.evaluate ⟨a₁, hadm⟩ p.1) (X.evaluate ⟨a₁, hadm⟩ q.1)).mpr
            (OutcomeDoctrine.Outcome.Rel.mono
              (fun d₁ u v huv => (ih d₁ c₂ (u, p.2) (v, q.2)).mpr ⟨huv, hYn⟩) (hX.2 ⟨a₁, hadm⟩))
        · exact (outcomeRel_liftOutcomeRight_iff (R := DepthRelation (prodSystem X Y) n) p.1 q.1
              (Y.evaluate ⟨a₂, hadm⟩ p.2) (Y.evaluate ⟨a₂, hadm⟩ q.2)).mpr
            (OutcomeDoctrine.Outcome.Rel.mono
              (fun d₂ u v huv => (ih c₁ d₂ (p.1, u) (q.1, v)).mpr ⟨hXn, huv⟩) (hY.2 ⟨a₂, hadm⟩))

/-- Exact product future-equivalence law. -/
theorem prodSystem_futureEquivalent_iff
    {D₁ D₂ : OutcomeDoctrine.{uSemantic}}
    {G₁ : GeneratorRoster D₁} {G₂ : GeneratorRoster D₂}
    {O₁ : ObservationDoctrine.{uSemantic, uSemantic} D₁}
    {O₂ : ObservationDoctrine.{uSemantic, uSemantic} D₂}
    (X : DeterministicSystem.{uSemantic, uState₁, uSemantic} D₁ G₁ O₁)
    (Y : DeterministicSystem.{uSemantic, uState₂, uSemantic} D₂ G₂ O₂)
    (c₁ : D₁.Color) (c₂ : D₂.Color) (p q : X.State c₁ × Y.State c₂) :
    FutureEquivalent (prodSystem X Y) (c₁, c₂) p q ↔
      FutureEquivalent X c₁ p.1 q.1 ∧ FutureEquivalent Y c₂ p.2 q.2 :=
  ⟨fun h => ⟨fun n => ((prodSystem_depthRelation_iff X Y n c₁ c₂ p q).mp (h n)).1,
             fun n => ((prodSystem_depthRelation_iff X Y n c₁ c₂ p q).mp (h n)).2⟩,
   fun ⟨hX, hY⟩ n => (prodSystem_depthRelation_iff X Y n c₁ c₂ p q).mpr ⟨hX n, hY n⟩⟩

/-- Exact product behavioral quotient bijection `Crystal(X × Y) ≃ Crystal(X) × Crystal(Y)`. -/
def prodCrystalEquiv
    {D₁ D₂ : OutcomeDoctrine.{uSemantic}}
    {G₁ : GeneratorRoster D₁} {G₂ : GeneratorRoster D₂}
    {O₁ : ObservationDoctrine.{uSemantic, uSemantic} D₁}
    {O₂ : ObservationDoctrine.{uSemantic, uSemantic} D₂}
    (X : DeterministicSystem.{uSemantic, uState₁, uSemantic} D₁ G₁ O₁)
    (Y : DeterministicSystem.{uSemantic, uState₂, uSemantic} D₂ G₂ O₂)
    (c₁ : D₁.Color) (c₂ : D₂.Color) :
    CrystalState (prodSystem X Y) (c₁, c₂) ≃ CrystalState X c₁ × CrystalState Y c₂ where
  toFun := Quotient.lift
    (fun p => (crystalQuotient X c₁ p.1, crystalQuotient Y c₂ p.2))
    (fun p q hpq => by
      rcases (prodSystem_futureEquivalent_iff X Y c₁ c₂ p q).mp hpq with ⟨hX, hY⟩
      exact Prod.ext (Quotient.sound hX) (Quotient.sound hY))
  invFun := fun qp =>
    Quotient.liftOn₂ qp.1 qp.2
      (fun x y => crystalQuotient (prodSystem X Y) (c₁, c₂) (x, y))
      (fun x₁ y₁ x₂ y₂ hx hy =>
        Quotient.sound ((prodSystem_futureEquivalent_iff X Y c₁ c₂ (x₁, y₁) (x₂, y₂)).mpr ⟨hx, hy⟩))
  left_inv q := Quotient.inductionOn q fun ⟨_, _⟩ => rfl
  right_inv := fun ⟨qx, qy⟩ => Quotient.inductionOn qx fun _ => Quotient.inductionOn qy fun _ => rfl

/-- Product of future-separated systems is future-separated. -/
theorem prodSystem_futureSeparated
    {D₁ D₂ : OutcomeDoctrine.{uSemantic}}
    {G₁ : GeneratorRoster D₁} {G₂ : GeneratorRoster D₂}
    {O₁ : ObservationDoctrine.{uSemantic, uSemantic} D₁}
    {O₂ : ObservationDoctrine.{uSemantic, uSemantic} D₂}
    {X : DeterministicSystem.{uSemantic, uState₁, uSemantic} D₁ G₁ O₁}
    {Y : DeterministicSystem.{uSemantic, uState₂, uSemantic} D₂ G₂ O₂}
    (hX : FutureSeparated X) (hY : FutureSeparated Y) :
    FutureSeparated (prodSystem X Y) := by
  rintro ⟨c₁, c₂⟩ ⟨x₁, y₁⟩ ⟨x₂, y₂⟩ hfe
  rcases (prodSystem_futureEquivalent_iff X Y c₁ c₂ (x₁, y₁) (x₂, y₂)).mp hfe with ⟨h1, h2⟩
  exact Prod.ext (hX c₁ x₁ x₂ h1) (hY c₂ y₁ y₂ h2)

/-- Exact product behavioral quotient system isomorphism `Crystal(X × Y) ≅ Crystal(X) × Crystal(Y)`. -/
def prodCrystalSystemIso
    {D₁ D₂ : OutcomeDoctrine.{uSemantic}}
    {G₁ : GeneratorRoster D₁} {G₂ : GeneratorRoster D₂}
    {O₁ : ObservationDoctrine.{uSemantic, uSemantic} D₁}
    {O₂ : ObservationDoctrine.{uSemantic, uSemantic} D₂}
    (X : DeterministicSystem.{uSemantic, uState₁, uSemantic} D₁ G₁ O₁)
    (Y : DeterministicSystem.{uSemantic, uState₂, uSemantic} D₂ G₂ O₂) :
    HomIso (crystalSystem (prodSystem X Y)) (prodSystem (crystalSystem X) (crystalSystem Y)) where
  toHom :=
    { toState := fun c => (prodCrystalEquiv X Y c.1 c.2).toFun
      observe_naturality := by
        rintro ⟨c₁, c₂⟩ (i₁ | i₂) q <;> exact Quotient.inductionOn q fun _ => rfl
      evaluate_naturality := by
        rintro ⟨c₁, c₂⟩ ⟨a₁ | a₂, hadm⟩ q
        · refine Quotient.inductionOn q fun p => ?_
          change OutcomeDoctrine.Outcome.map (fun (c : (prodDoctrine D₁ D₂).Color) => (prodCrystalEquiv X Y c.1 c.2).toFun)
              (OutcomeDoctrine.Outcome.map (crystalQuotient (prodSystem X Y))
                (liftOutcomeLeft p.2 (X.evaluate ⟨a₁, hadm⟩ p.1))) =
            liftOutcomeLeft (crystalQuotient Y c₂ p.2)
              (OutcomeDoctrine.Outcome.map (crystalQuotient X) (X.evaluate ⟨a₁, hadm⟩ p.1))
          cases X.evaluate ⟨a₁, hadm⟩ p.1 <;> rfl
        · refine Quotient.inductionOn q fun p => ?_
          change OutcomeDoctrine.Outcome.map (fun (c : (prodDoctrine D₁ D₂).Color) => (prodCrystalEquiv X Y c.1 c.2).toFun)
              (OutcomeDoctrine.Outcome.map (crystalQuotient (prodSystem X Y))
                (liftOutcomeRight p.1 (Y.evaluate ⟨a₂, hadm⟩ p.2))) =
            liftOutcomeRight (crystalQuotient X c₁ p.1)
              (OutcomeDoctrine.Outcome.map (crystalQuotient Y) (Y.evaluate ⟨a₂, hadm⟩ p.2))
          cases Y.evaluate ⟨a₂, hadm⟩ p.2 <;> rfl }
  invHom :=
    { toState := fun c => (prodCrystalEquiv X Y c.1 c.2).invFun
      observe_naturality := by
        rintro ⟨c₁, c₂⟩ (i₁ | i₂) ⟨qx, qy⟩ <;>
          exact Quotient.inductionOn qx fun _ => Quotient.inductionOn qy fun _ => rfl
      evaluate_naturality := by
        rintro ⟨c₁, c₂⟩ ⟨a₁ | a₂, hadm⟩ ⟨qx, qy⟩
        · refine Quotient.inductionOn qx fun x => Quotient.inductionOn qy fun y => ?_
          change OutcomeDoctrine.Outcome.map (fun (c : (prodDoctrine D₁ D₂).Color) => (prodCrystalEquiv X Y c.1 c.2).invFun)
              (liftOutcomeLeft (crystalQuotient Y c₂ y)
                (OutcomeDoctrine.Outcome.map (crystalQuotient X) (X.evaluate ⟨a₁, hadm⟩ x))) =
            OutcomeDoctrine.Outcome.map (crystalQuotient (prodSystem X Y))
              (liftOutcomeLeft y (X.evaluate ⟨a₁, hadm⟩ x))
          cases X.evaluate ⟨a₁, hadm⟩ x <;> rfl
        · refine Quotient.inductionOn qx fun x => Quotient.inductionOn qy fun y => ?_
          change OutcomeDoctrine.Outcome.map (fun (c : (prodDoctrine D₁ D₂).Color) => (prodCrystalEquiv X Y c.1 c.2).invFun)
              (liftOutcomeRight (crystalQuotient X c₁ x)
                (OutcomeDoctrine.Outcome.map (crystalQuotient Y) (Y.evaluate ⟨a₂, hadm⟩ y))) =
            OutcomeDoctrine.Outcome.map (crystalQuotient (prodSystem X Y))
              (liftOutcomeRight x (Y.evaluate ⟨a₂, hadm⟩ y))
          cases Y.evaluate ⟨a₂, hadm⟩ y <;> rfl }
  left_inv := by apply Hom.ext; rintro ⟨c₁, c₂⟩ q; exact (prodCrystalEquiv X Y c₁ c₂).left_inv q
  right_inv := by apply Hom.ext; rintro ⟨c₁, c₂⟩ qp; exact (prodCrystalEquiv X Y c₁ c₂).right_inv qp

end ProductCrystallization

section ProductHorizonGap

universe uSemantic uState₁ uState₂

/-- Product stabilization at `max kX kY`. -/
theorem prodSystem_stabilizes_at_max
    {D₁ D₂ : OutcomeDoctrine.{uSemantic}}
    {G₁ : GeneratorRoster D₁} {G₂ : GeneratorRoster D₂}
    {O₁ : ObservationDoctrine.{uSemantic, uSemantic} D₁}
    {O₂ : ObservationDoctrine.{uSemantic, uSemantic} D₂}
    (X : DeterministicSystem.{uSemantic, uState₁, uSemantic} D₁ G₁ O₁)
    (Y : DeterministicSystem.{uSemantic, uState₂, uSemantic} D₂ G₂ O₂)
    (kX kY : ℕ)
    (hX : ∀ c (x x' : X.State c), DepthRelation X kX c x x' → FutureEquivalent X c x x')
    (hY : ∀ c (y y' : Y.State c), DepthRelation Y kY c y y' → FutureEquivalent Y c y y')
    (c₁ : D₁.Color) (c₂ : D₂.Color) (p q : X.State c₁ × Y.State c₂) :
    FutureEquivalent (prodSystem X Y) (c₁, c₂) p q ↔
      DepthRelation (prodSystem X Y) (max kX kY) (c₁, c₂) p q := by
  rw [prodSystem_futureEquivalent_iff, prodSystem_depthRelation_iff]
  exact ⟨fun ⟨hfX, hfY⟩ => ⟨hfX _, hfY _⟩,
    fun ⟨hdX, hdY⟩ => ⟨hX c₁ p.1 q.1 (depthRelation_le_of_le X (le_max_left kX kY) hdX),
      hY c₂ p.2 q.2 (depthRelation_le_of_le Y (le_max_right kX kY) hdY)⟩⟩

/-- Finite-carrier multiplicative gap over the naive Moore bound. -/
theorem prodSystem_finite_moore_gap
    {D₁ D₂ : OutcomeDoctrine.{uSemantic}}
    {G₁ : GeneratorRoster D₁} {G₂ : GeneratorRoster D₂}
    {O₁ : ObservationDoctrine.{uSemantic, uSemantic} D₁}
    {O₂ : ObservationDoctrine.{uSemantic, uSemantic} D₂}
    (X : DeterministicSystem.{uSemantic, uState₁, uSemantic} D₁ G₁ O₁)
    (Y : DeterministicSystem.{uSemantic, uState₂, uSemantic} D₂ G₂ O₂)
    [Fintype (Σ c : D₁.Color, X.State c)]
    [Fintype (Σ c : D₂.Color, Y.State c)] :
    let NX := Fintype.card (Σ c : D₁.Color, X.State c)
    let NY := Fintype.card (Σ c : D₂.Color, Y.State c)
    (∀ (c₁ : D₁.Color) (c₂ : D₂.Color) (p q : X.State c₁ × Y.State c₂),
      FutureEquivalent (prodSystem X Y) (c₁, c₂) p q ↔
        DepthRelation (prodSystem X Y) (max (NX - 1) (NY - 1)) (c₁, c₂) p q) ∧
      (2 ≤ NX → 2 ≤ NY → max (NX - 1) (NY - 1) + (NX - 1) * (NY - 1) ≤ NX * NY - 1 ∧
        max (NX - 1) (NY - 1) < NX * NY - 1) := by
  intro NX NY
  refine ⟨fun c₁ c₂ p q => prodSystem_stabilizes_at_max X Y (NX - 1) (NY - 1)
    (fun c x x' h => (finite_carrier_moore_bound X c x x').mpr h)
    (fun c y y' h => (finite_carrier_moore_bound Y c y y').mpr h) c₁ c₂ p q,
    fun hNX hNY => ?_⟩
  have hprod : (NX - 1) * (NY - 1) + (NX - 1) + (NY - 1) = NX * NY - 1 := by
    obtain ⟨a, ha⟩ := Nat.exists_eq_add_of_le hNX
    obtain ⟨b, hb⟩ := Nat.exists_eq_add_of_le hNY
    rw [ha, hb]
    have hmul : (2 + a) * (2 + b) = ((a + 1) * (b + 1) + (a + 1) + (b + 1)) + 1 := by ring
    have h2 : 2 + a - 1 = a + 1 := by omega
    have h3 : 2 + b - 1 = b + 1 := by omega
    rw [hmul, Nat.add_sub_cancel, h2, h3]
  have hpos : 0 < (NX - 1) * (NY - 1) := Nat.mul_pos (by omega) (by omega)
  rcases le_total (NX - 1) (NY - 1) with hle | hge
  · rw [max_eq_right hle]; omega
  · rw [max_eq_left hge]; omega

instance (k₁ k₂ : ℕ) (c : (prodDoctrine delayDoctrine delayDoctrine).Color) :
    Fintype ((prodSystem (delaySystem k₁) (delaySystem k₂)).State c) :=
  inferInstanceAs (Fintype (Fin (k₁ + 3) × Fin (k₂ + 3)))

private theorem delaySystem_stabilizes (k : ℕ) (c : delayDoctrine.Color)
    (x x' : (delaySystem k).State c) (h : DepthRelation (delaySystem k) (k + 1) c x x') :
    FutureEquivalent (delaySystem k) c x x' := by
  cases c
  have ht := (moore_bound_tight k).2.1 x x'
  rw [(moore_bound_tight k).1] at ht
  exact ht.mpr h

/-- Tight 2-factor product witness beating the naive Moore split-observation bound. -/
theorem delaySystem_prod_tight_gap (k₁ k₂ : ℕ) :
    let P := prodSystem (delaySystem k₁) (delaySystem k₂)
    Fintype.card (P.State ((), ())) = (k₁ + 3) * (k₂ + 3) ∧
      (∀ p q : P.State ((), ()),
        FutureEquivalent P ((), ()) p q ↔ DepthRelation P (max k₁ k₂ + 1) ((), ()) p q) ∧
      (∃ p q : P.State ((), ()),
        DepthRelation P (max k₁ k₂) ((), ()) p q ∧ ¬ FutureEquivalent P ((), ()) p q) ∧
      max k₁ k₂ + 1 < Fintype.card (P.State ((), ())) - 2 := by
  intro P
  have hcard : Fintype.card (P.State ((), ())) = (k₁ + 3) * (k₂ + 3) := by
    change Fintype.card (Fin (k₁ + 3) × Fin (k₂ + 3)) = (k₁ + 3) * (k₂ + 3); simp
  refine ⟨hcard, ?_, ?_, ?_⟩
  · intro p q
    rw [show max k₁ k₂ + 1 = max (k₁ + 1) (k₂ + 1) by omega]
    exact prodSystem_stabilizes_at_max (delaySystem k₁) (delaySystem k₂) (k₁ + 1) (k₂ + 1)
      (delaySystem_stabilizes k₁) (delaySystem_stabilizes k₂) () () p q
  · rcases le_total k₁ k₂ with hle | hge
    · refine ⟨(⟨0, by omega⟩, ⟨k₂ + 1, by omega⟩), (⟨0, by omega⟩, ⟨k₂ + 2, by omega⟩), ?_, ?_⟩
      · rw [prodSystem_depthRelation_iff, max_eq_right hle]
        exact ⟨depthRelation_refl (X := delaySystem k₁) k₂ () ⟨0, by omega⟩, delaySystem_depth_k k₂⟩
      · rw [prodSystem_futureEquivalent_iff]
        exact fun ⟨_, hbad⟩ => delaySystem_not_futureEquivalent k₂ hbad
    · refine ⟨(⟨k₁ + 1, by omega⟩, ⟨0, by omega⟩), (⟨k₁ + 2, by omega⟩, ⟨0, by omega⟩), ?_, ?_⟩
      · rw [prodSystem_depthRelation_iff, max_eq_left hge]
        exact ⟨delaySystem_depth_k k₁, depthRelation_refl (X := delaySystem k₂) k₁ () ⟨0, by omega⟩⟩
      · rw [prodSystem_futureEquivalent_iff]
        exact fun ⟨hbad, _⟩ => delaySystem_not_futureEquivalent k₁ hbad
  · rw [hcard]
    rcases le_total k₁ k₂ with hle | hge
    · rw [max_eq_right hle]
      have : 3 * (k₂ + 3) ≤ (k₁ + 3) * (k₂ + 3) := Nat.mul_le_mul_right _ (by omega); omega
    · rw [max_eq_left hge]
      have : (k₁ + 3) * 3 ≤ (k₁ + 3) * (k₂ + 3) := Nat.mul_le_mul_left _ (by omega); omega

/-- Single-color `m`-coordinate outcome doctrine for `m`-fold delay products. -/
def piDelayDoctrine (m : ℕ) : OutcomeDoctrine.{0} where
  Color := Unit
  Generator := fun _ => Fin m
  LiveTag := fun _ => Unit
  target := fun _ _ => ()
  LiveLabel := fun _ _ => Unit
  NonliveTag := fun _ => PEmpty
  NonlivePayload := fun _ t => PEmpty.elim t
  hasExclusion := fun _ => false

def piDelayRoster (m : ℕ) : GeneratorRoster (piDelayDoctrine m) where
  Admitted := fun _ => True

def piDelayObservation (m : ℕ) : ObservationDoctrine.{0, 0} (piDelayDoctrine m) where
  Name := fun _ => Fin m
  Value := fun _ => Bool

def piDelaySystem (m : ℕ) (ks : Fin m → ℕ) :
    DeterministicSystem.{0, 0, 0} (piDelayDoctrine m) (piDelayRoster m) (piDelayObservation m) where
  State := fun _ => ∀ i : Fin m, Fin (ks i + 3)
  observe := fun i s => decide ((s i).val = 0)
  evaluate := fun a s =>
    OutcomeDoctrine.Outcome.live () () (Function.update s a.1 (countdownStep (s a.1)))

instance (m : ℕ) (ks : Fin m → ℕ) (c : (piDelayDoctrine m).Color) :
    Fintype ((piDelaySystem m ks).State c) :=
  inferInstanceAs (Fintype (∀ i : Fin m, Fin (ks i + 3)))

theorem piDelaySystem_depthRelation_iff (m : ℕ) (ks : Fin m → ℕ) (n : ℕ)
    (f g : ∀ i : Fin m, Fin (ks i + 3)) :
    DepthRelation (piDelaySystem m ks) n () f g ↔
      ∀ i : Fin m, DepthRelation (delaySystem (ks i)) n () (f i) (g i) := by
  induction n generalizing f g with
  | zero => exact ⟨fun h i _ => h i, fun h i => h i ()⟩
  | succ n ih =>
      constructor
      · intro h i
        refine ⟨fun _ => h.1 i, fun ⟨u, _⟩ => ?_⟩
        cases u
        cases h.2 ⟨i, trivial⟩ with
        | live _ _ hrel =>
            have hi := (ih _ _).mp hrel i
            simp only [Function.update_self] at hi
            exact OutcomeDoctrine.Outcome.Rel.live (D := delayDoctrine) (a := ()) () () hi
      · intro h
        refine ⟨fun i => (h i).1 (), fun ⟨i, _⟩ => ?_⟩
        have hrel : DepthRelation (piDelaySystem m ks) n ()
            (Function.update f i (countdownStep (f i)))
            (Function.update g i (countdownStep (g i))) :=
          (ih _ _).mpr fun j => by
            by_cases hji : j = i
            · subst hji; simp only [Function.update_self]
              cases (h j).2 ⟨(), trivial⟩ with | live _ _ hr => exact hr
            · simp only [Function.update_of_ne hji]
              exact depthRelation_succ_implies n (h j)
        exact OutcomeDoctrine.Outcome.Rel.live (D := piDelayDoctrine m) (a := i) () () hrel

theorem piDelaySystem_futureEquivalent_iff (m : ℕ) (ks : Fin m → ℕ)
    (f g : ∀ i : Fin m, Fin (ks i + 3)) :
    FutureEquivalent (piDelaySystem m ks) () f g ↔
      ∀ i : Fin m, FutureEquivalent (delaySystem (ks i)) () (f i) (g i) :=
  ⟨fun h i n => (piDelaySystem_depthRelation_iff m ks n f g).mp (h n) i,
   fun h n => (piDelaySystem_depthRelation_iff m ks n f g).mpr fun i => h i n⟩

def piDelaySystem_crystalEquiv (m : ℕ) (ks : Fin m → ℕ) :
    CrystalState (piDelaySystem m ks) () ≃
      ∀ i : Fin m, CrystalState (delaySystem (ks i)) () where
  toFun := Quotient.lift
    (fun f i => crystalQuotient (delaySystem (ks i)) () (f i))
    (fun f g hfg => funext fun i => Quotient.sound ((piDelaySystem_futureEquivalent_iff m ks f g).mp hfg i))
  invFun := fun qf =>
    crystalQuotient (piDelaySystem m ks) () (fun i => (delaySystem_crystalEquiv (ks i)) (qf i))
  left_inv q := Quotient.inductionOn q fun f =>
    Quotient.sound ((piDelaySystem_futureEquivalent_iff m ks _ _).mpr fun i =>
      futureEquivalent_refl (X := delaySystem (ks i)) () (f i))
  right_inv qf := funext fun i => (delaySystem_crystalEquiv (ks i)).left_inv (qf i)

theorem exponential_moore_gap_arith (k m : ℕ) (hm : 2 ≤ m) :
    k + 1 < (k + 3) ^ m - 2 := by
  have hpow : (k + 3) ^ 2 ≤ (k + 3) ^ m := Nat.pow_le_pow_right (by omega) hm
  have hsq : (k + 3) ^ 2 = k * k + 6 * k + 9 := by ring
  omega

/-- Exponential product horizon gap: `(k + 3)^m` states stabilize at exact depth `k + 1`. -/
theorem exponential_product_horizon_gap (k m : ℕ) (hm : 2 ≤ m) :
    let P := piDelaySystem m (fun _ => k)
    Fintype.card (P.State ()) = (k + 3) ^ m ∧
      (∀ f g : P.State (), FutureEquivalent P () f g ↔ DepthRelation P (k + 1) () f g) ∧
      (∃ f g : P.State (), DepthRelation P k () f g ∧ ¬ FutureEquivalent P () f g) ∧
      k + 1 < Fintype.card (P.State ()) - 2 := by
  intro P
  have hcard : Fintype.card (P.State ()) = (k + 3) ^ m := by
    change Fintype.card (Fin m → Fin (k + 3)) = (k + 3) ^ m; simp
  refine ⟨hcard, fun f g => ?_, ?_, hcard ▸ exponential_moore_gap_arith k m hm⟩
  · rw [piDelaySystem_futureEquivalent_iff, piDelaySystem_depthRelation_iff]
    exact ⟨fun h i => h i (k + 1), fun h i => delaySystem_stabilizes k () (f i) (g i) (h i)⟩
  · refine ⟨fun _ => (⟨k + 1, by omega⟩ : Fin (k + 3)),
      fun _ => (⟨k + 2, by omega⟩ : Fin (k + 3)),
      (piDelaySystem_depthRelation_iff _ _ _ _ _).mpr fun _ => delaySystem_depth_k k,
      fun h => delaySystem_not_futureEquivalent k
        ((piDelaySystem_futureEquivalent_iff _ _ _ _).mp h ⟨0, by omega⟩)⟩

end ProductHorizonGap

end FiniteHorizonStabilization

/-! ## Part V — Continuous-State Kalman Observability, Cayley–Hamilton Collapse & Horizon-1 Householder Law -/

section KalmanObservabilitySection

open DeterministicSystem

section LinearSSMSystem

/-- Single-color, single-generator pure-live outcome doctrine for linear state-space models. -/
def ssmDoctrine : OutcomeDoctrine.{0} where
  Color := Unit
  Generator := fun _ => Unit
  LiveTag := fun _ => Unit
  target := fun _ _ => ()
  LiveLabel := fun _ _ => Unit
  NonliveTag := fun _ => PEmpty
  NonlivePayload := fun _ t => PEmpty.elim t
  hasExclusion := fun _ => false

def ssmRoster : GeneratorRoster ssmDoctrine where
  Admitted := fun _ => True

def ssmObservation (K : Type) (p : ℕ) : ObservationDoctrine.{0, 0} ssmDoctrine where
  Name := fun _ => Unit
  Value := fun _ => Fin p → K

/-- Linear state-space model as a deterministic transition system: `x ↦ A *ᵥ x`, readout `C *ᵥ x`. -/
def ssmSystem {K : Type} [CommRing K] {d p : ℕ}
    (A : Matrix (Fin d) (Fin d) K) (C : Matrix (Fin p) (Fin d) K) :
    DeterministicSystem.{0, 0, 0} ssmDoctrine ssmRoster (ssmObservation K p) where
  State := fun _ => Fin d → K
  observe := fun _ x => C *ᵥ x
  evaluate := fun _ x => OutcomeDoctrine.Outcome.live () () (A *ᵥ x)

/-- Real linear SSMs with `d > 0` have an infinite continuous state space. -/
theorem ssmSystem_infinite_real {d p : ℕ} (hd : 0 < d)
    (A : Matrix (Fin d) (Fin d) ℝ) (C : Matrix (Fin p) (Fin d) ℝ) :
    Infinite ((ssmSystem A C).State ()) := by
  haveI : Nonempty (Fin d) := ⟨⟨0, hd⟩⟩
  change Infinite (Fin d → ℝ)
  infer_instance

theorem ssm_presentEquivalent_iff {K : Type} [CommRing K] {d p : ℕ}
    (A : Matrix (Fin d) (Fin d) K) (C : Matrix (Fin p) (Fin d) K)
    (x y : Fin d → K) :
    PresentEquivalent (ssmSystem A C) () x y ↔ C *ᵥ (x - y) = 0 := by
  constructor
  · intro h
    have hobs : C *ᵥ x = C *ᵥ y := h ()
    rw [Matrix.mulVec_sub, hobs, sub_self]
  · intro h _
    change C *ᵥ x = C *ᵥ y
    rw [Matrix.mulVec_sub] at h
    exact sub_eq_zero.mp h

/-- Exact observability depth characterization for linear SSMs. -/
theorem ssm_depthRelation_iff {K : Type} [CommRing K] {d p : ℕ}
    (A : Matrix (Fin d) (Fin d) K) (C : Matrix (Fin p) (Fin d) K) :
    ∀ (n : ℕ) (x y : Fin d → K),
      DepthRelation (ssmSystem A C) n () x y ↔
        ∀ k ≤ n, C *ᵥ ((A ^ k) *ᵥ (x - y)) = 0
  | 0, x, y => by
    simp only [DepthRelation, Nat.le_zero, forall_eq, pow_zero, Matrix.one_mulVec]
    exact ssm_presentEquivalent_iff A C x y
  | n + 1, x, y => by
    constructor
    · rintro ⟨hpres, hstep⟩ k hk
      cases k with
      | zero =>
        simpa [pow_zero, Matrix.one_mulVec] using (ssm_presentEquivalent_iff A C x y).mp hpres
      | succ k =>
        have hstep0 := hstep ⟨(), trivial⟩
        cases hstep0 with
        | live _ _ hrel =>
          have hk_le : k ≤ n := Nat.le_of_succ_le_succ hk
          have hih := (ssm_depthRelation_iff A C n (A *ᵥ x) (A *ᵥ y)).mp hrel k hk_le
          rw [← Matrix.mulVec_sub, Matrix.mulVec_mulVec (x - y) (A ^ k) A, ← pow_succ] at hih
          exact hih
    · intro hall
      refine ⟨(ssm_presentEquivalent_iff A C x y).mpr ?_, ?_⟩
      · simpa [pow_zero, Matrix.one_mulVec] using hall 0 (Nat.zero_le _)
      · intro a
        rcases a with ⟨g, _⟩
        cases g
        constructor
        refine (ssm_depthRelation_iff A C n (A *ᵥ x) (A *ᵥ y)).mpr fun k hk => ?_
        rw [← Matrix.mulVec_sub, Matrix.mulVec_mulVec (x - y) (A ^ k) A, ← pow_succ]
        exact hall (k + 1) (Nat.succ_le_succ hk)

theorem ssm_futureEquivalent_iff {K : Type} [CommRing K] {d p : ℕ}
    (A : Matrix (Fin d) (Fin d) K) (C : Matrix (Fin p) (Fin d) K)
    (x y : Fin d → K) :
    FutureEquivalent (ssmSystem A C) () x y ↔
      ∀ k : ℕ, C *ᵥ ((A ^ k) *ᵥ (x - y)) = 0 :=
  ⟨fun h k => (ssm_depthRelation_iff A C k x y).mp (h k) k le_rfl,
   fun h n => (ssm_depthRelation_iff A C n x y).mpr fun k _ => h k⟩

private theorem sum_mulVec_eq {K : Type} [CommRing K] {α : Type*} {d : ℕ}
    (s : Finset α) (M : α → Matrix (Fin d) (Fin d) K) (v : Fin d → K) :
    (∑ i ∈ s, M i) *ᵥ v = ∑ i ∈ s, M i *ᵥ v := by
  classical
  induction s using Finset.induction_on with
  | empty => simp
  | @insert a t ha ih =>
    rw [Finset.sum_insert ha, Finset.sum_insert ha, Matrix.add_mulVec, ih]

/-- Universal monic-annihilator observability collapse. -/
theorem monic_annihilator_obs_collapse {K : Type} [CommRing K] {d p : ℕ}
    (A : Matrix (Fin d) (Fin d) K) (C : Matrix (Fin p) (Fin d) K)
    (P : Polynomial K) (hmon : P.Monic) (hann : Polynomial.aeval A P = 0)
    (v : Fin d → K) (h0 : ∀ k < P.natDegree, C *ᵥ ((A ^ k) *ᵥ v) = 0) :
    ∀ n : ℕ, C *ᵥ ((A ^ n) *ᵥ v) = 0 := by
  let m := P.natDegree
  have hlead : P.coeff m = 1 := hmon.coeff_natDegree
  have hsum_ann : A ^ m + ∑ j ∈ Finset.range m, P.coeff j • A ^ j = 0 := by
    have h1 : Polynomial.aeval A P = ∑ j ∈ Finset.range (m + 1), P.coeff j • A ^ j := by
      rw [Polynomial.aeval_def, Polynomial.eval₂_eq_sum_range]
      exact Finset.sum_congr rfl fun j _ => by rw [Algebra.smul_def]
    rw [h1, Finset.sum_range_succ, hlead, one_smul, add_comm] at hann
    exact hann
  have hAm : A ^ m = - ∑ j ∈ Finset.range m, P.coeff j • A ^ j :=
    eq_neg_of_add_eq_zero_left hsum_ann
  intro n
  induction n using Nat.strong_induction_on with
  | h n ih =>
    by_cases hlt : n < m
    · exact h0 n hlt
    · have hge : m ≤ n := Nat.le_of_not_lt hlt
      let r := n - m
      have hr : r + m = n := Nat.sub_add_cancel hge
      rw [← hr, pow_add, hAm, Matrix.mul_neg, Matrix.mul_sum]
      have hterm :
          ∑ j ∈ Finset.range m, A ^ r * (P.coeff j • A ^ j) =
            ∑ j ∈ Finset.range m, P.coeff j • A ^ (r + j) :=
        Finset.sum_congr rfl fun j _ => by rw [Matrix.mul_smul, ← pow_add]
      rw [hterm, Matrix.neg_mulVec, Matrix.mulVec_neg, sum_mulVec_eq, Matrix.mulVec_sum]
      have hzero :
          ∑ j ∈ Finset.range m, C *ᵥ ((P.coeff j • A ^ (r + j)) *ᵥ v) = 0 := by
        refine Finset.sum_eq_zero fun j hj => ?_
        have hjm : j < m := Finset.mem_range.mp hj
        have hrj : r + j < n := by omega
        rw [Matrix.smul_mulVec, Matrix.mulVec_smul, ih (r + j) hrj, smul_zero]
      rw [hzero, neg_zero]

/-- Any monic annihilating polynomial `P` of degree `m ≥ 1` collapses `ssmSystem A C` at depth `m - 1`. -/
theorem ssm_stabilizes_of_monic_annihilator {K : Type} [CommRing K] {d p : ℕ}
    (A : Matrix (Fin d) (Fin d) K) (C : Matrix (Fin p) (Fin d) K)
    (P : Polynomial K) (hmon : P.Monic) (hdeg : 1 ≤ P.natDegree)
    (hann : Polynomial.aeval A P = 0) (x y : Fin d → K) :
    FutureEquivalent (ssmSystem A C) () x y ↔
      DepthRelation (ssmSystem A C) (P.natDegree - 1) () x y := by
  rw [ssm_futureEquivalent_iff, ssm_depthRelation_iff]
  exact ⟨fun hall k _ => hall k,
    fun hlt => monic_annihilator_obs_collapse A C P hmon hann (x - y) fun k hk => hlt k (by omega)⟩

end LinearSSMSystem

section CayleyHamiltonCollapse

/-- Cayley–Hamilton observability collapse: vanishing on `k : Fin d` implies vanishing for all `k : ℕ`. -/
theorem cayley_hamilton_obs_collapse {K : Type} [CommRing K] {d p : ℕ}
    (A : Matrix (Fin d) (Fin d) K) (C : Matrix (Fin p) (Fin d) K) (v : Fin d → K) :
    (∀ k : ℕ, C *ᵥ ((A ^ k) *ᵥ v) = 0) ↔
      (∀ k : Fin d, C *ᵥ ((A ^ (k : ℕ)) *ᵥ v) = 0) := by
  constructor
  · intro h k; exact h k
  · intro h
    by_cases hnt : Nontrivial K
    · haveI := hnt
      refine monic_annihilator_obs_collapse A C A.charpoly (Matrix.charpoly_monic A)
        (Matrix.aeval_self_charpoly A) v fun k hk => ?_
      have hdeg : A.charpoly.natDegree = d := by
        rw [Matrix.charpoly_natDegree_eq_dim A, Fintype.card_fin]
      exact h ⟨k, by omega⟩
    · haveI : Subsingleton K := not_nontrivial_iff_subsingleton.mp hnt
      intro _; exact Subsingleton.elim _ _

/-- Infinite-state Cayley–Hamilton stabilization at horizon `d - 1` for every `d ≥ 1`. -/
theorem ssm_stabilizes_at_dim_sub_one {K : Type} [CommRing K] {d p : ℕ}
    (hd : 1 ≤ d) (A : Matrix (Fin d) (Fin d) K) (C : Matrix (Fin p) (Fin d) K)
    (x y : Fin d → K) :
    FutureEquivalent (ssmSystem A C) () x y ↔
      DepthRelation (ssmSystem A C) (d - 1) () x y := by
  rw [ssm_futureEquivalent_iff, ssm_depthRelation_iff, cayley_hamilton_obs_collapse]
  exact ⟨fun h k hk => h ⟨k, by omega⟩, fun h k => h k (by omega)⟩

theorem ssm_stabilizes_dim_zero {K : Type} [CommRing K] {p : ℕ}
    (A : Matrix (Fin 0) (Fin 0) K) (C : Matrix (Fin p) (Fin 0) K)
    (x y : Fin 0 → K) :
    FutureEquivalent (ssmSystem A C) () x y ↔
      DepthRelation (ssmSystem A C) 0 () x y := by
  have hxy : x = y := Subsingleton.elim x y
  subst hxy
  rw [ssm_futureEquivalent_iff, ssm_depthRelation_iff]
  simp [sub_self]

def shiftMatrix (K : Type) [CommRing K] (d : ℕ) : Matrix (Fin d) (Fin d) K :=
  Matrix.of fun i j => if (j : ℕ) = (i : ℕ) + 1 then 1 else 0

def firstCoordObs (K : Type) [CommRing K] (d : ℕ) : Matrix (Fin 1) (Fin d) K :=
  Matrix.of fun _ j => if (j : ℕ) = 0 then 1 else 0

private theorem shiftMatrix_mulVec {K : Type} [CommRing K] {d : ℕ} (v : Fin d → K) (i : Fin d) :
    (shiftMatrix K d *ᵥ v) i = if h : (i : ℕ) + 1 < d then v ⟨(i : ℕ) + 1, h⟩ else 0 := by
  simp only [shiftMatrix, Matrix.mulVec, dotProduct, Matrix.of_apply]
  by_cases h : (i : ℕ) + 1 < d
  · rw [dif_pos h, Finset.sum_eq_single ⟨(i : ℕ) + 1, h⟩]
    · simp
    · intro j _ hj
      have hne : (j : ℕ) ≠ (i : ℕ) + 1 := fun heq => hj (Fin.ext heq)
      simp [hne]
    · intro hmem; exact absurd (Finset.mem_univ _) hmem
  · rw [dif_neg h]
    refine Finset.sum_eq_zero fun j _ => ?_
    have hne : (j : ℕ) ≠ (i : ℕ) + 1 := fun heq => h (heq ▸ j.isLt)
    simp [hne]

private theorem shiftMatrix_pow_mulVec {K : Type} [CommRing K] {d : ℕ} :
    ∀ (k : ℕ) (v : Fin d → K) (i : Fin d),
      ((shiftMatrix K d ^ k) *ᵥ v) i =
        if h : (i : ℕ) + k < d then v ⟨(i : ℕ) + k, h⟩ else 0
  | 0, v, i => by simp [pow_zero, Matrix.one_mulVec, i.isLt]
  | k + 1, v, i => by
    rw [pow_succ', ← Matrix.mulVec_mulVec, shiftMatrix_mulVec]
    by_cases h1 : (i : ℕ) + 1 < d
    · rw [dif_pos h1, shiftMatrix_pow_mulVec k v ⟨(i : ℕ) + 1, h1⟩]
      by_cases h2 : (i : ℕ) + (k + 1) < d
      · have h2' : (i : ℕ) + 1 + k < d := by omega
        rw [dif_pos h2', dif_pos h2]
        congr 1; ext; dsimp only; omega
      · have h2' : ¬ ((i : ℕ) + 1 + k < d) := by omega
        rw [dif_neg h2', dif_neg h2]
    · have h2 : ¬ ((i : ℕ) + (k + 1) < d) := by omega
      rw [dif_neg h1, dif_neg h2]

/-- Sharpness of Cayley–Hamilton horizon `d - 1` via the `d`-dimensional nilpotent shift register. -/
theorem ssm_horizon_dim_sub_one_sharp {K : Type} [CommRing K] [Nontrivial K]
    {d : ℕ} (hd : 2 ≤ d) :
    let A := shiftMatrix K d
    let C := firstCoordObs K d
    let x0 : Fin d → K := 0
    let y : Fin d → K := Pi.single ⟨d - 1, by omega⟩ 1
    DepthRelation (ssmSystem A C) (d - 2) () x0 y ∧
      ¬ DepthRelation (ssmSystem A C) (d - 1) () x0 y := by
  intro A C x0 y
  have hC0 : ∀ v : Fin d → K, (C *ᵥ v) 0 = v ⟨0, by omega⟩ := by
    intro v
    simp only [C, firstCoordObs, Matrix.mulVec, dotProduct, Matrix.of_apply]
    rw [Finset.sum_eq_single ⟨0, by omega⟩]
    · simp
    · intro j _ hj
      have hne : (j : ℕ) ≠ 0 := fun h => hj (Fin.ext h)
      simp [hne]
    · intro hm; exact absurd (Finset.mem_univ _) hm
  have hobs : ∀ (k : ℕ) (hk : k < d),
      (C *ᵥ ((A ^ k) *ᵥ (x0 - y))) 0 = - y ⟨k, hk⟩ := by
    intro k hk
    rw [hC0, show x0 - y = -y from zero_sub y, Matrix.mulVec_neg, Pi.neg_apply,
      shiftMatrix_pow_mulVec]
    have hlt : 0 + k < d := by omega
    rw [dif_pos hlt]
    congr 2; ext; simp
  constructor
  · rw [ssm_depthRelation_iff]
    intro k hk
    ext r; fin_cases r
    change (C *ᵥ ((A ^ k) *ᵥ (x0 - y))) 0 = 0
    rw [hobs k (by omega)]
    have hne : (⟨k, by omega⟩ : Fin d) ≠ ⟨d - 1, by omega⟩ := by
      intro heq; have := congrArg Fin.val heq; dsimp only at this; omega
    simp [y, Pi.single_eq_of_ne hne]
  · rw [ssm_depthRelation_iff]
    intro hall
    have hlast := congrFun (hall (d - 1) le_rfl) 0
    rw [hobs (d - 1) (by omega)] at hlast
    simp only [y, Pi.single_eq_same, Pi.zero_apply, neg_eq_zero] at hlast
    exact one_ne_zero hlast

end CayleyHamiltonCollapse

section KalmanObservabilityQuotient

/-- Kalman unobservable subspace `⋂ k : Fin d, ker (C * A^k)`. -/
def unobsSubspace {K : Type} [CommRing K] {d p : ℕ}
    (A : Matrix (Fin d) (Fin d) K) (C : Matrix (Fin p) (Fin d) K) :
    Submodule K (Fin d → K) :=
  ⨅ k : Fin d, LinearMap.ker (Matrix.mulVecLin (C * A ^ (k : ℕ)))

theorem mem_unobsSubspace_iff {K : Type} [CommRing K] {d p : ℕ}
    (A : Matrix (Fin d) (Fin d) K) (C : Matrix (Fin p) (Fin d) K) (v : Fin d → K) :
    v ∈ unobsSubspace A C ↔ ∀ k : Fin d, C *ᵥ ((A ^ (k : ℕ)) *ᵥ v) = 0 := by
  simp only [unobsSubspace, Submodule.mem_iInf, LinearMap.mem_ker, Matrix.mulVecLin_apply,
    ← Matrix.mulVec_mulVec]

theorem mem_unobsSubspace_iff_all_nat {K : Type} [CommRing K] {d p : ℕ}
    (A : Matrix (Fin d) (Fin d) K) (C : Matrix (Fin p) (Fin d) K) (v : Fin d → K) :
    v ∈ unobsSubspace A C ↔ ∀ k : ℕ, C *ᵥ ((A ^ k) *ᵥ v) = 0 := by
  rw [mem_unobsSubspace_iff, cayley_hamilton_obs_collapse]

theorem unobsSubspace_A_invariant {K : Type} [CommRing K] {d p : ℕ}
    (A : Matrix (Fin d) (Fin d) K) (C : Matrix (Fin p) (Fin d) K)
    {v : Fin d → K} (hv : v ∈ unobsSubspace A C) :
    A *ᵥ v ∈ unobsSubspace A C := by
  rw [mem_unobsSubspace_iff_all_nat] at hv ⊢
  intro k
  rw [Matrix.mulVec_mulVec v (A ^ k) A, ← pow_succ]
  exact hv (k + 1)

theorem ssm_futureEquivalent_iff_sub_mem_unobs {K : Type} [CommRing K] {d p : ℕ}
    (A : Matrix (Fin d) (Fin d) K) (C : Matrix (Fin p) (Fin d) K)
    (x y : Fin d → K) :
    FutureEquivalent (ssmSystem A C) () x y ↔ x - y ∈ unobsSubspace A C := by
  rw [ssm_futureEquivalent_iff, mem_unobsSubspace_iff_all_nat]

/-- Kalman observability quotient isomorphism `CrystalState (ssmSystem A C) () ≃ K^d ⧸ unobsSubspace`. -/
def ssm_crystal_equiv_obsQuotient {K : Type} [CommRing K] {d p : ℕ}
    (A : Matrix (Fin d) (Fin d) K) (C : Matrix (Fin p) (Fin d) K) :
    CrystalState (ssmSystem A C) () ≃ (Fin d → K) ⧸ unobsSubspace A C where
  toFun q :=
    Quotient.liftOn q (fun x => Submodule.Quotient.mk x) fun x y hxy =>
      (Submodule.Quotient.eq (p := unobsSubspace A C)).mpr
        ((ssm_futureEquivalent_iff_sub_mem_unobs A C x y).mp hxy)
  invFun q :=
    Quotient.liftOn q (fun x => crystalQuotient (ssmSystem A C) () x) fun x y hxy =>
      Quotient.sound ((ssm_futureEquivalent_iff_sub_mem_unobs A C x y).mpr
        ((Submodule.Quotient.eq (p := unobsSubspace A C)).mp (Quotient.sound hxy)))
  left_inv q := Quotient.inductionOn q fun _ => rfl
  right_inv q := Quotient.inductionOn q fun _ => rfl

theorem ssm_futureSeparated_iff_unobs_eq_bot {K : Type} [CommRing K] {d p : ℕ}
    (A : Matrix (Fin d) (Fin d) K) (C : Matrix (Fin p) (Fin d) K) :
    FutureSeparated (ssmSystem A C) ↔ unobsSubspace A C = ⊥ := by
  constructor
  · intro hsep
    rw [Submodule.eq_bot_iff]
    intro v hv
    exact hsep () v (0 : Fin d → K)
      ((ssm_futureEquivalent_iff_sub_mem_unobs A C v 0).mpr (by simpa using hv))
  · intro hbot c x y hxy
    cases c
    let x' : Fin d → K := x
    let y' : Fin d → K := y
    have hsub : x' - y' ∈ unobsSubspace A C :=
      (ssm_futureEquivalent_iff_sub_mem_unobs A C x' y').mp hxy
    rw [hbot, Submodule.mem_bot] at hsub
    change x' = y'
    exact sub_eq_zero.mp hsub

/-- Stacked Kalman observability matrix `𝒪(A, C) = [C; C A; ...; C A^{d-1}]`. -/
def obsMatrix {K : Type} [CommRing K] {d p : ℕ}
    (A : Matrix (Fin d) (Fin d) K) (C : Matrix (Fin p) (Fin d) K) :
    Matrix (Fin d × Fin p) (Fin d) K :=
  Matrix.of fun ⟨k, i⟩ j => (C * A ^ (k : ℕ)) i j

theorem obsMatrix_ker_eq_unobsSubspace {K : Type} [CommRing K] {d p : ℕ}
    (A : Matrix (Fin d) (Fin d) K) (C : Matrix (Fin p) (Fin d) K) :
    LinearMap.ker (Matrix.mulVecLin (obsMatrix A C)) = unobsSubspace A C := by
  ext v
  rw [LinearMap.mem_ker, Matrix.mulVecLin_apply, mem_unobsSubspace_iff]
  constructor
  · intro h k
    rw [Matrix.mulVec_mulVec]
    ext i
    exact congrFun h (k, i)
  · intro h
    ext ⟨k, i⟩
    have hk := h k
    rw [Matrix.mulVec_mulVec] at hk
    exact congrFun hk i

/-- Kalman Observability Rank Condition: `FutureSeparated ↔ rank 𝒪(A, C) = d`. -/
theorem ssm_futureSeparated_iff_obsMatrix_rank_eq_dim {K : Type} [Field K] {d p : ℕ}
    (A : Matrix (Fin d) (Fin d) K) (C : Matrix (Fin p) (Fin d) K) :
    FutureSeparated (ssmSystem A C) ↔
      Module.finrank K (LinearMap.range (Matrix.mulVecLin (obsMatrix A C))) = d := by
  rw [ssm_futureSeparated_iff_unobs_eq_bot, ← obsMatrix_ker_eq_unobsSubspace]
  have hrn := LinearMap.finrank_range_add_finrank_ker (Matrix.mulVecLin (obsMatrix A C))
  rw [Module.finrank_fin_fun] at hrn
  constructor
  · intro hbot
    rw [hbot, finrank_bot, add_zero] at hrn
    exact hrn
  · intro hrank
    have hker0 : Module.finrank K (LinearMap.ker (Matrix.mulVecLin (obsMatrix A C))) = 0 := by omega
    exact (Submodule.finrank_eq_zero).mp hker0

/-- Observable quotient dimension equals the column rank of the Kalman observability matrix. -/
theorem obsQuotient_finrank_eq_obsMatrix_rank {K : Type} [Field K] {d p : ℕ}
    (A : Matrix (Fin d) (Fin d) K) (C : Matrix (Fin p) (Fin d) K) :
    Module.finrank K ((Fin d → K) ⧸ unobsSubspace A C) =
      Module.finrank K (LinearMap.range (Matrix.mulVecLin (obsMatrix A C))) := by
  have hq := Submodule.finrank_quotient_add_finrank (unobsSubspace A C)
  have hrn := LinearMap.finrank_range_add_finrank_ker (Matrix.mulVecLin (obsMatrix A C))
  rw [obsMatrix_ker_eq_unobsSubspace] at hrn
  omega

def ssm_crystal_idempotent_obsQuotient {K : Type} [CommRing K] {d p : ℕ}
    (A : Matrix (Fin d) (Fin d) K) (C : Matrix (Fin p) (Fin d) K) :
    CrystalState (crystalSystem (ssmSystem A C)) () ≃ (Fin d → K) ⧸ unobsSubspace A C :=
  (crystalIdempotentEquiv (ssmSystem A C) ()).trans (ssm_crystal_equiv_obsQuotient A C)

/-- Parallel-SSM product stabilizes at horizon `max (d₁ - 1) (d₂ - 1)`. -/
theorem ssm_prod_stabilizes_at_max {K : Type} [CommRing K] {d₁ d₂ p₁ p₂ : ℕ}
    (h1 : 1 ≤ d₁) (h2 : 1 ≤ d₂)
    (A₁ : Matrix (Fin d₁) (Fin d₁) K) (C₁ : Matrix (Fin p₁) (Fin d₁) K)
    (A₂ : Matrix (Fin d₂) (Fin d₂) K) (C₂ : Matrix (Fin p₂) (Fin d₂) K)
    (u v : (prodSystem (ssmSystem A₁ C₁) (ssmSystem A₂ C₂)).State ((), ())) :
    FutureEquivalent (prodSystem (ssmSystem A₁ C₁) (ssmSystem A₂ C₂)) ((), ()) u v ↔
      DepthRelation (prodSystem (ssmSystem A₁ C₁) (ssmSystem A₂ C₂))
        (max (d₁ - 1) (d₂ - 1)) ((), ()) u v :=
  prodSystem_stabilizes_at_max (ssmSystem A₁ C₁) (ssmSystem A₂ C₂) (d₁ - 1) (d₂ - 1)
    (fun c x y h => by cases c; exact (ssm_stabilizes_at_dim_sub_one h1 A₁ C₁ x y).mpr h)
    (fun c x y h => by cases c; exact (ssm_stabilizes_at_dim_sub_one h2 A₂ C₂ x y).mpr h)
    () () u v

def ssm_prod_crystal_equiv {K : Type} [CommRing K] {d₁ d₂ p₁ p₂ : ℕ}
    (A₁ : Matrix (Fin d₁) (Fin d₁) K) (C₁ : Matrix (Fin p₁) (Fin d₁) K)
    (A₂ : Matrix (Fin d₂) (Fin d₂) K) (C₂ : Matrix (Fin p₂) (Fin d₂) K) :
    CrystalState (prodSystem (ssmSystem A₁ C₁) (ssmSystem A₂ C₂)) ((), ()) ≃
      ((Fin d₁ → K) ⧸ unobsSubspace A₁ C₁) × ((Fin d₂ → K) ⧸ unobsSubspace A₂ C₂) :=
  (prodCrystalEquiv (ssmSystem A₁ C₁) (ssmSystem A₂ C₂) () ()).trans
    (Equiv.prodCongr (ssm_crystal_equiv_obsQuotient A₁ C₁) (ssm_crystal_equiv_obsQuotient A₂ C₂))

end KalmanObservabilityQuotient

section HouseholderHorizonOne

/-- Generalized Householder / Gated DeltaNet operator `T_{α,β,k}(v) = α • (v - β ⟨k, v⟩ k)`. -/
noncomputable def gatedDeltaOp {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (α β : ℝ) (k v : E) : E :=
  α • (v - (β * inner ℝ k v) • k)

/-- Matrix Gated DeltaNet associative-memory update `S' = α S (I - β k kᵀ) + β val kᵀ`. -/
def deltaMemMatrixUpdate {dv dk : ℕ} (α β : ℝ) (k : Fin dk → ℝ) (val : Fin dv → ℝ)
    (S : Matrix (Fin dv) (Fin dk) ℝ) : Matrix (Fin dv) (Fin dk) ℝ :=
  (α • S) * (1 - β • Matrix.vecMulVec k k) + β • Matrix.vecMulVec val k

/-- Rank-1 Gated DeltaNet / generalized Householder transition matrix `A_{α,β,k} = α (I - β k kᵀ)`. -/
def deltaTransitionMatrix {d : ℕ} (α β : ℝ) (k : Fin d → ℝ) : Matrix (Fin d) (Fin d) ℝ :=
  α • (1 - β • Matrix.vecMulVec k k)

theorem deltaTransitionMatrix_mulVec_eq_gatedDeltaOp {d : ℕ} (α β : ℝ)
    (k v : Fin d → ℝ) :
    WithLp.toLp 2 (deltaTransitionMatrix α β k *ᵥ v) =
      gatedDeltaOp α β (WithLp.toLp 2 k) (WithLp.toLp 2 v) := by
  ext i
  have hinner : inner ℝ (WithLp.toLp 2 k) (WithLp.toLp 2 v) = k ⬝ᵥ v := by
    rw [PiLp.inner_apply]; unfold dotProduct
    exact Finset.sum_congr rfl fun j _ => by simp [mul_comm]
  have hvv : (Matrix.vecMulVec k k *ᵥ v) i = (k ⬝ᵥ v) * k i := by
    simp only [Matrix.mulVec, dotProduct, Matrix.vecMulVec_apply]
    calc
      ∑ j : Fin d, k i * k j * v j
        = ∑ j : Fin d, (k j * v j) * k i := Finset.sum_congr rfl fun j _ => by ring
      _ = (∑ j : Fin d, k j * v j) * k i := (Finset.sum_mul _ _ _).symm
  change (deltaTransitionMatrix α β k *ᵥ v) i =
    α * (v i - (β * inner ℝ (WithLp.toLp 2 k) (WithLp.toLp 2 v)) * k i)
  unfold deltaTransitionMatrix
  rw [Matrix.smul_mulVec, Matrix.sub_mulVec, Matrix.one_mulVec, Matrix.smul_mulVec]
  simp only [Pi.smul_apply, Pi.sub_apply, smul_eq_mul, hvv, hinner]
  ring

theorem deltaMemMatrixUpdate_zero_val_eq {dv dk : ℕ} (α β : ℝ) (k : Fin dk → ℝ)
    (S : Matrix (Fin dv) (Fin dk) ℝ) :
    deltaMemMatrixUpdate α β k 0 S = S * deltaTransitionMatrix α β k := by
  unfold deltaMemMatrixUpdate deltaTransitionMatrix
  have h0 : Matrix.vecMulVec (0 : Fin dv → ℝ) k = 0 := by ext i j; simp [Matrix.vecMulVec_apply]
  rw [h0, smul_zero, add_zero, Matrix.smul_mul, Matrix.mul_smul]

theorem vecMulVec_mul_self_of_unit {d : ℕ} (k : Fin d → ℝ) (hk : k ⬝ᵥ k = 1) :
    Matrix.vecMulVec k k * Matrix.vecMulVec k k = Matrix.vecMulVec k k := by
  ext i j
  simp only [Matrix.mul_apply, Matrix.vecMulVec_apply]
  calc
    ∑ r : Fin d, k i * k r * (k r * k j)
      = (∑ r : Fin d, k r * k r) * (k i * k j) := by
          rw [Finset.sum_mul]; exact Finset.sum_congr rfl fun r _ => by ring
    _ = (k ⬝ᵥ k) * (k i * k j) := rfl
    _ = k i * k j := by rw [hk, one_mul]

/-- Universal quadratic annihilator `(A - α I)(A - α(1 - β) I) = 0` for unit key `k`. -/
theorem deltaTransitionMatrix_quadratic_annihilator {d : ℕ} (α β : ℝ)
    (k : Fin d → ℝ) (hk : k ⬝ᵥ k = 1) :
    let A := deltaTransitionMatrix α β k
    (A - α • (1 : Matrix (Fin d) (Fin d) ℝ)) *
      (A - (α * (1 - β)) • (1 : Matrix (Fin d) (Fin d) ℝ)) = 0 := by
  intro A
  let P : Matrix (Fin d) (Fin d) ℝ := Matrix.vecMulVec k k
  have hP2 : P * P = P := vecMulVec_mul_self_of_unit k hk
  have h1 : A - α • (1 : Matrix (Fin d) (Fin d) ℝ) = -(α * β) • P := by
    ext i j; simp [A, P, deltaTransitionMatrix]; ring
  have h2 : A - (α * (1 - β)) • (1 : Matrix (Fin d) (Fin d) ℝ) =
      (α * β) • ((1 : Matrix (Fin d) (Fin d) ℝ) - P) := by
    ext i j; simp [A, P, deltaTransitionMatrix]; ring
  rw [h1, h2, Matrix.smul_mul, Matrix.mul_smul, Matrix.mul_sub, Matrix.mul_one, hP2, sub_self,
    smul_zero, smul_zero]

/-- Dimension-independent horizon-1 collapse for rank-1 Householder / Gated DeltaNet SSMs. -/
theorem householder_ssm_stabilizes_at_one {d p : ℕ} (α β : ℝ)
    (k : Fin d → ℝ) (hk : k ⬝ᵥ k = 1) (C : Matrix (Fin p) (Fin d) ℝ)
    (x y : Fin d → ℝ) :
    let A := deltaTransitionMatrix α β k
    FutureEquivalent (ssmSystem A C) () x y ↔ DepthRelation (ssmSystem A C) 1 () x y := by
  intro A
  let Q : Polynomial ℝ := (X - Polynomial.C α) * (X - Polynomial.C (α * (1 - β)))
  have hmon : Q.Monic := (Polynomial.monic_X_sub_C α).mul (Polynomial.monic_X_sub_C (α * (1 - β)))
  have hdeg : Q.natDegree = 2 := by
    rw [Polynomial.Monic.natDegree_mul (Polynomial.monic_X_sub_C α)
      (Polynomial.monic_X_sub_C (α * (1 - β))), Polynomial.natDegree_X_sub_C,
      Polynomial.natDegree_X_sub_C]
  have hann : Polynomial.aeval A Q = 0 := by
    dsimp only [Q]
    rw [map_mul, map_sub, map_sub, Polynomial.aeval_X, Polynomial.aeval_C, Polynomial.aeval_C,
      Algebra.algebraMap_eq_smul_one, Algebra.algebraMap_eq_smul_one]
    exact deltaTransitionMatrix_quadratic_annihilator α β k hk
  have hstab := ssm_stabilizes_of_monic_annihilator A C Q hmon (by omega) hann x y
  simpa only [hdeg] using hstab

theorem householder_unobsSubspace_eq_horizon1 {d p : ℕ} (α β : ℝ)
    (k : Fin d → ℝ) (hk : k ⬝ᵥ k = 1) (C : Matrix (Fin p) (Fin d) ℝ) :
    let A := deltaTransitionMatrix α β k
    unobsSubspace A C =
      LinearMap.ker (Matrix.mulVecLin C) ⊓ LinearMap.ker (Matrix.mulVecLin (C * A)) := by
  intro A
  ext v
  rw [Submodule.mem_inf, LinearMap.mem_ker, LinearMap.mem_ker, Matrix.mulVecLin_apply,
    Matrix.mulVecLin_apply, ← Matrix.mulVec_mulVec]
  have hsub : v - (0 : Fin d → ℝ) = v := sub_zero v
  have h1 := householder_ssm_stabilizes_at_one α β k hk C v 0
  dsimp only at h1
  rw [ssm_futureEquivalent_iff_sub_mem_unobs, ssm_depthRelation_iff, hsub] at h1
  rw [h1]
  constructor
  · intro h
    exact ⟨by simpa [pow_zero, Matrix.one_mulVec] using h 0 (by omega),
      by simpa [pow_one] using h 1 le_rfl⟩
  · rintro ⟨h0, h1⟩ j hj
    interval_cases j
    · simpa [pow_zero, Matrix.one_mulVec] using h0
    · simpa [pow_one] using h1

theorem deltaTransitionMatrix_zero_stabilizes_at_zero {d p : ℕ} (α : ℝ)
    (k : Fin d → ℝ) (C : Matrix (Fin p) (Fin d) ℝ) (x y : Fin d → ℝ) :
    let A := deltaTransitionMatrix α 0 k
    FutureEquivalent (ssmSystem A C) () x y ↔ DepthRelation (ssmSystem A C) 0 () x y := by
  intro A
  let Q : Polynomial ℝ := X - Polynomial.C α
  have hmon : Q.Monic := Polynomial.monic_X_sub_C α
  have hdeg : Q.natDegree = 1 := Polynomial.natDegree_X_sub_C α
  have hann : Polynomial.aeval A Q = 0 := by
    simp only [Q, map_sub, Polynomial.aeval_X, Polynomial.aeval_C, Algebra.algebraMap_eq_smul_one,
      A, deltaTransitionMatrix, zero_smul, sub_zero, sub_self]
  have hstab := ssm_stabilizes_of_monic_annihilator A C Q hmon (by omega) hann x y
  simpa only [hdeg] using hstab

theorem deltaTransitionMatrix_overwrite_idempotent {d : ℕ} (α : ℝ)
    (k : Fin d → ℝ) (hk : k ⬝ᵥ k = 1) :
    let A := deltaTransitionMatrix α 1 k
    A * A = α • A := by
  intro A
  have h := deltaTransitionMatrix_quadratic_annihilator α 1 k hk
  dsimp only at h
  simp only [sub_self, mul_zero, zero_smul, sub_zero] at h
  rw [Matrix.sub_mul, Matrix.smul_mul, Matrix.one_mul] at h
  exact sub_eq_zero.mp h

theorem deltaTransitionMatrix_reflection_sq {d : ℕ} (α : ℝ)
    (k : Fin d → ℝ) (hk : k ⬝ᵥ k = 1) :
    let A := deltaTransitionMatrix α 2 k
    A * A = (α ^ 2) • (1 : Matrix (Fin d) (Fin d) ℝ) := by
  intro A
  have h := deltaTransitionMatrix_quadratic_annihilator α 2 k hk
  dsimp only at h
  have h2 : α * (1 - (2 : ℝ)) = -α := by ring
  rw [h2, neg_smul, sub_neg_eq_add, Matrix.sub_mul, Matrix.mul_add, Matrix.mul_add,
    Matrix.smul_mul, Matrix.mul_smul, Matrix.one_mul, Matrix.mul_one] at h
  have hsq : (α • (1 : Matrix (Fin d) (Fin d) ℝ)) * (α • 1) = (α ^ 2) • 1 := by
    rw [Matrix.smul_mul, Matrix.mul_smul, Matrix.one_mul, smul_smul, ← sq]
  rw [hsq] at h
  have hcancel : A * A + α • A - (α • A + α ^ 2 • (1 : Matrix (Fin d) (Fin d) ℝ)) =
      A * A - α ^ 2 • (1 : Matrix (Fin d) (Fin d) ℝ) := by abel
  rw [hcancel] at h
  exact sub_eq_zero.mp h

/-- Exact sharpness of horizon `1` for rank-1 Householder / Gated DeltaNet SSMs (`d ≥ 2`). -/
theorem householder_horizon_one_sharp {d : ℕ} (hd : 2 ≤ d) {α β : ℝ}
    (hα : α ≠ 0) (hβ : β ≠ 0) :
    let i0 : Fin d := ⟨0, by omega⟩
    let i1 : Fin d := ⟨1, by omega⟩
    let k : Fin d → ℝ := Pi.single i0 1
    let C : Matrix (Fin 1) (Fin d) ℝ :=
      Matrix.of fun _ j => if j = i0 ∨ j = i1 then 1 else 0
    let x0 : Fin d → ℝ := 0
    let y : Fin d → ℝ := Pi.single i0 1 - Pi.single i1 1
    k ⬝ᵥ k = 1 ∧
      DepthRelation (ssmSystem (deltaTransitionMatrix α β k) C) 0 () x0 y ∧
      ¬ DepthRelation (ssmSystem (deltaTransitionMatrix α β k) C) 1 () x0 y := by
  intro i0 i1 k C x0 y
  have hne : i0 ≠ i1 := by
    intro h; have := congrArg Fin.val h; simp [i0, i1] at this
  have hkk : k ⬝ᵥ k = 1 := by simp [k, dotProduct, Pi.single_apply]
  have hky : k ⬝ᵥ y = 1 := by simp [k, y, dotProduct, Pi.single_apply, hne]
  have hCy : C *ᵥ y = 0 := by
    ext r; fin_cases r
    simp only [C, y, Matrix.mulVec, dotProduct, Matrix.of_apply, Pi.sub_apply]
    have hsum :
        ∑ j : Fin d, (if j = i0 ∨ j = i1 then (1 : ℝ) else 0) *
            ((Pi.single i0 (1 : ℝ) : Fin d → ℝ) j - (Pi.single i1 (1 : ℝ) : Fin d → ℝ) j) =
          (∑ j : Fin d, (if j = i0 ∨ j = i1 then (1 : ℝ) else 0) *
              (Pi.single i0 (1 : ℝ) : Fin d → ℝ) j) -
          (∑ j : Fin d, (if j = i0 ∨ j = i1 then (1 : ℝ) else 0) *
              (Pi.single i1 (1 : ℝ) : Fin d → ℝ) j) := by
      rw [← Finset.sum_sub_distrib]
      exact Finset.sum_congr rfl fun j _ => by ring
    rw [hsum, Finset.sum_eq_single i0, Finset.sum_eq_single i1]
    · simp
    · intro j _ hj; simp [Pi.single_eq_of_ne hj]
    · intro hm; exact absurd (Finset.mem_univ _) hm
    · intro j _ hj; simp [Pi.single_eq_of_ne hj]
    · intro hm; exact absurd (Finset.mem_univ _) hm
  have hCk : (C *ᵥ k) 0 = 1 := by
    simp only [C, k, Matrix.mulVec, dotProduct, Matrix.of_apply]
    rw [Finset.sum_eq_single i0]
    · simp
    · intro j _ hj; simp [Pi.single_eq_of_ne hj]
    · intro hm; exact absurd (Finset.mem_univ _) hm
  refine ⟨hkk, ?_, ?_⟩
  · rw [ssm_depthRelation_iff]
    intro j hj
    have hj0 : j = 0 := Nat.le_zero.mp hj
    subst hj0
    simp [x0, pow_zero, Matrix.one_mulVec, Matrix.mulVec_neg, hCy]
  · rw [ssm_depthRelation_iff]
    intro hall
    have h1 := congrFun (hall 1 le_rfl) 0
    have hvv : Matrix.vecMulVec k k *ᵥ y = k := by
      ext j
      simp only [Matrix.mulVec, dotProduct, Matrix.vecMulVec_apply]
      calc
        ∑ r : Fin d, k j * k r * y r
          = (∑ r : Fin d, k r * y r) * k j := by
              rw [Finset.sum_mul]; exact Finset.sum_congr rfl fun r _ => by ring
        _ = (k ⬝ᵥ y) * k j := rfl
        _ = k j := by rw [hky, one_mul]
    have hAy : deltaTransitionMatrix α β k *ᵥ y = α • (y - β • k) := by
      unfold deltaTransitionMatrix
      rw [Matrix.smul_mulVec, Matrix.sub_mulVec, Matrix.one_mulVec, Matrix.smul_mulVec, hvv]
    rw [pow_one, show x0 - y = -y from zero_sub y, Matrix.mulVec_neg, Matrix.mulVec_neg, hAy,
      Matrix.mulVec_smul, Matrix.mulVec_sub, hCy, zero_sub, Matrix.mulVec_smul, smul_neg,
      neg_neg] at h1
    simp only [Pi.smul_apply, smul_eq_mul, hCk, mul_one, Pi.zero_apply] at h1
    exact mul_ne_zero hα hβ h1

end HouseholderHorizonOne

end KalmanObservabilitySection

/-! ## Part VI — Switched Linear Hankel Realization & Finite Shift-Block Certificates -/

section SwitchedHankelSection

section SwitchedHankelRealization

variable {K α E : Type} [Field K] [AddCommGroup E] [Module K E]

/-- Transition along a word in reading order. -/
def wordMap (T : α → E →ₗ[K] E) : List α → E →ₗ[K] E
  | [] => LinearMap.id
  | a :: w => (wordMap T w).comp (T a)

theorem wordMap_apply (T : α → E →ₗ[K] E) (w : List α) (x : E) :
    wordMap T w x = w.foldl (fun z a => T a z) x := by
  induction w generalizing x with
  | nil => rfl
  | cons a w ih => exact ih (T a x)

theorem wordMap_append (T : α → E →ₗ[K] E) (u v : List α) (x : E) :
    wordMap T (u ++ v) x = wordMap T v (wordMap T u x) := by
  simp only [wordMap_apply, List.foldl_append]

/-- Continuation response row `v ↦ f (u ++ v)` after reading prefix `u`. -/
def hankelRow (f : List α → K) (u : List α) (v : List α) : K := f (u ++ v)

/-- Predictive Hankel row space spanned by all reachable prefixes. -/
def hankelRowSpace (f : List α → K) : Submodule K (List α → K) :=
  Submodule.span K (Set.range (hankelRow f))

private def rowState (f : List α → K) (u : List α) : hankelRowSpace f :=
  ⟨hankelRow f u, Submodule.subset_span ⟨u, rfl⟩⟩

private def shift (a : α) : (List α → K) →ₗ[K] (List α → K) :=
  LinearMap.pi fun v => LinearMap.proj (a :: v)

private theorem shift_row (f : List α → K) (a : α) (u : List α) :
    shift a (hankelRow f u) = hankelRow f (u ++ [a]) := by
  ext v
  change f (u ++ a :: v) = f ((u ++ [a]) ++ v)
  simp

private theorem shift_preserves (f : List α → K) (a : α) :
    hankelRowSpace f ≤ (hankelRowSpace f).comap (shift a) := by
  apply Submodule.span_le.mpr
  rintro _ ⟨u, rfl⟩
  change shift a (hankelRow f u) ∈ hankelRowSpace f
  rw [shift_row]
  exact (rowState f _).property

private def rowStep (f : List α → K) (a : α) : hankelRowSpace f →ₗ[K] hankelRowSpace f :=
  (shift a).restrict (shift_preserves f a)

private theorem rowStep_state (f : List α → K) (a : α) (u : List α) :
    rowStep f a (rowState f u) = rowState f (u ++ [a]) :=
  Subtype.ext (shift_row f a u)

theorem rowSpace_le_observationRange (x : E) (T : α → E →ₗ[K] E) (o : E →ₗ[K] K)
    (f : List α → K) (h : ∀ w, o (wordMap T w x) = f w) :
    hankelRowSpace f ≤ LinearMap.range (LinearMap.pi fun v => o.comp (wordMap T v)) := by
  apply Submodule.span_le.mpr
  rintro _ ⟨u, rfl⟩
  refine ⟨wordMap T u x, ?_⟩
  funext v
  exact (congrArg o (wordMap_append T u v x).symm).trans (h (u ++ v))

/-- Carlyle–Paz–Fliess realization theorem: a width-`n` switched linear realization exists iff the
Hankel row space is finite-dimensional with `finrank ≤ n`. -/
theorem realizes_iff_hankel_finrank (f : List α → K) (n : ℕ) :
    (∃ (x : Fin n → K) (T : α → (Fin n → K) →ₗ[K] (Fin n → K))
        (o : (Fin n → K) →ₗ[K] K),
        ∀ w : List α, o (w.foldl (fun z a => T a z) x) = f w) ↔
      Module.Finite K (hankelRowSpace f) ∧ Module.finrank K (hankelRowSpace f) ≤ n := by
  constructor
  · rintro ⟨x, T, o, h⟩
    let obs := LinearMap.pi fun v => o.comp (wordMap T v)
    have hle : hankelRowSpace f ≤ LinearMap.range obs :=
      rowSpace_le_observationRange x T o f (by simpa only [wordMap_apply] using h)
    letI := Submodule.finiteDimensional_of_le hle
    exact ⟨inferInstance, (Submodule.finrank_mono hle).trans
      (by simpa using LinearMap.finrank_range_le obs)⟩
  · rintro ⟨hfinite, hdim⟩
    letI := hfinite
    have hdim' : Module.finrank K (hankelRowSpace f) ≤ Module.finrank K (Fin n → K) := by
      simpa using hdim
    obtain ⟨enc, hinj⟩ := finrank_le_iff_exists_linearMap.mp hdim'
    let dec := enc.leftInverse
    have retract (z : hankelRowSpace f) : dec (enc z) = z :=
      LinearMap.leftInverse_apply_of_inj (LinearMap.ker_eq_bot.mpr hinj) z
    let T := fun a => (enc.comp (rowStep f a)).comp dec
    let o : (Fin n → K) →ₗ[K] K := ((LinearMap.proj []).comp (hankelRowSpace f).subtype).comp dec
    have hword (w u : List α) :
        wordMap T w (enc (rowState f u)) = enc (rowState f (u ++ w)) := by
      induction w generalizing u with
      | nil => simp [wordMap]
      | cons a w ih =>
        change wordMap T w (enc (rowStep f a (dec (enc (rowState f u))))) = _
        rw [retract, rowStep_state, ih]
        simp
    refine ⟨enc (rowState f []), T, o, fun w => ?_⟩
    rw [← wordMap_apply, hword, List.nil_append]
    change (dec (enc (rowState f w))).val [] = f w
    rw [retract]
    simp [rowState, hankelRow]

private def shortSpan (T : α → E →ₗ[K] E) (x : E) (k : ℕ) : Submodule K E :=
  Submodule.span K {z | ∃ w : List α, w.length < k ∧ wordMap T w x = z}

private theorem shortSpan_mono (T : α → E →ₗ[K] E) (x : E) : Monotone (shortSpan T x) := by
  intro k l h
  apply Submodule.span_mono
  rintro z ⟨w, hw, hz⟩
  exact ⟨w, hw.trans_le h, hz⟩

private theorem shortSpan_step (T : α → E →ₗ[K] E) (x : E) (a : α) (k : ℕ) :
    shortSpan T x k ≤ (shortSpan T x (k + 1)).comap (T a) := by
  apply Submodule.span_le.mpr
  rintro _ ⟨w, hw, rfl⟩
  apply Submodule.subset_span
  exact ⟨w ++ [a], by simpa using hw, wordMap_append T w [a] x⟩

private theorem orbit_in_stable_span (T : α → E →ₗ[K] E) (x : E) (k : ℕ)
    (hstable : shortSpan T x (k + 1) ≤ shortSpan T x k) (w : List α) :
    wordMap T w x ∈ shortSpan T x k := by
  have hx : x ∈ shortSpan T x k :=
    hstable (Submodule.subset_span ⟨[], Nat.zero_lt_succ k, rfl⟩)
  suffices ∀ z ∈ shortSpan T x k, wordMap T w z ∈ shortSpan T x k from this x hx
  induction w with
  | nil => exact fun _ hz => hz
  | cons a w ih => exact fun z hz => ih (T a z) (hstable (shortSpan_step T x a k hz))

/-- Every nonzero output of a width-`n` switched linear machine has a witness word of length `< n`. -/
theorem exists_short_nonzero_word {n : ℕ} (x : Fin n → K)
    (T : α → (Fin n → K) →ₗ[K] (Fin n → K)) (o : (Fin n → K) →ₗ[K] K)
    (hn : ∃ w : List α, o (w.foldl (fun z a => T a z) x) ≠ 0) :
    ∃ w : List α, w.length < n ∧ o (w.foldl (fun z a => T a z) x) ≠ 0 := by
  classical
  have hplateau : ∃ k ≤ n, shortSpan T x (k + 1) ≤ shortSpan T x k := by
    by_contra! growth
    have hdim : ∀ k ≤ n + 1, k ≤ Module.finrank K (shortSpan T x k) := by
      intro k
      induction k with
      | zero => simp
      | succ k ih =>
        intro hk
        have hkn : k ≤ n := by omega
        have hlt : shortSpan T x k < shortSpan T x (k + 1) :=
          lt_of_le_not_ge (shortSpan_mono T x (Nat.le_succ k)) (growth k hkn)
        exact Nat.succ_le_of_lt (lt_of_le_of_lt (ih (by omega))
          (Submodule.finrank_lt_finrank_of_lt hlt))
    have h := hdim (n + 1) le_rfl
    have hcap : Module.finrank K (shortSpan T x (n + 1)) ≤ n := by
      simpa using (shortSpan T x (n + 1)).finrank_le
    omega
  obtain ⟨k, hkn, hstable⟩ := hplateau
  obtain ⟨u, hu⟩ := hn
  rw [← wordMap_apply] at hu
  by_contra! hzero
  have hker : shortSpan T x n ≤ LinearMap.ker o := by
    apply Submodule.span_le.mpr
    rintro _ ⟨v, hv, rfl⟩
    exact (wordMap_apply T v x) ▸ hzero v hv
  exact hu (hker (shortSpan_mono T x hkn (orbit_in_stable_span T x k hstable u)))

end SwitchedHankelRealization

section FiniteHankelCertificate

variable {K α : Type} [Field K] {r : ℕ}

/-- Coordinate state space of a width-`r` switched linear machine. -/
abbrev HankelState (K : Type) (r : ℕ) := Fin r → K

/-- Exact scalar response of a switched linear machine on a word `w`. -/
def hankelResponse (x : HankelState K r) (T : α → HankelState K r →ₗ[K] HankelState K r)
    (o : HankelState K r →ₗ[K] K) (w : List α) : K :=
  o (wordMap T w x)

/-- Finite `r × r` Hankel block indexed by suffixes `s` (rows) and prefixes `p` (columns). -/
def hankelBlock (f : List α → K) (p s : Fin r → List α) : Matrix (Fin r) (Fin r) K :=
  Matrix.of fun i j => f (p j ++ s i)

private def hankelObserve {n : ℕ} (T : α → HankelState K n →ₗ[K] HankelState K n)
    (o : HankelState K n →ₗ[K] K) (s : Fin r → List α) : HankelState K n →ₗ[K] HankelState K r :=
  LinearMap.pi fun i => o.comp (wordMap T (s i))

private theorem obs_column {n : ℕ} (x : HankelState K n)
    (T : α → HankelState K n →ₗ[K] HankelState K n) (o : HankelState K n →ₗ[K] K)
    (p s : Fin r → List α) (j : Fin r) :
    hankelObserve T o s (wordMap T (p j) x) = (hankelBlock (hankelResponse x T o) p s).col j := by
  funext i
  exact congrArg o (wordMap_append T (p j) (s i) x).symm

/-- An invertible `r × r` Hankel minor certifies minimum state width `r ≤ n` for every realization. -/
theorem width_ge_of_invertible_block {n : ℕ} (x : HankelState K n)
    (T : α → HankelState K n →ₗ[K] HankelState K n) (o : HankelState K n →ₗ[K] K)
    (p s : Fin r → List α) (hd : (hankelBlock (hankelResponse x T o) p s).det ≠ 0) : r ≤ n := by
  have hstates : LinearIndependent K (fun i => wordMap T (p i) x) := by
    apply LinearIndependent.of_comp (hankelObserve T o s)
    simpa only [Function.comp_def, obs_column] using Matrix.linearIndependent_cols_of_det_ne_zero hd
  simpa [HankelState] using hstates.fintype_card_le_finrank

private theorem basis_at_block (x : HankelState K r)
    (T : α → HankelState K r →ₗ[K] HankelState K r) (o : HankelState K r →ₗ[K] K)
    (p s : Fin r → List α) (hdet : (hankelBlock (hankelResponse x T o) p s).det ≠ 0) :
    (∃ b : Module.Basis (Fin r) K (HankelState K r), ∀ i, b i = wordMap T (p i) x) ∧
      Function.Injective (hankelObserve T o s) := by
  have hcol := Matrix.linearIndependent_cols_of_det_ne_zero hdet
  have hstates : LinearIndependent K (fun i => wordMap T (p i) x) := by
    apply LinearIndependent.of_comp (hankelObserve T o s)
    simpa only [Function.comp_def, obs_column] using hcol
  have hdim : Fintype.card (Fin r) = Module.finrank K (HankelState K r) := by simp [HankelState]
  refine ⟨⟨basisOfLinearIndependentOfCardEqFinrank' _ hstates hdim, fun i => ?_⟩, ?_⟩
  · exact congrFun (coe_basisOfLinearIndependentOfCardEqFinrank' _ hstates hdim) i
  apply LinearMap.injective_iff_surjective.mpr
  apply LinearMap.range_eq_top.mp
  apply top_unique
  rw [← hcol.span_eq_top_of_card_eq_finrank' hdim]
  apply Submodule.span_le.mpr
  rintro _ ⟨i, rfl⟩
  exact ⟨wordMap T (p i) x, obs_column x T o p s i⟩

/-- One invertible Hankel block, its boundary vectors, and its one-letter shifted blocks determine
a simultaneous linear similarity between width-`r` machines. -/
theorem similarity_of_shifted_blocks
    (x y : HankelState K r) (T U : α → HankelState K r →ₗ[K] HankelState K r)
    (o q : HankelState K r →ₗ[K] K) (p s : Fin r → List α)
    (hd : (hankelBlock (hankelResponse x T o) p s).det ≠ 0)
    (hb : hankelBlock (hankelResponse x T o) p s = hankelBlock (hankelResponse y U q) p s)
    (hs : ∀ i j a, hankelResponse x T o (p j ++ [a] ++ s i) = hankelResponse y U q (p j ++ [a] ++ s i))
    (hp : ∀ i, hankelResponse x T o (p i) = hankelResponse y U q (p i))
    (hv : ∀ i, hankelResponse x T o (s i) = hankelResponse y U q (s i)) :
    ∃ e : HankelState K r ≃ₗ[K] HankelState K r, e x = y ∧
      (∀ a z, e (T a z) = U a (e z)) ∧ ∀ z, o z = q (e z) := by
  obtain ⟨⟨b, hb₁⟩, _⟩ := basis_at_block x T o p s hd
  obtain ⟨⟨c, hb₂⟩, hi⟩ := basis_at_block y U q p s (hb ▸ hd)
  let e := b.equiv c (Equiv.refl (Fin r))
  have he (i : Fin r) : e (b i) = c i := b.equiv_apply ..
  have heobs : (hankelObserve U q s).comp e.toLinearMap = hankelObserve T o s := by
    apply b.ext
    intro i
    change hankelObserve U q s (e (b i)) = hankelObserve T o s (b i)
    rw [he, hb₁, hb₂, obs_column, obs_column, hb]
  have hobs (z : HankelState K r) : hankelObserve U q s (e z) = hankelObserve T o s z :=
    LinearMap.congr_fun heobs z
  refine ⟨e, hi ((hobs x).trans (funext hv)), ?_, ?_⟩
  · intro a
    suffices e.toLinearMap.comp (T a) = (U a).comp e.toLinearMap from
      fun z => LinearMap.congr_fun this z
    apply b.ext
    intro j
    apply hi
    change hankelObserve U q s (e (T a (b j))) = hankelObserve U q s (U a (e (b j)))
    rw [hobs, he, hb₁, hb₂]
    funext i
    change o (wordMap T (s i) (T a (wordMap T (p j) x))) =
      q (wordMap U (s i) (U a (wordMap U (p j) y)))
    simpa only [hankelResponse, wordMap_append, wordMap, LinearMap.comp_apply, LinearMap.id_apply]
      using hs i j a
  · suffices o = q.comp e.toLinearMap from fun z => LinearMap.congr_fun this z
    apply b.ext
    intro i
    change o (b i) = q (e (b i))
    rw [he, hb₁, hb₂]
    exact hp i

/-- Agreement on an invertible Hankel block and its one-letter shifts forces full response equality. -/
theorem response_eq_of_shifted_blocks
    (x y : HankelState K r) (T U : α → HankelState K r →ₗ[K] HankelState K r)
    (o q : HankelState K r →ₗ[K] K) (p s : Fin r → List α)
    (hd : (hankelBlock (hankelResponse x T o) p s).det ≠ 0)
    (hb : hankelBlock (hankelResponse x T o) p s = hankelBlock (hankelResponse y U q) p s)
    (hs : ∀ i j a, hankelResponse x T o (p j ++ [a] ++ s i) = hankelResponse y U q (p j ++ [a] ++ s i))
    (hp : ∀ i, hankelResponse x T o (p i) = hankelResponse y U q (p i))
    (hv : ∀ i, hankelResponse x T o (s i) = hankelResponse y U q (s i)) :
    hankelResponse x T o = hankelResponse y U q := by
  obtain ⟨e, hxy, hstep, hout⟩ := similarity_of_shifted_blocks x y T U o q p s hd hb hs hp hv
  have hword (w : List α) (z : HankelState K r) : e (wordMap T w z) = wordMap U w (e z) := by
    induction w generalizing z with
    | nil => rfl
    | cons a w ih => exact (ih (T a z)).trans (congrArg (wordMap U w) (hstep a z))
  funext w
  change o (wordMap T w x) = q (wordMap U w y)
  rw [hout, hword, hxy]

private def shortValues {M : Type} (g : List α → M) (r : ℕ) : Set M :=
  {z | ∃ w, w.length < r ∧ g w = z}

private theorem select_basis {M : Type} [AddCommGroup M] [Module K M] [Module.Finite K M]
    (g : List α → M) (hdim : Module.finrank K M = r)
    (hspan : Submodule.span K (shortValues g r) = ⊤) :
    ∃ w : Fin r → List α, (∀ i, (w i).length < r) ∧
      LinearIndependent K (g ∘ w) ∧ Submodule.span K (Set.range (g ∘ w)) = ⊤ := by
  obtain ⟨b, hb, hs, hi⟩ : ∃ b : Fin r → M, (∀ i, b i ∈ shortValues g r) ∧
      Submodule.span K (Set.range b) = ⊤ ∧ LinearIndependent K b := by
    have hrank : Module.finrank K (Submodule.span K (shortValues g r)) = r := by
      rw [hspan, finrank_top, hdim]
    obtain ⟨b₀, hb₀, hs₀, hi₀⟩ := Submodule.exists_fun_fin_finrank_span_eq K (shortValues g r)
    let e := finCongr hrank.symm
    refine ⟨b₀ ∘ e, fun i => hb₀ (e i), ?_, hi₀.comp e e.injective⟩
    rw [Set.range_comp, e.surjective.range_eq, Set.image_univ, hs₀, hspan]
  choose w hw hval using hb
  have he : g ∘ w = b := funext hval
  exact ⟨w, hw, he ▸ hi, he ▸ hs⟩

private theorem short_prefix_span (x : HankelState K r)
    (T : α → HankelState K r →ₗ[K] HankelState K r)
    (hr : Submodule.span K (Set.range (fun w => wordMap T w x)) = ⊤) :
    Submodule.span K (shortValues (fun w => wordMap T w x) r) = ⊤ := by
  classical
  let P := Submodule.span K (shortValues (fun w => wordMap T w x) r)
  change P = ⊤
  by_contra hn
  obtain ⟨φ, hφ, hkill⟩ := Submodule.exists_dual_map_eq_bot_of_lt_top (p := P)
    (lt_top_iff_ne_top.mpr hn) inferInstance
  have hall : ∃ w, φ (wordMap T w x) ≠ 0 := by
    by_contra! hzero
    apply hφ
    apply LinearMap.ker_eq_top.mp
    apply top_unique
    rw [← hr]
    exact Submodule.span_le.mpr (by rintro _ ⟨w, rfl⟩; exact hzero w)
  obtain ⟨w, hw, hval⟩ := exists_short_nonzero_word x T φ
    (by simpa only [wordMap_apply] using hall)
  have hmem : wordMap T w x ∈ P := Submodule.subset_span ⟨w, hw, rfl⟩
  have him : φ (wordMap T w x) ∈ P.map φ := Submodule.mem_map_of_mem hmem
  rw [hkill, Submodule.mem_bot] at him
  exact hval (by simpa only [wordMap_apply] using him)

private theorem short_suffix_span (T : α → HankelState K r →ₗ[K] HankelState K r)
    (o : HankelState K r →ₗ[K] K) (ho : ∀ z, (∀ w, o (wordMap T w z) = 0) → z = 0) :
    Submodule.span K (shortValues (fun w => o.comp (wordMap T w)) r) = ⊤ := by
  apply Submodule.span_eq_top_of_ne_zero
  intro z hz
  have h : ∃ w, o (wordMap T w z) ≠ 0 := by
    by_contra! hzero
    exact hz (ho z hzero)
  obtain ⟨w, hw, hval⟩ := exists_short_nonzero_word z T o
    (by simpa only [wordMap_apply] using h)
  exact ⟨o.comp (wordMap T w), ⟨w, hw, rfl⟩,
    by simpa only [LinearMap.comp_apply, wordMap_apply] using hval⟩

/-- Every reachable, observable width-`r` machine admits an invertible `r × r` Hankel minor using
only prefixes and suffixes of length strictly below `r`. -/
theorem exists_short_invertible_block (x : HankelState K r)
    (T : α → HankelState K r →ₗ[K] HankelState K r) (o : HankelState K r →ₗ[K] K)
    (hr : Submodule.span K (Set.range (fun w => wordMap T w x)) = ⊤)
    (ho : ∀ z, (∀ w, o (wordMap T w z) = 0) → z = 0) :
    ∃ p s : Fin r → List α, (∀ i, (p i).length < r) ∧ (∀ i, (s i).length < r) ∧
      (hankelBlock (hankelResponse x T o) p s).det ≠ 0 := by
  obtain ⟨p, hp, hi, _⟩ := select_basis (fun w => wordMap T w x) (by simp [HankelState])
    (short_prefix_span x T hr)
  obtain ⟨s, hs, _, hforms⟩ := select_basis (fun w => o.comp (wordMap T w))
    (by change Module.finrank K (Module.Dual K (HankelState K r)) = r
        rw [Subspace.dual_finrank_eq, Module.finrank_fin_fun]) (short_suffix_span T o ho)
  refine ⟨p, s, hp, hs, ?_⟩
  have hker : LinearMap.ker (hankelObserve T o s) = ⊥ := by
    rw [Submodule.eq_bot_iff]
    intro z hz
    apply ho z
    intro w
    have h : Submodule.span K (Set.range ((fun w => o.comp (wordMap T w)) ∘ s)) ≤
        LinearMap.ker (Module.Dual.eval K (HankelState K r) z) := by
      apply Submodule.span_le.mpr
      rintro _ ⟨i, rfl⟩
      exact congrFun (LinearMap.mem_ker.mp hz) i
    rw [hforms] at h
    exact h (show o.comp (wordMap T w) ∈ (⊤ : Submodule K (HankelState K r →ₗ[K] K)) from trivial)
  have hcols : LinearIndependent K (hankelBlock (hankelResponse x T o) p s).col := by
    have heq : (hankelBlock (hankelResponse x T o) p s).col =
        (hankelObserve T o s) ∘ ((fun w => wordMap T w x) ∘ p) :=
      funext fun j => (obs_column x T o p s j).symm
    rw [heq]
    exact hi.map' (hankelObserve T o s) hker
  exact isUnit_iff_ne_zero.mp ((Matrix.isUnit_iff_isUnit_det _).mp
      (Matrix.linearIndependent_cols_iff_isUnit.mp hcols))

end FiniteHankelCertificate

end SwitchedHankelSection

end StandaloneProofs.AutomataAndObservability.CoalgebraicBisimulationAndObservabilityQuotient
