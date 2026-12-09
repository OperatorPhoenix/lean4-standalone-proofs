import Mathlib

/-!
# Finite Boolean-Frame Descent, Marked Zero-Extended Pullbacks, Atom Patching & State-Interchange Descent

A self-contained Lean 4 formalization unifying five finite localic and clopen-descent constructions:

1. **Finite Boolean-Frame / Distributive-Lattice Descent (`MatchingCorner`):**
   Given a finite chart family `U : I → L` in any bounded distributive lattice `L` covering `⊤`,
   restriction `V ↦ (V ⊓ U i)_i` and finite-join gluing `(V i)_i ↦ ⨆ i, V i` form mutually inverse
   bounded-lattice homomorphisms and an order isomorphism `L ≃o MatchingCorner U`
   (`glue_restrict`, `restrict_glue`, `glue_unique`, `restrictionOrderIso`).
2. **Marked Zero-Extended Pullbacks (`MarkedAdmittedGuardMap`):**
   For a bottom-preserving partial Boolean pullback `P : PartialBooleanPullback Bsrc Btgt` realized
   by an admitted partial map `G` on `P.domain` with explicit domain decider, the marked
   zero-extended pullback `G.zeroExtended f x := if x ∈ P.domain then f (G x) else 0` is independent
   of the decider (`zeroExtended_independent_of_domain_decider`), additive and multiplicative
   (`zeroExtended_add`, `zeroExtended_mul`), unital iff `P.domain` is full
   (`zeroExtended_one_eq_one_iff`), injective iff functions agree on the native image
   (`zeroExtended_eq_iff_agree_on_native_image`, `zeroExtended_not_injective_of_missed_target`),
   and composes contravariantly over the exact composite domain `P.domain ⊓ P Q.domain`
   (`mem_composite_domain_iff`, `zeroExtended_comp`).
3. **Finite Boolean Atom Patching (`AtomPatchData` & `mem_iff_locallyExtendable`):**
   For a finite concrete Boolean guard algebra `B` on an arbitrary carrier `K`, canonical
   representative-free class cells `classCell B q` form a finite partition into Boolean atoms
   (`classCell_is_partition_atom`, `classCell_disjoint`). Any additive function class `C`,
   subalgebra `S`, or submodule `N` closed under Boolean masks satisfies exact local-to-global
   membership (`mem_iff_locallyExtendable`, `subalgebra_mem_iff_locallyExtendable`,
   `submodule_mem_iff_locallyExtendable`) with unique global reconstruction (`eq_of_eqOn_cover`).
4. **Independent Finite-Clopen Flag Descent (`SubalgebraDatum`, `SubmoduleDatum`):**
   Lifts finite atom patching to canonical equalities and algebraic/linear equivalences between
   independently supplied local and global subalgebra and submodule flags (`local_eq_global`,
   `localEquivGlobal`, `MarkedAlgebraFlags.all_exact`, `PointedModuleFlags.all_exact`).
5. **Strict-Atlas State Closure/Descent Interchange (`StrictStateAtlas`):**
   On an arbitrary carrier `R` covered by literal charts `chart : I → Set R` with a global setoid
   `global`, authored local setoids `authored`, and restriction soundness `actual i ≤ authored i`,
   the canonical always-formed two-leg quotient span
   `Quotient authoredGenerated ← Quotient actualGenerated → Quotient global`
   is exact (`ExactStateSpan`) iff both independent obligations hold: chartwise `LocalRecovery`
   (`localLeg_bijective_iff_localRecovery`) and `QuotientEffective`
   (`effectivityLeg_bijective_iff`), yielding a canonical representative-preserving endpoint
   equivalence `exactEndpointEquiv` (`exists_bijective_globalToAuthored_iff`).

## Contents

1. **Section 1 — Self-Contained Preliminaries:**
   - Concrete Boolean guard algebras, guard equivalence quotient, representative-free `classCell`
     atoms, finite algebra/quotient equivalence (`finite_guardAlgebra_iff_guardQuotient`),
     bottom-preserving partial Boolean pullbacks (`PartialBooleanPullback`), and native admitted
     guard maps (`AdmittedGuardMap`).
2. **Section 2 — Finite Distributive-Lattice / Boolean-Frame Descent:**
   - `MatchingCorner`, `restrict`, `restrictionHom`, `glue`, `glue_restrict`, `restrict_glue`,
     `glue_unique`, `restrictionEquiv`, `restrictionOrderIso`, `glueHom`, and bounded-lattice
     homomorphism laws (`restrict_bot`, `restrict_top`, `restrict_inf`, `restrict_sup`,
     `glue_bot`, `glue_top`, `glue_inf`, `glue_sup`).
3. **Section 3 — Marked Zero-Extended Pullbacks:**
   - `MarkedAdmittedGuardMap`, `ofAdmitted`, `zeroExtended`, `domainMask`,
     `zeroExtended_independent_of_domain_decider`, `support_zeroExtended_subset_domain`,
     `zeroExtended_add`, `zeroExtended_mul`, `domainMask_mul_zeroExtended`,
     `zeroExtended_mul_domainMask`, `domainMask_idempotent`, `zeroExtended_one_eq_one_iff`,
     `zeroExtended_not_unital_of_exists_outside`, `zeroExtended_injective_of_native_surjective`,
     `zeroExtended_eq_iff_agree_on_native_image`, `zeroExtended_not_injective_of_missed_target`,
     `id`, `mem_composite_domain_iff`, `compositeDomainDecidable`, `comp`, `zeroExtended_comp`.
4. **Section 4 — Finite Boolean Atom Patching:**
   - `GuardCover`, `guardCover_iff_finset_sup_eq_top`, `BooleanMaskAction`, `MaskStable`,
     `LocallyExtendable`, `mem_own_classCell`, `classCell_is_partition_atom`,
     `classCell_membership_unique`, `classCell_disjoint`, `classCell_le_some_chart`,
     `AtomPatchData`, `patchSum`, `patchSum_mem`, `patchSum_eq`, `exists_atomPatchData`,
     `mem_iff_locallyExtendable`, `eq_of_eqOn_cover`, `unique_global_of_local_restrictions`,
     `subalgebra_mem_iff_locallyExtendable`, `submodule_mem_iff_locallyExtendable`.
5. **Section 5 — Independent Finite-Clopen Flag Descent:**
   - `SubalgebraDatum`, `SubmoduleDatum`, `MarkedAlgebraFlags`, `PointedModuleFlags`,
     `local_eq_global`, `localEquivGlobal`, `all_exact`.
6. **Section 6 — Strict-Atlas State Closure/Descent Interchange:**
   - `quotientMap`, `exists_representativePreserving_iff_le`, `quotientMap_surjective`,
     `quotientMap_injective_iff`, `quotientMap_bijective_iff`,
     `exists_bijective_representativePreserving_iff_eq`, `JointCover`,
     `AuthoredOverlapCompatible`, `StrictStateAtlas`, `actual`, `actualGenerated`,
     `authoredGenerated`, `chartMap`, `LocalRecovery`, `localLeg`, `effectivityLeg`,
     `ExactStateSpan`, `QuotientEffective`, `generated_eq_iff_localRecovery`,
     `localLeg_bijective_iff_localRecovery`, `exactStateSpan_iff`, `authoredGenerated_eq_global`,
     `globalToAuthored`, `authoredToGlobal`, `globalToAuthored_injective_iff`,
     `authoredToGlobal_injective_iff`, `exists_bijective_globalToAuthored_iff`,
     `exactEndpointEquiv`.

## Prior Art & Attribution

