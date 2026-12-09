import Mathlib

/-!
# Cyclic Carry Group Cohomology, CSP Polymorphism Barriers, Tseitin Local Blindness & `H²` Gauge Obstructions

Self-contained Lean 4 (`import Mathlib` only, `0 sorry`, standard axioms
`[Classical.choice, Quot.sound, propext]`) formalization uniting six pillars of discrete cohomology,
nonabelian extension obstructions, constraint-satisfaction polymorphism walls, proof-complexity
local blindness, and categorical `H²` transport obstructions:

1. **Part I — Cyclic Carry 2-Cocycle & Odd-Prime Heisenberg Abelian Blindness:**
   - Normalized cyclic carry 2-cocycle `carry z i j` (`carry_cocycle`) and exact neutralization
     criterion `Neutralizable (m + 2) z ↔ ∃ x, x^(m+2) * z = 1` (`neutralizable_iff_root`).
   - Upper-triangular Heisenberg group `Heisenberg R`, universal power formula
     (`Heisenberg.power_coordinates`), commutator vanishing in every abelian quotient
     (`Heisenberg.map_centralUnit`), exponent-`p` law in odd prime characteristic
     (`Heisenberg.pow_prime`), and complete abelian blindness (`Heisenberg.all_abelian_shadows_split`):
     the central carry is non-neutralizable over `Heisenberg (ZMod p)` for every odd prime `p`, yet
     splits under every homomorphism into any commutative group.

2. **Part II — Cyclic Carry Short Exact Sequences & Coefficient-Group Reflection:**
   - Central extension `GroupExtension G (Total n z) (Multiplicative (Fin n))` (`extension`), exact
     equivalence between group-extension splitting and carry neutralization
     (`splitting_iff_neutralizable`), functorial change of kernel (`mapTotal`), and the non-split
     odd-prime Heisenberg short exact sequence whose every abelian pushforward splits
     (`nonsplit_with_split_abelian_images`).
   - Verbal power-word reflection (`reflects_all_carries_iff`), reflection under retractions and
     coprime-index normal embeddings (`reflects_of_retraction`, `reflects_of_normal_coprime`,
     `prime_dvd_index_of_lost_root`), exact index `inclusion_index`, and the sharp centralizing
     enlargement at index `m + 2` (`sharp_centralizing_enlargement`).

3. **Part III — CSP Presheaf Polymorphisms, Complete 6-Way Schaefer Barrier & Tetrahedron Mirage Wall:**
   - Universal lifting of local relation polymorphisms to global sections `CSPGlobalSections`
     (`globalSections_closed_under_polymorphism`), instantiated for `2-SAT` majority (`boolMaj3`,
     `twoSat_globalSections_closed_under_maj3`) and `3-XOR-SAT` affine Mal'tsev (`xorMaltsev3`,
     `parity3_globalSections_closed_under_maltsev3`).
   - Complete 6-way Schaefer polymorphism barrier on `1-in-3-SAT` (`oneInThree_complete_schaefer_barrier`)
     simultaneously refuting `0`-valid, `1`-valid, `AND`, `OR`, every ternary majority operation
     (`oneInThree_refutes_majority`), and every ternary Mal'tsev operation (`oneInThree_refutes_maltsev`).
   - Tetrahedron `1-in-3-SAT` mirage theorem (`tetrahedron_pairwise_2consistent`,
     `tetrahedron_lp_zmod2_mirage_vs_unsat`): pairwise 2-consistency, real `[0, 1]⁴` LP exactness
     (`x = (1/3, 1/3, 1/3, 1/3)`), and `ZMod 2` parity satisfiability (`x = (1, 1, 1, 1)`) hold
     simultaneously, while `ℤ`-linear equations (`3 ∑ x_v = 4`) and discrete global sections are
     empty (`CSPGlobalSections = ∅`).

4. **Part IV — Tseitin Graph-Coboundary `GF(2)` Refutation & `(|V| - 1)` Local Blindness:**
   - `GF(2)` handshaking coboundary invariant `∑_{v ∈ V} tseitinNodeParity ep0 ep1 x v = 0`
     (`tseitin_coboundary_sum_zero`) and global unsatisfiability under odd total charge
     (`tseitin_odd_charge_unsat`).
   - Constructive spanning-tree leaf-peeling (`tseitin_spanning_tree_delete_root_satisfiable`,
     `tseitin_proper_subset_satisfiable`) proving every proper vertex subset omitting the tree root
     is 100% satisfiable for every charge vector `q`.

5. **Part V — Selected-Nerve `H² ≃* Multiplicative (groupCohomology.H2)`, Cocycle-Twisted Groupoid Transport & Projective `C₂` 2-Neuron GLU Witness:**
   - Exact multiplicative isomorphism `selectedNerveH2_mulEquiv_groupCohomologyH2` identifying the
     selected-nerve degree-two local-coefficient cohomology `Z² / B²` on `SingleObj Gᵐᵒᵖ` with
     Mathlib's `groupCohomology.H2 (Rep.ofMulDistribMulAction G A)` for arbitrary `MulDistribMulAction G A`.
   - General normalized 2-cocycle twisted groupoid pseudofunctor `cocycleTwistedTransport` proving
     exact `↔` obstruction laws (`cocycleTwisted_obstructed_iff_not_coboundary`,
     `cocycleTwisted_obstructed_iff_H2_ne_zero`, `cocycleTwisted_no_cartesianSection_iff_H2_ne_zero`).
   - Non-vacuous projective `C₂` (`±1`) gauge-flip inhabitant (`projectiveC2_fiberAut_nontrivial`,
     `projectiveC2_componentGaugeObstruction`, `projectiveC2_no_cartesianSection`,
     `projectiveC2_fixedAbelianBandClass_ne_one`) paired with its split control
     (`projectiveC2Split_not_obstructed`, `projectiveC2Split_nonempty_cartesianSection`) and concrete
     2-neuron gated-MLP realization `signedSwap2` (`R² = -I₂`, `signedSwap2_projective_cocycle`,
     `signedSwap2_gluWrite_invariant`).

6. **Part VI — Functorial `Transducer → DeterministicSystem` Behavioral-Quotient Embedding:**
   - Single-color functorial embedding `ofTransducer` / `ofTransducerHom` (`ofTransducerHom_id`,
     `ofTransducerHom_comp`), exact depth-by-depth equivalence with bounded `fullTrace`
     (`transducer_depthRelation_iff_bounded_fullTrace`), complete-future and behavioral-quotient
     equivalences (`transducer_futureEquivalent_iff_fullTrace`,
     `transducer_crystalQuotient_eq_iff_fullTrace`, `transducer_depth1_iff_out_eq`), and injective
     coordinate embeddings (`crystalCoordinateMap_injective`).

## Prior Art & Attribution
- **Tseitin Graph-Parity Contradictions & Proof Complexity:**
  Grigori S. Tseitin (1968), *"On the complexity of derivation in propositional calculus"*,
  *Studies in Constructive Mathematics and Mathematical Logic*, Part II, pp. 115–125;
  Stephen A. Cook & Robert A. Reckhow (1979), *"The relative efficiency of propositional proof
  systems"*, *Journal of Symbolic Logic* 44(1), pp. 36–50; Alasdair Urquhart (1987), *"Hard
  examples for resolution"*, *Journal of the ACM* 34(1), pp. 209–219; Eli Ben-Sasson & Avi
  Wigderson (2001), *"Short proofs are narrow—resolution made simple"*, *Journal of the ACM* 48(2),
  pp. 149–169.
- **CSP Polymorphisms, Schaefer Barrier & Sheaf/Cohomological Contextuality:**
  Thomas J. Schaefer (STOC 1978), *"The complexity of satisfiability problems"*, pp. 216–226;
  Peter Jeavons, David Cohen & Marc Gyssens (1997), *"Closure properties of constraints"*,
  *Journal of the ACM* 44(4), pp. 527–548; Samson Abramsky, Rui Soares Barbosa, Kohei Kishida,
  Raymond Lal & Shane Mansfield (CSL 2015), *"Contextuality, Cohomology and Paradox"*;
  Andrei A. Bulatov (FOCS 2017) & Dmitriy Zhuk (J. ACM 2020), independent proofs of the
  Feder–Vardi finite-domain CSP Dichotomy Theorem.
- **Group Extensions, `H²` Obstructions & Behavioral Quotients:**
  Samuel Eilenberg & Saunders MacLane (1947), *"Cohomology theory in abstract groups. I–II"*,
  *Annals of Mathematics* 48; Alexander Grothendieck (1959–1960), *Technique de descente*,
  Séminaire Bourbaki Exposé 190; Edward F. Moore (1956), *"Gedanken-experiments on sequential
  machines"*, *Automata Studies*, pp. 129–153; Jan J. M. M. Rutten (2000), *"Universal coalgebra:
  a theory of systems"*, *Theoretical Computer Science* 249(1), pp. 3–80.
- **Provenance:** **Mechanization of Known Theorem** + **Exact Sharpening / Boundary Counterexample**.

## Scope & Non-Claims
- Parts III–IV prove the algebraic polymorphism barrier for `1-in-3-SAT`, the concrete tetrahedron
  LP/`𝔽₂` relaxation gap, and exact `(|V|-1)` local satisfiability vs. global odd-charge
  unsatisfiability for Tseitin systems on finite connected graphs. They do not formalize the full
  NP-completeness reduction of Schaefer's dichotomy, the full Bulatov/Zhuk dichotomy theorem, or
  resolution proof-length lower bounds.
- Parts I–II formalize cyclic carry 2-cocycles, central extensions over `Multiplicative (Fin n)`,
  odd-prime Heisenberg abelian blindness, and coprime-index normal reflection; they do not classify
  arbitrary non-cyclic group extensions or higher cohomology `H^n` (`n ≥ 3`).
- Part V establishes the selected-nerve `H²` isomorphism and cocycle-twisted groupoid transport
  obstruction over one-object bases `SingleObj Gᵐᵒᵖ` with fixed commutative band `A`; it does not
  claim cover-independence, general site cohomology, or nonabelian gerbe classification.
- Part VI formalizes the exact functorial embedding of deterministic event transducers into typed
  deterministic systems and their behavioral quotients; it does not treat stochastic/nondeterministic
  transducers or algorithmic minimization complexity.
-/

set_option autoImplicit false

namespace StandaloneProofs.SheafDescentAndTopology.CyclicCarryCohomologySheafCSPAndTseitinBlindness

open scoped BigOperators
open Finset

/-! ## Part I: Cyclic Carry 2-Cocycle Obstruction & Odd-Prime Heisenberg Abelian Blindness -/

section CyclicCarryObstruction

variable {G : Type*} [Group G]

/-- A single carry at the wrap-around cut between the last and the zero residue. -/
def carry {n : ℕ} (z : G) (i j : Fin n) : G :=
  if i.val + j.val < n then 1 else z

/-- The carry is a normalized degree-two cocycle for trivial coefficient transport. -/
theorem carry_cocycle {n : ℕ} (z : G) (i j k : Fin n) :
    carry z i j * carry z (i + j) k = carry z j k * carry z i (j + k) := by
  simp only [carry, Fin.val_add_eq_ite]
  split_ifs <;> first | solve | simp | omega

/-- A normalized choice of comparisons cancels the entire carry table. -/
def Neutralizable (n : ℕ) [NeZero n] (z : G) : Prop :=
  ∃ a : Fin n → G, a 0 = 1 ∧ ∀ i j, a (i + j) = a i * a j * carry z i j

