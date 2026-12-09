import Mathlib

/-!
# Finite Čech Effective Descent, Nonabelian Section Classification, Cellular Sheaf Hodge Theory & Gluing Obstruction Spine

Self-contained Lean 4 (`import Mathlib` only, `0 sorry`, standard axioms
`[Classical.choice, Quot.sound, propext]`) formalization uniting four foundational pillars of
sheaf descent and gluing obstruction theory:

1. **Part I — Groupoid-Valued Pseudofunctor Transport, Strict Common-Base Čech Descent & Constructive Gluing:**
   - Contravariant groupoid-valued pseudofunctors `NormalizedGroupoidTransport B` retaining authored
     unitor and compositor cells, cartesian sections `CartesianSectionGroupoid E`, and canonical
     pullback restriction `cartesianSectionRestriction`.
   - Full all-degree Čech nerve `cechNerve q` of a selected finite effective cover
     `SelectedFiniteEffectiveCover q`, strict common-base concrete degrees `ConcreteCechDegree q n`
     with universal comparison functors `toLiteralFunctor` / `fromLiteralFunctor`, and low-degree
     projection/diagonal/triple-face calculus (`concretePairLeft`, `concretePairRight`,
     `concreteDiagonal`, `concreteTripleFace01`, `concreteTripleFace12`, `concreteTripleFace02`).
   - Strict common-base descent groupoid `ConcreteCechDescentGroupoid q E` (`Category`, `Groupoid`),
     canonical global-to-Čech restriction `concreteCechRestrictionFunctor`, provenance-locked
     `CanonicalCechRestrictionData` (`restrictionFunctor_comp_upstairs`,
     `restrictionFunctor_overlapComponent`), and constructive gluing `gluedSection` establishing the
     full categorical equivalence `concreteCechRestrictionEquivalence` (`faithful`, `full`, `essSurj`).

2. **Part II — Nonabelian Residual Classification & Complete Section-Fiber Classification:**
   - Representative-free compatible `π₀`-sections (`CompatibleComponent`), representative-level
     presentations (`ComponentPresentation`), factor sets (`factorSet`), identity normalization,
     and the exact component-indexed obstruction ledger (`coherentSelector_iff_exists_neutral`,
     `no_coherentSelector_iff_all_components_obstructed`).
   - Noncommutative comparison gauging (`gauged`, `factorSet_gauged`, `gauge_yields_normalized_neutral_iff`)
     and representative transport (`changeRepresentatives`, `factorSet_changeRepresentatives`).
   - Category-indexed twisting construction classifying coherent comparison choices modulo objectwise
     gauge equivalence as normalized nonabelian crossed 1-cocycles (`coherent_iff_crossed`,
     `coherent_iff_crossed_ratio`, `ratioEquiv`, `classesEquiv`, `rebase`, `rebase_trans`,
     `equal_classes_iff_section_arrow`), extended to all cartesian sections over a compatible
     component (`represent_section`, `classMap_bijective`, `sectionClassesEquivCrossed`).

3. **Part III — Linear-Restriction Cellular Sheaf Hodge Theory & Incremental Edit Rank-Change Law:**
   - Finite-dimensional real linear-restriction cellular sheaves `CellularSheaf G` on directed
     multigraphs (`C0`, `C1`, `δ0`, `H0`, `H1`, `mem_H0_iff_agree`, constant-stalk specialization
     `constantSheaf_δ0_eq_d0`).
   - Adjoint codifferential `δ0Adjoint`, positive semidefinite sheaf Laplacian `sheafLaplacian`
     (`ker_sheafLaplacian_eq_H0`, `sheafLaplacian_psd`), orthogonal Hodge decomposition
     (`harmonic1_eq_range_ortho`, `sheaf_hodge_decomposition`, `sheaf_hodge_min_l2`), canonical
     Hodge isomorphism `harmonic1_equiv_H1`, and Euler–Poincaré identity `sheaf_euler_poincare`.
   - Linear rank-subadditivity perturbation inequalities (`linear_rank_change_le`,
     `linear_cokernel_rank_change_le`, `linear_kernel_rank_change_le`) yielding exact incremental
     `H¹`/`H⁰` edit bounds (`sheaf_H1_rank_change_bound`, `sheaf_H0_rank_change_bound`,
     `sheaf_rank1_edit_bound`, `obstruction_survives_low_rank_edit`).

4. **Part IV — Gluing Obstruction Spine (Dynamical Refinement Towers, Sharp `L∞` Cycle Floors,
   Hypercube 2-Face Curl & Finite-Cover Abelian Čech Gluing):**
   - Finite refinement towers `RefinementTower P U`, cofinal-summit saturation basis
     (`cofinal_summit_saturation_basis`), terminal-spine collapse on finite chains
     (`terminal_spine_iff`), Moore-horizon stabilization for finite deterministic systems
     (`finite_carrier_moore_bound`, `dynamicalTower_moore_summit_iff`,
     `dynamicalTower_moore_terminal_spine`), and non-vacuity witness (`dynamicalTower_bc_nontrivial`).
   - Sharp `L∞` worst-edge impossibility floor dual to the `L²` cycle-resistance bound
     (`cycle_residue_linf_lower`) with exact simultaneous attainment on any simple `n`-cycle
     (`simple_cycle_linf_attainment`).
   - Hypercube 2-face additive-vs-mixed interaction curl (`twoFace_restoration_additive`,
     `twoFace_content_residue_eq_mixed`, `twoFace_content_exact_iff_mixed_zero`,
     `twoFace_l2_and_linf_obstruction`).
   - Finite-cover real Čech 1-cocycle gluing biconditional (`cech_1cocycle_gluing_iff`) and coupled
     `L²` + `L∞` quantitative obstruction floors (`cech_1cocycle_obstruction_bounds`).

## Prior Art & Attribution
- **Finite Čech Effective Descent & Constructive Gluing:**
  - Alexander Grothendieck (1959–1960), *"Technique de descente et théorèmes d'existence en
    géométrie algébrique. I. Généralités. Descente par morphismes fidèlement plats"*, Séminaire
    Bourbaki Exposé 190 — categorical descent data, triple-overlap cocycle condition, and effective
    descent equivalences.
  - Angelo Vistoli (2005), *"Notes on Grothendieck topologies, fibered categories and descent
    theory"*, in *Fundamental Algebraic Geometry: Grothendieck's FGA Explained*, AMS Mathematical
    Surveys and Monographs 123 — fibered/groupoid descent and Čech gluing.
- **Nonabelian Crossed-Cocycle Twisting & Section Classification:**
  - Jean-Pierre Serre, *Galois Cohomology* (I, §5.3) — nonabelian `H¹` twisting by a coherent
    base cocycle and rebasing bijections across twisted coefficient systems.
- **Cellular Sheaf Hodge Theory & Weighted Graph Hodge Decomposition:**
  - Beno Eckmann (1944), *"Harmonische Funktionen und Randwertaufgaben in einem Komplex"*,
    *Commentarii Mathematici Helvetici* 17, pp. 240–255 — combinatorial Hodge theory.
  - Xiaoye Jiang, Lek-Heng Lim, Yuan Yao, and Yinyu Ye (2011), *"Statistical ranking and
    combinatorial Hodge theory"*, *Mathematical Programming* 127(1), pp. 203–244 — weighted graph
    1-cochain Hodge decomposition.
  - Jakob Hansen and Robert Ghrist (2019), *"Toward a Spectral Theory of Cellular Sheaves"*,
    *Journal of Applied and Computational Topology* 3, pp. 315–358 — cellular sheaf coboundary `δ₀`,
    sheaf Laplacian `L_F = δ₀^* δ₀`, Hodge decomposition `C¹ = im δ₀ ⊕ ker δ₀^*`, and
    Euler–Poincaré identity.
  - Lek-Heng Lim (2020), *"Hodge Laplacians on Graphs"*, *SIAM Review* 62(3), pp. 685–715.
- **Finite-State Behavioral Stabilization:**
  - Edward F. Moore (1956), *"Gedanken-experiments on sequential machines"*, in *Automata Studies*,
    Princeton Univ. Press, pp. 129–153; John Myhill (1957) and Anil Nerode (1958).

## Scope & Non-Claims
- **Part I (Finite Čech Descent):** Applies to normalized groupoid transports over covers equipped
  with explicit selected-lift sections (`SelectedFiniteEffectiveCover`), working strictly with
  1-groupoid (2-categorical) descent data satisfying strict diagonal-unit and triple-cocycle
  identities. Does not formalize fpqc/fppf scheme-theoretic descent in algebraic geometry or higher
  `∞`-stack descent.
- **Part II (Nonabelian Residual Classification):** Classifies cartesian sections realizing a
  chosen compatible `π₀`-component relative to a supplied coherent base comparison; does not prove
  existence of a coherent basepoint or formalize nonabelian gerbe `H²`/`H³` cohomology.
- **Part III (Cellular Sheaf Hodge & Rank Bounds):** Applies to finite directed multigraphs with
  finite-dimensional real Euclidean stalks and linear restriction maps. The incremental edit rank
  bounds (`linear_rank_change_le`, `sheaf_H1_rank_change_bound`) follow directly from linear rank
  subadditivity on `δ₀` and finite-dimensional Hilbert-space orthogonality `K ⊔ Kᗮ = ⊤`; they do
  not model nonlinear restriction maps or infinite graphs.
- **Part IV (Gluing Obstruction Spine):** Applies to finite refinement posets, finite deterministic
  transition systems, and real-valued 1-cochains on finite directed multigraphs / cover overlap
  graphs. Does not formalize torsion cohomology over `ℤ` or continuous manifold de Rham theory.
-/

namespace StandaloneProofs.SheafDescentAndTopology.FiniteCechEffectiveDescentAndGluingObstructionSpine

set_option autoImplicit false

open scoped BigOperators

/-! ============================================================================================
    PART I — GROUPOID-VALUED PSEUDOFUNCTORS, ČECH NERVE & CONSTRUCTIVE EFFECTIVE DESCENT
    ============================================================================================ -/

section FiniteCechDescent

noncomputable section

open CategoryTheory CategoryTheory.Limits
open CategoryTheory.Category
open scoped Simplicial

universe u v uB vB uU vU uF vF uC vC uD vD

/-! ### 1.1 Selected Finite Effective Cover & Full Čech Nerve -/

section FiniteCechNerve

variable {U B : Type u} [Groupoid.{u} U] [Groupoid.{u} B]

/-- A lift of an outgoing base arrow, with the lifted target identified
exactly with the requested target. -/
structure OutgoingLift
    (q : U ⥤ B)
    {u : U} {b : B}
    (f : q.obj u ⟶ b) where
  target : U
  target_eq : q.obj target = b
  hom : u ⟶ target
  map_hom : q.map hom ≫ eqToHom target_eq = f

/-- A lift of an incoming base arrow, retained explicitly as the
opposite-orientation interface for restriction maps. -/
structure IncomingLift
    (q : U ⥤ B)
    {u : U} {b : B}
    (f : b ⟶ q.obj u) where
  source : U
  source_eq : q.obj source = b
  hom : source ⟶ u
  map_hom : eqToHom source_eq ≫ f = q.map hom

/-- A supplied finite effective cover of small groupoids carrying exhaustive
object/Hom finiteness, object surjectivity, and unique outgoing/incoming arrow lifts. -/
structure SelectedFiniteEffectiveCover
    (q : U ⥤ B) where
  sourceObjectFintype : Fintype U
  targetObjectFintype : Fintype B
  sourceHomFintype : ∀ X Y : U, Fintype (X ⟶ Y)
  targetHomFintype : ∀ X Y : B, Fintype (X ⟶ Y)
  objectSurjective : Function.Surjective q.obj
  outgoingLift :
    ∀ (u : U) (b : B) (f : q.obj u ⟶ b),
      Unique (OutgoingLift q f)
  incomingLift :
    ∀ (u : U) (b : B) (f : b ⟶ q.obj u),
      Unique (IncomingLift q f)

namespace SelectedFiniteEffectiveCover

variable {q : U ⥤ B} (cover : SelectedFiniteEffectiveCover q)

/-- The selected outgoing lift carried by the unique-lift datum. -/
def selectedOutgoingLift
    (u : U) (b : B) (f : q.obj u ⟶ b) :
    OutgoingLift q f :=
  (cover.outgoingLift u b f).default

/-- Every outgoing lift is the selected one. -/
theorem outgoingLift_eq_selected
    (u : U) (b : B) (f : q.obj u ⟶ b)
    (lift : OutgoingLift q f) :
    lift = cover.selectedOutgoingLift u b f :=
  (cover.outgoingLift u b f).uniq lift

/-- The selected incoming lift carried by the retained unique-lift datum. -/
def selectedIncomingLift
    (u : U) (b : B) (f : b ⟶ q.obj u) :
    IncomingLift q f :=
  (cover.incomingLift u b f).default

/-- Every incoming lift is the selected one. -/
theorem incomingLift_eq_selected
    (u : U) (b : B) (f : b ⟶ q.obj u)
    (lift : IncomingLift q f) :
    lift = cover.selectedIncomingLift u b f :=
  (cover.incomingLift u b f).uniq lift

end SelectedFiniteEffectiveCover

/-- The cover functor regarded as an arrow in the category of small categories. -/
def coverArrow (q : U ⥤ B) : Arrow Cat.{u, u} :=
  Arrow.mk q.toCatHom

/-- The full, all-degree Mathlib Čech nerve of `q.toCatHom`. -/
def cechNerve (q : U ⥤ B) : SimplicialObject Cat.{u, u} :=
  (coverArrow q).cechNerve

/-- The full augmented Mathlib Čech nerve of `q.toCatHom`. -/
def augmentedCechNerve (q : U ⥤ B) :
    SimplicialObject.Augmented Cat.{u, u} :=
  (coverArrow q).augmentedCechNerve

/-- Degree `n` of the full Čech nerve. -/
abbrev cechDegree (q : U ⥤ B) (n : ℕ) : Cat.{u, u} :=
  (cechNerve q).obj (Opposite.op ⦋n⦌)

/-- The degree-zero Čech object. -/
abbrev degreeZero (q : U ⥤ B) : Cat.{u, u} :=
  cechDegree q 0

/-- The degree-one, or pair-overlap, Čech object. -/
abbrev degreeOne (q : U ⥤ B) : Cat.{u, u} :=
  cechDegree q 1

/-- The degree-two, or triple-overlap, Čech object. -/
abbrev degreeTwo (q : U ⥤ B) : Cat.{u, u} :=
  cechDegree q 2

/-- The `i`th wide-pullback projection in degree `n`, directly to the source groupoid. -/
def degreeProjection
    (q : U ⥤ B) (n : ℕ) (i : Fin (n + 1)) :
    cechDegree q n ⟶ Cat.of U :=
  WidePullback.π _ i

/-- The degree-zero augmentation to the base groupoid. -/
def degreeZeroAugmentation (q : U ⥤ B) :
    degreeZero q ⟶ Cat.of B :=
  (augmentedCechNerve q).hom.app (Opposite.op ⦋0⦌)

/-- The left endpoint of a pair overlap (`δ 1`). -/
def pairLeft (q : U ⥤ B) :
    degreeOne q ⟶ degreeZero q :=
  (cechNerve q).δ (1 : Fin 2)

/-- The right endpoint of a pair overlap (`δ 0`). -/
def pairRight (q : U ⥤ B) :
    degreeOne q ⟶ degreeZero q :=
  (cechNerve q).δ (0 : Fin 2)

/-- The diagonal pair obtained by repeating the unique degree-zero coordinate (`σ 0`). -/
def diagonal (q : U ⥤ B) :
    degreeZero q ⟶ degreeOne q :=
  (cechNerve q).σ (0 : Fin 1)

/-- The `(1,2)` pair face of a triple overlap (`δ 0`). -/
def tripleFace12 (q : U ⥤ B) :
    degreeTwo q ⟶ degreeOne q :=
  (cechNerve q).δ (0 : Fin 3)

/-- The `(0,2)` pair face of a triple overlap (`δ 1`). -/
def tripleFace02 (q : U ⥤ B) :
    degreeTwo q ⟶ degreeOne q :=
  (cechNerve q).δ (1 : Fin 3)

/-- The `(0,1)` pair face of a triple overlap (`δ 2`). -/
def tripleFace01 (q : U ⥤ B) :
    degreeTwo q ⟶ degreeOne q :=
  (cechNerve q).δ (2 : Fin 3)

end FiniteCechNerve

/-! ### 1.2 Groupoid-Valued Pseudofunctor Transport & Cartesian Sections -/

section TransportAndSections

set_option linter.checkUnivs false in
/-- A contravariant groupoid-valued pseudofunctor on a base category.
Retains authored identity and composition isomorphisms and their triangle/pentagon coherence. -/
structure NormalizedGroupoidTransport
    (B : Type u) [Category.{v} B] where
  pseudofunctor :
    Pseudofunctor
      (CategoryTheory.LocallyDiscrete Bᵒᵖ)
      CategoryTheory.Cat.{vF, uF}
  fiberIsGroupoid :
    ∀ b : B,
      IsGroupoid
        (pseudofunctor.obj
          (CategoryTheory.LocallyDiscrete.mk (Opposite.op b)))

namespace NormalizedGroupoidTransport

variable {B : Type u} [Category.{v} B]
variable (E : NormalizedGroupoidTransport.{u, v, uF, vF} B)

/-- The groupoid fiber over one base object. -/
abbrev Fiber (b : B) : Type uF :=
  E.pseudofunctor.obj
    (CategoryTheory.LocallyDiscrete.mk (Opposite.op b))

instance fiberIsGroupoidInstance (b : B) :
    IsGroupoid (E.Fiber b) :=
  E.fiberIsGroupoid b

/-- The locally-discrete opposite arrow used by contravariant transport. -/
def baseArrow
    {source target : B} (f : source ⟶ target) :
    CategoryTheory.LocallyDiscrete.mk (Opposite.op target) ⟶
      CategoryTheory.LocallyDiscrete.mk (Opposite.op source) :=
  Discrete.mk f.op

/-- Contravariant transport along one base arrow. -/
def transport
    {source target : B} (f : source ⟶ target) :
    E.Fiber target ⥤ E.Fiber source :=
  (E.pseudofunctor.map (baseArrow f)).toFunctor

/-- The authored pseudofunctor identity isomorphism at one fiber. -/
def unitor (b : B) :
    E.transport (𝟙 b) ≅ 𝟭 (E.Fiber b) := by
  simpa [transport, baseArrow] using
    Cat.Hom.toNatIso
      (E.pseudofunctor.mapId'
        (baseArrow (𝟙 b)) (by rfl))

/-- The authored contravariant composition isomorphism. -/
def compositor
    {a b c : B} (f : a ⟶ b) (g : b ⟶ c) :
    E.transport (f ≫ g) ≅ E.transport g ⋙ E.transport f := by
  simpa [transport, baseArrow] using
    Cat.Hom.toNatIso
      (E.pseudofunctor.mapComp'
        (baseArrow g) (baseArrow f) (baseArrow (f ≫ g)) (by rfl))

/-- Pull back the whole authored pseudofunctor along a functor of base categories. -/
def pullback
    {U : Type*} [Category U]
    (q : U ⥤ B) :
    NormalizedGroupoidTransport.{_, _, uF, vF} U where
  pseudofunctor :=
    q.op.toPseudofunctor.comp E.pseudofunctor
  fiberIsGroupoid := by
    intro x
    exact E.fiberIsGroupoid (q.obj x)

end NormalizedGroupoidTransport

/-- A cartesian section of an authored groupoid-valued transport law. -/
structure CartesianSectionGroupoid
    {B : Type u} [Category.{v} B]
    (E : NormalizedGroupoidTransport.{u, v, uF, vF} B) where
  obj : ∀ b : B, E.Fiber b
  comparison :
    ∀ {source target : B} (f : source ⟶ target),
      (E.transport f).obj (obj target) ≅ obj source
  identity :
    ∀ b : B,
      (comparison (𝟙 b)).hom =
        (E.unitor b).hom.app (obj b)
  composition :
    ∀ {a b c : B} (f : a ⟶ b) (g : b ⟶ c),
      (comparison (f ≫ g)).hom =
        (E.compositor f g).hom.app (obj c) ≫
          (E.transport f).map (comparison g).hom ≫
            (comparison f).hom

namespace CartesianSectionGroupoid

variable {B : Type u} [Category.{v} B]
variable {E : NormalizedGroupoidTransport.{u, v, uF, vF} B}

/-- An invertible modification between cartesian sections. -/
structure Hom
    (source target : CartesianSectionGroupoid E) where
  app : ∀ b : B, source.obj b ≅ target.obj b
  naturality :
    ∀ {a b : B} (f : a ⟶ b),
      (E.transport f).map (app b).hom ≫
          (target.comparison f).hom =
        (source.comparison f).hom ≫ (app a).hom

@[ext]
theorem Hom.ext
    {source target : CartesianSectionGroupoid E}
    (first second : Hom source target)
    (h : ∀ b : B, (first.app b).hom = (second.app b).hom) :
    first = second := by
  cases first with
  | mk firstApp firstNaturality =>
      cases second with
      | mk secondApp secondNaturality =>
          have appEq : firstApp = secondApp := by
            funext b
            exact Iso.ext (h b)
          subst secondApp
          rfl

/-- Identity invertible modification. -/
def id (sigma : CartesianSectionGroupoid E) :
    Hom sigma sigma where
  app := fun _ => Iso.refl _
  naturality := by
    intro a b f
    simp

/-- Vertical composition of invertible modifications. -/
def comp
    {first second third : CartesianSectionGroupoid E}
    (η : Hom first second)
    (θ : Hom second third) :
    Hom first third where
  app := fun b => η.app b ≪≫ θ.app b
  naturality := by
    intro a b f
    simp only [Iso.trans_hom, Functor.map_comp, Category.assoc]
    rw [θ.naturality f]
    rw [← Category.assoc, η.naturality f, Category.assoc]

/-- Inverse of an invertible modification. -/
def inv
    {source target : CartesianSectionGroupoid E}
    (η : Hom source target) :
    Hom target source where
  app := fun b => (η.app b).symm
  naturality := by
    intro a b f
    apply (cancel_mono (η.app a).hom).1
    simp only [Category.assoc]
    rw [← η.naturality f]
    simp

instance category :
    Category (CartesianSectionGroupoid E) where
  Hom := Hom
  id := id
  comp := comp
  id_comp := by
    intro X Y f
    apply Hom.ext
    intro b
    simp [id, comp]
  comp_id := by
    intro X Y f
    apply Hom.ext
    intro b
    simp [id, comp]
  assoc := by
    intro W X Y Z f g h
    apply Hom.ext
    intro b
    simp [comp]

instance groupoid :
    Groupoid (CartesianSectionGroupoid E) where
  inv := inv
  inv_comp := by
    intro X Y f
    apply Hom.ext
    intro b
    change (f.app b).inv ≫ (f.app b).hom = 𝟙 _
    simp
  comp_inv := by
    intro X Y f
    apply Hom.ext
    intro b
    change (f.app b).hom ≫ (f.app b).inv = 𝟙 _
    simp

/-- Evaluate a cartesian section at one base object. -/
def evaluation (b : B) :
    CartesianSectionGroupoid E ⥤ E.Fiber b where
  obj sigma := sigma.obj b
  map η := (η.app b).hom
  map_id := fun _ => rfl
  map_comp := fun _ _ => rfl

/-- The authored comparison of cartesian-section evaluations along one base arrow. -/
def comparisonIso
    {source target : B} (f : source ⟶ target) :
    evaluation (E := E) target ⋙ E.transport f ≅
      evaluation (E := E) source :=
  NatIso.ofComponents
    (fun sigma => sigma.comparison f)
    (fun η => η.naturality f)

end CartesianSectionGroupoid

/-- Provenance-locked restriction of global cartesian sections along a base functor. -/
structure AmbientSectionRestriction
    {B : Type u} [Category.{v} B]
    (E : NormalizedGroupoidTransport.{u, v, uF, vF} B)
    {D : Type uD} [Category.{vD} D]
    (augmentation : D ⥤ B) where
  functor :
    CartesianSectionGroupoid E ⥤
      CartesianSectionGroupoid (E.pullback augmentation)
  evaluationIso :
    ∀ d : D,
      functor ⋙
          CartesianSectionGroupoid.evaluation
            (E := E.pullback augmentation) d ≅
        CartesianSectionGroupoid.evaluation
          (E := E) (augmentation.obj d)
  transportIso :
    ∀ {source target : D} (f : source ⟶ target),
      (E.pullback augmentation).transport f ≅
        E.transport (augmentation.map f)
  comparison_value :
    ∀ (sigma : CartesianSectionGroupoid E)
      {source target : D} (f : source ⟶ target),
      ((functor.obj sigma).comparison f).hom =
        ((E.pullback augmentation).transport f).map
            ((evaluationIso target).hom.app sigma) ≫
          (transportIso f).hom.app (sigma.obj (augmentation.obj target)) ≫
            (sigma.comparison (augmentation.map f)).hom ≫
              (evaluationIso source).inv.app sigma

/-- Provenance-locked restriction between section groupoids over two augmented base objects. -/
structure CartesianSectionRestrictionOver
    {B : Type u} [Category.{v} B]
    (E : NormalizedGroupoidTransport.{u, v, uF, vF} B)
    {C : Type uC} [Category.{vC} C]
    {D : Type uD} [Category.{vD} D]
    (sourceAugmentation : C ⥤ B)
    (targetAugmentation : D ⥤ B)
    (baseMap : D ⥤ C) where
  augmentationIso :
    baseMap ⋙ sourceAugmentation ≅ targetAugmentation
  functor :
    CartesianSectionGroupoid (E.pullback sourceAugmentation) ⥤
      CartesianSectionGroupoid (E.pullback targetAugmentation)
  evaluationIso :
    ∀ d : D,
      functor ⋙
          CartesianSectionGroupoid.evaluation
            (E := E.pullback targetAugmentation) d ≅
        CartesianSectionGroupoid.evaluation
            (E := E.pullback sourceAugmentation) (baseMap.obj d) ⋙
          E.transport ((augmentationIso.inv.app d))
  transportIso :
    ∀ {source target : D} (f : source ⟶ target),
      E.transport (augmentationIso.inv.app target) ⋙
          (E.pullback targetAugmentation).transport f ≅
        (E.pullback sourceAugmentation).transport (baseMap.map f) ⋙
          E.transport (augmentationIso.inv.app source)
  comparison_value :
    ∀ (sigma :
        CartesianSectionGroupoid (E.pullback sourceAugmentation))
      {source target : D} (f : source ⟶ target),
      ((functor.obj sigma).comparison f).hom =
        ((E.pullback targetAugmentation).transport f).map
            ((evaluationIso target).hom.app sigma) ≫
          (transportIso f).hom.app
              (sigma.obj (baseMap.obj target)) ≫
            (E.transport (augmentationIso.inv.app source)).map
                ((sigma.comparison (baseMap.map f)).hom) ≫
              (evaluationIso source).inv.app sigma

/-- The literal augmentation from degree `n` of the retained full Čech nerve to the base. -/
def degreeAugmentation
    {U B : Type u}
    [Groupoid.{u} U] [Groupoid.{u} B]
    (q : U ⥤ B) (n : ℕ) :
    cechDegree q n ⥤ B :=
  Cat.Hom.toFunctor
    ((augmentedCechNerve q).hom.app (Opposite.op ⦋n⦌))

/-- Cartesian sections of the literal degree-`n` pullback transport. -/
abbrev DegreeSection
    {U B : Type u}
    [Groupoid.{u} U] [Groupoid.{u} B]
    (q : U ⥤ B)
    (E : NormalizedGroupoidTransport.{u, u, uF, vF} B)
    (n : ℕ) :=
  CartesianSectionGroupoid
    (E.pullback (degreeAugmentation q n))

/-- Provenance-locked restriction from global sections to one literal Čech degree. -/
abbrev DegreeAmbientRestriction
    {U B : Type u}
    [Groupoid.{u} U] [Groupoid.{u} B]
    (q : U ⥤ B)
    (E : NormalizedGroupoidTransport.{u, u, uF, vF} B)
    (n : ℕ) :=
  AmbientSectionRestriction E (degreeAugmentation q n)

/-- Provenance-locked restriction between two literal Čech degrees. -/
abbrev DegreeFaceRestriction
    {U B : Type u}
    [Groupoid.{u} U] [Groupoid.{u} B]
    (q : U ⥤ B)
    (E : NormalizedGroupoidTransport.{u, u, uF, vF} B)
    (sourceDegree targetDegree : ℕ)
    (baseMap :
      cechDegree q targetDegree ⥤ cechDegree q sourceDegree) :=
  CartesianSectionRestrictionOver E
    (degreeAugmentation q sourceDegree)
    (degreeAugmentation q targetDegree)
    baseMap

/-- Exact restriction formation on the first three literal degrees of the retained full Čech nerve. -/
structure CechSectionRestrictionData
    {U B : Type u}
    [Groupoid.{u} U] [Groupoid.{u} B]
    (q : U ⥤ B)
    (E : NormalizedGroupoidTransport.{u, u, uF, vF} B) where
  cover : SelectedFiniteEffectiveCover q
  degreeZeroEquivalence : degreeZero q ≌ U
  degreeZeroEquivalence_functor :
    degreeZeroEquivalence.functor =
      (degreeProjection q 0 (0 : Fin 1)).toFunctor
  degreeZeroAugmentation_compatibility :
    degreeAugmentation q 0 =
      degreeZeroEquivalence.functor ⋙ q
  globalRestriction :
    DegreeAmbientRestriction q E 0
  pairLeftRestriction :
    DegreeFaceRestriction q E 0 1 (pairLeft q).toFunctor
  pairRightRestriction :
    DegreeFaceRestriction q E 0 1 (pairRight q).toFunctor
  diagonalRestriction :
    DegreeFaceRestriction q E 1 0 (diagonal q).toFunctor
  tripleFace12Restriction :
    DegreeFaceRestriction q E 1 2 (tripleFace12 q).toFunctor
  tripleFace02Restriction :
    DegreeFaceRestriction q E 1 2 (tripleFace02 q).toFunctor
  tripleFace01Restriction :
    DegreeFaceRestriction q E 1 2 (tripleFace01 q).toFunctor
  pairLeft_diagonal_unitor :
    pairLeftRestriction.functor ⋙ diagonalRestriction.functor ≅
      𝟭 (DegreeSection q E 0)
  pairRight_diagonal_unitor :
    pairRightRestriction.functor ⋙ diagonalRestriction.functor ≅
      𝟭 (DegreeSection q E 0)
  triple_source_compositor :
    pairLeftRestriction.functor ⋙ tripleFace02Restriction.functor ≅
      pairLeftRestriction.functor ⋙ tripleFace01Restriction.functor
  triple_middle_compositor :
    pairRightRestriction.functor ⋙ tripleFace01Restriction.functor ≅
      pairLeftRestriction.functor ⋙ tripleFace12Restriction.functor
  triple_target_compositor :
    pairRightRestriction.functor ⋙ tripleFace12Restriction.functor ≅
      pairRightRestriction.functor ⋙ tripleFace02Restriction.functor

namespace CechSectionRestrictionData

variable
    {U B : Type u}
    [Groupoid.{u} U] [Groupoid.{u} B]
    {q : U ⥤ B}
    {E : NormalizedGroupoidTransport.{u, u, uF, vF} B}
    (R : CechSectionRestrictionData q E)

abbrev Upstairs (_R : CechSectionRestrictionData q E) := DegreeSection q E 0

/-- The diagonal loop determined by one overlap comparison, normalized by the two unitors. -/
def diagonalPath
    (sigma : R.Upstairs)
    (overlap :
      R.pairLeftRestriction.functor.obj sigma ≅
        R.pairRightRestriction.functor.obj sigma) :
    sigma ⟶ sigma :=
  (R.pairLeft_diagonal_unitor.inv.app sigma) ≫
    R.diagonalRestriction.functor.map overlap.hom ≫
      R.pairRight_diagonal_unitor.hom.app sigma

/-- The two-arrow triple-overlap route with all three authored compositor comparisons inserted. -/
def tripleCompositePath
    (sigma : R.Upstairs)
    (overlap :
      R.pairLeftRestriction.functor.obj sigma ≅
        R.pairRightRestriction.functor.obj sigma) :
    (R.pairLeftRestriction.functor ⋙
        R.tripleFace02Restriction.functor).obj sigma ⟶
      (R.pairRightRestriction.functor ⋙
        R.tripleFace02Restriction.functor).obj sigma :=
  R.triple_source_compositor.hom.app sigma ≫
    R.tripleFace01Restriction.functor.map overlap.hom ≫
      R.triple_middle_compositor.hom.app sigma ≫
        R.tripleFace12Restriction.functor.map overlap.hom ≫
          R.triple_target_compositor.hom.app sigma

/-- The direct `(0,2)` triple-overlap route. -/
def tripleDirectPath
    (sigma : R.Upstairs)
    (overlap :
      R.pairLeftRestriction.functor.obj sigma ≅
        R.pairRightRestriction.functor.obj sigma) :
    (R.pairLeftRestriction.functor ⋙
        R.tripleFace02Restriction.functor).obj sigma ⟶
      (R.pairRightRestriction.functor ⋙
        R.tripleFace02Restriction.functor).obj sigma :=
  R.tripleFace02Restriction.functor.map overlap.hom

end CechSectionRestrictionData

/-- An object of the Čech descent groupoid on the literal Čech nerve. -/
structure CechDescentGroupoid
    {U B : Type u}
    [Groupoid.{u} U] [Groupoid.{u} B]
    {q : U ⥤ B}
    {E : NormalizedGroupoidTransport.{u, u, uF, vF} B}
    (R : CechSectionRestrictionData q E) where
  upstairs : R.Upstairs
  overlap :
    R.pairLeftRestriction.functor.obj upstairs ≅
      R.pairRightRestriction.functor.obj upstairs
  diagonal_unit :
    R.diagonalPath upstairs overlap = 𝟙 upstairs
  triple_cocycle :
    R.tripleCompositePath upstairs overlap =
      R.tripleDirectPath upstairs overlap

namespace CechDescentGroupoid

variable
    {U B : Type u}
    [Groupoid.{u} U] [Groupoid.{u} B]
    {q : U ⥤ B}
    {E : NormalizedGroupoidTransport.{u, u, uF, vF} B}
    {R : CechSectionRestrictionData q E}

