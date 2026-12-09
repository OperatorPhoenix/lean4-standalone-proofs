import Mathlib

/-!
# Berlekamp–Graver Eventown, Disjunctive Monotone Cap Covers & Minsky–Papert Walsh–Fourier Walls

A self-contained Lean 4 formalization unifying extremal combinatorics over `𝔽₂`, projected
disjunctive monotone cap-system lower bounds, and unbounded-weight Boolean threshold-degree walls:

1. **Berlekamp–Graver Eventown Theorem over `𝔽₂`:**
   Every family `F` of subsets of `Fin n` whose pairwise intersections (including self-intersections)
   all have even cardinality spans a self-orthogonal subspace under the standard dot product on
   `(Fin n → ZMod 2)`, forcing `F.card ≤ 2 ^ (n / 2)` (`eventown_card_le`). Excluding `∅` tightens
   the ceiling to `F.card + 1 ≤ 2 ^ (n / 2)` (`nonzero_eventown_capacity`), and paired coordinates
   attain `2 ^ m` on `2m` bits (`paired_even_family_attains`).
2. **Disjunctive Monotone Cap-System Cover Lower Bounds:**
   Every projected monotone cap branch is closed under coordinatewise intersection
   (`projected_inter`), so covering even-parity supports on `m + 1` visible bits requires at least
   `2 ^ (m / 2)` branches (`parity_projected_cover_lower_bound`) and satisfies the tighter nonzero
   capacity bound `2 ^ m - 1 ≤ d * (2 ^ ((m + 1) / 2) - 1)` (`parity_nonzero_cover_bound`), even
   with arbitrary branch-specific hidden integer ranks and coordinate selectors. Exact fixed Hamming
   weight `t` forces at most one accepted support per branch, yielding the sharp `n.choose t ≤ d`
   lower bound (`fixedWeight_projected_cover_lower_bound`) attained by singleton boxes
   (`fixedWeight_singleton_boxes_attain`).
3. **Walsh–Fourier Basis & Exact Parseval Identity:**
   For characters `χ_S(x) = ∏_{i ∈ S} (-1)^{x_i}` on `BoolCube n := Fin n → Fin 2`, bit-flip
   involution yields exact orthogonality (`walshChar_orthogonality`) and Parseval's identity
   (`walshChar_parseval`).
4. **Minsky–Papert Unbounded-Weight Threshold-Degree Wall & Exact `L²` Floor:**
   Every multilinear polynomial of degree `< n` (`c Finset.univ = 0`) is orthogonal to `PARITY_n`
   (`low_degree_orthogonal_to_parity`), cannot strictly sign-represent `PARITY_n` with arbitrarily
   large real weights (`minsky_papert_parity_unbounded_weight_degree_wall`), collapses identically
   to `0` under weak sign agreement (`minsky_papert_parity_weak_sign_wall`), and satisfies the exact
   `L²` error decomposition `∑ x, (χ_univ(x) - P(x))² = 2^n + 2^n ∑ S, c_S² ≥ 2^n`
   (`low_degree_parity_exact_l2_identity`, `low_degree_parity_l2_floor`).
5. **Univariate Polynomial Sign-Alternation Degree Lower Bound:**
   Root factorization (`finset_roots_card_le_natDegree`) combined with the Intermediate Value Theorem
   proves that any nonzero real polynomial strictly alternating sign across `k` consecutive intervals
   has `k ≤ P.natDegree` (`polynomial_sign_alternations_degree_lower_bound`), providing the
   univariate symmetrization core for symmetric Boolean threshold gates.

## Contents

1. **Section 1 — Self-Contained Preliminaries:**
   - Monotone cap-system primitives (`MonotoneEdge`, `LeVec`, `Satisfies`, `SatisfiesAll`,
     `Feasible`, `feasible_inf_sup`).
   - Boolean hypercube primitives (`BoolCube`, `card_boolCube`, `flipCoord`).
2. **Section 2 — Eventown & Disjunctive Monotone Cap Covers:**
   - `eventown_card_le`, `nonzero_eventown_capacity`, `Projected`, `projected_inter`.
   - `parity_projected_cover_lower_bound`, `parity_nonzero_cover_bound`,
     `fixedWeight_projected_cover_lower_bound`.
   - `paired_even_family_attains`, `fixedWeight_singleton_boxes_attain`.
3. **Section 3 — Walsh–Fourier Characters & Exact Orthogonality:**
   - `walshChar`, `walshChar_empty`, `walshChar_sq`, `walshChar_orthogonality`,
     `walshChar_parseval`.
4. **Section 4 — Minsky–Papert Unbounded-Weight Threshold-Degree Wall & `L²` Floor:**
   - `low_degree_orthogonal_to_parity`, `minsky_papert_parity_unbounded_weight_degree_wall`,
     `minsky_papert_parity_weak_sign_wall`, `low_degree_parity_exact_l2_identity`,
     `low_degree_parity_l2_floor`.
5. **Section 5 — Univariate Polynomial Sign-Alternation Degree Lower Bound:**
   - `finset_roots_card_le_natDegree`, `polynomial_sign_alternations_degree_lower_bound`.

## Prior Art & Attribution