/-- Exact root criterion for all cyclic orders at least two. -/
theorem neutralizable_iff_root (m : ℕ) (z : G) :
    Neutralizable (m + 2) z ↔ ∃ x : G, x ^ (m + 2) * z = 1 := by
  let g : Fin (m + 2) := ⟨1, by omega⟩
  constructor
  · rintro ⟨a, h0, ha⟩
    have seq (k : ℕ) (hk : k < m + 2) : a ⟨k, hk⟩ = (a g) ^ k := by
      induction k with
      | zero => simpa using h0
      | succ k ih =>
        have hk' : k < m + 2 := by omega
        let i : Fin (m + 2) := ⟨k, hk'⟩
        have hlt : i.val + g.val < m + 2 := hk
        have hi : i + g = ⟨k + 1, hk⟩ := Fin.ext (Fin.val_add_eq_of_add_lt hlt)
        rw [← hi, ha]
        simp [carry, hlt, i, ih hk', pow_succ]
    let last : Fin (m + 2) := ⟨m + 1, by omega⟩
    have hnlt : ¬ last.val + g.val < m + 2 := Nat.lt_irrefl (m + 2)
    have hwrap : last + g = 0 := by
      apply Fin.ext
      rw [Fin.val_add_eq_ite, if_pos (Nat.le_of_not_gt hnlt)]
      simp [last, g]
    refine ⟨a g, ?_⟩
    have h := ha last g
    have hlast : a last = (a g) ^ (m + 1) := seq (m + 1) (by omega)
    rw [hwrap, h0, carry, if_neg hnlt, hlast] at h
    rw [pow_succ (a g) (m + 1)]
    exact h.symm
  · rintro ⟨x, hx⟩
    refine ⟨fun i => x ^ i.val, by simp, ?_⟩
    intro i j
    by_cases h : i.val + j.val < m + 2
    · simp [carry, h, Fin.val_add_eq_of_add_lt h, pow_add]
    · have hv : (i + j).val + (m + 2) = i.val + j.val := by
        rw [Fin.val_add_eq_ite, if_pos (Nat.le_of_not_gt h)]
        omega
      simp only [carry, if_neg h]
      rw [← pow_add, ← hv, pow_add, mul_assoc, hx, mul_one]

/-- Three upper-triangular coordinates with unit diagonal: the discrete Heisenberg group over `R`. -/
@[ext] structure Heisenberg (R : Type*) where
  x : R
  y : R
  t : R
  deriving DecidableEq

namespace Heisenberg
variable {R : Type*} [CommRing R]

instance : Group (Heisenberg R) where
  mul a b := ⟨a.x + b.x, a.y + b.y, a.t + b.t + a.x * b.y⟩
  one := ⟨0, 0, 0⟩
  inv a := ⟨-a.x, -a.y, -a.t + a.x * a.y⟩
  mul_assoc a b c := by
    apply Heisenberg.ext (add_assoc _ _ _) (add_assoc _ _ _)
    change (a.t + b.t + a.x * b.y) + c.t + (a.x + b.x) * c.y =
      a.t + (b.t + c.t + b.x * c.y) + a.x * (b.y + c.y)
    ring
  one_mul a := by
    apply Heisenberg.ext (zero_add _) (zero_add _)
    change 0 + a.t + 0 * a.y = a.t; ring
  mul_one a := by
    apply Heisenberg.ext (add_zero _) (add_zero _)
    change a.t + 0 + a.x * 0 = a.t; ring
  inv_mul_cancel a := by
    apply Heisenberg.ext (neg_add_cancel _) (neg_add_cancel _)
    change (-a.t + a.x * a.y) + a.t + (-a.x) * a.y = 0; ring

@[simp] theorem mul_x (a b : Heisenberg R) : (a * b).x = a.x + b.x := rfl
@[simp] theorem mul_y (a b : Heisenberg R) : (a * b).y = a.y + b.y := rfl
@[simp] theorem mul_t (a b : Heisenberg R) : (a * b).t = a.t + b.t + a.x * b.y := rfl
@[simp] theorem one_x : (1 : Heisenberg R).x = 0 := rfl
@[simp] theorem one_y : (1 : Heisenberg R).y = 0 := rfl
@[simp] theorem one_t : (1 : Heisenberg R).t = 0 := rfl

/-- Doubled central coordinate avoids division by two in the universal Heisenberg power formula. -/
theorem power_coordinates (a : Heisenberg R) (n : ℕ) :
    (a ^ n).x = n * a.x ∧ (a ^ n).y = n * a.y ∧
      2 * (a ^ n).t = 2 * n * a.t + (n : R) * (n - 1) * a.x * a.y := by
  induction n with
  | zero => simp
  | succ n ih =>
    obtain ⟨hx, hy, ht⟩ := ih
    simp only [pow_succ, mul_x, mul_y, mul_t, Nat.cast_succ, hx, hy]
    refine ⟨by ring, by ring, ?_⟩
    linear_combination ht

def centralUnit : Heisenberg R := ⟨0, 0, 1⟩

theorem centralUnit_commutes (a : Heisenberg R) :
    a * centralUnit = centralUnit * a := by
  ext <;> simp [centralUnit, add_comm]

/-- Every abelian image kills the central unit, since it is a commutator. -/
theorem map_centralUnit {A : Type*} [CommGroup A] (φ : Heisenberg R →* A) :
    φ centralUnit = 1 := by
  let x : Heisenberg R := ⟨1, 0, 0⟩
  let y : Heisenberg R := ⟨0, 1, 0⟩
  have he : x * y = centralUnit * (y * x) := by ext <;> simp [x, y, centralUnit]
  have mapped := congrArg φ he
  simp only [map_mul] at mapped
  apply mul_right_cancel (b := φ y * φ x)
  simpa [mul_comm (φ x) (φ y)] using mapped.symm

/-- In any field of odd prime characteristic, every Heisenberg element has `p`-th power `1`. -/
theorem pow_prime {p : ℕ} [Fact p.Prime] (hp : 2 < p) (a : Heisenberg (ZMod p)) :
    a ^ p = 1 := by
  obtain ⟨hx, hy, ht⟩ := power_coordinates a p
  have cast_zero : (p : ZMod p) = 0 := (ZMod.natCast_eq_zero_iff p p).mpr dvd_rfl
  have two_ne : (2 : ZMod p) ≠ 0 := by
    change ¬ ((2 : ℕ) : ZMod p) = 0
    rw [ZMod.natCast_eq_zero_iff]
    exact Nat.not_dvd_of_pos_of_lt (by decide) hp
  simp only [cast_zero, zero_mul, mul_zero, add_zero] at hx hy ht
  apply Heisenberg.ext
  · exact hx
  · exact hy
  · exact (mul_eq_zero.mp ht).resolve_left two_ne

/-- For every odd prime `p`, the central carry is obstructed in `Heisenberg (ZMod p)` while every
abelian image is neutralized by the constant identity gauge. -/
theorem all_abelian_shadows_split {p : ℕ} [Fact p.Prime] (hp : 2 < p) :
    ¬ Neutralizable p (centralUnit : Heisenberg (ZMod p)) ∧
      ∀ {A : Type*} [CommGroup A] (φ : Heisenberg (ZMod p) →* A),
        Neutralizable p (φ centralUnit) := by
  have hn : p = (p - 2) + 2 := by omega
  constructor
  · intro h
    have hroot : ∃ a : Heisenberg (ZMod p), a ^ p * centralUnit = 1 := by
      conv at h => arg 1; rw [hn]
      obtain ⟨a, ha⟩ := (neutralizable_iff_root (p - 2) _).mp h
      exact ⟨a, by simpa only [← hn] using ha⟩
    obtain ⟨a, ha⟩ := hroot
    rw [pow_prime hp a, one_mul] at ha
    exact one_ne_zero (congrArg Heisenberg.t ha)
  · intro A _ φ
    rw [map_centralUnit]
    exact ⟨fun _ => 1, rfl, fun i j => by simp [carry]⟩

end Heisenberg

end CyclicCarryObstruction

/-! ## Part II: Cyclic Carry Short Exact Sequences & Coefficient-Group Reflection -/

section CyclicCarryGroupExtensionAndReflection

variable {G H L : Type*} [Group G] [Group H] [Group L]

/-- Total group of the cyclic carry extension: a residue in `Fin n` and a coefficient in `G`. -/
@[ext] structure Total (n : ℕ) (z : Subgroup.center G) where
  residue : Fin n
  coeff : G
  deriving DecidableEq

section ExtensionDef

variable {n : ℕ} [NeZero n] (z : Subgroup.center G)

private theorem carry_left (i : Fin n) : carry (z : G) 0 i = 1 := by simp [carry, i.isLt]
private theorem carry_right (i : Fin n) : carry (z : G) i 0 = 1 := by simp [carry, i.isLt]
omit [NeZero n] in
private theorem carry_commutes (i j : Fin n) (g : G) :
    carry (z : G) i j * g = g * carry (z : G) i j := by
  unfold carry
  split
  · simp
  · exact (Subgroup.mem_center_iff.mp z.2 g).symm

instance : Group (Total n z) where
  mul a b := ⟨a.residue + b.residue, a.coeff * b.coeff * carry (z : G) a.residue b.residue⟩
  one := ⟨0, 1⟩
  inv a := ⟨-a.residue, (carry (z : G) (-a.residue) a.residue)⁻¹ * a.coeff⁻¹⟩
  one_mul a := by
    apply Total.ext (zero_add _)
    change 1 * a.coeff * carry (z : G) 0 a.residue = _
    rw [carry_left, one_mul, mul_one]
  mul_one a := by
    apply Total.ext (add_zero _)
    change a.coeff * 1 * carry (z : G) a.residue 0 = _
    rw [carry_right, mul_one, mul_one]
  inv_mul_cancel a := by
    apply Total.ext (neg_add_cancel _)
    change (carry (z : G) (-a.residue) a.residue)⁻¹ * a.coeff⁻¹ * a.coeff *
      carry (z : G) (-a.residue) a.residue = 1
    group
  mul_assoc a b c := by
    apply Total.ext (add_assoc _ _ _)
    let u := a.coeff; let v := b.coeff; let w := c.coeff
    let i := a.residue; let j := b.residue; let k := c.residue
    change (u * v * carry (z : G) i j * w) * carry (z : G) (i + j) k =
      u * (v * w * carry (z : G) j k) * carry (z : G) i (j + k)
    calc
      _ = (u * v * (carry (z : G) i j * w)) * carry (z : G) (i + j) k := by group
      _ = (u * v * (w * carry (z : G) i j)) * carry (z : G) (i + j) k := by rw [carry_commutes]
      _ = (u * (v * w)) * (carry (z : G) i j * carry (z : G) (i + j) k) := by group
      _ = _ := by rw [carry_cocycle]; group

/-- Inclusion into the zero-residue fiber. -/
def includeKernel : G →* Total n z where
  toFun g := ⟨0, g⟩
  map_one' := rfl
  map_mul' g h := by
    apply Total.ext (zero_add 0).symm
    change g * h = g * h * carry (z : G) (0 : Fin n) 0
    rw [carry_left, mul_one]

/-- Projection onto the cyclic quotient group. -/
def project : Total n z →* Multiplicative (Fin n) where
  toFun a := Multiplicative.ofAdd a.residue
  map_one' := rfl
  map_mul' _ _ := rfl

/-- The short exact sequence of the cyclic carry. -/
def extension : GroupExtension G (Total n z) (Multiplicative (Fin n)) where
  inl := includeKernel z
  rightHom := project z
  inl_injective := fun _ _ h => congrArg Total.coeff h
  rightHom_surjective := fun i => ⟨⟨i.toAdd, 1⟩, rfl⟩
  range_inl_eq_ker_rightHom := by
    ext a
    constructor
    · rintro ⟨g, rfl⟩; rfl
    · intro h
      refine ⟨a.coeff, Total.ext ?_ rfl⟩
      exact (show a.residue = 0 from h).symm

/-- A literal section homomorphism is equivalent to neutralizing the cyclic carry table. -/
theorem splitting_iff_neutralizable :
    Nonempty (extension (n := n) z).Splitting ↔ Neutralizable n (z : G) := by
  constructor
  · rintro ⟨s⟩
    let a : Fin n → G := fun i => (s (Multiplicative.ofAdd i)).coeff
    have hres (i : Fin n) : (s (Multiplicative.ofAdd i)).residue = i :=
      congrArg Multiplicative.toAdd (s.rightInverse_rightHom (Multiplicative.ofAdd i))
    refine ⟨a, congrArg Total.coeff (map_one s), ?_⟩
    intro i j
    have h := congrArg Total.coeff (map_mul s (Multiplicative.ofAdd i) (Multiplicative.ofAdd j))
    change a (i + j) = a i * a j * carry (z : G) _ _ at h
    simpa only [hres] using h
  · rintro ⟨a, ha0, ha⟩
    refine ⟨{ toFun := fun i => ⟨i.toAdd, a i.toAdd⟩, map_one' := Total.ext rfl ha0,
              map_mul' := fun i j => Total.ext rfl (ha i.toAdd j.toAdd),
              rightInverse_rightHom := fun _ => rfl }⟩

/-- A coefficient homomorphism preserving the carry induces a homomorphism of total groups. -/
def mapTotal (z' : Subgroup.center H) (φ : G →* H) (hz : φ z = z') :
    Total n z →* Total n z' where
  toFun e := ⟨e.residue, φ e.coeff⟩
  map_one' := Total.ext rfl (map_one φ)
  map_mul' a b := by
    apply Total.ext
    · rfl
    change φ (a.coeff * b.coeff * carry (z : G) a.residue b.residue) =
      φ a.coeff * φ b.coeff * carry (z' : H) a.residue b.residue
    simp only [map_mul, carry]
    split <;> simp [hz]

@[simp] theorem mapTotal_inclusion (z' : Subgroup.center H) (φ : G →* H) (hz : φ z = z') (g : G) :
    mapTotal (n := n) z z' φ hz (includeKernel z g) = includeKernel z' (φ g) := rfl

@[simp] theorem mapTotal_projection (z' : Subgroup.center H) (φ : G →* H) (hz : φ z = z')
    (e : Total n z) : project z' (mapTotal z z' φ hz e) = project z e := rfl

/-- Distinguished lift of the positive cyclic generator. -/
def generator (m : ℕ) : Total (m + 2) z := ⟨1, 1⟩

/-- A full period of the chosen lift records one copy of the central carry. -/
theorem generator_power (m : ℕ) : (generator z m) ^ (m + 2) = includeKernel z (z : G) := by
  let t := generator z m
  have partialPower (k : ℕ) (hk : k < m + 2) :
      t ^ k = (⟨⟨k, hk⟩, 1⟩ : Total (m + 2) z) := by
    induction k with
    | zero => rfl
    | succ k ih =>
      have h : k < m + 2 := by omega
      rw [pow_succ, ih h]
      apply Total.ext
      · change (⟨k, h⟩ : Fin (m + 2)) + 1 = _
        apply Fin.ext
        rw [Fin.val_add_eq_of_add_lt]
        · simp
        · simpa using hk
      · change 1 * 1 * carry (z : G) (⟨k, h⟩ : Fin (m + 2)) 1 = 1
        simp [carry, hk]
  change t ^ (m + 2) = _
  rw [pow_succ t (m + 1), partialPower (m + 1) (by omega)]
  apply Total.ext
  · change (⟨m + 1, by omega⟩ : Fin (m + 2)) + 1 = 0
    apply Fin.ext
    rw [Fin.val_add_eq_ite]; simp
  · change 1 * 1 * carry (z : G) (⟨m + 1, by omega⟩ : Fin (m + 2)) 1 = z
    simp [carry]

theorem generator_commutes_kernel (m : ℕ) (g : G) :
    Commute (generator z m) (includeKernel z g) := by
  change _ * _ = _ * _
  apply Total.ext
  · change (1 : Fin (m + 2)) + 0 = 0 + 1; simp
  · change 1 * g * carry (z : G) (1 : Fin (m + 2)) 0 = g * 1 * carry (z : G) (0 : Fin (m + 2)) 1
    simp only [carry_left, carry_right, one_mul, mul_one]

/-- The nontrivial central Heisenberg carry. -/
def twist {p : ℕ} [Fact p.Prime] : Subgroup.center (Heisenberg (ZMod p)) :=
  ⟨Heisenberg.centralUnit, Subgroup.mem_center_iff.mpr Heisenberg.centralUnit_commutes⟩

/-- Pushforward of the central Heisenberg carry into any commutative target group. -/
def abelianTwist {p : ℕ} [Fact p.Prime] {A : Type*} [CommGroup A]
    (φ : Heisenberg (ZMod p) →* A) : Subgroup.center A :=
  ⟨φ (twist (p := p)), Subgroup.mem_center_iff.mpr (fun a => mul_comm a _)⟩

/-- For every odd prime `p`, the Heisenberg cyclic-carry short exact sequence does not split while
every abelian coefficient image admits a homomorphic splitting. -/
theorem nonsplit_with_split_abelian_images {p : ℕ} [Fact p.Prime] (hp : 2 < p) :
    ¬ Nonempty (extension (n := p) (twist (p := p))).Splitting ∧
    ∀ {A : Type*} [CommGroup A] (φ : Heisenberg (ZMod p) →* A),
      Nonempty (extension (n := p) (abelianTwist φ)).Splitting := by
  obtain ⟨hno, hyes⟩ := Heisenberg.all_abelian_shadows_split hp
  exact ⟨fun h => hno ((splitting_iff_neutralizable _).mp h),
    fun φ => (splitting_iff_neutralizable _).mpr (hyes φ)⟩

end ExtensionDef

section ReflectionLaws

/-- The inverse carry lies in the `(m+2)`-th power image precisely when the table is neutralizable. -/
theorem neutralizable_iff_inverse_in_power (m : ℕ) (z : G) :
    Neutralizable (m + 2) z ↔ z⁻¹ ∈ Set.range (fun x : G => x ^ (m + 2)) := by
  rw [neutralizable_iff_root]
  simp only [Set.mem_range, mul_eq_one_iff_eq_inv]

/-- Exact single-word verbal closure criterion for reflection of all cyclic carries. -/
theorem reflects_all_carries_iff (φ : G →* L) (m : ℕ) :
    (∀ z : G, Neutralizable (m + 2) (φ z) → Neutralizable (m + 2) z) ↔
      φ ⁻¹' Set.range (fun x : L => x ^ (m + 2)) = Set.range (fun x : G => x ^ (m + 2)) := by
  constructor
  · intro href
    ext g
    constructor
    · intro hg
      have h := href g⁻¹
      simp only [neutralizable_iff_inverse_in_power, map_inv, inv_inv] at h
      exact h hg
    · rintro ⟨x, rfl⟩
      exact ⟨φ x, (map_pow φ x _).symm⟩
  · intro h z hz
    rw [neutralizable_iff_inverse_in_power] at hz ⊢
    rw [← h]
    change φ z⁻¹ ∈ Set.range (fun x : L => x ^ (m + 2))
    rw [map_inv]
    exact hz

/-- Retracting a candidate ambient root recovers a root in the original coefficient group. -/
theorem reflects_of_retraction (φ : G →* L) (ρ : L →* G) (hρ : Function.LeftInverse ρ φ)
    (n : ℕ) (z : G) :
    (∃ y : L, y ^ n * φ z = 1) ↔ ∃ x : G, x ^ n * z = 1 := by
  constructor
  · rintro ⟨y, hy⟩
    exact ⟨ρ y, by simpa only [map_mul, map_pow, map_one, hρ z] using congrArg ρ hy⟩
  · rintro ⟨x, hx⟩
    exact ⟨φ x, by simpa only [map_mul, map_pow, map_one] using congrArg φ hx⟩

/-- Quotient order and power exponents force an ambient root into a coprime-index normal subgroup. -/
theorem mem_of_pow_mem_of_coprime (K : Subgroup L) [K.Normal] (n : ℕ)
    (hc : n.Coprime K.index) {y : L} (hy : y ^ n ∈ K) : y ∈ K := by
  let q := QuotientGroup.mk' K
  have hpow : (q y) ^ n = 1 := by
    rw [← map_pow]
    exact (QuotientGroup.eq_one_iff _).mpr hy
  have horder : orderOf (q y) = 1 :=
    Nat.eq_one_of_dvd_coprimes hc (orderOf_dvd_of_pow_eq_one hpow) (orderOf_dvd_natCard _)
  exact (QuotientGroup.eq_one_iff _).mp (orderOf_eq_one_iff.mp horder)

/-- Relative index in the normalizer suffices for a normalizing root. -/
theorem normalizing_root_mem (K : Subgroup L) (n : ℕ)
    (hc : n.Coprime (K.relIndex (Subgroup.normalizer K))) {y : L}
    (hyN : y ∈ Subgroup.normalizer K) (hy : y ^ n ∈ K) : y ∈ K :=
  mem_of_pow_mem_of_coprime (K.subgroupOf (Subgroup.normalizer K)) n hc (y := ⟨y, hyN⟩) hy

/-- A faithful inclusion with normal image reflects `n`-th roots at coprime index. -/
theorem reflects_of_normal_coprime (φ : G →* L) (hφ : Function.Injective φ) [φ.range.Normal]
    (n : ℕ) (hc : n.Coprime φ.range.index) (z : G) :
    (∃ y : L, y ^ n * φ z = 1) ↔ ∃ x : G, x ^ n * z = 1 := by
  constructor
  · rintro ⟨y, hy⟩
    have hyPow : y ^ n ∈ φ.range := ⟨z⁻¹, by rw [map_inv, mul_eq_one_iff_eq_inv.mp hy]⟩
    obtain ⟨x, hx⟩ := mem_of_pow_mem_of_coprime φ.range n hc hyPow
    exact ⟨x, hφ (by simpa only [map_mul, map_pow, hx, map_one] using hy)⟩
  · rintro ⟨x, hx⟩
    exact ⟨φ x, by simpa only [map_mul, map_pow, map_one] using congrArg φ hx⟩

/-- A prime-order obstruction can disappear in a normal overgroup only at an index divisible by `p`. -/
theorem prime_dvd_index_of_lost_root (φ : G →* L) (hφ : Function.Injective φ) [φ.range.Normal]
    {p : ℕ} (hp : p.Prime) (z : G) (hno : ¬ ∃ x : G, x ^ p * z = 1)
    (hyes : ∃ y : L, y ^ p * φ z = 1) : p ∣ φ.range.index := by
  by_contra h
  exact hno ((reflects_of_normal_coprime φ hφ p (hp.coprime_iff_not_dvd.mpr h) z).mp hyes)

/-- The carry extension kernel inclusion has index equal to the cyclic quotient order `n`. -/
theorem inclusion_index (n : ℕ) [NeZero n] (z : Subgroup.center G) :
    (includeKernel (n := n) z).range.index = n := by
  let s := extension (n := n) z
  change s.inl.range.index = n
  rw [s.range_inl_eq_ker_rightHom]
  change Nat.card (_ ⧸ s.rightHom.ker) = n
  rw [Nat.card_congr (QuotientGroup.quotientKerEquivOfSurjective s.rightHom
    s.rightHom_surjective).toEquiv]
  exact Nat.card_fin n

/-- At exact index `m + 2`, the cyclic carry extension faithfully adjoins a centralizing root. -/
theorem sharp_centralizing_enlargement (m : ℕ) (z : Subgroup.center G) :
    Function.Injective (includeKernel (n := m + 2) z) ∧
      (includeKernel (n := m + 2) z).range.index = m + 2 ∧
      (includeKernel (n := m + 2) z).range.Normal ∧
      ∃ y : Total (m + 2) z, y ^ (m + 2) * includeKernel z (z : G) = 1 ∧
        ∀ x : G, Commute y (includeKernel z x) := by
  let s := extension (n := m + 2) z
  refine ⟨s.inl_injective, inclusion_index _ _, ?_, (generator z m)⁻¹, ?_, ?_⟩
  · change s.inl.range.Normal
    rw [s.range_inl_eq_ker_rightHom]
    infer_instance
  · rw [inv_pow, generator_power, inv_mul_cancel]
  · intro x
    exact (generator_commutes_kernel z m x).inv_left

end ReflectionLaws

end CyclicCarryGroupExtensionAndReflection

/-! ## Part III: CSP Presheaf Polymorphisms, Schaefer Barrier & Tetrahedron Mirage Wall -/

section SheafCSPCohomologyAndPolymorphismWall

/-- Operation `f : (ι → D) → D` is a polymorphism of relation `R ⊆ (α → D)` if it preserves `R`
coordinatewise. -/
def IsPolymorphism {ι α D : Type*} (f : (ι → D) → D) (R : Set (α → D)) : Prop :=
  ∀ s : ι → α → D, (∀ i : ι, s i ∈ R) → (fun a : α => f (fun i : ι => s i a)) ∈ R

/-- Global sections `H⁰` of a finite-arity constraint presheaf `(scope, allowed)`. -/
def CSPGlobalSections {V C D : Type*} {arity : ℕ}
    (scope : C → Fin arity → V) (allowed : C → Set (Fin arity → D)) : Set (V → D) :=
  {x | ∀ c : C, (fun j : Fin arity => x (scope c j)) ∈ allowed c}

/-- **Universal Polymorphism Lifting to Global Sections:**
If `f` is a polymorphism of every local constraint relation `allowed c`, then `f` is a polymorphism
of `CSPGlobalSections scope allowed`. -/
theorem globalSections_closed_under_polymorphism {V C D ι : Type*} {arity : ℕ}
    (scope : C → Fin arity → V) (allowed : C → Set (Fin arity → D))
    (f : (ι → D) → D) (hpoly : ∀ c : C, IsPolymorphism f (allowed c)) :
    IsPolymorphism f (CSPGlobalSections scope allowed) :=
  fun s hs c => hpoly c (fun i j => s i (scope c j)) (fun i => hs i c)

/-- Abstract ternary majority operation equations: `m(x,x,y) = m(x,y,x) = m(y,x,x) = x`. -/
def IsMajorityOp {D : Type*} (m : (Fin 3 → D) → D) : Prop :=
  ∀ x y : D, m ![x, x, y] = x ∧ m ![x, y, x] = x ∧ m ![y, x, x] = x

/-- Abstract ternary Mal'tsev operation equations: `p(x,y,y) = x` and `p(x,x,y) = y`. -/
def IsMaltsevOp {D : Type*} (p : (Fin 3 → D) → D) : Prop :=
  ∀ x y : D, p ![x, y, y] = x ∧ p ![x, x, y] = y

def boolAnd2 (b : Fin 2 → Bool) : Bool := b 0 && b 1
def boolOr2 (b : Fin 2 → Bool) : Bool := b 0 || b 1
def boolMaj3 (b : Fin 3 → Bool) : Bool := (b 0 && b 1) || (b 1 && b 2) || (b 2 && b 0)
def xorMaltsev3 (b : Fin 3 → Bool) : Bool := bne (bne (b 0) (b 1)) (b 2)

theorem boolMaj3_isMajority : IsMajorityOp boolMaj3 := by
  intro x y; cases x <;> cases y <;> decide

theorem xorMaltsev3_isMaltsev : IsMaltsevOp xorMaltsev3 := by
  intro x y; cases x <;> cases y <;> decide

/-- General signed binary `2-SAT` clause `(t₀ ⊕ neg₀) ∨ (t₁ ⊕ neg₁) = true`. -/
def twoSatClause (neg₀ neg₁ : Bool) : Set (Fin 2 → Bool) :=
  {t | (bne (t 0) neg₀ || bne (t 1) neg₁) = true}

private lemma boolMaj3_bne_comm (b : Fin 3 → Bool) (neg : Bool) :
    bne (boolMaj3 b) neg = boolMaj3 (fun i => bne (b i) neg) := by
  rcases h0 : b 0 <;> rcases h1 : b 1 <;> rcases h2 : b 2 <;> cases neg <;>
    simp [boolMaj3, h0, h1, h2]

private lemma boolMaj3_preserves_disj (u v : Fin 3 → Bool)
    (h0 : (u 0 || v 0) = true) (h1 : (u 1 || v 1) = true) (h2 : (u 2 || v 2) = true) :
    (boolMaj3 u || boolMaj3 v) = true := by
  rcases hu0 : u 0 <;> rcases hv0 : v 0 <;>
    rcases hu1 : u 1 <;> rcases hv1 : v 1 <;>
    rcases hu2 : u 2 <;> rcases hv2 : v 2 <;>
    simp_all [boolMaj3]

theorem twoSatClause_closed_under_maj3 (neg₀ neg₁ : Bool) :
    IsPolymorphism boolMaj3 (twoSatClause neg₀ neg₁) := by
  intro s hs
  change (bne (boolMaj3 (fun i => s i 0)) neg₀ || bne (boolMaj3 (fun i => s i 1)) neg₁) = true
  rw [boolMaj3_bne_comm, boolMaj3_bne_comm]
  exact boolMaj3_preserves_disj
    (fun i => bne (s i 0) neg₀) (fun i => bne (s i 1) neg₁) (hs 0) (hs 1) (hs 2)

theorem twoSat_globalSections_closed_under_maj3 {V C : Type*}
    (scope : C → Fin 2 → V) (neg₀ neg₁ : C → Bool) :
    IsPolymorphism boolMaj3
      (CSPGlobalSections scope (fun c => twoSatClause (neg₀ c) (neg₁ c))) :=
  globalSections_closed_under_polymorphism scope _ boolMaj3
    (fun c => twoSatClause_closed_under_maj3 (neg₀ c) (neg₁ c))

/-- Ternary parity (`3-XOR-SAT`) relation `t₀ ⊕ t₁ ⊕ t₂ = rhs`. -/
def parity3Rel (rhs : Bool) : Set (Fin 3 → Bool) :=
  {t | bne (bne (t 0) (t 1)) (t 2) = rhs}

private lemma xorMaltsev3_bne_comm (u v : Fin 3 → Bool) :
    bne (xorMaltsev3 u) (xorMaltsev3 v) = xorMaltsev3 (fun i => bne (u i) (v i)) := by
  rcases hu0 : u 0 <;> rcases hv0 : v 0 <;>
    rcases hu1 : u 1 <;> rcases hv1 : v 1 <;>
    rcases hu2 : u 2 <;> rcases hv2 : v 2 <;>
    simp [xorMaltsev3, hu0, hv0, hu1, hv1, hu2, hv2]

theorem parity3Rel_closed_under_maltsev3 (rhs : Bool) :
    IsPolymorphism xorMaltsev3 (parity3Rel rhs) := by
  intro s hs
  change bne (bne (xorMaltsev3 (fun i => s i 0)) (xorMaltsev3 (fun i => s i 1)))
      (xorMaltsev3 (fun i => s i 2)) = rhs
  rw [xorMaltsev3_bne_comm, xorMaltsev3_bne_comm]
  have h0 : bne (bne (s 0 0) (s 0 1)) (s 0 2) = rhs := hs 0
  have h1 : bne (bne (s 1 0) (s 1 1)) (s 1 2) = rhs := hs 1
  have h2 : bne (bne (s 2 0) (s 2 1)) (s 2 2) = rhs := hs 2
  unfold xorMaltsev3; dsimp only; rw [h0, h1, h2]
  cases rhs <;> rfl

theorem parity3_globalSections_closed_under_maltsev3 {V C : Type*}
    (scope : C → Fin 3 → V) (rhs : C → Bool) :
    IsPolymorphism xorMaltsev3 (CSPGlobalSections scope (fun c => parity3Rel (rhs c))) :=
  globalSections_closed_under_polymorphism scope _ xorMaltsev3
    (fun c => parity3Rel_closed_under_maltsev3 (rhs c))

/-- Positive `1-in-3-SAT` local relation: exactly one of the three Boolean coordinates is `true`. -/
def oneInThreeRel : Set (Fin 3 → Bool) :=
  {t | (if t 0 then 1 else 0) + (if t 1 then 1 else 0) + (if t 2 then 1 else 0) = (1 : ℕ)}

def basisTuple0 : Fin 3 → Bool := ![true, false, false]
def basisTuple1 : Fin 3 → Bool := ![false, true, false]
def basisTuple2 : Fin 3 → Bool := ![false, false, true]

private lemma basisTuples_mem :
    basisTuple0 ∈ oneInThreeRel ∧ basisTuple1 ∈ oneInThreeRel ∧ basisTuple2 ∈ oneInThreeRel := by
  refine ⟨?_, ?_, ?_⟩ <;> simp [oneInThreeRel, basisTuple0, basisTuple1, basisTuple2]

theorem oneInThree_not_const_false : (fun _ : Fin 3 => false) ∉ oneInThreeRel := by
  simp [oneInThreeRel]

theorem oneInThree_not_const_true : (fun _ : Fin 3 => true) ∉ oneInThreeRel := by
  simp [oneInThreeRel]

theorem oneInThree_refutes_and : ¬ IsPolymorphism boolAnd2 oneInThreeRel := by
  intro hpoly
  let s : Fin 2 → Fin 3 → Bool := ![basisTuple0, basisTuple1]
  have hs : ∀ i : Fin 2, s i ∈ oneInThreeRel := by
    intro i; fin_cases i
    · exact basisTuples_mem.1
    · exact basisTuples_mem.2.1
  have hmem := hpoly s hs
  simp [oneInThreeRel, boolAnd2, s, basisTuple0, basisTuple1] at hmem

theorem oneInThree_refutes_or : ¬ IsPolymorphism boolOr2 oneInThreeRel := by
  intro hpoly
  let s : Fin 2 → Fin 3 → Bool := ![basisTuple0, basisTuple1]
  have hs : ∀ i : Fin 2, s i ∈ oneInThreeRel := by
    intro i; fin_cases i
    · exact basisTuples_mem.1
    · exact basisTuples_mem.2.1
  have hmem := hpoly s hs
  simp [oneInThreeRel, boolOr2, s, basisTuple0, basisTuple1] at hmem

/-- **Universal Majority Refutation:** no ternary majority operation preserves `oneInThreeRel`. -/
theorem oneInThree_refutes_majority (m : (Fin 3 → Bool) → Bool)
    (hm : IsMajorityOp m) :
    ¬ IsPolymorphism m oneInThreeRel := by
  intro hpoly
  let s : Fin 3 → Fin 3 → Bool := ![basisTuple0, basisTuple1, basisTuple2]
  have hs : ∀ i : Fin 3, s i ∈ oneInThreeRel := by
    intro i; fin_cases i
    · exact basisTuples_mem.1
    · exact basisTuples_mem.2.1
    · exact basisTuples_mem.2.2
  have hmem := hpoly s hs
  have hc0 : (fun i : Fin 3 => s i 0) = ![true, false, false] := by funext i; fin_cases i <;> rfl
  have hc1 : (fun i : Fin 3 => s i 1) = ![false, true, false] := by funext i; fin_cases i <;> rfl
  have hc2 : (fun i : Fin 3 => s i 2) = ![false, false, true] := by funext i; fin_cases i <;> rfl
  change (if m (fun i => s i 0) then 1 else 0) +
      (if m (fun i => s i 1) then 1 else 0) +
      (if m (fun i => s i 2) then 1 else 0) = 1 at hmem
  rw [hc0, hc1, hc2, (hm false true).2.2, (hm false true).2.1, (hm false true).1] at hmem
  norm_num at hmem

/-- **Universal Mal'tsev Refutation:** no ternary Mal'tsev operation preserves `oneInThreeRel`. -/
theorem oneInThree_refutes_maltsev (p : (Fin 3 → Bool) → Bool)
    (hp : IsMaltsevOp p) :
    ¬ IsPolymorphism p oneInThreeRel := by
  intro hpoly
  let s : Fin 3 → Fin 3 → Bool := ![basisTuple0, basisTuple1, basisTuple2]
  have hs : ∀ i : Fin 3, s i ∈ oneInThreeRel := by
    intro i; fin_cases i
    · exact basisTuples_mem.1
    · exact basisTuples_mem.2.1
    · exact basisTuples_mem.2.2
  have hmem := hpoly s hs
  have hc0 : (fun i : Fin 3 => s i 0) = ![true, false, false] := by funext i; fin_cases i <;> rfl
  have hc2 : (fun i : Fin 3 => s i 2) = ![false, false, true] := by funext i; fin_cases i <;> rfl
  change (if p (fun i => s i 0) then 1 else 0) +
      (if p (fun i => s i 1) then 1 else 0) +
      (if p (fun i => s i 2) then 1 else 0) = 1 at hmem
  rw [hc0, hc2, (hp true false).1, (hp false true).2] at hmem
  cases p (fun i => s i 1) <;> simp at hmem

/-- **Complete 6-Way Schaefer Polymorphism Barrier for `1-in-3-SAT`.** -/
theorem oneInThree_complete_schaefer_barrier :
    (fun _ : Fin 3 => false) ∉ oneInThreeRel ∧
    (fun _ : Fin 3 => true) ∉ oneInThreeRel ∧
    ¬ IsPolymorphism boolAnd2 oneInThreeRel ∧
    ¬ IsPolymorphism boolOr2 oneInThreeRel ∧
    (∀ m : (Fin 3 → Bool) → Bool, IsMajorityOp m → ¬ IsPolymorphism m oneInThreeRel) ∧
    (∀ p : (Fin 3 → Bool) → Bool, IsMaltsevOp p → ¬ IsPolymorphism p oneInThreeRel) :=
  ⟨oneInThree_not_const_false, oneInThree_not_const_true,
    oneInThree_refutes_and, oneInThree_refutes_or,
    oneInThree_refutes_majority, oneInThree_refutes_maltsev⟩

/-- The 4-variable, 4-face tetrahedron hypergraph on `Fin 4`. -/
def tetraFaces : Fin 4 → Fin 3 → Fin 4 :=
  ![![0, 1, 2], ![0, 1, 3], ![0, 2, 3], ![1, 2, 3]]

/-- Pairwise 2-consistency of `oneInThreeRel` on every face overlap. -/
theorem tetrahedron_pairwise_2consistent (j₁ j₂ : Fin 3) (hne : j₁ ≠ j₂)
    (b₁ b₂ : Bool) (hle : (if b₁ then 1 else 0) + (if b₂ then 1 else 0) ≤ (1 : ℕ)) :
    ∃ t ∈ oneInThreeRel, t j₁ = b₁ ∧ t j₂ = b₂ := by
  fin_cases j₁ <;> fin_cases j₂ <;> simp_all only [ne_eq, not_true_eq_false] <;>
    cases b₁ <;> cases b₂ <;> simp_all only [↓reduceIte, Nat.reduceAdd, Nat.not_ofNat_le_one]
  all_goals
    first
    | exact ⟨basisTuple0, basisTuples_mem.1, rfl, rfl⟩
    | exact ⟨basisTuple1, basisTuples_mem.2.1, rfl, rfl⟩
    | exact ⟨basisTuple2, basisTuples_mem.2.2, rfl, rfl⟩

theorem tetrahedron_real_lp_satisfiable :
    ∃ x_lp : Fin 4 → ℝ,
      (∀ v : Fin 4, 0 ≤ x_lp v ∧ x_lp v ≤ 1) ∧
      ∀ f : Fin 4,
        x_lp (tetraFaces f 0) + x_lp (tetraFaces f 1) + x_lp (tetraFaces f 2) = 1 :=
  ⟨fun _ => (1 / 3 : ℝ), fun _ => by norm_num, fun _ => by norm_num⟩

theorem tetrahedron_zmod2_satisfiable :
    ∃ x_mod2 : Fin 4 → ZMod 2,
      ∀ f : Fin 4,
        x_mod2 (tetraFaces f 0) + x_mod2 (tetraFaces f 1) + x_mod2 (tetraFaces f 2) = 1 := by
  have h1 : (1 : ZMod 2) + 1 + 1 = 1 := by decide
  exact ⟨fun _ => 1, fun _ => h1⟩

theorem tetrahedron_int_unsatisfiable (x_int : Fin 4 → ℤ) :
    ¬ ∀ f : Fin 4,
      x_int (tetraFaces f 0) + x_int (tetraFaces f 1) + x_int (tetraFaces f 2) = 1 := by
  intro hall
  have h0 := hall 0; have h1 := hall 1; have h2 := hall 2; have h3 := hall 3
  simp [tetraFaces] at h0 h1 h2 h3
  have hsum : 3 * (x_int 0 + x_int 1 + x_int 2 + x_int 3) = 4 := by linarith
  omega

theorem tetrahedron_bool_unsatisfiable :
    CSPGlobalSections tetraFaces (fun _ => oneInThreeRel) = ∅ := by
  ext x
  simp only [Set.mem_empty_iff_false, iff_false]
  intro hx
  apply tetrahedron_int_unsatisfiable (fun v => if x v then (1 : ℤ) else 0)
  intro f
  have hf : (if x (tetraFaces f 0) then 1 else 0) +
      (if x (tetraFaces f 1) then 1 else 0) +
      (if x (tetraFaces f 2) then 1 else 0) = (1 : ℕ) := hx f
  have hf_cast : ((if x (tetraFaces f 0) then (1 : ℕ) else 0) : ℤ) +
      ((if x (tetraFaces f 1) then (1 : ℕ) else 0) : ℤ) +
      ((if x (tetraFaces f 2) then (1 : ℕ) else 0) : ℤ) = (1 : ℤ) := by
    exact_mod_cast hf
  rcases hx0 : x (tetraFaces f 0) <;> rcases hx1 : x (tetraFaces f 1) <;>
    rcases hx2 : x (tetraFaces f 2) <;> simp_all

/-- **The Tetrahedron `1-in-3-SAT` Mirage Theorem:**
Real `[0, 1]⁴` LP satisfiability and `ZMod 2` linear satisfiability both hold on `tetraFaces`,
while `ℤ`-linear equations and discrete `CSPGlobalSections` are empty. -/
theorem tetrahedron_lp_zmod2_mirage_vs_unsat :
    (∃ x_lp : Fin 4 → ℝ,
      (∀ v : Fin 4, 0 ≤ x_lp v ∧ x_lp v ≤ 1) ∧
      ∀ f : Fin 4,
        x_lp (tetraFaces f 0) + x_lp (tetraFaces f 1) + x_lp (tetraFaces f 2) = 1) ∧
    (∃ x_mod2 : Fin 4 → ZMod 2,
      ∀ f : Fin 4,
        x_mod2 (tetraFaces f 0) + x_mod2 (tetraFaces f 1) + x_mod2 (tetraFaces f 2) = 1) ∧
    (∀ x_int : Fin 4 → ℤ,
      ¬ ∀ f : Fin 4,
        x_int (tetraFaces f 0) + x_int (tetraFaces f 1) + x_int (tetraFaces f 2) = 1) ∧
    CSPGlobalSections tetraFaces (fun _ => oneInThreeRel) = ∅ :=
  ⟨tetrahedron_real_lp_satisfiable, tetrahedron_zmod2_satisfiable,
    tetrahedron_int_unsatisfiable, tetrahedron_bool_unsatisfiable⟩

end SheafCSPCohomologyAndPolymorphismWall

/-! ## Part IV: Tseitin Graph-Coboundary `GF(2)` Refutation & `(|V| - 1)` Local Blindness -/

section TseitinProofComplexityAndLocalBlindness

/-- `GF(2)` incident edge-parity sum at vertex `v` for multi-edge endpoints `ep0, ep1 : E → V`. -/
def tseitinNodeParity {V E : Type*} [Fintype E] [DecidableEq V]
    (ep0 ep1 : E → V) (x : E → ZMod 2) (v : V) : ZMod 2 :=
  (∑ e : E, if ep0 e = v then x e else 0) + (∑ e : E, if ep1 e = v then x e else 0)

private lemma zmod2_add_self (z : ZMod 2) : z + z = 0 := by
  fin_cases z <;> decide

/-- **Tseitin `GF(2)` Handshaking Invariant:**
Summing `tseitinNodeParity` over all vertices vanishes identically in `ZMod 2`. -/
theorem tseitin_coboundary_sum_zero {V E : Type*} [Fintype V] [Fintype E] [DecidableEq V]
    (ep0 ep1 : E → V) (x : E → ZMod 2) :
    (∑ v : V, tseitinNodeParity ep0 ep1 x v) = 0 := by
  unfold tseitinNodeParity
  rw [Finset.sum_add_distrib]
  have h0 : (∑ v : V, ∑ e : E, if ep0 e = v then x e else 0) = ∑ e : E, x e := by
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun e _ => ?_
    rw [Finset.sum_ite_eq]; simp
  have h1 : (∑ v : V, ∑ e : E, if ep1 e = v then x e else 0) = ∑ e : E, x e := by
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun e _ => ?_
    rw [Finset.sum_ite_eq]; simp
  rw [h0, h1, ← Finset.sum_add_distrib]
  exact Finset.sum_eq_zero fun e _ => zmod2_add_self (x e)

/-- **Tseitin Odd-Charge Unsatisfiability:**
Whenever `∑_{v ∈ V} q v = 1` in `ZMod 2`, no edge assignment satisfies all vertex parity constraints. -/
theorem tseitin_odd_charge_unsat {V E : Type*} [Fintype V] [Fintype E] [DecidableEq V]
    (ep0 ep1 : E → V) (q : V → ZMod 2)
    (hodd : ∑ v : V, q v = 1) (x : E → ZMod 2) :
    ¬ (∀ v : V, tseitinNodeParity ep0 ep1 x v = q v) := by
  intro hall
  have hsum : (∑ v : V, tseitinNodeParity ep0 ep1 x v) = ∑ v : V, q v :=
    Finset.sum_congr rfl fun v _ => hall v
  rw [tseitin_coboundary_sum_zero, hodd] at hsum
  exact zero_ne_one hsum

theorem tseitinNodeParity_add {V E : Type*} [Fintype E] [DecidableEq V]
    (ep0 ep1 : E → V) (x y : E → ZMod 2) (v : V) :
    tseitinNodeParity ep0 ep1 (fun e => x e + y e) v =
      tseitinNodeParity ep0 ep1 x v + tseitinNodeParity ep0 ep1 y v := by
  unfold tseitinNodeParity
  have h0 : (∑ e : E, if ep0 e = v then x e + y e else 0) =
      (∑ e : E, if ep0 e = v then x e else 0) + (∑ e : E, if ep0 e = v then y e else 0) := by
    rw [← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl fun e _ => by split_ifs <;> simp
  have h1 : (∑ e : E, if ep1 e = v then x e + y e else 0) =
      (∑ e : E, if ep1 e = v then x e else 0) + (∑ e : E, if ep1 e = v then y e else 0) := by
    rw [← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl fun e _ => by split_ifs <;> simp
  rw [h0, h1]; abel

private lemma tseitinNodeParity_single_edge {V E : Type*} [Fintype E] [DecidableEq V] [DecidableEq E]
    (ep0 ep1 : E → V) (e₀ : E) (δ : ZMod 2) (v : V) :
    tseitinNodeParity ep0 ep1 (fun e => if e = e₀ then δ else 0) v =
      (if ep0 e₀ = v then δ else 0) + (if ep1 e₀ = v then δ else 0) := by
  unfold tseitinNodeParity
  have h0 : (∑ e : E, if ep0 e = v then (if e = e₀ then δ else 0) else 0) =
      if ep0 e₀ = v then δ else 0 := by
    have hswap : (∑ e : E, if ep0 e = v then (if e = e₀ then δ else 0) else 0) =
        ∑ e : E, if e = e₀ then (if ep0 e₀ = v then δ else 0) else 0 := by
      refine Finset.sum_congr rfl fun e _ => ?_
      by_cases he : e = e₀
      · subst he; simp
      · simp [he]
    rw [hswap, Finset.sum_ite_eq']; simp
  have h1 : (∑ e : E, if ep1 e = v then (if e = e₀ then δ else 0) else 0) =
      if ep1 e₀ = v then δ else 0 := by
    have hswap : (∑ e : E, if ep1 e = v then (if e = e₀ then δ else 0) else 0) =
        ∑ e : E, if e = e₀ then (if ep1 e₀ = v then δ else 0) else 0 := by
      refine Finset.sum_congr rfl fun e _ => ?_
      by_cases he : e = e₀
      · subst he; simp
      · simp [he]
    rw [hswap, Finset.sum_ite_eq']; simp
  rw [h0, h1]

private lemma peel_one_vertex {V E : Type*} [Fintype E] [DecidableEq V] [DecidableEq E]
    (ep0 ep1 : E → V) (depth : V → ℕ) (pEdge : V → E)
    {u : V} (hchild_u : (ep0 (pEdge u) = u ∧ depth (ep1 (pEdge u)) < depth u) ∨
                        (ep1 (pEdge u) = u ∧ depth (ep0 (pEdge u)) < depth u))
    (S : Finset V) (hu_not : u ∉ S)
    (hS_ge : ∀ w ∈ S, depth u ≤ depth w)
    (q : V → ZMod 2)
    {x : E → ZMod 2} (hx : ∀ w ∈ S, tseitinNodeParity ep0 ep1 x w = q w) :
    ∃ x' : E → ZMod 2, ∀ w ∈ insert u S, tseitinNodeParity ep0 ep1 x' w = q w := by
  let δ : ZMod 2 := q u - tseitinNodeParity ep0 ep1 x u
  let bump : E → ZMod 2 := fun e => if e = pEdge u then δ else 0
  refine ⟨fun e => x e + bump e, ?_⟩
  intro w hw
  rw [tseitinNodeParity_add, tseitinNodeParity_single_edge]
  rcases Finset.mem_insert.mp hw with rfl | hwS
  · rcases hchild_u with ⟨h0, hlt1⟩ | ⟨h1, hlt0⟩
    · have hne1 : ep1 (pEdge w) ≠ w := fun hEq => by rw [hEq] at hlt1; exact lt_irrefl _ hlt1
      rw [if_pos h0, if_neg hne1, add_zero]; dsimp [δ]; abel
    · have hne0 : ep0 (pEdge w) ≠ w := fun hEq => by rw [hEq] at hlt0; exact lt_irrefl _ hlt0
      rw [if_neg hne0, if_pos h1, zero_add]; dsimp [δ]; abel
  · have hwu : u ≠ w := fun hEq => hu_not (hEq ▸ hwS)
    have hdw : depth u ≤ depth w := hS_ge w hwS
    rcases hchild_u with ⟨h0, hlt1⟩ | ⟨h1, hlt0⟩
    · have hne0 : ep0 (pEdge u) ≠ w := by rw [h0]; exact hwu
      have hne1 : ep1 (pEdge u) ≠ w := fun hEq => by rw [hEq] at hlt1; omega
      rw [if_neg hne0, if_neg hne1, add_zero, add_zero, hx w hwS]
    · have hne1 : ep1 (pEdge u) ≠ w := by rw [h1]; exact hwu
      have hne0 : ep0 (pEdge u) ≠ w := fun hEq => by rw [hEq] at hlt0; omega
      rw [if_neg hne0, if_neg hne1, add_zero, add_zero, hx w hwS]

/-- **Constructive Spanning-Tree `(|V| - 1)` Satisfiability:**
On any finite graph admitting a `root`-directed spanning tree `(depth, pEdge)`, deleting the single
parity constraint at `root` leaves the remaining `|V| - 1` constraints satisfiable for every `q`. -/
theorem tseitin_spanning_tree_delete_root_satisfiable {V E : Type*}
    [Fintype V] [Fintype E] [DecidableEq V] [DecidableEq E]
    (ep0 ep1 : E → V) (root : V) (depth : V → ℕ) (pEdge : V → E)
    (_hroot : depth root = 0)
    (_hpos : ∀ v : V, v ≠ root → 0 < depth v)
    (hchild : ∀ v : V, v ≠ root →
      (ep0 (pEdge v) = v ∧ depth (ep1 (pEdge v)) < depth v) ∨
      (ep1 (pEdge v) = v ∧ depth (ep0 (pEdge v)) < depth v))
    (_hinj : ∀ u w : V, u ≠ root → w ≠ root → pEdge u = pEdge w → u = w)
    (q : V → ZMod 2) :
    ∃ x : E → ZMod 2, ∀ v : V, v ≠ root → tseitinNodeParity ep0 ep1 x v = q v := by
  suffices hbuild : ∀ (k : ℕ) (S : Finset V),
      S ⊆ Finset.univ.erase root →
      (∀ w ∈ S, ∀ r ∈ (Finset.univ.erase root) \ S, depth r ≤ depth w) →
      (∃ x : E → ZMod 2, ∀ w ∈ S, tseitinNodeParity ep0 ep1 x w = q w) →
      ((Finset.univ.erase root) \ S).card = k →
      ∃ x_final : E → ZMod 2, ∀ v ∈ Finset.univ.erase root, tseitinNodeParity ep0 ep1 x_final v = q v by
    obtain ⟨xf, hxf⟩ := hbuild ((Finset.univ.erase root) \ ∅).card ∅
      (Finset.empty_subset _) (fun _ hw => False.elim (Finset.notMem_empty _ hw))
      ⟨fun _ => 0, fun _ hw => False.elim (Finset.notMem_empty _ hw)⟩ rfl
    exact ⟨xf, fun v hv => hxf v (Finset.mem_erase.mpr ⟨hv, Finset.mem_univ v⟩)⟩
  intro k
  induction k with
  | zero =>
    intro S _ _ ⟨x, hx⟩ hcard0
    have hrem_empty : (Finset.univ.erase root) \ S = ∅ := Finset.card_eq_zero.mp hcard0
    have hS_all : Finset.univ.erase root ⊆ S := Finset.sdiff_eq_empty_iff_subset.mp hrem_empty
    exact ⟨x, fun v hv => hx v (hS_all hv)⟩
  | succ k ih =>
    intro S hsub hup ⟨x, hx⟩ hcard_succ
    set Rem := (Finset.univ.erase root) \ S
    have hRem_ne : Rem.Nonempty := Finset.card_pos.mp (by omega)
    obtain ⟨d_max, hd_mem, hd_eq⟩ : ∃ y ∈ Rem.image depth, y = (Rem.image depth).max' (hRem_ne.image depth) :=
      ⟨_, Finset.max'_mem _ _, rfl⟩
    rcases Finset.mem_image.mp hd_mem with ⟨u, hu_Rem, rfl⟩
    have hu_max : ∀ r ∈ Rem, depth r ≤ depth u := fun r hr => by
      have hm := Finset.le_max' (Rem.image depth) (depth r) (Finset.mem_image_of_mem depth hr)
      omega
    have hu_er : u ∈ Finset.univ.erase root := (Finset.mem_sdiff.mp hu_Rem).1
    have hu_not_S : u ∉ S := (Finset.mem_sdiff.mp hu_Rem).2
    have hu_ne_root : u ≠ root := Finset.ne_of_mem_erase hu_er
    have hS_ge_u : ∀ w ∈ S, depth u ≤ depth w := fun w hw => hup w hw u hu_Rem
    obtain ⟨x', hx'⟩ := peel_one_vertex ep0 ep1 depth pEdge (hchild u hu_ne_root) S hu_not_S hS_ge_u q hx
    have hsub' : insert u S ⊆ Finset.univ.erase root := Finset.insert_subset hu_er hsub
    have hup' : ∀ w ∈ insert u S, ∀ r ∈ (Finset.univ.erase root) \ insert u S, depth r ≤ depth w := by
      intro w hw r hr
      have hr_Rem : r ∈ Rem := by
        simp only [Rem, Finset.mem_sdiff] at hr ⊢
        exact ⟨hr.1, fun hrS => hr.2 (Finset.mem_insert_of_mem hrS)⟩
      rcases Finset.mem_insert.mp hw with rfl | hwS
      · exact hu_max r hr_Rem
      · exact hup w hwS r hr_Rem
    have hrem_erase : (Finset.univ.erase root) \ insert u S = Rem.erase u := by
      ext v
      simp only [Rem, Finset.mem_sdiff, Finset.mem_insert, Finset.mem_erase, not_or]
      tauto
    have hcard_k : ((Finset.univ.erase root) \ insert u S).card = k := by
      rw [hrem_erase]
      have h1 := Finset.card_erase_add_one hu_Rem
      omega
    exact ih (insert u S) hsub' hup' ⟨x', hx'⟩ hcard_k

/-- Any vertex subset omitting `root` is 100% satisfiable even when total charge is odd. -/
theorem tseitin_proper_subset_satisfiable {V E : Type*}
    [Fintype V] [Fintype E] [DecidableEq V] [DecidableEq E]
    (ep0 ep1 : E → V) (root : V) (depth : V → ℕ) (pEdge : V → E)
    (hroot : depth root = 0)
    (hpos : ∀ v : V, v ≠ root → 0 < depth v)
    (hchild : ∀ v : V, v ≠ root →
      (ep0 (pEdge v) = v ∧ depth (ep1 (pEdge v)) < depth v) ∨
      (ep1 (pEdge v) = v ∧ depth (ep0 (pEdge v)) < depth v))
    (hinj : ∀ u w : V, u ≠ root → w ≠ root → pEdge u = pEdge w → u = w)
    (q : V → ZMod 2) (Ω : Finset V) (hΩ : root ∉ Ω) :
    ∃ x : E → ZMod 2, ∀ v ∈ Ω, tseitinNodeParity ep0 ep1 x v = q v := by
  obtain ⟨x, hx⟩ := tseitin_spanning_tree_delete_root_satisfiable
    ep0 ep1 root depth pEdge hroot hpos hchild hinj q
  exact ⟨x, fun v hv => hx v (fun hEq => hΩ (hEq ▸ hv))⟩

end TseitinProofComplexityAndLocalBlindness

/-! ## Part V: Selected-Nerve `H² ≃* groupCohomology.H2`, Cocycle-Twisted Groupoid Transport & Projective `C₂` GLU Witness -/

section SelectedNerveAndCocycleTwistedObstruction

noncomputable section

open CategoryTheory CategoryTheory.Category

/-! ### Groupoid Transport, Factor Sets & Selected-Nerve `H²` Infrastructure -/

section GroupoidTransportCore

universe u v uF vF w

private theorem nonempty_hom_of_zag {C : Type u} [Category.{v} C] [IsGroupoid C]
    {X Y : C} (h : Zag X Y) : Nonempty (X ⟶ Y) := by
  rcases h with h | h
  · exact h
  · rcases h with ⟨f⟩; exact ⟨inv f⟩

private theorem nonempty_hom_of_zigzag {C : Type u} [Category.{v} C] [IsGroupoid C]
    {X Y : C} (h : Zigzag X Y) : Nonempty (X ⟶ Y) := by
  induction h with
  | refl => exact ⟨𝟙 X⟩
  | tail _ hyz ih =>
    rcases ih with ⟨f⟩
    rcases nonempty_hom_of_zag hyz with ⟨g⟩
    exact ⟨f ≫ g⟩

private theorem connectedComponents_mk_eq_iff_nonempty_hom
    {C : Type u} [Category.{v} C] [IsGroupoid C] {X Y : C} :
    CategoryTheory.ConnectedComponents.mk X = CategoryTheory.ConnectedComponents.mk Y ↔
      Nonempty (X ⟶ Y) := by
  have hzz : Zigzag X Y ↔ Nonempty (X ⟶ Y) :=
    ⟨nonempty_hom_of_zigzag, fun ⟨f⟩ => Zigzag.of_hom f⟩
  rw [← hzz]
  exact Quotient.eq'

set_option linter.checkUnivs false in
/-- Contravariant groupoid-valued pseudofunctor on a base category `B`. -/
structure NormalizedGroupoidTransport (B : Type u) [Category.{v} B] where
  pseudofunctor :
    Pseudofunctor (CategoryTheory.LocallyDiscrete Bᵒᵖ) CategoryTheory.Cat.{vF, uF}
  fiberIsGroupoid :
    ∀ b : B, IsGroupoid (pseudofunctor.obj (CategoryTheory.LocallyDiscrete.mk (Opposite.op b)))

namespace NormalizedGroupoidTransport

variable {B : Type u} [Category.{v} B]
variable (E : NormalizedGroupoidTransport.{u, v, uF, vF} B)

abbrev Fiber (b : B) : Type uF :=
  E.pseudofunctor.obj (CategoryTheory.LocallyDiscrete.mk (Opposite.op b))

instance fiberIsGroupoidInstance (b : B) : IsGroupoid (E.Fiber b) :=
  E.fiberIsGroupoid b

def baseArrow {source target : B} (f : source ⟶ target) :
    CategoryTheory.LocallyDiscrete.mk (Opposite.op target) ⟶
      CategoryTheory.LocallyDiscrete.mk (Opposite.op source) :=
  Discrete.mk f.op

def transport {source target : B} (f : source ⟶ target) :
    E.Fiber target ⥤ E.Fiber source :=
  (E.pseudofunctor.map (baseArrow f)).toFunctor

def unitor (b : B) : E.transport (𝟙 b) ≅ 𝟭 (E.Fiber b) := by
  simpa [transport, baseArrow] using
    Cat.Hom.toNatIso (E.pseudofunctor.mapId' (baseArrow (𝟙 b)) (by rfl))

def compositor {a b c : B} (f : a ⟶ b) (g : b ⟶ c) :
    E.transport (f ≫ g) ≅ E.transport g ⋙ E.transport f := by
  simpa [transport, baseArrow] using
    Cat.Hom.toNatIso
      (E.pseudofunctor.mapComp' (baseArrow g) (baseArrow f) (baseArrow (f ≫ g)) (by rfl))

end NormalizedGroupoidTransport

/-- A cartesian section of a contravariant groupoid-valued transport pseudofunctor. -/
structure CartesianSectionGroupoid
    {B : Type u} [Category.{v} B]
    (E : NormalizedGroupoidTransport.{u, v, uF, vF} B) where
  obj : ∀ b : B, E.Fiber b
  comparison :
    ∀ {source target : B} (f : source ⟶ target),
      (E.transport f).obj (obj target) ≅ obj source
  identity :
    ∀ b : B, (comparison (𝟙 b)).hom = (E.unitor b).hom.app (obj b)
  composition :
    ∀ {a b c : B} (f : a ⟶ b) (g : b ⟶ c),
      (comparison (f ≫ g)).hom =
        (E.compositor f g).hom.app (obj c) ≫
          (E.transport f).map (comparison g).hom ≫
            (comparison f).hom

def componentMap {B : Type u} [Category.{v} B]
    (E : NormalizedGroupoidTransport.{u, v, uF, vF} B)
    {source target : B} (f : source ⟶ target) :
    CategoryTheory.ConnectedComponents (E.Fiber target) →
      CategoryTheory.ConnectedComponents (E.Fiber source) :=
  (E.transport f).mapConnectedComponents

/-- A representative-free compatible section on connected components `π₀`. -/
structure CompatibleComponent {B : Type u} [Category.{v} B]
    (E : NormalizedGroupoidTransport.{u, v, uF, vF} B) where
  component : ∀ b : B, CategoryTheory.ConnectedComponents (E.Fiber b)
  compatibility :
    ∀ {source target : B} (f : source ⟶ target),
      componentMap E f (component target) = component source

/-- A representative-level presentation of one compatible component. -/
structure ComponentPresentation {B : Type u} [Category.{v} B]
    (E : NormalizedGroupoidTransport.{u, v, uF, vF} B)
    (component : CompatibleComponent E) where
  representative : ∀ b : B, E.Fiber b
  represents : ∀ b : B, CategoryTheory.ConnectedComponents.mk (representative b) = component.component b
  comparison :
    ∀ {source target : B} (f : source ⟶ target),
      (E.transport f).obj (representative target) ≅ representative source

namespace ComponentPresentation

variable {B : Type u} [Category.{v} B]
variable {E : NormalizedGroupoidTransport.{u, v, uF, vF} B}
variable {component : CompatibleComponent E}

def directComparison (p : ComponentPresentation E component)
    {a b c : B} (f : a ⟶ b) (g : b ⟶ c) :
    (E.transport (f ≫ g)).obj (p.representative c) ≅ p.representative a :=
  p.comparison (f ≫ g)

def iteratedComparison (p : ComponentPresentation E component)
    {a b c : B} (f : a ⟶ b) (g : b ⟶ c) :
    (E.transport (f ≫ g)).obj (p.representative c) ≅ p.representative a :=
  (E.compositor f g).app (p.representative c) ≪≫
    (E.transport f).mapIso (p.comparison g) ≪≫ p.comparison f

def factorSet (p : ComponentPresentation E component)
    {a b c : B} (f : a ⟶ b) (g : b ⟶ c) :
    Aut (p.representative a) :=
  (p.directComparison f g).symm ≪≫ p.iteratedComparison f g

theorem factorSet_eq_one_iff (p : ComponentPresentation E component)
    {a b c : B} (f : a ⟶ b) (g : b ⟶ c) :
    (p.factorSet f g).hom = 𝟙 (p.representative a) ↔
      (p.directComparison f g).hom = (p.iteratedComparison f g).hom := by
  constructor
  · intro h
    apply (cancel_epi (p.directComparison f g).inv).1
    simpa [factorSet, directComparison, iteratedComparison, Category.assoc] using h.symm
  · intro h
    change (p.directComparison f g).inv ≫ (p.iteratedComparison f g).hom = 𝟙 (p.representative a)
    rw [← h]; simp

def IdentityNormalized (p : ComponentPresentation E component) : Prop :=
  ∀ b : B, (p.comparison (𝟙 b)).hom = (E.unitor b).hom.app (p.representative b)

def IsNeutral (p : ComponentPresentation E component) : Prop :=
  ∀ {a b c : B} (f : a ⟶ b) (g : b ⟶ c),
    (p.factorSet f g).hom = 𝟙 (p.representative a)

def automorphismProduct {C : Type*} [Category C] {X : C} (first second : Aut X) : Aut X :=
  @Mul.mul (Aut X) (Aut.instGroup X).toMul first second

def automorphismBandMap (p : ComponentPresentation E component)
    {source target : B} (f : source ⟶ target) :
    Aut (p.representative target) →* Aut (p.representative source) where
  toFun automorphism := (p.comparison f).conjAut ((E.transport f).mapIso automorphism)
  map_one' := map_one ((p.comparison f).conjAut.toMonoidHom.comp
    ((E.transport f).mapAut (p.representative target)))
  map_mul' first second := map_mul ((p.comparison f).conjAut.toMonoidHom.comp
    ((E.transport f).mapAut (p.representative target))) first second

private theorem compositor_eq_mapComp {a b c : B} (f : a ⟶ b) (g : b ⟶ c) :
    E.compositor f g =
      Cat.Hom.toNatIso (E.pseudofunctor.mapComp
        (NormalizedGroupoidTransport.baseArrow g) (NormalizedGroupoidTransport.baseArrow f)) := by
  simp only [NormalizedGroupoidTransport.compositor]
  apply congrArg Cat.Hom.toNatIso
  convert E.pseudofunctor.mapComp'_eq_mapComp
    (NormalizedGroupoidTransport.baseArrow g) (NormalizedGroupoidTransport.baseArrow f) using 1 <;>
    rfl

private theorem comparison_eq_eqToIso_trans (p : ComponentPresentation E component)
    {source target : B} {left right : source ⟶ target} (equality : left = right) :
    p.comparison left =
      eqToIso (congrArg (fun arrow => (E.transport arrow).obj (p.representative target)) equality) ≪≫
        p.comparison right := by
  subst right; simp

/-- Noncommutative quadruple factor-set cocycle identity. -/
theorem factorSet_cocycle (p : ComponentPresentation E component)
    {a b c d : B} (f : a ⟶ b) (g : b ⟶ c) (h : c ⟶ d) :
    automorphismProduct (p.factorSet f g) (p.factorSet (f ≫ g) h) =
      automorphismProduct (p.automorphismBandMap f (p.factorSet g h)) (p.factorSet f (g ≫ h)) := by
  have compositorNaturality :
      (E.transport (f ≫ g)).map (p.comparison h).hom ≫
          ((E.compositor f g).app (p.representative c)).hom =
        ((E.compositor f g).app ((E.transport h).obj (p.representative d))).hom ≫
          (E.transport f).map ((E.transport g).map (p.comparison h).hom) :=
    (E.compositor f g).hom.naturality (p.comparison h).hom
  rw [show p.automorphismBandMap f (p.factorSet g h) =
      (p.comparison f).conjAut ((E.transport f).mapIso (p.factorSet g h)) from rfl]
  apply Aut.ext
  change (p.factorSet (f ≫ g) h).hom ≫ (p.factorSet f g).hom =
      (p.factorSet f (g ≫ h)).hom ≫
        (p.comparison f).inv ≫ (E.transport f).map (p.factorSet g h).hom ≫ (p.comparison f).hom
  simp only [factorSet, Iso.trans_hom, Iso.symm_hom]
  simp only [directComparison, Functor.map_comp, Category.assoc]
  simp only [iteratedComparison, Iso.trans_hom, Functor.mapIso_hom]
  simp only [Functor.map_comp, Category.assoc, Iso.hom_inv_id_assoc]
  erw [((E.transport f).mapIso (p.comparison (g ≫ h))).hom_inv_id_assoc]
  slice_lhs 3 4 =>
    dsimp only [Functor.comp_obj]
    erw [compositorNaturality]
  simp only [← Category.assoc]
  conv_rhs => erw [← Category.assoc _ _ (p.comparison f).hom]
  apply (cancel_mono (p.comparison f).hom).2
  conv_rhs => erw [← Category.assoc _ _ ((E.transport f).map (p.comparison g).hom)]
  apply (cancel_mono ((E.transport f).map (p.comparison g).hom)).2
  conv_rhs => erw [← Category.assoc _ _ ((E.transport f).map ((E.transport g).map (p.comparison h).hom))]
  conv_lhs => erw [← Category.assoc _ _ ((E.transport f).map ((E.transport g).map (p.comparison h).hom))]
  apply (cancel_mono ((E.transport f).map ((E.transport g).map (p.comparison h).hom))).2
  simp only [compositor_eq_mapComp]
  rw [comparison_eq_eqToIso_trans p (Category.assoc f g h)]
  have pentagon :=
    E.pseudofunctor.mapComp_assoc_left_hom_app
      (NormalizedGroupoidTransport.baseArrow h)
      (NormalizedGroupoidTransport.baseArrow g)
      (NormalizedGroupoidTransport.baseArrow f)
      (p.representative d)
  have whiskeredPentagon :=
    congrArg (fun morphism => (p.comparison (f ≫ (g ≫ h))).inv ≫ morphism) pentagon.symm
  convert whiskeredPentagon using 1 <;>
    simp only [Iso.trans_inv, NormalizedGroupoidTransport.transport,
      NormalizedGroupoidTransport.baseArrow, Bicategory.Strict.associator_eqToIso,
      eqToIso.hom, PrelaxFunctor.map₂_eqToHom, Category.assoc]
  all_goals try rfl
  all_goals apply heq_of_eq
  all_goals simp only [eqToIso.inv, Cat.eqToHom_app, op_comp]
  all_goals
    set_option backward.defeqAttrib.useBackward true in
      set_option backward.isDefEq.respectTransparency false in
        simp
  all_goals
    set_option backward.isDefEq.respectTransparency false in
      rfl

end ComponentPresentation

/-- Component-indexed gauge obstruction: no identity-normalized neutral presentation exists. -/
def ComponentGaugeObstruction {B : Type u} [Category.{v} B]
    (E : NormalizedGroupoidTransport.{u, v, uF, vF} B) (component : CompatibleComponent E) : Prop :=
  ¬ ∃ p : ComponentPresentation E component, p.IdentityNormalized ∧ p.IsNeutral

/-- Global cartesian-section existence is equivalent to an unobstructed compatible component. -/
theorem no_coherentSelector_iff_all_components_obstructed {B : Type u} [Category.{v} B]
    (E : NormalizedGroupoidTransport.{u, v, uF, vF} B) :
    ¬ Nonempty (CartesianSectionGroupoid E) ↔
      ∀ component : CompatibleComponent E, ComponentGaugeObstruction E component := by
  have hiff : Nonempty (CartesianSectionGroupoid E) ↔
      ∃ component : CompatibleComponent E,
        ∃ p : ComponentPresentation E component, p.IdentityNormalized ∧ p.IsNeutral := by
    constructor
    · rintro ⟨s⟩
      let comp : CompatibleComponent E :=
        { component := fun b => CategoryTheory.ConnectedComponents.mk (s.obj b)
          compatibility := fun f => connectedComponents_mk_eq_iff_nonempty_hom.mpr ⟨(s.comparison f).hom⟩ }
      let pres : ComponentPresentation E comp :=
        { representative := s.obj, represents := fun _ => rfl, comparison := s.comparison }
      exact ⟨comp, pres, s.identity, fun f g => (pres.factorSet_eq_one_iff f g).2 (s.composition f g)⟩
    · rintro ⟨_, p, hId, hNeut⟩
      exact ⟨{ obj := p.representative, comparison := p.comparison, identity := hId,
               composition := fun f g => (p.factorSet_eq_one_iff f g).1 (hNeut f g) }⟩
  rw [hiff]
  simp only [ComponentGaugeObstruction, not_exists]

/-! ### Selected-Nerve Local-Coefficient `H²` -/

namespace LocalCoefficientH2

variable {B : Type u} [Category.{v} B] (A : Bᵒᵖ ⥤ CommGrpCat.{w})

abbrev OneCochain := ∀ {source target : B}, (source ⟶ target) → A.obj (Opposite.op source)
abbrev TwoCochain := ∀ {source middle target : B}, (source ⟶ middle) → (middle ⟶ target) → A.obj (Opposite.op source)

def pullback {source target : B} (f : source ⟶ target) :
    A.obj (Opposite.op target) →* A.obj (Opposite.op source) :=
  (A.map f.op).hom

def coboundary₁ (b : OneCochain A) : TwoCochain A :=
  fun f g => b f * pullback A f (b g) * (b (f ≫ g))⁻¹

def IsTwoCocycle (ω : TwoCochain A) : Prop :=
  ∀ {zero one two three : B} (f : zero ⟶ one) (g : one ⟶ two) (h : two ⟶ three),
    ω f g * ω (f ≫ g) h = pullback A f (ω g h) * ω f (g ≫ h)

theorem pullback_comp {x y z : B} (f : x ⟶ y) (g : y ⟶ z) (a : A.obj (Opposite.op z)) :
    pullback A f (pullback A g a) = pullback A (f ≫ g) a := by
  change A.map f.op (A.map g.op a) = A.map (f ≫ g).op a
  rw [← Functor.map_comp_apply]; rfl

theorem coboundary₁_isTwoCocycle (b : OneCochain A) : IsTwoCocycle A (coboundary₁ A b) := by
  intro x y z w f g h
  simp only [coboundary₁, map_mul, map_inv]
  rw [pullback_comp A f g]
  simp [Category.assoc, mul_comm, mul_left_comm, mul_assoc]

def coboundary₁Hom : OneCochain A →* TwoCochain A where
  toFun := coboundary₁ A
  map_one' := by funext x y z f g; simp [coboundary₁]
  map_mul' b c := by funext x y z f g; simp only [coboundary₁, Pi.mul_apply, map_mul, mul_inv_rev]; ac_rfl

def TwoCocycles : Subgroup (TwoCochain A) where
  carrier := {ω | IsTwoCocycle A ω}
  one_mem' := by
    intro _ _ _ _ _ _ _
    simp
  mul_mem' := by
    intro ω η hω hη _ _ _ _ f g h
    change (ω f g * η f g) * (ω (f ≫ g) h * η (f ≫ g) h) =
      pullback A f (ω g h * η g h) * (ω f (g ≫ h) * η f (g ≫ h))
    calc _ = (ω f g * ω (f ≫ g) h) * (η f g * η (f ≫ g) h) := by ac_rfl
      _ = (pullback A f (ω g h) * ω f (g ≫ h)) * (pullback A f (η g h) * η f (g ≫ h)) := by
            rw [hω f g h, hη f g h]
      _ = _ := by rw [map_mul]; ac_rfl
  inv_mem' := by
    intro ω hω _ _ _ _ f g h
    change (ω f g)⁻¹ * (ω (f ≫ g) h)⁻¹ = pullback A f ((ω g h)⁻¹) * (ω f (g ≫ h))⁻¹
    simpa only [mul_inv_rev, map_inv, mul_comm] using congrArg Inv.inv (hω f g h)

def coboundaryIntoTwoCocycles : OneCochain A →* TwoCocycles A :=
  (coboundary₁Hom A).codRestrict (TwoCocycles A) (fun b => coboundary₁_isTwoCocycle A b)

def TwoCoboundaries : Subgroup (TwoCocycles A) :=
  (coboundaryIntoTwoCocycles A).range

abbrev SelectedNerveH2 := TwoCocycles A ⧸ TwoCoboundaries A

def selectedNerveH2Class (ω : TwoCocycles A) : SelectedNerveH2 A :=
  QuotientGroup.mk' (TwoCoboundaries A) ω

end LocalCoefficientH2

/-- Fixed transported abelian band for a component presentation. -/
structure FixedAbelianBand {B : Type u} [Category.{v} B]
    {E : NormalizedGroupoidTransport.{u, v, uF, vF} B}
    {component : CompatibleComponent E}
    (p : ComponentPresentation E component) where
  coefficients : Bᵒᵖ ⥤ CommGrpCat.{w}
  identification : ∀ b : B, Aut (p.representative b) ≃* coefficients.obj (Opposite.op b)
  pullback_compatibility :
    ∀ {source target : B} (f : source ⟶ target) (α : Aut (p.representative target)),
      identification source (p.automorphismBandMap f α) =
        LocalCoefficientH2.pullback coefficients f (identification target α)

namespace FixedAbelianBand

variable {B : Type u} [Category.{v} B]
variable {E : NormalizedGroupoidTransport.{u, v, uF, vF} B}
variable {component : CompatibleComponent E}
variable {p : ComponentPresentation E component}

def factorSetTwoCochain (band : FixedAbelianBand p) :
    LocalCoefficientH2.TwoCochain band.coefficients :=
  fun f g => band.identification _ (p.factorSet f g)

theorem factorSetTwoCochain_isTwoCocycle (band : FixedAbelianBand p) :
    LocalCoefficientH2.IsTwoCocycle band.coefficients band.factorSetTwoCochain := by
  intro a b c d f g h
  change band.identification a (p.factorSet f g) * band.identification a (p.factorSet (f ≫ g) h) =
    LocalCoefficientH2.pullback band.coefficients f (band.identification b (p.factorSet g h)) *
      band.identification a (p.factorSet f (g ≫ h))
  calc _ = band.identification a (ComponentPresentation.automorphismProduct (p.factorSet f g)
              (p.factorSet (f ≫ g) h)) := (map_mul (band.identification a) _ _).symm
    _ = band.identification a (ComponentPresentation.automorphismProduct
              (p.automorphismBandMap f (p.factorSet g h)) (p.factorSet f (g ≫ h))) := by
          rw [p.factorSet_cocycle f g h]
    _ = band.identification a (p.automorphismBandMap f (p.factorSet g h)) *
          band.identification a (p.factorSet f (g ≫ h)) := map_mul (band.identification a) _ _
    _ = _ := by rw [band.pullback_compatibility f (p.factorSet g h)]

def factorSetTwoCocycle (band : FixedAbelianBand p) :
    LocalCoefficientH2.TwoCocycles band.coefficients :=
  ⟨band.factorSetTwoCochain, band.factorSetTwoCochain_isTwoCocycle⟩

end FixedAbelianBand

def fixedAbelianBandClass {B : Type u} [Category.{v} B]
    {E : NormalizedGroupoidTransport.{u, v, uF, vF} B}
    {component : CompatibleComponent E}
    {p : ComponentPresentation E component}
    (band : FixedAbelianBand p) :
    LocalCoefficientH2.SelectedNerveH2 band.coefficients :=
  LocalCoefficientH2.selectedNerveH2Class band.coefficients band.factorSetTwoCocycle

namespace ConnectedFlat

structure FixedAbelianBandCocycle (G A : Type)
    [Group G] [CommGroup A] [MulDistribMulAction G A] where
  factor : G × G → A
  isCocycle : groupCohomology.IsMulCocycle₂ factor

namespace FixedAbelianBandCocycle

variable {G A : Type} [Group G] [CommGroup A] [MulDistribMulAction G A]

def asCocycle (band : FixedAbelianBandCocycle G A) :
    groupCohomology.cocycles₂ (Rep.ofMulDistribMulAction G A) :=
  groupCohomology.cocyclesOfIsMulCocycle₂ band.isCocycle

def fixedAbelianBandClass (band : FixedAbelianBandCocycle G A) :
    groupCohomology.H2 (Rep.ofMulDistribMulAction G A) :=
  groupCohomology.H2π (Rep.ofMulDistribMulAction G A) band.asCocycle

theorem fixedAbelianBandClass_eq_zero_iff (band : FixedAbelianBandCocycle G A) :
    band.fixedAbelianBandClass = 0 ↔ groupCohomology.IsMulCoboundary₂ band.factor := by
  rw [fixedAbelianBandClass, groupCohomology.H2π_eq_zero_iff]
  constructor
  · intro h
    have hmul := groupCohomology.isMulCoboundary₂_of_mem_coboundaries₂ band.factor h
    have hfactor : (Additive.toMul ∘ band.factor) = band.factor := rfl
    rw [hfactor] at hmul
    exact hmul
  · intro h
    change (Additive.ofMul ∘ band.factor) ∈
      groupCohomology.coboundaries₂ (Rep.ofMulDistribMulAction G A)
    exact (groupCohomology.coboundariesOfIsMulCoboundary₂ h).property

end FixedAbelianBandCocycle

namespace FixedAbelianBandC2Control

abbrev ActingC2 := Multiplicative (ZMod 2)
abbrev BandC2 := ULift (Multiplicative (ZMod 2))

instance : SMul ActingC2 BandC2 where smul _ a := a
instance : MulDistribMulAction ActingC2 BandC2 where
  one_smul _ := rfl; mul_smul _ _ _ := rfl; smul_one _ := rfl; smul_mul _ _ _ := rfl

@[simp] theorem smul_eq (g : ActingC2) (a : BandC2) : g • a = a := rfl

def actingGenerator : ActingC2 := Multiplicative.ofAdd (1 : ZMod 2)
def bandGenerator : BandC2 := ULift.up (Multiplicative.ofAdd (1 : ZMod 2))

theorem actingGenerator_ne_one : actingGenerator ≠ 1 := by decide
theorem bandGenerator_ne_one : bandGenerator ≠ 1 := by decide
theorem actingGenerator_mul_self : actingGenerator * actingGenerator = 1 := by decide
theorem band_mul_self (a : BandC2) : a * a = 1 := by fin_cases a <;> decide

def splitFactor : ActingC2 × ActingC2 → BandC2 := fun _ => 1
theorem splitFactor_isCocycle : groupCohomology.IsMulCocycle₂ splitFactor := by
  intro _ _ _; simp [splitFactor]
def splitCocycle : FixedAbelianBandCocycle ActingC2 BandC2 :=
  ⟨splitFactor, splitFactor_isCocycle⟩
theorem splitFactor_isCoboundary : groupCohomology.IsMulCoboundary₂ splitFactor :=
  ⟨fun _ => 1, fun _ _ => by simp [splitFactor]⟩
theorem split_fixedAbelianBandClass_eq_zero : splitCocycle.fixedAbelianBandClass = 0 :=
  (splitCocycle.fixedAbelianBandClass_eq_zero_iff).2 splitFactor_isCoboundary

def nonsplitFactor (pair : ActingC2 × ActingC2) : BandC2 :=
  if pair.1 = actingGenerator ∧ pair.2 = actingGenerator then bandGenerator else 1

theorem nonsplitFactor_eq_one_of_not_generatorPair (pair : ActingC2 × ActingC2)
    (h : ¬ (pair.1 = actingGenerator ∧ pair.2 = actingGenerator)) :
    nonsplitFactor pair = 1 := by simp [nonsplitFactor, h]

theorem nonsplitFactor_isCocycle : groupCohomology.IsMulCocycle₂ nonsplitFactor := by
  intro g h j; fin_cases g <;> fin_cases h <;> fin_cases j <;> decide

def nonsplitCocycle : FixedAbelianBandCocycle ActingC2 BandC2 :=
  ⟨nonsplitFactor, nonsplitFactor_isCocycle⟩

theorem nonsplitFactor_not_coboundary : ¬ groupCohomology.IsMulCoboundary₂ nonsplitFactor := by
  rintro ⟨cochain, hcochain⟩
  have hone : cochain 1 = 1 := by
    have hne : (1 : ActingC2) ≠ actingGenerator := actingGenerator_ne_one.symm
    simpa [nonsplitFactor, hne] using hcochain 1 1
  have hgen : cochain actingGenerator * cochain actingGenerator = bandGenerator := by
    simpa [nonsplitFactor, actingGenerator_mul_self, hone] using
      hcochain actingGenerator actingGenerator
  exact bandGenerator_ne_one (hgen.symm.trans (band_mul_self (cochain actingGenerator)))

theorem nonsplit_fixedAbelianBandClass_ne_zero : nonsplitCocycle.fixedAbelianBandClass ≠ 0 :=
  fun h => nonsplitFactor_not_coboundary ((nonsplitCocycle.fixedAbelianBandClass_eq_zero_iff).1 h)

end FixedAbelianBandC2Control

end ConnectedFlat

end GroupoidTransportCore

/-! ### Multiplicative Isomorphism `SelectedNerveH2 ≃* Multiplicative (groupCohomology.H2 ...)` -/

section SelectedNerveToGroupCohomology

variable (G A : Type) [Group G] [CommGroup A] [MulDistribMulAction G A]

def singleObjUnop {G : Type} [Group G] {s t : SingleObj Gᵐᵒᵖ} (f : s ⟶ t) : G :=
  MulOpposite.unop (f : Gᵐᵒᵖ)

def singleObjOpUnop {G : Type} [Group G] {s t : (SingleObj Gᵐᵒᵖ)ᵒᵖ} (f : s ⟶ t) : G :=
  MulOpposite.unop (f.unop : Gᵐᵒᵖ)

def singleObjBandFunctor : (SingleObj Gᵐᵒᵖ)ᵒᵖ ⥤ CommGrpCat.{0} where
  obj _ := CommGrpCat.of A
  map f := CommGrpCat.ofHom (MulDistribMulAction.toMonoidHom A (singleObjOpUnop f))
  map_id _ := by ext a; exact one_smul G a
  map_comp f g := by
    ext a
    change (singleObjOpUnop g * singleObjOpUnop f) • a = singleObjOpUnop g • (singleObjOpUnop f • a)
    exact mul_smul (singleObjOpUnop g) (singleObjOpUnop f) a

@[simp]
theorem singleObjBandFunctor_pullback {s t : SingleObj Gᵐᵒᵖ} (f : s ⟶ t) (a : A) :
    LocalCoefficientH2.pullback (singleObjBandFunctor G A) f a = singleObjUnop f • a :=
  rfl

def evalTwoCochainAt (ω : LocalCoefficientH2.TwoCochain (singleObjBandFunctor G A))
    {s m t : SingleObj Gᵐᵒᵖ} (f : s ⟶ m) (g : m ⟶ t) : A := ω f g

def evalTwoCochain (ω : LocalCoefficientH2.TwoCochain (singleObjBandFunctor G A)) (p : G × G) : A :=
  evalTwoCochainAt G A ω (s := SingleObj.star Gᵐᵒᵖ) (m := SingleObj.star Gᵐᵒᵖ)
    (t := SingleObj.star Gᵐᵒᵖ) (MulOpposite.op p.1) (MulOpposite.op p.2)

theorem singleObj_isTwoCocycle_iff
    (ω : LocalCoefficientH2.TwoCochain (singleObjBandFunctor G A)) :
    LocalCoefficientH2.IsTwoCocycle (singleObjBandFunctor G A) ω ↔
      groupCohomology.IsMulCocycle₂ (evalTwoCochain G A ω) := by
  constructor
  · intro hω g h j
    have hspec := hω (zero := SingleObj.star Gᵐᵒᵖ) (one := SingleObj.star Gᵐᵒᵖ)
      (two := SingleObj.star Gᵐᵒᵖ) (three := SingleObj.star Gᵐᵒᵖ)
      (MulOpposite.op g) (MulOpposite.op h) (MulOpposite.op j)
    change evalTwoCochain G A ω (g, h) * evalTwoCochain G A ω (g * h, j) =
      g • evalTwoCochain G A ω (h, j) * evalTwoCochain G A ω (g, h * j) at hspec
    simpa [mul_comm] using hspec
  · intro hω zero one two three f g h
    obtain rfl : zero = SingleObj.star Gᵐᵒᵖ := rfl
    obtain rfl : one = SingleObj.star Gᵐᵒᵖ := rfl
    obtain rfl : two = SingleObj.star Gᵐᵒᵖ := rfl
    obtain rfl : three = SingleObj.star Gᵐᵒᵖ := rfl
    have hspec := hω (singleObjUnop f) (singleObjUnop g) (singleObjUnop h)
    have hf : MulOpposite.op (singleObjUnop f) = f := MulOpposite.op_unop f
    have hg : MulOpposite.op (singleObjUnop g) = g := MulOpposite.op_unop g
    have hh : MulOpposite.op (singleObjUnop h) = h := MulOpposite.op_unop h
    have hfg : (f ≫ g) = MulOpposite.op (singleObjUnop f * singleObjUnop g) := rfl
    have hgh : (g ≫ h) = MulOpposite.op (singleObjUnop g * singleObjUnop h) := rfl
    change evalTwoCochainAt G A ω f g * evalTwoCochainAt G A ω (f ≫ g) h =
      singleObjUnop f • evalTwoCochainAt G A ω g h * evalTwoCochainAt G A ω f (g ≫ h)
    have hspec' :
        evalTwoCochainAt G A ω (f ≫ g) h * evalTwoCochainAt G A ω f g =
          singleObjUnop f • evalTwoCochainAt G A ω g h * evalTwoCochainAt G A ω f (g ≫ h) := by
      simpa only [evalTwoCochain, evalTwoCochainAt, hfg, hgh, hf, hg, hh] using hspec
    simpa [mul_comm] using hspec'

def twoCocycles_mulEquiv_groupCocycles₂ :
    LocalCoefficientH2.TwoCocycles (singleObjBandFunctor G A) ≃*
      Multiplicative (groupCohomology.cocycles₂ (Rep.ofMulDistribMulAction G A)) where
  toFun ω :=
    Multiplicative.ofAdd
      (groupCohomology.cocyclesOfIsMulCocycle₂ ((singleObj_isTwoCocycle_iff G A ω.1).1 ω.2))
  invFun c :=
    ⟨fun {s m t} f g =>
      Additive.toMul ((Multiplicative.toAdd c).1 (singleObjUnop f, singleObjUnop g) : Additive A),
      (singleObj_isTwoCocycle_iff G A _).2 (by
        let fn : G × G → A := fun p =>
          Additive.toMul ((Multiplicative.toAdd c).1 p : Additive A)
        have hc := groupCohomology.isMulCocycle₂_of_mem_cocycles₂ (M := A) fn
          (Multiplicative.toAdd c).2
        have hfn : (Additive.toMul ∘ fn) = fn := rfl
        rw [hfn] at hc
        have heq :
            evalTwoCochain G A (fun {s m t} f g => fn (singleObjUnop f, singleObjUnop g)) = fn :=
          funext fun ⟨_, _⟩ => rfl
        rw [heq]; exact hc)⟩
  left_inv ω := by apply Subtype.ext; funext s m t f g; rfl
  right_inv c := by apply Multiplicative.toAdd.injective; apply groupCohomology.cocycles₂_ext; intro _ _; rfl
  map_mul' _ _ := by apply Multiplicative.toAdd.injective; apply groupCohomology.cocycles₂_ext; intro _ _; rfl

def twoCocyclesToGroupH2 :
    LocalCoefficientH2.TwoCocycles (singleObjBandFunctor G A) →*
      Multiplicative (groupCohomology.H2 (Rep.ofMulDistribMulAction G A)) where
  toFun ω :=
    Multiplicative.ofAdd
      (groupCohomology.H2π (Rep.ofMulDistribMulAction G A)
        (Multiplicative.toAdd (twoCocycles_mulEquiv_groupCocycles₂ G A ω)))
  map_one' := by rw [map_one, toAdd_one, map_zero]; rfl
  map_mul' ω₁ ω₂ := by
    have hmul := map_mul (twoCocycles_mulEquiv_groupCocycles₂ G A) ω₁ ω₂
    change Multiplicative.ofAdd
        (groupCohomology.H2π (Rep.ofMulDistribMulAction G A)
          (Multiplicative.toAdd (twoCocycles_mulEquiv_groupCocycles₂ G A (ω₁ * ω₂)))) =
      Multiplicative.ofAdd
        (groupCohomology.H2π (Rep.ofMulDistribMulAction G A)
          (Multiplicative.toAdd (twoCocycles_mulEquiv_groupCocycles₂ G A ω₁)) +
         groupCohomology.H2π (Rep.ofMulDistribMulAction G A)
          (Multiplicative.toAdd (twoCocycles_mulEquiv_groupCocycles₂ G A ω₂)))
    rw [hmul, toAdd_mul, map_add]

theorem twoCocyclesToGroupH2_surjective :
    Function.Surjective (twoCocyclesToGroupH2 G A) := by
  intro y
  suffices h : ∀ z : groupCohomology.H2 (Rep.ofMulDistribMulAction G A),
      ∃ ω, twoCocyclesToGroupH2 G A ω = Multiplicative.ofAdd z from
    h (Multiplicative.toAdd y)
  intro z
  refine groupCohomology.H2_induction_on z fun c => ?_
  refine ⟨(twoCocycles_mulEquiv_groupCocycles₂ G A).symm (Multiplicative.ofAdd c), ?_⟩
  simp only [twoCocyclesToGroupH2, MonoidHom.coe_mk, OneHom.coe_mk,
    MulEquiv.apply_symm_apply, toAdd_ofAdd]

theorem twoCocyclesToGroupH2_ker_eq_twoCoboundaries :
    (twoCocyclesToGroupH2 G A).ker =
      LocalCoefficientH2.TwoCoboundaries (singleObjBandFunctor G A) := by
  ext ω
  rw [MonoidHom.mem_ker]
  change Multiplicative.ofAdd
      (groupCohomology.H2π (Rep.ofMulDistribMulAction G A)
        (Multiplicative.toAdd (twoCocycles_mulEquiv_groupCocycles₂ G A ω))) = 1 ↔
    ω ∈ LocalCoefficientH2.TwoCoboundaries (singleObjBandFunctor G A)
  rw [show (1 : Multiplicative (groupCohomology.H2 (Rep.ofMulDistribMulAction G A))) =
      Multiplicative.ofAdd 0 from rfl,
    Multiplicative.ofAdd.injective.eq_iff,
    groupCohomology.H2π_eq_zero_iff]
  have hcoe :
      (⇑(Multiplicative.toAdd (twoCocycles_mulEquiv_groupCocycles₂ G A ω)) :
        G × G → Rep.ofMulDistribMulAction G A) =
      (Additive.ofMul ∘ evalTwoCochain G A ω.1) := rfl
  rw [hcoe]
  constructor
  · intro hmem
    have hcob := groupCohomology.isMulCoboundary₂_of_mem_coboundaries₂ (M := A)
      (evalTwoCochain G A ω.1) hmem
    have hfac : (Additive.toMul ∘ evalTwoCochain G A ω.1) = evalTwoCochain G A ω.1 := rfl
    rw [hfac] at hcob
    rcases hcob with ⟨ψ, hψ⟩
    refine ⟨fun {s t} f => ψ (singleObjUnop f), ?_⟩
    apply Subtype.ext
    funext s m t f g
    obtain rfl : s = SingleObj.star Gᵐᵒᵖ := rfl
    obtain rfl : m = SingleObj.star Gᵐᵒᵖ := rfl
    obtain rfl : t = SingleObj.star Gᵐᵒᵖ := rfl
    change ψ (singleObjUnop f) * (singleObjUnop f • ψ (singleObjUnop g)) *
        (ψ (singleObjUnop f * singleObjUnop g))⁻¹ =
      evalTwoCochainAt G A ω.1 f g
    have hfg := hψ (singleObjUnop f) (singleObjUnop g)
    have hf : MulOpposite.op (singleObjUnop f) = f := MulOpposite.op_unop f
    have hg : MulOpposite.op (singleObjUnop g) = g := MulOpposite.op_unop g
    have hfg' : singleObjUnop f • ψ (singleObjUnop g) /
        ψ (singleObjUnop f * singleObjUnop g) * ψ (singleObjUnop f) =
      evalTwoCochainAt G A ω.1 f g := by
      simpa only [evalTwoCochain, evalTwoCochainAt, hf, hg] using hfg
    rw [← hfg', div_eq_mul_inv]; ac_rfl
  · rintro ⟨b, hb⟩
    let bFun : G → A := fun g =>
      b (source := SingleObj.star Gᵐᵒᵖ) (target := SingleObj.star Gᵐᵒᵖ) (MulOpposite.op g)
    have hcob : groupCohomology.IsMulCoboundary₂ (evalTwoCochain G A ω.1) := by
      refine ⟨bFun, fun g h => ?_⟩
      have heq :
          evalTwoCochainAt G A (LocalCoefficientH2.coboundary₁ (singleObjBandFunctor G A) b)
            (s := SingleObj.star Gᵐᵒᵖ) (m := SingleObj.star Gᵐᵒᵖ)
            (t := SingleObj.star Gᵐᵒᵖ) (MulOpposite.op g) (MulOpposite.op h) =
          evalTwoCochain G A ω.1 (g, h) :=
        congrArg (fun z : LocalCoefficientH2.TwoCocycles (singleObjBandFunctor G A) =>
          evalTwoCochainAt G A z.1 (s := SingleObj.star Gᵐᵒᵖ) (m := SingleObj.star Gᵐᵒᵖ)
            (t := SingleObj.star Gᵐᵒᵖ) (MulOpposite.op g) (MulOpposite.op h)) hb
      change bFun g * (g • bFun h) * (bFun (g * h))⁻¹ = evalTwoCochain G A ω.1 (g, h) at heq
      rw [← heq, div_eq_mul_inv]; ac_rfl
    exact (groupCohomology.coboundariesOfIsMulCoboundary₂ hcob).property

/-- **Exact Multiplicative Isomorphism `SelectedNerveH2 ≃* Multiplicative (groupCohomology.H2 ...)`.** -/
def selectedNerveH2_mulEquiv_groupCohomologyH2 :
    LocalCoefficientH2.SelectedNerveH2 (singleObjBandFunctor G A) ≃*
      Multiplicative (groupCohomology.H2 (Rep.ofMulDistribMulAction G A)) :=
  (QuotientGroup.quotientMulEquivOfEq (twoCocyclesToGroupH2_ker_eq_twoCoboundaries G A).symm).trans
    (QuotientGroup.quotientKerEquivOfSurjective
      (twoCocyclesToGroupH2 G A) (twoCocyclesToGroupH2_surjective G A))

def fixedAbelianBandCocycleToSelectedNerve
    (band : ConnectedFlat.FixedAbelianBandCocycle G A) :
    LocalCoefficientH2.TwoCocycles (singleObjBandFunctor G A) :=
  ⟨fun {s m t} f g => band.factor (singleObjUnop f, singleObjUnop g),
    (singleObj_isTwoCocycle_iff G A _).2 (by
      have heq : evalTwoCochain G A (fun {s m t} f g => band.factor (singleObjUnop f, singleObjUnop g)) =
          band.factor := funext fun ⟨_, _⟩ => rfl
      rw [heq]; exact band.isCocycle)⟩

theorem selectedNerveH2_mulEquiv_apply_mk
    (ω : LocalCoefficientH2.TwoCocycles (singleObjBandFunctor G A)) :
    selectedNerveH2_mulEquiv_groupCohomologyH2 G A
        (LocalCoefficientH2.selectedNerveH2Class (singleObjBandFunctor G A) ω) =
      twoCocyclesToGroupH2 G A ω := rfl

theorem selectedNerveH2_mulEquiv_apply_class
    (band : ConnectedFlat.FixedAbelianBandCocycle G A) :
    selectedNerveH2_mulEquiv_groupCohomologyH2 G A
        (LocalCoefficientH2.selectedNerveH2Class (singleObjBandFunctor G A)
          (fixedAbelianBandCocycleToSelectedNerve G A band)) =
      Multiplicative.ofAdd band.fixedAbelianBandClass := by
  rw [selectedNerveH2_mulEquiv_apply_mk]
  change Multiplicative.ofAdd
      (groupCohomology.H2π (Rep.ofMulDistribMulAction G A)
        (Multiplicative.toAdd
          (twoCocycles_mulEquiv_groupCocycles₂ G A
            (fixedAbelianBandCocycleToSelectedNerve G A band)))) =
    Multiplicative.ofAdd (groupCohomology.H2π (Rep.ofMulDistribMulAction G A) band.asCocycle)
  congr 2

def connectedFlatCocycleOfSelectedNerve
    {F : (SingleObj Gᵐᵒᵖ)ᵒᵖ ⥤ CommGrpCat.{0}} (hF : F = singleObjBandFunctor G A)
    (ω : LocalCoefficientH2.TwoCocycles F) :
    ConnectedFlat.FixedAbelianBandCocycle G A := by
  subst hF
  exact ⟨evalTwoCochain G A ω.1, (singleObj_isTwoCocycle_iff G A ω.1).1 ω.2⟩

theorem fixedAbelianBandBridge_maps_to_groupCohomologyH2
    {E : NormalizedGroupoidTransport.{0, 0, 0, 0} (SingleObj Gᵐᵒᵖ)}
    {component : CompatibleComponent E}
    {presentation : ComponentPresentation E component}
    (band : FixedAbelianBand presentation)
    {F : (SingleObj Gᵐᵒᵖ)ᵒᵖ ⥤ CommGrpCat.{0}}
    (hband : band.coefficients = F) (hF : F = singleObjBandFunctor G A) :
    selectedNerveH2_mulEquiv_groupCohomologyH2 G A
        ((hband.trans hF) ▸ fixedAbelianBandClass band) =
      Multiplicative.ofAdd
        (connectedFlatCocycleOfSelectedNerve G A hF
          (hband ▸ band.factorSetTwoCocycle)).fixedAbelianBandClass := by
  subst hF
  cases band with
  | mk coeffs ident compat =>
    dsimp only at hband; subst hband
    change selectedNerveH2_mulEquiv_groupCohomologyH2 G A
        (LocalCoefficientH2.selectedNerveH2Class (singleObjBandFunctor G A) _) = _
    rw [selectedNerveH2_mulEquiv_apply_mk]; rfl

end SelectedNerveToGroupCohomology

/-! ### General Normalized 2-Cocycle Twisted `NormalizedGroupoidTransport` & `H²` Obstruction Laws -/

section CocycleTwistedTransport

variable (G A : Type) [Group G] [CommGroup A] [MulDistribMulAction G A]

def actionFunctorOnSingleObj (g : G) : Cat.of (SingleObj A) ⟶ Cat.of (SingleObj A) :=
  Functor.toCatHom (MulDistribMulAction.toMonoidHom A g).toFunctor

def singleObjScalarIso {F₁ F₂ : Cat.of (SingleObj A) ⟶ Cat.of (SingleObj A)}
    (hF : ∀ (a : SingleObj.star A ⟶ SingleObj.star A),
      (F₁.toFunctor.map a : A) = (F₂.toFunctor.map a : A))
    (c : A) : F₁ ≅ F₂ where
  hom := Cat.Hom₂.ofNatTrans
    { app := fun _ => (c : SingleObj.star A ⟶ SingleObj.star A)
      naturality := fun {x y} a => by
        cases x; cases y
        let m₁ : A := F₁.toFunctor.map a; let m₂ : A := F₂.toFunctor.map a
        change c * m₁ = m₂ * c
        have hm : m₁ = m₂ := hF a
        rw [hm, mul_comm] }
  inv := Cat.Hom₂.ofNatTrans
    { app := fun _ => (c⁻¹ : SingleObj.star A ⟶ SingleObj.star A)
      naturality := fun {x y} a => by
        cases x; cases y
        let m₁ : A := F₁.toFunctor.map a; let m₂ : A := F₂.toFunctor.map a
        change c⁻¹ * m₂ = m₁ * c⁻¹
        have hm : m₁ = m₂ := hF a
        rw [hm, mul_comm] }
  hom_inv_id := by
    apply Cat.Hom₂.ext; apply NatTrans.ext; funext x; cases x
    change c⁻¹ * c = 1; exact inv_mul_cancel c
  inv_hom_id := by
    apply Cat.Hom₂.ext; apply NatTrans.ext; funext x; cases x
    change c * c⁻¹ = 1; exact mul_inv_cancel c

private theorem actionFunctor_id_map (a : SingleObj.star A ⟶ SingleObj.star A) :
    ((actionFunctorOnSingleObj G A (1 : G)).toFunctor.map a : A) =
      ((𝟙 (Cat.of (SingleObj A)) : Cat.of (SingleObj A) ⟶ Cat.of (SingleObj A)).toFunctor.map a : A) :=
  one_smul G (a : A)

private theorem actionFunctor_comp_map (x y : G) (a : SingleObj.star A ⟶ SingleObj.star A) :
    ((actionFunctorOnSingleObj G A (x * y)).toFunctor.map a : A) =
      ((actionFunctorOnSingleObj G A y ≫ actionFunctorOnSingleObj G A x).toFunctor.map a : A) :=
  mul_smul x y (a : A)

private theorem catHom₂_singleObj_ext
    {F₁ F₂ : Cat.of (SingleObj A) ⟶ Cat.of (SingleObj A)} {α β : F₁ ⟶ F₂}
    (h : ((Cat.Hom₂.toNatTrans α).app (SingleObj.star A) : A) =
      ((Cat.Hom₂.toNatTrans β).app (SingleObj.star A) : A)) : α = β := by
  apply Cat.Hom₂.ext; apply NatTrans.ext; funext x; cases x; exact h

private theorem eqToHom_singleObj_app
    {F₁ F₂ : Cat.of (SingleObj A) ⟶ Cat.of (SingleObj A)} (h : F₁ = F₂) :
    ((Cat.Hom₂.toNatTrans (eqToHom h)).app (SingleObj.star A) : A) = (1 : A) := by
  subst h; rfl

/-- Normalized 2-cocycle twisted `NormalizedGroupoidTransport` over `SingleObj Gᵐᵒᵖ` with fiber
`SingleObj A`. -/
def cocycleTwistedTransport (ω : G × G → A)
    (hω : groupCohomology.IsMulCocycle₂ ω)
    (h1l : ∀ g : G, ω (1, g) = 1) (h1r : ∀ g : G, ω (g, 1) = 1) :
    NormalizedGroupoidTransport.{0, 0, 0, 0} (SingleObj Gᵐᵒᵖ) where
  pseudofunctor :=
    LocallyDiscrete.mkPseudofunctor
      (fun _ : (SingleObj Gᵐᵒᵖ)ᵒᵖ => Cat.of (SingleObj A))
      (fun f => actionFunctorOnSingleObj G A (singleObjOpUnop f))
      (fun _ => singleObjScalarIso A (actionFunctor_id_map G A) 1)
      (fun f g =>
        singleObjScalarIso A
          (actionFunctor_comp_map G A (singleObjOpUnop g) (singleObjOpUnop f))
          (ω (singleObjOpUnop g, singleObjOpUnop f)))
      (fun {b₀ b₁ b₂ b₃} f g h => by
        apply catHom₂_singleObj_ext A
        rw [eqToHom_singleObj_app A]
        have hcoc := hω (singleObjOpUnop h) (singleObjOpUnop g) (singleObjOpUnop f)
        have hfg_op : singleObjOpUnop (f ≫ g) = singleObjOpUnop g * singleObjOpUnop f := rfl
        have hgh_op : singleObjOpUnop (g ≫ h) = singleObjOpUnop h * singleObjOpUnop g := rfl
        simp only [Cat.Hom.toNatTrans_comp, NatTrans.comp_app,
          Bicategory.whiskerRight, Bicategory.whiskerLeft, Bicategory.associator,
          NatTrans.toCatHom₂_toNatTrans, Cat.Hom.isoMk_hom,
          Functor.whiskerRight_app, Functor.whiskerLeft_app, Functor.associator_hom_app,
          singleObjScalarIso, actionFunctorOnSingleObj, hfg_op, hgh_op]
        change ((((ω (singleObjOpUnop h * singleObjOpUnop g, singleObjOpUnop f))⁻¹ *
              (ω (singleObjOpUnop h, singleObjOpUnop g))⁻¹) * (1 : A)) *
            (singleObjOpUnop h • ω (singleObjOpUnop g, singleObjOpUnop f))) *
            ω (singleObjOpUnop h, singleObjOpUnop g * singleObjOpUnop f) = 1
        rw [mul_one, mul_assoc _ (singleObjOpUnop h • _) _, ← hcoc]
        simp [mul_comm, mul_left_comm, mul_assoc])
      (fun {b₀ b₁} f => by
        apply catHom₂_singleObj_ext A
        rw [eqToHom_singleObj_app A]
        have h1 : singleObjOpUnop (𝟙 b₀) = (1 : G) := rfl
        simp only [Cat.Hom.toNatTrans_comp, NatTrans.comp_app,
          Bicategory.whiskerRight, Bicategory.leftUnitor,
          NatTrans.toCatHom₂_toNatTrans, Cat.Hom.isoMk_hom,
          Functor.whiskerRight_app, Functor.leftUnitor_hom_app,
          singleObjScalarIso, actionFunctorOnSingleObj, h1]
        change ((1 : A) * (singleObjOpUnop f • (1 : A))) * ω (singleObjOpUnop f, 1) = 1
        rw [smul_one, h1r, mul_one, mul_one])
      (fun {b₀ b₁} f => by
        apply catHom₂_singleObj_ext A
        rw [eqToHom_singleObj_app A]
        have h1 : singleObjOpUnop (𝟙 b₁) = (1 : G) := rfl
        simp only [Cat.Hom.toNatTrans_comp, NatTrans.comp_app,
          Bicategory.whiskerLeft, Bicategory.rightUnitor,
          NatTrans.toCatHom₂_toNatTrans, Cat.Hom.isoMk_hom,
          Functor.whiskerLeft_app, Functor.rightUnitor_hom_app,
          singleObjScalarIso, actionFunctorOnSingleObj, h1]
        change ((1 : A) * (1 : A)) * ω (1, singleObjOpUnop f) = 1
        rw [h1l, mul_one, mul_one])
  fiberIsGroupoid _ := by change IsGroupoid (SingleObj A); infer_instance

def cocycleTwistedComponent (ω : G × G → A) (hω : groupCohomology.IsMulCocycle₂ ω)
    (h1l : ∀ g : G, ω (1, g) = 1) (h1r : ∀ g : G, ω (g, 1) = 1) :
    CompatibleComponent (cocycleTwistedTransport G A ω hω h1l h1r) where
  component _ := CategoryTheory.ConnectedComponents.mk (SingleObj.star A)
  compatibility _ := rfl

def cocycleTwistedPresentation (ω : G × G → A) (hω : groupCohomology.IsMulCocycle₂ ω)
    (h1l : ∀ g : G, ω (1, g) = 1) (h1r : ∀ g : G, ω (g, 1) = 1) :
    ComponentPresentation (cocycleTwistedTransport G A ω hω h1l h1r)
      (cocycleTwistedComponent G A ω hω h1l h1r) where
  representative _ := SingleObj.star A
  represents _ := rfl
  comparison _ := Iso.refl (SingleObj.star A)

def singleObjAutEquiv : Aut (SingleObj.star A) ≃* A where
  toFun α := α.hom
  invFun a := ⟨a, a⁻¹, inv_mul_cancel a, mul_inv_cancel a⟩
  left_inv α := by apply Aut.ext; rfl
  right_inv _ := rfl
  map_mul' _ _ := rfl

def twistedFiberHom {ω : G × G → A} {hω : groupCohomology.IsMulCocycle₂ ω}
    {h1l : ∀ g : G, ω (1, g) = 1} {h1r : ∀ g : G, ω (g, 1) = 1}
    {b : SingleObj Gᵐᵒᵖ} {x y : (cocycleTwistedTransport G A ω hω h1l h1r).Fiber b}
    (u : x ⟶ y) : A := u

private theorem cocycleTwisted_unitor_app (ω : G × G → A) (hω : groupCohomology.IsMulCocycle₂ ω)
    (h1l : ∀ g : G, ω (1, g) = 1) (h1r : ∀ g : G, ω (g, 1) = 1)
    (b : SingleObj Gᵐᵒᵖ) (x : (cocycleTwistedTransport G A ω hω h1l h1r).Fiber b) :
    twistedFiberHom G A
        (((cocycleTwistedTransport G A ω hω h1l h1r).unitor b).hom.app x) = (1 : A) := by
  have hu :
      (cocycleTwistedTransport G A ω hω h1l h1r).unitor b =
        Cat.Hom.toNatIso
          ((cocycleTwistedTransport G A ω hω h1l h1r).pseudofunctor.mapId
            (CategoryTheory.LocallyDiscrete.mk (Opposite.op b))) := by
    simp only [NormalizedGroupoidTransport.unitor]
    apply congrArg Cat.Hom.toNatIso
    convert (cocycleTwistedTransport G A ω hω h1l h1r).pseudofunctor.mapId'_eq_mapId
      (CategoryTheory.LocallyDiscrete.mk (Opposite.op b)) using 1 <;> rfl
  rw [hu]; rfl

private theorem cocycleTwisted_compositor_app (ω : G × G → A) (hω : groupCohomology.IsMulCocycle₂ ω)
    (h1l : ∀ g : G, ω (1, g) = 1) (h1r : ∀ g : G, ω (g, 1) = 1)
    {a b c : SingleObj Gᵐᵒᵖ} (f : a ⟶ b) (g : b ⟶ c)
    (x : (cocycleTwistedTransport G A ω hω h1l h1r).Fiber c) :
    twistedFiberHom G A
        (((cocycleTwistedTransport G A ω hω h1l h1r).compositor f g).hom.app x) =
      ω (singleObjUnop f, singleObjUnop g) := by
  have hc :
      (cocycleTwistedTransport G A ω hω h1l h1r).compositor f g =
        Cat.Hom.toNatIso
          ((cocycleTwistedTransport G A ω hω h1l h1r).pseudofunctor.mapComp
            (NormalizedGroupoidTransport.baseArrow g)
            (NormalizedGroupoidTransport.baseArrow f)) := by
    simp only [NormalizedGroupoidTransport.compositor]
    apply congrArg Cat.Hom.toNatIso
    convert (cocycleTwistedTransport G A ω hω h1l h1r).pseudofunctor.mapComp'_eq_mapComp
      (NormalizedGroupoidTransport.baseArrow g)
      (NormalizedGroupoidTransport.baseArrow f) using 1 <;> rfl
  rw [hc]; rfl

def cocycleTwistedBand (ω : G × G → A) (hω : groupCohomology.IsMulCocycle₂ ω)
    (h1l : ∀ g : G, ω (1, g) = 1) (h1r : ∀ g : G, ω (g, 1) = 1) :
    FixedAbelianBand (cocycleTwistedPresentation G A ω hω h1l h1r) where
  coefficients := singleObjBandFunctor G A
  identification _ := singleObjAutEquiv A
  pullback_compatibility {s t} f α := by
    change ((Iso.refl (SingleObj.star A)).conjAut
        (((cocycleTwistedTransport G A ω hω h1l h1r).transport f).mapIso α)).hom =
      singleObjUnop f • (twistedFiberHom G A α.hom)
    simp only [Iso.conjAut_hom, Iso.conj_apply, Iso.refl_inv, Iso.refl_hom,
      Category.id_comp, Category.comp_id, Functor.mapIso_hom]
    rfl

theorem cocycleTwistedBand_factorSet (ω : G × G → A) (hω : groupCohomology.IsMulCocycle₂ ω)
    (h1l : ∀ g : G, ω (1, g) = 1) (h1r : ∀ g : G, ω (g, 1) = 1)
    {s m t : SingleObj Gᵐᵒᵖ} (f : s ⟶ m) (g : m ⟶ t) :
    (cocycleTwistedBand G A ω hω h1l h1r).factorSetTwoCochain f g =
      ω (singleObjUnop f, singleObjUnop g) := by
  have hcomp := cocycleTwisted_compositor_app G A ω hω h1l h1r f g (SingleObj.star A)
  change ((Iso.refl (SingleObj.star A)).symm ≪≫
      ((cocycleTwistedTransport G A ω hω h1l h1r).compositor f g).app (SingleObj.star A) ≪≫
      ((cocycleTwistedTransport G A ω hω h1l h1r).transport f).mapIso (Iso.refl (SingleObj.star A)) ≪≫
      Iso.refl (SingleObj.star A)).hom =
    ω (singleObjUnop f, singleObjUnop g)
  simp only [Iso.trans_hom, Iso.symm_hom, Iso.refl_hom, Iso.refl_inv,
    Functor.mapIso_hom, Category.id_comp]
  change ((1 : A) * (singleObjUnop f • (1 : A))) *
      twistedFiberHom G A
        (((cocycleTwistedTransport G A ω hω h1l h1r).compositor f g).hom.app (SingleObj.star A)) =
    ω (singleObjUnop f, singleObjUnop g)
  rw [hcomp, smul_one, mul_one, one_mul]

theorem cocycleTwistedBand_class_maps_to_H2 (ω : G × G → A) (hω : groupCohomology.IsMulCocycle₂ ω)
    (h1l : ∀ g : G, ω (1, g) = 1) (h1r : ∀ g : G, ω (g, 1) = 1) :
    selectedNerveH2_mulEquiv_groupCohomologyH2 G A
        (fixedAbelianBandClass (cocycleTwistedBand G A ω hω h1l h1r)) =
      Multiplicative.ofAdd
        ((⟨ω, hω⟩ : ConnectedFlat.FixedAbelianBandCocycle G A).fixedAbelianBandClass) := by
  have hcoc :
      (cocycleTwistedBand G A ω hω h1l h1r).factorSetTwoCocycle =
        fixedAbelianBandCocycleToSelectedNerve G A ⟨ω, hω⟩ := by
    apply Subtype.ext; funext s m t f g
    exact cocycleTwistedBand_factorSet G A ω hω h1l h1r f g
  change selectedNerveH2_mulEquiv_groupCohomologyH2 G A
      (LocalCoefficientH2.selectedNerveH2Class (singleObjBandFunctor G A)
        (cocycleTwistedBand G A ω hω h1l h1r).factorSetTwoCocycle) = _
  rw [hcoc]
  exact selectedNerveH2_mulEquiv_apply_class G A ⟨ω, hω⟩

private theorem twistedFiberHom_comp {ω : G × G → A} {hω : groupCohomology.IsMulCocycle₂ ω}
    {h1l : ∀ g : G, ω (1, g) = 1} {h1r : ∀ g : G, ω (g, 1) = 1}
    {b : SingleObj Gᵐᵒᵖ} {x y z : (cocycleTwistedTransport G A ω hω h1l h1r).Fiber b}
    (u : x ⟶ y) (v : y ⟶ z) :
    twistedFiberHom G A (u ≫ v) = twistedFiberHom G A v * twistedFiberHom G A u := rfl

private theorem cocycleTwisted_anyPresentation_factorSet (ω : G × G → A)
    (hω : groupCohomology.IsMulCocycle₂ ω)
    (h1l : ∀ g : G, ω (1, g) = 1) (h1r : ∀ g : G, ω (g, 1) = 1)
    (p : ComponentPresentation (cocycleTwistedTransport G A ω hω h1l h1r)
      (cocycleTwistedComponent G A ω hω h1l h1r)) (x y : G) :
    twistedFiberHom G A
        (p.factorSet (a := SingleObj.star Gᵐᵒᵖ) (b := SingleObj.star Gᵐᵒᵖ)
          (c := SingleObj.star Gᵐᵒᵖ) (MulOpposite.op x) (MulOpposite.op y)).hom =
      twistedFiberHom G A (p.comparison (source := SingleObj.star Gᵐᵒᵖ)
        (target := SingleObj.star Gᵐᵒᵖ) (MulOpposite.op x)).hom *
      (x • twistedFiberHom G A (p.comparison (source := SingleObj.star Gᵐᵒᵖ)
        (target := SingleObj.star Gᵐᵒᵖ) (MulOpposite.op y)).hom) *
      ω (x, y) *
      (twistedFiberHom G A (p.comparison (source := SingleObj.star Gᵐᵒᵖ)
        (target := SingleObj.star Gᵐᵒᵖ) (MulOpposite.op (x * y))).hom)⁻¹ := by
  let bx : A := twistedFiberHom G A (p.comparison (source := SingleObj.star Gᵐᵒᵖ)
    (target := SingleObj.star Gᵐᵒᵖ) (MulOpposite.op x)).hom
  let by_ : A := twistedFiberHom G A (p.comparison (source := SingleObj.star Gᵐᵒᵖ)
    (target := SingleObj.star Gᵐᵒᵖ) (MulOpposite.op y)).hom
  let bxy : A := twistedFiberHom G A (p.comparison (source := SingleObj.star Gᵐᵒᵖ)
    (target := SingleObj.star Gᵐᵒᵖ) (MulOpposite.op (x * y))).hom
  let bxy_inv : A := twistedFiberHom G A (p.comparison (source := SingleObj.star Gᵐᵒᵖ)
    (target := SingleObj.star Gᵐᵒᵖ) (MulOpposite.op (x * y))).inv
  have hinv : bxy_inv = bxy⁻¹ := by
    have hmul : bxy_inv * bxy = 1 :=
      (p.comparison (source := SingleObj.star Gᵐᵒᵖ) (target := SingleObj.star Gᵐᵒᵖ)
        (MulOpposite.op (x * y))).hom_inv_id
    exact eq_inv_of_mul_eq_one_left hmul
  have hcomp_app := cocycleTwisted_compositor_app G A ω hω h1l h1r
    (a := SingleObj.star Gᵐᵒᵖ) (b := SingleObj.star Gᵐᵒᵖ) (c := SingleObj.star Gᵐᵒᵖ)
    (MulOpposite.op x) (MulOpposite.op y) (p.representative (SingleObj.star Gᵐᵒᵖ))
  have htr_map :
      twistedFiberHom G A
        (((cocycleTwistedTransport G A ω hω h1l h1r).transport
          (source := SingleObj.star Gᵐᵒᵖ) (target := SingleObj.star Gᵐᵒᵖ)
          (MulOpposite.op x)).map
          (p.comparison (source := SingleObj.star Gᵐᵒᵖ) (target := SingleObj.star Gᵐᵒᵖ)
            (MulOpposite.op y)).hom) = x • by_ := rfl
  simp only [ComponentPresentation.factorSet, ComponentPresentation.directComparison,
    ComponentPresentation.iteratedComparison, Iso.trans_hom, Iso.symm_hom, Functor.mapIso_hom,
    twistedFiberHom_comp]
  change bx * (twistedFiberHom G A
        (((cocycleTwistedTransport G A ω hω h1l h1r).transport
          (source := SingleObj.star Gᵐᵒᵖ) (target := SingleObj.star Gᵐᵒᵖ)
          (MulOpposite.op x)).map
          (p.comparison (source := SingleObj.star Gᵐᵒᵖ) (target := SingleObj.star Gᵐᵒᵖ)
            (MulOpposite.op y)).hom)) *
      twistedFiberHom G A
        (((cocycleTwistedTransport G A ω hω h1l h1r).compositor
          (a := SingleObj.star Gᵐᵒᵖ) (b := SingleObj.star Gᵐᵒᵖ) (c := SingleObj.star Gᵐᵒᵖ)
          (MulOpposite.op x) (MulOpposite.op y)).hom.app (p.representative (SingleObj.star Gᵐᵒᵖ))) *
      bxy_inv = bx * (x • by_) * ω (x, y) * bxy⁻¹
  rw [htr_map, hcomp_app, hinv]
  rfl

/-- **Exact Obstruction Criterion (`ComponentGaugeObstruction ↔ ¬ IsMulCoboundary₂`).** -/
theorem cocycleTwisted_obstructed_iff_not_coboundary (ω : G × G → A)
    (hω : groupCohomology.IsMulCocycle₂ ω)
    (h1l : ∀ g : G, ω (1, g) = 1) (h1r : ∀ g : G, ω (g, 1) = 1) :
    ComponentGaugeObstruction (cocycleTwistedTransport G A ω hω h1l h1r)
        (cocycleTwistedComponent G A ω hω h1l h1r) ↔
      ¬ groupCohomology.IsMulCoboundary₂ ω := by
  unfold ComponentGaugeObstruction
  rw [not_iff_not]
  constructor
  · rintro ⟨p, _, hneut⟩
    let b : G → A := fun x =>
      twistedFiberHom G A (p.comparison (source := SingleObj.star Gᵐᵒᵖ)
        (target := SingleObj.star Gᵐᵒᵖ) (MulOpposite.op x)).hom
    refine ⟨fun x => (b x)⁻¹, fun x y => ?_⟩
    have hf := hneut (a := SingleObj.star Gᵐᵒᵖ) (b := SingleObj.star Gᵐᵒᵖ)
      (c := SingleObj.star Gᵐᵒᵖ) (MulOpposite.op x) (MulOpposite.op y)
    have heval := cocycleTwisted_anyPresentation_factorSet G A ω hω h1l h1r p x y
    have hfA :
        twistedFiberHom G A
          (p.factorSet (a := SingleObj.star Gᵐᵒᵖ) (b := SingleObj.star Gᵐᵒᵖ)
            (c := SingleObj.star Gᵐᵒᵖ) (MulOpposite.op x) (MulOpposite.op y)).hom = (1 : A) :=
      congrArg (twistedFiberHom G A) hf
    rw [hfA] at heval
    have h1 : b x * (x • b y) * ω (x, y) * (b (x * y))⁻¹ = 1 := heval.symm
    change x • (b y)⁻¹ / (b (x * y))⁻¹ * (b x)⁻¹ = ω (x, y)
    rw [div_eq_mul_inv, inv_inv, smul_inv']
    calc (x • b y)⁻¹ * b (x * y) * (b x)⁻¹
        = ((x • b y)⁻¹ * b (x * y) * (b x)⁻¹) * 1 := (mul_one _).symm
      _ = ((x • b y)⁻¹ * b (x * y) * (b x)⁻¹) *
            (b x * (x • b y) * ω (x, y) * (b (x * y))⁻¹) := by rw [h1]
      _ = ω (x, y) := by simp [mul_comm, mul_left_comm, mul_assoc]
  · rintro ⟨ψ, hψ⟩
    have hψ1 : ψ 1 = 1 := by
      have h11 := hψ 1 1
      rw [one_smul, mul_one, div_self', one_mul, h1l] at h11
      exact h11
    let mkComp : ∀ {s t : SingleObj Gᵐᵒᵖ} (f : s ⟶ t),
        ((cocycleTwistedTransport G A ω hω h1l h1r).transport f).obj (SingleObj.star A) ≅
          SingleObj.star A :=
      fun {s t} f =>
        { hom := ((ψ (singleObjUnop f))⁻¹ : SingleObj.star A ⟶ SingleObj.star A)
          inv := (ψ (singleObjUnop f) : SingleObj.star A ⟶ SingleObj.star A)
          hom_inv_id := mul_inv_cancel (ψ (singleObjUnop f))
          inv_hom_id := inv_mul_cancel (ψ (singleObjUnop f)) }
    let p : ComponentPresentation (cocycleTwistedTransport G A ω hω h1l h1r)
        (cocycleTwistedComponent G A ω hω h1l h1r) :=
      { representative := fun _ => SingleObj.star A
        represents := fun _ => rfl
        comparison := mkComp }
    refine ⟨p, ?_, ?_⟩
    · intro b
      have hunitor := cocycleTwisted_unitor_app G A ω hω h1l h1r b (SingleObj.star A)
      change (ψ 1)⁻¹ =
        twistedFiberHom G A
          (((cocycleTwistedTransport G A ω hω h1l h1r).unitor b).hom.app (SingleObj.star A))
      rw [hunitor, hψ1, inv_one]
    · intro a b c f g
      obtain rfl : a = SingleObj.star Gᵐᵒᵖ := rfl
      obtain rfl : b = SingleObj.star Gᵐᵒᵖ := rfl
      obtain rfl : c = SingleObj.star Gᵐᵒᵖ := rfl
      have heval := cocycleTwisted_anyPresentation_factorSet G A ω hω h1l h1r p
        (singleObjUnop f) (singleObjUnop g)
      have hf : MulOpposite.op (singleObjUnop f) = f := MulOpposite.op_unop f
      have hg : MulOpposite.op (singleObjUnop g) = g := MulOpposite.op_unop g
      change twistedFiberHom G A
          (p.factorSet (a := SingleObj.star Gᵐᵒᵖ) (b := SingleObj.star Gᵐᵒᵖ)
            (c := SingleObj.star Gᵐᵒᵖ) f g).hom = (1 : A)
      rw [← hf, ← hg, heval]
      have hfg := hψ (singleObjUnop f) (singleObjUnop g)
      rw [div_eq_mul_inv] at hfg
      change (ψ (singleObjUnop f))⁻¹ * (singleObjUnop f • (ψ (singleObjUnop g))⁻¹) *
          ω (singleObjUnop f, singleObjUnop g) *
          ((ψ (singleObjUnop f * singleObjUnop g))⁻¹)⁻¹ = 1
      rw [← hfg, smul_inv', inv_inv]
      simp [mul_comm, mul_left_comm, mul_assoc]

/-- **Exact `H²` Obstruction Law:** `ComponentGaugeObstruction ↔ H²(ω) ≠ 0`. -/
theorem cocycleTwisted_obstructed_iff_H2_ne_zero (ω : G × G → A)
    (hω : groupCohomology.IsMulCocycle₂ ω)
    (h1l : ∀ g : G, ω (1, g) = 1) (h1r : ∀ g : G, ω (g, 1) = 1) :
    ComponentGaugeObstruction (cocycleTwistedTransport G A ω hω h1l h1r)
        (cocycleTwistedComponent G A ω hω h1l h1r) ↔
      (⟨ω, hω⟩ : ConnectedFlat.FixedAbelianBandCocycle G A).fixedAbelianBandClass ≠ 0 := by
  rw [cocycleTwisted_obstructed_iff_not_coboundary,
    not_iff_not.mpr
      ((⟨ω, hω⟩ : ConnectedFlat.FixedAbelianBandCocycle G A).fixedAbelianBandClass_eq_zero_iff).symm]

/-- **Exact Global-Selector Obstruction Law:** `¬ Nonempty (CartesianSectionGroupoid _) ↔ H²(ω) ≠ 0`. -/
theorem cocycleTwisted_no_cartesianSection_iff_H2_ne_zero (ω : G × G → A)
    (hω : groupCohomology.IsMulCocycle₂ ω)
    (h1l : ∀ g : G, ω (1, g) = 1) (h1r : ∀ g : G, ω (g, 1) = 1) :
    ¬ Nonempty (CartesianSectionGroupoid (cocycleTwistedTransport G A ω hω h1l h1r)) ↔
      (⟨ω, hω⟩ : ConnectedFlat.FixedAbelianBandCocycle G A).fixedAbelianBandClass ≠ 0 := by
  rw [no_coherentSelector_iff_all_components_obstructed]
  constructor
  · intro hall
    exact (cocycleTwisted_obstructed_iff_H2_ne_zero G A ω hω h1l h1r).1
      (hall (cocycleTwistedComponent G A ω hω h1l h1r))
  · intro hne c
    have hc : c = cocycleTwistedComponent G A ω hω h1l h1r := by
      cases c with
      | mk comp hcomp =>
        congr 1; funext b; cases b
        refine Quotient.inductionOn' (comp (SingleObj.star Gᵐᵒᵖ)) fun x => ?_
        cases x; rfl
    rw [hc]
    exact (cocycleTwisted_obstructed_iff_H2_ne_zero G A ω hω h1l h1r).2 hne

end CocycleTwistedTransport

/-! ### Non-Vacuous Projective `C₂` (`±1`) Inhabitant & 2-Neuron Gated-MLP Witness -/

section ProjectiveC2Inhabitant

open ConnectedFlat.FixedAbelianBandC2Control

private theorem nonsplitFactor_one_left (g : ActingC2) : nonsplitFactor (1, g) = 1 :=
  nonsplitFactor_eq_one_of_not_generatorPair (1, g) fun h => actingGenerator_ne_one h.1.symm

private theorem nonsplitFactor_one_right (g : ActingC2) : nonsplitFactor (g, 1) = 1 :=
  nonsplitFactor_eq_one_of_not_generatorPair (g, 1) fun h => actingGenerator_ne_one h.2.symm

def projectiveC2Transport : NormalizedGroupoidTransport.{0, 0, 0, 0} (SingleObj ActingC2ᵐᵒᵖ) :=
  cocycleTwistedTransport ActingC2 BandC2 nonsplitFactor nonsplitFactor_isCocycle
    nonsplitFactor_one_left nonsplitFactor_one_right

def projectiveC2Component : CompatibleComponent projectiveC2Transport :=
  cocycleTwistedComponent ActingC2 BandC2 nonsplitFactor nonsplitFactor_isCocycle
    nonsplitFactor_one_left nonsplitFactor_one_right

def projectiveC2Presentation : ComponentPresentation projectiveC2Transport projectiveC2Component :=
  cocycleTwistedPresentation ActingC2 BandC2 nonsplitFactor nonsplitFactor_isCocycle
    nonsplitFactor_one_left nonsplitFactor_one_right

def projectiveC2Band : FixedAbelianBand projectiveC2Presentation :=
  cocycleTwistedBand ActingC2 BandC2 nonsplitFactor nonsplitFactor_isCocycle
    nonsplitFactor_one_left nonsplitFactor_one_right

theorem projectiveC2_fiberAut_nontrivial :
    ∃ α : Aut (projectiveC2Presentation.representative (SingleObj.star ActingC2ᵐᵒᵖ)), α ≠ 1 := by
  refine ⟨(singleObjAutEquiv BandC2).symm bandGenerator, fun h => ?_⟩
  have hval : (singleObjAutEquiv BandC2) ((singleObjAutEquiv BandC2).symm bandGenerator) =
      (singleObjAutEquiv BandC2) (1 : Aut (SingleObj.star BandC2)) :=
    congrArg (singleObjAutEquiv BandC2) h
  rw [MulEquiv.apply_symm_apply, map_one] at hval
  exact bandGenerator_ne_one hval

theorem projectiveC2_componentGaugeObstruction :
    ComponentGaugeObstruction projectiveC2Transport projectiveC2Component :=
  (cocycleTwisted_obstructed_iff_not_coboundary ActingC2 BandC2 nonsplitFactor
    nonsplitFactor_isCocycle nonsplitFactor_one_left nonsplitFactor_one_right).2
    nonsplitFactor_not_coboundary

theorem projectiveC2_no_cartesianSection :
    ¬ Nonempty (CartesianSectionGroupoid projectiveC2Transport) :=
  (cocycleTwisted_no_cartesianSection_iff_H2_ne_zero ActingC2 BandC2 nonsplitFactor
    nonsplitFactor_isCocycle nonsplitFactor_one_left nonsplitFactor_one_right).2
    nonsplit_fixedAbelianBandClass_ne_zero

theorem projectiveC2_selectedNerveH2_maps_to_nonsplit :
    selectedNerveH2_mulEquiv_groupCohomologyH2 ActingC2 BandC2
        (fixedAbelianBandClass projectiveC2Band) =
      Multiplicative.ofAdd nonsplitCocycle.fixedAbelianBandClass :=
  cocycleTwistedBand_class_maps_to_H2 ActingC2 BandC2 nonsplitFactor nonsplitFactor_isCocycle
    nonsplitFactor_one_left nonsplitFactor_one_right

theorem projectiveC2_fixedAbelianBandClass_ne_one :
    fixedAbelianBandClass projectiveC2Band ≠ 1 := by
  intro h
  have hmap :
      selectedNerveH2_mulEquiv_groupCohomologyH2 ActingC2 BandC2
          (fixedAbelianBandClass projectiveC2Band) =
        selectedNerveH2_mulEquiv_groupCohomologyH2 ActingC2 BandC2
          (1 : LocalCoefficientH2.SelectedNerveH2 (singleObjBandFunctor ActingC2 BandC2)) :=
    congrArg (selectedNerveH2_mulEquiv_groupCohomologyH2 ActingC2 BandC2) h
  rw [projectiveC2_selectedNerveH2_maps_to_nonsplit, map_one] at hmap
  exact nonsplit_fixedAbelianBandClass_ne_zero (Multiplicative.ofAdd.injective hmap)

def projectiveC2SplitTransport : NormalizedGroupoidTransport.{0, 0, 0, 0} (SingleObj ActingC2ᵐᵒᵖ) :=
  cocycleTwistedTransport ActingC2 BandC2 splitFactor splitFactor_isCocycle
    (fun _ => rfl) (fun _ => rfl)

def projectiveC2SplitComponent : CompatibleComponent projectiveC2SplitTransport :=
  cocycleTwistedComponent ActingC2 BandC2 splitFactor splitFactor_isCocycle
    (fun _ => rfl) (fun _ => rfl)

theorem projectiveC2Split_not_obstructed :
    ¬ ComponentGaugeObstruction projectiveC2SplitTransport projectiveC2SplitComponent := by
  unfold projectiveC2SplitTransport projectiveC2SplitComponent
  rw [cocycleTwisted_obstructed_iff_not_coboundary]
  exact not_not.mpr splitFactor_isCoboundary

theorem projectiveC2Split_nonempty_cartesianSection :
    Nonempty (CartesianSectionGroupoid projectiveC2SplitTransport) := by
  by_contra h
  exact ((cocycleTwisted_no_cartesianSection_iff_H2_ne_zero ActingC2 BandC2 splitFactor
    splitFactor_isCocycle (fun _ => rfl) (fun _ => rfl)).1 h)
    split_fixedAbelianBandClass_eq_zero

private theorem actingC2_eq_one_or_gen (a : ActingC2) : a = 1 ∨ a = actingGenerator := by
  fin_cases a
  · exact Or.inl rfl
  · exact Or.inr rfl

private theorem bandC2_eq_one_or_gen (a : BandC2) : a = 1 ∨ a = bandGenerator := by
  fin_cases a
  · exact Or.inl rfl
  · exact Or.inr rfl

/-- Multiplicative isomorphism identifying `BandC2` with `ℤˣ` (`±1`). -/
def bandC2MulEquivIntUnits : BandC2 ≃* ℤˣ where
  toFun a := if a = 1 then 1 else -1
  invFun u := if u = 1 then 1 else bandGenerator
  left_inv a := by
    rcases bandC2_eq_one_or_gen a with rfl | rfl
    · simp
    · simp [bandGenerator_ne_one]
  right_inv u := by
    rcases Int.units_eq_one_or u with rfl | rfl
    · simp
    · simp [bandGenerator_ne_one]
  map_mul' a b := by
    rcases bandC2_eq_one_or_gen a with rfl | rfl <;>
      rcases bandC2_eq_one_or_gen b with rfl | rfl
    · simp
    · simp [bandGenerator_ne_one]
    · simp [bandGenerator_ne_one]
    · simp [bandGenerator_ne_one, band_mul_self]

/-- Projective signed-swap operator `(v₀, v₁) ↦ (-v₁, v₀)` whose square is `-I₂`. -/
def signedSwap2 {V : Type*} [Neg V] (v : Fin 2 → V) : Fin 2 → V :=
  ![-v 1, v 0]

theorem signedSwap2_sq {V : Type*} [AddGroup V] (v : Fin 2 → V) :
    signedSwap2 (signedSwap2 v) = fun j => -(v j) := by
  funext j; fin_cases j <;> simp [signedSwap2]

theorem signedSwap2_projective_cocycle {V : Type*} [AddCommGroup V] [Module ℝ V]
    (a b : ActingC2) (v : Fin 2 → V) :
    let lift : ActingC2 → (Fin 2 → V) → (Fin 2 → V) :=
      fun x => if x = actingGenerator then signedSwap2 else id
    lift a (lift b v) =
      fun j => (((bandC2MulEquivIntUnits (nonsplitFactor (a, b)) : ℤ) : ℝ) • lift (a * b) v j) := by
  intro lift
  have hneq : (1 : ActingC2) ≠ actingGenerator := actingGenerator_ne_one.symm
  rcases actingC2_eq_one_or_gen a with rfl | rfl <;>
    rcases actingC2_eq_one_or_gen b with rfl | rfl
  · funext j; simp [lift, hneq, nonsplitFactor, bandC2MulEquivIntUnits]
  · funext j; simp [lift, hneq, nonsplitFactor, bandC2MulEquivIntUnits]
  · funext j; simp [lift, hneq, nonsplitFactor, bandC2MulEquivIntUnits]
  · have hband : bandC2MulEquivIntUnits (nonsplitFactor (actingGenerator, actingGenerator)) = -1 := by
      simp [nonsplitFactor, bandC2MulEquivIntUnits, bandGenerator_ne_one]
    dsimp only [lift]
    rw [actingGenerator_mul_self, if_neg hneq, hband]
    simp [signedSwap2_sq]

/-- Single gated linear unit neuron write `(act ⟨w, x⟩ * ⟨u, x⟩) • d`. -/
def gluWrite {U D : Type*} [NormedAddCommGroup U] [InnerProductSpace ℝ U]
    [NormedAddCommGroup D] [NormedSpace ℝ D]
    (act : ℝ → ℝ) (w u : U) (d : D) (x : U) : D :=
  (act (inner ℝ w x) * inner ℝ u x) • d

/-- **2-Neuron Gated-MLP Invariance under the Projective Signed-Swap Lift `signedSwap2`:**
On any gate-matched 2-neuron gated MLP, transforming `(u, d) ↦ (signedSwap2 u, signedSwap2 d)`
leaves the functional write identically invariant while its square is the global `-1` sign flip. -/
theorem signedSwap2_gluWrite_invariant {U D : Type*}
    [NormedAddCommGroup U] [InnerProductSpace ℝ U]
    [NormedAddCommGroup D] [NormedSpace ℝ D]
    (act : ℝ → ℝ) (w0 : U) (u : Fin 2 → U) (d : Fin 2 → D) (x : U) :
    ∑ j : Fin 2, gluWrite act w0 (signedSwap2 u j) (signedSwap2 d j) x =
      ∑ j : Fin 2, gluWrite act w0 (u j) (d j) x := by
  rw [Fin.sum_univ_two, Fin.sum_univ_two]
  simp only [signedSwap2, Matrix.cons_val_zero, Matrix.cons_val_one,
    gluWrite, inner_neg_left, mul_neg, neg_smul, smul_neg, neg_neg]
  rw [add_comm]

end ProjectiveC2Inhabitant

end

end SelectedNerveAndCocycleTwistedObstruction

/-! ## Part VI: Functorial `Transducer → DeterministicSystem` Behavioral-Quotient Embedding -/

section TransducerCrystallizationEmbedding

universe uDoctrine uObservation uState uState' uS u

/-- Deterministic event transducer: successor, event output, and immediate state observation. -/
structure Transducer (S : Type uS) (E O P : Type u) where
  step : S → E → S
  out : S → E → O
  obs : S → P

namespace Transducer

def trace {S : Type uS} {E O P : Type u} (M : Transducer S E O P) :
    S → List E → List (O × P)
  | _, [] => []
  | s, e :: w => (M.out s e, M.obs (M.step s e)) :: M.trace (M.step s e) w

def fullTrace {S : Type uS} {E O P : Type u} (M : Transducer S E O P) (s : S) (w : List E) :
    P × List (O × P) :=
  (M.obs s, M.trace s w)

@[simp] theorem trace_nil {S : Type uS} {E O P : Type u} (M : Transducer S E O P) (s : S) :
    M.trace s [] = [] := rfl

@[simp] theorem trace_cons {S : Type uS} {E O P : Type u} (M : Transducer S E O P)
    (s : S) (e : E) (w : List E) :
    M.trace s (e :: w) = (M.out s e, M.obs (M.step s e)) :: M.trace (M.step s e) w := rfl

end Transducer

/-- Typed outcome doctrine for deterministic transition systems. -/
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

inductive Outcome (D : OutcomeDoctrine.{uDoctrine}) (X : D.Color → Type uState)
    {c : D.Color} (a : D.Generator c) : Type (max uDoctrine uState) where
  | live (tag : D.LiveTag a) (label : D.LiveLabel a tag) (next : X (D.target a tag))
  | nonlive (tag : D.NonliveTag a) (payload : D.NonlivePayload a tag)
  | excluded (witness : D.hasExclusion a = true)

namespace Outcome

def map {D : OutcomeDoctrine.{uDoctrine}} {X : D.Color → Type uState} {Y : D.Color → Type uState'}
    {c : D.Color} {a : D.Generator c} (f : (d : D.Color) → X d → Y d) :
    D.Outcome X a → D.Outcome Y a
  | .live tag label next => .live tag label (f _ next)
  | .nonlive tag payload => .nonlive tag payload
  | .excluded witness => .excluded witness

inductive Rel {D : OutcomeDoctrine.{uDoctrine}} {X : D.Color → Type uState} {Y : D.Color → Type uState'}
    {c : D.Color} {a : D.Generator c} (R : (d : D.Color) → X d → Y d → Prop) :
    D.Outcome X a → D.Outcome Y a → Prop where
  | live (tag : D.LiveTag a) (label : D.LiveLabel a tag)
      {x : X (D.target a tag)} {y : Y (D.target a tag)} (related : R _ x y) :
      Rel R (.live tag label x) (.live tag label y)
  | nonlive (tag : D.NonliveTag a) (payload : D.NonlivePayload a tag) :
      Rel R (.nonlive tag payload) (.nonlive tag payload)
  | excluded (left right : D.hasExclusion a = true) :
      Rel R (.excluded left) (.excluded right)

theorem Rel.refl {D : OutcomeDoctrine.{uDoctrine}} {X : D.Color → Type uState}
    {c : D.Color} {a : D.Generator c} {R : (d : D.Color) → X d → X d → Prop}
    (hrefl : ∀ d x, R d x x) (u : D.Outcome X a) : Rel R u u := by
  cases u with
  | live tag label next => exact .live tag label (hrefl _ next)
  | nonlive tag payload => exact .nonlive tag payload
  | excluded w => exact .excluded w w

theorem Rel.symm {D : OutcomeDoctrine.{uDoctrine}} {X : D.Color → Type uState}
    {c : D.Color} {a : D.Generator c} {R : (d : D.Color) → X d → X d → Prop}
    (hsymm : ∀ d x y, R d x y → R d y x) {u v : D.Outcome X a} : Rel R u v → Rel R v u
  | .live tag label h => .live tag label (hsymm _ _ _ h)
  | .nonlive tag payload => .nonlive tag payload
  | .excluded l r => .excluded r l

theorem Rel.trans {D : OutcomeDoctrine.{uDoctrine}} {X : D.Color → Type uState}
    {c : D.Color} {a : D.Generator c} {R : (d : D.Color) → X d → X d → Prop}
    (htrans : ∀ d x y z, R d x y → R d y z → R d x z) {u v w : D.Outcome X a} :
    Rel R u v → Rel R v w → Rel R u w
  | .live tag label h1, .live _ _ h2 => .live tag label (htrans _ _ _ _ h1 h2)
  | .nonlive tag payload, .nonlive _ _ => .nonlive tag payload
  | .excluded l _, .excluded _ r => .excluded l r

end Outcome
end OutcomeDoctrine

structure GeneratorRoster (D : OutcomeDoctrine.{uDoctrine}) where
  Admitted : {c : D.Color} → D.Generator c → Prop

abbrev GeneratorRoster.Generator {D : OutcomeDoctrine.{uDoctrine}} (G : GeneratorRoster D)
    (c : D.Color) := {a : D.Generator c // G.Admitted a}

structure ObservationDoctrine (D : OutcomeDoctrine.{uDoctrine}) where
  Name : D.Color → Type uObservation
  Value : {c : D.Color} → Name c → Type uObservation

structure DeterministicSystem (D : OutcomeDoctrine.{uDoctrine}) (G : GeneratorRoster D)
    (O : ObservationDoctrine.{uDoctrine, uObservation} D) where
  State : D.Color → Type uState
  observe : {c : D.Color} → (i : O.Name c) → State c → O.Value i
  evaluate : {c : D.Color} → (a : G.Generator c) → State c → D.Outcome State a.1

namespace DeterministicSystem

structure Hom {D : OutcomeDoctrine} {G : GeneratorRoster D} {O : ObservationDoctrine D}
    (X Y : DeterministicSystem D G O) where
  toState : (c : D.Color) → X.State c → Y.State c
  observe_naturality : ∀ {c : D.Color} (i : O.Name c) (x : X.State c),
    Y.observe i (toState c x) = X.observe i x
  evaluate_naturality : ∀ {c : D.Color} (a : G.Generator c) (x : X.State c),
    OutcomeDoctrine.Outcome.map toState (X.evaluate a x) = Y.evaluate a (toState c x)

theorem Hom.ext {D : OutcomeDoctrine} {G : GeneratorRoster D} {O : ObservationDoctrine D}
    {X Y : DeterministicSystem D G O} {f g : Hom X Y}
    (h : ∀ c x, f.toState c x = g.toState c x) : f = g := by
  cases f with | mk f _ _ =>
  cases g with | mk g _ _ =>
  have hfg : f = g := funext fun c => funext (h c)
  cases hfg; rfl

def Hom.id {D : OutcomeDoctrine} {G : GeneratorRoster D} {O : ObservationDoctrine D}
    (X : DeterministicSystem D G O) : Hom X X where
  toState := fun _ x => x
  observe_naturality := fun _ _ => rfl
  evaluate_naturality := fun a x => by cases X.evaluate a x <;> rfl

def Hom.comp {D : OutcomeDoctrine} {G : GeneratorRoster D} {O : ObservationDoctrine D}
    {X Y Z : DeterministicSystem D G O} (g : Hom Y Z) (f : Hom X Y) : Hom X Z where
  toState := fun c x => g.toState c (f.toState c x)
  observe_naturality := fun i x => (g.observe_naturality i _).trans (f.observe_naturality i x)
  evaluate_naturality := fun a x => by
    have hcomp : OutcomeDoctrine.Outcome.map (fun c x => g.toState c (f.toState c x)) (X.evaluate a x) =
        OutcomeDoctrine.Outcome.map g.toState (OutcomeDoctrine.Outcome.map f.toState (X.evaluate a x)) := by
      cases X.evaluate a x <;> rfl
    rw [hcomp, f.evaluate_naturality, g.evaluate_naturality]

def PresentEquivalent {D : OutcomeDoctrine} {G : GeneratorRoster D} {O : ObservationDoctrine D}
    (X : DeterministicSystem D G O) (c : D.Color) (x y : X.State c) : Prop :=
  ∀ i : O.Name c, X.observe i x = X.observe i y

def DepthRelation {D : OutcomeDoctrine} {G : GeneratorRoster D} {O : ObservationDoctrine D}
    (X : DeterministicSystem D G O) : Nat → (c : D.Color) → X.State c → X.State c → Prop
  | 0, c, x, y => PresentEquivalent X c x y
  | Nat.succ n, c, x, y =>
      PresentEquivalent X c x y ∧
        ∀ a : G.Generator c, OutcomeDoctrine.Outcome.Rel (DepthRelation X n) (X.evaluate a x) (X.evaluate a y)

def FutureEquivalent {D : OutcomeDoctrine} {G : GeneratorRoster D} {O : ObservationDoctrine D}
    (X : DeterministicSystem D G O) (c : D.Color) (x y : X.State c) : Prop :=
  ∀ n, DepthRelation X n c x y

private theorem depthRelation_equiv {D : OutcomeDoctrine} {G : GeneratorRoster D} {O : ObservationDoctrine D}
    (X : DeterministicSystem D G O) (n : Nat) :
    (∀ c x, DepthRelation X n c x x) ∧
    (∀ c x y, DepthRelation X n c x y → DepthRelation X n c y x) ∧
    (∀ c x y z, DepthRelation X n c x y → DepthRelation X n c y z → DepthRelation X n c x z) := by
  induction n with
  | zero =>
    exact ⟨fun _ _ _ => rfl, fun _ _ _ h i => (h i).symm, fun _ _ _ _ h1 h2 i => (h1 i).trans (h2 i)⟩
  | succ n ih =>
    refine ⟨fun c x => ⟨fun _ => rfl, fun a => OutcomeDoctrine.Outcome.Rel.refl ih.1 _⟩,
      fun c x y h => ⟨fun i => (h.1 i).symm, fun a => OutcomeDoctrine.Outcome.Rel.symm ih.2.1 (h.2 a)⟩,
      fun c x y z h1 h2 => ⟨fun i => (h1.1 i).trans (h2.1 i),
        fun a => OutcomeDoctrine.Outcome.Rel.trans ih.2.2 (h1.2 a) (h2.2 a)⟩⟩

def futureSetoid {D : OutcomeDoctrine} {G : GeneratorRoster D} {O : ObservationDoctrine D}
    (X : DeterministicSystem D G O) (c : D.Color) : Setoid (X.State c) where
  r := FutureEquivalent X c
  iseqv :=
    { refl := fun x n => (depthRelation_equiv X n).1 c x
      symm := fun h n => (depthRelation_equiv X n).2.1 c _ _ (h n)
      trans := fun h1 h2 n => (depthRelation_equiv X n).2.2 c _ _ _ (h1 n) (h2 n) }

/-- Behavioral quotient state space `X_c / FutureEquivalent`. -/
def CrystalState {D : OutcomeDoctrine} {G : GeneratorRoster D} {O : ObservationDoctrine D}
    (X : DeterministicSystem D G O) (c : D.Color) : Type _ :=
  Quotient (futureSetoid X c)

def crystalQuotient {D : OutcomeDoctrine} {G : GeneratorRoster D} {O : ObservationDoctrine D}
    (X : DeterministicSystem D G O) (c : D.Color) : X.State c → CrystalState X c :=
  Quotient.mk (futureSetoid X c)

theorem crystalQuotient_eq_iff {D : OutcomeDoctrine} {G : GeneratorRoster D} {O : ObservationDoctrine D}
    (X : DeterministicSystem D G O) (c : D.Color) (x y : X.State c) :
    crystalQuotient X c x = crystalQuotient X c y ↔ FutureEquivalent X c x y :=
  ⟨Quotient.exact, fun hxy => Quotient.sound hxy⟩

end DeterministicSystem

/-- Single-color outcome doctrine for deterministic event transducers. -/
def transducerDoctrine (E O : Type u) : OutcomeDoctrine.{u} where
  Color := PUnit.{u + 1}
  Generator := fun _ => E
  LiveTag := fun _ => PUnit.{u + 1}
  target := fun _ _ => PUnit.unit
  LiveLabel := fun _ _ => O
  NonliveTag := fun _ => PEmpty.{u + 1}
  NonlivePayload := fun _ t => PEmpty.elim t
  hasExclusion := fun _ => false

def transducerRoster (E O : Type u) : GeneratorRoster (transducerDoctrine E O) where
  Admitted := fun _ => True

def transducerObsDoctrine (E O P : Type u) :
    ObservationDoctrine.{u, u} (transducerDoctrine E O) where
  Name := fun _ => PUnit.{u + 1}
  Value := fun _ => P

/-- Functorial object map embedding any event transducer into `DeterministicSystem`. -/
def ofTransducer {S : Type uS} {E O P : Type u} (M : Transducer S E O P) :
    DeterministicSystem
      (transducerDoctrine E O) (transducerRoster E O) (transducerObsDoctrine E O P) where
  State := fun _ => S
  observe := fun _ s => M.obs s
  evaluate := fun {_} a s =>
    OutcomeDoctrine.Outcome.live PUnit.unit (M.out s a.1) (M.step s a.1)

/-- Functorial morphism map lifting transducer projections to `DeterministicSystem.Hom`. -/
def ofTransducerHom {S₁ S₂ : Type uS} {E O P : Type u}
    {M₁ : Transducer S₁ E O P} {M₂ : Transducer S₂ E O P}
    (π : S₁ → S₂)
    (hstep : ∀ s e, π (M₁.step s e) = M₂.step (π s) e)
    (hout : ∀ s e, M₁.out s e = M₂.out (π s) e)
    (hobs : ∀ s, M₁.obs s = M₂.obs (π s)) :
    DeterministicSystem.Hom (ofTransducer M₁) (ofTransducer M₂) where
  toState := fun _ s => π s
  observe_naturality := fun _ s => (hobs s).symm
  evaluate_naturality := fun {_} a s => by
    change OutcomeDoctrine.Outcome.live
        (D := transducerDoctrine E O) (X := (ofTransducer M₂).State) (a := a.1)
        PUnit.unit (M₁.out s a.1) (π (M₁.step s a.1)) =
      OutcomeDoctrine.Outcome.live
        (D := transducerDoctrine E O) (X := (ofTransducer M₂).State) (a := a.1)
        PUnit.unit (M₂.out (π s) a.1) (M₂.step (π s) a.1)
    rw [hout s a.1, hstep s a.1]

theorem ofTransducerHom_id {S : Type uS} {E O P : Type u} (M : Transducer S E O P) :
    ofTransducerHom (M₁ := M) (M₂ := M) id (fun _ _ => rfl) (fun _ _ => rfl) (fun _ => rfl) =
      DeterministicSystem.Hom.id (ofTransducer M) :=
  DeterministicSystem.Hom.ext fun _ _ => rfl

theorem ofTransducerHom_comp {S₁ S₂ S₃ : Type uS} {E O P : Type u}
    {M₁ : Transducer S₁ E O P} {M₂ : Transducer S₂ E O P} {M₃ : Transducer S₃ E O P}
    (π₁ : S₁ → S₂) (π₂ : S₂ → S₃)
    (hstep₁ : ∀ s e, π₁ (M₁.step s e) = M₂.step (π₁ s) e)
    (hout₁ : ∀ s e, M₁.out s e = M₂.out (π₁ s) e)
    (hobs₁ : ∀ s, M₁.obs s = M₂.obs (π₁ s))
    (hstep₂ : ∀ s e, π₂ (M₂.step s e) = M₃.step (π₂ s) e)
    (hout₂ : ∀ s e, M₂.out s e = M₃.out (π₂ s) e)
    (hobs₂ : ∀ s, M₂.obs s = M₃.obs (π₂ s)) :
    ofTransducerHom (M₁ := M₁) (M₂ := M₃) (π₂ ∘ π₁)
        (fun s e => by simp only [Function.comp_apply, hstep₁, hstep₂])
        (fun s e => (hout₁ s e).trans (hout₂ (π₁ s) e))
        (fun s => (hobs₁ s).trans (hobs₂ (π₁ s))) =
      DeterministicSystem.Hom.comp
        (ofTransducerHom (M₁ := M₂) (M₂ := M₃) π₂ hstep₂ hout₂ hobs₂)
        (ofTransducerHom (M₁ := M₁) (M₂ := M₂) π₁ hstep₁ hout₁ hobs₁) :=
  DeterministicSystem.Hom.ext fun _ _ => rfl

private theorem outcomeRel_transducer_iff {S : Type uS} {E O : Type u}
    (R : (c : (transducerDoctrine E O).Color) → (fun _ => S) c → (fun _ => S) c → Prop)
    (e : E) (o₁ o₂ : O) (s₁ s₂ : S) :
    OutcomeDoctrine.Outcome.Rel (D := transducerDoctrine E O) (c := PUnit.unit) (a := e) R
        (OutcomeDoctrine.Outcome.live (D := transducerDoctrine E O) (X := fun _ => S)
          (c := PUnit.unit) (a := e) PUnit.unit o₁ s₁)
        (OutcomeDoctrine.Outcome.live (D := transducerDoctrine E O) (X := fun _ => S)
          (c := PUnit.unit) (a := e) PUnit.unit o₂ s₂) ↔
      o₁ = o₂ ∧ R PUnit.unit s₁ s₂ := by
  constructor
  · intro h; cases h with | live _ _ hrel => exact ⟨rfl, hrel⟩
  · rintro ⟨rfl, hrel⟩
    exact OutcomeDoctrine.Outcome.Rel.live (D := transducerDoctrine E O)
      (c := PUnit.unit) (a := e) PUnit.unit o₁ hrel

/-- **Exact depth-by-depth bridge between `DepthRelation` and bounded `Transducer.fullTrace`.** -/
theorem transducer_depthRelation_iff_bounded_fullTrace {S : Type uS} {E O P : Type u}
    (M : Transducer S E O P) (n : Nat) (s₁ s₂ : S) :
    DeterministicSystem.DepthRelation (ofTransducer M) n PUnit.unit s₁ s₂ ↔
      ∀ w : List E, w.length ≤ n → M.fullTrace s₁ w = M.fullTrace s₂ w := by
  induction n generalizing s₁ s₂ with
  | zero =>
    constructor
    · intro h w hw
      cases w with
      | nil => exact Prod.ext (h PUnit.unit) rfl
      | cons e w => simp at hw
    · intro h _; exact congrArg Prod.fst (h [] (Nat.le_refl 0))
  | succ n ih =>
    constructor
    · intro h w hw
      have hobs : M.obs s₁ = M.obs s₂ := h.1 PUnit.unit
      cases w with
      | nil => exact Prod.ext hobs rfl
      | cons e w =>
        have hw' : w.length ≤ n := Nat.le_of_succ_le_succ hw
        have hstep := (outcomeRel_transducer_iff _ e _ _ _ _).1 (h.2 ⟨e, trivial⟩)
        have htail := (ih (M.step s₁ e) (M.step s₂ e)).1 hstep.2 w hw'
        have hobs_next : M.obs (M.step s₁ e) = M.obs (M.step s₂ e) := congrArg Prod.fst htail
        have htr_next : M.trace (M.step s₁ e) w = M.trace (M.step s₂ e) w := congrArg Prod.snd htail
        simp only [Transducer.fullTrace, Transducer.trace_cons, hobs, hstep.1, hobs_next, htr_next]
    · intro h
      refine ⟨fun _ => congrArg Prod.fst (h [] (Nat.zero_le _)), fun a => ?_⟩
      refine (outcomeRel_transducer_iff _ a.1 _ _ _ _).2 ⟨?_, ?_⟩
      · have h1 := congrArg Prod.snd (h [a.1] (Nat.succ_le_succ (Nat.zero_le _)))
        simp only [Transducer.fullTrace, Transducer.trace_cons, Transducer.trace_nil] at h1
        exact congrArg Prod.fst (List.cons.inj h1).1
      · refine (ih (M.step s₁ a.1) (M.step s₂ a.1)).2 fun w hw => ?_
        have hcw := congrArg Prod.snd (h (a.1 :: w) (Nat.succ_le_succ hw))
        simp only [Transducer.fullTrace, Transducer.trace_cons] at hcw
        have hpair := List.cons.inj hcw
        exact Prod.ext (congrArg Prod.snd hpair.1) hpair.2

/-- **Exact complete-future bridge:** `FutureEquivalent` is all-word `Transducer.fullTrace` equality. -/
theorem transducer_futureEquivalent_iff_fullTrace {S : Type uS} {E O P : Type u}
    (M : Transducer S E O P) (s₁ s₂ : S) :
    DeterministicSystem.FutureEquivalent (ofTransducer M) PUnit.unit s₁ s₂ ↔
      ∀ w : List E, M.fullTrace s₁ w = M.fullTrace s₂ w := by
  constructor
  · intro h w
    exact (transducer_depthRelation_iff_bounded_fullTrace M w.length s₁ s₂).1
      (h w.length) w (Nat.le_refl _)
  · intro h n
    exact (transducer_depthRelation_iff_bounded_fullTrace M n s₁ s₂).2 fun w _ => h w

/-- **Exact `CrystalState` quotient law for any event transducer.** -/
theorem transducer_crystalQuotient_eq_iff_fullTrace {S : Type uS} {E O P : Type u}
    (M : Transducer S E O P) (s₁ s₂ : S) :
    DeterministicSystem.crystalQuotient (ofTransducer M) PUnit.unit s₁ =
        DeterministicSystem.crystalQuotient (ofTransducer M) PUnit.unit s₂ ↔
      ∀ w : List E, M.fullTrace s₁ w = M.fullTrace s₂ w :=
  (DeterministicSystem.crystalQuotient_eq_iff (ofTransducer M) PUnit.unit s₁ s₂).trans
    (transducer_futureEquivalent_iff_fullTrace M s₁ s₂)

theorem transducer_depth1_iff_out_eq {S : Type uS} {E O : Type}
    (M : Transducer S E O Unit) (s₁ s₂ : S) :
    DeterministicSystem.DepthRelation (ofTransducer M) 1 PUnit.unit s₁ s₂ ↔
      ∀ e : E, M.out s₁ e = M.out s₂ e := by
  constructor
  · intro h e
    exact ((outcomeRel_transducer_iff _ e _ _ _ _).1 (h.2 ⟨e, trivial⟩)).1
  · intro h
    refine ⟨fun _ => Unit.ext _ _, fun a => ?_⟩
    exact (outcomeRel_transducer_iff _ a.1 _ _ _ _).2 ⟨h a.1, fun _ => Unit.ext _ _⟩

/-- Induced coordinate map on `CrystalState` from any complete `fullTrace` invariant `φ`. -/
def crystalCoordinateMap {S : Type uS} {E O P : Type u} {C : Type*}
    (M : Transducer S E O P) (φ : S → C)
    (hφ : ∀ s₁ s₂, (∀ w, M.fullTrace s₁ w = M.fullTrace s₂ w) ↔ φ s₁ = φ s₂) :
    DeterministicSystem.CrystalState (ofTransducer M) PUnit.unit → C :=
  Quotient.lift φ fun s₁ s₂ hfe =>
    (hφ s₁ s₂).1 ((transducer_futureEquivalent_iff_fullTrace M s₁ s₂).1 hfe)

@[simp]
theorem crystalCoordinateMap_mk {S : Type uS} {E O P : Type u} {C : Type*}
    (M : Transducer S E O P) (φ : S → C)
    (hφ : ∀ s₁ s₂, (∀ w, M.fullTrace s₁ w = M.fullTrace s₂ w) ↔ φ s₁ = φ s₂) (s : S) :
    crystalCoordinateMap M φ hφ
      (DeterministicSystem.crystalQuotient (ofTransducer M) PUnit.unit s) = φ s := rfl

theorem crystalCoordinateMap_injective {S : Type uS} {E O P : Type u} {C : Type*}
    (M : Transducer S E O P) (φ : S → C)
    (hφ : ∀ s₁ s₂, (∀ w, M.fullTrace s₁ w = M.fullTrace s₂ w) ↔ φ s₁ = φ s₂) :
    Function.Injective (crystalCoordinateMap M φ hφ) := by
  intro q₁ q₂ hq
  refine Quotient.inductionOn₂ q₁ q₂ (fun s₁ s₂ h => ?_) hq
  apply (transducer_crystalQuotient_eq_iff_fullTrace M s₁ s₂).2
  exact (hφ s₁ s₂).2 h

end TransducerCrystallizationEmbedding

end StandaloneProofs.SheafDescentAndTopology.CyclicCarryCohomologySheafCSPAndTseitinBlindness