/-- A compatible invertible modification of Čech descent data. -/
structure Hom
    (source target : CechDescentGroupoid R) where
  upstairs : source.upstairs ≅ target.upstairs
  overlap_compatibility :
    R.pairLeftRestriction.functor.map upstairs.hom ≫
        target.overlap.hom =
      source.overlap.hom ≫
        R.pairRightRestriction.functor.map upstairs.hom

@[ext]
theorem Hom.ext
    {source target : CechDescentGroupoid R}
    (first second : Hom source target)
    (h : first.upstairs.hom = second.upstairs.hom) :
    first = second := by
  cases first with
  | mk firstUpstairs _ =>
      cases second with
      | mk secondUpstairs _ =>
          have upstairsEq : firstUpstairs = secondUpstairs := Iso.ext h
          subst secondUpstairs
          rfl

def id (descent : CechDescentGroupoid R) : Hom descent descent where
  upstairs := Iso.refl _
  overlap_compatibility := by simp

def comp
    {first second third : CechDescentGroupoid R}
    (η : Hom first second) (θ : Hom second third) :
    Hom first third where
  upstairs := η.upstairs ≪≫ θ.upstairs
  overlap_compatibility := by
    simp only [Iso.trans_hom, Functor.map_comp, Category.assoc]
    rw [θ.overlap_compatibility]
    rw [← Category.assoc, η.overlap_compatibility, Category.assoc]

def inv
    {source target : CechDescentGroupoid R}
    (η : Hom source target) :
    Hom target source where
  upstairs := η.upstairs.symm
  overlap_compatibility := by
    apply (cancel_mono (R.pairRightRestriction.functor.map η.upstairs.hom)).1
    simp only [Category.assoc]
    rw [← η.overlap_compatibility]
    simp

instance category : Category (CechDescentGroupoid R) where
  Hom := Hom
  id := id
  comp := comp
  id_comp _ := Hom.ext _ _ (by simp [id, comp])
  comp_id _ := Hom.ext _ _ (by simp [id, comp])
  assoc _ _ _ := Hom.ext _ _ (by simp [comp])

instance groupoid : Groupoid (CechDescentGroupoid R) where
  inv := inv
  inv_comp f := Hom.ext _ _ (by change f.upstairs.inv ≫ f.upstairs.hom = 𝟙 _; simp)
  comp_inv f := Hom.ext _ _ (by change f.upstairs.hom ≫ f.upstairs.inv = 𝟙 _; simp)

/-- The concrete component of the overlap comparison at one degree-one Čech object. -/
def overlapComponent
    (descent : CechDescentGroupoid R)
    (x : degreeOne q) :
    (R.pairLeftRestriction.functor.obj descent.upstairs).obj x ≅
      (R.pairRightRestriction.functor.obj descent.upstairs).obj x :=
  descent.overlap.hom.app x

end CechDescentGroupoid

/-! ### 1.3 Canonical Pullback Restriction of Cartesian Sections -/

section SectionRestriction

variable
    {B : Type uB} [Category.{vB} B]
    {U : Type uU} [Category.{vU} U]

/-- Transport along equal base arrows is canonically isomorphic. -/
def transportIsoOfEq
    (E : NormalizedGroupoidTransport.{uB, vB, uF, vF} B)
    {source target : B}
    {f g : source ⟶ target}
    (h : f = g) :
    E.transport f ≅ E.transport g := by
  simpa [
    NormalizedGroupoidTransport.transport,
    NormalizedGroupoidTransport.baseArrow
  ] using
    Cat.Hom.toNatIso
      (E.pseudofunctor.map₂Iso
        (eqToIso
          (congrArg
            (fun k => NormalizedGroupoidTransport.baseArrow k)
            h)))

/-- A section comparison respects equality of its base arrow, with the
induced transport isomorphism made explicit. -/
theorem CartesianSectionGroupoid.comparison_hom_eq_of_eq
    (E : NormalizedGroupoidTransport.{uB, vB, uF, vF} B)
    (sigma : CartesianSectionGroupoid E)
    {source target : B}
    {f g : source ⟶ target}
    (h : f = g) :
    (sigma.comparison f).hom =
      (transportIsoOfEq E h).hom.app (sigma.obj target) ≫
        (sigma.comparison g).hom := by
  subst g
  simp [transportIsoOfEq]
  exact (Category.id_comp _).symm

/-- The pullback unitor is the equality-transport cell for `q.map_id`
followed by the original authored unitor. -/
theorem pullback_unitor_eq
    (E : NormalizedGroupoidTransport.{uB, vB, uF, vF} B)
    (q : U ⥤ B)
    (u : U) :
    (E.pullback q).unitor u =
      transportIsoOfEq E (q.map_id u) ≪≫
        E.unitor (q.obj u) := by
  ext x
  simp [
    transportIsoOfEq,
    NormalizedGroupoidTransport.pullback,
    NormalizedGroupoidTransport.unitor,
    NormalizedGroupoidTransport.transport,
    NormalizedGroupoidTransport.baseArrow,
    Pseudofunctor.comp,
    Pseudofunctor.mapId',
    PrelaxFunctor.comp,
    PrelaxFunctor.map₂Iso_eqToIso,
    PrelaxFunctorStruct.comp,
    Prefunctor.comp,
    Functor.toPseudofunctor,
    Functor.op,
    pseudofunctorOfIsLocallyDiscrete
  ]
  change (𝟙 _ ≫ _ ≫ _) = (_ ≫ 𝟙 _ ≫ _)
  simp only [Category.id_comp, Cat.eqToHom_app]
  rfl

/-- The pullback compositor is the equality-transport cell for `q.map_comp`
followed by the original authored compositor. -/
theorem pullback_compositor_eq
    (E : NormalizedGroupoidTransport.{uB, vB, uF, vF} B)
    (q : U ⥤ B)
    {a b c : U}
    (f : a ⟶ b)
    (g : b ⟶ c) :
    (E.pullback q).compositor f g =
      transportIsoOfEq E (q.map_comp f g) ≪≫
        E.compositor (q.map f) (q.map g) := by
  ext x
  simp [
    transportIsoOfEq,
    NormalizedGroupoidTransport.pullback,
    NormalizedGroupoidTransport.compositor,
    NormalizedGroupoidTransport.transport,
    NormalizedGroupoidTransport.baseArrow,
    Pseudofunctor.comp,
    Pseudofunctor.mapComp',
    PrelaxFunctor.comp,
    PrelaxFunctor.map₂Iso_eqToIso,
    PrelaxFunctorStruct.comp,
    Prefunctor.comp,
    Functor.toPseudofunctor,
    Functor.op,
    pseudofunctorOfIsLocallyDiscrete
  ]
  change (𝟙 _ ≫ _ ≫ _) = (_ ≫ 𝟙 _ ≫ _)
  simp only [Category.id_comp, Cat.eqToHom_app]
  rfl

/-- Pull one cartesian section back along a functor of base categories. -/
def cartesianSectionRestrictionObj
    (E : NormalizedGroupoidTransport.{uB, vB, uF, vF} B)
    (q : U ⥤ B)
    (sigma : CartesianSectionGroupoid E) :
    CartesianSectionGroupoid (E.pullback q) := by
  refine
    { obj := fun u => sigma.obj (q.obj u)
      comparison := fun {source target} f => ?_
      identity := ?_
      composition := ?_ }
  · change
      (E.transport (q.map f)).obj (sigma.obj (q.obj target)) ≅
        sigma.obj (q.obj source)
    exact sigma.comparison (q.map f)
  · intro u
    change
      (sigma.comparison (q.map (𝟙 u))).hom =
        ((E.pullback q).unitor u).hom.app
          (sigma.obj (q.obj u))
    rw [
      CartesianSectionGroupoid.comparison_hom_eq_of_eq
        E sigma (q.map_id u),
      sigma.identity,
      pullback_unitor_eq E q u
    ]
    rfl
  · intro a b c f g
    change
      (sigma.comparison (q.map (f ≫ g))).hom =
        ((E.pullback q).compositor f g).hom.app
            (sigma.obj (q.obj c)) ≫
          (E.transport (q.map f)).map
              (sigma.comparison (q.map g)).hom ≫
            (sigma.comparison (q.map f)).hom
    rw [
      CartesianSectionGroupoid.comparison_hom_eq_of_eq
        E sigma (q.map_comp f g),
      sigma.composition,
      pullback_compositor_eq E q f g
    ]
    simp only [Iso.trans_hom, NatTrans.comp_app]
    exact (Category.assoc _ _ (_ ≫ _)).symm

/-- Pull one invertible modification back pointwise along the base functor. -/
def cartesianSectionRestrictionMap
    (E : NormalizedGroupoidTransport.{uB, vB, uF, vF} B)
    (q : U ⥤ B)
    {source target : CartesianSectionGroupoid E}
    (eta : source ⟶ target) :
    cartesianSectionRestrictionObj E q source ⟶
      cartesianSectionRestrictionObj E q target where
  app := fun u => eta.app (q.obj u)
  naturality := by
    intro a b f
    change
      (E.transport (q.map f)).map (eta.app (q.obj b)).hom ≫
          (target.comparison (q.map f)).hom =
        (source.comparison (q.map f)).hom ≫
          (eta.app (q.obj a)).hom
    exact eta.naturality (q.map f)

/-- Canonical restriction of cartesian sections along a functor of base categories. -/
def cartesianSectionRestriction
    (E : NormalizedGroupoidTransport.{uB, vB, uF, vF} B)
    (q : U ⥤ B) :
    CartesianSectionGroupoid E ⥤
      CartesianSectionGroupoid (E.pullback q) where
  obj := cartesianSectionRestrictionObj E q
  map := cartesianSectionRestrictionMap E q
  map_id _ := CartesianSectionGroupoid.Hom.ext _ _ fun _ => rfl
  map_comp _ _ := CartesianSectionGroupoid.Hom.ext _ _ fun _ => rfl

end SectionRestriction

end TransportAndSections

/-! ### 1.4 Strict Common-Base Concrete Čech Degrees & Low-Degree Presentation -/

section ConcreteCechModel

variable {U B : Type u} [Groupoid.{u} U] [Groupoid.{u} B]

/-- The concrete common-base model of degree `n` of the Čech nerve. -/
structure ConcreteCechDegree (q : U ⥤ B) (n : ℕ) where
  base : B
  coordinate : Fin (n + 1) → U
  coordinate_eq : ∀ i, q.obj (coordinate i) = base

namespace ConcreteCechDegree

variable {q : U ⥤ B} {n : ℕ}

/-- A morphism in the common-base model. -/
structure Hom (source target : ConcreteCechDegree q n) where
  base : source.base ⟶ target.base
  coordinate : ∀ i, source.coordinate i ⟶ target.coordinate i
  commutes :
    ∀ i,
      q.map (coordinate i) ≫ eqToHom (target.coordinate_eq i) =
        eqToHom (source.coordinate_eq i) ≫ base

@[ext]
theorem Hom.ext
    {source target : ConcreteCechDegree q n}
    (first second : Hom source target)
    (base : first.base = second.base)
    (coordinate : ∀ i, first.coordinate i = second.coordinate i) :
    first = second := by
  cases first
  cases second
  congr
  funext i
  exact coordinate i

def id (X : ConcreteCechDegree q n) : Hom X X where
  base := 𝟙 X.base
  coordinate := fun i => 𝟙 (X.coordinate i)
  commutes := fun i => by simp

def comp
    {X Y Z : ConcreteCechDegree q n}
    (f : Hom X Y) (g : Hom Y Z) :
    Hom X Z where
  base := f.base ≫ g.base
  coordinate := fun i => f.coordinate i ≫ g.coordinate i
  commutes := fun i => by
    rw [q.map_comp, Category.assoc, g.commutes i, ← Category.assoc, f.commutes i, Category.assoc]

instance category : Category (ConcreteCechDegree q n) where
  Hom := Hom
  id := id
  comp := comp
  id_comp _ := Hom.ext _ _ (by simp [id, comp]) (fun _ => by simp [id, comp])
  comp_id _ := Hom.ext _ _ (by simp [id, comp]) (fun _ => by simp [id, comp])
  assoc _ _ _ := Hom.ext _ _ (by simp [comp]) (fun _ => by simp [comp])

def inv
    {X Y : ConcreteCechDegree q n}
    (f : X ⟶ Y) :
    Y ⟶ X where
  base := Groupoid.inv f.base
  coordinate := fun i => Groupoid.inv (f.coordinate i)
  commutes := fun i => by
    rw [← cancel_epi (q.map (f.coordinate i))]
    simp only [← Category.assoc, ← q.map_comp, Groupoid.comp_inv]
    rw [f.commutes i]
    simp

instance groupoid : Groupoid (ConcreteCechDegree q n) where
  inv := inv
  inv_comp f := Hom.ext _ _ (by change Groupoid.inv f.base ≫ f.base = 𝟙 _; simp)
    (fun i => by change Groupoid.inv (f.coordinate i) ≫ f.coordinate i = 𝟙 _; simp)
  comp_inv f := Hom.ext _ _ (by change f.base ≫ Groupoid.inv f.base = 𝟙 _; simp)
    (fun i => by change f.coordinate i ≫ Groupoid.inv (f.coordinate i) = 𝟙 _; simp)

/-- Forget a concrete Čech tuple to its common base. -/
def baseFunctor (q : U ⥤ B) (n : ℕ) :
    ConcreteCechDegree q n ⥤ B where
  obj X := X.base
  map f := f.base
  map_id _ := rfl
  map_comp _ _ := rfl

/-- Select one coordinate of a concrete Čech tuple. -/
def coordinateFunctor (q : U ⥤ B) (n : ℕ) (i : Fin (n + 1)) :
    ConcreteCechDegree q n ⥤ U where
  obj X := X.coordinate i
  map f := f.coordinate i
  map_id _ := rfl
  map_comp _ _ := rfl

set_option backward.isDefEq.respectTransparency false in
/-- Every concrete coordinate followed by the cover functor is the common-base functor. -/
theorem coordinateFunctor_comp_cover
    (q : U ⥤ B) (n : ℕ) (i : Fin (n + 1)) :
    coordinateFunctor q n i ⋙ q = baseFunctor q n := by
  let hobj : ∀ X, (coordinateFunctor q n i ⋙ q).obj X = (baseFunctor q n).obj X :=
    fun X => X.coordinate_eq i
  refine CategoryTheory.Functor.ext hobj ?_
  intro X Y f
  calc
    q.map (f.coordinate i) =
        eqToHom (X.coordinate_eq i) ≫ f.base ≫
          eqToHom (Y.coordinate_eq i).symm := by
      rw [← cancel_mono (eqToHom (Y.coordinate_eq i))]
      simpa only [Category.assoc, eqToHom_trans, eqToHom_refl,
        Category.comp_id] using f.commutes i
    _ = eqToHom (hobj X) ≫ f.base ≫ eqToHom (hobj Y).symm := rfl

end ConcreteCechDegree

/-- Reindex a concrete Čech tuple by selecting coordinates while retaining the common base. -/
abbrev concreteCechReindex (q : U ⥤ B) {sourceDegree targetDegree : ℕ}
    (coordinateMap : Fin (targetDegree + 1) → Fin (sourceDegree + 1)) :
    ConcreteCechDegree q sourceDegree ⥤ ConcreteCechDegree q targetDegree where
  obj X :=
    { base := X.base
      coordinate := fun i => X.coordinate (coordinateMap i)
      coordinate_eq := fun i => X.coordinate_eq (coordinateMap i) }
  map f :=
    { base := f.base
      coordinate := fun i => f.coordinate (coordinateMap i)
      commutes := fun i => f.commutes (coordinateMap i) }
  map_id _ := ConcreteCechDegree.Hom.ext _ _ rfl fun _ => rfl
  map_comp _ _ := ConcreteCechDegree.Hom.ext _ _ rfl fun _ => rfl

/-- Concrete degree zero. -/
abbrev ConcreteDegreeZero (q : U ⥤ B) := ConcreteCechDegree q 0

/-- Concrete pair overlap. -/
abbrev ConcreteDegreeOne (q : U ⥤ B) := ConcreteCechDegree q 1

/-- Concrete triple overlap. -/
abbrev ConcreteDegreeTwo (q : U ⥤ B) := ConcreteCechDegree q 2

/-- Extensionality for concrete Čech tuples. -/
theorem concreteCechDegree_ext {q : U ⥤ B} {n : ℕ} (first second : ConcreteCechDegree q n)
    (base : first.base = second.base)
    (coordinate : ∀ i, first.coordinate i = second.coordinate i) :
    first = second := by
  cases first; cases second; dsimp at base coordinate
  subst base
  have h : _ = _ := funext coordinate
  subst h
  rfl

@[simp]
theorem concreteCechDegree_id_base {q : U ⥤ B} {n : ℕ} (X : ConcreteCechDegree q n) :
    (𝟙 X : X ⟶ X).base = 𝟙 X.base := rfl

@[simp]
theorem concreteCechDegree_comp_base {q : U ⥤ B} {n : ℕ} {X Y Z : ConcreteCechDegree q n}
    (f : X ⟶ Y) (g : Y ⟶ Z) :
    (f ≫ g).base = f.base ≫ g.base := rfl

/-- First projection from a concrete pair overlap. -/
abbrev concretePairLeft (q : U ⥤ B) : ConcreteDegreeOne q ⥤ ConcreteDegreeZero q where
  obj X := { base := X.base, coordinate := fun _ => X.coordinate 0, coordinate_eq := fun _ => X.coordinate_eq 0 }
  map f := { base := f.base, coordinate := fun _ => f.coordinate 0, commutes := fun _ => f.commutes 0 }
  map_id _ := ConcreteCechDegree.Hom.ext _ _ rfl fun _ => rfl
  map_comp _ _ := ConcreteCechDegree.Hom.ext _ _ rfl fun _ => rfl

/-- Second projection from a concrete pair overlap. -/
abbrev concretePairRight (q : U ⥤ B) : ConcreteDegreeOne q ⥤ ConcreteDegreeZero q where
  obj X := { base := X.base, coordinate := fun _ => X.coordinate 1, coordinate_eq := fun _ => X.coordinate_eq 1 }
  map f := { base := f.base, coordinate := fun _ => f.coordinate 1, commutes := fun _ => f.commutes 1 }
  map_id _ := ConcreteCechDegree.Hom.ext _ _ rfl fun _ => rfl
  map_comp _ _ := ConcreteCechDegree.Hom.ext _ _ rfl fun _ => rfl

/-- Diagonal from a concrete chart to its self-overlap. -/
def concreteDiagonal (q : U ⥤ B) : ConcreteDegreeZero q ⥤ ConcreteDegreeOne q where
  obj X :=
    { base := X.base
      coordinate := fun i => Fin.cases (X.coordinate 0) (fun _ => X.coordinate 0) i
      coordinate_eq := fun i => Fin.cases (X.coordinate_eq 0) (fun _ => X.coordinate_eq 0) i }
  map f :=
    { base := f.base
      coordinate := fun i => Fin.cases (f.coordinate 0) (fun _ => f.coordinate 0) i
      commutes := fun i => Fin.cases (f.commutes 0) (fun _ => f.commutes 0) i }
  map_id _ := ConcreteCechDegree.Hom.ext _ _ rfl fun i => by fin_cases i <;> rfl
  map_comp _ _ := ConcreteCechDegree.Hom.ext _ _ rfl fun i => by fin_cases i <;> rfl

/-- Select an ordered pair of coordinates while retaining the common base literally. -/
abbrev concreteCechSelectPair (q : U ⥤ B) {n : ℕ} (first second : Fin (n + 1)) :
    ConcreteCechDegree q n ⥤ ConcreteDegreeOne q where
  obj X :=
    { base := X.base
      coordinate := fun i => Fin.cases (X.coordinate first) (fun _ => X.coordinate second) i
      coordinate_eq := fun i => Fin.cases (X.coordinate_eq first) (fun _ => X.coordinate_eq second) i }
  map f :=
    { base := f.base
      coordinate := fun i => Fin.cases (f.coordinate first) (fun _ => f.coordinate second) i
      commutes := fun i => Fin.cases (f.commutes first) (fun _ => f.commutes second) i }
  map_id _ := ConcreteCechDegree.Hom.ext _ _ rfl fun i => by fin_cases i <;> rfl
  map_comp _ _ := ConcreteCechDegree.Hom.ext _ _ rfl fun i => by fin_cases i <;> rfl

/-- The `(0,1)` face of a concrete triple overlap. -/
abbrev concreteTripleFace01 (q : U ⥤ B) : ConcreteDegreeTwo q ⥤ ConcreteDegreeOne q :=
  concreteCechSelectPair q (0 : Fin 3) (1 : Fin 3)

/-- The `(1,2)` face of a concrete triple overlap. -/
abbrev concreteTripleFace12 (q : U ⥤ B) : ConcreteDegreeTwo q ⥤ ConcreteDegreeOne q :=
  concreteCechSelectPair q (1 : Fin 3) (2 : Fin 3)

/-- The `(0,2)` face of a concrete triple overlap. -/
abbrev concreteTripleFace02 (q : U ⥤ B) : ConcreteDegreeTwo q ⥤ ConcreteDegreeOne q :=
  concreteCechSelectPair q (0 : Fin 3) (2 : Fin 3)

@[simp] theorem concretePairLeft_comp_base (q : U ⥤ B) :
    concretePairLeft q ⋙ ConcreteCechDegree.baseFunctor q 0 =
      ConcreteCechDegree.baseFunctor q 1 := rfl

@[simp] theorem concretePairRight_comp_base (q : U ⥤ B) :
    concretePairRight q ⋙ ConcreteCechDegree.baseFunctor q 0 =
      ConcreteCechDegree.baseFunctor q 1 := rfl

@[simp] theorem concreteDiagonal_comp_base (q : U ⥤ B) :
    concreteDiagonal q ⋙ ConcreteCechDegree.baseFunctor q 1 =
      ConcreteCechDegree.baseFunctor q 0 := rfl

@[simp] theorem concreteTripleFace01_comp_base (q : U ⥤ B) :
    concreteTripleFace01 q ⋙ ConcreteCechDegree.baseFunctor q 1 =
      ConcreteCechDegree.baseFunctor q 2 := rfl

@[simp] theorem concreteTripleFace12_comp_base (q : U ⥤ B) :
    concreteTripleFace12 q ⋙ ConcreteCechDegree.baseFunctor q 1 =
      ConcreteCechDegree.baseFunctor q 2 := rfl

@[simp] theorem concreteTripleFace02_comp_base (q : U ⥤ B) :
    concreteTripleFace02 q ⋙ ConcreteCechDegree.baseFunctor q 1 =
      ConcreteCechDegree.baseFunctor q 2 := rfl

@[simp] theorem concreteTriple_source (q : U ⥤ B) :
    concreteTripleFace02 q ⋙ concretePairLeft q =
      concreteTripleFace01 q ⋙ concretePairLeft q := rfl

@[simp] theorem concreteTriple_middle (q : U ⥤ B) :
    concreteTripleFace01 q ⋙ concretePairRight q =
      concreteTripleFace12 q ⋙ concretePairLeft q := rfl

@[simp] theorem concreteTriple_target (q : U ⥤ B) :
    concreteTripleFace12 q ⋙ concretePairRight q =
      concreteTripleFace02 q ⋙ concretePairRight q := rfl

/-- A concrete degree-zero chart with an explicitly named common base. -/
abbrev concreteZero (q : U ⥤ B) (b : B) (u : U) (hu : q.obj u = b) : ConcreteDegreeZero q where
  base := b
  coordinate := fun _ => u
  coordinate_eq := fun _ => hu

/-- A concrete pair with an explicitly named common base. -/
abbrev concretePair (q : U ⥤ B) (b : B)
    (u₀ : U) (hu₀ : q.obj u₀ = b) (u₁ : U) (hu₁ : q.obj u₁ = b) : ConcreteDegreeOne q where
  base := b
  coordinate := fun i => Fin.cases u₀ (fun _ => u₁) i
  coordinate_eq := fun i => Fin.cases hu₀ (fun _ => hu₁) i

/-- A concrete triple with an explicitly named common base. -/
abbrev concreteTriple (q : U ⥤ B) (b : B)
    (u₀ : U) (hu₀ : q.obj u₀ = b) (u₁ : U) (hu₁ : q.obj u₁ = b) (u₂ : U) (hu₂ : q.obj u₂ = b) :
    ConcreteDegreeTwo q where
  base := b
  coordinate := fun i => Fin.cases u₀ (fun j => Fin.cases u₁ (fun _ => u₂) j) i
  coordinate_eq := fun i => Fin.cases hu₀ (fun j => Fin.cases hu₁ (fun _ => hu₂) j) i

@[simp] theorem concretePair_left {q : U ⥤ B} (b : B)
    (u₀ : U) (hu₀ : q.obj u₀ = b) (u₁ : U) (hu₁ : q.obj u₁ = b) :
    (concretePairLeft q).obj (concretePair q b u₀ hu₀ u₁ hu₁) = concreteZero q b u₀ hu₀ := rfl

@[simp] theorem concretePair_right {q : U ⥤ B} (b : B)
    (u₀ : U) (hu₀ : q.obj u₀ = b) (u₁ : U) (hu₁ : q.obj u₁ = b) :
    (concretePairRight q).obj (concretePair q b u₀ hu₀ u₁ hu₁) = concreteZero q b u₁ hu₁ := rfl

@[simp] theorem concreteTriple_face01 {q : U ⥤ B} (b : B)
    (u₀ : U) (hu₀ : q.obj u₀ = b) (u₁ : U) (hu₁ : q.obj u₁ = b) (u₂ : U) (hu₂ : q.obj u₂ = b) :
    (concreteTripleFace01 q).obj (concreteTriple q b u₀ hu₀ u₁ hu₁ u₂ hu₂) =
      concretePair q b u₀ hu₀ u₁ hu₁ :=
  concreteCechDegree_ext _ _ rfl fun i => by fin_cases i <;> rfl

@[simp] theorem concreteTriple_face12 {q : U ⥤ B} (b : B)
    (u₀ : U) (hu₀ : q.obj u₀ = b) (u₁ : U) (hu₁ : q.obj u₁ = b) (u₂ : U) (hu₂ : q.obj u₂ = b) :
    (concreteTripleFace12 q).obj (concreteTriple q b u₀ hu₀ u₁ hu₁ u₂ hu₂) =
      concretePair q b u₁ hu₁ u₂ hu₂ := rfl

@[simp] theorem concreteTriple_face02 {q : U ⥤ B} (b : B)
    (u₀ : U) (hu₀ : q.obj u₀ = b) (u₁ : U) (hu₁ : q.obj u₁ = b) (u₂ : U) (hu₂ : q.obj u₂ = b) :
    (concreteTripleFace02 q).obj (concreteTriple q b u₀ hu₀ u₁ hu₁ u₂ hu₂) =
      concretePair q b u₀ hu₀ u₂ hu₂ :=
  concreteCechDegree_ext _ _ rfl fun i => by fin_cases i <;> rfl

/-! ### 1.5 Concrete Čech Descent Groupoid & Global Restriction -/

/-- The transport law pulled back to one strict common-base degree. -/
abbrev ConcreteDegreeTransport (q : U ⥤ B)
    (E : NormalizedGroupoidTransport.{u, u, uF, vF} B) (n : ℕ) :=
  E.pullback (ConcreteCechDegree.baseFunctor q n)

/-- Cartesian sections on one strict common-base degree. -/
abbrev ConcreteDegreeSection (q : U ⥤ B)
    (E : NormalizedGroupoidTransport.{u, u, uF, vF} B) (n : ℕ) :=
  CartesianSectionGroupoid (ConcreteDegreeTransport q E n)

/-- Descent data in the strict common-base presentation: a degree-zero cartesian section equipped
with natural overlap isomorphisms satisfying diagonal unit and triple cocycle equations. -/
structure ConcreteCechDescentGroupoid (q : U ⥤ B)
    (E : NormalizedGroupoidTransport.{u, u, uF, vF} B) where
  upstairs : ConcreteDegreeSection q E 0
  overlap :
    ∀ x : ConcreteDegreeOne q,
      upstairs.obj ((concretePairLeft q).obj x) ≅ upstairs.obj ((concretePairRight q).obj x)
  overlap_naturality :
    ∀ {x y : ConcreteDegreeOne q} (f : x ⟶ y),
      (E.transport f.base).map (overlap y).hom ≫
          (upstairs.comparison ((concretePairRight q).map f)).hom =
        (upstairs.comparison ((concretePairLeft q).map f)).hom ≫ (overlap x).hom
  diagonal_unit :
    ∀ x : ConcreteDegreeZero q, (overlap ((concreteDiagonal q).obj x)).hom = 𝟙 _
  triple_cocycle :
    ∀ x : ConcreteDegreeTwo q,
      (overlap ((concreteTripleFace01 q).obj x)).hom ≫
          (overlap ((concreteTripleFace12 q).obj x)).hom =
        (overlap ((concreteTripleFace02 q).obj x)).hom

namespace ConcreteCechDescentGroupoid

variable {q : U ⥤ B} {E : NormalizedGroupoidTransport.{u, u, uF, vF} B}

/-- A compatible invertible modification of concrete descent data. -/
structure Hom (source target : ConcreteCechDescentGroupoid q E) where
  upstairs : source.upstairs ≅ target.upstairs
  overlap_compatibility :
    ∀ x : ConcreteDegreeOne q,
      (upstairs.hom.app ((concretePairLeft q).obj x)).hom ≫ (target.overlap x).hom =
        (source.overlap x).hom ≫ (upstairs.hom.app ((concretePairRight q).obj x)).hom

@[ext]
theorem Hom.ext {source target : ConcreteCechDescentGroupoid q E}
    (first second : Hom source target) (h : first.upstairs.hom = second.upstairs.hom) :
    first = second := by
  cases first; cases second
  cases Iso.ext h
  rfl

def id (descent : ConcreteCechDescentGroupoid q E) : Hom descent descent where
  upstairs := Iso.refl _
  overlap_compatibility x := by
    change 𝟙 _ ≫ (descent.overlap x).hom = (descent.overlap x).hom ≫ 𝟙 _
    simp

def comp {first second third : ConcreteCechDescentGroupoid q E}
    (eta : Hom first second) (theta : Hom second third) : Hom first third where
  upstairs := eta.upstairs ≪≫ theta.upstairs
  overlap_compatibility x := by
    change ((eta.upstairs.hom.app ((concretePairLeft q).obj x)).hom ≫
        (theta.upstairs.hom.app ((concretePairLeft q).obj x)).hom) ≫ (third.overlap x).hom =
      (first.overlap x).hom ≫ ((eta.upstairs.hom.app ((concretePairRight q).obj x)).hom ≫
        (theta.upstairs.hom.app ((concretePairRight q).obj x)).hom)
    rw [Category.assoc, theta.overlap_compatibility x, ← Category.assoc,
      eta.overlap_compatibility x, Category.assoc]

set_option backward.isDefEq.respectTransparency false in
def inv {source target : ConcreteCechDescentGroupoid q E}
    (eta : Hom source target) : Hom target source where
  upstairs := eta.upstairs.symm
  overlap_compatibility x := by
    have leftInv :
        (eta.upstairs.symm.hom.app ((concretePairLeft q).obj x)).hom ≫
          (eta.upstairs.hom.app ((concretePairLeft q).obj x)).hom = 𝟙 _ :=
      congrArg (fun k => (k.app ((concretePairLeft q).obj x)).hom) eta.upstairs.inv_hom_id
    have rightInv :
        (eta.upstairs.symm.hom.app ((concretePairRight q).obj x)).hom ≫
          (eta.upstairs.hom.app ((concretePairRight q).obj x)).hom = 𝟙 _ :=
      congrArg (fun k => (k.app ((concretePairRight q).obj x)).hom) eta.upstairs.inv_hom_id
    apply (cancel_mono (eta.upstairs.hom.app ((concretePairRight q).obj x)).hom).1
    simp only [Category.assoc]
    rw [← eta.overlap_compatibility x, ← Category.assoc, leftInv, Category.id_comp,
      rightInv, Category.comp_id]

instance category : Category (ConcreteCechDescentGroupoid q E) where
  Hom := Hom
  id := id
  comp := comp
  id_comp _ := Hom.ext _ _ (by simp [id, comp])
  comp_id _ := Hom.ext _ _ (by simp [id, comp])
  assoc _ _ _ := Hom.ext _ _ (by simp [comp])

instance groupoid : Groupoid (ConcreteCechDescentGroupoid q E) where
  inv := inv
  inv_comp f := Hom.ext _ _ (by change f.upstairs.inv ≫ f.upstairs.hom = 𝟙 _; simp)
  comp_inv f := Hom.ext _ _ (by change f.upstairs.hom ≫ f.upstairs.inv = 𝟙 _; simp)

/-- Forget concrete descent data to its degree-zero cartesian section. -/
def upstairsFunctor : ConcreteCechDescentGroupoid q E ⥤ ConcreteDegreeSection q E 0 where
  obj descent := descent.upstairs
  map eta := eta.upstairs.hom
  map_id _ := rfl
  map_comp _ _ := rfl

end ConcreteCechDescentGroupoid

variable {q : U ⥤ B} {E : NormalizedGroupoidTransport.{u, u, uF, vF} B}

/-- The concrete descent object obtained from one global cartesian section. -/
def concreteCechRestrictionObject (sigma : CartesianSectionGroupoid E) :
    ConcreteCechDescentGroupoid q E where
  upstairs := (cartesianSectionRestriction E (ConcreteCechDegree.baseFunctor q 0)).obj sigma
  overlap := fun _ => Iso.refl _
  overlap_naturality f := by
    change (E.transport f.base).map (𝟙 _) ≫ (sigma.comparison f.base).hom =
      (sigma.comparison f.base).hom ≫ 𝟙 _
    simp
  diagonal_unit _ := rfl
  triple_cocycle x := by change (𝟙 (sigma.obj x.base)) ≫ 𝟙 _ = 𝟙 _; simp