- **Provenance Badge:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`.
- **Verified Literature Citations:**
  - **Elwyn R. Berlekamp**, "On subsets with intersections of even cardinality," *Canadian
    Mathematical Bulletin* 12(4):471–474, 1969; **Jack E. Graver**, "Boolean designs and
    self-dual matroids," *Linear Algebra and its Applications* 10(2):111–128, 1975 (classical
    Eventown upper bound `|F| ≤ 2^{⌊n/2⌋}` via self-orthogonal binary subspaces over `𝔽₂`).
  - **László Babai & Péter Frankl**, *Linear Algebra Methods in Combinatorics*, University of
    Chicago preliminary version, 1992 (linear-algebraic Eventown proofs and extremal families).
  - **Marvin Minsky & Seymour Papert**, *Perceptrons: An Introduction to Computational Geometry*,
    MIT Press, 1969 (unbounded-weight threshold-degree lower bound for `PARITY_n` and univariate
    symmetrization root-counting core).
  - **Noam Nisan & Mario Szegedy**, "On the degree of Boolean functions as real polynomials,"
    *Computational Complexity* 4(4):301–313, 1994; **Ryan O'Donnell**, *Analysis of Boolean
    Functions*, Cambridge University Press, 2014 (Walsh–Fourier orthogonality, Parseval identity,
    and polynomial degree bounds on `{0, 1}^n`).
- **Exact Contribution Beyond Literature:**
  - Mechanizes the Berlekamp–Graver Eventown theorem directly from Mathlib's nondegenerate
    bilinear-form orthogonal-complement rank identity over `ZMod 2`, and applies it to projected
    disjunctive monotone integer-rank cap systems with arbitrary hidden auxiliary channels
    (`parity_projected_cover_lower_bound`, `parity_nonzero_cover_bound`,
    `fixedWeight_projected_cover_lower_bound`) alongside sharp attainment witnesses.
  - Pairs the exact Walsh–Fourier Parseval identity and unbounded-weight Minsky–Papert parity wall
    (including weak-sign zero collapse and the exact `2^n + 2^n ∑ c_S²` `L²` decomposition) with
    the IVT-based univariate sign-alternation root-counting theorem in one standalone module.

## Scope & Non-Claims

- Pure theoretical / structural result (no empirical model checkpoint run).
- `eventown_card_le` requires self-intersections `a ∩ a = a` to have even cardinality (classical
  Eventown, not Oddtown).
- The disjunctive monotone cap-cover bounds apply to branches whose feasible integer vectors are
  closed under coordinatewise minimum (`x ⊓ y`) and project to `{0, 1}` on visible coordinates;
  arbitrary non-monotone or general integer-linear disjunctive programs are outside this scope.
- `minsky_papert_parity_unbounded_weight_degree_wall` certifies the degree-`< n` polynomial
  threshold-gate wall for `PARITY_n` on `{0, 1}^n` without weight bounds; it does not assert
  lower bounds for multi-layer circuits or autoregressive chain-of-thought architectures.
-/

set_option autoImplicit false

namespace StandaloneProofs.CrossFieldBridges.EventownDisjunctiveCapCoversAndBooleanFourierWalls

open scoped BigOperators
open Finset

/-! ## Section 1: Self-Contained Preliminaries -/

section Preliminaries

/-- A directed monotone upper-bound constraint `r dst ≤ cap (r src)` on `n` ordered rank channels. -/
structure MonotoneEdge (n : ℕ) where
  src : Fin n
  dst : Fin n
  cap : ℤ → ℤ
  mono : Monotone cap

/-- Pointwise order `a ≤ b` on rank vectors `Fin n → ℤ`. -/
def LeVec {n : ℕ} (a b : Fin n → ℤ) : Prop :=
  ∀ i : Fin n, a i ≤ b i

/-- A rank vector `r` satisfies edge `e` iff `r e.dst ≤ e.cap (r e.src)`. -/
def Satisfies {n : ℕ} (e : MonotoneEdge n) (r : Fin n → ℤ) : Prop :=
  r e.dst ≤ e.cap (r e.src)

/-- A rank vector `r` satisfies every edge in list `E`. -/
def SatisfiesAll {n : ℕ} (E : List (MonotoneEdge n)) (r : Fin n → ℤ) : Prop :=
  ∀ e ∈ E, Satisfies e r

/-- Feasibility inside the axis-aligned integer rank box `[lo, hi]`. -/
def Feasible {n : ℕ} (E : List (MonotoneEdge n)) (lo hi r : Fin n → ℤ) : Prop :=
  LeVec lo r ∧ LeVec r hi ∧ SatisfiesAll E r

/-- Feasible vectors of a monotone cap system form a sublattice under coordinatewise `⊓` and `⊔`. -/
theorem feasible_inf_sup {n : ℕ} {E : List (MonotoneEdge n)} {lo hi x y : Fin n → ℤ}
    (hx : Feasible E lo hi x) (hy : Feasible E lo hi y) :
    Feasible E lo hi (x ⊓ y) ∧ Feasible E lo hi (x ⊔ y) := by
  refine ⟨⟨?_, ?_, ?_⟩, ⟨?_, ?_, ?_⟩⟩
  · intro i
    exact le_min (hx.1 i) (hy.1 i)
  · intro i
    exact le_trans (min_le_left _ _) (hx.2.1 i)
  · intro e he
    change min (x e.dst) (y e.dst) ≤ e.cap (min (x e.src) (y e.src))
    rcases le_total (x e.src) (y e.src) with hxy | hyx
    · rw [min_eq_left hxy]
      exact le_trans (min_le_left _ _) (hx.2.2 e he)
    · rw [min_eq_right hyx]
      exact le_trans (min_le_right _ _) (hy.2.2 e he)
  · intro i
    exact le_trans (hx.1 i) (le_max_left _ _)
  · intro i
    exact max_le (hx.2.1 i) (hy.2.1 i)
  · intro e he
    change max (x e.dst) (y e.dst) ≤ e.cap (max (x e.src) (y e.src))
    exact max_le
      (le_trans (hx.2.2 e he) (e.mono (le_max_left _ _)))
      (le_trans (hy.2.2 e he) (e.mono (le_max_right _ _)))

/-- The `n`-bit Boolean hypercube `{0, 1}^n` of cardinality `2^n`. -/
abbrev BoolCube (n : ℕ) : Type := Fin n → Fin 2

theorem card_boolCube (n : ℕ) : Fintype.card (BoolCube n) = 2 ^ n := by
  simp [BoolCube]

/-- Bit-flip involution at coordinate `i₀ : Fin n` on `BoolCube n`. -/
def flipCoord {n : ℕ} (i₀ : Fin n) (x : BoolCube n) : BoolCube n :=
  Function.update x i₀ ⟨1 - (x i₀).val, by omega⟩

end Preliminaries

/-! ## Section 2: Eventown & Disjunctive Monotone Cap Covers -/

section EventownAndCapCovers

variable {n : ℕ}

private def incidence (s : Finset (Fin n)) (i : Fin n) : ZMod 2 :=
  if i ∈ s then 1 else 0

private theorem incidence_injective : Function.Injective (incidence (n := n)) := by
  intro a b hab
  ext i
  have h := congrFun hab i
  by_cases ha : i ∈ a <;> by_cases hb : i ∈ b <;> simp_all [incidence]

private theorem incidence_dot (a b : Finset (Fin n)) :
    dotProduct (incidence a) (incidence b) = ((a ∩ b).card : ZMod 2) := by
  classical
  calc
    _ = ∑ i : Fin n, if i ∈ a ∩ b then (1 : ZMod 2) else 0 := by
      apply Finset.sum_congr rfl
      intro i _
      by_cases ha : i ∈ a <;> by_cases hb : i ∈ b <;> simp [incidence, ha, hb]
    _ = _ := by
      rw [Finset.sum_boole]
      congr 2
      ext i
      simp

/-- **Berlekamp–Graver Eventown Theorem:** if every pairwise intersection (including
self-intersections) in `F : Finset (Finset (Fin n))` has even cardinality, then
`F.card ≤ 2 ^ (n / 2)`. -/
theorem eventown_card_le (F : Finset (Finset (Fin n)))
    (h : ∀ a ∈ F, ∀ b ∈ F, Even (a ∩ b).card) :
    F.card ≤ 2 ^ (n / 2) := by
  classical
  let B : LinearMap.BilinForm (ZMod 2) (Fin n → ZMod 2) := dotProductBilin (ZMod 2) (ZMod 2)
  let W : Submodule (ZMod 2) (Fin n → ZMod 2) :=
    Submodule.span (ZMod 2) ((incidence (n := n)) '' (F : Set (Finset (Fin n))))
  have hxy (a) (ha : a ∈ F) (b) (hb : b ∈ F) : B (incidence a) (incidence b) = 0 := by
    change dotProduct (incidence a) (incidence b) = 0
    rw [incidence_dot]
    exact ZMod.natCast_eq_zero_iff_even.mpr (h a ha b hb)
  have hself : W ≤ B.orthogonal W := by
    refine Submodule.span_le.mpr ?_
    rintro _ ⟨s, hs, rfl⟩
    have hker : W ≤ (B.flip (incidence s)).ker := by
      refine Submodule.span_le.mpr ?_
      rintro _ ⟨t, ht, rfl⟩
      exact hxy t ht s hs
    exact fun y hy => hker hy
  have hnd : B.Nondegenerate := by
    constructor
    · intro x hx
      exact dotProduct_eq_zero x hx
    · intro y hy
      apply dotProduct_eq_zero y
      intro x
      rw [dotProduct_comm]
      exact hy x
  have hdim := Submodule.finrank_mono hself
  rw [B.finrank_orthogonal hnd, Module.finrank_pi, Fintype.card_fin] at hdim
  let f (a : F) : W := ⟨incidence a, Submodule.subset_span ⟨a, a.property, rfl⟩⟩
  have hfi : Function.Injective f := by
    intro a b heq
    exact Subtype.ext (incidence_injective (congrArg Subtype.val heq))
  letI := Fintype.ofFinite W
  have hcard := Fintype.card_le_of_injective f hfi
  rw [Fintype.card_coe, Module.card_eq_pow_finrank (K := ZMod 2), ZMod.card] at hcard
  exact hcard.trans (Nat.pow_le_pow_right (by decide) (by omega))

/-- Visible Boolean support of one projected monotone cap branch. Coordinates outside the
observation map and the integer values of all hidden ranks are existentially quantified. -/
def Projected {N : ℕ} (v : Fin n → Fin N) (E : List (MonotoneEdge N))
    (lo hi : Fin N → ℤ) (s : Finset (Fin n)) : Prop :=
  ∃ z, Feasible E lo hi z ∧ ∀ i, z (v i) = if i ∈ s then 1 else 0

/-- Every projected monotone cap branch is closed under intersection of visible supports. -/
theorem projected_inter {N : ℕ} {v : Fin n → Fin N} {E : List (MonotoneEdge N)}
    {lo hi : Fin N → ℤ} {a b : Finset (Fin n)}
    (ha : Projected v E lo hi a) (hb : Projected v E lo hi b) :
    Projected v E lo hi (a ∩ b) := by
  obtain ⟨x, hx, hxa⟩ := ha
  obtain ⟨y, hy, hyb⟩ := hb
  refine ⟨x ⊓ y, (feasible_inf_sup hx hy).1, ?_⟩
  intro i
  change min (x (v i)) (y (v i)) = _
  rw [hxa, hyb]
  by_cases hia : i ∈ a <;> by_cases hib : i ∈ b <;> simp [hia, hib]

private def parityExtension {m : ℕ} (s : Finset (Fin m)) : Finset (Fin (m + 1)) :=
  if Even s.card then s.map (Fin.succEmb m) else insert 0 (s.map (Fin.succEmb m))

private theorem parityExtension_succ {m : ℕ} (s : Finset (Fin m)) (i : Fin m) :
    i.succ ∈ parityExtension s ↔ i ∈ s := by
  unfold parityExtension
  split <;> simp

private theorem parityExtension_even {m : ℕ} (s : Finset (Fin m)) :
    Even (parityExtension s).card := by
  unfold parityExtension
  split_ifs with heven
  · simpa using heven
  · have h0 : (0 : Fin (m + 1)) ∉ s.map (Fin.succEmb m) := by simp
    rw [Finset.card_insert_of_notMem h0, Finset.card_map, Nat.even_add_one]
    exact heven

private theorem parityExtension_inj {m : ℕ} : Function.Injective (@parityExtension m) := by
  intro a b hab
  ext i
  rw [← parityExtension_succ a i, hab, parityExtension_succ]

/-- On `m + 1` visible bits every exact even-parity cover needs at least `2 ^ (m / 2)`
branches, even with arbitrary branch-specific auxiliary ranks and coordinate selectors. -/
theorem parity_projected_cover_lower_bound {m d : ℕ} (N : Fin d → ℕ)
    (v : ∀ k, Fin (m + 1) → Fin (N k)) (E : ∀ k, List (MonotoneEdge (N k)))
    (lo hi : ∀ k, Fin (N k) → ℤ)
    (h : ∀ s, Even s.card ↔ ∃ k : Fin d, Projected (v k) (E k) (lo k) (hi k) s) :
    2 ^ (m / 2) ≤ d := by
  classical
  let F (k : Fin d) := Finset.univ.filter (Projected (v k) (E k) (lo k) (hi k))
  have hF (k : Fin d) : (F k).card ≤ 2 ^ ((m + 1) / 2) := by
    apply eventown_card_le
    intro a ha b hb
    exact (h _).mpr ⟨k, projected_inter (Finset.mem_filter.mp ha).2 (Finset.mem_filter.mp hb).2⟩
  let basics : Finset (Finset (Fin m)) := Finset.univ
  have hsub : basics.image parityExtension ⊆ Finset.univ.biUnion F := by
    intro x hx
    obtain ⟨s, _, rfl⟩ := Finset.mem_image.mp hx
    obtain ⟨k, hk⟩ := (h _).mp (parityExtension_even s)
    exact Finset.mem_biUnion.mpr ⟨k, Finset.mem_univ _, Finset.mem_filter.mpr ⟨Finset.mem_univ _, hk⟩⟩
  have hsize := (Finset.card_le_card hsub).trans
    (Finset.card_biUnion_le_card_mul Finset.univ F _ (fun k _ => hF k))
  rw [Finset.card_image_of_injective _ parityExtension_inj] at hsize
  simp [basics] at hsize
  have heq : 2 ^ m = (2 : ℕ) ^ (m / 2) * 2 ^ ((m + 1) / 2) := by
    rw [← pow_add, show m / 2 + (m + 1) / 2 = m by omega]
  rw [heq] at hsize
  exact Nat.le_of_mul_le_mul_right hsize (by positivity)

/-- The empty support may always be adjoined to a family with even pairwise intersections. -/
theorem nonzero_eventown_capacity (F : Finset (Finset (Fin n))) (hz : ∅ ∉ F)
    (h : ∀ a ∈ F, ∀ b ∈ F, Even (a ∩ b).card) : F.card + 1 ≤ 2 ^ (n / 2) := by
  have hbound := eventown_card_le (insert ∅ F) (by
    intro a ha b hb
    rcases Finset.mem_insert.mp ha with rfl | ha
    · simp
    rcases Finset.mem_insert.mp hb with rfl | hb
    · simp
    exact h a ha b hb)
  rwa [Finset.card_insert_of_notMem hz] at hbound

/-- Counting exclusively nonzero parity words removes the common admissible origin from
each branch's capacity. In three and four dimensions this rules out a two-branch cover. -/
theorem parity_nonzero_cover_bound {m d : ℕ} (N : Fin d → ℕ)
    (v : ∀ k, Fin (m + 1) → Fin (N k)) (E : ∀ k, List (MonotoneEdge (N k)))
    (lo hi : ∀ k, Fin (N k) → ℤ)
    (h : ∀ s, Even s.card ↔ ∃ k : Fin d, Projected (v k) (E k) (lo k) (hi k) s) :
    2 ^ m - 1 ≤ d * (2 ^ ((m + 1) / 2) - 1) := by
  classical
  let F (k : Fin d) := Finset.univ.filter
    (fun s => s ≠ ∅ ∧ Projected (v k) (E k) (lo k) (hi k) s)
  have hF (k : Fin d) : (F k).card ≤ 2 ^ ((m + 1) / 2) - 1 := by
    have hcap := nonzero_eventown_capacity (F k) (by simp [F]) (by
      intro a ha b hb
      exact (h _).mpr ⟨k,
        projected_inter (Finset.mem_filter.mp ha).2.2 (Finset.mem_filter.mp hb).2.2⟩)
    omega
  let basics := (Finset.univ : Finset (Finset (Fin m))).erase ∅
  have hsub : basics.image parityExtension ⊆ Finset.univ.biUnion F := by
    intro x hx
    obtain ⟨s, hs, rfl⟩ := Finset.mem_image.mp hx
    obtain ⟨i, hi'⟩ := Finset.nonempty_iff_ne_empty.mpr (Finset.mem_erase.mp hs).1
    have hne := Finset.nonempty_iff_ne_empty.mp ⟨i.succ, (parityExtension_succ s i).mpr hi'⟩
    obtain ⟨k, hk⟩ := (h _).mp (parityExtension_even s)
    exact Finset.mem_biUnion.mpr
      ⟨k, Finset.mem_univ _, Finset.mem_filter.mpr ⟨Finset.mem_univ _, hne, hk⟩⟩
  have hsize := (Finset.card_le_card hsub).trans
    (Finset.card_biUnion_le_card_mul Finset.univ F _ (fun k _ => hF k))
  rw [Finset.card_image_of_injective _ parityExtension_inj] at hsize
  simpa [basics, Finset.card_erase_of_mem] using hsize

/-- Each projected fixed-weight branch has at most one visible support, forcing `n.choose t ≤ d`. -/
theorem fixedWeight_projected_cover_lower_bound {n d t : ℕ} (N : Fin d → ℕ)
    (v : ∀ k, Fin n → Fin (N k)) (E : ∀ k, List (MonotoneEdge (N k)))
    (lo hi : ∀ k, Fin (N k) → ℤ)
    (h : ∀ s, s.card = t ↔ ∃ k : Fin d, Projected (v k) (E k) (lo k) (hi k) s) :
    n.choose t ≤ d := by
  classical
  let F (k : Fin d) := Finset.univ.filter (Projected (v k) (E k) (lo k) (hi k))
  have hF (k : Fin d) : (F k).card ≤ 1 := by
    apply Finset.card_le_one.mpr
    intro a ha b hb
    have ha' := (Finset.mem_filter.mp ha).2
    have hb' := (Finset.mem_filter.mp hb).2
    have ha_card := (h a).mpr ⟨k, ha'⟩
    have hb_card := (h b).mpr ⟨k, hb'⟩
    have hi_card := (h (a ∩ b)).mpr ⟨k, projected_inter ha' hb'⟩
    have left : a ∩ b = a := Finset.eq_of_subset_of_card_le Finset.inter_subset_left (by omega)
    have right : a ∩ b = b := Finset.eq_of_subset_of_card_le Finset.inter_subset_right (by omega)
    exact left.symm.trans right
  have hsub : (Finset.univ : Finset (Fin n)).powersetCard t ⊆ Finset.univ.biUnion F := by
    intro x hx
    obtain ⟨k, hk⟩ := (h x).mp (Finset.mem_powersetCard.mp hx).2
    exact Finset.mem_biUnion.mpr ⟨k, Finset.mem_univ _, Finset.mem_filter.mpr ⟨Finset.mem_univ _, hk⟩⟩
  simpa using (Finset.card_le_card hsub).trans
    (Finset.card_biUnion_le_card_mul Finset.univ F 1 (fun k _ => hF k))

/-- A single sublattice family attains the Eventown bound `2 ^ m` on `2m` visible bits by pairing
coordinates into `m` equal twins. -/
theorem paired_even_family_attains (m : ℕ) :
    ∃ F : Finset (Finset (Fin (m + m))), F.card = 2 ^ m ∧
      (∀ a ∈ F, ∀ b ∈ F, a ∩ b ∈ F ∧ a ∪ b ∈ F) ∧ ∀ a ∈ F, Even a.card := by
  classical
  let pair (s : Finset (Fin m)) := (s.disjSum s).map finSumFinEquiv.toEmbedding
  have hinj : Function.Injective pair := by
    intro a b hab
    have he := Finset.map_injective finSumFinEquiv.toEmbedding hab
    exact (Finset.disjSum_inj.mp he).1
  let allRows : Finset (Finset (Fin m)) := Finset.univ
  refine ⟨allRows.image pair, ?_, ?_, ?_⟩
  · rw [Finset.card_image_of_injective _ hinj]
    simp [allRows]
  · intro a ha b hb
    obtain ⟨s, _, rfl⟩ := Finset.mem_image.mp ha
    obtain ⟨t, _, rfl⟩ := Finset.mem_image.mp hb
    constructor
    · apply Finset.mem_image.mpr
      refine ⟨s ∩ t, Finset.mem_univ _, ?_⟩
      unfold pair
      rw [← Finset.map_inter]
      congr 1
      ext i
      cases i <;> simp
    · apply Finset.mem_image.mpr
      refine ⟨s ∪ t, Finset.mem_univ _, ?_⟩
      unfold pair
      rw [← Finset.map_union]
      congr 1
      ext i
      cases i <;> simp
  · intro a ha
    obtain ⟨s, _, rfl⟩ := Finset.mem_image.mp ha
    exact ⟨s.card, by simp [pair]⟩

/-- The fixed-weight lower bound is attained by one singleton box per allowed support,
requiring no hidden ranks and no directed caps. -/
theorem fixedWeight_singleton_boxes_attain (n t : ℕ) :
    ∃ b : Fin (n.choose t) → Fin n → ℤ, ∀ s : Finset (Fin n),
      s.card = t ↔ ∃ k : Fin (n.choose t), Projected id [] (b k) (b k) s := by
  classical
  let rows := (Finset.univ : Finset (Fin n)).powersetCard t
  have hcard : rows.card = n.choose t := by simp [rows]
  let enum := rows.equivFinOfCardEq hcard
  let b (k : Fin (n.choose t)) (i : Fin n) : ℤ :=
    if i ∈ (enum.symm k).val then 1 else 0
  refine ⟨b, fun s => ⟨?_, ?_⟩⟩
  · intro hs
    have hmem : s ∈ rows := Finset.mem_powersetCard.mpr ⟨Finset.subset_univ _, hs⟩
    let k := enum ⟨s, hmem⟩
    refine ⟨k, b k, ⟨fun _ => le_rfl, fun _ => le_rfl, by simp [SatisfiesAll]⟩, ?_⟩
    intro i
    simp [b, k]
  · rintro ⟨k, z, hz, hvis⟩
    have hrow : (enum.symm k).val = s := by
      ext i
      have hzi : z i = b k i := le_antisymm (hz.2.1 i) (hz.1 i)
      have he := hvis i
      change z i = _ at he
      rw [hzi] at he
      by_cases ha : i ∈ (enum.symm k).val <;> by_cases hb : i ∈ s <;> simp_all [b]
    exact hrow ▸ (Finset.mem_powersetCard.mp (enum.symm k).property).2

end EventownAndCapCovers

/-! ## Section 3: Walsh–Fourier Characters & Exact Orthogonality -/

section WalshFourier

/-- Walsh–Fourier character `χ_S(x) = ∏_{i ∈ S} (-1)^{x_i}` on `BoolCube n`. -/
def walshChar {n : ℕ} (S : Finset (Fin n)) (x : BoolCube n) : ℝ :=
  ∏ i ∈ S, (-1 : ℝ) ^ (x i).val

@[simp] theorem walshChar_empty {n : ℕ} (x : BoolCube n) :
    walshChar (∅ : Finset (Fin n)) x = 1 := by
  simp [walshChar]

theorem walshChar_sq {n : ℕ} (S : Finset (Fin n)) (x : BoolCube n) :
    (walshChar S x) ^ 2 = 1 := by
  simp only [walshChar, ← Finset.prod_pow]
  refine Finset.prod_eq_one fun i _ => ?_
  rw [← pow_mul, mul_comm, pow_mul, neg_one_sq, one_pow]

private lemma neg_one_pow_flip {b : ℕ} (hb : b < 2) :
    (-1 : ℝ) ^ (1 - b) = -((-1 : ℝ) ^ b) := by
  have hcases : b = 0 ∨ b = 1 := by omega
  rcases hcases with rfl | rfl <;> norm_num

private lemma walshChar_flip_mem {n : ℕ} {S : Finset (Fin n)} {i₀ : Fin n}
    (hi : i₀ ∈ S) (x : BoolCube n) :
    walshChar S (flipCoord i₀ x) = -walshChar S x := by
  unfold walshChar
  rw [← Finset.mul_prod_erase S _ hi, ← Finset.mul_prod_erase S _ hi]
  have herase :
      (∏ i ∈ S.erase i₀, (-1 : ℝ) ^ (flipCoord i₀ x i).val) =
      ∏ i ∈ S.erase i₀, (-1 : ℝ) ^ (x i).val := by
    refine Finset.prod_congr rfl fun i hi_er => ?_
    have hne : i ≠ i₀ := Finset.ne_of_mem_erase hi_er
    simp [flipCoord, hne]
  rw [herase]
  simp only [flipCoord, Function.update_self]
  rw [neg_one_pow_flip (x i₀).isLt, neg_mul]

private lemma walshChar_flip_not_mem {n : ℕ} {S : Finset (Fin n)} {i₀ : Fin n}
    (hi : i₀ ∉ S) (x : BoolCube n) :
    walshChar S (flipCoord i₀ x) = walshChar S x := by
  unfold walshChar
  refine Finset.prod_congr rfl fun i hiS => ?_
  have hne : i ≠ i₀ := fun hEq => hi (hEq ▸ hiS)
  simp [flipCoord, hne]

private lemma flipCoord_involutive {n : ℕ} (i₀ : Fin n) :
    Function.Involutive (flipCoord i₀) := by
  intro x
  funext i
  by_cases hi : i = i₀
  · subst hi
    simp only [flipCoord, Function.update_self]
    ext
    dsimp
    omega
  · simp [flipCoord, hi]

/-- **Exact Walsh–Fourier Character Orthogonality:**
`∑_{x ∈ BoolCube n} χ_S(x) χ_T(x) = if S = T then 2^n else 0`. -/
theorem walshChar_orthogonality {n : ℕ} (S T : Finset (Fin n)) :
    (∑ x : BoolCube n, walshChar S x * walshChar T x) =
      if S = T then (2 : ℝ) ^ n else 0 := by
  by_cases hST : S = T
  · subst hST
    rw [if_pos rfl]
    have h1 : (∑ x : BoolCube n, walshChar S x * walshChar S x) =
        ∑ _x : BoolCube n, (1 : ℝ) := by
      refine Finset.sum_congr rfl fun x _ => ?_
      rw [← sq, walshChar_sq]
    rw [h1, Finset.sum_const, Finset.card_univ, card_boolCube]
    simp
  · rw [if_neg hST]
    have hex : ∃ i₀ : Fin n, (i₀ ∈ S ∧ i₀ ∉ T) ∨ (i₀ ∉ S ∧ i₀ ∈ T) := by
      by_contra hall
      apply hST
      ext i
      constructor
      · intro hiS
        exact by_contra fun hiT => hall ⟨i, Or.inl ⟨hiS, hiT⟩⟩
      · intro hiT
        exact by_contra fun hiS => hall ⟨i, Or.inr ⟨hiS, hiT⟩⟩
    rcases hex with ⟨i₀, hdiff⟩
    have hprod_neg : ∀ x : BoolCube n,
        walshChar S (flipCoord i₀ x) * walshChar T (flipCoord i₀ x) =
          -(walshChar S x * walshChar T x) := by
      intro x
      rcases hdiff with ⟨hiS, hiT⟩ | ⟨hiS, hiT⟩
      · rw [walshChar_flip_mem hiS, walshChar_flip_not_mem hiT, neg_mul]
      · rw [walshChar_flip_not_mem hiS, walshChar_flip_mem hiT, mul_neg]
    set Sum := ∑ x : BoolCube n, walshChar S x * walshChar T x
    let perm : Equiv.Perm (BoolCube n) := (flipCoord_involutive i₀).toPerm
    have hperm : (∑ x : BoolCube n, walshChar S (perm x) * walshChar T (perm x)) = Sum :=
      Equiv.sum_comp perm (fun x => walshChar S x * walshChar T x)
    have hneg : (∑ x : BoolCube n, walshChar S (perm x) * walshChar T (perm x)) = -Sum := by
      change (∑ x : BoolCube n, walshChar S (flipCoord i₀ x) * walshChar T (flipCoord i₀ x)) = -Sum
      have hc :
          (∑ x : BoolCube n, walshChar S (flipCoord i₀ x) * walshChar T (flipCoord i₀ x)) =
          ∑ x : BoolCube n, -(walshChar S x * walshChar T x) :=
        Finset.sum_congr rfl fun x _ => hprod_neg x
      rw [hc, Finset.sum_neg_distrib]
    linarith

/-- **Exact Walsh–Fourier Parseval Identity:**
`∑_{x ∈ BoolCube n} (∑_S c_S χ_S(x))² = 2^n ∑_S c_S²`. -/
theorem walshChar_parseval {n : ℕ} (c : Finset (Fin n) → ℝ) :
    (∑ x : BoolCube n, (∑ S : Finset (Fin n), c S * walshChar S x) ^ 2) =
      (2 : ℝ) ^ n * ∑ S : Finset (Fin n), (c S) ^ 2 := by
  have hexp :
      (∑ x : BoolCube n, (∑ S : Finset (Fin n), c S * walshChar S x) ^ 2) =
      ∑ S : Finset (Fin n), ∑ T : Finset (Fin n),
        (c S * c T) * (∑ x : BoolCube n, walshChar S x * walshChar T x) := by
    trans (∑ x : BoolCube n, ∑ S : Finset (Fin n), ∑ T : Finset (Fin n),
        (c S * c T) * (walshChar S x * walshChar T x))
    · refine Finset.sum_congr rfl fun x _ => ?_
      rw [sq, Finset.sum_mul]
      refine Finset.sum_congr rfl fun S _ => ?_
      rw [Finset.mul_sum]
      exact Finset.sum_congr rfl fun T _ => by ring
    · rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun S _ => ?_
      rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun T _ => ?_
      rw [← Finset.mul_sum]
  rw [hexp, Finset.mul_sum]
  refine Finset.sum_congr rfl fun S _ => ?_
  have hT :
      (∑ T : Finset (Fin n), (c S * c T) * (∑ x : BoolCube n, walshChar S x * walshChar T x)) =
      ∑ T : Finset (Fin n), if S = T then (2 : ℝ) ^ n * (c S) ^ 2 else 0 := by
    refine Finset.sum_congr rfl fun T _ => ?_
    rw [walshChar_orthogonality]
    by_cases hST : S = T
    · subst hST; rw [if_pos rfl, if_pos rfl]; ring
    · rw [if_neg hST, if_neg hST, mul_zero]
  rw [hT, Finset.sum_ite_eq]
  simp

end WalshFourier

/-! ## Section 4: Minsky–Papert Unbounded-Weight Threshold-Degree Wall & Exact `L²` Floor -/

section MinskyPapertParityWall

/-- Every multilinear polynomial `P(x) = ∑_S c_S χ_S(x)` of degree `< n` (`c Finset.univ = 0`)
has strictly zero correlation with full `n`-bit parity `χ_univ`. -/
theorem low_degree_orthogonal_to_parity {n : ℕ} (c : Finset (Fin n) → ℝ)
    (hdeg : ∀ S : Finset (Fin n), S.card = n → c S = 0) :
    (∑ x : BoolCube n,
        walshChar Finset.univ x * (∑ S : Finset (Fin n), c S * walshChar S x)) = 0 := by
  have hswap :
      (∑ x : BoolCube n, walshChar Finset.univ x * (∑ S : Finset (Fin n), c S * walshChar S x)) =
      ∑ S : Finset (Fin n), c S * (∑ x : BoolCube n, walshChar Finset.univ x * walshChar S x) := by
    trans (∑ x : BoolCube n, ∑ S : Finset (Fin n), c S * (walshChar Finset.univ x * walshChar S x))
    · refine Finset.sum_congr rfl fun x _ => ?_
      rw [Finset.mul_sum]
      exact Finset.sum_congr rfl fun S _ => by ring
    · rw [Finset.sum_comm]
      exact Finset.sum_congr rfl fun S _ => (Finset.mul_sum _ _ _).symm
  rw [hswap]
  refine Finset.sum_eq_zero fun S _ => ?_
  rw [walshChar_orthogonality]
  by_cases hS : (Finset.univ : Finset (Fin n)) = S
  · subst hS
    have hc0 : c Finset.univ = 0 := hdeg Finset.univ (by simp)
    rw [hc0, zero_mul]
  · rw [if_neg hS, mul_zero]

/-- **Minsky–Papert Unbounded-Weight Threshold-Degree Theorem:**
no multilinear polynomial of degree `< n` — with arbitrary unbounded real weights `c S` and no
margin restriction — can strictly sign-represent `PARITY_n` on `BoolCube n`. -/
theorem minsky_papert_parity_unbounded_weight_degree_wall {n : ℕ}
    (c : Finset (Fin n) → ℝ)
    (hdeg : ∀ S : Finset (Fin n), S.card = n → c S = 0) :
    ¬ (∀ x : BoolCube n,
        0 < walshChar Finset.univ x * (∑ S : Finset (Fin n), c S * walshChar S x)) := by
  intro hall
  have hne : (Finset.univ : Finset (BoolCube n)).Nonempty :=
    ⟨fun _ => 0, Finset.mem_univ _⟩
  have hpos : 0 < ∑ x ∈ (Finset.univ : Finset (BoolCube n)),
      walshChar Finset.univ x * (∑ S : Finset (Fin n), c S * walshChar S x) :=
    Finset.sum_pos (fun x _ => hall x) hne
  rw [low_degree_orthogonal_to_parity c hdeg] at hpos
  exact lt_irrefl 0 hpos

/-- **Weak Sign-Agreement Collapse:** even non-strict sign agreement `∀ x, 0 ≤ χ_univ(x) P(x)`
for a degree-`< n` polynomial forces `P(x) = 0` identically on every vertex `x ∈ BoolCube n`. -/
theorem minsky_papert_parity_weak_sign_wall {n : ℕ}
    (c : Finset (Fin n) → ℝ)
    (hdeg : ∀ S : Finset (Fin n), S.card = n → c S = 0)
    (hweak : ∀ x : BoolCube n,
      0 ≤ walshChar Finset.univ x * (∑ S : Finset (Fin n), c S * walshChar S x)) :
    ∀ x : BoolCube n, (∑ S : Finset (Fin n), c S * walshChar S x) = 0 := by
  have hzero := (Finset.sum_eq_zero_iff_of_nonneg (fun x _ => hweak x)).mp
    (low_degree_orthogonal_to_parity c hdeg)
  intro x
  have hx := hzero x (Finset.mem_univ x)
  have hsq := walshChar_sq (Finset.univ : Finset (Fin n)) x
  calc (∑ S : Finset (Fin n), c S * walshChar S x)
      = (walshChar Finset.univ x) ^ 2 * (∑ S : Finset (Fin n), c S * walshChar S x) := by
          rw [hsq, one_mul]
    _ = walshChar Finset.univ x *
          (walshChar Finset.univ x * ∑ S : Finset (Fin n), c S * walshChar S x) := by ring
    _ = 0 := by rw [hx, mul_zero]

/-- **Exact Degree-`< n` `L²` Error Decomposition Against `PARITY_n`:**
`∑ x, (χ_univ(x) - P(x))² = 2^n + 2^n ∑_S c_S²`. -/
theorem low_degree_parity_exact_l2_identity {n : ℕ}
    (c : Finset (Fin n) → ℝ)
    (hdeg : ∀ S : Finset (Fin n), S.card = n → c S = 0) :
    (∑ x : BoolCube n,
        (walshChar Finset.univ x - ∑ S : Finset (Fin n), c S * walshChar S x) ^ 2) =
      (2 : ℝ) ^ n + (2 : ℝ) ^ n * ∑ S : Finset (Fin n), (c S) ^ 2 := by
  let P (x : BoolCube n) : ℝ := ∑ S : Finset (Fin n), c S * walshChar S x
  have hexp :
      (∑ x : BoolCube n, (walshChar Finset.univ x - P x) ^ 2) =
      (∑ x : BoolCube n, (walshChar Finset.univ x) ^ 2) -
        2 * (∑ x : BoolCube n, walshChar Finset.univ x * P x) +
        (∑ x : BoolCube n, (P x) ^ 2) := by
    have h1 : ∀ x : BoolCube n,
        (walshChar Finset.univ x - P x) ^ 2 =
          (walshChar Finset.univ x) ^ 2 - (2 * (walshChar Finset.univ x * P x)) + (P x) ^ 2 :=
      fun _ => by ring
    simp_rw [h1, Finset.sum_add_distrib, Finset.sum_sub_distrib, ← Finset.mul_sum]
  rw [hexp]
  have hnorm_chi : (∑ x : BoolCube n, (walshChar Finset.univ x) ^ 2) = (2 : ℝ) ^ n := by
    have h1 : (∑ x : BoolCube n, (walshChar Finset.univ x) ^ 2) = ∑ _x : BoolCube n, (1 : ℝ) :=
      Finset.sum_congr rfl fun x _ => walshChar_sq _ x
    rw [h1, Finset.sum_const, Finset.card_univ, card_boolCube]
    simp
  rw [hnorm_chi, low_degree_orthogonal_to_parity c hdeg, walshChar_parseval c]
  ring

/-- **Exact `L²` Approximation Floor:**
every polynomial of degree `< n` suffers squared `L²` error `≥ 2^n` against `PARITY_n`
(attained uniquely by `P ≡ 0`). -/
theorem low_degree_parity_l2_floor {n : ℕ}
    (c : Finset (Fin n) → ℝ)
    (hdeg : ∀ S : Finset (Fin n), S.card = n → c S = 0) :
    (2 : ℝ) ^ n ≤
      ∑ x : BoolCube n,
        (walshChar Finset.univ x - ∑ S : Finset (Fin n), c S * walshChar S x) ^ 2 := by
  rw [low_degree_parity_exact_l2_identity c hdeg]
  have hnn : 0 ≤ (2 : ℝ) ^ n * ∑ S : Finset (Fin n), (c S) ^ 2 :=
    mul_nonneg (by positivity) (Finset.sum_nonneg fun _ _ => sq_nonneg _)
  linarith

end MinskyPapertParityWall

/-! ## Section 5: Univariate Polynomial Sign-Alternation Degree Lower Bound -/

section SignAlternationRootBound

/-- Elementary root-factorization cardinality bound: if a nonzero real polynomial `P ≠ 0` vanishes
on every point of `S : Finset ℝ`, then `S.card ≤ P.natDegree`. -/
theorem finset_roots_card_le_natDegree (S : Finset ℝ) :
    ∀ (P : Polynomial ℝ), P ≠ 0 → (∀ r ∈ S, P.IsRoot r) → S.card ≤ P.natDegree := by
  induction S using Finset.induction_on with
  | empty =>
    intro _ _ _
    exact Nat.zero_le _
  | @insert a s ha_not ih =>
    intro P hP hroots
    have ha_root : P.IsRoot a := hroots a (Finset.mem_insert_self a s)
    obtain ⟨Q, hPQ⟩ := Polynomial.dvd_iff_isRoot.mpr ha_root
    have hQ_ne : Q ≠ 0 := by
      intro hQ0
      rw [hQ0, mul_zero] at hPQ
      exact hP hPQ
    have hs_roots : ∀ r ∈ s, Q.IsRoot r := by
      intro r hrs
      have hne_ra : r - a ≠ 0 := sub_ne_zero.mpr fun hEq => ha_not (hEq ▸ hrs)
      have hPr : P.eval r = 0 := hroots r (Finset.mem_insert_of_mem hrs)
      rw [hPQ, Polynomial.eval_mul, Polynomial.eval_sub, Polynomial.eval_X,
        Polynomial.eval_C] at hPr
      exact (mul_eq_zero.mp hPr).resolve_left hne_ra
    have hcard_s : s.card ≤ Q.natDegree := ih Q hQ_ne hs_roots
    have hdeg_P : P.natDegree = 1 + Q.natDegree := by
      rw [hPQ, Polynomial.natDegree_mul (Polynomial.X_sub_C_ne_zero a) hQ_ne,
        Polynomial.natDegree_X_sub_C]
    rw [Finset.card_insert_of_notMem ha_not, hdeg_P]
    omega

/-- **Univariate Polynomial Sign-Alternation Degree Lower Bound:**
if `P : Polynomial ℝ` (`P ≠ 0`) alternates sign strictly across `k` consecutive intervals
`pts 0 < pts 1 < ... < pts k` (`∀ i : Fin k, P.eval (pts i.castSucc) * P.eval (pts i.succ) < 0`),
then `k ≤ P.natDegree`. -/
theorem polynomial_sign_alternations_degree_lower_bound
    (P : Polynomial ℝ) (hP : P ≠ 0) (k : ℕ) (pts : Fin (k + 1) → ℝ)
    (hmono : StrictMono pts)
    (halt : ∀ i : Fin k, P.eval (pts i.castSucc) * P.eval (pts i.succ) < 0) :
    k ≤ P.natDegree := by
  have hex_root : ∀ i : Fin k,
      ∃ r : ℝ, pts i.castSucc < r ∧ r < pts i.succ ∧ P.IsRoot r := by
    intro i
    set a := pts i.castSucc
    set b := pts i.succ
    have hab : a < b := hmono Fin.castSucc_lt_succ
    have hprod := halt i
    have ha_ne : P.eval a ≠ 0 := fun h0 => by rw [h0, zero_mul] at hprod; exact lt_irrefl 0 hprod
    have hb_ne : P.eval b ≠ 0 := fun h0 => by rw [h0, mul_zero] at hprod; exact lt_irrefl 0 hprod
    have hcont : ContinuousOn (fun x => P.eval x) (Set.Icc a b) := P.continuous.continuousOn
    rcases lt_or_gt_of_ne ha_ne with ha_neg | ha_pos
    · have hb_pos : 0 < P.eval b := by nlinarith
      obtain ⟨r, hr_mem, hr_zero⟩ :=
        intermediate_value_Icc hab.le hcont ⟨ha_neg.le, hb_pos.le⟩
      have hra : a < r := lt_of_le_of_ne hr_mem.1 (fun hEq => ha_ne (hEq ▸ hr_zero))
      have hrb : r < b := lt_of_le_of_ne hr_mem.2 (fun hEq => hb_ne (hEq ▸ hr_zero))
      exact ⟨r, hra, hrb, hr_zero⟩
    · have hb_neg : P.eval b < 0 := by nlinarith
      obtain ⟨r, hr_mem, hr_zero⟩ :=
        intermediate_value_Icc' hab.le hcont ⟨hb_neg.le, ha_pos.le⟩
      have hra : a < r := lt_of_le_of_ne hr_mem.1 (fun hEq => ha_ne (hEq ▸ hr_zero))
      have hrb : r < b := lt_of_le_of_ne hr_mem.2 (fun hEq => hb_ne (hEq ▸ hr_zero))
      exact ⟨r, hra, hrb, hr_zero⟩
  choose rootFn hgt hlt hroot using hex_root
  have hroot_mono : StrictMono rootFn := by
    intro i j hij
    have hstep : pts i.succ ≤ pts j.castSucc :=
      hmono.monotone (Fin.succ_le_castSucc_iff.mpr hij)
    exact lt_trans (lt_of_lt_of_le (hlt i) hstep) (hgt j)
  let S : Finset ℝ := Finset.univ.image rootFn
  have hcard_S : S.card = k := by
    rw [Finset.card_image_of_injective _ hroot_mono.injective, Finset.card_univ, Fintype.card_fin]
  rw [← hcard_S]
  refine finset_roots_card_le_natDegree S P hP ?_
  intro r hr
  rcases Finset.mem_image.mp hr with ⟨i, _, rfl⟩
  exact hroot i

end SignAlternationRootBound

end StandaloneProofs.CrossFieldBridges.EventownDisjunctiveCapCoversAndBooleanFourierWalls