- **Provenance Badge:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`.
- **Verified Literature Citations:**
  - **Marshall H. Stone**, "The theory of representations for Boolean algebras," *Transactions of
    the American Mathematical Society* 40(1):37–111, 1936 (Boolean-algebra representation, finite
    atomic partitions, and Stone clopen duality).
  - **Alexander Grothendieck**, *Technique de descente et théorèmes d'existence en géométrie
    algébrique I* (FGA, Séminaire Bourbaki 190, 1959–1960) and *SGA 1* (effective descent and
    local-to-global patching equalizers).
  - **Peter T. Johnstone**, *Stone Spaces*, Cambridge University Press, 1982 (distributive-lattice
    frames, localic clopen covers, and finite Boolean-frame descent).
- **Exact Contribution Beyond Literature:**
  - Mechanizes the full bounded-distributive-lattice descent isomorphism `L ≃o MatchingCorner U`
    without assuming Boolean complements or finiteness of `L`.
  - Develops the marked zero-extended pullback calculus with explicit domain deciders, exact
    unitality and image-kernel characterizations, and contravariant composite-domain soundness.
  - Proves representative-free finite Boolean atom patching (`mem_iff_locallyExtendable`) and
    independent flagwise descent for subalgebras and submodules alongside the two-leg strict-atlas
    state-closure/descent interchange characterization (`exactStateSpan_iff`,
    `exists_bijective_globalToAuthored_iff`) without choosing quotient representatives.

## Scope & Non-Claims

- Pure theoretical / structural result (no empirical model checkpoint run).
- `restrictionOrderIso` requires a finite chart index (`Fintype I`) covering `⊤`; infinite frames
  and arbitrary joins are not treated here.
- `mem_iff_locallyExtendable` and the flag-descent theorems require a finite concrete Boolean
  guard algebra (`Finite B`) and explicit closure under Boolean masks (`MaskStable`); mask
  stability is never inferred from subalgebra or submodule closure alone.
- `StrictStateAtlas` treats literal subset charts (`Subtype.val`) on a single realized carrier;
  general nonliteral immersions, pullback overlaps, and nonabelian Čech 1-cocycles lie outside
  the scope of this state-set interchange unit.
-/

set_option autoImplicit false

noncomputable section

namespace StandaloneProofs.SheafDescentAndTopology.FiniteBooleanFrameAndClopenInterchangeDescent

open Function Set

/-! ## Section 1: Self-Contained Preliminaries -/

section Preliminaries

universe uX uY uZ uB₀ uB₁ uB₂

/-- An extensional Boolean algebra of actual subsets of `X`. -/
abbrev ConcreteGuardAlgebra (X : Type uX) :=
  BooleanSubalgebra (Set X)

/-- Equality of complete guard-membership profiles on `X`. -/
def GuardRel {X : Type uX} (B : ConcreteGuardAlgebra X) (x y : X) : Prop :=
  ∀ U : B, x ∈ (U : Set X) ↔ y ∈ (U : Set X)

theorem guardRel_refl {X : Type uX} (B : ConcreteGuardAlgebra X) (x : X) :
    GuardRel B x x :=
  fun _ => Iff.rfl

theorem guardRel_symm {X : Type uX} (B : ConcreteGuardAlgebra X) {x y : X} :
    GuardRel B x y → GuardRel B y x :=
  fun h U => (h U).symm

theorem guardRel_trans {X : Type uX} (B : ConcreteGuardAlgebra X) {x y z : X} :
    GuardRel B x y → GuardRel B y z → GuardRel B x z :=
  fun hxy hyz U => (hxy U).trans (hyz U)

/-- The effective setoid cut out by the complete guard profile. -/
def guardSetoid {X : Type uX} (B : ConcreteGuardAlgebra X) : Setoid X where
  r := GuardRel B
  iseqv := ⟨guardRel_refl B, guardRel_symm B, guardRel_trans B⟩

/-- The realized guard quotient. -/
abbrev GuardQuotient {X : Type uX} (B : ConcreteGuardAlgebra X) :=
  Quotient (guardSetoid B)

/-- Canonical projection to the guard quotient. -/
def guardQuotientMap {X : Type uX} (B : ConcreteGuardAlgebra X) : X → GuardQuotient B :=
  Quotient.mk (guardSetoid B)

/-- Membership of a quotient class in a guard, descended without choosing a representative. -/
def quotientMembership {X : Type uX} (B : ConcreteGuardAlgebra X) (U : B) :
    GuardQuotient B → Prop :=
  Quotient.lift (fun x => x ∈ (U : Set X)) (fun _ _ h => propext (h U))

/-- Every concrete guard descends to the set of quotient classes on which it holds. -/
def guardRepresentation {X : Type uX} (B : ConcreteGuardAlgebra X) :
    BoundedLatticeHom B (Set (GuardQuotient B)) where
  toFun U := {q | quotientMembership B U q}
  map_bot' := Set.ext fun q => by
    induction q using Quotient.inductionOn with | _ x => simp [quotientMembership]
  map_top' := Set.ext fun q => by
    induction q using Quotient.inductionOn with | _ x => simp [quotientMembership]
  map_sup' U V := Set.ext fun q => by
    induction q using Quotient.inductionOn with | _ x => simp [quotientMembership]
  map_inf' U V := Set.ext fun q => by
    induction q using Quotient.inductionOn with | _ x => simp [quotientMembership]

theorem guardRepresentation_injective {X : Type uX} (B : ConcreteGuardAlgebra X) :
    Function.Injective (guardRepresentation B) :=
  fun _ _ h => Subtype.ext <| Set.ext fun x => Set.ext_iff.mp h (guardQuotientMap B x)

/-- A quotient class is determined by its Boolean membership profile. -/
def guardProfile {X : Type uX} (B : ConcreteGuardAlgebra X) : GuardQuotient B → (B → Prop) :=
  fun q U => quotientMembership B U q

theorem guardProfile_injective {X : Type uX} (B : ConcreteGuardAlgebra X) :
    Function.Injective (guardProfile B) := by
  intro q r h
  induction q using Quotient.inductionOn with
  | _ x =>
    induction r using Quotient.inductionOn with
    | _ y => exact Quotient.sound fun U => propext_iff.mp (congrFun h U)

/-- Exact finiteness equivalence between a concrete guard algebra and its quotient. -/
theorem finite_guardAlgebra_iff_guardQuotient {X : Type uX} (B : ConcreteGuardAlgebra X) :
    Finite B ↔ Finite (GuardQuotient B) := by
  classical
  exact ⟨fun _ => Finite.of_injective (guardProfile B) (guardProfile_injective B),
         fun _ => Finite.of_injective (guardRepresentation B) (guardRepresentation_injective B)⟩

/-- Membership in a finite meet of concrete guard elements. -/
theorem mem_finset_inf_guard {X : Type uX} (B : ConcreteGuardAlgebra X)
    {ι : Type*} (s : Finset ι) (f : ι → B) (x : X) :
    x ∈ ((s.inf f : B) : Set X) ↔ ∀ i ∈ s, x ∈ ((f i : B) : Set X) := by
  classical
  induction s using Finset.induction_on with
  | empty => simp
  | @insert _ s _ ih => simp [ih]

/-- Membership in a finite join of concrete guard elements. -/
theorem mem_finset_sup_guard {X : Type uX} (B : ConcreteGuardAlgebra X)
    {ι : Type*} (s : Finset ι) (f : ι → B) (x : X) :
    x ∈ ((s.sup f : B) : Set X) ↔ ∃ i ∈ s, x ∈ ((f i : B) : Set X) := by
  classical
  induction s using Finset.induction_on with
  | empty => simp
  | @insert _ s _ ih => simp [ih]

/-- The canonical class cell attached to a quotient class, constructed without selecting a
carrier representative. -/
def classCell {X : Type uX} (B : ConcreteGuardAlgebra X) [Finite B]
    (q : GuardQuotient B) : B := by
  classical
  letI : Fintype B := Fintype.ofFinite B
  exact Finset.univ.inf fun U : B => if quotientMembership B U q then U else Uᶜ

theorem mem_classCell_iff {X : Type uX} (B : ConcreteGuardAlgebra X) [Finite B]
    (q : GuardQuotient B) (x : X) :
    x ∈ (classCell B q : Set X) ↔ guardQuotientMap B x = q := by
  classical
  letI : Fintype B := Fintype.ofFinite B
  induction q using Quotient.inductionOn with
  | _ y =>
    change x ∈ (((Finset.univ.inf fun U : B => if y ∈ (U : Set X) then U else Uᶜ) : B) : Set X) ↔ _
    rw [mem_finset_inf_guard]
    simp only [Finset.mem_univ, true_implies]
    constructor
    · intro hx
      refine Quotient.sound fun U => ?_
      have hU := hx U
      by_cases hy : y ∈ (U : Set X) <;> simp [hy] at hU ⊢ <;> exact hU
    · intro hEq U
      have hRel := Quotient.exact hEq U
      by_cases hy : y ∈ (U : Set X) <;> simp [hy, hRel]

theorem classCell_nonempty {X : Type uX} (B : ConcreteGuardAlgebra X) [Finite B]
    (q : GuardQuotient B) :
    ((classCell B q : Set X)).Nonempty := by
  classical
  induction q using Quotient.inductionOn with
  | _ x => exact ⟨x, (mem_classCell_iff B _ x).2 rfl⟩

theorem classCell_ne_bot {X : Type uX} (B : ConcreteGuardAlgebra X) [Finite B]
    (q : GuardQuotient B) :
    classCell B q ≠ ⊥ := by
  intro hEq
  obtain ⟨x, hx⟩ := classCell_nonempty B q
  have : x ∈ ((⊥ : B) : Set X) := hEq ▸ hx
  simp at this

theorem classCell_isAtom {X : Type uX} (B : ConcreteGuardAlgebra X) [Finite B]
    (q : GuardQuotient B) :
    IsAtom (classCell B q) := by
  classical
  rw [isAtom_iff_le_of_ge]
  refine ⟨classCell_ne_bot B q, fun V hV hVle x hx => ?_⟩
  have hNe : ((V : B) : Set X).Nonempty := by
    by_contra hE; exact hV (Subtype.ext (not_nonempty_iff_eq_empty.mp hE))
  obtain ⟨y, hy⟩ := hNe
  have hRel : GuardRel B x y :=
    Quotient.exact (((mem_classCell_iff B q x).1 hx).trans ((mem_classCell_iff B q y).1 (hVle hy)).symm)
  exact (hRel V).2 hy

/-- A bottom-preserving partial Boolean pullback: preserves finite meets, finite joins, and `⊥`,
with derived admitted domain `P ⊤`. -/
structure PartialBooleanPullback (Src : Type uB₀) (Tgt : Type uB₁)
    [BooleanAlgebra Src] [BooleanAlgebra Tgt] where
  toLatticeHom : LatticeHom Tgt Src
  map_bot' : toLatticeHom ⊥ = ⊥

namespace PartialBooleanPullback

variable {Src : Type uB₀} {Mid : Type uB₁} {Tgt : Type uB₂}
  [BooleanAlgebra Src] [BooleanAlgebra Mid] [BooleanAlgebra Tgt]

instance : FunLike (PartialBooleanPullback Src Tgt) Tgt Src where
  coe P := P.toLatticeHom
  coe_injective P Q h := by cases P; cases Q; simp_all

@[simp] theorem map_inf (P : PartialBooleanPullback Src Tgt) (U V : Tgt) :
    P (U ⊓ V) = P U ⊓ P V := P.toLatticeHom.map_inf' U V

@[simp] theorem map_sup (P : PartialBooleanPullback Src Tgt) (U V : Tgt) :
    P (U ⊔ V) = P U ⊔ P V := P.toLatticeHom.map_sup' U V

@[simp] theorem map_bot (P : PartialBooleanPullback Src Tgt) : P ⊥ = ⊥ := P.map_bot'

/-- The admitted domain is derived from the pullback of target top. -/
def domain (P : PartialBooleanPullback Src Tgt) : Src := P ⊤

theorem monotone (P : PartialBooleanPullback Src Tgt) : Monotone P := fun U V hUV => by
  calc P U ≤ P U ⊔ P V := le_sup_left
    _ = P (U ⊔ V) := (P.map_sup U V).symm
    _ = P V := congrArg P (sup_eq_right.mpr hUV)

/-- Identity partial pullback. -/
def id (B : Type uB₀) [BooleanAlgebra B] : PartialBooleanPullback B B where
  toLatticeHom := LatticeHom.id B
  map_bot' := rfl

@[simp] theorem id_apply (B : Type uB₀) [BooleanAlgebra B] (U : B) : id B U = U := rfl

@[simp] theorem id_domain (B : Type uB₀) [BooleanAlgebra B] : (id B).domain = ⊤ := rfl

/-- Contravariant composition of partial pullbacks. -/
def comp (P : PartialBooleanPullback Src Mid) (Q : PartialBooleanPullback Mid Tgt) :
    PartialBooleanPullback Src Tgt where
  toLatticeHom := P.toLatticeHom.comp Q.toLatticeHom
  map_bot' := by change P (Q ⊥) = ⊥; rw [Q.map_bot, P.map_bot]

@[simp] theorem comp_apply (P : PartialBooleanPullback Src Mid)
    (Q : PartialBooleanPullback Mid Tgt) (U : Tgt) :
    P.comp Q U = P (Q U) := rfl

@[simp] theorem comp_domain (P : PartialBooleanPullback Src Mid)
    (Q : PartialBooleanPullback Mid Tgt) :
    (P.comp Q).domain = P Q.domain := rfl

theorem comp_domain_eq_inf (P : PartialBooleanPullback Src Mid)
    (Q : PartialBooleanPullback Mid Tgt) :
    (P.comp Q).domain = P.domain ⊓ P Q.domain :=
  le_antisymm (le_inf (P.monotone le_top) le_rfl) inf_le_right

end PartialBooleanPullback

/-- A native partial operation defined on the actual admitted-domain subtype whose preimages
agree pointwise with the abstract partial Boolean pullback `P`. -/
structure AdmittedGuardMap {X : Type uX} {Y : Type uY}
    (Bsrc : ConcreteGuardAlgebra X) (Btgt : ConcreteGuardAlgebra Y)
    (P : PartialBooleanPullback Bsrc Btgt) where
  map : {x : X // x ∈ ((P.domain : Bsrc) : Set X)} → Y
  pull_exact :
    ∀ (U : Btgt) (x : X) (hx : x ∈ ((P.domain : Bsrc) : Set X)),
      x ∈ ((P U : Bsrc) : Set X) ↔ map ⟨x, hx⟩ ∈ (U : Set Y)

namespace AdmittedGuardMap

variable {X : Type uX} {Y : Type uY} {Z : Type uZ}
  {Bsrc : ConcreteGuardAlgebra X} {Bmid : ConcreteGuardAlgebra Y} {Btgt : ConcreteGuardAlgebra Z}
  {P : PartialBooleanPullback Bsrc Bmid} {Q : PartialBooleanPullback Bmid Btgt}

/-- Actual admitted-domain subtype. -/
abbrev Domain (_A : AdmittedGuardMap Bsrc Bmid P) :=
  {x : X // x ∈ ((P.domain : Bsrc) : Set X)}

/-- Native composition over the exact composite admitted domain. -/
def comp (A : AdmittedGuardMap Bsrc Bmid P) (B : AdmittedGuardMap Bmid Btgt Q) :
    AdmittedGuardMap Bsrc Btgt (P.comp Q) where
  map x :=
    let hx₁ : x.1 ∈ ((P.domain : Bsrc) : Set X) := P.monotone le_top x.2
    B.map ⟨A.map ⟨x.1, hx₁⟩, (A.pull_exact Q.domain x.1 hx₁).1 x.2⟩
  pull_exact U x hx :=
    let hx₁ : x ∈ ((P.domain : Bsrc) : Set X) := P.monotone le_top hx
    (A.pull_exact (Q U) x hx₁).trans
      (B.pull_exact U (A.map ⟨x, hx₁⟩) ((A.pull_exact Q.domain x hx₁).1 hx))

end AdmittedGuardMap

end Preliminaries

/-! ## Section 2: Finite Distributive-Lattice / Boolean-Frame Descent -/

section FiniteBooleanFrameDescent

universe uL uI

variable {L : Type uL} {I : Type uI}

/-- A chartwise family below `U` satisfying the exact pairwise overlap matching equations
`V i ⊓ U j = V j ⊓ U i`. -/
structure MatchingCorner
    [DistribLattice L] [BoundedOrder L]
    (U : I → L) where
  value : I → L
  le_chart : ∀ i, value i ≤ U i
  compatible :
    ∀ i j, value i ⊓ U j = value j ⊓ U i

namespace MatchingCorner

variable [DistribLattice L] [BoundedOrder L]
variable {U : I → L}

instance : CoeFun (MatchingCorner U) (fun _ => I → L) :=
  ⟨MatchingCorner.value⟩

@[ext]
theorem ext
    {V W : MatchingCorner U}
    (h : ∀ i, V i = W i) :
    V = W := by
  cases V with
  | mk v hv hc =>
      cases W with
      | mk w hw wc =>
          have hvw : v = w := funext h
          subst w
          rfl

/-- Pointwise join of matching corners. -/
protected def sup
    (V W : MatchingCorner U) :
    MatchingCorner U where
  value := fun i => V i ⊔ W i
  le_chart := fun i =>
    sup_le (V.le_chart i) (W.le_chart i)
  compatible := by
    intro i j
    calc
      (V i ⊔ W i) ⊓ U j =
          (V i ⊓ U j) ⊔ (W i ⊓ U j) := by
            rw [inf_sup_right]
      _ = (V j ⊓ U i) ⊔ (W j ⊓ U i) := by
            rw [V.compatible i j, W.compatible i j]
      _ = (V j ⊔ W j) ⊓ U i := by
            rw [inf_sup_right]

/-- Pointwise meet of matching corners. -/
protected def inf
    (V W : MatchingCorner U) :
    MatchingCorner U where
  value := fun i => V i ⊓ W i
  le_chart := fun i =>
    inf_le_left.trans (V.le_chart i)
  compatible := by
    intro i j
    calc
      (V i ⊓ W i) ⊓ U j =
          (V i ⊓ U j) ⊓ (W i ⊓ U j) := by
            rw [← inf_idem (U j)]
            ac_rfl
      _ = (V j ⊓ U i) ⊓ (W j ⊓ U i) := by
            rw [V.compatible i j, W.compatible i j]
      _ = (V j ⊓ W j) ⊓ U i := by
            rw [← inf_idem (U i)]
            ac_rfl

instance : Lattice (MatchingCorner U) where
  le := fun V W => ∀ i, V i ≤ W i
  le_refl := fun _ _ => le_rfl
  le_trans := fun _ _ _ hVW hWZ i =>
    (hVW i).trans (hWZ i)
  le_antisymm := by
    intro V W hVW hWV
    apply ext
    intro i
    exact le_antisymm (hVW i) (hWV i)
  sup := MatchingCorner.sup
  le_sup_left := fun _ _ _ => le_sup_left
  le_sup_right := fun _ _ _ => le_sup_right
  sup_le := fun _ _ _ hV hW i =>
    sup_le (hV i) (hW i)
  inf := MatchingCorner.inf
  inf_le_left := fun _ _ _ => inf_le_left
  inf_le_right := fun _ _ _ => inf_le_right
  le_inf := fun _ _ _ hV hW i =>
    le_inf (hV i) (hW i)

protected def top : MatchingCorner U where
  value := U
  le_chart := fun _ => le_rfl
  compatible := fun i j =>
    inf_comm (U i) (U j)

protected def bot : MatchingCorner U where
  value := fun _ => ⊥
  le_chart := fun _ => bot_le
  compatible := by
    simp

instance : BoundedOrder (MatchingCorner U) where
  top := MatchingCorner.top
  le_top := fun V i => V.le_chart i
  bot := MatchingCorner.bot
  bot_le := fun _ _ => bot_le

instance : DistribLattice (MatchingCorner U) where
  le_sup_inf := by
    intro V W Z i
    exact le_sup_inf

@[simp] theorem top_apply (i : I) : (⊤ : MatchingCorner U) i = U i := rfl
@[simp] theorem bot_apply (i : I) : (⊥ : MatchingCorner U) i = ⊥ := rfl
@[simp] theorem sup_apply (V W : MatchingCorner U) (i : I) : (V ⊔ W) i = V i ⊔ W i := rfl
@[simp] theorem inf_apply (V W : MatchingCorner U) (i : I) : (V ⊓ W) i = V i ⊓ W i := rfl

end MatchingCorner

variable [DistribLattice L] [BoundedOrder L]

/-- Restrict a global lattice element to every chart corner. -/
def restrict (U : I → L) (V : L) : MatchingCorner U where
  value := fun i => V ⊓ U i
  le_chart := fun _ => inf_le_right
  compatible := by
    intro i j
    ac_rfl

@[simp]
theorem restrict_apply (U : I → L) (V : L) (i : I) :
    restrict U V i = V ⊓ U i :=
  rfl

/-- Restriction as a bounded-lattice homomorphism (requires no coverage hypothesis). -/
def restrictionHom (U : I → L) : BoundedLatticeHom L (MatchingCorner U) where
  toFun := restrict U
  map_sup' := by
    intro V W
    apply MatchingCorner.ext
    intro i
    exact inf_sup_right V W (U i)
  map_inf' := by
    intro V W
    apply MatchingCorner.ext
    intro i
    change (V ⊓ W) ⊓ U i = (V ⊓ U i) ⊓ (W ⊓ U i)
    rw [← inf_idem (U i)]
    ac_rfl
  map_top' := by
    apply MatchingCorner.ext
    intro i
    change (⊤ : L) ⊓ U i = U i
    exact top_inf_eq (U i)
  map_bot' := by
    apply MatchingCorner.ext
    intro i
    change (⊥ : L) ⊓ U i = ⊥
    exact bot_inf_eq (U i)

/-- Glue a finite matching family by taking its finite join. -/
def glue [Fintype I] {U : I → L} (V : MatchingCorner U) : L :=
  Finset.univ.sup (fun i => V i)

/-- Coverage reconstructs a global element from all of its restrictions. -/
@[simp]
theorem glue_restrict [Fintype I] (U : I → L)
    (hcover : Finset.univ.sup U = ⊤) (V : L) :
    glue (restrict U V) = V := by
  calc
    glue (restrict U V) = Finset.univ.sup (fun i => V ⊓ U i) := rfl
    _ = V ⊓ Finset.univ.sup U := by rw [Finset.sup_inf_distrib_left]
    _ = V := by rw [hcover, inf_top_eq]

/-- Pairwise matching reconstructs every local component from the finite join. -/
@[simp]
theorem restrict_glue [Fintype I] (U : I → L) (V : MatchingCorner U) :
    restrict U (glue V) = V := by
  apply MatchingCorner.ext
  intro j
  change (Finset.univ.sup fun i => V i) ⊓ U j = V j
  rw [Finset.sup_inf_distrib_right]
  apply le_antisymm
  · apply Finset.sup_le
    intro i _
    calc
      V i ⊓ U j = V j ⊓ U i := V.compatible i j
      _ ≤ V j := inf_le_left
  · apply le_trans (le_inf le_rfl (V.le_chart j))
    exact Finset.le_sup (f := fun i => V i ⊓ U j) (Finset.mem_univ j)

/-- A matching family has a unique global glue under finite coverage. -/
theorem glue_unique [Fintype I] (U : I → L)
    (hcover : Finset.univ.sup U = ⊤) (V : MatchingCorner U)
    {W : L} (hW : restrict U W = V) :
    W = glue V := by
  rw [← hW, glue_restrict U hcover]

/-- Restriction and finite-join gluing as an explicit equivalence. -/
def restrictionEquiv [Fintype I] (U : I → L)
    (hcover : Finset.univ.sup U = ⊤) :
    L ≃ MatchingCorner U where
  toFun := restrict U
  invFun := glue
  left_inv := glue_restrict U hcover
  right_inv := restrict_glue U

/-- Order-exact bounded-lattice descent isomorphism `L ≃o MatchingCorner U`. -/
def restrictionOrderIso [Fintype I] (U : I → L)
    (hcover : Finset.univ.sup U = ⊤) :
    L ≃o MatchingCorner U where
  toEquiv := restrictionEquiv U hcover
  map_rel_iff' := by
    intro V W
    constructor
    · intro h
      calc
        V = glue (restrict U V) := (glue_restrict U hcover V).symm
        _ ≤ glue (restrict U W) := by
          apply Finset.sup_le
          intro i _
          exact (h i).trans (Finset.le_sup (f := fun j => W ⊓ U j) (Finset.mem_univ i))
        _ = W := glue_restrict U hcover W
    · intro h i
      exact inf_le_inf_right (U i) h

/-- Finite-join gluing as the inverse bounded-lattice homomorphism. -/
def glueHom [Fintype I] (U : I → L) (hcover : Finset.univ.sup U = ⊤) :
    BoundedLatticeHom (MatchingCorner U) L :=
  (restrictionOrderIso U hcover).symm

@[simp] theorem restrictionHom_apply (U : I → L) (V : L) :
    restrictionHom U V = restrict U V := rfl

@[simp] theorem glueHom_apply [Fintype I] (U : I → L)
    (hcover : Finset.univ.sup U = ⊤) (V : MatchingCorner U) :
    glueHom U hcover V = glue V := rfl

@[simp] theorem restrict_bot (U : I → L) : restrict U ⊥ = ⊥ :=
  map_bot (restrictionHom U)

@[simp] theorem restrict_top (U : I → L) : restrict U ⊤ = ⊤ :=
  map_top (restrictionHom U)

@[simp] theorem restrict_inf (U : I → L) (V W : L) :
    restrict U (V ⊓ W) = restrict U V ⊓ restrict U W :=
  map_inf (restrictionHom U) V W

@[simp] theorem restrict_sup (U : I → L) (V W : L) :
    restrict U (V ⊔ W) = restrict U V ⊔ restrict U W :=
  map_sup (restrictionHom U) V W

@[simp] theorem glue_bot [Fintype I] (U : I → L) (hcover : Finset.univ.sup U = ⊤) :
    glue (⊥ : MatchingCorner U) = ⊥ :=
  map_bot (glueHom U hcover)

@[simp] theorem glue_top [Fintype I] (U : I → L) (hcover : Finset.univ.sup U = ⊤) :
    glue (⊤ : MatchingCorner U) = ⊤ :=
  map_top (glueHom U hcover)

@[simp] theorem glue_inf [Fintype I] (U : I → L) (hcover : Finset.univ.sup U = ⊤)
    (V W : MatchingCorner U) :
    glue (V ⊓ W) = glue V ⊓ glue W :=
  map_inf (glueHom U hcover) V W

@[simp] theorem glue_sup [Fintype I] (U : I → L) (hcover : Finset.univ.sup U = ⊤)
    (V W : MatchingCorner U) :
    glue (V ⊔ W) = glue V ⊔ glue W :=
  map_sup (glueHom U hcover) V W

end FiniteBooleanFrameDescent

/-! ## Section 3: Marked Zero-Extended Pullbacks -/

section MarkedZeroExtension

universe uX uY uZ uK

/-- An admitted guard map equipped with an explicit decision procedure for its marked domain. -/
structure MarkedAdmittedGuardMap
    {X : Type uX} {Y : Type uY}
    (Bsrc : ConcreteGuardAlgebra X)
    (Btgt : ConcreteGuardAlgebra Y)
    (P : PartialBooleanPullback Bsrc Btgt) where
  toAdmittedGuardMap : AdmittedGuardMap Bsrc Btgt P
  domainDecidable : ∀ x : X, Decidable (x ∈ ((P.domain : Bsrc) : Set X))

/-- Classical presentation of any admitted guard map. -/
def MarkedAdmittedGuardMap.ofAdmitted
    {X : Type uX} {Y : Type uY}
    {Bsrc : ConcreteGuardAlgebra X} {Btgt : ConcreteGuardAlgebra Y}
    {P : PartialBooleanPullback Bsrc Btgt}
    (A : AdmittedGuardMap Bsrc Btgt P) :
    MarkedAdmittedGuardMap Bsrc Btgt P where
  toAdmittedGuardMap := A
  domainDecidable := by
    classical
    exact fun _ => inferInstance

namespace MarkedAdmittedGuardMap

variable {X : Type uX} {Y : Type uY} {Z : Type uZ}
  {Bsrc : ConcreteGuardAlgebra X} {Bmid : ConcreteGuardAlgebra Y} {Btgt : ConcreteGuardAlgebra Z}
  {P : PartialBooleanPullback Bsrc Bmid} {Q : PartialBooleanPullback Bmid Btgt}

abbrev Domain (G : MarkedAdmittedGuardMap Bsrc Bmid P) :=
  G.toAdmittedGuardMap.Domain

abbrev nativeMap (G : MarkedAdmittedGuardMap Bsrc Bmid P) : G.Domain → Y :=
  G.toAdmittedGuardMap.map

def domainMark (_G : MarkedAdmittedGuardMap Bsrc Bmid P) : Bsrc :=
  P.domain

@[simp] theorem domainMark_eq (G : MarkedAdmittedGuardMap Bsrc Bmid P) :
    G.domainMark = P.domain := rfl

/-- Marked zero-extended pullback of a scalar-valued target function. -/
def zeroExtended {𝕜 : Type uK} [Zero 𝕜]
    (G : MarkedAdmittedGuardMap Bsrc Bmid P) (f : Y → 𝕜) : X → 𝕜 :=
  fun x =>
    letI : Decidable (x ∈ ((P.domain : Bsrc) : Set X)) := G.domainDecidable x
    if hx : x ∈ ((P.domain : Bsrc) : Set X) then f (G.nativeMap ⟨x, hx⟩) else 0

@[simp]
theorem zeroExtended_of_mem {𝕜 : Type uK} [Zero 𝕜]
    (G : MarkedAdmittedGuardMap Bsrc Bmid P) (f : Y → 𝕜) (x : X)
    (hx : x ∈ ((P.domain : Bsrc) : Set X)) :
    G.zeroExtended f x = f (G.nativeMap ⟨x, hx⟩) := by
  simp [zeroExtended, hx]

@[simp]
theorem zeroExtended_of_not_mem {𝕜 : Type uK} [Zero 𝕜]
    (G : MarkedAdmittedGuardMap Bsrc Bmid P) (f : Y → 𝕜) (x : X)
    (hx : x ∉ ((P.domain : Bsrc) : Set X)) :
    G.zeroExtended f x = 0 := by
  simp [zeroExtended, hx]

/-- Zero-extended pullback is independent of the choice of domain decider. -/
theorem zeroExtended_independent_of_domain_decider {𝕜 : Type uK} [Zero 𝕜]
    (G H : MarkedAdmittedGuardMap Bsrc Bmid P)
    (sameNative : ∀ x : {x : X // x ∈ ((P.domain : Bsrc) : Set X)},
      G.nativeMap x = H.nativeMap x)
    (f : Y → 𝕜) :
    G.zeroExtended f = H.zeroExtended f := by
  funext x
  letI : Decidable (x ∈ ((P.domain : Bsrc) : Set X)) := G.domainDecidable x
  by_cases hx : x ∈ ((P.domain : Bsrc) : Set X)
  · rw [G.zeroExtended_of_mem f x hx, H.zeroExtended_of_mem f x hx, sameNative ⟨x, hx⟩]
  · rw [G.zeroExtended_of_not_mem f x hx, H.zeroExtended_of_not_mem f x hx]

/-- Scalar characteristic function of the domain mark. -/
def domainMask {𝕜 : Type uK} [Zero 𝕜] [One 𝕜]
    (G : MarkedAdmittedGuardMap Bsrc Bmid P) : X → 𝕜 :=
  G.zeroExtended (fun _ => 1)

@[simp] theorem domainMask_of_mem {𝕜 : Type uK} [Zero 𝕜] [One 𝕜]
    (G : MarkedAdmittedGuardMap Bsrc Bmid P) (x : X)
    (hx : x ∈ ((P.domain : Bsrc) : Set X)) :
    G.domainMask (𝕜 := 𝕜) x = 1 := by simp [domainMask, hx]

@[simp] theorem domainMask_of_not_mem {𝕜 : Type uK} [Zero 𝕜] [One 𝕜]
    (G : MarkedAdmittedGuardMap Bsrc Bmid P) (x : X)
    (hx : x ∉ ((P.domain : Bsrc) : Set X)) :
    G.domainMask (𝕜 := 𝕜) x = 0 := by simp [domainMask, hx]

theorem support_zeroExtended_subset_domain {𝕜 : Type uK} [Zero 𝕜]
    (G : MarkedAdmittedGuardMap Bsrc Bmid P) (f : Y → 𝕜) :
    Function.support (G.zeroExtended f) ⊆ ((P.domain : Bsrc) : Set X) := by
  intro x hx
  by_contra outside
  exact hx (G.zeroExtended_of_not_mem f x outside)

@[simp] theorem zeroExtended_zero {𝕜 : Type uK} [AddMonoid 𝕜]
    (G : MarkedAdmittedGuardMap Bsrc Bmid P) :
    G.zeroExtended (0 : Y → 𝕜) = 0 := by
  funext x
  letI : Decidable (x ∈ ((P.domain : Bsrc) : Set X)) := G.domainDecidable x
  by_cases hx : x ∈ ((P.domain : Bsrc) : Set X) <;> simp [hx]

theorem zeroExtended_add {𝕜 : Type uK} [AddMonoid 𝕜]
    (G : MarkedAdmittedGuardMap Bsrc Bmid P) (f g : Y → 𝕜) :
    G.zeroExtended (f + g) = G.zeroExtended f + G.zeroExtended g := by
  funext x
  letI : Decidable (x ∈ ((P.domain : Bsrc) : Set X)) := G.domainDecidable x
  by_cases hx : x ∈ ((P.domain : Bsrc) : Set X) <;> simp [hx]

theorem zeroExtended_mul {𝕜 : Type uK} [Semiring 𝕜]
    (G : MarkedAdmittedGuardMap Bsrc Bmid P) (f g : Y → 𝕜) :
    G.zeroExtended (f * g) = G.zeroExtended f * G.zeroExtended g := by
  funext x
  letI : Decidable (x ∈ ((P.domain : Bsrc) : Set X)) := G.domainDecidable x
  by_cases hx : x ∈ ((P.domain : Bsrc) : Set X) <;> simp [hx]

@[simp] theorem zeroExtended_one {𝕜 : Type uK} [Zero 𝕜] [One 𝕜]
    (G : MarkedAdmittedGuardMap Bsrc Bmid P) :
    G.zeroExtended (1 : Y → 𝕜) = G.domainMask := rfl

theorem domainMask_mul_zeroExtended {𝕜 : Type uK} [Semiring 𝕜]
    (G : MarkedAdmittedGuardMap Bsrc Bmid P) (f : Y → 𝕜) :
    G.domainMask * G.zeroExtended f = G.zeroExtended f := by
  funext x
  letI : Decidable (x ∈ ((P.domain : Bsrc) : Set X)) := G.domainDecidable x
  by_cases hx : x ∈ ((P.domain : Bsrc) : Set X) <;> simp [hx]

theorem zeroExtended_mul_domainMask {𝕜 : Type uK} [Semiring 𝕜]
    (G : MarkedAdmittedGuardMap Bsrc Bmid P) (f : Y → 𝕜) :
    G.zeroExtended f * G.domainMask = G.zeroExtended f := by
  funext x
  letI : Decidable (x ∈ ((P.domain : Bsrc) : Set X)) := G.domainDecidable x
  by_cases hx : x ∈ ((P.domain : Bsrc) : Set X) <;> simp [hx]

theorem domainMask_idempotent {𝕜 : Type uK} [Semiring 𝕜]
    (G : MarkedAdmittedGuardMap Bsrc Bmid P) :
    G.domainMask * G.domainMask = (G.domainMask : X → 𝕜) := by
  simpa using (G.domainMask_mul_zeroExtended (1 : Y → 𝕜))

/-- Exact unitality criterion: marked zero extension preserves `1` iff the admitted domain is full. -/
theorem zeroExtended_one_eq_one_iff {𝕜 : Type uK} [Semiring 𝕜] [Nontrivial 𝕜]
    (G : MarkedAdmittedGuardMap Bsrc Bmid P) :
    G.zeroExtended (1 : Y → 𝕜) = 1 ↔ ∀ x : X, x ∈ ((P.domain : Bsrc) : Set X) := by
  constructor
  · intro equality x
    by_contra outside
    have at_x := congrFun equality x
    rw [G.zeroExtended_of_not_mem (1 : Y → 𝕜) x outside] at at_x
    exact zero_ne_one at_x
  · intro full
    funext x
    rw [G.zeroExtended_of_mem (1 : Y → 𝕜) x (full x)]
    rfl

theorem zeroExtended_not_unital_of_exists_outside {𝕜 : Type uK} [Semiring 𝕜] [Nontrivial 𝕜]
    (G : MarkedAdmittedGuardMap Bsrc Bmid P)
    (outside : ∃ x : X, x ∉ ((P.domain : Bsrc) : Set X)) :
    G.zeroExtended (1 : Y → 𝕜) ≠ 1 := by
  intro unital
  obtain ⟨x, hx⟩ := outside
  exact hx ((G.zeroExtended_one_eq_one_iff).1 unital x)

theorem zeroExtended_injective_of_native_surjective {𝕜 : Type uK} [Zero 𝕜]
    (G : MarkedAdmittedGuardMap Bsrc Bmid P)
    (surjective : Function.Surjective G.nativeMap) :
    Function.Injective (G.zeroExtended : (Y → 𝕜) → X → 𝕜) := by
  intro f g equality
  funext y
  obtain ⟨x, hx⟩ := surjective y
  have at_x := congrFun equality x.1
  rw [G.zeroExtended_of_mem f x.1 x.2, G.zeroExtended_of_mem g x.1 x.2] at at_x
  simpa [hx] using at_x

/-- Two target functions have the same zero-extended pullback iff they agree on the native image. -/
theorem zeroExtended_eq_iff_agree_on_native_image {𝕜 : Type uK} [Zero 𝕜]
    (G : MarkedAdmittedGuardMap Bsrc Bmid P) (f g : Y → 𝕜) :
    G.zeroExtended f = G.zeroExtended g ↔
      ∀ x : G.Domain, f (G.nativeMap x) = g (G.nativeMap x) := by
  constructor
  · intro equality x
    have at_x := congrFun equality x.1
    rw [G.zeroExtended_of_mem f x.1 x.2, G.zeroExtended_of_mem g x.1 x.2] at at_x
    exact at_x
  · intro agree
    funext x
    letI : Decidable (x ∈ ((P.domain : Bsrc) : Set X)) := G.domainDecidable x
    by_cases hx : x ∈ ((P.domain : Bsrc) : Set X)
    · rw [G.zeroExtended_of_mem f x hx, G.zeroExtended_of_mem g x hx]
      exact agree ⟨x, hx⟩
    · rw [G.zeroExtended_of_not_mem f x hx, G.zeroExtended_of_not_mem g x hx]

/-- A target point missed by `G.nativeMap` witnesses noninjectivity of `G.zeroExtended`. -/
theorem zeroExtended_not_injective_of_missed_target {𝕜 : Type uK} [Zero 𝕜] [One 𝕜] [DecidableEq Y]
    (G : MarkedAdmittedGuardMap Bsrc Bmid P) (y₀ : Y)
    (missed : ∀ x : G.Domain, G.nativeMap x ≠ y₀)
    (one_ne_zero : (1 : 𝕜) ≠ 0) :
    ¬ Function.Injective (G.zeroExtended : (Y → 𝕜) → X → 𝕜) := by
  let spike : Y → 𝕜 := fun y => if y = y₀ then 1 else 0
  have spike_ne_zero : spike ≠ 0 := by
    intro equality
    have at_y₀ := congrFun equality y₀
    simp [spike] at at_y₀
    exact one_ne_zero at_y₀
  have same_pullback : G.zeroExtended spike = G.zeroExtended (0 : Y → 𝕜) := by
    funext x
    letI : Decidable (x ∈ ((P.domain : Bsrc) : Set X)) := G.domainDecidable x
    by_cases hx : x ∈ ((P.domain : Bsrc) : Set X)
    · rw [G.zeroExtended_of_mem spike x hx, G.zeroExtended_of_mem (0 : Y → 𝕜) x hx]
      simp [spike, missed ⟨x, hx⟩]
    · simp [hx]
  intro injective
  exact spike_ne_zero (injective same_pullback)

/-- Marked admitted identity with full domain `⊤`. -/
def id {X : Type uX} (B : ConcreteGuardAlgebra X) :
    MarkedAdmittedGuardMap B B (PartialBooleanPullback.id B) where
  toAdmittedGuardMap := {
    map := fun x => x.1
    pull_exact := fun _ _ _ => Iff.rfl
  }
  domainDecidable := fun _ => isTrue (by simp)

@[simp] theorem id_domainMark {X : Type uX} (B : ConcreteGuardAlgebra X) :
    (id B).domainMark = ⊤ := rfl

@[simp] theorem zeroExtended_id {X : Type uX} {𝕜 : Type uK} [Zero 𝕜]
    (B : ConcreteGuardAlgebra X) (f : X → 𝕜) :
    (id B).zeroExtended f = f := by
  funext x
  rw [(id B).zeroExtended_of_mem f x (by simp)]
  rfl

/-- Exact composite-domain membership characterization. -/
theorem mem_composite_domain_iff
    (A : MarkedAdmittedGuardMap Bsrc Bmid P)
    (_B : MarkedAdmittedGuardMap Bmid Btgt Q) (x : X) :
    x ∈ (((P.comp Q).domain : Bsrc) : Set X) ↔
      ∃ hx : x ∈ ((P.domain : Bsrc) : Set X),
        A.nativeMap ⟨x, hx⟩ ∈ ((Q.domain : Bmid) : Set Y) := by
  constructor
  · intro composite
    have first : x ∈ ((P.domain : Bsrc) : Set X) := (P.monotone le_top) composite
    exact ⟨first, (A.toAdmittedGuardMap.pull_exact Q.domain x first).1 composite⟩
  · rintro ⟨first, second⟩
    exact (A.toAdmittedGuardMap.pull_exact Q.domain x first).2 second

/-- Constructive decision procedure for the exact composite domain. -/
def compositeDomainDecidable
    (A : MarkedAdmittedGuardMap Bsrc Bmid P)
    (B : MarkedAdmittedGuardMap Bmid Btgt Q) (x : X) :
    Decidable (x ∈ (((P.comp Q).domain : Bsrc) : Set X)) := by
  cases A.domainDecidable x with
  | isFalse outside =>
      exact isFalse fun composite => outside ((P.monotone le_top) composite)
  | isTrue first =>
      cases B.domainDecidable (A.nativeMap ⟨x, first⟩) with
      | isFalse outside =>
          exact isFalse fun composite =>
            outside ((A.toAdmittedGuardMap.pull_exact Q.domain x first).1 composite)
      | isTrue second =>
          exact isTrue ((A.toAdmittedGuardMap.pull_exact Q.domain x first).2 second)

/-- Contravariant composition of marked admitted guard maps. -/
def comp (A : MarkedAdmittedGuardMap Bsrc Bmid P)
    (B : MarkedAdmittedGuardMap Bmid Btgt Q) :
    MarkedAdmittedGuardMap Bsrc Btgt (P.comp Q) where
  toAdmittedGuardMap := A.toAdmittedGuardMap.comp B.toAdmittedGuardMap
  domainDecidable := A.compositeDomainDecidable B

@[simp] theorem comp_domainMark (A : MarkedAdmittedGuardMap Bsrc Bmid P)
    (B : MarkedAdmittedGuardMap Bmid Btgt Q) :
    (A.comp B).domainMark = P Q.domain := rfl

theorem comp_domainMark_eq_inf (A : MarkedAdmittedGuardMap Bsrc Bmid P)
    (B : MarkedAdmittedGuardMap Bmid Btgt Q) :
    (A.comp B).domainMark = P.domain ⊓ P Q.domain :=
  P.comp_domain_eq_inf Q

/-- Zero-extended pullback composes contravariantly over the exact composite domain. -/
theorem zeroExtended_comp {𝕜 : Type uK} [Zero 𝕜]
    (A : MarkedAdmittedGuardMap Bsrc Bmid P)
    (B : MarkedAdmittedGuardMap Bmid Btgt Q) (f : Z → 𝕜) :
    (A.comp B).zeroExtended f = A.zeroExtended (B.zeroExtended f) := by
  funext x
  letI : Decidable (x ∈ ((P.domain : Bsrc) : Set X)) := A.domainDecidable x
  by_cases first : x ∈ ((P.domain : Bsrc) : Set X)
  · letI : Decidable (A.nativeMap ⟨x, first⟩ ∈ ((Q.domain : Bmid) : Set Y)) :=
      B.domainDecidable (A.nativeMap ⟨x, first⟩)
    by_cases second : A.nativeMap ⟨x, first⟩ ∈ ((Q.domain : Bmid) : Set Y)
    · have composite : x ∈ (((P.comp Q).domain : Bsrc) : Set X) :=
        (A.toAdmittedGuardMap.pull_exact Q.domain x first).2 second
      rw [(A.comp B).zeroExtended_of_mem f x composite,
        A.zeroExtended_of_mem (B.zeroExtended f) x first,
        B.zeroExtended_of_mem f (A.nativeMap ⟨x, first⟩) second]
      rfl
    · have notComposite : x ∉ (((P.comp Q).domain : Bsrc) : Set X) := fun composite =>
        second ((A.toAdmittedGuardMap.pull_exact Q.domain x first).1 composite)
      rw [(A.comp B).zeroExtended_of_not_mem f x notComposite,
        A.zeroExtended_of_mem (B.zeroExtended f) x first,
        B.zeroExtended_of_not_mem f (A.nativeMap ⟨x, first⟩) second]
  · have notComposite : x ∉ (((P.comp Q).domain : Bsrc) : Set X) := fun composite =>
      first ((P.monotone le_top) composite)
    rw [(A.comp B).zeroExtended_of_not_mem f x notComposite,
      A.zeroExtended_of_not_mem (B.zeroExtended f) x first]

end MarkedAdmittedGuardMap

end MarkedZeroExtension

/-! ## Section 4: Finite Boolean Atom Patching -/

section FiniteAtomPatching

universe uK uι uM uR

/-- A finite selected chart family covers every carrier point. -/
def GuardCover {K : Type uK} {ι : Type uι} [Fintype ι]
    (B : ConcreteGuardAlgebra K) (chart : ι → B) : Prop :=
  ∀ x : K, ∃ i : ι, x ∈ ((chart i : B) : Set K)

/-- Pointwise coverage is equivalent to equality of the finite chart join with `⊤`. -/
theorem guardCover_iff_finset_sup_eq_top {K : Type uK} {ι : Type uι} [Fintype ι]
    (B : ConcreteGuardAlgebra K) (chart : ι → B) :
    GuardCover B chart ↔ Finset.univ.sup chart = ⊤ := by
  constructor
  · intro cover
    apply le_antisymm le_top
    intro x _
    obtain ⟨i, hxi⟩ := cover x
    exact (mem_finset_sup_guard B Finset.univ chart x).2 ⟨i, Finset.mem_univ i, hxi⟩
  · intro joined x
    have hx : x ∈ (((Finset.univ.sup chart : B)) : Set K) := by rw [joined]; simp
    obtain ⟨i, _, hxi⟩ := (mem_finset_sup_guard B Finset.univ chart x).1 hx
    exact ⟨i, hxi⟩

/-- Exact pointwise action of Boolean guards as zero-outside masks. -/
structure BooleanMaskAction {K : Type uK} (B : ConcreteGuardAlgebra K)
    (M : Type uM) [Zero M] where
  mask : B → (K → M) → (K → M)
  on_guard : ∀ (U : B) (f : K → M) (x : K), x ∈ (U : Set K) → mask U f x = f x
  off_guard : ∀ (U : B) (f : K → M) (x : K), x ∉ (U : Set K) → mask U f x = 0

/-- Closure of an additive function class under every Boolean guard mask. -/
def MaskStable {K : Type uK} {B : ConcreteGuardAlgebra K} {M : Type uM} [AddCommMonoid M]
    (A : BooleanMaskAction B M) (C : AddSubmonoid (K → M)) : Prop :=
  ∀ (U : B) (f : K → M), f ∈ C → A.mask U f ∈ C

/-- Local admitted extension of `f` on every chart of a cover. -/
def LocallyExtendable {K : Type uK} {ι : Type uι} {B : ConcreteGuardAlgebra K}
    {M : Type uM} [AddCommMonoid M]
    (C : AddSubmonoid (K → M)) (chart : ι → B) (f : K → M) : Prop :=
  ∀ i : ι, ∃ g : K → M, g ∈ C ∧ Set.EqOn g f (chart i : Set K)

theorem mem_own_classCell {K : Type uK} (B : ConcreteGuardAlgebra K) [Finite B] (x : K) :
    x ∈ (classCell B (guardQuotientMap B x) : Set K) :=
  (mem_classCell_iff B (guardQuotientMap B x) x).2 rfl

theorem classCell_is_partition_atom {K : Type uK} (B : ConcreteGuardAlgebra K) [Finite B]
    (q : GuardQuotient B) : IsAtom (classCell B q) :=
  classCell_isAtom B q

theorem classCell_membership_unique {K : Type uK} (B : ConcreteGuardAlgebra K) [Finite B]
    {x : K} {q r : GuardQuotient B}
    (hxq : x ∈ (classCell B q : Set K)) (hxr : x ∈ (classCell B r : Set K)) :
    q = r :=
  ((mem_classCell_iff B q x).1 hxq).symm.trans ((mem_classCell_iff B r x).1 hxr)

theorem classCell_disjoint {K : Type uK} (B : ConcreteGuardAlgebra K) [Finite B]
    {q r : GuardQuotient B} (hqr : q ≠ r) :
    Disjoint (classCell B q) (classCell B r) := by
  rw [disjoint_iff]
  apply le_antisymm
  · intro x hx
    exact (hqr (classCell_membership_unique B hx.1 hx.2)).elim
  · exact bot_le

/-- Every canonical class cell is wholly contained in some chart of a pointwise cover. -/
theorem classCell_le_some_chart {K : Type uK} {ι : Type uι} [Fintype ι]
    (B : ConcreteGuardAlgebra K) [Finite B]
    (chart : ι → B) (cover : GuardCover B chart) (q : GuardQuotient B) :
    ∃ i : ι, classCell B q ≤ chart i := by
  obtain ⟨x, hxCell⟩ := classCell_nonempty B q
  obtain ⟨i, hxi⟩ := cover x
  refine ⟨i, ?_⟩
  intro y hyCell
  have hyClass : guardQuotientMap B y = q := (mem_classCell_iff B q y).1 hyCell
  have hxClass : guardQuotientMap B x = q := (mem_classCell_iff B q x).1 hxCell
  have profile : GuardRel B y x := Quotient.exact (hyClass.trans hxClass.symm)
  exact (profile (chart i)).2 hxi

/-- Explicit finite atom patching data over the canonical class-cell partition. -/
structure AtomPatchData {K : Type uK} {ι : Type uι} [Fintype ι]
    (B : ConcreteGuardAlgebra K) [Finite B]
    {M : Type uM} [AddCommMonoid M]
    (C : AddSubmonoid (K → M)) (chart : ι → B) (f : K → M) where
  selectedChart : GuardQuotient B → ι
  cell_le_chart : ∀ q : GuardQuotient B, classCell B q ≤ chart (selectedChart q)
  extension : GuardQuotient B → (K → M)
  extension_mem : ∀ q : GuardQuotient B, extension q ∈ C
  extension_agrees : ∀ q : GuardQuotient B,
    Set.EqOn (extension q) f (chart (selectedChart q) : Set K)

/-- Finite enumeration of the realized guard quotient. -/
@[reducible] def guardQuotientFintype {K : Type uK} (B : ConcreteGuardAlgebra K) [Finite B] :
    Fintype (GuardQuotient B) := by
  letI : Finite (GuardQuotient B) := (finite_guardAlgebra_iff_guardQuotient B).1 inferInstance
  exact Fintype.ofFinite _

/-- Explicit finite sum of masked extensions over canonical class cells. -/
def AtomPatchData.patchSum {K : Type uK} {ι : Type uι} [Fintype ι]
    {B : ConcreteGuardAlgebra K} [Finite B]
    {M : Type uM} [AddCommMonoid M]
    {C : AddSubmonoid (K → M)} {chart : ι → B} {f : K → M}
    (A : BooleanMaskAction B M) (D : AtomPatchData B C chart f) : K → M := by
  letI := guardQuotientFintype B
  exact ∑ q : GuardQuotient B, A.mask (classCell B q) (D.extension q)

theorem AtomPatchData.patchSum_mem {K : Type uK} {ι : Type uι} [Fintype ι]
    {B : ConcreteGuardAlgebra K} [Finite B]
    {M : Type uM} [AddCommMonoid M]
    {C : AddSubmonoid (K → M)} {chart : ι → B} {f : K → M}
    (A : BooleanMaskAction B M) (stable : MaskStable A C)
    (D : AtomPatchData B C chart f) :
    D.patchSum A ∈ C := by
  classical
  letI := guardQuotientFintype B
  change (∑ q : GuardQuotient B, A.mask (classCell B q) (D.extension q)) ∈ C
  exact C.sum_mem fun q _ => stable (classCell B q) (D.extension q) (D.extension_mem q)

theorem AtomPatchData.patchSum_eq {K : Type uK} {ι : Type uι} [Fintype ι]
    {B : ConcreteGuardAlgebra K} [Finite B]
    {M : Type uM} [AddCommMonoid M]
    {C : AddSubmonoid (K → M)} {chart : ι → B} {f : K → M}
    (A : BooleanMaskAction B M) (D : AtomPatchData B C chart f) :
    D.patchSum A = f := by
  classical
  letI := guardQuotientFintype B
  funext x
  change (∑ q : GuardQuotient B, A.mask (classCell B q) (D.extension q)) x = f x
  rw [Finset.sum_apply]
  let qx : GuardQuotient B := guardQuotientMap B x
  rw [Finset.sum_eq_single qx]
  · have hxCell : x ∈ (classCell B qx : Set K) := mem_own_classCell B x
    rw [A.on_guard (classCell B qx) (D.extension qx) x hxCell]
    exact D.extension_agrees qx (D.cell_le_chart qx hxCell)
  · intro q _ hq
    apply A.off_guard
    intro hxq
    exact hq ((mem_classCell_iff B q x).1 hxq).symm
  · simp

theorem exists_atomPatchData {K : Type uK} {ι : Type uι} [Fintype ι]
    (B : ConcreteGuardAlgebra K) [Finite B]
    {M : Type uM} [AddCommMonoid M]
    (C : AddSubmonoid (K → M)) (chart : ι → B) (cover : GuardCover B chart)
    (f : K → M) (hLocal : LocallyExtendable C chart f) :
    Nonempty (AtomPatchData B C chart f) := by
  classical
  let selectedChart : GuardQuotient B → ι :=
    fun q => Classical.choose (classCell_le_some_chart B chart cover q)
  have selectedChart_spec : ∀ q : GuardQuotient B, classCell B q ≤ chart (selectedChart q) :=
    fun q => Classical.choose_spec (classCell_le_some_chart B chart cover q)
  let selectedExtension : GuardQuotient B → (K → M) :=
    fun q => Classical.choose (hLocal (selectedChart q))
  have selectedExtension_spec : ∀ q : GuardQuotient B,
      selectedExtension q ∈ C ∧ Set.EqOn (selectedExtension q) f (chart (selectedChart q) : Set K) :=
    fun q => Classical.choose_spec (hLocal (selectedChart q))
  exact ⟨{
    selectedChart := selectedChart
    cell_le_chart := selectedChart_spec
    extension := selectedExtension
    extension_mem := fun q => (selectedExtension_spec q).1
    extension_agrees := fun q => (selectedExtension_spec q).2
  }⟩

/-- Exact local-to-global membership equalizer for any mask-stable additive function class. -/
theorem mem_iff_locallyExtendable {K : Type uK} {ι : Type uι} [Fintype ι]
    (B : ConcreteGuardAlgebra K) [Finite B]
    {M : Type uM} [AddCommMonoid M]
    (A : BooleanMaskAction B M) (C : AddSubmonoid (K → M))
    (stable : MaskStable A C) (chart : ι → B) (cover : GuardCover B chart)
    (f : K → M) :
    f ∈ C ↔ LocallyExtendable C chart f := by
  constructor
  · intro hf i
    exact ⟨f, hf, fun _ _ => rfl⟩
  · intro hLocal
    obtain ⟨D⟩ := exists_atomPatchData B C chart cover f hLocal
    have sum_mem : D.patchSum A ∈ C := D.patchSum_mem A stable
    rw [D.patchSum_eq A] at sum_mem
    exact sum_mem

theorem eq_of_eqOn_cover {K : Type uK} {ι : Type uι} [Fintype ι]
    (B : ConcreteGuardAlgebra K) (chart : ι → B) (cover : GuardCover B chart)
    {M : Type uM} {f g : K → M}
    (localEquality : ∀ i : ι, Set.EqOn f g (chart i : Set K)) :
    f = g := by
  funext x
  obtain ⟨i, hxi⟩ := cover x
  exact localEquality i hxi

theorem unique_global_of_local_restrictions {K : Type uK} {ι : Type uι} [Fintype ι]
    (B : ConcreteGuardAlgebra K) (chart : ι → B) (cover : GuardCover B chart)
    {M : Type uM} (localValue : ι → K → M) (f g : K → M)
    (hf : ∀ i : ι, Set.EqOn f (localValue i) (chart i : Set K))
    (hg : ∀ i : ι, Set.EqOn g (localValue i) (chart i : Set K)) :
    f = g := by
  apply eq_of_eqOn_cover B chart cover
  intro i x hxi
  exact (hf i hxi).trans (hg i hxi).symm

/-- Exact finite atom patching for a mask-stable function subalgebra. -/
theorem subalgebra_mem_iff_locallyExtendable {K : Type uK} {ι : Type uι} [Fintype ι]
    (B : ConcreteGuardAlgebra K) [Finite B]
    {R : Type uR} [CommSemiring R]
    (A : BooleanMaskAction B R) (S : Subalgebra R (K → R))
    (stable : ∀ (U : B) (f : K → R), f ∈ S → A.mask U f ∈ S)
    (chart : ι → B) (cover : GuardCover B chart) (f : K → R) :
    f ∈ S ↔ ∀ i : ι, ∃ g : K → R, g ∈ S ∧ Set.EqOn g f (chart i : Set K) :=
  mem_iff_locallyExtendable B A S.toSubsemiring.toAddSubmonoid stable chart cover f

/-- Exact finite atom patching for a mask-stable function submodule. -/
theorem submodule_mem_iff_locallyExtendable {K : Type uK} {ι : Type uι} [Fintype ι]
    (B : ConcreteGuardAlgebra K) [Finite B]
    {R : Type uR} {M : Type uM} [Semiring R] [AddCommMonoid M] [Module R M]
    (A : BooleanMaskAction B M) (N : Submodule R (K → M))
    (stable : ∀ (U : B) (f : K → M), f ∈ N → A.mask U f ∈ N)
    (chart : ι → B) (cover : GuardCover B chart) (f : K → M) :
    f ∈ N ↔ ∀ i : ι, ∃ g : K → M, g ∈ N ∧ Set.EqOn g f (chart i : Set K) :=
  mem_iff_locallyExtendable B A N.toAddSubmonoid stable chart cover f

end FiniteAtomPatching

/-! ## Section 5: Independent Finite-Clopen Flag Descent -/

section FiniteFlagDescent

universe uK uI uR uM

/-- Locally descended subalgebra datum relative to one global mask-stable subalgebra. -/
structure SubalgebraDatum
    {K : Type uK} {I : Type uI} [Fintype I]
    (B : ConcreteGuardAlgebra K) [Finite B] (chart : I → B)
    {R : Type uR} [CommSemiring R] (mask : BooleanMaskAction B R) where
  globalFlag : Subalgebra R (K → R)
  localFlag : Subalgebra R (K → R)
  cover : GuardCover B chart
  global_mask_stable : ∀ (U : B) (f : K → R), f ∈ globalFlag → mask.mask U f ∈ globalFlag
  local_mem_iff : ∀ f : K → R,
    f ∈ localFlag ↔ ∀ i : I, ∃ g : K → R, g ∈ globalFlag ∧ Set.EqOn g f (chart i : Set K)

namespace SubalgebraDatum

variable {K : Type uK} {I : Type uI} [Fintype I]
  {B : ConcreteGuardAlgebra K} [Finite B] {chart : I → B}
  {R : Type uR} [CommSemiring R] {mask : BooleanMaskAction B R}
  (D : SubalgebraDatum B chart mask)

theorem local_eq_global : D.localFlag = D.globalFlag := by
  ext f
  rw [D.local_mem_iff]
  exact (subalgebra_mem_iff_locallyExtendable B mask D.globalFlag D.global_mask_stable
    chart D.cover f).symm

def localEquivGlobal : D.localFlag ≃ₐ[R] D.globalFlag :=
  Subalgebra.equivOfEq D.localFlag D.globalFlag D.local_eq_global

@[simp] theorem localEquivGlobal_apply (f : D.localFlag) :
    (D.localEquivGlobal f : K → R) = f.1 := rfl

theorem localEquivGlobal_bijective : Function.Bijective D.localEquivGlobal :=
  D.localEquivGlobal.bijective

end SubalgebraDatum

/-- Locally descended submodule datum relative to one global mask-stable submodule. -/
structure SubmoduleDatum
    {K : Type uK} {I : Type uI} [Fintype I]
    (B : ConcreteGuardAlgebra K) [Finite B] (chart : I → B)
    {R : Type uR} {M : Type uM} [Semiring R] [AddCommMonoid M] [Module R M]
    (mask : BooleanMaskAction B M) where
  globalFlag : Submodule R (K → M)
  localFlag : Submodule R (K → M)
  cover : GuardCover B chart
  global_mask_stable : ∀ (U : B) (f : K → M), f ∈ globalFlag → mask.mask U f ∈ globalFlag
  local_mem_iff : ∀ f : K → M,
    f ∈ localFlag ↔ ∀ i : I, ∃ g : K → M, g ∈ globalFlag ∧ Set.EqOn g f (chart i : Set K)

namespace SubmoduleDatum

variable {K : Type uK} {I : Type uI} [Fintype I]
  {B : ConcreteGuardAlgebra K} [Finite B] {chart : I → B}
  {R : Type uR} {M : Type uM} [Semiring R] [AddCommMonoid M] [Module R M]
  {mask : BooleanMaskAction B M}
  (D : SubmoduleDatum (R := R) (M := M) B chart mask)

theorem local_eq_global : D.localFlag = D.globalFlag := by
  ext f
  rw [D.local_mem_iff]
  exact (submodule_mem_iff_locallyExtendable B mask D.globalFlag D.global_mask_stable
    chart D.cover f).symm

def localEquivGlobal : D.localFlag ≃ₗ[R] D.globalFlag :=
  LinearEquiv.ofEq D.localFlag D.globalFlag D.local_eq_global

@[simp] theorem localEquivGlobal_apply (f : D.localFlag) :
    (D.localEquivGlobal f : K → M) = f.1 := rfl

theorem localEquivGlobal_bijective : Function.Bijective D.localEquivGlobal :=
  D.localEquivGlobal.bijective

end SubmoduleDatum

/-- Three independently certified subalgebra flags (behavioral, formula, base). -/
structure MarkedAlgebraFlags
    {K : Type uK} {I : Type uI} [Fintype I]
    (B : ConcreteGuardAlgebra K) [Finite B] (chart : I → B)
    {R : Type uR} [CommSemiring R] (mask : BooleanMaskAction B R) where
  behavioral : SubalgebraDatum B chart mask
  formula : SubalgebraDatum B chart mask
  base : SubalgebraDatum B chart mask

theorem MarkedAlgebraFlags.all_exact
    {K : Type uK} {I : Type uI} [Fintype I]
    {B : ConcreteGuardAlgebra K} [Finite B] {chart : I → B}
    {R : Type uR} [CommSemiring R] {mask : BooleanMaskAction B R}
    (D : MarkedAlgebraFlags B chart mask) :
    D.behavioral.localFlag = D.behavioral.globalFlag ∧
      D.formula.localFlag = D.formula.globalFlag ∧
      D.base.localFlag = D.base.globalFlag :=
  ⟨D.behavioral.local_eq_global, D.formula.local_eq_global, D.base.local_eq_global⟩

/-- Three independently certified submodule flags (observation, selected, future). -/
structure PointedModuleFlags
    {K : Type uK} {I : Type uI} [Fintype I]
    (B : ConcreteGuardAlgebra K) [Finite B] (chart : I → B)
    {R : Type uR} {M : Type uM} [Semiring R] [AddCommMonoid M] [Module R M]
    (mask : BooleanMaskAction B M) where
  observation : SubmoduleDatum (R := R) (M := M) B chart mask
  selected : SubmoduleDatum (R := R) (M := M) B chart mask
  future : SubmoduleDatum (R := R) (M := M) B chart mask

theorem PointedModuleFlags.all_exact
    {K : Type uK} {I : Type uI} [Fintype I]
    {B : ConcreteGuardAlgebra K} [Finite B] {chart : I → B}
    {R : Type uR} {M : Type uM} [Semiring R] [AddCommMonoid M] [Module R M]
    {mask : BooleanMaskAction B M}
    (D : PointedModuleFlags (R := R) (M := M) B chart mask) :
    D.observation.localFlag = D.observation.globalFlag ∧
      D.selected.localFlag = D.selected.globalFlag ∧
      D.future.localFlag = D.future.globalFlag :=
  ⟨D.observation.local_eq_global, D.selected.local_eq_global, D.future.local_eq_global⟩

end FiniteFlagDescent

/-! ## Section 6: Strict-Atlas State Closure/Descent Interchange -/

section FiniteStateInterchange

universe uR uI

/-- Representative-preserving quotient map induced by a setoid refinement `S ≤ T`. -/
abbrev quotientMap {R : Type uR} {S T : Setoid R} (h : S ≤ T) :
    Quotient S → Quotient T :=
  Setoid.map_of_le h

@[simp]
theorem quotientMap_mk {R : Type uR} {S T : Setoid R} (h : S ≤ T) (x : R) :
    quotientMap h (Quotient.mk S x) = Quotient.mk T x :=
  rfl

/-- A representative-preserving map between quotients exists iff `S ≤ T`. -/
theorem exists_representativePreserving_iff_le {R : Type uR} (S T : Setoid R) :
    (∃ f : Quotient S → Quotient T, ∀ x : R, f (Quotient.mk S x) = Quotient.mk T x) ↔
      S ≤ T := by
  constructor
  · rintro ⟨f, hf⟩ x y hxy
    apply (Quotient.eq).1
    rw [← hf x, ← hf y]
    exact congrArg f ((Quotient.eq).2 hxy)
  · intro h
    exact ⟨quotientMap h, fun _ => rfl⟩

theorem quotientMap_surjective {R : Type uR} {S T : Setoid R} (h : S ≤ T) :
    Surjective (quotientMap h) := by
  intro q
  induction q using Quotient.inductionOn with
  | _ x => exact ⟨Quotient.mk S x, rfl⟩

theorem quotientMap_injective_iff {R : Type uR} {S T : Setoid R} (h : S ≤ T) :
    Injective (quotientMap h) ↔ T ≤ S := by
  constructor
  · intro hinj x y hxy
    apply (Quotient.eq).1
    apply hinj
    exact (Quotient.eq).2 hxy
  · intro hrev q q' heq
    induction q using Quotient.inductionOn with
    | _ x =>
        induction q' using Quotient.inductionOn with
        | _ y =>
            apply (Quotient.eq).2
            exact hrev ((Quotient.eq).1 heq)

theorem quotientMap_bijective_iff {R : Type uR} {S T : Setoid R} (h : S ≤ T) :
    Bijective (quotientMap h) ↔ S = T := by
  constructor
  · intro hb
    exact le_antisymm h ((quotientMap_injective_iff h).1 hb.1)
  · intro heq
    subst T
    exact ⟨(quotientMap_injective_iff le_rfl).2 le_rfl, quotientMap_surjective le_rfl⟩

theorem exists_bijective_representativePreserving_iff_eq {R : Type uR} (S T : Setoid R) :
    (∃ f : Quotient S → Quotient T,
        (∀ x : R, f (Quotient.mk S x) = Quotient.mk T x) ∧ Bijective f) ↔
      S = T := by
  constructor
  · rintro ⟨f, hf, hinj, _⟩
    apply Setoid.ext
    intro x y
    constructor
    · intro hxy
      apply (Quotient.eq).1
      rw [← hf x, ← hf y]
      exact congrArg f ((Quotient.eq).2 hxy)
    · intro hxy
      apply (Quotient.eq).1
      apply hinj
      rw [hf x, hf y]
      exact (Quotient.eq).2 hxy
  · rintro rfl
    exact ⟨id, fun _ => rfl, bijective_id⟩

/-- Literal charts jointly cover the carrier `R`. -/
def JointCover {R : Type uR} {I : Type uI} (chart : I → Set R) : Prop :=
  ∀ x : R, ∃ i : I, x ∈ chart i

/-- Authored chart setoids agree on every literal overlap. -/
def AuthoredOverlapCompatible {R : Type uR} {I : Type uI}
    (chart : I → Set R) (authored : (i : I) → Setoid (chart i)) : Prop :=
  ∀ (i j : I) (x y : R)
    (hxi : x ∈ chart i) (hyi : y ∈ chart i)
    (hxj : x ∈ chart j) (hyj : y ∈ chart j),
    authored i ⟨x, hxi⟩ ⟨y, hyi⟩ ↔ authored j ⟨x, hxj⟩ ⟨y, hyj⟩

/-- A strict state atlas on carrier `R` with literal charts, global setoid, authored chart
setoids, overlap compatibility, and restriction soundness. -/
structure StrictStateAtlas (R : Type uR) (I : Type uI) where
  chart : I → Set R
  global : Setoid R
  authored : (i : I) → Setoid (chart i)
  cover : JointCover chart
  overlapCompatible : AuthoredOverlapCompatible chart authored
  restrictionSound : ∀ (i : I) ⦃x y : chart i⦄, global x.1 y.1 → authored i x y

namespace StrictStateAtlas

variable {R : Type uR} {I : Type uI} (P : StrictStateAtlas R I)

/-- Actual restriction of the global setoid to chart `i`. -/
def actual (i : I) : Setoid (P.chart i) :=
  Setoid.comap (fun x : P.chart i => x.1) P.global

theorem actual_le_local (i : I) : P.actual i ≤ P.authored i :=
  fun _ _ h => P.restrictionSound i h

/-- Push a family of chart relations to the carrier `R`. -/
def Push (L : (i : I) → Setoid (P.chart i)) (x y : R) : Prop :=
  ∃ (i : I) (a b : P.chart i), L i a b ∧ a.1 = x ∧ b.1 = y

/-- Equivalence closure on `R` of pushed chart relations. -/
def Gen (L : (i : I) → Setoid (P.chart i)) : Setoid R :=
  Relation.EqvGen.setoid (P.Push L)

/-- Global equivalence generated by actual chart restrictions. -/
def actualGenerated : Setoid R := P.Gen P.actual

/-- Global equivalence generated by authored chart setoids. -/
def authoredGenerated : Setoid R := P.Gen P.authored

theorem push_mono {L M : (i : I) → Setoid (P.chart i)} (h : ∀ i, L i ≤ M i) :
    P.Push L ≤ P.Push M := by
  intro x y hxy
  rcases hxy with ⟨i, a, b, hab, ha, hb⟩
  exact ⟨i, a, b, h i hab, ha, hb⟩

theorem gen_mono {L M : (i : I) → Setoid (P.chart i)} (h : ∀ i, L i ≤ M i) :
    P.Gen L ≤ P.Gen M :=
  Relation.EqvGen.mono (P.push_mono h)

theorem gen_le_of_push_le {L : (i : I) → Setoid (P.chart i)} {T : Setoid R}
    (h : P.Push L ≤ T.r) : P.Gen L ≤ T := by
  intro x y hxy
  induction hxy with
  | rel x y hxy => exact h x y hxy
  | refl x => exact T.refl x
  | symm _ _ _ ih => exact T.symm ih
  | trans _ _ _ _ _ hxy hyz => exact T.trans hxy hyz

theorem actualGenerated_le_authoredGenerated : P.actualGenerated ≤ P.authoredGenerated :=
  P.gen_mono P.actual_le_local

theorem actualGenerated_le_global : P.actualGenerated ≤ P.global := by
  apply P.gen_le_of_push_le
  intro x y hxy
  rcases hxy with ⟨i, a, b, hab, rfl, rfl⟩
  exact hab

/-- Representative-preserving chart comparison `Rᵢ/actualᵢ → Rᵢ/authoredᵢ`. -/
def chartMap (i : I) : Quotient (P.actual i) → Quotient (P.authored i) :=
  quotientMap (P.actual_le_local i)

@[simp] theorem chartMap_mk (i : I) (x : P.chart i) :
    P.chartMap i (Quotient.mk (P.actual i) x) = Quotient.mk (P.authored i) x := rfl

theorem chartMap_injective_iff (i : I) :
    Injective (P.chartMap i) ↔ P.actual i = P.authored i := by
  change Injective (quotientMap (P.actual_le_local i)) ↔ _
  rw [quotientMap_injective_iff]
  exact ⟨fun h => le_antisymm (P.actual_le_local i) h, fun h => h ▸ le_rfl⟩

theorem chartMap_bijective_iff (i : I) :
    Bijective (P.chartMap i) ↔ P.actual i = P.authored i :=
  quotientMap_bijective_iff (P.actual_le_local i)

/-- Exact local recovery on every chart. -/
def LocalRecovery : Prop :=
  ∀ i : I, P.actual i = P.authored i

theorem all_chartMaps_bijective_iff :
    (∀ i : I, Bijective (P.chartMap i)) ↔ P.LocalRecovery := by
  simp only [LocalRecovery, P.chartMap_bijective_iff]

/-- Left span leg `R/actualGenerated → R/authoredGenerated`. -/
def localLeg : Quotient P.actualGenerated → Quotient P.authoredGenerated :=
  quotientMap P.actualGenerated_le_authoredGenerated

/-- Right span leg `R/actualGenerated → R/global`. -/
def effectivityLeg : Quotient P.actualGenerated → Quotient P.global :=
  quotientMap P.actualGenerated_le_global

@[simp] theorem localLeg_mk (x : R) :
    P.localLeg (Quotient.mk P.actualGenerated x) = Quotient.mk P.authoredGenerated x := rfl

@[simp] theorem effectivityLeg_mk (x : R) :
    P.effectivityLeg (Quotient.mk P.actualGenerated x) = Quotient.mk P.global x := rfl

theorem localLeg_surjective : Surjective P.localLeg :=
  quotientMap_surjective P.actualGenerated_le_authoredGenerated

theorem effectivityLeg_surjective : Surjective P.effectivityLeg :=
  quotientMap_surjective P.actualGenerated_le_global

/-- Exactness of the canonical two-leg state-comparison span. -/
def ExactStateSpan : Prop :=
  Bijective P.localLeg ∧ Bijective P.effectivityLeg

/-- Quotient effectivity: actual chart restrictions generate the global setoid. -/
def QuotientEffective : Prop :=
  P.actualGenerated = P.global

theorem localLeg_bijective_iff :
    Bijective P.localLeg ↔ P.actualGenerated = P.authoredGenerated :=
  quotientMap_bijective_iff P.actualGenerated_le_authoredGenerated

theorem effectivityLeg_bijective_iff :
    Bijective P.effectivityLeg ↔ P.QuotientEffective :=
  quotientMap_bijective_iff P.actualGenerated_le_global

theorem local_edge_le_authoredGenerated (i : I) {a b : P.chart i} (hab : P.authored i a b) :
    P.authoredGenerated a.1 b.1 :=
  Relation.EqvGen.rel _ _ ⟨i, a, b, hab, rfl, rfl⟩

/-- Equality `actualGenerated = authoredGenerated` retains all chartwise recovery information. -/
theorem localRecovery_of_generated_eq (hAB : P.actualGenerated = P.authoredGenerated) :
    P.LocalRecovery := by
  intro i
  apply le_antisymm (P.actual_le_local i)
  intro a b hab
  change P.global a.1 b.1
  apply P.actualGenerated_le_global
  rw [hAB]
  exact P.local_edge_le_authoredGenerated i hab

theorem generated_eq_of_localRecovery (hLR : P.LocalRecovery) :
    P.actualGenerated = P.authoredGenerated := by
  apply le_antisymm P.actualGenerated_le_authoredGenerated
  apply P.gen_mono
  intro i
  rw [← hLR i]

theorem generated_eq_iff_localRecovery :
    P.actualGenerated = P.authoredGenerated ↔ P.LocalRecovery :=
  ⟨P.localRecovery_of_generated_eq, P.generated_eq_of_localRecovery⟩

theorem localLeg_bijective_iff_localRecovery :
    Bijective P.localLeg ↔ P.LocalRecovery := by
  rw [P.localLeg_bijective_iff, P.generated_eq_iff_localRecovery]

/-- The canonical state span is exact iff local recovery and quotient effectivity both hold. -/
theorem exactStateSpan_iff :
    P.ExactStateSpan ↔ P.LocalRecovery ∧ P.QuotientEffective := by
  rw [ExactStateSpan, P.localLeg_bijective_iff_localRecovery, P.effectivityLeg_bijective_iff]

theorem authoredGenerated_eq_global (hLR : P.LocalRecovery) (hQE : P.QuotientEffective) :
    P.authoredGenerated = P.global :=
  (P.generated_eq_of_localRecovery hLR).symm.trans hQE

theorem exists_globalToAuthored_iff :
    (∃ f : Quotient P.global → Quotient P.authoredGenerated,
        ∀ x : R, f (Quotient.mk P.global x) = Quotient.mk P.authoredGenerated x) ↔
      P.global ≤ P.authoredGenerated :=
  exists_representativePreserving_iff_le P.global P.authoredGenerated

theorem exists_authoredToGlobal_iff :
    (∃ f : Quotient P.authoredGenerated → Quotient P.global,
        ∀ x : R, f (Quotient.mk P.authoredGenerated x) = Quotient.mk P.global x) ↔
      P.authoredGenerated ≤ P.global :=
  exists_representativePreserving_iff_le P.authoredGenerated P.global

def globalToAuthored (hQE : P.QuotientEffective) :
    Quotient P.global → Quotient P.authoredGenerated :=
  quotientMap (hQE ▸ P.actualGenerated_le_authoredGenerated)

def authoredToGlobal (hLR : P.LocalRecovery) :
    Quotient P.authoredGenerated → Quotient P.global :=
  quotientMap ((P.generated_eq_of_localRecovery hLR).symm ▸ P.actualGenerated_le_global)

@[simp] theorem globalToAuthored_mk (hQE : P.QuotientEffective) (x : R) :
    P.globalToAuthored hQE (Quotient.mk P.global x) = Quotient.mk P.authoredGenerated x := rfl

@[simp] theorem authoredToGlobal_mk (hLR : P.LocalRecovery) (x : R) :
    P.authoredToGlobal hLR (Quotient.mk P.authoredGenerated x) = Quotient.mk P.global x := rfl

theorem globalToAuthored_injective_iff (hQE : P.QuotientEffective) :
    Injective (P.globalToAuthored hQE) ↔ P.LocalRecovery := by
  change Injective (quotientMap _) ↔ _
  rw [quotientMap_injective_iff]
  constructor
  · intro hBG
    apply P.localRecovery_of_generated_eq
    apply le_antisymm P.actualGenerated_le_authoredGenerated
    rw [hQE]
    exact hBG
  · intro hLR
    rw [← P.generated_eq_of_localRecovery hLR, hQE]

theorem authoredToGlobal_injective_iff (hLR : P.LocalRecovery) :
    Injective (P.authoredToGlobal hLR) ↔ P.QuotientEffective := by
  change Injective (quotientMap _) ↔ _
  rw [quotientMap_injective_iff]
  constructor
  · intro hGB
    apply le_antisymm P.actualGenerated_le_global
    rw [P.generated_eq_of_localRecovery hLR]
    exact hGB
  · intro hQE
    rw [← P.generated_eq_of_localRecovery hLR, hQE]

theorem exists_bijective_globalToAuthored_iff :
    (∃ f : Quotient P.global → Quotient P.authoredGenerated,
        (∀ x : R, f (Quotient.mk P.global x) = Quotient.mk P.authoredGenerated x) ∧
        Bijective f) ↔
      P.LocalRecovery ∧ P.QuotientEffective := by
  rw [exists_bijective_representativePreserving_iff_eq]
  constructor
  · intro hGB
    have hBG : P.authoredGenerated ≤ P.global := by rw [hGB]
    have hLR : P.LocalRecovery := by
      intro i
      apply le_antisymm (P.actual_le_local i)
      intro a b hab
      change P.global a.1 b.1
      exact hBG (P.local_edge_le_authoredGenerated i hab)
    refine ⟨hLR, ?_⟩
    exact (P.generated_eq_of_localRecovery hLR).trans hGB.symm
  · rintro ⟨hLR, hQE⟩
    exact (P.authoredGenerated_eq_global hLR hQE).symm

/-- Canonical representative-preserving equivalence between endpoint quotients under exactness. -/
def exactEndpointEquiv (hLR : P.LocalRecovery) (hQE : P.QuotientEffective) :
    Quotient P.global ≃ Quotient P.authoredGenerated where
  toFun := P.globalToAuthored hQE
  invFun := P.authoredToGlobal hLR
  left_inv := fun q => by induction q using Quotient.inductionOn with | _ _ => rfl
  right_inv := fun q => by induction q using Quotient.inductionOn with | _ _ => rfl

@[simp] theorem exactEndpointEquiv_mk (hLR : P.LocalRecovery) (hQE : P.QuotientEffective) (x : R) :
    P.exactEndpointEquiv hLR hQE (Quotient.mk P.global x) =
      Quotient.mk P.authoredGenerated x := rfl

end StrictStateAtlas

end FiniteStateInterchange

end StandaloneProofs.SheafDescentAndTopology.FiniteBooleanFrameAndClopenInterchangeDescent