/-- Canonical restriction from global cartesian sections to strict common-base descent data. -/
def concreteCechRestrictionFunctor :
    CartesianSectionGroupoid E ⥤ ConcreteCechDescentGroupoid q E where
  obj := concreteCechRestrictionObject
  map eta :=
    { upstairs := asIso ((cartesianSectionRestriction E (ConcreteCechDegree.baseFunctor q 0)).map eta)
      overlap_compatibility x := by
        change (eta.app x.base).hom ≫ 𝟙 _ = 𝟙 _ ≫ (eta.app x.base).hom; simp }
  map_id sigma := ConcreteCechDescentGroupoid.Hom.ext _ _ <| by
    change (cartesianSectionRestriction E (ConcreteCechDegree.baseFunctor q 0)).map (𝟙 sigma) =
      (Iso.refl _).hom
    rw [(cartesianSectionRestriction E (ConcreteCechDegree.baseFunctor q 0)).map_id]; rfl
  map_comp eta theta := ConcreteCechDescentGroupoid.Hom.ext _ _ <| by
    change (cartesianSectionRestriction E (ConcreteCechDegree.baseFunctor q 0)).map (eta ≫ theta) =
      (asIso ((cartesianSectionRestriction E (ConcreteCechDegree.baseFunctor q 0)).map eta) ≪≫
        asIso ((cartesianSectionRestriction E (ConcreteCechDegree.baseFunctor q 0)).map theta)).hom
    rw [(cartesianSectionRestriction E (ConcreteCechDegree.baseFunctor q 0)).map_comp]
    simp only [Iso.trans_hom, asIso_hom]

@[simp]
theorem concreteCechRestriction_comp_upstairs :
    concreteCechRestrictionFunctor (q := q) (E := E) ⋙
        ConcreteCechDescentGroupoid.upstairsFunctor =
      cartesianSectionRestriction E (ConcreteCechDegree.baseFunctor q 0) := rfl

/-- Forget the overlap, unit, and cocycle on literal Čech descent data. -/
def CechDescentGroupoid.upstairsFunctor (R : CechSectionRestrictionData q E) :
    CechDescentGroupoid R ⥤ R.Upstairs where
  obj descent := descent.upstairs
  map eta := eta.upstairs.hom
  map_id _ := rfl
  map_comp _ _ := rfl

/-- Compare one face-restricted global section with the ambient global section. -/
def faceRestrictedGlobalToAmbient {n : ℕ} (R : CechSectionRestrictionData q E)
    (baseMap : cechDegree q n ⥤ cechDegree q 0) (face : DegreeFaceRestriction q E 0 n baseMap)
    (sigma : CartesianSectionGroupoid E) (x : cechDegree q n) :
    (face.functor.obj (R.globalRestriction.functor.obj sigma)).obj x ≅
      sigma.obj ((degreeAugmentation q n).obj x) :=
  (face.evaluationIso x).app (R.globalRestriction.functor.obj sigma) ≪≫
    (E.transport (face.augmentationIso.inv.app x)).mapIso
      ((R.globalRestriction.evaluationIso (baseMap.obj x)).app sigma) ≪≫
    sigma.comparison (face.augmentationIso.inv.app x)

/-- The canonical overlap isomorphism at a degree-one Čech object forced by a global section. -/
def canonicalGlobalOverlapComponent (R : CechSectionRestrictionData q E)
    (sigma : CartesianSectionGroupoid E) (x : degreeOne q) :
    (R.pairLeftRestriction.functor.obj (R.globalRestriction.functor.obj sigma)).obj x ≅
      (R.pairRightRestriction.functor.obj (R.globalRestriction.functor.obj sigma)).obj x :=
  faceRestrictedGlobalToAmbient R (pairLeft q).toFunctor R.pairLeftRestriction sigma x ≪≫
    (faceRestrictedGlobalToAmbient R (pairRight q).toFunctor R.pairRightRestriction sigma x).symm

/-- Coherence witness that a formation-level restriction diagram carries the canonical
global overlap satisfying diagonal unit and triple cocycle laws. -/
structure CanonicalCechRestrictionData (R : CechSectionRestrictionData q E) where
  globalPairComparison :
    R.globalRestriction.functor ⋙ R.pairLeftRestriction.functor ≅
      R.globalRestriction.functor ⋙ R.pairRightRestriction.functor
  globalPairComparison_component :
    ∀ (sigma : CartesianSectionGroupoid E) (x : degreeOne q),
      (globalPairComparison.app sigma).hom.app x = canonicalGlobalOverlapComponent R sigma x
  diagonal_unit :
    ∀ sigma : CartesianSectionGroupoid E,
      R.diagonalPath (R.globalRestriction.functor.obj sigma) (globalPairComparison.app sigma) =
        𝟙 (R.globalRestriction.functor.obj sigma)
  triple_cocycle :
    ∀ sigma : CartesianSectionGroupoid E,
      R.tripleCompositePath (R.globalRestriction.functor.obj sigma)
          (globalPairComparison.app sigma) =
        R.tripleDirectPath (R.globalRestriction.functor.obj sigma) (globalPairComparison.app sigma)

namespace CanonicalCechRestrictionData

variable {R : CechSectionRestrictionData q E} (C : CanonicalCechRestrictionData R)

/-- The canonical descent object associated to a global cartesian section. -/
def descentObject (sigma : CartesianSectionGroupoid E) : CechDescentGroupoid R where
  upstairs := R.globalRestriction.functor.obj sigma
  overlap := C.globalPairComparison.app sigma
  diagonal_unit := C.diagonal_unit sigma
  triple_cocycle := C.triple_cocycle sigma

/-- The canonical global-to-Čech-descent functor. -/
def restrictionFunctor : CartesianSectionGroupoid E ⥤ CechDescentGroupoid R where
  obj := C.descentObject
  map eta :=
    { upstairs := asIso (R.globalRestriction.functor.map eta)
      overlap_compatibility := C.globalPairComparison.hom.naturality eta }
  map_id sigma := CechDescentGroupoid.Hom.ext _ _ <| by
    change R.globalRestriction.functor.map (𝟙 sigma) = (Iso.refl _).hom
    rw [R.globalRestriction.functor.map_id]; rfl
  map_comp eta theta := CechDescentGroupoid.Hom.ext _ _ <| by
    change R.globalRestriction.functor.map (eta ≫ theta) =
      (asIso (R.globalRestriction.functor.map eta) ≪≫
        asIso (R.globalRestriction.functor.map theta)).hom
    rw [R.globalRestriction.functor.map_comp]
    simp only [Iso.trans_hom, asIso_hom]

/-- Forgetting descent data after canonical restriction recovers global restriction literally. -/
theorem restrictionFunctor_comp_upstairs :
    C.restrictionFunctor ⋙ CechDescentGroupoid.upstairsFunctor R =
      R.globalRestriction.functor := rfl

/-- Every concrete pair component of canonical restriction is the forced ambient comparison. -/
theorem restrictionFunctor_overlapComponent (sigma : CartesianSectionGroupoid E)
    (x : degreeOne q) :
    (C.restrictionFunctor.obj sigma).overlapComponent x =
      canonicalGlobalOverlapComponent R sigma x :=
  C.globalPairComparison_component sigma x

end CanonicalCechRestrictionData

/-! ### 1.6 Selected Cover Lifts, Overlap Cocycle Transport & Constructive Effective Descent -/

namespace SelectedFiniteEffectiveCover

variable {q : U ⥤ B} (cover : SelectedFiniteEffectiveCover q)

/-- One selected cover object over each base object. -/
def selectedObject (b : B) : U := (cover.objectSurjective b).choose

/-- The selected object's exact base equality. -/
theorem map_selectedObject (b : B) : q.obj (cover.selectedObject b) = b :=
  (cover.objectSurjective b).choose_spec

/-- The selected outgoing lift of a base arrow starting at `selectedObject source`. -/
def selectedBaseLift {source target : B} (f : source ⟶ target) :
    OutgoingLift q (eqToHom (cover.map_selectedObject source) ≫ f) :=
  cover.selectedOutgoingLift (cover.selectedObject source) target
    (eqToHom (cover.map_selectedObject source) ≫ f)

/-- The literal identity lift at a selected cover object. -/
def identityBaseLift (b : B) :
    OutgoingLift q (eqToHom (cover.map_selectedObject b) ≫ 𝟙 b) where
  target := cover.selectedObject b
  target_eq := cover.map_selectedObject b
  hom := 𝟙 _
  map_hom := by simp

/-- Unique-lift normalization identifies `selectedBaseLift (𝟙 b)` with `identityBaseLift b`. -/
theorem selectedBaseLift_id (b : B) :
    cover.selectedBaseLift (𝟙 b) = cover.identityBaseLift b :=
  (cover.outgoingLift_eq_selected (cover.selectedObject b) b
    (eqToHom (cover.map_selectedObject b) ≫ 𝟙 b) (cover.identityBaseLift b)).symm

/-- Continue a selected lift of `f` by lifting `g` from its actual target. -/
def continuedBaseLift {a b c : B} (f : a ⟶ b) (g : b ⟶ c) :
    OutgoingLift q (eqToHom (cover.selectedBaseLift f).target_eq ≫ g) :=
  cover.selectedOutgoingLift (cover.selectedBaseLift f).target c
    (eqToHom (cover.selectedBaseLift f).target_eq ≫ g)

/-- Composite of `selectedBaseLift f` and `continuedBaseLift f g` packaged as a lift of `f ≫ g`. -/
def compositeBaseLiftCandidate {a b c : B} (f : a ⟶ b) (g : b ⟶ c) :
    OutgoingLift q (eqToHom (cover.map_selectedObject a) ≫ (f ≫ g)) where
  target := (cover.continuedBaseLift f g).target
  target_eq := (cover.continuedBaseLift f g).target_eq
  hom := (cover.selectedBaseLift f).hom ≫ (cover.continuedBaseLift f g).hom
  map_hom := by
    rw [q.map_comp, Category.assoc, (cover.continuedBaseLift f g).map_hom, ← Category.assoc,
      (cover.selectedBaseLift f).map_hom]
    simp only [Category.assoc]

/-- Unique outgoing lifting identifies the composite candidate with `selectedBaseLift (f ≫ g)`. -/
theorem compositeBaseLiftCandidate_eq_selected {a b c : B} (f : a ⟶ b) (g : b ⟶ c) :
    cover.compositeBaseLiftCandidate f g = cover.selectedBaseLift (f ≫ g) :=
  cover.outgoingLift_eq_selected (cover.selectedObject a) c
    (eqToHom (cover.map_selectedObject a) ≫ (f ≫ g)) (cover.compositeBaseLiftCandidate f g)

abbrev selectedConcreteZero (b : B) : ConcreteDegreeZero q :=
  concreteZero q b (cover.selectedObject b) (cover.map_selectedObject b)

abbrev liftTargetZero {source target : B} (f : source ⟶ target)
    (lift : OutgoingLift q (eqToHom (cover.map_selectedObject source) ≫ f)) :
    ConcreteDegreeZero q :=
  concreteZero q target lift.target lift.target_eq

abbrev liftPair {source target : B} (f : source ⟶ target)
    (lift : OutgoingLift q (eqToHom (cover.map_selectedObject source) ≫ f)) :
    ConcreteDegreeOne q :=
  concretePair q target lift.target lift.target_eq
    (cover.selectedObject target) (cover.map_selectedObject target)

abbrev selectedLiftTargetZero {source target : B} (f : source ⟶ target) : ConcreteDegreeZero q :=
  cover.liftTargetZero f (cover.selectedBaseLift f)

abbrev selectedLiftPair {source target : B} (f : source ⟶ target) : ConcreteDegreeOne q :=
  cover.liftPair f (cover.selectedBaseLift f)

@[simp] theorem liftPair_left {source target : B} (f : source ⟶ target)
    (lift : OutgoingLift q (eqToHom (cover.map_selectedObject source) ≫ f)) :
    (concretePairLeft q).obj (cover.liftPair f lift) = cover.liftTargetZero f lift := rfl

@[simp] theorem liftPair_right {source target : B} (f : source ⟶ target)
    (lift : OutgoingLift q (eqToHom (cover.map_selectedObject source) ≫ f)) :
    (concretePairRight q).obj (cover.liftPair f lift) = cover.selectedConcreteZero target := rfl

@[simp] theorem selectedLiftPair_left {source target : B} (f : source ⟶ target) :
    (concretePairLeft q).obj (cover.selectedLiftPair f) = cover.selectedLiftTargetZero f := rfl

@[simp] theorem selectedLiftPair_right {source target : B} (f : source ⟶ target) :
    (concretePairRight q).obj (cover.selectedLiftPair f) = cover.selectedConcreteZero target := rfl

def selectedPointPair (x : ConcreteDegreeZero q) : ConcreteDegreeOne q :=
  concretePair q x.base (cover.selectedObject x.base) (cover.map_selectedObject x.base)
    (x.coordinate (0 : Fin 1)) (x.coordinate_eq (0 : Fin 1))

@[simp] theorem selectedPointPair_left (x : ConcreteDegreeZero q) :
    (concretePairLeft q).obj (cover.selectedPointPair x) = cover.selectedConcreteZero x.base := rfl

@[simp] theorem selectedPointPair_right (x : ConcreteDegreeZero q) :
    (concretePairRight q).obj (cover.selectedPointPair x) = x :=
  concreteCechDegree_ext _ _ rfl fun i => by fin_cases i; rfl

theorem selectedPointRightObjectEq {E : NormalizedGroupoidTransport.{u, u, uF, vF} B}
    (descent : ConcreteCechDescentGroupoid q E) (x : ConcreteDegreeZero q) :
    descent.upstairs.obj ((concretePairRight q).obj (cover.selectedPointPair x)) =
      descent.upstairs.obj x := by
  have h := congrArg
    (fun y : ConcreteDegreeZero q =>
      (⟨y, descent.upstairs.obj y⟩ :
        Σ z : ConcreteDegreeZero q, (ConcreteDegreeTransport q E 0).Fiber z))
    (cover.selectedPointPair_right x)
  exact eq_of_heq (Sigma.mk.inj_iff.mp h).2

def selectedPointOverlap {E : NormalizedGroupoidTransport.{u, u, uF, vF} B}
    (descent : ConcreteCechDescentGroupoid q E) (x : ConcreteDegreeZero q) :
    descent.upstairs.obj (cover.selectedConcreteZero x.base) ≅ descent.upstairs.obj x :=
  descent.overlap (cover.selectedPointPair x) ≪≫ eqToIso (cover.selectedPointRightObjectEq descent x)

abbrev liftZeroHom {source target : B} (f : source ⟶ target)
    (lift : OutgoingLift q (eqToHom (cover.map_selectedObject source) ≫ f)) :
    cover.selectedConcreteZero source ⟶ cover.liftTargetZero f lift where
  base := f
  coordinate := fun _ => lift.hom
  commutes _ := lift.map_hom

abbrev selectedLiftZeroHom {source target : B} (f : source ⟶ target) :
    cover.selectedConcreteZero source ⟶ cover.selectedLiftTargetZero f :=
  cover.liftZeroHom f (cover.selectedBaseLift f)

abbrev selectedPointNaturalityTargetPair {x y : ConcreteDegreeZero q} (h : x ⟶ y) :
    ConcreteDegreeOne q :=
  concretePair q y.base (cover.selectedBaseLift h.base).target
    (cover.selectedBaseLift h.base).target_eq
    (y.coordinate (0 : Fin 1)) (y.coordinate_eq (0 : Fin 1))

@[simp] theorem selectedPointNaturalityTargetPair_left {x y : ConcreteDegreeZero q} (h : x ⟶ y) :
    (concretePairLeft q).obj (cover.selectedPointNaturalityTargetPair h) =
      cover.selectedLiftTargetZero h.base := rfl

@[simp] theorem selectedPointNaturalityTargetPair_right {x y : ConcreteDegreeZero q} (h : x ⟶ y) :
    (concretePairRight q).obj (cover.selectedPointNaturalityTargetPair h) = y :=
  concreteCechDegree_ext _ _ rfl fun i => by fin_cases i; rfl

abbrev selectedPointNaturalityPairHom {x y : ConcreteDegreeZero q} (h : x ⟶ y) :
    cover.selectedPointPair x ⟶ cover.selectedPointNaturalityTargetPair h where
  base := h.base
  coordinate i := Fin.cases (cover.selectedBaseLift h.base).hom (fun _ => h.coordinate (0 : Fin 1)) i
  commutes i := by
    fin_cases i
    · exact (cover.selectedBaseLift h.base).map_hom
    · exact h.commutes (0 : Fin 1)

@[simp] theorem selectedPointNaturalityPairHom_left {x y : ConcreteDegreeZero q} (h : x ⟶ y) :
    (concretePairLeft q).map (cover.selectedPointNaturalityPairHom h) =
      cover.selectedLiftZeroHom h.base :=
  ConcreteCechDegree.Hom.ext _ _ rfl fun _ => rfl

abbrev selectedPointCocycleTriple {x y : ConcreteDegreeZero q} (h : x ⟶ y) :
    ConcreteDegreeTwo q :=
  concreteTriple q y.base (cover.selectedBaseLift h.base).target
    (cover.selectedBaseLift h.base).target_eq
    (cover.selectedObject y.base) (cover.map_selectedObject y.base)
    (y.coordinate (0 : Fin 1)) (y.coordinate_eq (0 : Fin 1))

@[simp] theorem selectedPointCocycleTriple_face01 {x y : ConcreteDegreeZero q} (h : x ⟶ y) :
    (concreteTripleFace01 q).obj (cover.selectedPointCocycleTriple h) =
      cover.selectedLiftPair h.base := rfl

@[simp] theorem selectedPointCocycleTriple_face12 {x y : ConcreteDegreeZero q} (h : x ⟶ y) :
    (concreteTripleFace12 q).obj (cover.selectedPointCocycleTriple h) =
      cover.selectedPointPair y := rfl

@[simp] theorem selectedPointCocycleTriple_face02 {x y : ConcreteDegreeZero q} (h : x ⟶ y) :
    (concreteTripleFace02 q).obj (cover.selectedPointCocycleTriple h) =
      cover.selectedPointNaturalityTargetPair h := rfl

theorem overlap_naturality_selectedPoint {E : NormalizedGroupoidTransport.{u, u, uF, vF} B}
    (descent : ConcreteCechDescentGroupoid q E) {x y : ConcreteDegreeZero q} (h : x ⟶ y) :
    (E.transport h.base).map (descent.overlap (cover.selectedPointNaturalityTargetPair h)).hom ≫
        (descent.upstairs.comparison
          ((concretePairRight q).map (cover.selectedPointNaturalityPairHom h))).hom =
      (descent.upstairs.comparison (cover.selectedLiftZeroHom h.base)).hom ≫
        (descent.overlap (cover.selectedPointPair x)).hom := by
  have nat := descent.overlap_naturality (cover.selectedPointNaturalityPairHom h)
  cases cover.selectedPointNaturalityPairHom_left h
  exact nat

theorem overlap_cocycle_selectedPoint {E : NormalizedGroupoidTransport.{u, u, uF, vF} B}
    (descent : ConcreteCechDescentGroupoid q E) {x y : ConcreteDegreeZero q} (h : x ⟶ y) :
    (descent.overlap (cover.selectedLiftPair h.base)).hom ≫
        (descent.overlap (cover.selectedPointPair y)).hom =
      (descent.overlap (cover.selectedPointNaturalityTargetPair h)).hom :=
  descent.triple_cocycle (cover.selectedPointCocycleTriple h)

abbrev selectedPointCompatibilityTriple (pair : ConcreteDegreeOne q) : ConcreteDegreeTwo q :=
  concreteTriple q pair.base
    (cover.selectedObject pair.base) (cover.map_selectedObject pair.base)
    (pair.coordinate (0 : Fin 2)) (pair.coordinate_eq (0 : Fin 2))
    (pair.coordinate (1 : Fin 2)) (pair.coordinate_eq (1 : Fin 2))

@[simp] theorem selectedPointCompatibilityTriple_face01 (pair : ConcreteDegreeOne q) :
    (concreteTripleFace01 q).obj (cover.selectedPointCompatibilityTriple pair) =
      cover.selectedPointPair ((concretePairLeft q).obj pair) := rfl

@[simp] theorem selectedPointCompatibilityTriple_face12 (pair : ConcreteDegreeOne q) :
    (concreteTripleFace12 q).obj (cover.selectedPointCompatibilityTriple pair) = pair :=
  concreteCechDegree_ext _ _ rfl fun i => by fin_cases i <;> rfl

@[simp] theorem selectedPointCompatibilityTriple_face02 (pair : ConcreteDegreeOne q) :
    (concreteTripleFace02 q).obj (cover.selectedPointCompatibilityTriple pair) =
      cover.selectedPointPair ((concretePairRight q).obj pair) := rfl

/-- Cocycle triangle expressing compatibility of selected-point components with any overlap. -/
theorem overlap_cocycle_selectedPointCompatibility
    {E : NormalizedGroupoidTransport.{u, u, uF, vF} B}
    (descent : ConcreteCechDescentGroupoid q E) (pair : ConcreteDegreeOne q) :
    (descent.overlap (cover.selectedPointPair ((concretePairLeft q).obj pair))).hom ≫
        (descent.overlap pair).hom =
      (descent.overlap (cover.selectedPointPair ((concretePairRight q).obj pair))).hom := by
  cases pair with
  | mk pairBase pairCoordinate pairCoordinateEq =>
      obtain ⟨l, r, rfl⟩ : ∃ l r : U, pairCoordinate = fun i => Fin.cases l (fun _ => r) i :=
        ⟨pairCoordinate 0, pairCoordinate 1, funext fun i => by fin_cases i <;> rfl⟩
      let np : ConcreteDegreeOne q :=
        { base := pairBase, coordinate := fun i => Fin.cases l (fun _ => r) i,
          coordinate_eq := pairCoordinateEq }
      have cocycle := descent.triple_cocycle (cover.selectedPointCompatibilityTriple np)
      cases cover.selectedPointCompatibilityTriple_face01 np
      cases cover.selectedPointCompatibilityTriple_face12 np
      cases cover.selectedPointCompatibilityTriple_face02 np
      exact cocycle

set_option backward.isDefEq.respectTransparency false in
/-- Naturality and the triple cocycle combine into the raw selected-point interchange. -/
theorem overlap_interchange_selectedPoint
    {E : NormalizedGroupoidTransport.{u, u, uF, vF} B}
    (descent : ConcreteCechDescentGroupoid q E) {x y : ConcreteDegreeZero q} (h : x ⟶ y) :
    (E.transport h.base).map (descent.overlap (cover.selectedPointPair y)).hom ≫
        (descent.upstairs.comparison
          ((concretePairRight q).map (cover.selectedPointNaturalityPairHom h))).hom =
      (E.transport h.base).map (descent.overlap (cover.selectedLiftPair h.base)).inv ≫
          (descent.upstairs.comparison (cover.selectedLiftZeroHom h.base)).hom ≫
            (descent.overlap (cover.selectedPointPair x)).hom := by
  apply (cancel_epi ((E.transport h.base).map (descent.overlap (cover.selectedLiftPair h.base)).hom)).1
  rw [← Category.assoc, ← Functor.map_comp, cover.overlap_cocycle_selectedPoint descent h,
    cover.overlap_naturality_selectedPoint descent h, ← Category.assoc, ← Functor.map_comp,
    Iso.hom_inv_id, (E.transport h.base).map_id, Category.id_comp]

abbrev selectedPointNaturalityRightHom {x y : ConcreteDegreeZero q} (h : x ⟶ y) :
    (concretePairRight q).obj (cover.selectedPointPair x) ⟶
      (concretePairRight q).obj (cover.selectedPointNaturalityTargetPair h) :=
  (concretePairRight q).map (cover.selectedPointNaturalityPairHom h)

set_option backward.isDefEq.respectTransparency false in
/-- Degree-zero eta equalities transport the raw right-projection comparison to `h`. -/
theorem selectedPointComparison_transport
    {E : NormalizedGroupoidTransport.{u, u, uF, vF} B}
    (descent : ConcreteCechDescentGroupoid q E) {x y : ConcreteDegreeZero q} (h : x ⟶ y) :
    (E.transport h.base).map (eqToHom (cover.selectedPointRightObjectEq descent y)) ≫
        (descent.upstairs.comparison h).hom =
      (descent.upstairs.comparison (cover.selectedPointNaturalityRightHom h)).hom ≫
        eqToHom (cover.selectedPointRightObjectEq descent x) := by
  rcases x with ⟨xBase, xCoord, xEq⟩
  rcases y with ⟨yBase, yCoord, yEq⟩
  obtain ⟨xp, rfl⟩ : ∃ xp : U, xCoord = fun _ => xp :=
    ⟨xCoord 0, funext fun i => by fin_cases i; rfl⟩
  obtain ⟨yp, rfl⟩ : ∃ yp : U, yCoord = fun _ => yp :=
    ⟨yCoord 0, funext fun i => by fin_cases i; rfl⟩
  rcases h with ⟨hBase, hCoord, hComm⟩
  obtain ⟨hp, rfl⟩ : ∃ hp : xp ⟶ yp, hCoord = fun _ => hp :=
    ⟨hCoord 0, funext fun i => by fin_cases i; rfl⟩
  simp [selectedPointNaturalityRightHom, selectedPointNaturalityPairHom,
    selectedPointNaturalityTargetPair, selectedPointPair]
  congr 1

@[simp] theorem selectedLiftTargetZero_id (b : B) :
    cover.selectedLiftTargetZero (𝟙 b) = cover.selectedConcreteZero b :=
  concreteCechDegree_ext _ _ rfl fun _ => congrArg OutgoingLift.target (cover.selectedBaseLift_id b)

@[simp] theorem selectedLiftPair_id (b : B) :
    cover.selectedLiftPair (𝟙 b) = (concreteDiagonal q).obj (cover.selectedConcreteZero b) :=
  concreteCechDegree_ext _ _ rfl fun i => by
    fin_cases i
    · exact congrArg OutgoingLift.target (cover.selectedBaseLift_id b)
    · rfl

@[simp] theorem identityLiftPair (b : B) :
    cover.liftPair (𝟙 b) (cover.identityBaseLift b) =
      (concreteDiagonal q).obj (cover.selectedConcreteZero b) := rfl

@[simp] theorem identityLiftZeroHom (b : B) :
    cover.liftZeroHom (𝟙 b) (cover.identityBaseLift b) = 𝟙 (cover.selectedConcreteZero b) :=
  ConcreteCechDegree.Hom.ext _ _ rfl fun _ => rfl

abbrev compositeNaturalityTargetPair {a b c : B} (f : a ⟶ b) (g : b ⟶ c) : ConcreteDegreeOne q :=
  concretePair q c
    (cover.continuedBaseLift f g).target (cover.continuedBaseLift f g).target_eq
    (cover.selectedBaseLift g).target (cover.selectedBaseLift g).target_eq

@[simp] theorem compositeNaturalityTargetPair_left {a b c : B} (f : a ⟶ b) (g : b ⟶ c) :
    (concretePairLeft q).obj (cover.compositeNaturalityTargetPair f g) =
      cover.liftTargetZero (f ≫ g) (cover.compositeBaseLiftCandidate f g) := rfl

@[simp] theorem compositeNaturalityTargetPair_right {a b c : B} (f : a ⟶ b) (g : b ⟶ c) :
    (concretePairRight q).obj (cover.compositeNaturalityTargetPair f g) =
      cover.selectedLiftTargetZero g := rfl

abbrev compositeNaturalityPairHom {a b c : B} (f : a ⟶ b) (g : b ⟶ c) :
    cover.selectedLiftPair f ⟶ cover.compositeNaturalityTargetPair f g where
  base := g
  coordinate i := Fin.cases (cover.continuedBaseLift f g).hom (fun _ => (cover.selectedBaseLift g).hom) i
  commutes i := by
    fin_cases i
    · exact (cover.continuedBaseLift f g).map_hom
    · exact (cover.selectedBaseLift g).map_hom

abbrev compositeCocycleTriple {a b c : B} (f : a ⟶ b) (g : b ⟶ c) : ConcreteDegreeTwo q :=
  concreteTriple q c
    (cover.continuedBaseLift f g).target (cover.continuedBaseLift f g).target_eq
    (cover.selectedBaseLift g).target (cover.selectedBaseLift g).target_eq
    (cover.selectedObject c) (cover.map_selectedObject c)

@[simp] theorem compositeCocycleTriple_face01 {a b c : B} (f : a ⟶ b) (g : b ⟶ c) :
    (concreteTripleFace01 q).obj (cover.compositeCocycleTriple f g) =
      cover.compositeNaturalityTargetPair f g := rfl

@[simp] theorem compositeCocycleTriple_face12 {a b c : B} (f : a ⟶ b) (g : b ⟶ c) :
    (concreteTripleFace12 q).obj (cover.compositeCocycleTriple f g) =
      cover.selectedLiftPair g := rfl

@[simp] theorem compositeCocycleTriple_face02 {a b c : B} (f : a ⟶ b) (g : b ⟶ c) :
    (concreteTripleFace02 q).obj (cover.compositeCocycleTriple f g) =
      cover.liftPair (f ≫ g) (cover.compositeBaseLiftCandidate f g) := rfl

abbrev continuedLiftZeroHom {a b c : B} (f : a ⟶ b) (g : b ⟶ c) :
    cover.selectedLiftTargetZero f ⟶
      cover.liftTargetZero (f ≫ g) (cover.compositeBaseLiftCandidate f g) where
  base := g
  coordinate := fun _ => (cover.continuedBaseLift f g).hom
  commutes _ := (cover.continuedBaseLift f g).map_hom

theorem selectedLiftZeroHom_comp_continued {a b c : B} (f : a ⟶ b) (g : b ⟶ c) :
    cover.selectedLiftZeroHom f ≫ cover.continuedLiftZeroHom f g =
      cover.liftZeroHom (f ≫ g) (cover.compositeBaseLiftCandidate f g) :=
  ConcreteCechDegree.Hom.ext _ _ rfl fun _ => rfl

@[simp] theorem compositeNaturalityPairHom_left {a b c : B} (f : a ⟶ b) (g : b ⟶ c) :
    (concretePairLeft q).map (cover.compositeNaturalityPairHom f g) =
      cover.continuedLiftZeroHom f g :=
  ConcreteCechDegree.Hom.ext _ _ rfl fun _ => rfl

@[simp] theorem compositeNaturalityPairHom_right {a b c : B} (f : a ⟶ b) (g : b ⟶ c) :
    (concretePairRight q).map (cover.compositeNaturalityPairHom f g) =
      cover.selectedLiftZeroHom g :=
  ConcreteCechDegree.Hom.ext _ _ rfl fun _ => rfl

theorem overlap_naturality_composite {E : NormalizedGroupoidTransport.{u, u, uF, vF} B}
    (descent : ConcreteCechDescentGroupoid q E) {a b c : B} (f : a ⟶ b) (g : b ⟶ c) :
    (E.transport g).map (descent.overlap (cover.compositeNaturalityTargetPair f g)).hom ≫
        (descent.upstairs.comparison (cover.selectedLiftZeroHom g)).hom =
      (descent.upstairs.comparison (cover.continuedLiftZeroHom f g)).hom ≫
        (descent.overlap (cover.selectedLiftPair f)).hom := by
  have nat := descent.overlap_naturality (cover.compositeNaturalityPairHom f g)
  cases cover.compositeNaturalityPairHom_left f g
  cases cover.compositeNaturalityPairHom_right f g
  exact nat

theorem overlap_cocycle_composite {E : NormalizedGroupoidTransport.{u, u, uF, vF} B}
    (descent : ConcreteCechDescentGroupoid q E) {a b c : B} (f : a ⟶ b) (g : b ⟶ c) :
    (descent.overlap (cover.compositeNaturalityTargetPair f g)).hom ≫
        (descent.overlap (cover.selectedLiftPair g)).hom =
      (descent.overlap (cover.liftPair (f ≫ g) (cover.compositeBaseLiftCandidate f g))).hom :=
  descent.triple_cocycle (cover.compositeCocycleTriple f g)

set_option backward.isDefEq.respectTransparency false in
theorem overlap_naturality_composite_inv {E : NormalizedGroupoidTransport.{u, u, uF, vF} B}
    (descent : ConcreteCechDescentGroupoid q E) {a b c : B} (f : a ⟶ b) (g : b ⟶ c) :
    (descent.upstairs.comparison (cover.selectedLiftZeroHom g)).hom ≫
        (descent.overlap (cover.selectedLiftPair f)).inv =
      ((E.transport g).mapIso (descent.overlap (cover.compositeNaturalityTargetPair f g))).inv ≫
        (descent.upstairs.comparison (cover.continuedLiftZeroHom f g)).hom := by
  apply ((descent.overlap (cover.selectedLiftPair f)).comp_inv_eq).2
  rw [Category.assoc]
  symm
  apply (((E.transport g).mapIso (descent.overlap (cover.compositeNaturalityTargetPair f g))).inv_comp_eq).2
  exact (cover.overlap_naturality_composite descent f g).symm

theorem overlap_cocycle_composite_inv {E : NormalizedGroupoidTransport.{u, u, uF, vF} B}
    (descent : ConcreteCechDescentGroupoid q E) {a b c : B} (f : a ⟶ b) (g : b ⟶ c) :
    (descent.overlap (cover.selectedLiftPair g)).inv ≫
        (descent.overlap (cover.compositeNaturalityTargetPair f g)).inv =
      (descent.overlap (cover.liftPair (f ≫ g) (cover.compositeBaseLiftCandidate f g))).inv :=
  congrArg Iso.inv
    (Iso.ext (cover.overlap_cocycle_composite descent f g) :
      descent.overlap (cover.compositeNaturalityTargetPair f g) ≪≫
          descent.overlap (cover.selectedLiftPair g) =
        descent.overlap (cover.liftPair (f ≫ g) (cover.compositeBaseLiftCandidate f g)))

set_option backward.isDefEq.respectTransparency false in
theorem overlap_inverse_interchange_composite {E : NormalizedGroupoidTransport.{u, u, uF, vF} B}
    (descent : ConcreteCechDescentGroupoid q E) {a b c : B} (f : a ⟶ b) (g : b ⟶ c) :
    (E.transport g).map (descent.overlap (cover.selectedLiftPair g)).inv ≫
        (descent.upstairs.comparison (cover.selectedLiftZeroHom g)).hom ≫
        (descent.overlap (cover.selectedLiftPair f)).inv =
      (E.transport g).map
          (descent.overlap (cover.liftPair (f ≫ g) (cover.compositeBaseLiftCandidate f g))).inv ≫
        (descent.upstairs.comparison (cover.continuedLiftZeroHom f g)).hom := by
  rw [cover.overlap_naturality_composite_inv descent f g]
  simp only [Functor.mapIso_inv]
  rw [← Category.assoc, ← Functor.map_comp, cover.overlap_cocycle_composite_inv descent f g]

set_option backward.isDefEq.respectTransparency false in
theorem upstairs_comparison_composite_candidate {E : NormalizedGroupoidTransport.{u, u, uF, vF} B}
    (descent : ConcreteCechDescentGroupoid q E) {a b c : B} (f : a ⟶ b) (g : b ⟶ c) :
    (descent.upstairs.comparison
      (cover.liftZeroHom (f ≫ g) (cover.compositeBaseLiftCandidate f g))).hom =
      (E.compositor f g).hom.app
          (descent.upstairs.obj
            (cover.liftTargetZero (f ≫ g) (cover.compositeBaseLiftCandidate f g))) ≫
        (E.transport f).map (descent.upstairs.comparison (cover.continuedLiftZeroHom f g)).hom ≫
          (descent.upstairs.comparison (cover.selectedLiftZeroHom f)).hom := by
  cases cover.selectedLiftZeroHom_comp_continued f g
  change (descent.upstairs.comparison
      (cover.selectedLiftZeroHom f ≫ cover.continuedLiftZeroHom f g)).hom = _
  rw [descent.upstairs.composition, pullback_compositor_eq]
  simp [transportIsoOfEq, ConcreteCechDegree.baseFunctor]
  exact Category.id_comp _

/-- Restriction along the selected cover is faithful on cartesian section modifications. -/
theorem cartesianSectionRestriction_map_injective (cover : SelectedFiniteEffectiveCover q)
    {E : NormalizedGroupoidTransport.{u, u, uF, vF} B}
    {source target : CartesianSectionGroupoid E} :
    Function.Injective
      (fun eta : source ⟶ target => (cartesianSectionRestriction E q).map eta) := by
  intro eta theta h
  apply CartesianSectionGroupoid.Hom.ext
  intro b
  obtain ⟨u, rfl⟩ := cover.objectSurjective b
  exact congrArg (fun k => (k.app u).hom) h

/-- Canonical restriction to concrete Čech descent data is faithful on morphisms. -/
theorem concreteCechRestriction_map_injective (cover : SelectedFiniteEffectiveCover q)
    {E : NormalizedGroupoidTransport.{u, u, uF, vF} B}
    {source target : CartesianSectionGroupoid E} :
    Function.Injective
      (fun eta : source ⟶ target =>
        (concreteCechRestrictionFunctor (q := q) (E := E)).map eta) := by
  intro eta theta h
  apply CartesianSectionGroupoid.Hom.ext
  intro b
  exact congrArg (fun k => (k.upstairs.hom.app (cover.selectedConcreteZero b)).hom) h

private lemma overlap_hom_eq_of_strict {E : NormalizedGroupoidTransport.{u, u, uF, vF} B}
    {source target : CartesianSectionGroupoid E}
    (eta : concreteCechRestrictionObject (q := q) source ⟶
      concreteCechRestrictionObject (q := q) target)
    (p : ConcreteDegreeOne q) :
    (eta.upstairs.hom.app ((concretePairLeft q).obj p)).hom =
      (eta.upstairs.hom.app ((concretePairRight q).obj p)).hom := by
  have h := eta.overlap_compatibility p
  change (eta.upstairs.hom.app ((concretePairLeft q).obj p)).hom ≫ 𝟙 _ =
    𝟙 _ ≫ (eta.upstairs.hom.app ((concretePairRight q).obj p)).hom at h
  simpa only [Category.comp_id, Category.id_comp] using h

/-- The object of the glued global section over one base object. -/
def gluedObject {E : NormalizedGroupoidTransport.{u, u, uF, vF} B}
    (descent : ConcreteCechDescentGroupoid q E) (b : B) : E.Fiber b :=
  descent.upstairs.obj (cover.selectedConcreteZero b)

abbrev liftOverlap {E : NormalizedGroupoidTransport.{u, u, uF, vF} B}
    (descent : ConcreteCechDescentGroupoid q E) {source target : B} (f : source ⟶ target)
    (lift : OutgoingLift q (eqToHom (cover.map_selectedObject source) ≫ f)) :
    descent.upstairs.obj (cover.liftTargetZero f lift) ≅
      descent.upstairs.obj (cover.selectedConcreteZero target) :=
  descent.overlap (cover.liftPair f lift)

/-- Glued comparison isomorphism built from any supplied lift out of `selectedConcreteZero source`. -/
def gluedComparisonFromLift {E : NormalizedGroupoidTransport.{u, u, uF, vF} B}
    (descent : ConcreteCechDescentGroupoid q E) {source target : B} (f : source ⟶ target)
    (lift : OutgoingLift q (eqToHom (cover.map_selectedObject source) ≫ f)) :
    (E.transport f).obj (cover.gluedObject descent target) ≅ cover.gluedObject descent source :=
  (E.transport f).mapIso (cover.liftOverlap descent f lift).symm ≪≫
    descent.upstairs.comparison (cover.liftZeroHom f lift)

/-- Comparison isomorphism of the glued global section along a base arrow `f`. -/
def gluedComparison {E : NormalizedGroupoidTransport.{u, u, uF, vF} B}
    (descent : ConcreteCechDescentGroupoid q E) {source target : B} (f : source ⟶ target) :
    (E.transport f).obj (cover.gluedObject descent target) ≅ cover.gluedObject descent source :=
  cover.gluedComparisonFromLift descent f (cover.selectedBaseLift f)

set_option backward.isDefEq.respectTransparency false in
theorem gluedComparisonFromIdentityLift_hom {E : NormalizedGroupoidTransport.{u, u, uF, vF} B}
    (descent : ConcreteCechDescentGroupoid q E) (b : B) :
    (cover.gluedComparisonFromLift descent (𝟙 b) (cover.identityBaseLift b)).hom =
      (E.unitor b).hom.app (cover.gluedObject descent b) := by
  have hOverlap : cover.liftOverlap descent (𝟙 b) (cover.identityBaseLift b) = Iso.refl _ :=
    Iso.ext (descent.diagonal_unit (cover.selectedConcreteZero b))
  have hLocal :
      (descent.upstairs.comparison (cover.liftZeroHom (𝟙 b) (cover.identityBaseLift b))).hom =
        (E.unitor b).hom.app (cover.gluedObject descent b) := by
    cases cover.identityLiftZeroHom b
    change (descent.upstairs.comparison (𝟙 (cover.selectedConcreteZero b))).hom = _
    rw [descent.upstairs.identity, pullback_unitor_eq]
    simp [transportIsoOfEq, ConcreteCechDegree.baseFunctor, gluedObject]
    exact Category.id_comp _
  unfold gluedComparisonFromLift
  rw [hOverlap]
  change (E.transport (𝟙 b)).map (𝟙 _) ≫
      (descent.upstairs.comparison (cover.liftZeroHom (𝟙 b) (cover.identityBaseLift b))).hom = _
  rw [(E.transport (𝟙 b)).map_id, Category.id_comp, hLocal]

theorem gluedComparison_identity_hom {E : NormalizedGroupoidTransport.{u, u, uF, vF} B}
    (descent : ConcreteCechDescentGroupoid q E) (b : B) :
    (cover.gluedComparison descent (𝟙 b)).hom =
      (E.unitor b).hom.app (cover.gluedObject descent b) :=
  (congrArg (fun lift => (cover.gluedComparisonFromLift descent (𝟙 b) lift).hom)
    (cover.selectedBaseLift_id b)).trans (cover.gluedComparisonFromIdentityLift_hom descent b)

set_option backward.isDefEq.respectTransparency false in
theorem gluedComparisonFromCompositeCandidate_hom
    {E : NormalizedGroupoidTransport.{u, u, uF, vF} B}
    (descent : ConcreteCechDescentGroupoid q E) {a b c : B} (f : a ⟶ b) (g : b ⟶ c) :
    (cover.gluedComparisonFromLift descent (f ≫ g) (cover.compositeBaseLiftCandidate f g)).hom =
      (E.compositor f g).hom.app (cover.gluedObject descent c) ≫
        (E.transport f).map (cover.gluedComparison descent g).hom ≫
          (cover.gluedComparison descent f).hom := by
  have compNat :=
    (E.compositor f g).hom.naturality_assoc
      (cover.liftOverlap descent (f ≫ g) (cover.compositeBaseLiftCandidate f g)).inv
      ((E.transport f).map (descent.upstairs.comparison (cover.continuedLiftZeroHom f g)).hom ≫
        (descent.upstairs.comparison (cover.selectedLiftZeroHom f)).hom)
  have mappedInterchange :=
    congrArg (fun h => (E.transport f).map h)
      (cover.overlap_inverse_interchange_composite descent f g).symm
  unfold gluedComparison gluedComparisonFromLift
  simp only [Iso.trans_hom, Functor.mapIso_hom, Iso.symm_hom]
  rw [cover.upstairs_comparison_composite_candidate descent f g, compNat]
  simpa only [Functor.map_comp, Functor.comp_map, Category.assoc, gluedObject, liftOverlap,
    selectedLiftPair, selectedLiftZeroHom] using
    congrArg (fun h =>
      (E.compositor f g).hom.app (cover.gluedObject descent c) ≫ h ≫
        (descent.upstairs.comparison (cover.selectedLiftZeroHom f)).hom) mappedInterchange

set_option backward.isDefEq.respectTransparency false in
theorem gluedComparison_composition_hom {E : NormalizedGroupoidTransport.{u, u, uF, vF} B}
    (descent : ConcreteCechDescentGroupoid q E) {a b c : B} (f : a ⟶ b) (g : b ⟶ c) :
    (cover.gluedComparison descent (f ≫ g)).hom =
      (E.compositor f g).hom.app (cover.gluedObject descent c) ≫
        (E.transport f).map (cover.gluedComparison descent g).hom ≫
          (cover.gluedComparison descent f).hom :=
  (congrArg (fun lift => (cover.gluedComparisonFromLift descent (f ≫ g) lift).hom)
    (cover.compositeBaseLiftCandidate_eq_selected f g)).symm.trans
      (cover.gluedComparisonFromCompositeCandidate_hom descent f g)

/-- The global cartesian section reconstructed from concrete descent data. -/
def gluedSection {E : NormalizedGroupoidTransport.{u, u, uF, vF} B}
    (descent : ConcreteCechDescentGroupoid q E) : CartesianSectionGroupoid E where
  obj := cover.gluedObject descent
  comparison := cover.gluedComparison descent
  identity := cover.gluedComparison_identity_hom descent
  composition := cover.gluedComparison_composition_hom descent

/-- Canonical concrete restriction is faithful once the selected cover is fixed. -/
theorem concreteCechRestriction_faithful (cover : SelectedFiniteEffectiveCover q)
    {E : NormalizedGroupoidTransport.{u, u, uF, vF} B} :
    (concreteCechRestrictionFunctor (q := q) (E := E)).Faithful where
  map_injective h := cover.concreteCechRestriction_map_injective h

set_option backward.isDefEq.respectTransparency false in
/-- Canonical concrete restriction is full. -/
theorem concreteCechRestriction_full (cover : SelectedFiniteEffectiveCover q)
    {E : NormalizedGroupoidTransport.{u, u, uF, vF} B} :
    (concreteCechRestrictionFunctor (q := q) (E := E)).Full where
  map_surjective := by
    intro source target eta
    refine ⟨{ app := fun b => eta.upstairs.hom.app (cover.selectedConcreteZero b)
              naturality := fun {a b} f => by
                have hEnd : (eta.upstairs.hom.app (cover.selectedLiftTargetZero f)).hom =
                    (eta.upstairs.hom.app (cover.selectedConcreteZero b)).hom :=
                  overlap_hom_eq_of_strict eta (cover.selectedLiftPair f)
                have hNat := eta.upstairs.hom.naturality (cover.selectedLiftZeroHom f)
                change (E.transport f).map
                      (eta.upstairs.hom.app (cover.selectedLiftTargetZero f)).hom ≫
                    (target.comparison f).hom =
                  (source.comparison f).hom ≫
                    (eta.upstairs.hom.app (cover.selectedConcreteZero a)).hom at hNat
                rwa [hEnd] at hNat }, ?_⟩
    apply ConcreteCechDescentGroupoid.Hom.ext
    apply CartesianSectionGroupoid.Hom.ext
    intro x
    rw [← cover.selectedPointPair_right x]
    exact overlap_hom_eq_of_strict eta (cover.selectedPointPair x)

set_option backward.isDefEq.respectTransparency false in
/-- Upstairs part of the canonical counit comparison from restriction after gluing. -/
def concreteCechGluingCounitUpstairsHom (cover : SelectedFiniteEffectiveCover q)
    {E : NormalizedGroupoidTransport.{u, u, uF, vF} B}
    (descent : ConcreteCechDescentGroupoid q E) :
    (concreteCechRestrictionObject (q := q) (cover.gluedSection descent)).upstairs ⟶
      descent.upstairs where
  app x := cover.selectedPointOverlap descent x
  naturality {x y} h := by
    have hTrans :
        ((ConcreteDegreeTransport q E 0).transport h).map
            (eqToHom (cover.selectedPointRightObjectEq descent y)) ≫
          (descent.upstairs.comparison h).hom =
        (descent.upstairs.comparison (cover.selectedPointNaturalityRightHom h)).hom ≫
          eqToHom (cover.selectedPointRightObjectEq descent x) :=
      cover.selectedPointComparison_transport descent h
    have hInter :
        ((ConcreteDegreeTransport q E 0).transport h).map
            (descent.overlap (cover.selectedPointPair y)).hom ≫
          (descent.upstairs.comparison (cover.selectedPointNaturalityRightHom h)).hom =
        (E.transport h.base).map (descent.overlap (cover.selectedLiftPair h.base)).inv ≫
          (descent.upstairs.comparison (cover.selectedLiftZeroHom h.base)).hom ≫
            (descent.overlap (cover.selectedPointPair x)).hom :=
      cover.overlap_interchange_selectedPoint descent h
    change ((ConcreteDegreeTransport q E 0).transport h).map
        (cover.selectedPointOverlap descent y).hom ≫ (descent.upstairs.comparison h).hom =
      (cover.gluedComparison descent h.base).hom ≫ (cover.selectedPointOverlap descent x).hom
    unfold selectedPointOverlap gluedComparison gluedComparisonFromLift
    simp only [Iso.trans_hom, eqToIso.hom, Functor.map_comp, Functor.mapIso_hom, Iso.symm_hom]
    rw [Category.assoc, hTrans, ← Category.assoc, hInter]
    simp only [Category.assoc]

set_option backward.isDefEq.respectTransparency false in
/-- Restriction after selected gluing maps canonically to the original descent datum. -/
def concreteCechGluingCounitHom (cover : SelectedFiniteEffectiveCover q)
    {E : NormalizedGroupoidTransport.{u, u, uF, vF} B}
    (descent : ConcreteCechDescentGroupoid q E) :
    concreteCechRestrictionObject (q := q) (cover.gluedSection descent) ⟶ descent where
  upstairs := asIso (cover.concreteCechGluingCounitUpstairsHom descent)
  overlap_compatibility pair := by
    have cocycle := cover.overlap_cocycle_selectedPointCompatibility descent pair
    change (cover.selectedPointOverlap descent ((concretePairLeft q).obj pair)).hom ≫
        (descent.overlap pair).hom =
      𝟙 _ ≫ (cover.selectedPointOverlap descent ((concretePairRight q).obj pair)).hom
    unfold selectedPointOverlap
    simp only [Iso.trans_hom, eqToIso.hom, Category.id_comp]
    simpa [selectedPointRightObjectEq, selectedPointPair] using cocycle

/-- Canonical concrete gluing counit isomorphism. -/
def concreteCechGluingCounitIso (cover : SelectedFiniteEffectiveCover q)
    {E : NormalizedGroupoidTransport.{u, u, uF, vF} B}
    (descent : ConcreteCechDescentGroupoid q E) :
    concreteCechRestrictionObject (q := q) (cover.gluedSection descent) ≅ descent :=
  asIso (cover.concreteCechGluingCounitHom descent)

/-- Canonical concrete restriction is essentially surjective. -/
theorem concreteCechRestriction_essSurj (cover : SelectedFiniteEffectiveCover q)
    {E : NormalizedGroupoidTransport.{u, u, uF, vF} B} :
    (concreteCechRestrictionFunctor (q := q) (E := E)).EssSurj where
  mem_essImage descent := ⟨cover.gluedSection descent, ⟨cover.concreteCechGluingCounitIso descent⟩⟩

/-- **Effective Concrete Čech Descent:** Selected finite effective covers make canonical
concrete restriction an equivalence of groupoids. -/
theorem concreteCechRestriction_isEquivalence (cover : SelectedFiniteEffectiveCover q)
    {E : NormalizedGroupoidTransport.{u, u, uF, vF} B} :
    (concreteCechRestrictionFunctor (q := q) (E := E)).IsEquivalence where
  faithful := cover.concreteCechRestriction_faithful
  full := cover.concreteCechRestriction_full
  essSurj := cover.concreteCechRestriction_essSurj

/-- The effective concrete Čech equivalence with canonical restriction as its forward functor. -/
noncomputable def concreteCechRestrictionEquivalence (cover : SelectedFiniteEffectiveCover q)
    (E : NormalizedGroupoidTransport.{u, u, uF, vF} B) :
    CartesianSectionGroupoid E ≌ ConcreteCechDescentGroupoid q E :=
  letI : (concreteCechRestrictionFunctor (q := q) (E := E)).IsEquivalence :=
    cover.concreteCechRestriction_isEquivalence
  (concreteCechRestrictionFunctor (q := q) (E := E)).asEquivalence

@[simp] theorem concreteCechRestrictionEquivalence_functor (cover : SelectedFiniteEffectiveCover q)
    (E : NormalizedGroupoidTransport.{u, u, uF, vF} B) :
    (cover.concreteCechRestrictionEquivalence E).functor =
      concreteCechRestrictionFunctor (q := q) (E := E) := rfl

end SelectedFiniteEffectiveCover

end ConcreteCechModel

end

end FiniteCechDescent

/-! ============================================================================================
    PART II — NONABELIAN RESIDUAL CLASSIFICATION & COMPLETE SECTION-FIBER CLASSIFICATION
    ============================================================================================ -/

section NonabelianClassification

noncomputable section

open CategoryTheory
open CategoryTheory.Category

universe u v uF vF

/-! ### 2.1 Groupoid Connected Components & Component Presentations -/

section GroupoidPiZero

theorem nonempty_hom_of_zag {C : Type u} [Category.{v} C] [IsGroupoid C]
    {X Y : C} (h : Zag X Y) : Nonempty (X ⟶ Y) := by
  rcases h with h | h
  · exact h
  · rcases h with ⟨f⟩
    exact ⟨inv f⟩

theorem nonempty_hom_of_zigzag {C : Type u} [Category.{v} C] [IsGroupoid C]
    {X Y : C} (h : Zigzag X Y) : Nonempty (X ⟶ Y) := by
  induction h with
  | refl => exact ⟨𝟙 X⟩
  | tail _ hyz ih =>
      rcases ih with ⟨f⟩
      rcases nonempty_hom_of_zag hyz with ⟨g⟩
      exact ⟨f ≫ g⟩

theorem groupoid_zigzag_iff_nonempty_hom {C : Type u} [Category.{v} C] [IsGroupoid C]
    {X Y : C} : Zigzag X Y ↔ Nonempty (X ⟶ Y) :=
  ⟨nonempty_hom_of_zigzag, fun ⟨f⟩ => Zigzag.of_hom f⟩

/-- Equality in the exact `π₀` quotient of a groupoid is direct Hom nonemptiness. -/
theorem connectedComponents_mk_eq_iff_nonempty_hom {C : Type u} [Category.{v} C] [IsGroupoid C]
    {X Y : C} :
    CategoryTheory.ConnectedComponents.mk X = CategoryTheory.ConnectedComponents.mk Y ↔
      Nonempty (X ⟶ Y) := by
  rw [← groupoid_zigzag_iff_nonempty_hom]
  exact Quotient.eq'

end GroupoidPiZero

section ComponentObstruction

variable {B : Type u} [Category.{v} B]
variable (E : NormalizedGroupoidTransport.{u, v, uF, vF} B)

/-- Contravariant transport on exact connected components. -/
def componentMap
    {source target : B} (f : source ⟶ target) :
    CategoryTheory.ConnectedComponents (E.Fiber target) →
      CategoryTheory.ConnectedComponents (E.Fiber source) :=
  (E.transport f).mapConnectedComponents

/-- A representative-free section of the strict `π₀` transport. -/
structure CompatibleComponent where
  component : ∀ b : B, CategoryTheory.ConnectedComponents (E.Fiber b)
  compatibility :
    ∀ {source target : B} (f : source ⟶ target),
      componentMap E f (component target) = component source

/-- A representative-level presentation of one compatible component. -/
structure ComponentPresentation
    (component : CompatibleComponent E) where
  representative : ∀ b : B, E.Fiber b
  represents :
    ∀ b : B,
      CategoryTheory.ConnectedComponents.mk (representative b) =
        component.component b
  comparison :
    ∀ {source target : B} (f : source ⟶ target),
      (E.transport f).obj (representative target) ≅
        representative source

namespace ComponentPresentation

variable {E}
variable {component : CompatibleComponent E}

/-- Mathlib's multiplication on a categorical automorphism group. -/
def automorphismProduct
    {C : Type*} [Category C] {X : C}
    (first second : Aut X) : Aut X :=
  @Mul.mul (Aut X) (Aut.instGroup X).toMul first second

theorem automorphismProduct_eq_trans
    {C : Type*} [Category C] {X : C}
    (first second : Aut X) :
    automorphismProduct first second = second ≪≫ first := rfl

def directComparison
    (presentation : ComponentPresentation E component)
    {a b c : B} (f : a ⟶ b) (g : b ⟶ c) :
    (E.transport (f ≫ g)).obj (presentation.representative c) ≅
      presentation.representative a :=
  presentation.comparison (f ≫ g)

def iteratedComparison
    (presentation : ComponentPresentation E component)
    {a b c : B} (f : a ⟶ b) (g : b ⟶ c) :
    (E.transport (f ≫ g)).obj (presentation.representative c) ≅
      presentation.representative a :=
  (E.compositor f g).app (presentation.representative c) ≪≫
    (E.transport f).mapIso (presentation.comparison g) ≪≫
      presentation.comparison f

/-- The literal factor set of a representative-level component presentation. -/
def factorSet
    (presentation : ComponentPresentation E component)
    {a b c : B} (f : a ⟶ b) (g : b ⟶ c) :
    Aut (presentation.representative a) :=
  (presentation.directComparison f g).symm ≪≫
    presentation.iteratedComparison f g

theorem factorSet_eq_one_iff
    (presentation : ComponentPresentation E component)
    {a b c : B} (f : a ⟶ b) (g : b ⟶ c) :
    (presentation.factorSet f g).hom = 𝟙 (presentation.representative a) ↔
      (presentation.directComparison f g).hom = (presentation.iteratedComparison f g).hom := by
  constructor
  · intro h
    apply (cancel_epi (presentation.directComparison f g).inv).1
    simpa [factorSet, directComparison, iteratedComparison, Category.assoc] using h.symm
  · intro h
    change (presentation.directComparison f g).inv ≫ (presentation.iteratedComparison f g).hom =
      𝟙 (presentation.representative a)
    rw [← h]; simp

/-- Identity-arrow comparisons agree with the authored pseudofunctor unitor. -/
def IdentityNormalized (presentation : ComponentPresentation E component) : Prop :=
  ∀ b : B, (presentation.comparison (𝟙 b)).hom = (E.unitor b).hom.app (presentation.representative b)

/-- Every factor-set entry is trivial. -/
def IsNeutral (presentation : ComponentPresentation E component) : Prop :=
  ∀ {a b c : B} (f : a ⟶ b) (g : b ⟶ c),
    (presentation.factorSet f g).hom = 𝟙 (presentation.representative a)

/-- Transport an automorphism along a base arrow and conjugate into the source representative. -/
def automorphismBandMap
    (presentation : ComponentPresentation E component)
    {source target : B} (f : source ⟶ target) :
    Aut (presentation.representative target) →*
      Aut (presentation.representative source) where
  toFun automorphism :=
    (presentation.comparison f).conjAut ((E.transport f).mapIso automorphism)
  map_one' :=
    map_one ((presentation.comparison f).conjAut.toMonoidHom.comp
      ((E.transport f).mapAut (presentation.representative target)))
  map_mul' first second :=
    map_mul ((presentation.comparison f).conjAut.toMonoidHom.comp
      ((E.transport f).mapAut (presentation.representative target))) first second

theorem mapAut_mapAut
    (presentation : ComponentPresentation E component)
    {a b c : B} (f : a ⟶ b) (g : b ⟶ c)
    (automorphism : Aut (presentation.representative c)) :
    (E.transport f).mapIso ((E.transport g).mapIso automorphism) =
      ((E.compositor f g).app (presentation.representative c)).conjAut
        ((E.transport (f ≫ g)).mapIso automorphism) := by
  apply Aut.ext
  simp only [Iso.conjAut_hom, Iso.conj_apply, Functor.mapIso_hom]
  exact (NatIso.naturality_1 (E.compositor f g) automorphism.hom).symm

/-- Exact weak-action law for transported automorphisms: composition defect is conjugation by `factorSet`. -/
theorem automorphismBandMap_comp
    (presentation : ComponentPresentation E component)
    {a b c : B} (f : a ⟶ b) (g : b ⟶ c)
    (automorphism : Aut (presentation.representative c)) :
    presentation.automorphismBandMap f (presentation.automorphismBandMap g automorphism) =
      (presentation.factorSet f g).conjAut
        (presentation.automorphismBandMap (f ≫ g) automorphism) := by
  have pathEquality :
      (E.compositor f g).app (presentation.representative c) ≪≫
            (E.transport f).mapIso (presentation.comparison g) ≪≫
          presentation.comparison f =
        presentation.comparison (f ≫ g) ≪≫ presentation.factorSet f g := by
    simp [factorSet, directComparison, iteratedComparison]
  change (presentation.comparison f).conjAut
      ((E.transport f).mapIso ((presentation.comparison g).conjAut
        ((E.transport g).mapIso automorphism))) =
    (presentation.factorSet f g).conjAut
      ((presentation.comparison (f ≫ g)).conjAut ((E.transport (f ≫ g)).mapIso automorphism))
  calc
    _ = (presentation.comparison f).conjAut
          (((E.transport f).mapIso (presentation.comparison g)).conjAut
            ((E.transport f).mapIso ((E.transport g).mapIso automorphism))) := by
          rw [Functor.map_conjAut]
    _ = (presentation.comparison f).conjAut
          (((E.transport f).mapIso (presentation.comparison g)).conjAut
            (((E.compositor f g).app (presentation.representative c)).conjAut
              ((E.transport (f ≫ g)).mapIso automorphism))) := by
          rw [presentation.mapAut_mapAut f g automorphism]
    _ = ((E.compositor f g).app (presentation.representative c) ≪≫
            (E.transport f).mapIso (presentation.comparison g) ≪≫
          presentation.comparison f).conjAut
            ((E.transport (f ≫ g)).mapIso automorphism) := by
          exact (congrArg (fun k => (presentation.comparison f).conjAut k)
            (Iso.trans_conjAut ((E.compositor f g).app (presentation.representative c))
              ((E.transport f).mapIso (presentation.comparison g))
              ((E.transport (f ≫ g)).mapIso automorphism)).symm).trans
            (Iso.trans_conjAut
              ((E.compositor f g).app (presentation.representative c) ≪≫
                (E.transport f).mapIso (presentation.comparison g))
              (presentation.comparison f)
              ((E.transport (f ≫ g)).mapIso automorphism)).symm |>.trans
            (congrArg (fun path => path.conjAut ((E.transport (f ≫ g)).mapIso automorphism))
              (Iso.trans_assoc ((E.compositor f g).app (presentation.representative c))
                ((E.transport f).mapIso (presentation.comparison g))
                (presentation.comparison f)))
    _ = (presentation.comparison (f ≫ g) ≪≫ presentation.factorSet f g).conjAut
          ((E.transport (f ≫ g)).mapIso automorphism) := by rw [pathEquality]
    _ = _ := Iso.trans_conjAut (presentation.comparison (f ≫ g)) (presentation.factorSet f g)
          ((E.transport (f ≫ g)).mapIso automorphism)

/-- An arrow-indexed change of comparison for fixed representatives. -/
abbrev ComparisonGauge (presentation : ComponentPresentation E component) :=
  ∀ {source target : B} (_f : source ⟶ target), Aut (presentation.representative source)

/-- Change only the selected comparison isomorphisms by a comparison gauge. -/
def gauged (presentation : ComponentPresentation E component)
    (gauge : presentation.ComparisonGauge) : ComponentPresentation E component where
  representative := presentation.representative
  represents := presentation.represents
  comparison := fun f => presentation.comparison f ≪≫ gauge f

@[simp] theorem gauged_representative (presentation : ComponentPresentation E component)
    (gauge : presentation.ComparisonGauge) (b : B) :
    (presentation.gauged gauge).representative b = presentation.representative b := rfl

@[simp] theorem gauged_comparison (presentation : ComponentPresentation E component)
    (gauge : presentation.ComparisonGauge) {source target : B} (f : source ⟶ target) :
    (presentation.gauged gauge).comparison f = presentation.comparison f ≪≫ gauge f := rfl

theorem factorSet_gauged (presentation : ComponentPresentation E component)
    (gauge : presentation.ComparisonGauge) {a b c : B} (f : a ⟶ b) (g : b ⟶ c) :
    (presentation.gauged gauge).factorSet f g =
      automorphismProduct
        (automorphismProduct
          (automorphismProduct (gauge f) (presentation.automorphismBandMap f (gauge g)))
          (presentation.factorSet f g))
        ((gauge (f ≫ g))⁻¹) := by
  simp only [automorphismProduct_eq_trans]
  rw [show (gauge (f ≫ g))⁻¹ = (gauge (f ≫ g)).symm from rfl]
  apply Aut.ext
  simp [gauged, factorSet, directComparison, iteratedComparison,
    automorphismBandMap, Iso.conjAut_hom, Iso.conj_apply, Category.assoc]
  exact Category.assoc _ _ _

def ComparisonGauge.IsIdentityNormalizing (presentation : ComponentPresentation E component)
    (gauge : presentation.ComparisonGauge) : Prop :=
  ∀ b : B, ((presentation.comparison (𝟙 b) ≪≫ gauge (𝟙 b)).hom) =
    (E.unitor b).hom.app (presentation.representative b)

def requiredIdentityGauge (presentation : ComponentPresentation E component) (b : B) :
    Aut (presentation.representative b) :=
  (presentation.comparison (𝟙 b)).symm ≪≫ (E.unitor b).app (presentation.representative b)

theorem isIdentityNormalizing_iff_identity_values (presentation : ComponentPresentation E component)
    (gauge : presentation.ComparisonGauge) :
    gauge.IsIdentityNormalizing ↔ ∀ b : B, gauge (𝟙 b) = presentation.requiredIdentityGauge b := by
  constructor
  · intro normalized b
    apply Aut.ext
    apply (cancel_epi (presentation.comparison (𝟙 b)).hom).1
    simpa [requiredIdentityGauge, Category.assoc] using normalized b
  · intro values b
    rw [values b]; simp [requiredIdentityGauge]

theorem requiredIdentityGauge_eq_one (presentation : ComponentPresentation E component)
    (identityNormalized : presentation.IdentityNormalized) (b : B) :
    presentation.requiredIdentityGauge b = 1 := by
  apply Aut.ext
  change (presentation.comparison (𝟙 b)).inv ≫
      (E.unitor b).hom.app (presentation.representative b) = 𝟙 (presentation.representative b)
  rw [← identityNormalized b]; simp

theorem isIdentityNormalizing_iff_identity_one (presentation : ComponentPresentation E component)
    (identityNormalized : presentation.IdentityNormalized)
    (gauge : presentation.ComparisonGauge) :
    gauge.IsIdentityNormalizing ↔ ∀ b : B, gauge (𝟙 b) = 1 := by
  rw [presentation.isIdentityNormalizing_iff_identity_values gauge]
  constructor
  · intro values b
    simpa [presentation.requiredIdentityGauge_eq_one identityNormalized b] using values b
  · intro values b
    rw [presentation.requiredIdentityGauge_eq_one identityNormalized b]
    exact values b

def ComparisonGauge.IsFactorPrimitive (presentation : ComponentPresentation E component)
    (gauge : presentation.ComparisonGauge) : Prop :=
  ∀ {a b c : B} (f : a ⟶ b) (g : b ⟶ c),
    (automorphismProduct
      (automorphismProduct
        (automorphismProduct (gauge f) (presentation.automorphismBandMap f (gauge g)))
        (presentation.factorSet f g))
      ((gauge (f ≫ g))⁻¹)).hom = 𝟙 (presentation.representative a)

theorem gauge_yields_normalized_neutral_iff (presentation : ComponentPresentation E component)
    (gauge : presentation.ComparisonGauge) :
    (presentation.gauged gauge).IdentityNormalized ∧ (presentation.gauged gauge).IsNeutral ↔
      gauge.IsIdentityNormalizing ∧ gauge.IsFactorPrimitive := by
  constructor
  · rintro ⟨hi, hn⟩
    refine ⟨hi, fun f g => ?_⟩
    rw [← presentation.factorSet_gauged gauge f g]
    exact hn f g
  · rintro ⟨hi, hp⟩
    refine ⟨hi, fun f g => ?_⟩
    rw [presentation.factorSet_gauged gauge f g]
    exact hp f g

theorem gauged_automorphismBandMap (presentation : ComponentPresentation E component)
    (gauge : presentation.ComparisonGauge) {source target : B} (f : source ⟶ target)
    (automorphism : Aut (presentation.representative target)) :
    (presentation.gauged gauge).automorphismBandMap f automorphism =
      (gauge f).conjAut (presentation.automorphismBandMap f automorphism) :=
  Iso.trans_conjAut (presentation.comparison f) (gauge f) ((E.transport f).mapIso automorphism)

/-- Objectwise identification between representatives of two presentations of the same component. -/
abbrev RepresentativeChange (sourceP targetP : ComponentPresentation E component) :=
  ∀ b : B, sourceP.representative b ≅ targetP.representative b

noncomputable def someRepresentativeChange (sourceP targetP : ComponentPresentation E component) :
    sourceP.RepresentativeChange targetP :=
  fun b =>
    asIso (connectedComponents_mk_eq_iff_nonempty_hom.mp
      ((sourceP.represents b).trans (targetP.represents b).symm)).some

/-- Transport comparisons of `sourceP` onto the representatives of `targetP`. -/
def changeRepresentatives (sourceP targetP : ComponentPresentation E component)
    (change : sourceP.RepresentativeChange targetP) : ComponentPresentation E component where
  representative := targetP.representative
  represents := targetP.represents
  comparison := fun {source target} f =>
    (E.transport f).mapIso (change target).symm ≪≫ sourceP.comparison f ≪≫ change source

@[simp]
theorem changeRepresentatives_comparison
    (sourceP targetP : ComponentPresentation E component)
    (change : sourceP.RepresentativeChange targetP)
    {a b : B} (f : a ⟶ b) :
    (sourceP.changeRepresentatives targetP change).comparison f =
      (E.transport f).mapIso (change b).symm ≪≫
        sourceP.comparison f ≪≫ change a := rfl

theorem changeRepresentatives_directComparison_inv
    (sourceP targetP : ComponentPresentation E component)
    (change : sourceP.RepresentativeChange targetP) {a b c : B} (f : a ⟶ b) (g : b ⟶ c) :
    ((sourceP.changeRepresentatives targetP change).directComparison f g).symm.hom =
      (change a).inv ≫ (sourceP.directComparison f g).inv ≫
        (E.transport (f ≫ g)).map (change c).hom := by
  simp [directComparison, changeRepresentatives]

theorem changeRepresentatives_iteratedComparison_hom
    (sourceP targetP : ComponentPresentation E component)
    (change : sourceP.RepresentativeChange targetP) {a b c : B} (f : a ⟶ b) (g : b ⟶ c) :
    ((sourceP.changeRepresentatives targetP change).iteratedComparison f g).hom =
      (E.transport (f ≫ g)).map (change c).inv ≫ (sourceP.iteratedComparison f g).hom ≫
        (change a).hom := by
  have compositorIsoNaturality :
      (E.compositor f g).app (targetP.representative c) ≪≫
          (E.transport f).mapIso ((E.transport g).mapIso (change c).symm) =
        (E.transport (f ≫ g)).mapIso (change c).symm ≪≫
          (E.compositor f g).app (sourceP.representative c) :=
    Iso.ext ((E.compositor f g).hom.naturality (change c).inv).symm
  have comparisonIsoCancellation :
      (E.transport f).mapIso ((E.transport g).mapIso (change c).symm ≪≫
            sourceP.comparison g ≪≫ change b) ≪≫
          (E.transport f).mapIso (change b).symm ≪≫ sourceP.comparison f ≪≫ change a =
        (E.transport f).mapIso ((E.transport g).mapIso (change c).symm) ≪≫
          (E.transport f).mapIso (sourceP.comparison g) ≪≫ sourceP.comparison f ≪≫ change a := by
    simp only [Functor.mapIso_trans, Functor.mapIso_symm, Iso.trans_assoc, Iso.self_symm_id_assoc]
  have prefixedComparisonIsoCancellation :
      (E.compositor f g).app (targetP.representative c) ≪≫
          ((E.transport f).mapIso
                ((E.transport g).mapIso (change c).symm ≪≫
                  sourceP.comparison g ≪≫ change b) ≪≫
            (E.transport f).mapIso (change b).symm ≪≫
              sourceP.comparison f ≪≫ change a) =
        (E.compositor f g).app (targetP.representative c) ≪≫
          ((E.transport f).mapIso
                ((E.transport g).mapIso (change c).symm) ≪≫
            (E.transport f).mapIso (sourceP.comparison g) ≪≫
              sourceP.comparison f ≪≫ change a) :=
    congrArg
      (fun route => (E.compositor f g).app (targetP.representative c) ≪≫ route)
      comparisonIsoCancellation
  have routeIso :
      (sourceP.changeRepresentatives targetP change).iteratedComparison f g =
        (E.transport (f ≫ g)).mapIso (change c).symm ≪≫
          (E.compositor f g).app (sourceP.representative c) ≪≫
            (E.transport f).mapIso (sourceP.comparison g) ≪≫ sourceP.comparison f ≪≫ change a := by
    unfold iteratedComparison
    dsimp only [changeRepresentatives]
    rw [prefixedComparisonIsoCancellation, ← Iso.trans_assoc, compositorIsoNaturality]
    exact Iso.trans_assoc _ _ _
  simpa only [iteratedComparison, Iso.trans_hom, Functor.mapIso_hom, Iso.symm_hom,
    Category.assoc] using congrArg Iso.hom routeIso

theorem factorSet_changeRepresentatives
    (sourceP targetP : ComponentPresentation E component)
    (change : sourceP.RepresentativeChange targetP) {a b c : B} (f : a ⟶ b) (g : b ⟶ c) :
    (sourceP.changeRepresentatives targetP change).factorSet f g =
      (change a).conjAut (sourceP.factorSet f g) := by
  apply Aut.ext
  rw [Iso.conjAut_hom]
  simp only [factorSet, Iso.trans_hom, Iso.conj_apply]
  rw [changeRepresentatives_directComparison_inv, changeRepresentatives_iteratedComparison_hom]
  dsimp only [changeRepresentatives]
  simp only [Category.assoc]
  rw [← Functor.map_comp_assoc, Iso.hom_inv_id, CategoryTheory.Functor.map_id, Category.id_comp]
  rfl

theorem eq_of_representative_and_comparison
    (left right : ComponentPresentation E component)
    (representative : left.representative = right.representative)
    (comparison : ∀ {source target : B} (f : source ⟶ target),
      HEq (left.comparison f) (right.comparison f)) :
    left = right := by
  cases left with
  | mk _ _ leftComparison =>
      cases right with
      | mk _ _ rightComparison =>
          dsimp at representative comparison ⊢
          cases representative
          have comparisonEquality : @leftComparison = @rightComparison := by
            funext source target f
            exact eq_of_heq (@comparison source target f)
          cases comparisonEquality
          rfl

end ComponentPresentation

def compatibleComponentOfSection (selector : CartesianSectionGroupoid E) :
    CompatibleComponent E where
  component := fun b => CategoryTheory.ConnectedComponents.mk (selector.obj b)
  compatibility := fun f =>
    connectedComponents_mk_eq_iff_nonempty_hom.mpr ⟨(selector.comparison f).hom⟩

def componentPresentationOfSection (selector : CartesianSectionGroupoid E) :
    ComponentPresentation E (compatibleComponentOfSection E selector) where
  representative := selector.obj
  represents := fun _ => rfl
  comparison := selector.comparison

def cartesianSectionOfNeutralPresentation
    {component : CompatibleComponent E}
    (presentation : ComponentPresentation E component)
    (identityNormalized : presentation.IdentityNormalized)
    (neutral : presentation.IsNeutral) :
    CartesianSectionGroupoid E where
  obj := presentation.representative
  comparison := presentation.comparison
  identity := identityNormalized
  composition := fun f g => (presentation.factorSet_eq_one_iff f g).1 (neutral f g)

/-- Component-indexed obstruction: no identity-normalized neutral presentation exists. -/
def ComponentGaugeObstruction (component : CompatibleComponent E) : Prop :=
  ¬ ∃ presentation : ComponentPresentation E component,
      presentation.IdentityNormalized ∧ presentation.IsNeutral

theorem coherentSelector_iff_exists_neutral :
    Nonempty (CartesianSectionGroupoid E) ↔
      ∃ component : CompatibleComponent E,
        ∃ presentation : ComponentPresentation E component,
          presentation.IdentityNormalized ∧ presentation.IsNeutral := by
  constructor
  · rintro ⟨selector⟩
    exact ⟨compatibleComponentOfSection E selector, componentPresentationOfSection E selector,
      selector.identity, fun f g =>
        ((componentPresentationOfSection E selector).factorSet_eq_one_iff f g).2
          (selector.composition f g)⟩
  · rintro ⟨_, presentation, hi, hn⟩
    exact ⟨cartesianSectionOfNeutralPresentation E presentation hi hn⟩

theorem no_coherentSelector_iff_all_components_obstructed :
    ¬ Nonempty (CartesianSectionGroupoid E) ↔
      ∀ component : CompatibleComponent E, ComponentGaugeObstruction E component := by
  rw [coherentSelector_iff_exists_neutral E]
  simp only [ComponentGaugeObstruction, not_exists]

end ComponentObstruction

/-! ### 2.2 Nonabelian Residual Classification (Category-Indexed Twisting) -/

section NonabelianResidual

open ComponentPresentation

variable {B : Type u} [Category.{v} B]
variable {E : NormalizedGroupoidTransport.{u, v, uF, vF} B} {c : CompatibleComponent E}
variable (p : ComponentPresentation E c)

private theorem product_eq_mul {D : Type*} [Category D] {X : D} (a b : Aut X) :
    automorphismProduct a b = a * b := rfl

/-- The normalized comparison choices whose curvature vanishes. -/
def Coherent (b : p.ComparisonGauge) : Prop :=
  (p.gauged b).IdentityNormalized ∧ (p.gauged b).IsNeutral

/-- Normalized nonabelian crossed 1-cocycles for the transported automorphism groups. -/
def Crossed (z : p.ComparisonGauge) : Prop :=
  (∀ i : B, z (𝟙 i) = 1) ∧
    ∀ {i j k : B} (f : i ⟶ j) (g : j ⟶ k),
      z (f ≫ g) = automorphismProduct (z f) (p.automorphismBandMap f (z g))

/-- Gauging twice multiplies the second gauge on the left. -/
theorem gauge_twice (a b : p.ComparisonGauge) :
    (p.gauged a).gauged b = p.gauged (fun f => automorphismProduct (b f) (a f)) := by
  apply eq_of_representative_and_comparison
  · rfl
  intro i j f
  apply heq_of_eq
  simp [automorphismProduct_eq_trans, Iso.trans_assoc]

/-- On a coherent base, the two section axioms become the normalized crossed 1-cocycle law. -/
theorem coherent_iff_crossed (hi : p.IdentityNormalized) (hn : p.IsNeutral)
    (z : p.ComparisonGauge) : Coherent p z ↔ Crossed p z := by
  rw [Coherent, p.gauge_yields_normalized_neutral_iff, p.isIdentityNormalizing_iff_identity_one hi]
  apply and_congr_right
  intro _
  constructor
  · intro h i j k f g
    have hω : p.factorSet f g = 1 := Aut.ext (hn f g)
    have heq : automorphismProduct
        (automorphismProduct (automorphismProduct (z f) (p.automorphismBandMap f (z g)))
          (p.factorSet f g)) (z (f ≫ g))⁻¹ = 1 := Aut.ext (h f g)
    rw [hω] at heq
    simp only [product_eq_mul, mul_one, mul_inv_eq_one] at heq
    exact heq.symm
  · intro h i j k f g
    have hω : p.factorSet f g = 1 := Aut.ext (hn f g)
    rw [hω, ← h f g]
    simp only [product_eq_mul, mul_one, mul_inv_cancel]
    rfl

/-- Ratio coordinates relative to a chosen coherent origin. -/
def ratio (b a : p.ComparisonGauge) : p.ComparisonGauge :=
  fun f => automorphismProduct (b f) (a f)⁻¹

/-- Reconstruct a comparison choice from its crossed coordinates. -/
def fromRatio (z a : p.ComparisonGauge) : p.ComparisonGauge :=
  fun f => automorphismProduct (z f) (a f)

theorem fromRatio_ratio (b a : p.ComparisonGauge) :
    @fromRatio _ _ _ _ p (ratio p b a) a = @b := by
  funext i j f
  simp [fromRatio, ratio, product_eq_mul]

theorem ratio_fromRatio (z a : p.ComparisonGauge) :
    @ratio _ _ _ _ p (fromRatio p z a) a = @z := by
  funext i j f
  simp [fromRatio, ratio, product_eq_mul]

/-- Relative classification with all representative automorphism groups allowed to be nonabelian. -/
theorem coherent_iff_crossed_ratio (a b : p.ComparisonGauge) (ha : Coherent p a) :
    Coherent p b ↔ Crossed (p.gauged a) (ratio p b a) := by
  rw [← coherent_iff_crossed _ ha.1 ha.2, Coherent, Coherent, gauge_twice]
  have heq := fromRatio_ratio p b a
  change @fromRatio _ _ _ _ p (ratio p b a) a = @b at heq
  change _ ↔ (p.gauged (fromRatio p (ratio p b a) a)).IdentityNormalized ∧
    (p.gauged (fromRatio p (ratio p b a) a)).IsNeutral
  rw [heq]

abbrev Choices := {b : p.ComparisonGauge // Coherent p b}
abbrev Cocycles := {z : p.ComparisonGauge // Crossed p z}

/-- Ordered difference is a bijection between coherent choices and crossed cocycles before quotienting. -/
def ratioEquiv (a : Choices p) : Choices p ≃ Cocycles (p.gauged a.1) where
  toFun b := ⟨ratio p b.1 a.1, (coherent_iff_crossed_ratio p a.1 b.1 a.2).mp b.2⟩
  invFun z := ⟨fromRatio p z.1 a.1, by
    apply (coherent_iff_crossed_ratio p a.1 _ a.2).mpr
    rw [ratio_fromRatio]
    exact z.2⟩
  left_inv b := Subtype.ext (fromRatio_ratio p b.1 a.1)
  right_inv z := Subtype.ext (ratio_fromRatio p z.1 a.1)

/-- Objectwise gauge equivalence of comparison choices. -/
def ObjectRelated (b d : p.ComparisonGauge) : Prop :=
  ∃ u : (i : B) → Aut (p.representative i), ∀ {i j : B} (f : i ⟶ j),
    d f = (u i * b f) * (p.automorphismBandMap f (u j))⁻¹

def objectSetoid (P : p.ComparisonGauge → Prop) : Setoid {b : p.ComparisonGauge // P b} where
  r b d := ObjectRelated p b.1 d.1
  iseqv := {
    refl := fun _ => ⟨fun _ => 1, fun _ => by simp⟩
    symm := by
      rintro b d ⟨u, hu⟩
      refine ⟨fun i => (u i)⁻¹, fun f => ?_⟩
      rw [hu f, map_inv]; group
    trans := by
      rintro b d e ⟨u, hu⟩ ⟨v, hv⟩
      refine ⟨fun i => v i * u i, fun f => ?_⟩
      rw [hv f, hu f, map_mul]; group }

private theorem transport_gauged_mul (a : p.ComparisonGauge) {i j : B} (f : i ⟶ j)
    (x : Aut (p.representative j)) :
    (p.gauged a).automorphismBandMap f x =
      (a f * p.automorphismBandMap f x) * (a f)⁻¹ := by
  rw [p.gauged_automorphismBandMap, ← product_eq_mul, ← product_eq_mul]
  simp only [automorphismProduct_eq_trans]
  rw [show (a f)⁻¹ = (a f).symm from rfl]
  apply Aut.ext
  simp [Iso.conjAut_hom, Iso.conj_apply]

private theorem ratio_relation {G : Type*} [Group G] (a b d u v : G) :
    d * a⁻¹ = u * (b * a⁻¹) * (a * v * a⁻¹)⁻¹ ↔ d = u * b * v⁻¹ := by
  rw [show u * (b * a⁻¹) * (a * v * a⁻¹)⁻¹ = (u * b * v⁻¹) * a⁻¹ by group]
  exact mul_left_inj _

/-- The same objectwise gauge intertwines original comparisons and twisted ratio coordinates. -/
theorem objectRelated_ratio_iff (a b d : p.ComparisonGauge) :
    ObjectRelated (p.gauged a) (ratio p b a) (ratio p d a) ↔ ObjectRelated p b d := by
  constructor
  · rintro ⟨u, hu⟩
    change (i : B) → Aut (p.representative i) at u
    refine ⟨u, ?_⟩
    intro i j f
    have h := hu f
    change d f * (a f)⁻¹ = u i * (b f * (a f)⁻¹) *
      (show Aut (p.representative i) from (p.gauged a).automorphismBandMap f (u j))⁻¹ at h
    rw [transport_gauged_mul] at h
    exact (ratio_relation _ _ _ _ _).mp h
  · rintro ⟨u, hu⟩
    refine ⟨u, ?_⟩
    intro i j f
    change d f * (a f)⁻¹ = u i * (b f * (a f)⁻¹) *
      (show Aut (p.representative i) from (p.gauged a).automorphismBandMap f (u j))⁻¹
    rw [transport_gauged_mul]
    exact (ratio_relation _ _ _ _ _).mpr (hu f)

abbrev NeutralizationClasses := Quotient (objectSetoid p (Coherent p))
abbrev CrossedClasses := Quotient (objectSetoid p (Crossed p))

/-- Nonabelian residual classification of coherent comparison choices modulo objectwise gauge. -/
def classesEquiv (a : Choices p) : NeutralizationClasses p ≃ CrossedClasses (p.gauged a.1) :=
  Quotient.congr (ratioEquiv p a) (fun b d => (objectRelated_ratio_iff p a.1 b.1 d.1).symm)

/-- Rebasing bijection across two generally different twisted coefficient systems. -/
def rebase (a d : Choices p) : CrossedClasses (p.gauged a.1) ≃ CrossedClasses (p.gauged d.1) :=
  (classesEquiv p a).symm.trans (classesEquiv p d)

theorem rebase_class (a d b : Choices p) :
    rebase p a d (classesEquiv p a (Quotient.mk _ b)) =
      classesEquiv p d (Quotient.mk _ b) := by
  simp [rebase]

theorem rebase_trans (a b d : Choices p) (x : CrossedClasses (p.gauged a.1)) :
    rebase p b d (rebase p a b x) = rebase p a d x := by
  simp [rebase]

private theorem object_gauge_square (b d : p.ComparisonGauge)
    (u : (i : B) → Aut (p.representative i)) {i j : B} (f : i ⟶ j) :
    d f = u i * b f * (p.automorphismBandMap f (u j))⁻¹ ↔
      (E.transport f).map (u j).hom ≫ ((p.gauged d).comparison f).hom =
        ((p.gauged b).comparison f).hom ≫ (u i).hom := by
  rw [eq_mul_inv_iff_mul_eq]
  constructor
  · intro h
    have hh := congrArg (fun k : Aut (p.representative i) => (p.comparison f).hom ≫ k.hom) h
    simpa [Aut.Aut_mul_def, automorphismBandMap, Iso.conjAut_hom, Iso.conj_apply,
      Category.assoc] using hh
  · intro h
    apply Aut.ext
    apply (cancel_epi (p.comparison f).hom).1
    simpa [Aut.Aut_mul_def, automorphismBandMap, Iso.conjAut_hom, Iso.conj_apply,
      Category.assoc] using h

/-- The cartesian section associated to a coherent comparison gauge. -/
def sectionOfChoice (b : Choices p) : CartesianSectionGroupoid E :=
  cartesianSectionOfNeutralPresentation E (p.gauged b.1) b.2.1 b.2.2

theorem objectRelated_iff_section_arrow (b d : Choices p) :
    ObjectRelated p b.1 d.1 ↔ Nonempty (sectionOfChoice p b ⟶ sectionOfChoice p d) := by
  constructor
  · rintro ⟨u, hu⟩
    exact ⟨{ app := u, naturality := fun f => (object_gauge_square p b.1 d.1 u f).mp (hu f) }⟩
  · rintro ⟨m⟩
    exact ⟨m.app, fun f => (object_gauge_square p b.1 d.1 m.app f).mpr (m.naturality f)⟩

theorem equal_classes_iff_section_arrow (a b d : Choices p) :
    classesEquiv p a (Quotient.mk _ b) = classesEquiv p a (Quotient.mk _ d) ↔
      Nonempty (sectionOfChoice p b ⟶ sectionOfChoice p d) := by
  rw [(classesEquiv p a).injective.eq_iff, Quotient.eq]
  exact objectRelated_iff_section_arrow p b d

theorem strict_transport_comp (hn : p.IsNeutral) {i j k : B} (f : i ⟶ j) (g : j ⟶ k)
    (x : Aut (p.representative k)) :
    p.automorphismBandMap f (p.automorphismBandMap g x) = p.automorphismBandMap (f ≫ g) x := by
  have hω : p.factorSet f g = 1 := Aut.ext (hn f g)
  rw [p.automorphismBandMap_comp, hω]
  apply Aut.ext
  change 𝟙 _ ≫ (p.automorphismBandMap (f ≫ g) x).hom ≫ 𝟙 _ =
    (p.automorphismBandMap (f ≫ g) x).hom
  simp only [Category.comp_id, Category.id_comp]

theorem strict_transport_id (hi : p.IdentityNormalized) (i : B) (x : Aut (p.representative i)) :
    p.automorphismBandMap (𝟙 i) x = x := by
  apply Aut.ext
  apply (cancel_epi (p.comparison (𝟙 i)).hom).1
  simp only [automorphismBandMap, MonoidHom.coe_mk, OneHom.coe_mk, Iso.conjAut_hom,
    Iso.conj_apply, Functor.mapIso_hom, Iso.hom_inv_id_assoc]
  rw [hi i]
  exact (E.unitor i).hom.naturality x.hom

theorem ratio_change_origin (b a d : p.ComparisonGauge) {i j : B} (f : i ⟶ j) :
    ratio p b d f = ratio p b a f * (ratio p d a f)⁻¹ := by
  simp only [ratio, product_eq_mul]; group

/-! ### 2.3 Complete Section-Fiber Classification over a Compatible Component -/

/-- An arbitrary cartesian section realizing the compatible component `c`. -/
abbrev SectionsOver (c : CompatibleComponent E) :=
  {σ : CartesianSectionGroupoid E // ∀ i, CategoryTheory.ConnectedComponents.mk (σ.obj i) = c.component i}

private theorem transport_unitor (i : B) {X Y : E.Fiber i} (k : X ≅ Y) :
    (E.transport (𝟙 i)).map k.inv ≫ (E.unitor i).hom.app X ≫ k.hom =
      (E.unitor i).hom.app Y := by
  rw [← Category.assoc, (E.unitor i).hom.naturality k.inv]
  simp

/-- Every cartesian section realizing `c` is isomorphic to one presented on `p`'s fixed representatives. -/
theorem represent_section (σ : SectionsOver c) :
    ∃ b : Choices p, Nonempty (sectionOfChoice p b ⟶ σ.1) := by
  let q : ComponentPresentation E c :=
    { representative := σ.1.obj, represents := σ.2, comparison := σ.1.comparison }
  let k := q.someRepresentativeChange p
  let r := q.changeRepresentatives p k
  let b : p.ComparisonGauge := fun f => (p.comparison f).symm ≪≫ r.comparison f
  have compares {i j : B} (f : i ⟶ j) : (p.gauged b).comparison f = r.comparison f := by
    simp [b]
  have hr : p.gauged b = r := by
    apply ComponentPresentation.eq_of_representative_and_comparison
    · rfl
    · intro i j f; exact heq_of_eq (compares f)
  have hi : r.IdentityNormalized := by
    intro i
    change (E.transport (𝟙 i)).map (k i).inv ≫ (σ.1.comparison (𝟙 i)).hom ≫ (k i).hom =
      (E.unitor i).hom.app _
    rw [σ.1.identity]
    exact transport_unitor i (k i)
  have hn : r.IsNeutral := by
    intro i j l f g
    have hq : q.factorSet f g = 1 :=
      Aut.ext ((q.factorSet_eq_one_iff f g).2 (σ.1.composition f g))
    change ((q.changeRepresentatives p k).factorSet f g).hom = _
    rw [q.factorSet_changeRepresentatives, hq, map_one]; rfl
  have hc : Coherent p b := by
    unfold Coherent; rw [hr]; exact ⟨hi, hn⟩
  refine ⟨⟨b, hc⟩, ⟨{ app := fun i => (k i).symm, naturality := ?_ }⟩⟩
  intro i j f
  change (E.transport f).map (k j).inv ≫ (σ.1.comparison f).hom =
    ((p.gauged b).comparison f).hom ≫ (k i).inv
  rw [compares]; simp [r, q, Category.assoc]

/-- Isomorphism classes of all cartesian sections realizing `c`. -/
def SectionClasses (c : CompatibleComponent E) :=
  Set.range (fun σ : SectionsOver c => CategoryTheory.ConnectedComponents.mk σ.1)

def sectionClass (b : Choices p) : SectionClasses c :=
  ⟨CategoryTheory.ConnectedComponents.mk (sectionOfChoice p b), ⟨⟨sectionOfChoice p b, p.represents⟩, rfl⟩⟩

def classMap : NeutralizationClasses p → SectionClasses c :=
  Quotient.lift (sectionClass p) fun b d h => Subtype.ext <|
    connectedComponents_mk_eq_iff_nonempty_hom.mpr ((objectRelated_iff_section_arrow p b d).mp h)

theorem classMap_bijective : Function.Bijective (classMap p) := by
  constructor
  · intro x y
    induction x using Quotient.inductionOn with
    | h b =>
      induction y using Quotient.inductionOn with
      | h d =>
        intro heq
        apply Quotient.sound
        apply (objectRelated_iff_section_arrow p b d).mpr
        apply connectedComponents_mk_eq_iff_nonempty_hom.mp
        exact congrArg Subtype.val heq
  · rintro ⟨_, ⟨σ, rfl⟩⟩
    obtain ⟨b, ⟨m⟩⟩ := represent_section p σ
    exact ⟨Quotient.mk _ b, Subtype.ext (connectedComponents_mk_eq_iff_nonempty_hom.mpr ⟨m⟩)⟩

/-- **Complete Section-Fiber Classification:** Isomorphism classes of ALL cartesian sections over
component `c` are in bijection with nonabelian crossed 1-cocycle classes relative to any coherent base. -/
noncomputable def sectionClassesEquivCrossed (a : Choices p) :
    SectionClasses c ≃ CrossedClasses (p.gauged a.1) :=
  (Equiv.ofBijective (classMap p) (classMap_bijective p)).symm.trans (classesEquiv p a)

end NonabelianResidual

end

end NonabelianClassification

/-! ============================================================================================
    PART III — DISCRETE GRAPH HODGE, CELLULAR SHEAF HODGE & INCREMENTAL EDIT RANK BOUNDS
    ============================================================================================ -/

section DiscreteGraphAndCellularSheaf

/-! ### 3.1 Finite Directed Multigraphs, Discrete Poincaré & Weighted Hodge Core -/

/-- A directed multigraph with vertex type `V`, edge type `E`, and incidence maps `src`, `tgt`. -/
structure DirGraph (V E : Type*) where
  src : E → V
  tgt : E → V

section GraphWalksAndHodge

variable {V E : Type*}

/-- Discrete 0-to-1 coboundary (graph gradient): `(d₀ φ)(e) = φ(tgt e) - φ(src e)`. -/
def d0 (G : DirGraph V E) (φ : V → ℝ) (e : E) : ℝ :=
  φ (G.tgt e) - φ (G.src e)

/-- A 1-cochain `ω : E → ℝ` is exact if it is the coboundary of some 0-cochain `φ : V → ℝ`. -/
def IsExact (G : DirGraph V E) (ω : E → ℝ) : Prop :=
  ∃ φ : V → ℝ, ω = d0 G φ

theorem d0_add (G : DirGraph V E) (φ ψ : V → ℝ) : d0 G (φ + ψ) = d0 G φ + d0 G ψ := by
  funext e; simp [d0]; ring

theorem d0_sub (G : DirGraph V E) (φ ψ : V → ℝ) : d0 G (φ - ψ) = d0 G φ - d0 G ψ := by
  funext e; simp [d0]; ring

theorem d0_smul (G : DirGraph V E) (c : ℝ) (φ : V → ℝ) : d0 G (c • φ) = c • d0 G φ := by
  funext e; simp [d0]; ring

def stepStart (G : DirGraph V E) (s : E × Bool) : V :=
  if s.2 then G.src s.1 else G.tgt s.1

def stepEnd (G : DirGraph V E) (s : E × Bool) : V :=
  if s.2 then G.tgt s.1 else G.src s.1

def stepRev (s : E × Bool) : E × Bool := (s.1, !s.2)

def stepEval (ω : E → ℝ) (s : E × Bool) : ℝ :=
  if s.2 then ω s.1 else -ω s.1

@[simp] theorem stepStart_rev (G : DirGraph V E) (s : E × Bool) :
    stepStart G (stepRev s) = stepEnd G s := by
  cases h : s.2 <;> simp [stepStart, stepEnd, stepRev, h]

@[simp] theorem stepEnd_rev (G : DirGraph V E) (s : E × Bool) :
    stepEnd G (stepRev s) = stepStart G s := by
  cases h : s.2 <;> simp [stepStart, stepEnd, stepRev, h]

@[simp] theorem stepEval_rev (ω : E → ℝ) (s : E × Bool) :
    stepEval ω (stepRev s) = -stepEval ω s := by
  cases h : s.2 <;> simp [stepEval, stepRev, h]

theorem stepEval_d0 (G : DirGraph V E) (φ : V → ℝ) (s : E × Bool) :
    stepEval (d0 G φ) s = φ (stepEnd G s) - φ (stepStart G s) := by
  cases h : s.2 <;> simp [stepEval, stepStart, stepEnd, d0, h]

theorem stepEval_add (ω η : E → ℝ) (s : E × Bool) :
    stepEval (ω + η) s = stepEval ω s + stepEval η s := by
  cases h : s.2
  · simp [stepEval, h]; ring
  · simp [stepEval, h]

theorem stepEval_sub (ω η : E → ℝ) (s : E × Bool) :
    stepEval (ω - η) s = stepEval ω s - stepEval η s := by
  cases h : s.2
  · simp [stepEval, h]; ring
  · simp [stepEval, h]

/-- `IsWalk G u v w` holds when the oriented step list `w` connects `u` to `v`. -/
def IsWalk (G : DirGraph V E) : V → V → List (E × Bool) → Prop
  | u, v, [] => u = v
  | u, v, s :: ws => stepStart G s = u ∧ IsWalk G (stepEnd G s) v ws

/-- Line integral / circulation `∮_w ω` of a 1-cochain `ω` along an oriented walk `w`. -/
def walkSum (ω : E → ℝ) : List (E × Bool) → ℝ
  | [] => 0
  | s :: ws => stepEval ω s + walkSum ω ws

def revWalk (w : List (E × Bool)) : List (E × Bool) := (w.map stepRev).reverse

theorem isWalk_append (G : DirGraph V E) {u v x : V} {w₁ w₂ : List (E × Bool)}
    (h₁ : IsWalk G u v w₁) (h₂ : IsWalk G v x w₂) : IsWalk G u x (w₁ ++ w₂) := by
  induction w₁ generalizing u with
  | nil => cases h₁; exact h₂
  | cons _ _ ih => exact ⟨h₁.1, ih h₁.2⟩

theorem walkSum_append (ω : E → ℝ) (w₁ w₂ : List (E × Bool)) :
    walkSum ω (w₁ ++ w₂) = walkSum ω w₁ + walkSum ω w₂ := by
  induction w₁ with
  | nil => simp [walkSum]
  | cons _ _ ih => simp [walkSum, ih, add_assoc]

theorem isWalk_rev (G : DirGraph V E) {u v : V} {w : List (E × Bool)}
    (hw : IsWalk G u v w) : IsWalk G v u (revWalk w) := by
  induction w generalizing u with
  | nil => cases hw; rfl
  | cons s ws ih =>
    rcases hw with ⟨hs, hws⟩
    have h1 := ih hws
    have h2 : IsWalk G (stepEnd G s) u [stepRev s] := by
      refine ⟨stepStart_rev G s, ?_⟩
      rw [stepEnd_rev, hs]; rfl
    simpa [revWalk, List.map_cons, List.reverse_cons] using isWalk_append G h1 h2

theorem walkSum_rev (ω : E → ℝ) (w : List (E × Bool)) :
    walkSum ω (revWalk w) = -walkSum ω w := by
  induction w with
  | nil => simp [revWalk, walkSum]
  | cons s ws ih =>
    simp only [revWalk, List.map_cons, List.reverse_cons, walkSum_append, walkSum,
      stepEval_rev, add_zero] at ih ⊢
    linarith

theorem walkSum_add (ω η : E → ℝ) (w : List (E × Bool)) :
    walkSum (ω + η) w = walkSum ω w + walkSum η w := by
  induction w with
  | nil => simp [walkSum]
  | cons _ _ ih => simp only [walkSum, stepEval_add, ih]; ring

theorem walkSum_sub (ω η : E → ℝ) (w : List (E × Bool)) :
    walkSum (ω - η) w = walkSum ω w - walkSum η w := by
  induction w with
  | nil => simp [walkSum]
  | cons _ _ ih => simp only [walkSum, stepEval_sub, ih]; ring

theorem walkSum_d0 (G : DirGraph V E) (φ : V → ℝ) {u v : V} {w : List (E × Bool)}
    (hw : IsWalk G u v w) : walkSum (d0 G φ) w = φ v - φ u := by
  induction w generalizing u with
  | nil => cases hw; simp [walkSum]
  | cons s ws ih => rcases hw with ⟨hs, hws⟩; rw [walkSum, stepEval_d0, hs, ih hws]; ring

theorem d0_cycleSum_zero (G : DirGraph V E) (φ : V → ℝ) {u : V} {γ : List (E × Bool)}
    (hγ : IsWalk G u u γ) : walkSum (d0 G φ) γ = 0 := by
  rw [walkSum_d0 G φ hγ, sub_self]

theorem exact_cycleSum_zero (G : DirGraph V E) {ω : E → ℝ} (hex : IsExact G ω)
    {u : V} {γ : List (E × Bool)} (hγ : IsWalk G u u γ) : walkSum ω γ = 0 := by
  rcases hex with ⟨φ, rfl⟩; exact d0_cycleSum_zero G φ hγ

def Reachable (G : DirGraph V E) (u v : V) : Prop :=
  ∃ w : List (E × Bool), IsWalk G u v w

theorem reachable_equivalence (G : DirGraph V E) : Equivalence (Reachable G) where
  refl _ := ⟨[], rfl⟩
  symm := fun ⟨w, hw⟩ => ⟨revWalk w, isWalk_rev G hw⟩
  trans := fun ⟨w₁, h₁⟩ ⟨w₂, h₂⟩ => ⟨w₁ ++ w₂, isWalk_append G h₁ h₂⟩

/-- **Discrete Poincaré / Gluing Theorem:**
On any directed multigraph, a 1-cochain is exact iff every closed oriented walk has zero circulation. -/
theorem exact_iff_zero_cycle_residue (G : DirGraph V E) (ω : E → ℝ) :
    IsExact G ω ↔ ∀ (u : V) (γ : List (E × Bool)), IsWalk G u u γ → walkSum ω γ = 0 := by
  constructor
  · intro hex _ γ hγ; exact exact_cycleSum_zero G hex hγ
  · intro hzero
    let S : Setoid V := ⟨Reachable G, reachable_equivalence G⟩
    let root : V → V := fun v => @Quotient.out V S (Quotient.mk S v)
    have hroot_reach : ∀ v : V, Reachable G (root v) v := fun v =>
      @Quotient.exact V S (root v) v (Quotient.out_eq (Quotient.mk S v))
    choose path hpath using hroot_reach
    refine ⟨fun v => walkSum ω (path v), ?_⟩
    funext e
    have hrel : Reachable G (G.src e) (G.tgt e) := ⟨[(e, true)], ⟨rfl, rfl⟩⟩
    have hroot_eq : root (G.src e) = root (G.tgt e) :=
      congrArg (@Quotient.out V S) (Quotient.sound hrel)
    have hwalk_src : IsWalk G (root (G.src e)) (G.src e) (path (G.src e)) := hpath (G.src e)
    have hwalk_tgt : IsWalk G (root (G.src e)) (G.tgt e) (path (G.tgt e)) := by
      simpa only [hroot_eq] using hpath (G.tgt e)
    let γ : List (E × Bool) := path (G.src e) ++ [(e, true)] ++ revWalk (path (G.tgt e))
    have hclosed : IsWalk G (root (G.src e)) (root (G.src e)) γ :=
      isWalk_append G (isWalk_append G hwalk_src ⟨rfl, rfl⟩) (isWalk_rev G hwalk_tgt)
    have hsum := hzero (root (G.src e)) γ hclosed
    simp only [γ, walkSum_append, walkSum, stepEval, ↓reduceIte, add_zero, walkSum_rev] at hsum
    dsimp only [d0]; linarith

section WeightedHodge

variable [DecidableEq V] [Fintype V] [Fintype E]

def inner1 (W : E → ℝ) (ω η : E → ℝ) : ℝ := ∑ e : E, W e * ω e * η e

def energy (W : E → ℝ) (ω : E → ℝ) : ℝ := inner1 W ω ω

def wdiv (G : DirGraph V E) (W : E → ℝ) (η : E → ℝ) (v : V) : ℝ :=
  (∑ e : E, if G.tgt e = v then W e * η e else 0) -
    (∑ e : E, if G.src e = v then W e * η e else 0)

def boundary (G : DirGraph V E) (c : E → ℝ) (v : V) : ℝ := wdiv G (fun _ => 1) c v

def IsHarmonic (G : DirGraph V E) (W : E → ℝ) (h : E → ℝ) : Prop := wdiv G W h = 0

omit [DecidableEq V] [Fintype V] in
theorem inner1_symm (W ω η : E → ℝ) : inner1 W ω η = inner1 W η ω :=
  Finset.sum_congr rfl fun _ _ => by ring

omit [DecidableEq V] [Fintype V] in
theorem inner1_add_left (W ω₁ ω₂ η : E → ℝ) :
    inner1 W (ω₁ + ω₂) η = inner1 W ω₁ η + inner1 W ω₂ η := by
  simp only [inner1, Pi.add_apply, ← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun _ _ => by ring

omit [DecidableEq V] [Fintype V] in
theorem energy_eq_sum_sq (W ω : E → ℝ) : energy W ω = ∑ e : E, W e * (ω e) ^ 2 :=
  Finset.sum_congr rfl fun _ _ => by ring

omit [DecidableEq V] [Fintype V] in
theorem energy_eq_zero_iff (W : E → ℝ) (hW : ∀ e, 0 < W e) (ω : E → ℝ) :
    energy W ω = 0 ↔ ω = 0 := by
  rw [energy_eq_sum_sq]
  constructor
  · intro hzero
    have hall := (Finset.sum_eq_zero_iff_of_nonneg fun e _ =>
      mul_nonneg (hW e).le (sq_nonneg _)).mp hzero
    funext e
    exact sq_eq_zero_iff.mp ((mul_eq_zero.mp (hall e (Finset.mem_univ e))).resolve_left (ne_of_gt (hW e)))
  · rintro rfl; simp

theorem inner1_d0_eq_sum_wdiv (G : DirGraph V E) (W : E → ℝ) (φ : V → ℝ) (η : E → ℝ) :
    inner1 W (d0 G φ) η = ∑ v : V, φ v * wdiv G W η v := by
  have hreidx : ∀ f : E → V, (∑ e : E, φ (f e) * (W e * η e)) =
      ∑ v : V, φ v * (∑ e : E, if f e = v then W e * η e else 0) := fun f =>
    calc (∑ e : E, φ (f e) * (W e * η e))
        = ∑ e : E, ∑ v : V, if f e = v then φ v * (W e * η e) else 0 :=
            Finset.sum_congr rfl fun e _ => by simp
      _ = ∑ v : V, ∑ e : E, if f e = v then φ v * (W e * η e) else 0 := Finset.sum_comm
      _ = ∑ v : V, φ v * (∑ e : E, if f e = v then W e * η e else 0) :=
            Finset.sum_congr rfl fun v _ => by
              rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun e _ => by split_ifs <;> ring
  have hlhs : inner1 W (d0 G φ) η =
      (∑ e : E, φ (G.tgt e) * (W e * η e)) - (∑ e : E, φ (G.src e) * (W e * η e)) := by
    unfold inner1 d0; rw [← Finset.sum_sub_distrib]
    exact Finset.sum_congr rfl fun _ _ => by ring
  rw [hlhs, hreidx G.tgt, hreidx G.src, ← Finset.sum_sub_distrib]
  exact Finset.sum_congr rfl fun _ _ => by unfold wdiv; ring

theorem inner_exact_harmonic_zero (G : DirGraph V E) (W : E → ℝ) (φ : V → ℝ) {h : E → ℝ}
    (hh : IsHarmonic G W h) : inner1 W (d0 G φ) h = 0 := by
  rw [inner1_d0_eq_sum_wdiv, hh]; simp

theorem isHarmonic_iff_ortho_d0 (G : DirGraph V E) (W : E → ℝ) (h : E → ℝ) :
    IsHarmonic G W h ↔ ∀ φ : V → ℝ, inner1 W (d0 G φ) h = 0 := by
  constructor
  · intro hh φ; exact inner_exact_harmonic_zero G W φ hh
  · intro hortho
    funext v
    have hv := hortho (fun u => if u = v then 1 else 0)
    rw [inner1_d0_eq_sum_wdiv] at hv; simpa using hv

theorem hodge_decomposition (G : DirGraph V E) (W : E → ℝ) (hW : ∀ e, 0 < W e) (ω : E → ℝ) :
    ∃ (φ : V → ℝ) (h : E → ℝ),
      ω = d0 G φ + h ∧ IsHarmonic G W h ∧ inner1 W (d0 G φ) h = 0 := by
  let s : E → ℝ := fun e => Real.sqrt (W e)
  have hs_ne : ∀ e, s e ≠ 0 := fun e => ne_of_gt (Real.sqrt_pos.mpr (hW e))
  have hs_sq : ∀ e, s e * s e = W e := fun e => Real.mul_self_sqrt (hW e).le
  let L : (V → ℝ) →ₗ[ℝ] EuclideanSpace ℝ E :=
    { toFun := fun φ => (EuclideanSpace.equiv E ℝ).symm (fun e => s e * d0 G φ e)
      map_add' := fun _ _ => by ext e; simp [d0_add, mul_add]
      map_smul' := fun _ _ => by ext e; simp [d0_smul]; ring }
  let K : Submodule ℝ (EuclideanSpace ℝ E) := LinearMap.range L
  let y : EuclideanSpace ℝ E := (EuclideanSpace.equiv E ℝ).symm (fun e => s e * ω e)
  have hmem_sup : y ∈ K ⊔ Kᗮ := by rw [K.sup_orthogonal_of_hasOrthogonalProjection]; trivial
  rcases Submodule.mem_sup.mp hmem_sup with ⟨p, ⟨φ, hφ⟩, q, hq_ortho, hpq⟩
  let h : E → ℝ := fun e => q e / s e
  have hdecomp : ω = d0 G φ + h := by
    funext e
    have hpqe : p e + q e = s e * ω e := congrArg (fun z : EuclideanSpace ℝ E => z e) hpq
    have hpe : p e = s e * d0 G φ e := by simpa [L] using congrArg (fun z : EuclideanSpace ℝ E => z e) hφ.symm
    have hqe : q e = s e * ω e - s e * d0 G φ e := by linarith
    simp only [Pi.add_apply, h, hqe]; field_simp [hs_ne e]; ring
  have hharm : IsHarmonic G W h := by
    rw [isHarmonic_iff_ortho_d0]; intro ψ
    have hinner : inner ℝ (L ψ) q = 0 := by
      simpa [real_inner_comm] using (Submodule.mem_orthogonal K q).mp hq_ortho (L ψ) ⟨ψ, rfl⟩
    have hcalc : inner1 W (d0 G ψ) h = inner ℝ (L ψ) q := by
      rw [EuclideanSpace.inner_eq_star_dotProduct]
      simp only [dotProduct, star_trivial, inner1]
      refine Finset.sum_congr rfl fun e _ => ?_
      change W e * d0 G ψ e * (q e / s e) = q e * (s e * d0 G ψ e)
      rw [← hs_sq e]; field_simp [hs_ne e]
    rw [hcalc, hinner]
  exact ⟨φ, h, hdecomp, hharm, inner_exact_harmonic_zero G W φ hharm⟩

def walkCount [DecidableEq E] : List (E × Bool) → E → ℝ
  | [], _ => 0
  | s :: ws, e => (if s.1 = e then (if s.2 then 1 else -1) else 0) + walkCount ws e

omit [DecidableEq V] [Fintype V] in
theorem walkSum_eq_sum_walkCount [DecidableEq E] (ω : E → ℝ) (γ : List (E × Bool)) :
    walkSum ω γ = ∑ e : E, walkCount γ e * ω e := by
  induction γ with
  | nil => simp [walkSum, walkCount]
  | cons s ws ih =>
    rw [walkSum, ih]; simp only [walkCount, add_mul, Finset.sum_add_distrib]
    congr 1
    rw [Finset.sum_eq_single s.1 (fun _ _ hne => by simp [Ne.symm hne])
      (fun h => absurd (Finset.mem_univ s.1) h)]
    cases hb : s.2 <;> simp [stepEval, hb]

noncomputable def cycleResistance [DecidableEq E] (W : E → ℝ) (γ : List (E × Bool)) : ℝ :=
  ∑ e : E, (walkCount γ e) ^ 2 / W e

omit [DecidableEq V] [Fintype V] in
/-- Quantitative Cauchy–Schwarz cycle-resistance `L²` lower bound on residual energy. -/
theorem cycle_residue_sq_le_resistance_mul_energy [DecidableEq E]
    (G : DirGraph V E) (W : E → ℝ) (hW : ∀ e, 0 < W e)
    {ω : E → ℝ} {φ : V → ℝ} {h : E → ℝ} (hdecomp : ω = d0 G φ + h)
    {u : V} {γ : List (E × Bool)} (hγ : IsWalk G u u γ) :
    (walkSum ω γ) ^ 2 ≤ cycleResistance W γ * energy W h := by
  have hws : walkSum ω γ = walkSum h γ := by
    rw [hdecomp, walkSum_add, d0_cycleSum_zero G φ hγ, zero_add]
  rw [hws, walkSum_eq_sum_walkCount]
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq (Finset.univ : Finset E)
    (fun e => walkCount γ e / Real.sqrt (W e)) (fun e => Real.sqrt (W e) * h e)
  have h1 : (∑ e : E, walkCount γ e / Real.sqrt (W e) * (Real.sqrt (W e) * h e)) =
      ∑ e : E, walkCount γ e * h e :=
    Finset.sum_congr rfl fun e _ => by
      have hs : Real.sqrt (W e) ≠ 0 := ne_of_gt (Real.sqrt_pos.mpr (hW e)); field_simp [hs]
  have h2 : (∑ e : E, (walkCount γ e / Real.sqrt (W e)) ^ 2) = cycleResistance W γ :=
    Finset.sum_congr rfl fun e _ => by rw [div_pow, Real.sq_sqrt (hW e).le]
  have h3 : (∑ e : E, (Real.sqrt (W e) * h e) ^ 2) = energy W h := by
    rw [energy_eq_sum_sq]; exact Finset.sum_congr rfl fun e _ => by rw [mul_pow, Real.sq_sqrt (hW e).le]
  rwa [h1, h2, h3] at hcs

/-- Algebraic cycle-space orthogonality characterization of exact 1-cochains on finite graphs. -/
theorem exact_iff_cycleSpace_ortho (G : DirGraph V E) (ω : E → ℝ) :
    IsExact G ω ↔ ∀ c : E → ℝ, boundary G c = 0 → (∑ e : E, ω e * c e) = 0 := by
  constructor
  · rintro ⟨φ, rfl⟩ c hc
    have h := inner1_d0_eq_sum_wdiv G (fun _ => 1) φ c
    have h1 : inner1 (fun _ => 1) (d0 G φ) c = ∑ e : E, d0 G φ e * c e :=
      Finset.sum_congr rfl fun _ _ => by ring
    have hb : wdiv G (fun _ => 1) c = 0 := hc
    rw [h1, hb] at h; simpa using h
  · intro hortho
    rcases hodge_decomposition G (fun _ => 1) (fun _ => zero_lt_one) ω with
      ⟨φ, h, hdecomp, hharm, hinner⟩
    have hzero := hortho h hharm
    have hsum : inner1 (fun _ => 1) ω h = ∑ e : E, ω e * h e :=
      Finset.sum_congr rfl fun _ _ => by ring
    have h2 : inner1 (fun _ => 1) ω h = inner1 (fun _ => 1) (d0 G φ) h + energy (fun _ => 1) h := by
      rw [hdecomp, inner1_add_left]; rfl
    have hh0 : h = 0 := (energy_eq_zero_iff (fun _ => 1) (fun _ => zero_lt_one) h).mp (by linarith)
    exact ⟨φ, by rw [hdecomp, hh0, add_zero]⟩

end WeightedHodge

end GraphWalksAndHodge

/-! ### 3.2 General Finite-Dimensional Rank Perturbation & Euler–Poincaré Core -/

section LinearRankCore

variable {E₀ E₁ : Type*}

/-- Subadditivity of linear-map rank: `rank (A + B) ≤ rank A + rank B`. -/
theorem finrank_range_add_le
    [AddCommGroup E₀] [Module ℝ E₀] [AddCommGroup E₁] [Module ℝ E₁] [FiniteDimensional ℝ E₁]
    (A B : E₀ →ₗ[ℝ] E₁) :
    Module.finrank ℝ (LinearMap.range (A + B)) ≤
      Module.finrank ℝ (LinearMap.range A) + Module.finrank ℝ (LinearMap.range B) := by
  have hsub : LinearMap.range (A + B) ≤ LinearMap.range A ⊔ LinearMap.range B := by
    rintro y ⟨x, rfl⟩
    exact Submodule.add_mem_sup ⟨x, rfl⟩ ⟨x, rfl⟩
  have h1 := Submodule.finrank_mono hsub
  have h2 := Submodule.finrank_sup_add_finrank_inf_eq (LinearMap.range A) (LinearMap.range B)
  omega

theorem range_neg_eq [AddCommGroup E₀] [Module ℝ E₀] [AddCommGroup E₁] [Module ℝ E₁]
    (Δ : E₀ →ₗ[ℝ] E₁) : LinearMap.range (-Δ) = LinearMap.range Δ := by
  ext y
  constructor
  · rintro ⟨x, rfl⟩; exact ⟨-x, by simp⟩
  · rintro ⟨x, rfl⟩; exact ⟨-x, by simp⟩

/-- **General Rank-Perturbation Inequality:** `|rank B - rank A| ≤ rank (B - A)`. -/
theorem linear_rank_change_le
    [AddCommGroup E₀] [Module ℝ E₀] [AddCommGroup E₁] [Module ℝ E₁] [FiniteDimensional ℝ E₁]
    (A B : E₀ →ₗ[ℝ] E₁) :
    |(Module.finrank ℝ (LinearMap.range B) : ℤ) - (Module.finrank ℝ (LinearMap.range A) : ℤ)| ≤
      (Module.finrank ℝ (LinearMap.range (B - A)) : ℤ) := by
  have h1 : Module.finrank ℝ (LinearMap.range B) ≤
      Module.finrank ℝ (LinearMap.range A) + Module.finrank ℝ (LinearMap.range (B - A)) := by
    have heq : B = A + (B - A) := (add_sub_cancel A B).symm
    conv_lhs => rw [heq]
    exact finrank_range_add_le A (B - A)
  have h2 : Module.finrank ℝ (LinearMap.range A) ≤
      Module.finrank ℝ (LinearMap.range B) + Module.finrank ℝ (LinearMap.range (B - A)) := by
    have heq : A = B + (-(B - A)) := by abel
    have hle := finrank_range_add_le B (-(B - A))
    rw [← heq, range_neg_eq] at hle
    exact hle
  rw [abs_le]; omega

/-- **General Euler–Poincaré Identity for a 2-Term Complex:**
`dim E₀ + dim (E₁ / im δ) = dim E₁ + dim (ker δ)`. -/
theorem linear_euler_poincare
    [AddCommGroup E₀] [Module ℝ E₀] [FiniteDimensional ℝ E₀]
    [AddCommGroup E₁] [Module ℝ E₁] [FiniteDimensional ℝ E₁]
    (δ : E₀ →ₗ[ℝ] E₁) :
    Module.finrank ℝ E₀ + Module.finrank ℝ (E₁ ⧸ LinearMap.range δ) =
      Module.finrank ℝ E₁ + Module.finrank ℝ (LinearMap.ker δ) := by
  have h1 := LinearMap.finrank_range_add_finrank_ker δ
  have h2 := Submodule.finrank_quotient_add_finrank (LinearMap.range δ)
  omega

/-- **General Cokernel (`H¹`) Rank-Change Bound:**
`|(dim (E₁ / im δ')) - (dim (E₁ / im δ))| ≤ rank (δ' - δ)`. -/
theorem linear_cokernel_rank_change_le
    [AddCommGroup E₀] [Module ℝ E₀]
    [AddCommGroup E₁] [Module ℝ E₁] [FiniteDimensional ℝ E₁]
    (δ δ' : E₀ →ₗ[ℝ] E₁) :
    |(Module.finrank ℝ (E₁ ⧸ LinearMap.range δ') : ℤ) -
        (Module.finrank ℝ (E₁ ⧸ LinearMap.range δ) : ℤ)| ≤
      (Module.finrank ℝ (LinearMap.range (δ' - δ)) : ℤ) := by
  have hq := Submodule.finrank_quotient_add_finrank (LinearMap.range δ)
  have hq' := Submodule.finrank_quotient_add_finrank (LinearMap.range δ')
  have hrc := linear_rank_change_le δ δ'
  have hdiff : (Module.finrank ℝ (E₁ ⧸ LinearMap.range δ') : ℤ) -
      (Module.finrank ℝ (E₁ ⧸ LinearMap.range δ) : ℤ) =
      -((Module.finrank ℝ (LinearMap.range δ') : ℤ) -
        (Module.finrank ℝ (LinearMap.range δ) : ℤ)) := by omega
  rw [hdiff, abs_neg]; exact hrc

/-- **General Kernel (`H⁰`) Rank-Change Bound:**
`|(dim (ker δ')) - (dim (ker δ))| ≤ rank (δ' - δ)`. -/
theorem linear_kernel_rank_change_le
    [AddCommGroup E₀] [Module ℝ E₀] [FiniteDimensional ℝ E₀]
    [AddCommGroup E₁] [Module ℝ E₁] [FiniteDimensional ℝ E₁]
    (δ δ' : E₀ →ₗ[ℝ] E₁) :
    |(Module.finrank ℝ (LinearMap.ker δ') : ℤ) -
        (Module.finrank ℝ (LinearMap.ker δ) : ℤ)| ≤
      (Module.finrank ℝ (LinearMap.range (δ' - δ)) : ℤ) := by
  have hk := LinearMap.finrank_range_add_finrank_ker δ
  have hk' := LinearMap.finrank_range_add_finrank_ker δ'
  have hrc := linear_rank_change_le δ δ'
  have hdiff : (Module.finrank ℝ (LinearMap.ker δ') : ℤ) -
      (Module.finrank ℝ (LinearMap.ker δ) : ℤ) =
      -((Module.finrank ℝ (LinearMap.range δ') : ℤ) -
        (Module.finrank ℝ (LinearMap.range δ) : ℤ)) := by omega
  rw [hdiff, abs_neg]; exact hrc

end LinearRankCore

/-! ### 3.3 Linear-Restriction Cellular Sheaves, Sheaf Hodge Decomposition & Edit Rank Bounds -/

section CellularSheafHodge

/-- A finite-dimensional real linear-restriction cellular sheaf on a directed multigraph `G`. -/
structure CellularSheaf {V E : Type*} (G : DirGraph V E) where
  vDim : V → ℕ
  eDim : E → ℕ
  resSrc : ∀ e : E, (Fin (vDim (G.src e)) → ℝ) →ₗ[ℝ] (Fin (eDim e) → ℝ)
  resTgt : ∀ e : E, (Fin (vDim (G.tgt e)) → ℝ) →ₗ[ℝ] (Fin (eDim e) → ℝ)

variable {V E : Type*} {G : DirGraph V E}

/-- Total vertex-stalk 0-cochain Hilbert space `C⁰(G; F) = ⨁_v ℝ^{vDim v}`. -/
abbrev C0 (F : CellularSheaf G) := EuclideanSpace ℝ (Σ v : V, Fin (F.vDim v))

/-- Total edge-stalk 1-cochain Hilbert space `C¹(G; F) = ⨁_e ℝ^{eDim e}`. -/
abbrev C1 (F : CellularSheaf G) := EuclideanSpace ℝ (Σ e : E, Fin (F.eDim e))

def stalkAt (F : CellularSheaf G) (φ : C0 F) (v : V) : Fin (F.vDim v) → ℝ :=
  fun i => φ ⟨v, i⟩

/-- Sheaf coboundary operator `δ₀ : C⁰(G; F) →ₗ[ℝ] C¹(G; F)`. -/
noncomputable def δ0 (F : CellularSheaf G) : C0 F →ₗ[ℝ] C1 F where
  toFun φ :=
    (EuclideanSpace.equiv (Σ e : E, Fin (F.eDim e)) ℝ).symm (fun p =>
      F.resTgt p.1 (stalkAt F φ (G.tgt p.1)) p.2 -
        F.resSrc p.1 (stalkAt F φ (G.src p.1)) p.2)
  map_add' φ ψ := by
    ext ⟨e, i⟩
    have hadd_t : stalkAt F (φ + ψ) (G.tgt e) = stalkAt F φ (G.tgt e) + stalkAt F ψ (G.tgt e) := rfl
    have hadd_s : stalkAt F (φ + ψ) (G.src e) = stalkAt F φ (G.src e) + stalkAt F ψ (G.src e) := rfl
    change F.resTgt e (stalkAt F (φ + ψ) (G.tgt e)) i -
        F.resSrc e (stalkAt F (φ + ψ) (G.src e)) i =
      (F.resTgt e (stalkAt F φ (G.tgt e)) i - F.resSrc e (stalkAt F φ (G.src e)) i) +
      (F.resTgt e (stalkAt F ψ (G.tgt e)) i - F.resSrc e (stalkAt F ψ (G.src e)) i)
    rw [hadd_t, hadd_s, map_add, map_add]
    simp only [Pi.add_apply]; ring
  map_smul' c φ := by
    ext ⟨e, i⟩
    have hsmul_t : stalkAt F (c • φ) (G.tgt e) = c • stalkAt F φ (G.tgt e) := rfl
    have hsmul_s : stalkAt F (c • φ) (G.src e) = c • stalkAt F φ (G.src e) := rfl
    change F.resTgt e (stalkAt F (c • φ) (G.tgt e)) i -
        F.resSrc e (stalkAt F (c • φ) (G.src e)) i =
      c * (F.resTgt e (stalkAt F φ (G.tgt e)) i - F.resSrc e (stalkAt F φ (G.src e)) i)
    rw [hsmul_t, hsmul_s, map_smul, map_smul]
    simp only [Pi.smul_apply, smul_eq_mul]; ring

/-- Global sections `H⁰(G; F) = ker δ₀`. -/
noncomputable def H0 (F : CellularSheaf G) : Submodule ℝ (C0 F) := LinearMap.ker (δ0 F)

/-- First cohomology / gluing obstruction space `H¹(G; F) = C¹(G; F) ⧸ im δ₀`. -/
abbrev H1 (F : CellularSheaf G) := C1 F ⧸ LinearMap.range (δ0 F)

/-- A 0-cochain `φ` is a global section iff its restrictions agree across every edge. -/
theorem mem_H0_iff_agree (F : CellularSheaf G) (φ : C0 F) :
    φ ∈ H0 F ↔ ∀ e : E, F.resTgt e (stalkAt F φ (G.tgt e)) = F.resSrc e (stalkAt F φ (G.src e)) := by
  rw [H0, LinearMap.mem_ker]
  constructor
  · intro h e
    funext i
    have hi := congrArg (fun z : C1 F => z ⟨e, i⟩) h
    change F.resTgt e (stalkAt F φ (G.tgt e)) i - F.resSrc e (stalkAt F φ (G.src e)) i = 0 at hi
    linarith
  · intro h
    ext ⟨e, i⟩
    change F.resTgt e (stalkAt F φ (G.tgt e)) i - F.resSrc e (stalkAt F φ (G.src e)) i = 0
    rw [h e, sub_self]

/-- Constant-stalk specialization (`ℝ` on every vertex & edge, identity restrictions). -/
abbrev constantSheaf (G : DirGraph V E) : CellularSheaf G where
  vDim _ := 1
  eDim _ := 1
  resSrc _ := LinearMap.id
  resTgt _ := LinearMap.id

theorem constantSheaf_δ0_eq_d0 (G : DirGraph V E) (φ : C0 (constantSheaf G)) (e : E) :
    δ0 (constantSheaf G) φ ⟨e, 0⟩ = d0 G (fun v => φ ⟨v, 0⟩) e := rfl

section FiniteSheafHodge

variable [Fintype V] [Fintype E]

/-- Adjoint codifferential `δ₀ᵀ : C¹(G; F) →ₗ[ℝ] C⁰(G; F)`. -/
noncomputable def δ0Adjoint (F : CellularSheaf G) : C1 F →ₗ[ℝ] C0 F :=
  LinearMap.adjoint (δ0 F)

/-- Sheaf Laplacian `L_F = δ₀ᵀ ∘ δ₀ : C⁰(G; F) →ₗ[ℝ] C⁰(G; F)`. -/
noncomputable def sheafLaplacian (F : CellularSheaf G) : C0 F →ₗ[ℝ] C0 F :=
  (δ0Adjoint F).comp (δ0 F)

/-- Harmonic 1-cochains `Harmonic1 F = ker δ₀ᵀ`. -/
noncomputable def Harmonic1 (F : CellularSheaf G) : Submodule ℝ (C1 F) :=
  LinearMap.ker (δ0Adjoint F)

theorem harmonic1_eq_range_ortho (F : CellularSheaf G) :
    Harmonic1 F = (LinearMap.range (δ0 F))ᗮ := by
  ext ω
  rw [Harmonic1, LinearMap.mem_ker, Submodule.mem_orthogonal]
  constructor
  · intro hker y hy
    rcases hy with ⟨φ, rfl⟩
    rw [← LinearMap.adjoint_inner_right, show LinearMap.adjoint (δ0 F) ω = 0 from hker,
      inner_zero_right]
  · intro hortho
    apply ext_inner_left ℝ
    intro φ
    unfold δ0Adjoint
    rw [inner_zero_right, LinearMap.adjoint_inner_right]
    exact hortho (δ0 F φ) ⟨φ, rfl⟩

theorem inner_sheafLaplacian (F : CellularSheaf G) (φ ψ : C0 F) :
    inner ℝ φ (sheafLaplacian F ψ) = inner ℝ (δ0 F φ) (δ0 F ψ) :=
  LinearMap.adjoint_inner_right (δ0 F) φ (δ0 F ψ)

theorem sheafLaplacian_psd (F : CellularSheaf G) (φ : C0 F) :
    inner ℝ φ (sheafLaplacian F φ) = ‖δ0 F φ‖ ^ 2 ∧ 0 ≤ inner ℝ φ (sheafLaplacian F φ) := by
  rw [inner_sheafLaplacian, real_inner_self_eq_norm_sq]
  exact ⟨rfl, sq_nonneg _⟩

theorem ker_sheafLaplacian_eq_H0 (F : CellularSheaf G) :
    LinearMap.ker (sheafLaplacian F) = H0 F := by
  ext φ
  rw [LinearMap.mem_ker, H0, LinearMap.mem_ker]
  constructor
  · intro hL
    have h0 : ‖δ0 F φ‖ ^ 2 = 0 := by
      have hpsd := (sheafLaplacian_psd F φ).1
      rw [hL, inner_zero_right] at hpsd
      exact hpsd.symm
    exact norm_eq_zero.mp (sq_eq_zero_iff.mp h0)
  · intro hδ; simp [sheafLaplacian, hδ]

/-- **Cellular Sheaf Hodge Orthogonal Decomposition:**
Every 1-cochain decomposes into an exact coboundary plus a harmonic 1-cochain with Pythagorean energy split. -/
theorem sheaf_hodge_decomposition (F : CellularSheaf G) (ω : C1 F) :
    ∃ (φ : C0 F) (h : C1 F),
      ω = δ0 F φ + h ∧
      h ∈ Harmonic1 F ∧
      inner ℝ (δ0 F φ) h = 0 ∧
      ‖ω‖ ^ 2 = ‖δ0 F φ‖ ^ 2 + ‖h‖ ^ 2 := by
  let K : Submodule ℝ (C1 F) := LinearMap.range (δ0 F)
  have hmem : ω ∈ K ⊔ Kᗮ := by
    rw [K.sup_orthogonal_of_hasOrthogonalProjection]; trivial
  rcases Submodule.mem_sup.mp hmem with ⟨p, ⟨φ, rfl⟩, h, hh, hadd⟩
  have hharm : h ∈ Harmonic1 F := by rw [harmonic1_eq_range_ortho]; exact hh
  have hortho : inner ℝ (δ0 F φ) h = 0 :=
    (Submodule.mem_orthogonal K h).mp hh (δ0 F φ) ⟨φ, rfl⟩
  refine ⟨φ, h, hadd.symm, hharm, hortho, ?_⟩
  rw [← hadd, norm_add_sq_real, hortho]; ring

/-- Minimum `L²` disagreement optimality of cellular sheaf harmonic projection. -/
theorem sheaf_hodge_min_l2 (F : CellularSheaf G) {ω : C1 F} {φ : C0 F} {h : C1 F}
    (hdecomp : ω = δ0 F φ + h) (hh : h ∈ Harmonic1 F) (ψ : C0 F) :
    ‖ω - δ0 F ψ‖ ^ 2 = ‖h‖ ^ 2 + ‖δ0 F (φ - ψ)‖ ^ 2 ∧
    ‖h‖ ^ 2 ≤ ‖ω - δ0 F ψ‖ ^ 2 ∧
    (‖ω - δ0 F ψ‖ ^ 2 = ‖h‖ ^ 2 ↔ δ0 F ψ = δ0 F φ) := by
  have hrew : ω - δ0 F ψ = δ0 F (φ - ψ) + h := by rw [hdecomp, map_sub]; abel
  have hortho : inner ℝ (δ0 F (φ - ψ)) h = 0 := by
    rw [harmonic1_eq_range_ortho] at hh
    exact (Submodule.mem_orthogonal _ h).mp hh (δ0 F (φ - ψ)) ⟨φ - ψ, rfl⟩
  have hsplit : ‖ω - δ0 F ψ‖ ^ 2 = ‖δ0 F (φ - ψ)‖ ^ 2 + ‖h‖ ^ 2 := by
    rw [hrew, norm_add_sq_real, hortho]; ring
  refine ⟨by linarith, by nlinarith [sq_nonneg ‖δ0 F (φ - ψ)‖], ?_⟩
  constructor
  · intro heq
    have h0 : ‖δ0 F (φ - ψ)‖ = 0 := sq_eq_zero_iff.mp (by linarith)
    have hsub0 : δ0 F φ - δ0 F ψ = 0 := by rw [← map_sub]; exact norm_eq_zero.mp h0
    exact (sub_eq_zero.mp hsub0).symm
  · intro heq
    have hsub0 : δ0 F (φ - ψ) = 0 := by rw [map_sub, heq, sub_self]
    rw [hsplit, hsub0, norm_zero]; ring

/-- **Sheaf Hodge Isomorphism:** `Harmonic1 F ≃ₗ[ℝ] H¹(G; F)`. -/
noncomputable def harmonic1_equiv_H1 (F : CellularSheaf G) :
    Harmonic1 F ≃ₗ[ℝ] H1 F := by
  have hcompl : IsCompl (LinearMap.range (δ0 F)) (Harmonic1 F) := by
    rw [harmonic1_eq_range_ortho]
    exact ⟨disjoint_iff.mpr (Submodule.inf_orthogonal_eq_bot _),
      codisjoint_iff.mpr (LinearMap.range (δ0 F)).sup_orthogonal_of_hasOrthogonalProjection⟩
  exact (Submodule.quotientEquivOfIsCompl (LinearMap.range (δ0 F)) (Harmonic1 F) hcompl).symm

theorem finrank_H1_eq_finrank_harmonic1 (F : CellularSheaf G) :
    Module.finrank ℝ (H1 F) = Module.finrank ℝ (Harmonic1 F) :=
  (harmonic1_equiv_H1 F).symm.finrank_eq

/-- **Cellular Sheaf Euler–Poincaré Formula:**
`dim C⁰(G; F) + dim H¹(G; F) = dim C¹(G; F) + dim H⁰(G; F)`. -/
theorem sheaf_euler_poincare (F : CellularSheaf G) :
    Module.finrank ℝ (C0 F) + Module.finrank ℝ (H1 F) =
      Module.finrank ℝ (C1 F) + Module.finrank ℝ (H0 F) :=
  linear_euler_poincare (δ0 F)

/-- Sheaf with edited linear restriction maps preserving all stalk dimensions. -/
noncomputable abbrev editedSheaf (F : CellularSheaf G)
    (resSrc' : ∀ e : E, (Fin (F.vDim (G.src e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ))
    (resTgt' : ∀ e : E, (Fin (F.vDim (G.tgt e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ)) :
    CellularSheaf G where
  vDim := F.vDim
  eDim := F.eDim
  resSrc := resSrc'
  resTgt := resTgt'

omit [Fintype V] in
/-- **Incremental Edit `H¹` Rank-Change Law:**
Editing restriction maps shifts `dim H¹` by at most `rank (δ₀(F') - δ₀(F))`. -/
theorem sheaf_H1_rank_change_bound (F : CellularSheaf G)
    (resSrc' : ∀ e : E, (Fin (F.vDim (G.src e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ))
    (resTgt' : ∀ e : E, (Fin (F.vDim (G.tgt e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ)) :
    let F' := editedSheaf F resSrc' resTgt'
    |(Module.finrank ℝ (H1 F') : ℤ) - (Module.finrank ℝ (H1 F) : ℤ)| ≤
      (Module.finrank ℝ (LinearMap.range (δ0 F' - δ0 F)) : ℤ) :=
  linear_cokernel_rank_change_le (δ0 F) (δ0 (editedSheaf F resSrc' resTgt'))

/-- **Incremental Edit `H⁰` Rank-Change Law:**
Editing restriction maps shifts `dim H⁰` by at most `rank (δ₀(F') - δ₀(F))`. -/
theorem sheaf_H0_rank_change_bound (F : CellularSheaf G)
    (resSrc' : ∀ e : E, (Fin (F.vDim (G.src e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ))
    (resTgt' : ∀ e : E, (Fin (F.vDim (G.tgt e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ)) :
    let F' := editedSheaf F resSrc' resTgt'
    |(Module.finrank ℝ (H0 F') : ℤ) - (Module.finrank ℝ (H0 F) : ℤ)| ≤
      (Module.finrank ℝ (LinearMap.range (δ0 F' - δ0 F)) : ℤ) :=
  linear_kernel_rank_change_le (δ0 F) (δ0 (editedSheaf F resSrc' resTgt'))

/-- Rank-1 restriction edits change `dim H¹` and `dim H⁰` by at most `1`. -/
theorem sheaf_rank1_edit_bound (F : CellularSheaf G)
    (resSrc' : ∀ e : E, (Fin (F.vDim (G.src e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ))
    (resTgt' : ∀ e : E, (Fin (F.vDim (G.tgt e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ))
    (hr1 : Module.finrank ℝ (LinearMap.range (δ0 (editedSheaf F resSrc' resTgt') - δ0 F)) ≤ 1) :
    let F' := editedSheaf F resSrc' resTgt'
    |(Module.finrank ℝ (H1 F') : ℤ) - (Module.finrank ℝ (H1 F) : ℤ)| ≤ 1 ∧
    |(Module.finrank ℝ (H0 F') : ℤ) - (Module.finrank ℝ (H0 F) : ℤ)| ≤ 1 := by
  intro F'
  have hr1z : (Module.finrank ℝ (LinearMap.range (δ0 F' - δ0 F)) : ℤ) ≤ 1 := by exact_mod_cast hr1
  exact ⟨le_trans (sheaf_H1_rank_change_bound F resSrc' resTgt') hr1z,
    le_trans (sheaf_H0_rank_change_bound F resSrc' resTgt') hr1z⟩

omit [Fintype V] in
/-- **Low-Rank Edit Obstruction Survival:**
Whenever `rank (δ₀(F') - δ₀(F)) < dim H¹(G; F)`, gluing obstructions strictly survive (`0 < dim H¹(F')`). -/
theorem obstruction_survives_low_rank_edit (F : CellularSheaf G)
    (resSrc' : ∀ e : E, (Fin (F.vDim (G.src e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ))
    (resTgt' : ∀ e : E, (Fin (F.vDim (G.tgt e)) → ℝ) →ₗ[ℝ] (Fin (F.eDim e) → ℝ))
    (hlt : Module.finrank ℝ (LinearMap.range (δ0 (editedSheaf F resSrc' resTgt') - δ0 F)) <
      Module.finrank ℝ (H1 F)) :
    let F' := editedSheaf F resSrc' resTgt'
    0 < Module.finrank ℝ (H1 F') ∧
      Module.finrank ℝ (H1 F) - Module.finrank ℝ (LinearMap.range (δ0 F' - δ0 F)) ≤
        Module.finrank ℝ (H1 F') := by
  intro F'
  have h1 := (abs_le.mp (sheaf_H1_rank_change_bound F resSrc' resTgt')).1
  dsimp only [F'] at h1 ⊢
  omega

end FiniteSheafHodge

end CellularSheafHodge

end DiscreteGraphAndCellularSheaf

/-! ============================================================================================
    PART IV — GLUING OBSTRUCTION SPINE: REFINEMENT TOWERS, SHARP L∞ CYCLE FLOOR,
              HYPERCUBE 2-FACE CURL & FINITE-COVER ABELIAN ČECH GLUING
    ============================================================================================ -/

section GluingObstructionSpine

/-! ### 4.1 Refinement Towers, Cofinal-Summit Saturation Basis & Terminal-Spine Collapse -/

section RefinementTowers

/-- A refinement poset `P` with monotone reachable carriers `R p ⊆ R q`
and stage equivalences `E p` satisfying trace factorization `E q |_{R p} ⊆ E p`. -/
structure RefinementTower (P U : Type*) [PartialOrder P] where
  R : P → Set U
  monoR : ∀ {p q : P}, p ≤ q → R p ⊆ R q
  E : P → U → U → Prop
  equivE : ∀ p : P, Equivalence (E p)
  traceFactor : ∀ {p q : P}, p ≤ q → ∀ {x y : U}, x ∈ R p → y ∈ R p → E q x y → E p x y

namespace RefinementTower

variable {P U : Type*} [PartialOrder P]

/-- Pointwise lifting form of the Beck–Chevalley saturation cell `BC(k, j, i)`. -/
def BC (T : RefinementTower P U) (k j i : P) : Prop :=
  ∀ y ∈ T.R j, ∀ a ∈ T.R i, T.E j y a → ∃ a' ∈ T.R i, T.E k y a'

theorem bc_refl (T : RefinementTower P U) (t i : P) : T.BC t i i :=
  fun y hy _ _ _ => ⟨y, hy, (T.equivE t).refl y⟩

theorem bc_mono_summit (T : RefinementTower P U) {i j k t : P}
    (hij : i ≤ j) (hjk : j ≤ k) (hkt : k ≤ t) (hbc : T.BC t j i) :
    T.BC k j i := by
  intro y hy a ha hE
  rcases hbc y hy a ha hE with ⟨a', ha', hEt⟩
  exact ⟨a', ha', T.traceFactor hkt (T.monoR hjk hy) (T.monoR (le_trans hij hjk) ha') hEt⟩

theorem bc_vertical_paste (T : RefinementTower P U) {i m j t : P}
    (him : i ≤ m) (hmj : m ≤ j) (hjt : j ≤ t)
    (hjm : T.BC t j m) (hmi : T.BC t m i) :
    T.BC t j i := by
  intro y hy a ha hEj
  rcases hjm y hy a (T.monoR him ha) hEj with ⟨am, ham, hEt_yam⟩
  have hEj_yam : T.E j y am := T.traceFactor hjt hy (T.monoR hmj ham) hEt_yam
  have hEj_ama : T.E j am a := (T.equivE j).trans ((T.equivE j).symm hEj_yam) hEj
  have hEm_ama : T.E m am a := T.traceFactor hmj ham (T.monoR him ha) hEj_ama
  rcases hmi am ham a ha hEm_ama with ⟨a', ha', hEt_ama'⟩
  exact ⟨a', ha', (T.equivE t).trans hEt_yam hEt_ama'⟩

theorem exists_maximal_ge [Fintype P] (k : P) : ∃ t : P, k ≤ t ∧ IsMax t := by
  classical
  let S : Finset P := Finset.univ.filter (fun z => k ≤ z)
  have hne : S.Nonempty := ⟨k, Finset.mem_filter.mpr ⟨Finset.mem_univ k, le_rfl⟩⟩
  rcases S.exists_maximal hne with ⟨t, htS, hmax⟩
  refine ⟨t, (Finset.mem_filter.mp htS).2, fun z htz => ?_⟩
  exact hmax (Finset.mem_filter.mpr ⟨Finset.mem_univ z, le_trans (Finset.mem_filter.mp htS).2 htz⟩) htz

theorem exists_covBy_between [Fintype P] {i j : P} (hij : i < j) :
    ∃ m : P, i ≤ m ∧ CovBy m j := by
  classical
  let S : Finset P := Finset.univ.filter (fun z => i ≤ z ∧ z < j)
  have hne : S.Nonempty := ⟨i, Finset.mem_filter.mpr ⟨Finset.mem_univ i, le_rfl, hij⟩⟩
  rcases S.exists_maximal hne with ⟨m, hmS, hmax⟩
  rcases (Finset.mem_filter.mp hmS).2 with ⟨him, hmj⟩
  refine ⟨m, him, hmj, fun c hmc hcj => ?_⟩
  have hcS : c ∈ S := Finset.mem_filter.mpr ⟨Finset.mem_univ c, le_trans him (le_of_lt hmc), hcj⟩
  exact not_lt_of_ge (hmax hcS (le_of_lt hmc)) hmc

noncomputable def intervalFinset [Fintype P] (i j : P) : Finset P :=
  letI := Classical.decRel (· ≤ · : P → P → Prop)
  Finset.univ.filter (fun z => i ≤ z ∧ z ≤ j)

theorem bc_at_fixed_summit [Fintype P] (T : RefinementTower P U) {t : P}
    (hbasis : ∀ u v : P, CovBy u v → v < t → T.BC t v u) :
    ∀ (n : ℕ) (i j : P), (intervalFinset i j).card ≤ n → i ≤ j → j < t → T.BC t j i := by
  classical
  intro n
  induction n with
  | zero =>
    intro i j hcard hij _
    exfalso
    have hpos : 0 < (intervalFinset i j).card :=
      Finset.card_pos.mpr ⟨i, by simp [intervalFinset, hij]⟩
    omega
  | succ n ih =>
    intro i j hcard hij hjt
    rcases eq_or_lt_of_le hij with rfl | hlt
    · exact T.bc_refl t i
    · rcases exists_covBy_between hlt with ⟨m, him, hcov⟩
      have hmj : m < j := hcov.lt
      have hsub : intervalFinset i m ⊂ intervalFinset i j := by
        rw [Finset.ssubset_iff_subset_ne]
        refine ⟨?_, ?_⟩
        · intro z hz
          simp only [intervalFinset, Finset.mem_filter, Finset.mem_univ, true_and] at hz ⊢
          exact ⟨hz.1, le_trans hz.2 (le_of_lt hmj)⟩
        · intro heq
          have hj_in : j ∈ intervalFinset i m := by rw [heq]; simp [intervalFinset, hij]
          simp only [intervalFinset, Finset.mem_filter, Finset.mem_univ, true_and] at hj_in
          exact not_lt_of_ge hj_in.2 hmj
      have hcard_lt := Finset.card_lt_card hsub
      exact T.bc_vertical_paste him (le_of_lt hmj) (le_of_lt hjt) (hbasis m j hcov hjt)
        (ih i m (by omega) him (lt_trans hmj hjt))

/-- **Cofinal-Summit Saturation Basis Theorem:**
Global Beck–Chevalley saturation across all strict triples `i < j < k` holds iff it holds on the
cofinal-summit basis `{(t, v, u) | u ⋖ v < t ∧ IsMax t}`. -/
theorem cofinal_summit_saturation_basis [Fintype P] (T : RefinementTower P U) :
    (∀ i j k : P, i < j → j < k → T.BC k j i) ↔
      (∀ u v t : P, CovBy u v → v < t → IsMax t → T.BC t v u) := by
  constructor
  · intro hall u v t hcov hvt _; exact hall u v t hcov.lt hvt
  · intro hbasis i j k hij hjk
    rcases exists_maximal_ge k with ⟨t, hkt, htmax⟩
    have hbc_t := T.bc_at_fixed_summit (fun u v hcov hvt => hbasis u v t hcov hvt htmax)
      (intervalFinset i j).card i j le_rfl (le_of_lt hij) (lt_of_lt_of_le hjk hkt)
    exact T.bc_mono_summit (le_of_lt hij) (le_of_lt hjk) hkt hbc_t

theorem fin_covBy_iff {n : ℕ} {u v : Fin (n + 1)} : CovBy u v ↔ v.1 = u.1 + 1 := by
  constructor
  · intro hcov
    have hlt : u.1 < v.1 := hcov.lt
    by_contra hne
    have hgt : u.1 + 1 < v.1 := by omega
    exact hcov.2 (show u < ⟨u.1 + 1, by omega⟩ from Nat.lt_succ_self _)
      (show (⟨u.1 + 1, by omega⟩ : Fin (n + 1)) < v from hgt)
  · intro hval
    refine ⟨show u.1 < v.1 by omega, fun c huc hcv => ?_⟩
    have h1 : u.1 < c.1 := huc
    have h2 : c.1 < v.1 := hcv
    omega

theorem fin_isMax_iff {n : ℕ} {t : Fin (n + 1)} : IsMax t ↔ t = Fin.last n := by
  constructor
  · intro hmax
    exact le_antisymm (Fin.le_last t) (hmax (Fin.le_last t))
  · rintro rfl z _; exact Fin.le_last z

/-- **Terminal-Spine Collapse on Chains `Fin (n + 1)`:**
All `C(n+1, 3)` strict triples reduce to the `n - 1` adjacent terminal-spine cells `BC(n, p + 1, p)`. -/
theorem terminal_spine_iff {n : ℕ} (T : RefinementTower (Fin (n + 1)) U) :
    (∀ i j k : Fin (n + 1), i < j → j < k → T.BC k j i) ↔
      (∀ p : Fin (n - 1),
        T.BC (Fin.last n) ⟨p.1 + 1, by omega⟩ ⟨p.1, by omega⟩) := by
  rw [T.cofinal_summit_saturation_basis]
  constructor
  · intro hbasis p
    exact hbasis ⟨p.1, by omega⟩ ⟨p.1 + 1, by omega⟩ (Fin.last n)
      (fin_covBy_iff.mpr rfl) (show p.1 + 1 < n by omega) (fin_isMax_iff.mpr rfl)
  · intro hspine u v t hcov hvt hmax
    have ht : t = Fin.last n := fin_isMax_iff.mp hmax
    subst ht
    have hv : v.1 = u.1 + 1 := fin_covBy_iff.mp hcov
    have hvn : v.1 < n := hvt
    have h := hspine ⟨u.1, by omega⟩
    have hu_eq : (⟨u.1, by omega⟩ : Fin (n + 1)) = u := Fin.ext rfl
    have hv_eq : (⟨u.1 + 1, by omega⟩ : Fin (n + 1)) = v := Fin.ext hv.symm
    rw [hu_eq, hv_eq] at h
    exact h

end RefinementTower

end RefinementTowers

/-! ### 4.2 Dynamical Refinement Tower, Moore Stabilization & Anti-Vacuity Witness -/

section DynamicalRefinementTower

universe uD uS

structure OutcomeDoctrine where
  Color : Type uD
  Generator : Color → Type uD
  LiveTag : {c : Color} → Generator c → Type uD
  target : {c : Color} → (a : Generator c) → LiveTag a → Color
  LiveLabel : {c : Color} → (a : Generator c) → LiveTag a → Type uD
  NonliveTag : {c : Color} → Generator c → Type uD
  NonlivePayload : {c : Color} → (a : Generator c) → NonliveTag a → Type uD
  hasExclusion : {c : Color} → Generator c → Bool

inductive Outcome (D : OutcomeDoctrine.{uD}) (X : D.Color → Type uS)
    {c : D.Color} (a : D.Generator c) : Type (max uD uS) where
  | live (tag : D.LiveTag a) (label : D.LiveLabel a tag) (next : X (D.target a tag))
  | nonlive (tag : D.NonliveTag a) (payload : D.NonlivePayload a tag)
  | excluded (witness : D.hasExclusion a = true)

inductive OutcomeRel {D : OutcomeDoctrine.{uD}} {X Y : D.Color → Type uS}
    {c : D.Color} {a : D.Generator c} (R : (d : D.Color) → X d → Y d → Prop) :
    Outcome D X a → Outcome D Y a → Prop where
  | live (tag : D.LiveTag a) (label : D.LiveLabel a tag)
      {x : X (D.target a tag)} {y : Y (D.target a tag)} (related : R _ x y) :
      OutcomeRel R (.live tag label x) (.live tag label y)
  | nonlive (tag : D.NonliveTag a) (payload : D.NonlivePayload a tag) :
      OutcomeRel R (.nonlive tag payload) (.nonlive tag payload)
  | excluded (left right : D.hasExclusion a = true) :
      OutcomeRel R (.excluded left) (.excluded right)

theorem OutcomeRel.mono {D : OutcomeDoctrine.{uD}} {X Y : D.Color → Type uS}
    {c : D.Color} {a : D.Generator c} {R S : (d : D.Color) → X d → Y d → Prop}
    (h : ∀ d x y, R d x y → S d x y) {u : Outcome D X a} {v : Outcome D Y a} :
    OutcomeRel R u v → OutcomeRel S u v
  | .live tag label related => .live tag label (h _ _ _ related)
  | .nonlive tag payload => .nonlive tag payload
  | .excluded left right => .excluded left right

structure GeneratorRoster (D : OutcomeDoctrine.{uD}) where
  Admitted : {c : D.Color} → D.Generator c → Prop

structure ObservationDoctrine (D : OutcomeDoctrine.{uD}) where
  Name : D.Color → Type uD
  Value : {c : D.Color} → Name c → Type uD

structure DeterministicSystem (D : OutcomeDoctrine.{uD}) (G : GeneratorRoster D)
    (O : ObservationDoctrine D) where
  State : D.Color → Type uS
  observe : {c : D.Color} → (i : O.Name c) → State c → O.Value i
  evaluate : {c : D.Color} → (a : {a : D.Generator c // G.Admitted a}) →
    State c → Outcome D State a.1

section SystemEquivalences

variable {D : OutcomeDoctrine.{uD}} {G : GeneratorRoster D} {O : ObservationDoctrine D}

def PresentEquivalent (X : DeterministicSystem D G O) (c : D.Color) (x y : X.State c) : Prop :=
  ∀ i : O.Name c, X.observe i x = X.observe i y

def FutureStep (X : DeterministicSystem D G O)
    (R : (c : D.Color) → X.State c → X.State c → Prop)
    (c : D.Color) (x y : X.State c) : Prop :=
  PresentEquivalent X c x y ∧
    ∀ a : {a : D.Generator c // G.Admitted a}, OutcomeRel R (X.evaluate a x) (X.evaluate a y)

def DepthRelation (X : DeterministicSystem D G O) :
    ℕ → (c : D.Color) → X.State c → X.State c → Prop
  | 0 => PresentEquivalent X
  | n + 1 => FutureStep X (DepthRelation X n)

def FutureEquivalent (X : DeterministicSystem D G O) (c : D.Color) (x y : X.State c) : Prop :=
  ∀ n, DepthRelation X n c x y

theorem depthRelation_refl (X : DeterministicSystem D G O) (n : ℕ) (c : D.Color) (x : X.State c) :
    DepthRelation X n c x x := by
  induction n generalizing c x with
  | zero => intro _; rfl
  | succ n ih =>
    refine ⟨fun _ => rfl, fun a => ?_⟩
    cases X.evaluate a x with
    | live tag label next => exact .live tag label (ih _ next)
    | nonlive tag payload => exact .nonlive tag payload
    | excluded w => exact .excluded w w

theorem OutcomeRel.symm {D : OutcomeDoctrine.{uD}} {X : D.Color → Type uS}
    {c : D.Color} {a : D.Generator c} {R : (d : D.Color) → X d → X d → Prop}
    (hsym : ∀ d x y, R d x y → R d y x) {u v : Outcome D X a} :
    OutcomeRel R u v → OutcomeRel R v u
  | .live tag label rel => .live tag label (hsym _ _ _ rel)
  | .nonlive tag payload => .nonlive tag payload
  | .excluded l r => .excluded r l

theorem OutcomeRel.trans {D : OutcomeDoctrine.{uD}} {X : D.Color → Type uS}
    {c : D.Color} {a : D.Generator c} {R : (d : D.Color) → X d → X d → Prop}
    (htr : ∀ d x y z, R d x y → R d y z → R d x z) {u v w : Outcome D X a}
    (h1 : OutcomeRel R u v) (h2 : OutcomeRel R v w) : OutcomeRel R u w := by
  cases h1 with
  | live tag label r1 =>
    cases h2 with
    | live _ _ r2 => exact .live tag label (htr _ _ _ _ r1 r2)
  | nonlive tag payload =>
    cases h2 with
    | nonlive _ _ => exact .nonlive tag payload
  | excluded l _ =>
    cases h2 with
    | excluded _ r => exact .excluded l r

theorem depthRelation_symm (X : DeterministicSystem D G O) (n : ℕ)
    {c : D.Color} {x y : X.State c} (h : DepthRelation X n c x y) :
    DepthRelation X n c y x := by
  induction n generalizing c x y with
  | zero => intro i; exact (h i).symm
  | succ n ih => exact ⟨fun i => (h.1 i).symm, fun a => OutcomeRel.symm (R := DepthRelation X n) (fun _ _ _ h' => ih h') (h.2 a)⟩

theorem depthRelation_trans (X : DeterministicSystem D G O) (n : ℕ)
    {c : D.Color} {x y z : X.State c}
    (hxy : DepthRelation X n c x y) (hyz : DepthRelation X n c y z) :
    DepthRelation X n c x z := by
  induction n generalizing c x y z with
  | zero => intro i; exact (hxy i).trans (hyz i)
  | succ n ih =>
    exact ⟨fun i => (hxy.1 i).trans (hyz.1 i),
      fun a => OutcomeRel.trans (R := DepthRelation X n) (fun _ _ _ _ h1 h2 => ih h1 h2) (hxy.2 a) (hyz.2 a)⟩

theorem depthRelation_succ_implies (X : DeterministicSystem D G O) (n : ℕ)
    {c : D.Color} {x y : X.State c} (h : DepthRelation X (n + 1) c x y) :
    DepthRelation X n c x y := by
  induction n generalizing c x y with
  | zero => exact h.1
  | succ n ih => exact ⟨h.1, fun a => OutcomeRel.mono (R := DepthRelation X (n + 1)) (S := DepthRelation X n) (fun _ _ _ h' => ih h') (h.2 a)⟩

theorem depthRelation_le_of_le (X : DeterministicSystem D G O) {m n : ℕ} (hmn : m ≤ n)
    {c : D.Color} {x y : X.State c} (h : DepthRelation X n c x y) :
    DepthRelation X m c x y := by
  obtain ⟨d, rfl⟩ := Nat.exists_eq_add_of_le hmn
  clear hmn
  induction d with
  | zero => simpa using h
  | succ d ih => exact ih (depthRelation_succ_implies X (m + d) h)

theorem depthRelation_stabilizes_of_step (X : DeterministicSystem D G O) (n : ℕ)
    (hstep : ∀ c (x y : X.State c), DepthRelation X n c x y → DepthRelation X (n + 1) c x y) :
    ∀ m, n ≤ m → ∀ c (x y : X.State c), DepthRelation X m c x y ↔ DepthRelation X n c x y := by
  intro m hnm
  obtain ⟨d, rfl⟩ := Nat.exists_eq_add_of_le hnm
  clear hnm
  induction d with
  | zero => intro c x y; simp
  | succ d ih =>
    intro c x y
    refine ⟨fun h => depthRelation_le_of_le X (Nat.le_add_right n (d + 1)) h, fun hn => ?_⟩
    have hstep_n := hstep c x y hn
    exact ⟨hstep_n.1, fun a => OutcomeRel.mono (fun d' u v huv => (ih d' u v).mpr huv) (hstep_n.2 a)⟩

theorem futureEquivalent_iff_depthRelation_of_step (X : DeterministicSystem D G O) (n : ℕ)
    (hstep : ∀ c (x y : X.State c), DepthRelation X n c x y → DepthRelation X (n + 1) c x y)
    (c : D.Color) (x y : X.State c) :
    FutureEquivalent X c x y ↔ DepthRelation X n c x y := by
  constructor
  · intro hfe; exact hfe n
  · intro hn m
    by_cases hnm : n ≤ m
    · exact (depthRelation_stabilizes_of_step X n hstep m hnm c x y).mpr hn
    · exact depthRelation_le_of_le X (Nat.le_of_lt (Nat.lt_of_not_ge hnm)) hn

/-- Combined depth-`n` equivalence relation on the total color-indexed state carrier. -/
def TotalDepthRel (X : DeterministicSystem D G O) (n : ℕ)
    (p q : Σ c : D.Color, X.State c) : Prop :=
  ∃ h : p.1 = q.1, DepthRelation X n q.1 (h ▸ p.2) q.2

theorem totalDepthRel_mk_iff (X : DeterministicSystem D G O) (n : ℕ)
    (c : D.Color) (x y : X.State c) :
    TotalDepthRel X n ⟨c, x⟩ ⟨c, y⟩ ↔ DepthRelation X n c x y :=
  ⟨fun ⟨h, hr⟩ => by simpa using hr, fun hr => ⟨rfl, hr⟩⟩

theorem totalDepthRel_equivalence (X : DeterministicSystem D G O) (n : ℕ) :
    Equivalence (TotalDepthRel X n) where
  refl p := ⟨rfl, depthRelation_refl X n p.1 p.2⟩
  symm := by
    rintro ⟨c₁, x₁⟩ ⟨c₂, x₂⟩ ⟨h, hr⟩
    cases h
    exact ⟨rfl, depthRelation_symm X n hr⟩
  trans := by
    rintro ⟨c₁, x₁⟩ ⟨c₂, x₂⟩ ⟨c₃, x₃⟩ ⟨h12, hr12⟩ ⟨h23, hr23⟩
    cases h12; cases h23
    exact ⟨rfl, depthRelation_trans X n hr12 hr23⟩

open scoped Classical in
noncomputable def numClasses {α : Type*} [Fintype α] (R : α → α → Prop) : ℕ :=
  (Finset.univ.image (fun x => Finset.univ.filter (fun y => R x y))).card

private theorem numClasses_le_card {α : Type*} [Fintype α] (R : α → α → Prop) :
    numClasses R ≤ Fintype.card α := by
  classical
  unfold numClasses
  exact le_trans Finset.card_image_le (by simp)

private theorem one_le_numClasses {α : Type*} [Fintype α] (R : α → α → Prop) (x : α) :
    1 ≤ numClasses R := by
  classical
  exact Finset.card_pos.mpr ⟨_, Finset.mem_image_of_mem _ (Finset.mem_univ x)⟩

private theorem numClasses_lt_of_strict_refinement {α : Type*} [Fintype α]
    {R S : α → α → Prop} (hR : Equivalence R) (hS : Equivalence S)
    (hle : ∀ u v, S u v → R u v) {x y : α} (hRxy : R x y) (hSxy : ¬ S x y) :
    numClasses R < numClasses S := by
  classical
  let eqC : (α → α → Prop) → α → Finset α := fun T u => Finset.univ.filter (fun v => T u v)
  let eqCs : (α → α → Prop) → Finset (Finset α) := fun T => Finset.univ.image (eqC T)
  let coarsen : Finset α → Finset α := fun C => Finset.univ.filter (fun z => ∃ w ∈ C, R w z)
  have hcoarsen : ∀ u : α, coarsen (eqC S u) = eqC R u := by
    intro u; ext z
    simp only [coarsen, eqC, Finset.mem_filter, Finset.mem_univ, true_and]
    exact ⟨fun ⟨w, huw, hwz⟩ => hR.trans (hle u w huw) hwz, fun huz => ⟨u, hS.refl u, huz⟩⟩
  have hne_xy : eqC S x ≠ eqC S y := by
    intro heq
    have hy : y ∈ eqC S y := Finset.mem_filter.mpr ⟨Finset.mem_univ _, hS.refl y⟩
    rw [← heq] at hy
    exact hSxy (Finset.mem_filter.mp hy).2
  have himg : ((eqCs S).erase (eqC S y)).image coarsen = eqCs R := by
    ext C
    simp only [Finset.mem_image, eqCs, Finset.mem_erase, Finset.mem_univ, true_and]
    constructor
    · rintro ⟨D, ⟨_, ⟨u, rfl⟩⟩, rfl⟩; exact ⟨u, (hcoarsen u).symm⟩
    · rintro ⟨u, rfl⟩
      by_cases hu : eqC S u = eqC S y
      · refine ⟨eqC S x, ⟨hne_xy, ⟨x, rfl⟩⟩, ?_⟩
        have huy : S u y := by
          have hy : y ∈ eqC S y := Finset.mem_filter.mpr ⟨Finset.mem_univ _, hS.refl y⟩
          rw [← hu] at hy; exact (Finset.mem_filter.mp hy).2
        rw [hcoarsen x]
        ext z; simp only [eqC, Finset.mem_filter, Finset.mem_univ, true_and]
        exact ⟨fun hxz => hR.trans (hle u y huy) (hR.trans (hR.symm hRxy) hxz),
          fun huz => hR.trans hRxy (hR.trans (hR.symm (hle u y huy)) huz)⟩
      · exact ⟨eqC S u, ⟨hu, ⟨u, rfl⟩⟩, hcoarsen u⟩
  have hmem_y : eqC S y ∈ eqCs S := Finset.mem_image_of_mem _ (Finset.mem_univ y)
  exact Nat.lt_of_le_of_lt (by rw [show numClasses R = (eqCs R).card from rfl, ← himg]; exact Finset.card_image_le)
    (Finset.card_erase_lt_of_mem hmem_y)

/-- **Finite-Carrier Moore Upper Bound (`N - 1`):**
Complete future equivalence coincides with `DepthRelation X (N - 1)`. -/
theorem finite_carrier_moore_bound
    (X : DeterministicSystem D G O) [Fintype (Σ c : D.Color, X.State c)]
    (c : D.Color) (x y : X.State c) :
    FutureEquivalent X c x y ↔
      DepthRelation X (Fintype.card (Σ c : D.Color, X.State c) - 1) c x y := by
  let N := Fintype.card (Σ c : D.Color, X.State c)
  have hstep : ∀ d (u v : X.State d),
      DepthRelation X (N - 1) d u v → DepthRelation X (N - 1 + 1) d u v := by
    by_contra hnot
    have hge : ∀ j ≤ N - 1 + 1, numClasses (TotalDepthRel X 0) + j ≤ numClasses (TotalDepthRel X j) := by
      intro j
      induction j with
      | zero => intro _; simp
      | succ j ih =>
        intro hj
        have hjn : j ≤ N - 1 := Nat.le_of_succ_le_succ hj
        have hih := ih (Nat.le_succ_of_le hjn)
        have hex : ∃ (d : D.Color) (u v : X.State d),
            DepthRelation X j d u v ∧ ¬ DepthRelation X (j + 1) d u v := by
          by_contra hall; push Not at hall
          apply hnot; intro d u v hN
          exact (depthRelation_stabilizes_of_step X j hall (N - 1 + 1)
            (Nat.le_succ_of_le hjn) d u v).mpr (depthRelation_le_of_le X hjn hN)
        rcases hex with ⟨d, u, v, hDj, hNot⟩
        have hlt := numClasses_lt_of_strict_refinement
          (totalDepthRel_equivalence X j) (totalDepthRel_equivalence X (j + 1))
          (fun p q ⟨he, hr⟩ => ⟨he, depthRelation_succ_implies X j hr⟩)
          ((totalDepthRel_mk_iff X j d u v).mpr hDj)
          (fun h => hNot ((totalDepthRel_mk_iff X (j + 1) d u v).mp h))
        omega
    have h1 := hge (N - 1 + 1) le_rfl
    have h2 : numClasses (TotalDepthRel X (N - 1 + 1)) ≤ N := numClasses_le_card _
    have h3 : 1 ≤ numClasses (TotalDepthRel X 0) := one_le_numClasses _ ⟨c, x⟩
    omega
  exact futureEquivalent_iff_depthRelation_of_step X (N - 1) hstep c x y

/-- One admitted live transition step on the total color-indexed state carrier. -/
def OneStep (X : DeterministicSystem D G O)
    (p q : Σ c : D.Color, X.State c) : Prop :=
  ∃ (a : { a : D.Generator p.1 // G.Admitted a }) (t : D.LiveTag a.1) (l : D.LiveLabel a.1 t)
    (y : X.State (D.target a.1 t)),
    X.evaluate a p.2 = Outcome.live t l y ∧ q = ⟨D.target a.1 t, y⟩

/-- States reachable from seed set `S₀` in at most `k` admitted live steps. -/
def ReachableInAtMost (X : DeterministicSystem D G O)
    (S₀ : Set (Σ c : D.Color, X.State c)) : ℕ → Set (Σ c : D.Color, X.State c)
  | 0 => S₀
  | k + 1 =>
    ReachableInAtMost X S₀ k ∪
      { q | ∃ p ∈ ReachableInAtMost X S₀ k, OneStep X p q }

theorem reachableInAtMost_mono (X : DeterministicSystem D G O)
    (S₀ : Set (Σ c : D.Color, X.State c)) {m n : ℕ} (hmn : m ≤ n) :
    ReachableInAtMost X S₀ m ⊆ ReachableInAtMost X S₀ n := by
  obtain ⟨d, rfl⟩ := Nat.exists_eq_add_of_le hmn
  clear hmn
  induction d with
  | zero => exact Set.Subset.rfl
  | succ d ih => exact Set.Subset.trans ih Set.subset_union_left

/-- Dynamical `RefinementTower` for any deterministic system and initial seed set `S₀`. -/
def dynamicalRefinementTower (X : DeterministicSystem D G O)
    (S₀ : Set (Σ c : D.Color, X.State c)) (H : ℕ) :
    RefinementTower (Fin (H + 1)) (Σ c : D.Color, X.State c) where
  R k := ReachableInAtMost X S₀ k.1
  monoR := fun hpq => reachableInAtMost_mono X S₀ hpq
  E k := TotalDepthRel X k.1
  equivE k := totalDepthRel_equivalence X k.1
  traceFactor := by
    intro p q hpq x y _ _ ⟨hcolor, hrel⟩
    exact ⟨hcolor, depthRelation_le_of_le X hpq hrel⟩

def TotalFutureEquiv (X : DeterministicSystem D G O)
    (p q : Σ c : D.Color, X.State c) : Prop :=
  ∃ h : p.1 = q.1, FutureEquivalent X q.1 (h ▸ p.2) q.2

/-- **Moore-Horizon Summit Identity:** At `H = N - 1`, the summit equivalence of
`dynamicalRefinementTower` coincides with complete `TotalFutureEquiv X`. -/
theorem dynamicalTower_moore_summit_iff
    (X : DeterministicSystem D G O) [Fintype (Σ c : D.Color, X.State c)]
    (S₀ : Set (Σ c : D.Color, X.State c)) (p q : Σ c : D.Color, X.State c) :
    (dynamicalRefinementTower X S₀ (Fintype.card (Σ c : D.Color, X.State c) - 1)).E
        (Fin.last (Fintype.card (Σ c : D.Color, X.State c) - 1)) p q ↔
      TotalFutureEquiv X p q := by
  change TotalDepthRel X (Fintype.card (Σ c : D.Color, X.State c) - 1) p q ↔ TotalFutureEquiv X p q
  constructor
  · rintro ⟨hcolor, hrel⟩; exact ⟨hcolor, (finite_carrier_moore_bound X q.1 (hcolor ▸ p.2) q.2).mpr hrel⟩
  · rintro ⟨hcolor, hfe⟩; exact ⟨hcolor, (finite_carrier_moore_bound X q.1 (hcolor ▸ p.2) q.2).mp hfe⟩

/-- **Moore-Bounded Terminal-Spine Collapse:**
All `C(N, 3)` strict horizon triples satisfy Beck–Chevalley saturation iff the `N - 2` adjacent
terminal-spine cells hold against complete `TotalFutureEquiv X`. -/
theorem dynamicalTower_moore_terminal_spine
    (X : DeterministicSystem D G O) [Fintype (Σ c : D.Color, X.State c)]
    (S₀ : Set (Σ c : D.Color, X.State c)) :
    let H := Fintype.card (Σ c : D.Color, X.State c) - 1
    let T := dynamicalRefinementTower X S₀ H
    (∀ i j k : Fin (H + 1), i < j → j < k → T.BC k j i) ↔
      (∀ p : Fin (H - 1),
        ∀ y ∈ ReachableInAtMost X S₀ (p.1 + 1),
        ∀ a ∈ ReachableInAtMost X S₀ p.1,
          TotalDepthRel X (p.1 + 1) y a →
            ∃ a' ∈ ReachableInAtMost X S₀ p.1, TotalFutureEquiv X y a') := by
  intro H T
  rw [T.terminal_spine_iff]
  constructor
  · intro hspine p y hy a ha hrel
    rcases hspine p y hy a ha hrel with ⟨a', ha', htop⟩
    exact ⟨a', ha', (dynamicalTower_moore_summit_iff X S₀ y a').mp htop⟩
  · intro hfut p y hy a ha hrel
    rcases hfut p y hy a ha hrel with ⟨a', ha', hfe⟩
    exact ⟨a', ha', (dynamicalTower_moore_summit_iff X S₀ y a').mpr hfe⟩

/-- Explicit countdown delay system witnessing non-vacuous failure of Beck–Chevalley saturation. -/
def delayDoctrine : OutcomeDoctrine.{0} where
  Color := Unit
  Generator := fun _ => Unit
  LiveTag := fun _ => Unit
  target := fun _ _ => ()
  LiveLabel := fun _ _ => Unit
  NonliveTag := fun _ => PEmpty
  NonlivePayload := fun _ t => PEmpty.elim t
  hasExclusion := fun _ => false

def delayRoster : GeneratorRoster delayDoctrine where Admitted := fun _ => True
def delayObservation : ObservationDoctrine.{0} delayDoctrine where
  Name := fun _ => Unit; Value := fun _ => Bool

def countdownStep {m : ℕ} (s : Fin m) : Fin m :=
  ⟨s.val - 1, Nat.lt_of_le_of_lt (Nat.sub_le _ _) s.isLt⟩

def delaySystem (k : ℕ) :
    DeterministicSystem.{0, 0} delayDoctrine delayRoster delayObservation where
  State := fun _ => Fin (k + 3)
  observe := fun _ s => decide (s.val = 0)
  evaluate := fun _ s => Outcome.live () () (countdownStep s)

theorem delaySystem_depthRelation_iff (k n : ℕ) (x y : Fin (k + 3)) :
    DepthRelation (delaySystem k) n () x y ↔
      ∀ m ≤ n, decide (x.val ≤ m) = decide (y.val ≤ m) := by
  induction n generalizing x y with
  | zero =>
      constructor
      · intro h m hm
        have hm0 : m = 0 := Nat.eq_zero_of_le_zero hm; subst hm0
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
            cases h.2 ⟨(), trivial⟩ with
            | live _ _ hrel =>
                have hsub := (ih (countdownStep x) (countdownStep y)).mp hrel m
                  (Nat.le_of_succ_le_succ hm)
                simpa [countdownStep, Nat.sub_le_iff_le_add] using hsub
      · intro h
        refine ⟨fun _ => by
          have h0 : decide (x.val ≤ 0) = decide (y.val ≤ 0) := h 0 (Nat.zero_le _)
          change decide (x.val = 0) = decide (y.val = 0)
          simpa [Nat.le_zero] using h0, fun ⟨u, _⟩ => ?_⟩
        cases u
        exact OutcomeRel.live (D := delayDoctrine) (a := ()) () ()
          ((ih (countdownStep x) (countdownStep y)).mpr fun m hm => by
            simpa [countdownStep, Nat.sub_le_iff_le_add] using h (m + 1) (Nat.succ_le_succ hm))

/-- **Anti-Vacuity Witness:** On `delaySystem 1`, saturation cell `BC 2 1 0` strictly fails. -/
theorem dynamicalTower_bc_nontrivial :
    let X := delaySystem 1
    let s3 : Σ c : delayDoctrine.Color, X.State c := ⟨(), ⟨3, by omega⟩⟩
    let T := dynamicalRefinementTower X {s3} 2
    ¬ T.BC (Fin.last 2) ⟨1, by omega⟩ ⟨0, by omega⟩ := by
  intro X s3 T hbc
  let s2 : Σ c : delayDoctrine.Color, X.State c := ⟨(), ⟨2, by omega⟩⟩
  have hs3_mem : s3 ∈ T.R ⟨0, by omega⟩ := Set.mem_singleton s3
  have hstep : OneStep X s3 s2 := ⟨⟨(), trivial⟩, (), (), ⟨2, by omega⟩, rfl, rfl⟩
  have hs2_mem : s2 ∈ T.R ⟨1, by omega⟩ := Or.inr ⟨s3, hs3_mem, hstep⟩
  have hE1 : T.E ⟨1, by omega⟩ s2 s3 := (totalDepthRel_mk_iff X 1 () _ _).mpr <| by
    rw [delaySystem_depthRelation_iff]
    intro m hm
    have h1 : ¬ (2 ≤ m) := by omega
    have h2 : ¬ (3 ≤ m) := by omega
    simp [h1, h2]
  rcases hbc s2 hs2_mem s3 hs3_mem hE1 with ⟨a', ha', hE2⟩
  have ha'_eq : a' = s3 := Set.mem_singleton_iff.mp ha'
  subst ha'_eq
  have hrel2 : DepthRelation X 2 () ⟨2, by omega⟩ ⟨3, by omega⟩ :=
    (totalDepthRel_mk_iff X 2 () _ _).mp hE2
  rw [delaySystem_depthRelation_iff] at hrel2
  have hbad := hrel2 2 le_rfl
  simp at hbad

end SystemEquivalences

end DynamicalRefinementTower

/-! ### 4.3 Sharp `L∞` Worst-Overlap Impossibility Floor & Simple-Cycle Attainment -/

section LInfObstruction

variable {V E : Type*}

/-- Triangle inequality along any oriented walk: `|walkSum η γ| ≤ |γ| · M`. -/
theorem abs_walkSum_le_length_mul_bound (η : E → ℝ) (γ : List (E × Bool)) (M : ℝ)
    (hM : ∀ s ∈ γ, |η s.1| ≤ M) :
    |walkSum η γ| ≤ (γ.length : ℝ) * M := by
  induction γ with
  | nil => simp [walkSum]
  | cons s ws ih =>
    have hs : |stepEval η s| ≤ M := by
      have h1 := hM s List.mem_cons_self
      cases hb : s.2 <;> simp [stepEval, hb, h1]
    have hws := ih (fun t ht => hM t (List.mem_cons_of_mem s ht))
    have htri := abs_add_le (stepEval η s) (walkSum η ws)
    simp only [walkSum, List.length_cons, Nat.cast_add, Nat.cast_one]
    linarith

theorem abs_walkSum_lt_length_mul_bound (η : E → ℝ) (γ : List (E × Bool))
    (hne : γ ≠ []) (M : ℝ) (hM : ∀ s ∈ γ, |η s.1| < M) :
    |walkSum η γ| < (γ.length : ℝ) * M := by
  cases γ with
  | nil => exact absurd rfl hne
  | cons s ws =>
    have hs : |stepEval η s| < M := by
      have h1 := hM s List.mem_cons_self
      cases hb : s.2 <;> simp [stepEval, hb, h1]
    have hws := abs_walkSum_le_length_mul_bound η ws M
      (fun t ht => (hM t (List.mem_cons_of_mem s ht)).le)
    have htri := abs_add_le (stepEval η s) (walkSum η ws)
    simp only [walkSum, List.length_cons, Nat.cast_add, Nat.cast_one]
    linarith

/-- **Sharp `L∞` Worst-Overlap Impossibility Bound:**
For any nonempty closed oriented walk `γ` and any global potential `φ`, some edge in `γ`
suffers pointwise mismatch at least `|∮_γ ω| / |γ|`. -/
theorem cycle_residue_linf_lower (G : DirGraph V E) (ω : E → ℝ) (φ : V → ℝ)
    {u : V} {γ : List (E × Bool)} (hγ : IsWalk G u u γ) (hne : γ ≠ []) :
    ∃ s ∈ γ, |walkSum ω γ| / (γ.length : ℝ) ≤ |ω s.1 - d0 G φ s.1| := by
  by_contra hnone
  push Not at hnone
  have hlen_pos : (0 : ℝ) < (γ.length : ℝ) := Nat.cast_pos.mpr (List.length_pos_of_ne_nil hne)
  have hlt := abs_walkSum_lt_length_mul_bound (ω - d0 G φ) γ hne
    (|walkSum ω γ| / (γ.length : ℝ)) (fun s hs => hnone s hs)
  have hres : walkSum (ω - d0 G φ) γ = walkSum ω γ := by
    rw [walkSum_sub, d0_cycleSum_zero G φ hγ, sub_zero]
  rw [hres, mul_div_cancel₀ _ (ne_of_gt hlen_pos)] at hlt
  exact lt_irrefl _ hlt

/-- The canonical directed `n`-cycle graph on `Fin n` (`n ≥ 1`). -/
def cycleGraph (n : ℕ) (hn : 0 < n) : DirGraph (Fin n) (Fin n) where
  src i := i
  tgt i := ⟨(i.1 + 1) % n, Nat.mod_lt _ hn⟩

/-- **Exact Attainment on Any Simple `n`-Cycle:**
For every `n ≥ 1` and 1-cochain `ω` with residue `R = ∑ i, ω i`, the cumulative partial-sum
potential attains `ω i - d₀ φ i = R / n` simultaneously on all `n` edges. -/
theorem simple_cycle_linf_attainment (n : ℕ) (hn : 0 < n) (ω : Fin n → ℝ) :
    let R : ℝ := ∑ i : Fin n, ω i
    ∃ φ : Fin n → ℝ,
      (∀ i : Fin n, ω i - d0 (cycleGraph n hn) φ i = R / (n : ℝ)) ∧
      (∀ i : Fin n, |ω i - d0 (cycleGraph n hn) φ i| = |R| / (n : ℝ)) := by
  intro R
  let c : ℝ := R / (n : ℝ)
  let φ : Fin n → ℝ := fun k => ∑ j : Fin n, if j.1 < k.1 then ω j - c else 0
  have hn_pos : (0 : ℝ) < (n : ℝ) := Nat.cast_pos.mpr hn
  have hsum_zero : (∑ j : Fin n, (ω j - c)) = 0 := by
    rw [Finset.sum_sub_distrib, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
    dsimp only [c, R]; field_simp [ne_of_gt hn_pos]; ring
  have hstep : ∀ i : Fin n, ω i - d0 (cycleGraph n hn) φ i = c := by
    intro i; unfold d0 cycleGraph; dsimp only
    by_cases hlast : i.1 + 1 < n
    · have hmod : (i.1 + 1) % n = i.1 + 1 := Nat.mod_eq_of_lt hlast
      have hdiff : φ ⟨(i.1 + 1) % n, Nat.mod_lt _ hn⟩ - φ i = ω i - c := by
        dsimp only [φ]; simp only [hmod]
        rw [← Finset.sum_sub_distrib, Finset.sum_eq_single i]
        · simp [Nat.lt_succ_self i.1]
        · intro j _ hji
          have hneq : j.1 ≠ i.1 := fun h => hji (Fin.ext h)
          have hiff : j.1 < i.1 + 1 ↔ j.1 < i.1 := by omega
          by_cases hj : j.1 < i.1
          · simp [hj, hiff.mpr hj]
          · simp [hj, mt hiff.mp hj]
        · intro hi; exact absurd (Finset.mem_univ i) hi
      linarith
    · have hi_eq : i.1 + 1 = n := by omega
      have hmod : (i.1 + 1) % n = 0 := by rw [hi_eq, Nat.mod_self]
      have hphi0 : φ ⟨(i.1 + 1) % n, Nat.mod_lt _ hn⟩ = 0 := by dsimp only [φ]; simp [hmod]
      have hphi_i : φ i + (ω i - c) = ∑ j : Fin n, (ω j - c) := by
        have hsplit : (∑ j : Fin n, (ω j - c)) - φ i = ω i - c := by
          dsimp only [φ]
          rw [← Finset.sum_sub_distrib, Finset.sum_eq_single i]
          · simp
          · intro j _ hji
            have hneq : j.1 ≠ i.1 := fun h => hji (Fin.ext h)
            have hjlt : j.1 < n := j.2
            have hj_lt : j.1 < i.1 := by omega
            simp [hj_lt]
          · intro hi; exact absurd (Finset.mem_univ i) hi
        linarith
      linarith
  refine ⟨φ, hstep, fun i => ?_⟩
  rw [hstep i]; dsimp only [c]; rw [abs_div, abs_of_pos hn_pos]

end LInfObstruction

/-! ### 4.4 Hypercube 2-Face 4-Cycle Residue & Coupled `L²` + `L∞` Obstruction -/

section HypercubeTwoFaceBridge

/-- The directed 4-cycle graph on the `2 × 2` square. -/
def squareGraph : DirGraph (Fin 2 × Fin 2) (Fin 4) where
  src | ⟨0, _⟩ => (0, 0) | ⟨1, _⟩ => (0, 1) | ⟨2, _⟩ => (1, 1) | ⟨3, _⟩ => (1, 0)
  tgt | ⟨0, _⟩ => (0, 1) | ⟨1, _⟩ => (1, 1) | ⟨2, _⟩ => (1, 0) | ⟨3, _⟩ => (0, 0)

def squareCycle : List (Fin 4 × Bool) := [(0, true), (1, true), (2, true), (3, true)]

theorem squareCycle_isWalk : IsWalk squareGraph (0, 0) (0, 0) squareCycle :=
  ⟨rfl, rfl, rfl, rfl, rfl⟩

def squareCochain (h : Fin 2 → Fin 2 → ℝ) : Fin 4 → ℝ
  | ⟨0, _⟩ => h 0 0 | ⟨1, _⟩ => -h 0 1 | ⟨2, _⟩ => h 1 1 | ⟨3, _⟩ => -h 1 0

theorem squareCycle_residue_eq_four_corner (h : Fin 2 → Fin 2 → ℝ) :
    walkSum (squareCochain h) squareCycle = h 1 1 - h 0 1 - h 1 0 + h 0 0 := by
  simp only [squareCycle, walkSum, stepEval, ↓reduceIte, squareCochain]; ring

def additiveSquarePotential (l r : Fin 2 → ℝ) : Fin 2 × Fin 2 → ℝ
  | (0, 0) => 0 | (0, 1) => l 0 + r 0 | (1, 1) => r 0 - r 1 | (1, 0) => l 1 + r 0

theorem additive_squareCochain_eq_d0 (l r : Fin 2 → ℝ) :
    squareCochain (fun i j => l i + r j) = d0 squareGraph (additiveSquarePotential l r) := by
  funext e
  fin_cases e <;> simp [squareCochain, d0, squareGraph, additiveSquarePotential] <;> ring

theorem square_additive_iff_exact_iff_zero_residue (h : Fin 2 → Fin 2 → ℝ) :
    ((∃ l r : Fin 2 → ℝ, ∀ i j, h i j = l i + r j) ↔
      IsExact squareGraph (squareCochain h)) ∧
    (IsExact squareGraph (squareCochain h) ↔ h 1 1 - h 0 1 - h 1 0 + h 0 0 = 0) := by
  have h1 : (∃ l r : Fin 2 → ℝ, ∀ i j, h i j = l i + r j) → IsExact squareGraph (squareCochain h) := by
    rintro ⟨l, r, hlr⟩
    have heq : h = fun i j => l i + r j := funext fun i => funext fun j => hlr i j
    rw [heq]; exact ⟨additiveSquarePotential l r, additive_squareCochain_eq_d0 l r⟩
  have h2 : IsExact squareGraph (squareCochain h) → h 1 1 - h 0 1 - h 1 0 + h 0 0 = 0 := by
    intro hex; rw [← squareCycle_residue_eq_four_corner h]
    exact exact_cycleSum_zero squareGraph hex squareCycle_isWalk
  have h3 : h 1 1 - h 0 1 - h 1 0 + h 0 0 = 0 → ∃ l r : Fin 2 → ℝ, ∀ i j, h i j = l i + r j := by
    intro hz
    refine ⟨fun i => if i = 0 then h 0 0 else h 1 0, fun j => if j = 0 then 0 else h 0 1 - h 0 0, ?_⟩
    intro i j; fin_cases i <;> fin_cases j <;> (simp; try linarith)
  exact ⟨⟨h1, fun hex => h3 (h2 hex)⟩, ⟨h2, fun hz => h1 (h3 hz)⟩⟩

theorem squareCycle_resistance_eq_four :
    cycleResistance (fun _ : Fin 4 => (1 : ℝ)) squareCycle = 4 := by
  have hcount : ∀ e : Fin 4, walkCount squareCycle e = 1 := fun e => by
    fin_cases e <;> simp [squareCycle, walkCount]
  unfold cycleResistance
  simp only [hcount, one_pow, div_one, Finset.sum_const, Finset.card_univ, Fintype.card_fin]
  norm_num

theorem squareCochain_min_l2_lower (h : Fin 2 → Fin 2 → ℝ) (l r : Fin 2 → ℝ) :
    (h 1 1 - h 0 1 - h 1 0 + h 0 0) ^ 2 / 4 ≤
      (h 0 0 - (l 0 + r 0)) ^ 2 + (h 0 1 - (l 0 + r 1)) ^ 2 +
      (h 1 0 - (l 1 + r 0)) ^ 2 + (h 1 1 - (l 1 + r 1)) ^ 2 := by
  let ω := squareCochain h
  let φ := additiveSquarePotential l r
  let err := ω - d0 squareGraph φ
  have hdecomp : ω = d0 squareGraph φ + err := funext fun e => by simp [err]
  have hcs := cycle_residue_sq_le_resistance_mul_energy squareGraph (fun _ => 1)
    (fun _ => zero_lt_one) hdecomp squareCycle_isWalk
  rw [squareCycle_residue_eq_four_corner, squareCycle_resistance_eq_four] at hcs
  have herr_energy : energy (fun _ : Fin 4 => (1 : ℝ)) err =
      (h 0 0 - (l 0 + r 0)) ^ 2 + (h 0 1 - (l 0 + r 1)) ^ 2 +
      (h 1 0 - (l 1 + r 0)) ^ 2 + (h 1 1 - (l 1 + r 1)) ^ 2 := by
    rw [energy_eq_sum_sq, Fin.sum_univ_four]
    have hd := additive_squareCochain_eq_d0 l r
    simp only [err, ω, φ, Pi.sub_apply, ← hd, squareCochain, one_mul]; ring
  rw [herr_energy] at hcs; linarith

variable {ι V : Type*} [DecidableEq ι] [AddCommGroup V]

noncomputable def restoration (proj : V →+ ℝ) (σ₀ : ℝ) (w_clean w_cor : ι → V) (s : ι) : ℝ :=
  proj (w_clean s - w_cor s) / σ₀

noncomputable def mixedResponse (proj : V →+ ℝ) (σ₀ : ℝ) (w_live w_clean : ι → V) (s : ι) : ℝ :=
  proj (w_live s - w_clean s) / σ₀

noncomputable def content (proj : V →+ ℝ) (σ₀ : ℝ) (w_live w_cor : ι → V) (s : ι) : ℝ :=
  proj (w_live s - w_cor s) / σ₀

omit [DecidableEq ι] in
theorem content_eq_restoration_add_mixed (proj : V →+ ℝ) (σ₀ : ℝ)
    (w_clean w_cor w_live : ι → V) (s : ι) :
    content proj σ₀ w_live w_cor s =
      restoration proj σ₀ w_clean w_cor s + mixedResponse proj σ₀ w_live w_clean s := by
  unfold content restoration mixedResponse
  rw [← add_div, ← map_add]; congr 2; abel

def faceSet (S : Finset ι) (a b : ι) : Fin 2 → Fin 2 → Finset ι
  | ⟨0, _⟩, ⟨0, _⟩ => S
  | ⟨0, _⟩, ⟨1, _⟩ => insert b S
  | ⟨1, _⟩, ⟨0, _⟩ => insert a S
  | ⟨1, _⟩, ⟨1, _⟩ => insert a (insert b S)

noncomputable def faceContent (proj : V →+ ℝ) (σ₀ : ℝ)
    (w_cor : ι → V) (w_live : Fin 2 → Fin 2 → ι → V)
    (S : Finset ι) (a b : ι) (i j : Fin 2) : ℝ :=
  ∑ s ∈ faceSet S a b i j, content proj σ₀ (w_live i j) w_cor s

noncomputable def faceRestoration (proj : V →+ ℝ) (σ₀ : ℝ)
    (w_clean w_cor : ι → V) (S : Finset ι) (a b : ι) (i j : Fin 2) : ℝ :=
  ∑ s ∈ faceSet S a b i j, restoration proj σ₀ w_clean w_cor s

noncomputable def faceMixed (proj : V →+ ℝ) (σ₀ : ℝ)
    (w_clean : ι → V) (w_live : Fin 2 → Fin 2 → ι → V)
    (S : Finset ι) (a b : ι) (i j : Fin 2) : ℝ :=
  ∑ s ∈ faceSet S a b i j, mixedResponse proj σ₀ (w_live i j) w_clean s

theorem faceContent_eq_add (proj : V →+ ℝ) (σ₀ : ℝ)
    (w_clean w_cor : ι → V) (w_live : Fin 2 → Fin 2 → ι → V)
    (S : Finset ι) (a b : ι) (i j : Fin 2) :
    faceContent proj σ₀ w_cor w_live S a b i j =
      faceRestoration proj σ₀ w_clean w_cor S a b i j +
        faceMixed proj σ₀ w_clean w_live S a b i j := by
  unfold faceContent faceRestoration faceMixed
  rw [← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun s _ => content_eq_restoration_add_mixed proj σ₀ w_clean w_cor (w_live i j) s

/-- Exact additivity of `restoration` on every disjoint hypercube 2-face `(S, S∪{b}, S∪{a}, S∪{a,b})`. -/
theorem twoFace_restoration_additive (proj : V →+ ℝ) (σ₀ : ℝ)
    (w_clean w_cor : ι → V) (S : Finset ι) (a b : ι)
    (ha : a ∉ S) (hb : b ∉ S) (hab : a ≠ b) :
    ∃ l r : Fin 2 → ℝ, ∀ i j : Fin 2,
      faceRestoration proj σ₀ w_clean w_cor S a b i j = l i + r j := by
  let base := ∑ s ∈ S, restoration proj σ₀ w_clean w_cor s
  let ra := restoration proj σ₀ w_clean w_cor a
  let rb := restoration proj σ₀ w_clean w_cor b
  refine ⟨fun i => if i = 0 then base else base + ra, fun j => if j = 0 then 0 else rb, ?_⟩
  have ha_ins : a ∉ insert b S := by simp [Finset.mem_insert, hab, ha]
  intro i j; fin_cases i <;> fin_cases j
  · simp [faceRestoration, faceSet, base]
  · simp [faceRestoration, faceSet, Finset.sum_insert hb, base, rb]; ring
  · simp [faceRestoration, faceSet, Finset.sum_insert ha, base, ra]; ring
  · simp [faceRestoration, faceSet, Finset.sum_insert ha_ins, Finset.sum_insert hb, base, ra, rb]; ring

/-- On any disjoint hypercube 2-face, `mixedResponse` owns 100% of the 4-cycle residue of total `content`. -/
theorem twoFace_content_residue_eq_mixed (proj : V →+ ℝ) (σ₀ : ℝ)
    (w_clean w_cor : ι → V) (w_live : Fin 2 → Fin 2 → ι → V)
    (S : Finset ι) (a b : ι) (ha : a ∉ S) (hb : b ∉ S) (hab : a ≠ b) :
    walkSum (squareCochain (faceContent proj σ₀ w_cor w_live S a b)) squareCycle =
      walkSum (squareCochain (faceMixed proj σ₀ w_clean w_live S a b)) squareCycle := by
  rcases twoFace_restoration_additive proj σ₀ w_clean w_cor S a b ha hb hab with ⟨l, r, hlr⟩
  have hrest_zero :
      faceRestoration proj σ₀ w_clean w_cor S a b 1 1 -
        faceRestoration proj σ₀ w_clean w_cor S a b 0 1 -
        faceRestoration proj σ₀ w_clean w_cor S a b 1 0 +
        faceRestoration proj σ₀ w_clean w_cor S a b 0 0 = 0 := by
    rw [hlr 1 1, hlr 0 1, hlr 1 0, hlr 0 0]; ring
  rw [squareCycle_residue_eq_four_corner, squareCycle_residue_eq_four_corner,
    faceContent_eq_add proj σ₀ w_clean w_cor w_live S a b 1 1,
    faceContent_eq_add proj σ₀ w_clean w_cor w_live S a b 0 1,
    faceContent_eq_add proj σ₀ w_clean w_cor w_live S a b 1 0,
    faceContent_eq_add proj σ₀ w_clean w_cor w_live S a b 0 0]
  linarith

theorem twoFace_content_exact_iff_mixed_zero (proj : V →+ ℝ) (σ₀ : ℝ)
    (w_clean w_cor : ι → V) (w_live : Fin 2 → Fin 2 → ι → V)
    (S : Finset ι) (a b : ι) (ha : a ∉ S) (hb : b ∉ S) (hab : a ≠ b) :
    IsExact squareGraph (squareCochain (faceContent proj σ₀ w_cor w_live S a b)) ↔
      walkSum (squareCochain (faceMixed proj σ₀ w_clean w_live S a b)) squareCycle = 0 := by
  rw [(square_additive_iff_exact_iff_zero_residue _).2,
    ← squareCycle_residue_eq_four_corner,
    twoFace_content_residue_eq_mixed proj σ₀ w_clean w_cor w_live S a b ha hb hab]

/-- Coupled `L²` (`R² / 4`) and `L∞` (`|R| / 4`) obstruction on a hypercube 2-face. -/
theorem twoFace_l2_and_linf_obstruction (proj : V →+ ℝ) (σ₀ : ℝ)
    (w_clean w_cor : ι → V) (w_live : Fin 2 → Fin 2 → ι → V)
    (S : Finset ι) (a b : ι) (ha : a ∉ S) (hb : b ∉ S) (hab : a ≠ b)
    (l r : Fin 2 → ℝ) :
    let F := faceContent proj σ₀ w_cor w_live S a b
    let R := walkSum (squareCochain (faceMixed proj σ₀ w_clean w_live S a b)) squareCycle
    (R ^ 2 / 4 ≤
      (F 0 0 - (l 0 + r 0)) ^ 2 + (F 0 1 - (l 0 + r 1)) ^ 2 +
      (F 1 0 - (l 1 + r 0)) ^ 2 + (F 1 1 - (l 1 + r 1)) ^ 2) ∧
    (∃ i j : Fin 2, |R| / 4 ≤ |F i j - (l i + r j)|) := by
  intro F R
  have hR : R = F 1 1 - F 0 1 - F 1 0 + F 0 0 := by
    dsimp only [R, F]
    rw [← twoFace_content_residue_eq_mixed proj σ₀ w_clean w_cor w_live S a b ha hb hab,
      squareCycle_residue_eq_four_corner]
  constructor
  · rw [hR]; exact squareCochain_min_l2_lower F l r
  · have hlinf := cycle_residue_linf_lower squareGraph (squareCochain F)
      (additiveSquarePotential l r) squareCycle_isWalk (by simp [squareCycle])
    rcases hlinf with ⟨s, hs, hbound⟩
    have hlen : (squareCycle.length : ℝ) = 4 := by norm_num [squareCycle]
    have hres : walkSum (squareCochain F) squareCycle = R := by
      rw [squareCycle_residue_eq_four_corner, ← hR]
    rw [hlen, hres, ← additive_squareCochain_eq_d0 l r] at hbound
    simp only [squareCycle, List.mem_cons, List.not_mem_nil, or_false] at hs
    rcases hs with rfl | rfl | rfl | rfl
    · refine ⟨0, 0, ?_⟩; simpa [squareCochain] using hbound
    · refine ⟨0, 1, ?_⟩; simp only [squareCochain] at hbound
      have hneg : |-F 0 1 - -(l 0 + r 1)| = |F 0 1 - (l 0 + r 1)| := by
        rw [show -F 0 1 - -(l 0 + r 1) = -(F 0 1 - (l 0 + r 1)) by ring, abs_neg]
      rwa [hneg] at hbound
    · refine ⟨1, 1, ?_⟩; simpa [squareCochain] using hbound
    · refine ⟨1, 0, ?_⟩; simp only [squareCochain] at hbound
      have hneg : |-F 1 0 - -(l 1 + r 0)| = |F 1 0 - (l 1 + r 0)| := by
        rw [show -F 1 0 - -(l 1 + r 0) = -(F 1 0 - (l 1 + r 0)) by ring, abs_neg]
      rwa [hneg] at hbound

end HypercubeTwoFaceBridge

/-! ### 4.5 Finite-Cover Real Čech 1-Cocycle Gluing `iff` & Quantitative Obstruction Floors -/

section CechGluingBridge

variable {I O : Type*}

/-- Overlap graph of a cover indexed by `I` with overlap witnesses `O` and endpoints `left, right`. -/
def overlapGraph (left right : O → I) : DirGraph I O where
  src := left
  tgt := right

/-- **Finite-Cover Abelian Čech 1-Cocycle Gluing `iff`:**
A real-valued Čech 1-cochain `c : O → ℝ` on a finite cover's overlap graph glues globally
iff every closed oriented overlap cycle has zero residue iff `c` annihilates the overlap cycle space. -/
theorem cech_1cocycle_gluing_iff [DecidableEq I] [Fintype I] [Fintype O]
    (left right : O → I) (c : O → ℝ) :
    ((∃ s : I → ℝ, ∀ o : O, c o = s (right o) - s (left o)) ↔
      (∀ (i : I) (γ : List (O × Bool)),
        IsWalk (overlapGraph left right) i i γ → walkSum c γ = 0)) ∧
    ((∃ s : I → ℝ, ∀ o : O, c o = s (right o) - s (left o)) ↔
      (∀ z : O → ℝ, boundary (overlapGraph left right) z = 0 → (∑ o : O, c o * z o) = 0)) := by
  have hex_iff : (∃ s : I → ℝ, ∀ o : O, c o = s (right o) - s (left o)) ↔
      IsExact (overlapGraph left right) c :=
    ⟨fun ⟨s, hs⟩ => ⟨s, funext hs⟩, fun ⟨s, hs⟩ => ⟨s, fun o => congrFun hs o⟩⟩
  exact ⟨hex_iff.trans (exact_iff_zero_cycle_residue (overlapGraph left right) c),
    hex_iff.trans (exact_iff_cycleSpace_ortho (overlapGraph left right) c)⟩

/-- **Coupled `L²` + `L∞` Quantitative Gluing Obstruction on Finite Cover Overlaps:**
Any nonzero overlap cycle residue `R = walkSum c γ` simultaneously forces an `L²` cycle-resistance
energy floor and an `L∞` worst-overlap mismatch floor `|R| / |γ|` for every global shift `s`. -/
theorem cech_1cocycle_obstruction_bounds [DecidableEq I] [Fintype I] [DecidableEq O] [Fintype O]
    (left right : O → I) (W : O → ℝ) (hW : ∀ o, 0 < W o) (c : O → ℝ) (s : I → ℝ)
    {i : I} {γ : List (O × Bool)} (hγ : IsWalk (overlapGraph left right) i i γ) (hne : γ ≠ []) :
    (walkSum c γ) ^ 2 ≤
      cycleResistance W γ * energy W (c - d0 (overlapGraph left right) s) ∧
    (∃ e ∈ γ, |walkSum c γ| / (γ.length : ℝ) ≤ |c e.1 - (s (right e.1) - s (left e.1))|) := by
  have hdecomp : c = d0 (overlapGraph left right) s + (c - d0 (overlapGraph left right) s) :=
    funext fun _ => by simp
  exact ⟨cycle_residue_sq_le_resistance_mul_energy (overlapGraph left right) W hW hdecomp hγ,
    cycle_residue_linf_lower (overlapGraph left right) c s hγ hne⟩

end CechGluingBridge

end GluingObstructionSpine

end StandaloneProofs.SheafDescentAndTopology.FiniteCechEffectiveDescentAndGluingObstructionSpine
