import Mathlib

/-!
# Simplicial Eckmann-Hodge Betti Calculus, Hollow-Simplex Obstruction & Persistent Nerve Rank

Self-contained Lean 4 formalization of arbitrary-degree combinatorial Eckmann-Hodge theory on
finite abstract simplicial complexes over `ℝ`, discrete Mayer-Vietoris loop-birth laws,
arbitrary-dimension hollow-simplex (`∂Δ^{k+1}`) nerve obstructions, annular `H¹` decision-cell
impossibility for linear/convex readouts vs. explicit degree-2 bilinear and 1-layer ReLU
realizations, white-box Lipschitz margin persistence stability, simplex-attachment Betti
dichotomy, and exact persistent nerve rank via incidence block-rank identities.

## Prior Art & Attribution

- **Beno Eckmann (1944)**, *"Harmonische Funktionen und Randwertaufgaben in einem Komplex"*,
  *Commentarii Mathematici Helvetici* 17, pp. 240-255 — arbitrary-degree combinatorial Hodge
  theorem `ker L_q ≅ H^q(K; ℝ)` (`dim ker L_q = β_q(K)`).
- **Lek-Heng Lim (2020)**, *"Hodge Laplacians on Graphs"*, *SIAM Review* 62(3), pp. 685-715 —
  modern matrix formulation of higher-order combinatorial Laplacians
  `L_q = d_{q-1} d_{q-1}^* + d_q^* d_q`.
- **Facundo Mémoli, Zhengchao Wan, and Yusu Wang (2022)**, *"Persistent Laplacians: Properties,
  Algorithms and Implications"*, *SIAM Journal on Mathematics of Data Science* 4(2), pp. 858-884
  — persistent rank invariant and persistent cohomology/Laplacian bounds for nested simplicial
  complexes.

## Scope & Non-Claims

Applies to finite abstract simplicial complexes over `ℝ` (`Finset (Finset ι)`) and finite-cover
Čech nerves of decision regions. Proves exact simplicial cohomology/Betti numbers over `ℝ` (not
torsion homology over `ℤ` or singular homology of non-triangulable spaces). Margin persistence
stability is conditional on a verified parameter-space Lipschitz bound `L_θ` and strict positive
margin `η₀ > 0`.
-/

set_option autoImplicit false

namespace StandaloneProofs.SheafDescentAndTopology.SimplicialEckmannHodgeBettiAndHollowSimplexObstruction

open scoped BigOperators
open Finset Metric

noncomputable section

/-! ## Part 0: Self-Contained Core Prerequisites -/

section CorePrerequisites

/-! ### 0.1 Directed Graphs, Coboundary `d0`, Walks, and Exactness -/

structure DirGraph (V E : Type*) where
  src : E → V
  tgt : E → V

def d0 {V E : Type*} (G : DirGraph V E) (φ : V → ℝ) : E → ℝ :=
  fun e => φ (G.tgt e) - φ (G.src e)

def IsExact {V E : Type*} (G : DirGraph V E) (ω : E → ℝ) : Prop :=
  ∃ φ : V → ℝ, d0 G φ = ω

def stepStart {V E : Type*} (G : DirGraph V E) (s : E × Bool) : V :=
  if s.2 then G.src s.1 else G.tgt s.1

def stepEnd {V E : Type*} (G : DirGraph V E) (s : E × Bool) : V :=
  if s.2 then G.tgt s.1 else G.src s.1

def IsWalk {V E : Type*} (G : DirGraph V E) : V → V → List (E × Bool) → Prop
  | u, v, [] => u = v
  | u, v, s :: ws => stepStart G s = u ∧ IsWalk G (stepEnd G s) v ws

def stepEval {E : Type*} (ω : E → ℝ) (s : E × Bool) : ℝ :=
  if s.2 then ω s.1 else -ω s.1

def walkSum {E : Type*} (ω : E → ℝ) : List (E × Bool) → ℝ
  | [] => 0
  | s :: ws => stepEval ω s + walkSum ω ws

theorem d0_walkSum_telescope {V E : Type*} (G : DirGraph V E) (φ : V → ℝ) :
    ∀ {u v : V} {w : List (E × Bool)}, IsWalk G u v w → walkSum (d0 G φ) w = φ v - φ u
  | u, v, [], h => by simp [IsWalk] at h; subst h; simp [walkSum]
  | u, v, s :: ws, ⟨hs, hws⟩ => by
    have ih := d0_walkSum_telescope G φ hws
    simp only [walkSum, ih]
    cases hb : s.2
    · simp only [stepStart, stepEnd, hb, Bool.false_eq_true, ↓reduceIte] at hs ih ⊢
      simp only [stepEval, hb, Bool.false_eq_true, ↓reduceIte, d0, hs]; ring
    · simp only [stepStart, stepEnd, hb, ↓reduceIte] at hs ih ⊢
      simp only [stepEval, hb, ↓reduceIte, d0, hs]; ring

theorem d0_cycleSum_zero {V E : Type*} (G : DirGraph V E) (φ : V → ℝ)
    {u : V} {γ : List (E × Bool)} (hγ : IsWalk G u u γ) : walkSum (d0 G φ) γ = 0 := by
  rw [d0_walkSum_telescope G φ hγ, sub_self]

theorem isWalk_singleton_fwd {V E : Type*} (G : DirGraph V E) (e : E) :
    IsWalk G (G.src e) (G.tgt e) [(e, true)] := by
  simp [IsWalk, stepStart, stepEnd]

theorem isWalk_append {V E : Type*} (G : DirGraph V E) :
    ∀ {u v w : V} {p q : List (E × Bool)},
      IsWalk G u v p → IsWalk G v w q → IsWalk G u w (p ++ q)
  | _, _, _, [], _, h1, h2 => by simp [IsWalk] at h1; subst h1; exact h2
  | _, _, _, _ :: _, _, ⟨hs, hrest⟩, h2 => ⟨hs, isWalk_append G hrest h2⟩

def revWalk {E : Type*} (w : List (E × Bool)) : List (E × Bool) :=
  (w.map fun s => (s.1, !s.2)).reverse

theorem isWalk_rev {V E : Type*} (G : DirGraph V E) :
    ∀ {u v : V} {w : List (E × Bool)}, IsWalk G u v w → IsWalk G v u (revWalk w)
  | _, _, [], h => by simp [IsWalk, revWalk] at h ⊢; exact h.symm
  | _, _, s :: ws, ⟨hs, hrest⟩ => by
    have ih := isWalk_rev G hrest
    have hstep : IsWalk G (stepEnd G s) (stepStart G s) [(s.1, !s.2)] := by
      cases hb : s.2 <;> simp [IsWalk, stepStart, stepEnd, hb]
    simpa [revWalk, List.reverse_cons, hs] using isWalk_append G ih hstep

theorem walkSum_append {E : Type*} (ω : E → ℝ) :
    ∀ (p q : List (E × Bool)), walkSum ω (p ++ q) = walkSum ω p + walkSum ω q
  | [], _ => by simp [walkSum]
  | _ :: ps, q => by simp [walkSum, walkSum_append ω ps q, add_assoc]

def Reachable {V E : Type*} (G : DirGraph V E) (u v : V) : Prop :=
  ∃ w : List (E × Bool), IsWalk G u v w

theorem reachable_equivalence {V E : Type*} (G : DirGraph V E) : Equivalence (Reachable G) where
  refl _ := ⟨[], rfl⟩
  symm := fun ⟨w, hw⟩ => ⟨revWalk w, isWalk_rev G hw⟩
  trans := fun ⟨w₁, h₁⟩ ⟨w₂, h₂⟩ => ⟨w₁ ++ w₂, isWalk_append G h₁ h₂⟩

def IsGraphConnected {V E : Type*} (G : DirGraph V E) : Prop :=
  ∀ u v : V, Reachable G u v

theorem exact_cycleSum_zero {V E : Type*} (G : DirGraph V E) {ω : E → ℝ} (hex : IsExact G ω)
    {u : V} {γ : List (E × Bool)} (hγ : IsWalk G u u γ) : walkSum ω γ = 0 := by
  rcases hex with ⟨φ, rfl⟩; exact d0_cycleSum_zero G φ hγ

/-! ### 0.2 Linear Greedy Cells, Strict Winners, and Symmetric Bilinear MLP -/

def logit {K H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H]
    (a : K → H) (c : K → ℝ) (k : K) (ν : H) : ℝ :=
  inner ℝ (a k) ν + c k

def ClosedGreedyCell {K H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H]
    (a : K → H) (c : K → ℝ) (k : K) : Set H :=
  {ν : H | ∀ j : K, logit a c j ν ≤ logit a c k ν}

def StrictGreedyCell {K H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H]
    (a : K → H) (c : K → ℝ) (k : K) : Set H :=
  {ν : H | ∀ j : K, j ≠ k → logit a c j ν < logit a c k ν}

private lemma logit_affine_comb {K H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H]
    (a : K → H) (c : K → ℝ) (k : K) {x y : H} {t₁ t₂ : ℝ} (hsum : t₁ + t₂ = 1) :
    logit a c k (t₁ • x + t₂ • y) = t₁ * logit a c k x + t₂ * logit a c k y := by
  unfold logit
  rw [inner_add_right, real_inner_smul_right, real_inner_smul_right]
  linear_combination -c k * hsum

theorem closedGreedyCell_convex {K H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H]
    (a : K → H) (c : K → ℝ) (k : K) : Convex ℝ (ClosedGreedyCell a c k) := by
  intro x hx y hy t₁ t₂ ht₁ ht₂ hsum j
  rw [logit_affine_comb a c j hsum, logit_affine_comb a c k hsum]
  exact add_le_add (mul_le_mul_of_nonneg_left (hx j) ht₁) (mul_le_mul_of_nonneg_left (hy j) ht₂)

theorem strictGreedyCell_convex {K H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H]
    (a : K → H) (c : K → ℝ) (k : K) : Convex ℝ (StrictGreedyCell a c k) := by
  intro x hx y hy t₁ t₂ ht₁ ht₂ hsum j hj
  rw [logit_affine_comb a c j hsum, logit_affine_comb a c k hsum]
  rcases eq_or_lt_of_le ht₁ with rfl | ht₁p
  · have ht₂1 : t₂ = 1 := by linarith
    rw [zero_mul, zero_add, zero_mul, zero_add, ht₂1, one_mul, one_mul]
    exact hy j hj
  · exact add_lt_add_of_lt_of_le (mul_lt_mul_of_pos_left (hx j hj) ht₁p)
      (mul_le_mul_of_nonneg_left (hy j hj).le ht₂)

def IsStrictWinner {E Y : Type*} (s : Y → E → ℝ) (y : Y) (x : E) : Prop :=
  ∀ j : Y, j ≠ y → s j x < s y x

def bilinearUnit {U D : Type*} [NormedAddCommGroup U] [InnerProductSpace ℝ U]
    [NormedAddCommGroup D] [NormedSpace ℝ D] (w u : U) (d : D) (x : U) : D :=
  (inner ℝ w x * inner ℝ u x) • d

def bilinearMLP {J U D : Type*} [NormedAddCommGroup U] [InnerProductSpace ℝ U]
    [NormedAddCommGroup D] [NormedSpace ℝ D]
    (s : Finset J) (w u : J → U) (d : J → D) (x : U) : D :=
  ∑ j ∈ s, bilinearUnit (w j) (u j) (d j) x

/-! ### 0.3 Contractive Residual Blocks and Bi-Lipschitz Residual-Stack Homeomorphisms -/

def resBlock {E : Type*} [Add E] (f : E → E) (x : E) : E :=
  x + f x

theorem resBlock_bilipschitz {E : Type*} [NormedAddCommGroup E] {f : E → E} {L : ℝ}
    (hLip : ∀ x y : E, ‖f x - f y‖ ≤ L * ‖x - y‖) (x y : E) :
    (1 - L) * ‖x - y‖ ≤ ‖resBlock f x - resBlock f y‖ ∧
      ‖resBlock f x - resBlock f y‖ ≤ (1 + L) * ‖x - y‖ := by
  have hdiff : resBlock f x - resBlock f y = (x - y) + (f x - f y) := by
    unfold resBlock; abel
  have hfx := hLip x y
  constructor
  · have htri : ‖x - y‖ ≤ ‖(x - y) + (f x - f y)‖ + ‖f x - f y‖ := by
      have h1 : x - y = ((x - y) + (f x - f y)) - (f x - f y) := by abel
      calc ‖x - y‖ = ‖((x - y) + (f x - f y)) - (f x - f y)‖ := by rw [← h1]
        _ ≤ ‖(x - y) + (f x - f y)‖ + ‖f x - f y‖ := norm_sub_le _ _
    rw [hdiff]; nlinarith
  · rw [hdiff]
    have htri := norm_add_le (x - y) (f x - f y)
    nlinarith

theorem resBlock_injective {E : Type*} [NormedAddCommGroup E] {f : E → E} {L : ℝ}
    (hL1 : L < 1) (hLip : ∀ x y : E, ‖f x - f y‖ ≤ L * ‖x - y‖) :
    Function.Injective (resBlock f) := by
  intro x y hxy
  have hlo := (resBlock_bilipschitz hLip x y).1
  rw [hxy, sub_self, norm_zero] at hlo
  have h1L : 0 < 1 - L := sub_pos.mpr hL1
  have hn0 : ‖x - y‖ ≤ 0 := nonpos_of_mul_nonpos_right hlo h1L
  exact sub_eq_zero.mp (norm_le_zero_iff.mp hn0)

theorem resBlock_bijective_of_complete {E : Type*} [NormedAddCommGroup E] [CompleteSpace E]
    {f : E → E} {L : ℝ} (hL0 : 0 ≤ L) (hL1 : L < 1)
    (hLip : ∀ x y : E, ‖f x - f y‖ ≤ L * ‖x - y‖) :
    Function.Bijective (resBlock f) := by
  refine ⟨resBlock_injective hL1 hLip, fun y => ?_⟩
  let g : E → E := fun x => y - f x
  have hLip_g : LipschitzWith ⟨L, hL0⟩ g := by
    refine LipschitzWith.of_dist_le_mul fun a b => ?_
    rw [dist_eq_norm, dist_eq_norm]
    show ‖(y - f a) - (y - f b)‖ ≤ L * ‖a - b‖
    have hsub : (y - f a) - (y - f b) = -(f a - f b) := by abel
    rw [hsub, norm_neg]; exact hLip a b
  have hContr : ContractingWith ⟨L, hL0⟩ g := ⟨hL1, hLip_g⟩
  obtain ⟨x, hx_fix, _, _⟩ := hContr.exists_fixedPoint y (edist_ne_top y (g y))
  refine ⟨x, ?_⟩
  have hgx : y - f x = x := hx_fix
  unfold resBlock
  exact (sub_eq_iff_eq_add.mp hgx).symm

def evalResStack {E : Type*} [NormedAddCommGroup E] : List (E → E) → E → E
  | [], x => x
  | f :: fs, x => evalResStack fs (resBlock f x)

def homeomorphOfBiLipschitz {E : Type*} [NormedAddCommGroup E] (F : E → E) {cLo cHi : ℝ}
    (hcLo : 0 < cLo) (hcHi : 0 ≤ cHi)
    (hbij : Function.Bijective F)
    (hbilip : ∀ x y : E, cLo * ‖x - y‖ ≤ ‖F x - F y‖ ∧ ‖F x - F y‖ ≤ cHi * ‖x - y‖) :
    E ≃ₜ E :=
  let e := Equiv.ofBijective F hbij
  { toEquiv := e
    continuous_toFun := by
      have hlip : LipschitzWith ⟨cHi, hcHi⟩ e := by
        rw [lipschitzWith_iff_dist_le_mul]
        intro x y; rw [dist_eq_norm, dist_eq_norm]; exact (hbilip x y).2
      exact hlip.continuous
    continuous_invFun := by
      have hlip_inv : LipschitzWith ⟨cLo⁻¹, inv_nonneg.mpr hcLo.le⟩ e.symm := by
        rw [lipschitzWith_iff_dist_le_mul]
        intro a b; rw [dist_eq_norm, dist_eq_norm]
        change ‖e.symm a - e.symm b‖ ≤ cLo⁻¹ * ‖a - b‖
        have hlo := (hbilip (e.symm a) (e.symm b)).1
        have ha : F (e.symm a) = a := e.apply_symm_apply a
        have hb : F (e.symm b) = b := e.apply_symm_apply b
        rw [ha, hb] at hlo
        exact (le_inv_mul_iff₀ hcLo).mpr hlo
      exact hlip_inv.continuous }

def resBlockHomeomorph {E : Type*} [NormedAddCommGroup E] [CompleteSpace E] {f : E → E} {K : ℝ}
    (hK0 : 0 ≤ K) (hK1 : K < 1)
    (hLip : ∀ x y : E, ‖f x - f y‖ ≤ K * ‖x - y‖) : E ≃ₜ E :=
  homeomorphOfBiLipschitz (resBlock f) (sub_pos.mpr hK1) (by linarith)
    (resBlock_bijective_of_complete hK0 hK1 hLip) (resBlock_bilipschitz hLip)

def evalResStackHomeomorph {E : Type*} [NormedAddCommGroup E] [CompleteSpace E] :
    (blocks : List ((E → E) × ℝ)) →
    (∀ b ∈ blocks, 0 ≤ b.2 ∧ b.2 < 1 ∧ ∀ x y : E, ‖b.1 x - b.1 y‖ ≤ b.2 * ‖x - y‖) →
    E ≃ₜ E
  | [], _ => Homeomorph.refl E
  | b :: bs, h =>
    let hb := h b List.mem_cons_self
    (resBlockHomeomorph hb.1 hb.2.1 hb.2.2).trans
      (evalResStackHomeomorph bs (fun c hc => h c (List.mem_cons_of_mem b hc)))

theorem evalResStackHomeomorph_apply {E : Type*} [NormedAddCommGroup E] [CompleteSpace E] :
    ∀ (blocks : List ((E → E) × ℝ))
      (h : ∀ b ∈ blocks, 0 ≤ b.2 ∧ b.2 < 1 ∧ ∀ x y : E, ‖b.1 x - b.1 y‖ ≤ b.2 * ‖x - y‖)
      (x : E),
      evalResStackHomeomorph blocks h x = evalResStack (blocks.map Prod.fst) x
  | [], _, _ => rfl
  | b :: bs, h, x => by
    simp only [evalResStackHomeomorph, Homeomorph.trans_apply, List.map_cons, evalResStack]
    rw [evalResStackHomeomorph_apply bs (fun c hc => h c (List.mem_cons_of_mem b hc))]
    rfl

end CorePrerequisites

/-! ## Part I.1: Cycle-Nerve H¹ Obstruction -/





section CycleNerveH1

/-- Cyclic successor `i ↦ (i + 1) mod n` on `Fin n` (`0 < n`). -/
def cycNext {n : ℕ} (hn : 0 < n) (i : Fin n) : Fin n :=
  ⟨(i.val + 1) % n, Nat.mod_lt _ hn⟩

private theorem cycNext_val {n : ℕ} (hn : 0 < n) (x : Fin n) :
    (cycNext hn x).val = if x.val + 1 < n then x.val + 1 else 0 := by
  dsimp only [cycNext]
  split_ifs with hlt
  · exact Nat.mod_eq_of_lt hlt
  · have heq : x.val + 1 = n := by omega
    rw [heq, Nat.mod_self]

theorem cycNext_injective {n : ℕ} (hn : 0 < n) : Function.Injective (cycNext hn) := by
  intro a b hab
  have hval : (cycNext hn a).val = (cycNext hn b).val := congrArg Fin.val hab
  rw [cycNext_val, cycNext_val] at hval
  apply Fin.ext
  split_ifs at hval <;> omega

/-- A finite subset `S` spans a simplex in the Čech nerve of `U : ι → Set X` iff `⋂ i ∈ S, U i` is
nonempty. -/
def CechSimplex {X ι : Type*} (U : ι → Set X) (S : Finset ι) : Prop :=
  (⋂ i ∈ S, U i).Nonempty

/-- A cover `U : Fin n → Set X` has the **hollow `n`-cycle Čech nerve `C_n`** when every cyclically
adjacent pair overlaps and every non-adjacent pair is disjoint. -/
def IsHollowCycleNerve {X : Type*} {n : ℕ} (hn : 0 < n) (U : Fin n → Set X) : Prop :=
  (∀ i : Fin n, (U i ∩ U (cycNext hn i)).Nonempty) ∧
  (∀ i j : Fin n, i ≠ j → j ≠ cycNext hn i → i ≠ cycNext hn j → U i ∩ U j = ∅)

/-- For every `n ≥ 4`, any cover with a hollow `n`-cycle nerve automatically has **zero 2-simplices**:
every triple of pairwise distinct charts has empty intersection (`U i ∩ U j ∩ U k = ∅`). -/
theorem hollowCycleNerve_triple_empty {X : Type*} {n : ℕ} (hn4 : 4 ≤ n)
    {U : Fin n → Set X} (hnerve : IsHollowCycleNerve (by omega : 0 < n) U)
    {i j k : Fin n} (hij : i ≠ j) (hjk : j ≠ k) (hik : i ≠ k) :
    U i ∩ U j ∩ U k = ∅ := by
  have hn : 0 < n := by omega
  ext x
  simp only [Set.mem_inter_iff, Set.mem_empty_iff_false, iff_false, not_and]
  intro hxij hxk
  have hadj : ∀ a b : Fin n, a ≠ b → x ∈ U a → x ∈ U b →
      b = cycNext hn a ∨ a = cycNext hn b := fun a b hab hxa hxb => by
    by_contra h; push Not at h
    exact (hnerve.2 a b hab h.1 h.2 ▸ ⟨hxa, hxb⟩ : x ∈ (∅ : Set X))
  have hno_step2 : ∀ a b c : Fin n, b = cycNext hn a → a = cycNext hn c →
      ¬ (c = cycNext hn b ∨ b = cycNext hn c) := by
    intro a b c hba hac hbc
    have hba' : b.val = if a.val + 1 < n then a.val + 1 else 0 := by
      rw [← cycNext_val hn a]; exact congrArg Fin.val hba
    have hac' : a.val = if c.val + 1 < n then c.val + 1 else 0 := by
      rw [← cycNext_val hn c]; exact congrArg Fin.val hac
    rcases hbc with hcb | hbc
    · have hcb' : c.val = if b.val + 1 < n then b.val + 1 else 0 := by
        rw [← cycNext_val hn b]; exact congrArg Fin.val hcb
      split_ifs at hba' hac' hcb' <;> omega
    · have hbc' : b.val = if c.val + 1 < n then c.val + 1 else 0 := by
        rw [← cycNext_val hn c]; exact congrArg Fin.val hbc
      split_ifs at hba' hac' hbc' <;> omega
  have h1 := hadj i j hij hxij.1 hxij.2
  have h2 := hadj i k hik hxij.1 hxk
  have h3 := hadj j k hjk hxij.2 hxk
  rcases h1 with hji | hij' <;> rcases h2 with hki | hik'
  · exact hjk (hji.trans hki.symm)
  · exact hno_step2 i j k hji hik' h3
  · exact hno_step2 i k j hki hij' h3.symm
  · exact hjk (cycNext_injective hn (hij'.symm.trans hik'))

/-- Directed `n`-cycle graph `C_n` wired directly to `DirGraph`. -/
def cycleGraph (n : ℕ) (hn : 0 < n) : DirGraph (Fin n) (Fin n) where
  src := id
  tgt := cycNext hn

/-- Directed prefix walk `0 → 1 → ... → k` of length `k ≤ n` on `cycleGraph n hn`. -/
def cyclePathTo (n : ℕ) (hn : 0 < n) : ∀ k : ℕ, k ≤ n → List (Fin n × Bool)
  | 0, _ => []
  | k + 1, hk => cyclePathTo n hn k (Nat.le_of_succ_le hk) ++ [(⟨k, by omega⟩, true)]

/-- Canonical closed oriented cycle walk `0 → 1 → ... → n - 1 → 0` on `cycleGraph n hn`. -/
def cycleWalk (n : ℕ) (hn : 0 < n) : List (Fin n × Bool) :=
  cyclePathTo n hn n le_rfl

theorem cyclePathTo_isWalk {n : ℕ} (hn : 0 < n) :
    ∀ (k : ℕ) (hk : k ≤ n),
      IsWalk (cycleGraph n hn) ⟨0, hn⟩ ⟨k % n, Nat.mod_lt _ hn⟩ (cyclePathTo n hn k hk) := by
  intro k
  induction k with
  | zero => intro _; exact Fin.ext (by simp)
  | succ k ih =>
    intro hk; unfold cyclePathTo
    have hlt : k < n := by omega
    have hmod : (⟨k % n, Nat.mod_lt _ hn⟩ : Fin n) = ⟨k, hlt⟩ := Fin.ext (Nat.mod_eq_of_lt hlt)
    have hprev : IsWalk (cycleGraph n hn) ⟨0, hn⟩ ⟨k, hlt⟩ (cyclePathTo n hn k (Nat.le_of_succ_le hk)) := by
      simpa only [hmod] using ih (Nat.le_of_succ_le hk)
    exact isWalk_append (cycleGraph n hn) hprev (isWalk_singleton_fwd (cycleGraph n hn) ⟨k, hlt⟩)

theorem cyclePathTo_walkSum {n : ℕ} (hn : 0 < n) (ω : Fin n → ℝ) :
    ∀ (k : ℕ) (hk : k ≤ n),
      walkSum ω (cyclePathTo n hn k hk) = ∑ j : Fin k, ω ⟨j.val, by omega⟩ := by
  intro k
  induction k with
  | zero => intro _; simp [cyclePathTo, walkSum]
  | succ k ih =>
    intro hk; unfold cyclePathTo
    rw [walkSum_append, ih (Nat.le_of_succ_le hk), Fin.sum_univ_castSucc]
    simp [walkSum, stepEval]

theorem cycleWalk_isWalk {n : ℕ} (hn : 0 < n) :
    IsWalk (cycleGraph n hn) ⟨0, hn⟩ ⟨0, hn⟩ (cycleWalk n hn) := by
  have hmod : (⟨n % n, Nat.mod_lt _ hn⟩ : Fin n) = ⟨0, hn⟩ := Fin.ext (Nat.mod_self n)
  simpa only [cycleWalk, hmod] using cyclePathTo_isWalk hn n le_rfl

theorem cycleWalk_walkSum {n : ℕ} (hn : 0 < n) (ω : Fin n → ℝ) :
    walkSum ω (cycleWalk n hn) = ∑ e : Fin n, ω e := by
  simpa [cycleWalk] using cyclePathTo_walkSum hn ω n le_rfl

theorem cycleGraph_isConnected {n : ℕ} (hn : 0 < n) :
    IsGraphConnected (cycleGraph n hn) := by
  intro u v
  have hreach0 : ∀ w : Fin n, Reachable (cycleGraph n hn) ⟨0, hn⟩ w := fun w =>
    ⟨cyclePathTo n hn w.val w.isLt.le, by
      have hmod : (⟨w.val % n, Nat.mod_lt _ hn⟩ : Fin n) = w := Fin.ext (Nat.mod_eq_of_lt w.isLt)
      simpa only [hmod] using cyclePathTo_isWalk hn w.val w.isLt.le⟩
  exact (reachable_equivalence (cycleGraph n hn)).trans
    ((reachable_equivalence (cycleGraph n hn)).symm (hreach0 u)) (hreach0 v)

/-- Every coboundary `d₀ φ` on the `n`-cycle sums to `0`. -/
theorem cycle_d0_sum_zero {n : ℕ} (hn : 0 < n) (φ : Fin n → ℝ) :
    ∑ e : Fin n, d0 (cycleGraph n hn) φ e = 0 := by
  rw [← cycleWalk_walkSum hn]
  exact d0_cycleSum_zero (cycleGraph n hn) φ (cycleWalk_isWalk hn)

/-- **Exact `H¹(C_n; ℝ) ≅ ℝ` Gluing / Exactness Theorem (`cycle_h1_exact_iff_sum_zero`):**
On ANY `n`-cycle (`n ≥ 1`), a 1-cochain `ω : Fin n → ℝ` is exact (`∃ φ, ω = d0 (cycleGraph n hn) φ`)
**if and only if** its cycle sum `∑ e : Fin n, ω e` vanishes! -/
theorem cycle_h1_exact_iff_sum_zero {n : ℕ} (hn : 0 < n) (ω : Fin n → ℝ) :
    IsExact (cycleGraph n hn) ω ↔ ∑ e : Fin n, ω e = 0 := by
  constructor
  · rintro ⟨φ, rfl⟩; exact cycle_d0_sum_zero hn φ
  · intro hsum0
    let φ : Fin n → ℝ := fun v => ∑ j : Fin v.val, ω ⟨j.val, by omega⟩
    have hsum_cast : ∀ (m₁ m₂ : ℕ) (hm : m₁ = m₂) (hm₁ : m₁ ≤ n) (hm₂ : m₂ ≤ n),
        (∑ j : Fin m₁, ω ⟨j.val, by omega⟩) = ∑ j : Fin m₂, ω ⟨j.val, by omega⟩ := by
      rintro m₁ _ rfl _ _; rfl
    refine ⟨φ, funext fun e => ?_⟩
    dsimp only [d0, cycleGraph, id, cycNext, φ]
    by_cases hlt : e.val + 1 < n
    · rw [hsum_cast _ (e.val + 1) (Nat.mod_eq_of_lt hlt) (Nat.mod_lt _ hn).le hlt.le,
        Fin.sum_univ_castSucc]
      simp only [Fin.val_castSucc, Fin.val_last, Fin.eta]; ring
    · have heq : e.val + 1 = n := by omega
      have hmod_lt : (e.val + 1) % n < n := Nat.mod_lt _ hn
      have h0 : (∑ j : Fin ((e.val + 1) % n), ω ⟨j.val, by omega⟩) = 0 := by
        rw [hsum_cast _ 0 (by rw [heq, Nat.mod_self]) hmod_lt.le (Nat.zero_le n)]; simp
      have hfull : (∑ j : Fin n, ω j) = (∑ j : Fin e.val, ω ⟨j.val, by omega⟩) + ω e := by
        have hcast' : (∑ j : Fin n, ω j) = ∑ j : Fin (e.val + 1), ω ⟨j.val, by omega⟩ := by
          simpa only [Fin.eta] using hsum_cast n (e.val + 1) heq.symm le_rfl (by omega)
        rw [hcast', Fin.sum_univ_castSucc]; simp only [Fin.val_castSucc, Fin.val_last, Fin.eta]
      rw [h0]; linarith

/-- **Sharp `H¹(C_n)` Irreducible Harmonic Energy Floor (`cycle_h1_harmonic_energy_floor`):**
For ANY 1-cochain `ω` and ANY 0-cochain `φ` on `C_n`,
`(∑ e, ω e)² / n ≤ ∑ e, (ω e - d0 (cycleGraph n hn) φ e)²`! -/
theorem cycle_h1_harmonic_energy_floor {n : ℕ} (hn : 0 < n) (ω φ : Fin n → ℝ) :
    ((∑ e : Fin n, ω e) ^ 2) / (n : ℝ) ≤
      ∑ e : Fin n, (ω e - d0 (cycleGraph n hn) φ e) ^ 2 := by
  have hsum_eq : ∑ e : Fin n, (ω e - d0 (cycleGraph n hn) φ e) = ∑ e : Fin n, ω e := by
    rw [Finset.sum_sub_distrib, cycle_d0_sum_zero hn φ, sub_zero]
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq (Finset.univ : Finset (Fin n))
    (fun _ => (1 : ℝ)) (fun e => ω e - d0 (cycleGraph n hn) φ e)
  simp only [one_mul, one_pow, Finset.sum_const, Finset.card_univ, Fintype.card_fin,
    nsmul_eq_mul, mul_one, hsum_eq] at hcs
  have hn_pos : (0 : ℝ) < (n : ℝ) := by exact_mod_cast hn
  rw [div_le_iff₀ hn_pos]; linarith

/-- **Exact `H¹(C_n)` Uniform-Harmonic Projection (`cycle_h1_harmonic_projection`):**
Every 1-cochain `ω` on `C_n` splits into `ω = d₀ φ* + h` where `h e = (∑ j, ω j) / n` is the unique
constant harmonic representative achieving the exact minimum `L²` energy `(∑ j, ω j)² / n`! -/
theorem cycle_h1_harmonic_projection {n : ℕ} (hn : 0 < n) (ω : Fin n → ℝ) :
    ∃ φ : Fin n → ℝ,
      (∀ e : Fin n, ω e = d0 (cycleGraph n hn) φ e + (∑ j : Fin n, ω j) / (n : ℝ)) ∧
      (∑ e : Fin n, (ω e - d0 (cycleGraph n hn) φ e) ^ 2) =
        ((∑ e : Fin n, ω e) ^ 2) / (n : ℝ) := by
  let hbar : ℝ := (∑ e : Fin n, ω e) / (n : ℝ)
  have hn_pos : (0 : ℝ) < (n : ℝ) := by exact_mod_cast hn
  have hrem0 : ∑ e : Fin n, (ω e - hbar) = 0 := by
    rw [Finset.sum_sub_distrib, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
    show (∑ e : Fin n, ω e) - (n : ℝ) * ((∑ e : Fin n, ω e) / (n : ℝ)) = 0
    rw [mul_div_cancel₀ _ hn_pos.ne', sub_self]
  obtain ⟨φ, hφ⟩ := (cycle_h1_exact_iff_sum_zero hn (fun e => ω e - hbar)).mpr hrem0
  refine ⟨φ, fun e => by linarith [congrFun hφ e], ?_⟩
  rw [Finset.sum_congr rfl (fun e _ => by rw [show ω e - d0 (cycleGraph n hn) φ e = hbar by
      linarith [congrFun hφ e]]),
    Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
  show (n : ℝ) * (((∑ e : Fin n, ω e) / (n : ℝ)) ^ 2) = ((∑ e : Fin n, ω e) ^ 2) / (n : ℝ)
  field_simp [hn_pos.ne']

/-- **Hollow `n`-Cycle Čech-Nerve `H₁` Obstruction (`hollow_cycle_nerve_h1_obstruction`):**
Any cover `U : Fin n → Set X` (`n ≥ 4`) whose Čech nerve is the hollow `n`-cycle `C_n` has:
1. ZERO 2-simplices (`U i ∩ U j ∩ U k = ∅` for all pairwise distinct `i, j, k`), so every 1-cochain
   is a 1-cocycle;
2. A canonical non-exact unit 1-cocycle `ω = 1` (`¬ IsExact (cycleGraph n hn) (fun _ => 1)`)
   forcing irreducible harmonic energy `≥ n > 0` against EVERY 0-cochain `φ`! -/
theorem hollow_cycle_nerve_h1_obstruction {X : Type*} {n : ℕ} (hn4 : 4 ≤ n)
    {U : Fin n → Set X} (hnerve : IsHollowCycleNerve (by omega : 0 < n) U) :
    (∀ i j k : Fin n, i ≠ j → j ≠ k → i ≠ k → U i ∩ U j ∩ U k = ∅) ∧
    ¬ IsExact (cycleGraph n (by omega)) (fun _ => (1 : ℝ)) ∧
    ∀ φ : Fin n → ℝ, (n : ℝ) ≤ ∑ e : Fin n, (1 - d0 (cycleGraph n (by omega)) φ e) ^ 2 := by
  have hn : 0 < n := by omega
  have hn_pos : (0 : ℝ) < (n : ℝ) := by exact_mod_cast hn
  refine ⟨fun i j k hij hjk hik => hollowCycleNerve_triple_empty hn4 hnerve hij hjk hik, ?_, fun φ => ?_⟩
  · rw [cycle_h1_exact_iff_sum_zero hn]
    simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul, mul_one]
    exact hn_pos.ne'
  · have hfl := cycle_h1_harmonic_energy_floor hn (fun _ => (1 : ℝ)) φ
    simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul, mul_one] at hfl
    have heq : ((n : ℝ) ^ 2) / (n : ℝ) = (n : ℝ) := by field_simp [hn_pos.ne']
    linarith

/-- **Topological Invariance of Hollow `n`-Cycle Čech Nerves Under Arbitrary Homeomorphisms:**
For any homeomorphism `e : X ≃ₜ Y`, pushing a cover forward by `e` preserves both its union and the
hollow `n`-cycle Čech-nerve property verbatim. -/
theorem hollow_cycle_nerve_homeomorph_iff {X Y : Type*} [TopologicalSpace X] [TopologicalSpace Y]
    {n : ℕ} (hn : 0 < n) (e : X ≃ₜ Y) (U : Fin n → Set X) :
    (IsHollowCycleNerve hn (fun i => e '' U i) ↔ IsHollowCycleNerve hn U) ∧
    (⋃ i : Fin n, e '' U i) = e '' (⋃ i : Fin n, U i) := by
  refine ⟨⟨?_, ?_⟩, Set.image_iUnion.symm⟩
  · rintro ⟨hadj, hdisj⟩
    exact ⟨fun i => Set.image_nonempty.mp (Set.image_inter e.injective ▸ hadj i),
      fun i j hij h1 h2 => Set.image_eq_empty.mp (Set.image_inter e.injective ▸ hdisj i j hij h1 h2)⟩
  · rintro ⟨hadj, hdisj⟩
    exact ⟨fun i => by rw [← Set.image_inter e.injective]; exact (hadj i).image e,
      fun i j hij h1 h2 => by rw [← Set.image_inter e.injective, hdisj i j hij h1 h2, Set.image_empty]⟩

/-- **Contractive Residual-Stack Invariance of Hollow `n`-Cycle `H₁` Nerves:**
Every finite contractive residual stack `evalResStack` (`evalResStackHomeomorph`)
preserves hollow `n`-cycle Čech-nerve `H₁` obstructions identically. -/
theorem hollow_cycle_nerve_resStack_invariant {E : Type*} [NormedAddCommGroup E] [CompleteSpace E]
    {n : ℕ} (hn : 0 < n) (blocks : List ((E → E) × ℝ))
    (h : ∀ b ∈ blocks, 0 ≤ b.2 ∧ b.2 < 1 ∧ ∀ x y : E, ‖b.1 x - b.1 y‖ ≤ b.2 * ‖x - y‖)
    (U : Fin n → Set E) :
    IsHollowCycleNerve hn (fun i => evalResStack (blocks.map Prod.fst) '' U i) ↔
      IsHollowCycleNerve hn U := by
  let e := evalResStackHomeomorph blocks h
  have hfun : (fun i => evalResStack (blocks.map Prod.fst) '' U i) = fun i => e '' U i :=
    funext fun i => Set.ext fun y => by simp [e, evalResStackHomeomorph_apply]
  rw [hfun]
  exact (hollow_cycle_nerve_homeomorph_iff hn e U).1

end CycleNerveH1


/-! ## Part I.2: Annular Decision Cells -/





section AnnularDecisionCells

private theorem convex_comb_gt {α β u v c : ℝ} (hα : 0 ≤ α) (hβ : 0 ≤ β) (hαβ : α + β = 1)
    (hu : c < u) (hv : c < v) : c < α * u + β * v := by
  rcases eq_or_lt_of_le hα with rfl | hαp
  · rw [show β = 1 by linarith]; linarith
  · have h1 := mul_lt_mul_of_pos_left hu hαp
    have h2 := mul_le_mul_of_nonneg_left hv.le hβ
    have h3 : α * c + β * c = c := by rw [← add_mul, hαβ, one_mul]
    linarith

private theorem convex_comb_lt {α β u v c : ℝ} (hα : 0 ≤ α) (hβ : 0 ≤ β) (hαβ : α + β = 1)
    (hu : u < c) (hv : v < c) : α * u + β * v < c := by
  linarith [convex_comb_gt hα hβ hαβ (neg_lt_neg hu) (neg_lt_neg hv)]

/-- Open norm annulus `{x : E | r₁ < ‖x‖ ∧ ‖x‖ < r₂}` in any real normed space `E`. -/
def normAnnulus (E : Type*) [NormedAddCommGroup E] (r₁ r₂ : ℝ) : Set E :=
  {x : E | r₁ < ‖x‖ ∧ ‖x‖ < r₂}

private theorem radial_joinedIn_annulus {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    {r₁ r₂ : ℝ} (hr₁ : 0 < r₁) (hr : r₁ < r₂) {x : E} (hx : x ∈ normAnnulus E r₁ r₂) :
    JoinedIn (normAnnulus E r₁ r₂) x ((((r₁ + r₂) / 2) / ‖x‖) • x) := by
  let rm : ℝ := (r₁ + r₂) / 2
  have hrm_lo : r₁ < rm := by dsimp only [rm]; linarith
  have hrm_hi : rm < r₂ := by dsimp only [rm]; linarith
  have hrm_pos : 0 < rm := lt_trans hr₁ hrm_lo
  have hx_pos : 0 < ‖x‖ := lt_trans hr₁ hx.1
  refine ⟨{
    toFun := fun t => ((1 - (t : ℝ)) + (t : ℝ) * (rm / ‖x‖)) • x
    continuous_toFun :=
      ((continuous_const.sub continuous_subtype_val).add
        (continuous_subtype_val.mul continuous_const)).smul continuous_const
    source' := by simp
    target' := by simp [rm] }, fun t => ?_⟩
  have ht0 : (0 : ℝ) ≤ (t : ℝ) := t.2.1
  have ht1 : (t : ℝ) ≤ 1 := t.2.2
  have hcoeff_pos : 0 < (1 - (t : ℝ)) + (t : ℝ) * (rm / ‖x‖) := by
    have hdiv : 0 < rm / ‖x‖ := div_pos hrm_pos hx_pos
    rcases eq_or_lt_of_le ht0 with ht0' | ht0'
    · rw [← ht0']; norm_num
    · nlinarith
  have hnorm : ‖((1 - (t : ℝ)) + (t : ℝ) * (rm / ‖x‖)) • x‖ =
      (1 - (t : ℝ)) * ‖x‖ + (t : ℝ) * rm := by
    rw [norm_smul, Real.norm_eq_abs, abs_of_pos hcoeff_pos]; field_simp [hx_pos.ne']
  change r₁ < ‖((1 - (t : ℝ)) + (t : ℝ) * (rm / ‖x‖)) • x‖ ∧
    ‖((1 - (t : ℝ)) + (t : ℝ) * (rm / ‖x‖)) • x‖ < r₂
  rw [hnorm]
  exact ⟨convex_comb_gt (by linarith) ht0 (by ring) hx.1 hrm_lo,
    convex_comb_lt (by linarith) ht0 (by ring) hx.2 hrm_hi⟩

private theorem chord_joinedIn_annulus {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    {r₁ r₂ : ℝ} (hr₁ : 0 < r₁) (hr : r₁ < r₂) {u v : E}
    (hu : ‖u‖ = (r₁ + r₂) / 2) (hv : ‖v‖ = (r₁ + r₂) / 2) (huv : u ≠ -v) :
    JoinedIn (normAnnulus E r₁ r₂) u v := by
  let rm : ℝ := (r₁ + r₂) / 2
  have hrm_lo : r₁ < rm := by dsimp only [rm]; linarith
  have hrm_hi : rm < r₂ := by dsimp only [rm]; linarith
  have hrm_pos : 0 < rm := lt_trans hr₁ hrm_lo
  let w : unitInterval → E := fun t => (1 - (t : ℝ)) • u + (t : ℝ) • v
  have hw_cont : Continuous w :=
    ((continuous_const.sub continuous_subtype_val).smul continuous_const).add
      (continuous_subtype_val.smul continuous_const)
  have hw_ne : ∀ t : unitInterval, w t ≠ 0 := by
    intro t h0
    rcases eq_or_lt_of_le t.2.1 with ht0' | ht0'
    · have hu0 : u = 0 := by simpa [w, ← ht0'] using h0
      rw [hu0, norm_zero] at hu; linarith
    · rcases eq_or_lt_of_le t.2.2 with ht1' | ht1'
      · have hv0 : v = 0 := by simpa [w, ht1'] using h0
        rw [hv0, norm_zero] at hv; linarith
      · have heq_smul : (1 - (t : ℝ)) • u = (-(t : ℝ)) • v := by
          rw [neg_smul]; exact eq_neg_of_add_eq_zero_left h0
        have hnorms := congrArg norm heq_smul
        rw [norm_smul, norm_smul, Real.norm_eq_abs, Real.norm_eq_abs,
          abs_of_pos (by linarith), abs_neg, abs_of_pos ht0', hu, hv] at hnorms
        have ht_half : (t : ℝ) = 1 / 2 := by nlinarith
        rw [ht_half] at heq_smul
        have h2 : ((1 : ℝ) / 2) • u = ((1 : ℝ) / 2) • (-v) := by
          rw [smul_neg, ← neg_smul]; convert heq_smul using 2; norm_num
        exact huv (smul_right_injective E (by norm_num : ((1 : ℝ) / 2) ≠ 0) h2)
  refine ⟨{
    toFun := fun t => (rm / ‖w t‖) • w t
    continuous_toFun :=
      (continuous_const.div hw_cont.norm (fun t => norm_ne_zero_iff.mpr (hw_ne t))).smul hw_cont
    source' := by rw [show w 0 = u by simp [w], hu, div_self hrm_pos.ne', one_smul]
    target' := by rw [show w 1 = v by simp [w], hv, div_self hrm_pos.ne', one_smul] }, fun t => ?_⟩
  have hwn_pos : 0 < ‖w t‖ := norm_pos_iff.mpr (hw_ne t)
  have hnorm : ‖(rm / ‖w t‖) • w t‖ = rm := by
    rw [norm_smul, Real.norm_eq_abs, abs_of_pos (div_pos hrm_pos hwn_pos),
      div_mul_cancel₀ _ hwn_pos.ne']
  change r₁ < ‖(rm / ‖w t‖) • w t‖ ∧ ‖(rm / ‖w t‖) • w t‖ < r₂
  exact ⟨hnorm.symm ▸ hrm_lo, hnorm.symm ▸ hrm_hi⟩

/-- **Trig-Free Radial + Chord-Projection Path-Connectedness of Any Norm Annulus (`β₀ = 1`):**
In ANY real normed space `E` admitting two points `p₀, p₁` on the mid-radius sphere
`‖p₀‖ = ‖p₁‖ = (r₁ + r₂) / 2` with `p₀ ≠ p₁` and `p₀ ≠ -p₁`, `normAnnulus E r₁ r₂` is
**path-connected (`IsPathConnected`)**! -/
theorem normAnnulus_isPathConnected_of_noncollinear_pair {E : Type*} [NormedAddCommGroup E]
    [NormedSpace ℝ E] {r₁ r₂ : ℝ} (hr₁ : 0 < r₁) (hr : r₁ < r₂)
    {p₀ p₁ : E}
    (hp₀ : ‖p₀‖ = (r₁ + r₂) / 2) (hp₁ : ‖p₁‖ = (r₁ + r₂) / 2)
    (hne : p₀ ≠ p₁) (hanti : p₀ ≠ -p₁) :
    IsPathConnected (normAnnulus E r₁ r₂) := by
  let rm : ℝ := (r₁ + r₂) / 2
  have hrm_pos : 0 < rm := by dsimp only [rm]; linarith
  refine ⟨p₀, ⟨by linarith, by linarith⟩, fun x hx => ?_⟩
  have hx_pos : 0 < ‖x‖ := lt_trans hr₁ hx.1
  let u : E := (rm / ‖x‖) • x
  have hu_norm : ‖u‖ = rm := by
    dsimp only [u]
    rw [norm_smul, Real.norm_eq_abs, abs_of_pos (div_pos hrm_pos hx_pos),
      div_mul_cancel₀ _ hx_pos.ne']
  have h2 : JoinedIn (normAnnulus E r₁ r₂) u p₀ := by
    by_cases hup : u = -p₀
    · have hup1 : u ≠ -p₁ := fun heq => hne (neg_inj.mp (hup.symm.trans heq))
      have hp10 : p₁ ≠ -p₀ := fun heq => hanti (by rw [heq, neg_neg])
      exact (chord_joinedIn_annulus hr₁ hr hu_norm hp₁ hup1).trans
        (chord_joinedIn_annulus hr₁ hr hp₁ hp₀ hp10)
    · exact chord_joinedIn_annulus hr₁ hr hu_norm hp₀ hup
  exact ((radial_joinedIn_annulus hr₁ hr hx).trans h2).symm

/-- Any norm annulus admitting a point on the mid-radius sphere is strictly non-convex (`0 ∉ A`). -/
theorem normAnnulus_not_convex_of_sphere_point {E : Type*} [NormedAddCommGroup E]
    [NormedSpace ℝ E] {r₁ r₂ : ℝ} (hr₁ : 0 < r₁) (hr : r₁ < r₂)
    {p : E} (hp : ‖p‖ = (r₁ + r₂) / 2) :
    ¬ Convex ℝ (normAnnulus E r₁ r₂) := by
  intro hconv
  have hp_mem : p ∈ normAnnulus E r₁ r₂ := ⟨by linarith, by linarith⟩
  have hnp_mem : -p ∈ normAnnulus E r₁ r₂ := ⟨by rw [norm_neg]; linarith, by rw [norm_neg]; linarith⟩
  have hmid := hconv hp_mem hnp_mem (by norm_num : (0 : ℝ) ≤ 1 / 2) (by norm_num : (0 : ℝ) ≤ 1 / 2)
    (by norm_num : (1 : ℝ) / 2 + 1 / 2 = 1)
  rw [show ((1 : ℝ) / 2) • p + ((1 : ℝ) / 2) • (-p) = 0 by rw [smul_neg, add_neg_cancel]] at hmid
  have h0 : r₁ < ‖(0 : E)‖ := hmid.1
  rw [norm_zero] at h0; linarith

/-- Explicit 2-D Euclidean annulus `A₂(r₁, r₂) = {x : EuclideanSpace ℝ (Fin 2) | r₁ < ‖x‖ ∧ ‖x‖ < r₂}`. -/
def euclidAnnulus (r₁ r₂ : ℝ) : Set (EuclideanSpace ℝ (Fin 2)) :=
  normAnnulus (EuclideanSpace ℝ (Fin 2)) r₁ r₂

/-- Explicit 2-D `L∞` (Chebyshev) annulus `A_∞(r₁, r₂) = {x : Fin 2 → ℝ | r₁ < ‖x‖ ∧ ‖x‖ < r₂}`. -/
def boxAnnulus (r₁ r₂ : ℝ) : Set (Fin 2 → ℝ) :=
  normAnnulus (Fin 2 → ℝ) r₁ r₂

private theorem pi_fin2_norm_eq (x : Fin 2 → ℝ) : ‖x‖ = max |x 0| |x 1| := by
  rw [Pi.norm_def]
  have huniv : (Finset.univ : Finset (Fin 2)) = {0, 1} := by decide
  have h1 : (Finset.univ.sup (fun i : Fin 2 => ‖x i‖₊) : NNReal) = max ‖x 0‖₊ ‖x 1‖₊ := by
    rw [huniv, Finset.sup_insert, Finset.sup_singleton]
  rw [h1, NNReal.coe_max, coe_nnnorm, coe_nnnorm, Real.norm_eq_abs, Real.norm_eq_abs]

/-- **`β₀ = 1` Path-Connectedness of the 2-D Euclidean Annulus (`euclidAnnulus_isPathConnected`).** -/
theorem euclidAnnulus_isPathConnected {r₁ r₂ : ℝ} (hr₁ : 0 < r₁) (hr : r₁ < r₂) :
    IsPathConnected (euclidAnnulus r₁ r₂) := by
  let rm : ℝ := (r₁ + r₂) / 2
  have hrm_pos : 0 < rm := by dsimp only [rm]; linarith
  let p₀ : EuclideanSpace ℝ (Fin 2) := EuclideanSpace.single 0 rm
  let p₁ : EuclideanSpace ℝ (Fin 2) := EuclideanSpace.single 1 rm
  have hp₀ : ‖p₀‖ = rm := by dsimp only [p₀]; rw [PiLp.norm_single, Real.norm_eq_abs, abs_of_pos hrm_pos]
  have hp₁ : ‖p₁‖ = rm := by dsimp only [p₁]; rw [PiLp.norm_single, Real.norm_eq_abs, abs_of_pos hrm_pos]
  have hne : p₀ ≠ p₁ := fun h => by
    have h0 := congrFun (congrArg WithLp.ofLp h) 0; simp [p₀, p₁] at h0; linarith
  have hanti : p₀ ≠ -p₁ := fun h => by
    have h0 := congrFun (congrArg WithLp.ofLp h) 0; simp [p₀, p₁] at h0; linarith
  exact normAnnulus_isPathConnected_of_noncollinear_pair hr₁ hr hp₀ hp₁ hne hanti

/-- **Non-Convexity of the 2-D Euclidean Annulus (`euclidAnnulus_not_convex`).** -/
theorem euclidAnnulus_not_convex {r₁ r₂ : ℝ} (hr₁ : 0 < r₁) (hr : r₁ < r₂) :
    ¬ Convex ℝ (euclidAnnulus r₁ r₂) := by
  let rm : ℝ := (r₁ + r₂) / 2
  have hrm_pos : 0 < rm := by dsimp only [rm]; linarith
  exact normAnnulus_not_convex_of_sphere_point hr₁ hr
    (p := (EuclideanSpace.single 0 rm : EuclideanSpace ℝ (Fin 2)))
    (by rw [PiLp.norm_single, Real.norm_eq_abs, abs_of_pos hrm_pos])

/-- **`β₀ = 1` Path-Connectedness of the 2-D `L∞` Box Annulus (`boxAnnulus_isPathConnected`).** -/
theorem boxAnnulus_isPathConnected {r₁ r₂ : ℝ} (hr₁ : 0 < r₁) (hr : r₁ < r₂) :
    IsPathConnected (boxAnnulus r₁ r₂) := by
  let rm : ℝ := (r₁ + r₂) / 2
  have hrm_pos : 0 < rm := by dsimp only [rm]; linarith
  let p₀ : Fin 2 → ℝ := ![rm, 0]; let p₁ : Fin 2 → ℝ := ![0, rm]
  have hp₀ : ‖p₀‖ = rm := by rw [pi_fin2_norm_eq]; simp [p₀, abs_of_pos hrm_pos, hrm_pos.le]
  have hp₁ : ‖p₁‖ = rm := by rw [pi_fin2_norm_eq]; simp [p₁, abs_of_pos hrm_pos, hrm_pos.le]
  have hne : p₀ ≠ p₁ := fun h => by have h0 := congrFun h 0; simp [p₀, p₁] at h0; linarith
  have hanti : p₀ ≠ -p₁ := fun h => by have h0 := congrFun h 0; simp [p₀, p₁] at h0; linarith
  exact normAnnulus_isPathConnected_of_noncollinear_pair hr₁ hr hp₀ hp₁ hne hanti

/-- **Non-Convexity of the 2-D `L∞` Box Annulus (`boxAnnulus_not_convex`).** -/
theorem boxAnnulus_not_convex {r₁ r₂ : ℝ} (hr₁ : 0 < r₁) (hr : r₁ < r₂) :
    ¬ Convex ℝ (boxAnnulus r₁ r₂) := by
  let rm : ℝ := (r₁ + r₂) / 2
  have hrm_pos : 0 < rm := by dsimp only [rm]; linarith
  exact normAnnulus_not_convex_of_sphere_point hr₁ hr (p := (![rm, 0] : Fin 2 → ℝ))
    (by rw [pi_fin2_norm_eq]; simp [abs_of_pos hrm_pos, hrm_pos.le, rm])

/-- Explicit 4-chart convex open cover `U₀..U₃` of the 2-D `L∞` annulus `boxAnnulus r₁ r₂`:
right, top, left, and bottom open rectangles whose Čech nerve is the exact hollow 4-cycle `C₄`. -/
def boxAnnulusChart (r₁ r₂ : ℝ) : Fin 4 → Set (Fin 2 → ℝ)
  | ⟨0, _⟩ => {x | r₁ < x 0 ∧ x 0 < r₂ ∧ -r₂ < x 1 ∧ x 1 < r₂}
  | ⟨1, _⟩ => {x | -r₂ < x 0 ∧ x 0 < r₂ ∧ r₁ < x 1 ∧ x 1 < r₂}
  | ⟨2, _⟩ => {x | -r₂ < x 0 ∧ x 0 < -r₁ ∧ -r₂ < x 1 ∧ x 1 < r₂}
  | ⟨3, _⟩ => {x | -r₂ < x 0 ∧ x 0 < r₂ ∧ -r₂ < x 1 ∧ x 1 < -r₁}

theorem boxAnnulusChart_isOpen_and_convex (r₁ r₂ : ℝ) (i : Fin 4) :
    IsOpen (boxAnnulusChart r₁ r₂ i) ∧ Convex ℝ (boxAnnulusChart r₁ r₂ i) := by
  have hbox : ∀ a₀ b₀ a₁ b₁ : ℝ,
      IsOpen {x : Fin 2 → ℝ | a₀ < x 0 ∧ x 0 < b₀ ∧ a₁ < x 1 ∧ x 1 < b₁} ∧
      Convex ℝ {x : Fin 2 → ℝ | a₀ < x 0 ∧ x 0 < b₀ ∧ a₁ < x 1 ∧ x 1 < b₁} := fun a₀ b₀ a₁ b₁ => by
    refine ⟨?_, fun x hx y hy α β hα hβ hαβ => ?_⟩
    · have heq : {x : Fin 2 → ℝ | a₀ < x 0 ∧ x 0 < b₀ ∧ a₁ < x 1 ∧ x 1 < b₁} =
          ((fun x : Fin 2 → ℝ => x 0) ⁻¹' Set.Ioo a₀ b₀) ∩
          ((fun x : Fin 2 → ℝ => x 1) ⁻¹' Set.Ioo a₁ b₁) := Set.ext fun x => by simp [Set.Ioo, and_assoc]
      rw [heq]
      exact (isOpen_Ioo.preimage (continuous_apply 0)).inter
        (isOpen_Ioo.preimage (continuous_apply 1))
    · simp only [Set.mem_setOf_eq, Pi.add_apply, Pi.smul_apply, smul_eq_mul] at hx hy ⊢
      exact ⟨convex_comb_gt hα hβ hαβ hx.1 hy.1, convex_comb_lt hα hβ hαβ hx.2.1 hy.2.1,
        convex_comb_gt hα hβ hαβ hx.2.2.1 hy.2.2.1, convex_comb_lt hα hβ hαβ hx.2.2.2 hy.2.2.2⟩
  fin_cases i <;> exact hbox _ _ _ _

/-- The 4 convex open charts `boxAnnulusChart r₁ r₂` cover **100% of `boxAnnulus r₁ r₂`** for EVERY
`0 < r₁ < r₂`. -/
theorem boxAnnulusChart_iUnion_eq {r₁ r₂ : ℝ} (hr₁ : 0 < r₁) :
    (⋃ i : Fin 4, boxAnnulusChart r₁ r₂ i) = boxAnnulus r₁ r₂ := by
  ext x
  simp only [Set.mem_iUnion, boxAnnulus, normAnnulus, Set.mem_setOf_eq, pi_fin2_norm_eq]
  constructor
  · rintro ⟨i, hi⟩
    fin_cases i <;> simp only [boxAnnulusChart, Set.mem_setOf_eq] at hi
    · exact ⟨lt_of_lt_of_le (lt_of_lt_of_le hi.1 (le_abs_self _)) (le_max_left _ _),
        max_lt (abs_lt.mpr ⟨by linarith, hi.2.1⟩) (abs_lt.mpr ⟨hi.2.2.1, hi.2.2.2⟩)⟩
    · exact ⟨lt_of_lt_of_le (lt_of_lt_of_le hi.2.2.1 (le_abs_self _)) (le_max_right _ _),
        max_lt (abs_lt.mpr ⟨hi.1, hi.2.1⟩) (abs_lt.mpr ⟨by linarith, hi.2.2.2⟩)⟩
    · exact ⟨lt_of_lt_of_le (by linarith [neg_le_abs (x 0)]) (le_max_left _ _),
        max_lt (abs_lt.mpr ⟨hi.1, by linarith⟩) (abs_lt.mpr ⟨hi.2.2.1, hi.2.2.2⟩)⟩
    · exact ⟨lt_of_lt_of_le (by linarith [neg_le_abs (x 1)]) (le_max_right _ _),
        max_lt (abs_lt.mpr ⟨hi.1, hi.2.1⟩) (abs_lt.mpr ⟨hi.2.2.1, by linarith⟩)⟩
  · rintro ⟨hlo, hhi⟩
    have h0b := abs_lt.mp (lt_of_le_of_lt (le_max_left _ _) hhi)
    have h1b := abs_lt.mp (lt_of_le_of_lt (le_max_right _ _) hhi)
    rcases lt_max_iff.mp hlo with h0gt | h1gt
    · rcases lt_abs.mp h0gt with hpos | hneg
      · exact ⟨0, by simp [boxAnnulusChart]; exact ⟨hpos, h0b.2, h1b.1, h1b.2⟩⟩
      · exact ⟨2, by simp [boxAnnulusChart]; exact ⟨h0b.1, by linarith, h1b.1, h1b.2⟩⟩
    · rcases lt_abs.mp h1gt with hpos | hneg
      · exact ⟨1, by simp [boxAnnulusChart]; exact ⟨h0b.1, h0b.2, hpos, h1b.2⟩⟩
      · exact ⟨3, by simp [boxAnnulusChart]; exact ⟨h0b.1, h0b.2, h1b.1, by linarith⟩⟩

/-- **Exact Hollow 4-Cycle `C₄` Čech Nerve of `boxAnnulusChart` (`boxAnnulusChart_isHollowCycleNerve`):**
For EVERY `0 < r₁ < r₂`, the 4 convex open charts have the exact hollow 4-cycle nerve `C₄`
(all 4 adjacent pairs overlap, opposite pairs are empty, and all triple intersections vanish)! -/
theorem boxAnnulusChart_isHollowCycleNerve {r₁ r₂ : ℝ} (hr₁ : 0 < r₁) (hr : r₁ < r₂) :
    IsHollowCycleNerve (by decide : 0 < 4) (boxAnnulusChart r₁ r₂) := by
  let rm : ℝ := (r₁ + r₂) / 2
  constructor
  · intro i
    fin_cases i
    · refine ⟨![rm, rm], ?_, ?_⟩ <;> simp only [boxAnnulusChart, cycNext, Set.mem_setOf_eq,
        Matrix.cons_val_zero, Matrix.cons_val_one, rm] <;>
        exact ⟨by linarith, by linarith, by linarith, by linarith⟩
    · refine ⟨![-rm, rm], ?_, ?_⟩ <;> simp only [boxAnnulusChart, cycNext, Set.mem_setOf_eq,
        Matrix.cons_val_zero, Matrix.cons_val_one, rm] <;>
        exact ⟨by linarith, by linarith, by linarith, by linarith⟩
    · refine ⟨![-rm, -rm], ?_, ?_⟩ <;> simp only [boxAnnulusChart, cycNext, Set.mem_setOf_eq,
        Matrix.cons_val_zero, Matrix.cons_val_one, rm] <;>
        exact ⟨by linarith, by linarith, by linarith, by linarith⟩
    · refine ⟨![rm, -rm], ?_, ?_⟩ <;> simp only [boxAnnulusChart, cycNext, Set.mem_setOf_eq,
        Matrix.cons_val_zero, Matrix.cons_val_one, rm] <;>
        exact ⟨by linarith, by linarith, by linarith, by linarith⟩
  · intro i j hij h1 h2
    fin_cases i <;> fin_cases j <;>
      first | exact absurd rfl hij | exact absurd rfl h1 | exact absurd rfl h2
            | (ext x; simp [boxAnnulusChart]; intros; linarith)

/-- Explicit 4-chart convex open half-disk slices inside `euclidAnnulus r₁ r₂`. -/
def euclidAnnulusChart (r₁ r₂ : ℝ) : Fin 4 → Set (EuclideanSpace ℝ (Fin 2))
  | ⟨0, _⟩ => {x | r₁ < x 0 ∧ ‖x‖ < r₂}
  | ⟨1, _⟩ => {x | r₁ < x 1 ∧ ‖x‖ < r₂}
  | ⟨2, _⟩ => {x | x 0 < -r₁ ∧ ‖x‖ < r₂}
  | ⟨3, _⟩ => {x | x 1 < -r₁ ∧ ‖x‖ < r₂}

theorem euclidAnnulusChart_isOpen_convex_subset (r₁ r₂ : ℝ) (i : Fin 4) :
    IsOpen (euclidAnnulusChart r₁ r₂ i) ∧
    Convex ℝ (euclidAnnulusChart r₁ r₂ i) ∧
    euclidAnnulusChart r₁ r₂ i ⊆ euclidAnnulus r₁ r₂ := by
  have hcoord_le : ∀ (x : EuclideanSpace ℝ (Fin 2)) (k : Fin 2), |x k| ≤ ‖x‖ := fun x k => by
    simpa [Real.norm_eq_abs] using PiLp.norm_apply_le x k
  have hopen_ball : IsOpen {x : EuclideanSpace ℝ (Fin 2) | ‖x‖ < r₂} :=
    isOpen_lt continuous_norm continuous_const
  have hconv_ball : Convex ℝ {x : EuclideanSpace ℝ (Fin 2) | ‖x‖ < r₂} := by
    have heq : {x : EuclideanSpace ℝ (Fin 2) | ‖x‖ < r₂} = Metric.ball 0 r₂ :=
      Set.ext fun x => by simp [Metric.mem_ball, dist_eq_norm]
    rw [heq]; exact convex_ball 0 r₂
  have hpos_slice : ∀ k : Fin 2,
      IsOpen {x : EuclideanSpace ℝ (Fin 2) | r₁ < x k ∧ ‖x‖ < r₂} ∧
      Convex ℝ {x : EuclideanSpace ℝ (Fin 2) | r₁ < x k ∧ ‖x‖ < r₂} ∧
      {x : EuclideanSpace ℝ (Fin 2) | r₁ < x k ∧ ‖x‖ < r₂} ⊆ euclidAnnulus r₁ r₂ := fun k =>
    ⟨(isOpen_lt continuous_const (PiLp.continuous_apply 2 _ k)).inter hopen_ball,
     fun x hx y hy α β hα hβ hαβ =>
       ⟨by simp only [Set.mem_setOf_eq, PiLp.add_apply, PiLp.smul_apply, smul_eq_mul] at hx hy ⊢
           exact convex_comb_gt hα hβ hαβ hx.1 hy.1,
        hconv_ball hx.2 hy.2 hα hβ hαβ⟩,
     fun x hx => ⟨lt_of_lt_of_le (lt_of_lt_of_le hx.1 (le_abs_self (x k))) (hcoord_le x k), hx.2⟩⟩
  have hneg_slice : ∀ k : Fin 2,
      IsOpen {x : EuclideanSpace ℝ (Fin 2) | x k < -r₁ ∧ ‖x‖ < r₂} ∧
      Convex ℝ {x : EuclideanSpace ℝ (Fin 2) | x k < -r₁ ∧ ‖x‖ < r₂} ∧
      {x : EuclideanSpace ℝ (Fin 2) | x k < -r₁ ∧ ‖x‖ < r₂} ⊆ euclidAnnulus r₁ r₂ := fun k =>
    ⟨(isOpen_lt (PiLp.continuous_apply 2 _ k) continuous_const).inter hopen_ball,
     fun x hx y hy α β hα hβ hαβ =>
       ⟨by simp only [Set.mem_setOf_eq, PiLp.add_apply, PiLp.smul_apply, smul_eq_mul] at hx hy ⊢
           exact convex_comb_lt hα hβ hαβ hx.1 hy.1,
        hconv_ball hx.2 hy.2 hα hβ hαβ⟩,
     fun x hx => ⟨lt_of_lt_of_le (by linarith [hx.1, neg_le_abs (x k)]) (hcoord_le x k), hx.2⟩⟩
  fin_cases i
  · exact hpos_slice 0
  · exact hpos_slice 1
  · exact hneg_slice 0
  · exact hneg_slice 1

/-- The 4 convex open slices `euclidAnnulusChart r₁ r₂` cover the entire Euclidean sub-annulus
`euclidAnnulus (√2 · r₁) r₂ ⊆ euclidAnnulus r₁ r₂`. -/
theorem euclidAnnulusChart_covers_subAnnulus {r₁ r₂ : ℝ} (hr₁ : 0 < r₁) :
    euclidAnnulus (Real.sqrt 2 * r₁) r₂ ⊆ ⋃ i : Fin 4, euclidAnnulusChart r₁ r₂ i := by
  intro x hx
  simp only [Set.mem_iUnion]
  have hnorm_sq : ‖x‖ ^ 2 = x 0 ^ 2 + x 1 ^ 2 := by
    rw [EuclideanSpace.norm_sq_eq, Fin.sum_univ_two]; simp [Real.norm_eq_abs, sq_abs]
  have hgt : 2 * r₁ ^ 2 < x 0 ^ 2 + x 1 ^ 2 := by
    have hpos : 0 ≤ Real.sqrt 2 * r₁ := by positivity
    have hsq : (Real.sqrt 2 * r₁) ^ 2 < ‖x‖ ^ 2 := by nlinarith [hx.1]
    have h2 : (Real.sqrt 2 * r₁) ^ 2 = 2 * r₁ ^ 2 := by
      rw [mul_pow, Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 2)]
    linarith
  have hor : r₁ ^ 2 < x 0 ^ 2 ∨ r₁ ^ 2 < x 1 ^ 2 := by by_contra h; push Not at h; linarith
  rcases hor with h0 | h1
  · have h0abs : r₁ < |x 0| := by
      have : r₁ ^ 2 < |x 0| ^ 2 := by rwa [sq_abs]
      nlinarith [abs_nonneg (x 0)]
    rcases lt_abs.mp h0abs with hpos | hneg
    · exact ⟨0, ⟨hpos, hx.2⟩⟩
    · exact ⟨2, ⟨by linarith, hx.2⟩⟩
  · have h1abs : r₁ < |x 1| := by
      have : r₁ ^ 2 < |x 1| ^ 2 := by rwa [sq_abs]
      nlinarith [abs_nonneg (x 1)]
    rcases lt_abs.mp h1abs with hpos | hneg
    · exact ⟨1, ⟨hpos, hx.2⟩⟩
    · exact ⟨3, ⟨by linarith, hx.2⟩⟩

/-- **Exact Hollow 4-Cycle `C₄` Čech Nerve of `euclidAnnulusChart` (`euclidAnnulusChart_isHollowCycleNerve`):**
Whenever `0 < r₁` and `√2 · r₁ < r₂`, the 4 convex open slices inside `euclidAnnulus r₁ r₂` have
the exact hollow 4-cycle Čech nerve `C₄`! -/
theorem euclidAnnulusChart_isHollowCycleNerve {r₁ r₂ : ℝ} (hr₁ : 0 < r₁)
    (hr : Real.sqrt 2 * r₁ < r₂) :
    IsHollowCycleNerve (by decide : 0 < 4) (euclidAnnulusChart r₁ r₂) := by
  have hsq2_pos : 0 < Real.sqrt 2 := Real.sqrt_pos.mpr (by norm_num)
  have hlt_div : r₁ < r₂ / Real.sqrt 2 := (lt_div_iff₀ hsq2_pos).mpr (by linarith)
  let a : ℝ := (r₁ + r₂ / Real.sqrt 2) / 2
  have ha_lo : r₁ < a := by dsimp only [a]; linarith
  have ha_hi : a < r₂ / Real.sqrt 2 := by dsimp only [a]; linarith
  have ha_pos : 0 < a := lt_trans hr₁ ha_lo
  have hpair_norm : ∀ (s₀ s₁ : ℝ), |s₀| = a → |s₁| = a →
      ‖(WithLp.toLp 2 ![s₀, s₁] : EuclideanSpace ℝ (Fin 2))‖ < r₂ := by
    intro s₀ s₁ hs₀ hs₁
    have hsq : ‖(WithLp.toLp 2 ![s₀, s₁] : EuclideanSpace ℝ (Fin 2))‖ ^ 2 = 2 * a ^ 2 := by
      rw [EuclideanSpace.norm_sq_eq, Fin.sum_univ_two]; simp [Real.norm_eq_abs, hs₀, hs₁]; ring
    have ha_mul : Real.sqrt 2 * a < r₂ := by linarith [(lt_div_iff₀ hsq2_pos).mp ha_hi]
    have hsq_eq : (Real.sqrt 2 * a) ^ 2 = 2 * a ^ 2 := by
      rw [mul_pow, Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 2)]
    have hpos1 : 0 < Real.sqrt 2 * a := mul_pos hsq2_pos ha_pos
    nlinarith [norm_nonneg (WithLp.toLp 2 ![s₀, s₁] : EuclideanSpace ℝ (Fin 2))]
  have ha_abs : |a| = a := abs_of_pos ha_pos
  have hna_abs : |-a| = a := by rw [abs_neg, ha_abs]
  constructor
  · intro i
    fin_cases i
    · exact ⟨WithLp.toLp 2 ![a, a], ⟨by simpa using ha_lo, hpair_norm _ _ ha_abs ha_abs⟩,
        ⟨by simpa using ha_lo, hpair_norm _ _ ha_abs ha_abs⟩⟩
    · exact ⟨WithLp.toLp 2 ![-a, a], ⟨by simpa using ha_lo, hpair_norm _ _ hna_abs ha_abs⟩,
        ⟨by simpa using neg_lt_neg ha_lo, hpair_norm _ _ hna_abs ha_abs⟩⟩
    · exact ⟨WithLp.toLp 2 ![-a, -a], ⟨by simpa using neg_lt_neg ha_lo, hpair_norm _ _ hna_abs hna_abs⟩,
        ⟨by simpa using neg_lt_neg ha_lo, hpair_norm _ _ hna_abs hna_abs⟩⟩
    · exact ⟨WithLp.toLp 2 ![a, -a], ⟨by simpa using neg_lt_neg ha_lo, hpair_norm _ _ ha_abs hna_abs⟩,
        ⟨by simpa using ha_lo, hpair_norm _ _ ha_abs hna_abs⟩⟩
  · intro i j hij h1 h2
    fin_cases i <;> fin_cases j <;>
      first | exact absurd rfl hij | exact absurd rfl h1 | exact absurd rfl h2
            | (ext x; simp [euclidAnnulusChart]; intros; linarith)

end AnnularDecisionCells


/-! ## Part I.3: Convex Hole Impossibility -/





section ConvexHoleImpossibility

/-- **No Convex Set Can Enclose a Missing Interior Point (`convex_has_no_enclosed_hole`):**
If `C` is convex and contains antipodal points `c + v` and `c - v`, then `c ∈ C`! -/
theorem convex_has_no_enclosed_hole {E : Type*} [AddCommGroup E] [Module ℝ E]
    {C : Set E} (hC : Convex ℝ C) {c v : E}
    (hp : c + v ∈ C) (hm : c - v ∈ C) :
    c ∈ C := by
  have hmid := hC hp hm (by norm_num : (0 : ℝ) ≤ 1 / 2) (by norm_num : (0 : ℝ) ≤ 1 / 2)
    (by norm_num : (1 : ℝ) / 2 + 1 / 2 = 1)
  have heq : ((1 : ℝ) / 2) • (c + v) + ((1 : ℝ) / 2) • (c - v) = c := by
    rw [smul_add, smul_sub]
    have hadd : ((1 : ℝ) / 2) • c + ((1 : ℝ) / 2) • c = c := by rw [← add_smul]; norm_num
    abel_nf; simpa [two_smul] using hadd
  rwa [heq] at hmid

/-- **Convex Sets Swallow Every Enclosed Ball (`convex_swallows_enclosed_ball`):**
In ANY nontrivial real normed space `E`, if a convex set `C` contains the sphere
`{x | ‖x - c‖ = r}` (`0 < r`), then `C` MUST contain the **entire closed ball `Metric.closedBall c r`**
— no convex set can enclose an interior hole anywhere inside the sphere! -/
theorem convex_swallows_enclosed_ball {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    [Nontrivial E] {C : Set E} (hC : Convex ℝ C) {c : E} {r : ℝ} (hr : 0 < r)
    (hsphere : ∀ x : E, ‖x - c‖ = r → x ∈ C) :
    Metric.closedBall c r ⊆ C := by
  intro y hy
  rw [Metric.mem_closedBall, dist_eq_norm] at hy
  by_cases hyc : y = c
  · subst hyc
    obtain ⟨w, hw⟩ := exists_ne (0 : E)
    have hwn : 0 < ‖w‖ := norm_pos_iff.mpr hw
    let v : E := (r / ‖w‖) • w
    have hv_norm : ‖v‖ = r := by
      dsimp only [v]
      rw [norm_smul, Real.norm_eq_abs, abs_of_pos (div_pos hr hwn), div_mul_cancel₀ _ hwn.ne']
    exact convex_has_no_enclosed_hole hC
      (hsphere (y + v) (by simpa [add_sub_cancel_left] using hv_norm))
      (hsphere (y - v) (by simpa [sub_sub_cancel_left, norm_neg] using hv_norm))
  · let d : E := y - c
    have hd_pos : 0 < ‖d‖ := norm_pos_iff.mpr (sub_ne_zero.mpr hyc)
    let v : E := (r / ‖d‖) • d
    have hv_norm : ‖v‖ = r := by
      dsimp only [v]
      rw [norm_smul, Real.norm_eq_abs, abs_of_pos (div_pos hr hd_pos), div_mul_cancel₀ _ hd_pos.ne']
    have hp : c + v ∈ C := hsphere (c + v) (by simpa [add_sub_cancel_left] using hv_norm)
    have hm : c - v ∈ C := hsphere (c - v) (by simpa [sub_sub_cancel_left, norm_neg] using hv_norm)
    let α : ℝ := (1 + ‖d‖ / r) / 2
    let β : ℝ := (1 - ‖d‖ / r) / 2
    have hdiv_le : ‖d‖ / r ≤ 1 := (div_le_one hr).mpr hy
    have hdiv_nn : 0 ≤ ‖d‖ / r := div_nonneg hd_pos.le hr.le
    have hαβ : α + β = 1 := by dsimp only [α, β]; ring
    have hcomb := hC hp hm (by dsimp only [α]; linarith) (by dsimp only [β]; linarith) hαβ
    have heq : α • (c + v) + β • (c - v) = y := by
      rw [smul_add, smul_sub]
      have h1 : α • c + β • c = c := by rw [← add_smul, hαβ, one_smul]
      have h2 : α • v - β • v = d := by
        rw [← sub_smul, show α - β = ‖d‖ / r by dsimp only [α, β]; ring]
        dsimp only [v]; rw [smul_smul, show (‖d‖ / r) * (r / ‖d‖) = 1 by field_simp [hr.ne', hd_pos.ne'],
          one_smul]
      have hrearr : α • c + α • v + (β • c - β • v) = (α • c + β • c) + (α • v - β • v) := by abel
      rw [hrearr, h1, h2]; dsimp only [d]; abel
    rwa [heq] at hcomb

/-- No `StrictGreedyCell` can enclose a missing interior hole. -/
theorem strictGreedyCell_no_enclosed_hole {E K : Type*} [NormedAddCommGroup E]
    [InnerProductSpace ℝ E] (a : K → E) (c : K → ℝ) (k : K) {x₀ v : E}
    (hp : x₀ + v ∈ StrictGreedyCell a c k) (hm : x₀ - v ∈ StrictGreedyCell a c k) :
    x₀ ∈ StrictGreedyCell a c k :=
  convex_has_no_enclosed_hole (strictGreedyCell_convex a c k) hp hm

/-- No `ClosedGreedyCell` can enclose a missing interior hole. -/
theorem closedGreedyCell_no_enclosed_hole {E K : Type*} [NormedAddCommGroup E]
    [InnerProductSpace ℝ E] (a : K → E) (c : K → ℝ) (k : K) {x₀ v : E}
    (hp : x₀ + v ∈ ClosedGreedyCell a c k) (hm : x₀ - v ∈ ClosedGreedyCell a c k) :
    x₀ ∈ ClosedGreedyCell a c k :=
  convex_has_no_enclosed_hole (closedGreedyCell_convex a c k) hp hm

/-- No single open hyperplane half-space `{x | b < ⟨w, x⟩}` can enclose a missing interior hole. -/
theorem halfSpace_no_enclosed_hole {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (w : E) (b : ℝ) {x₀ v : E}
    (hp : b < inner ℝ w (x₀ + v)) (hm : b < inner ℝ w (x₀ - v)) :
    b < inner ℝ w x₀ := by
  rw [inner_add_right] at hp; rw [inner_sub_right] at hm; linarith

/-- No linear readout `StrictGreedyCell` can equal `euclidAnnulus r₁ r₂`. -/
theorem euclidAnnulus_not_strictGreedyCell {K : Type*} (a : K → EuclideanSpace ℝ (Fin 2))
    (c : K → ℝ) (k : K) {r₁ r₂ : ℝ} (hr₁ : 0 < r₁) (hr : r₁ < r₂) :
    StrictGreedyCell a c k ≠ euclidAnnulus r₁ r₂ :=
  fun heq => euclidAnnulus_not_convex hr₁ hr (heq ▸ strictGreedyCell_convex a c k)

/-- No linear readout `ClosedGreedyCell` can equal `euclidAnnulus r₁ r₂`. -/
theorem euclidAnnulus_not_closedGreedyCell {K : Type*} (a : K → EuclideanSpace ℝ (Fin 2))
    (c : K → ℝ) (k : K) {r₁ r₂ : ℝ} (hr₁ : 0 < r₁) (hr : r₁ < r₂) :
    ClosedGreedyCell a c k ≠ euclidAnnulus r₁ r₂ :=
  fun heq => euclidAnnulus_not_convex hr₁ hr (heq ▸ closedGreedyCell_convex a c k)

/-- **Sharp `H₀`-Blindness vs. `H₁`-Obstruction Separation (`annulus_invisible_to_h0_yet_h1_obstructed`):**
For every `0 < r₁ < r₂`, `boxAnnulus r₁ r₂` is simultaneously:
1. Path-connected (`β₀ = 1` — invisible to EVERY `H₀` disconnection wall!),
2. Strictly non-convex (`¬ Convex ℝ`),
3. Covered identically by 4 convex open sets whose Čech nerve is the hollow 4-cycle `C₄`, with zero
   2-simplices and a non-exact unit 1-cocycle forcing irreducible harmonic energy `≥ 4`! -/
theorem annulus_invisible_to_h0_yet_h1_obstructed {r₁ r₂ : ℝ} (hr₁ : 0 < r₁) (hr : r₁ < r₂) :
    IsPathConnected (boxAnnulus r₁ r₂) ∧
    ¬ Convex ℝ (boxAnnulus r₁ r₂) ∧
    (∀ i : Fin 4, IsOpen (boxAnnulusChart r₁ r₂ i) ∧ Convex ℝ (boxAnnulusChart r₁ r₂ i)) ∧
    (⋃ i : Fin 4, boxAnnulusChart r₁ r₂ i) = boxAnnulus r₁ r₂ ∧
    IsHollowCycleNerve (by decide : 0 < 4) (boxAnnulusChart r₁ r₂) ∧
    ¬ IsExact (cycleGraph 4 (by decide)) (fun _ => (1 : ℝ)) := by
  have hnerve := boxAnnulusChart_isHollowCycleNerve hr₁ hr
  exact ⟨boxAnnulus_isPathConnected hr₁ hr, boxAnnulus_not_convex hr₁ hr,
    boxAnnulusChart_isOpen_and_convex r₁ r₂, boxAnnulusChart_iUnion_eq hr₁, hnerve,
    (hollow_cycle_nerve_h1_obstruction (le_refl 4) hnerve).2.1⟩

end ConvexHoleImpossibility


/-! ## Part I.4: Positive Realizations (Degree-2 Bilinear & 1-Layer ReLU Annuli) -/





section PositiveRealizations

private theorem pi_fin2_norm_eq' (x : Fin 2 → ℝ) : ‖x‖ = max |x 0| |x 1| := by
  rw [Pi.norm_def]
  have huniv : (Finset.univ : Finset (Fin 2)) = {0, 1} := by decide
  have h1 : (Finset.univ.sup (fun i : Fin 2 => ‖x i‖₊) : NNReal) = max ‖x 0‖₊ ‖x 1‖₊ := by
    rw [huniv, Finset.sup_insert, Finset.sup_singleton]
  rw [h1, NNReal.coe_max, coe_nnnorm, coe_nnnorm, Real.norm_eq_abs, Real.norm_eq_abs]

/-- 3-class degree-2 quadratic / symmetric bilinear logits on `EuclideanSpace ℝ (Fin 2)` whose
strict-winner cell for class `1` is **identically `euclidAnnulus r₁ r₂`**:
- class `0` (inner disk): `r₁² - ‖x‖²`
- class `1` (annular ring): `0`
- class `2` (outer exterior): `‖x‖² - r₂²` -/
noncomputable def quadAnnulusLogit (r₁ r₂ : ℝ) : Fin 3 → EuclideanSpace ℝ (Fin 2) → ℝ
  | ⟨0, _⟩ => fun x => r₁ ^ 2 - ‖x‖ ^ 2
  | ⟨1, _⟩ => fun _ => 0
  | ⟨2, _⟩ => fun x => ‖x‖ ^ 2 - r₂ ^ 2

/-- Exact 2-neuron symmetric symmetric bilinear realization (`bilinearMLP`) of
`‖x‖²` on `EuclideanSpace ℝ (Fin 2)`. -/
theorem euclidNormSq_eq_bilinear_two_neuron (x : EuclideanSpace ℝ (Fin 2)) :
    ‖x‖ ^ 2 =
      bilinearMLP (Finset.univ : Finset (Fin 2))
        (fun i => EuclideanSpace.single i (1 : ℝ))
        (fun i => EuclideanSpace.single i (1 : ℝ))
        (fun _ => (1 : ℝ)) x := by
  unfold bilinearMLP bilinearUnit
  rw [EuclideanSpace.norm_sq_eq, Fin.sum_univ_two, Fin.sum_univ_two]
  simp [EuclideanSpace.inner_single_left, Real.norm_eq_abs, sq]

/-- **Exact Degree-2 quadratic / bilinear Realization of `euclidAnnulus r₁ r₂`:**
For ALL `0 < r₁ < r₂` and ALL `x : EuclideanSpace ℝ (Fin 2)`,
`x ∈ euclidAnnulus r₁ r₂ ↔ IsStrictWinner (quadAnnulusLogit r₁ r₂) 1 x`! -/
theorem euclidAnnulus_eq_quad_strictWinner {r₁ r₂ : ℝ} (hr₁ : 0 < r₁) (hr : r₁ < r₂)
    (x : EuclideanSpace ℝ (Fin 2)) :
    x ∈ euclidAnnulus r₁ r₂ ↔ IsStrictWinner (quadAnnulusLogit r₁ r₂) 1 x := by
  have hr₂ : 0 < r₂ := lt_trans hr₁ hr
  have hnx : 0 ≤ ‖x‖ := norm_nonneg x
  constructor
  · intro hx j hj
    fin_cases j
    · simp only [quadAnnulusLogit]; nlinarith [hx.1]
    · exact absurd rfl hj
    · simp only [quadAnnulusLogit]; nlinarith [hx.2]
  · intro hwin
    have h0 : r₁ ^ 2 - ‖x‖ ^ 2 < 0 := hwin 0 (by decide)
    have h2 : ‖x‖ ^ 2 - r₂ ^ 2 < 0 := hwin 2 (by decide)
    exact ⟨by nlinarith, by nlinarith⟩

/-- **Complete Quadratic-vs-Linear `H₁` Annulus Realizability Separation (`quadAnnulus_realizes_h1_annulus`):**
For every `0 < r₁` and `√2 · r₁ < r₂`, `euclidAnnulus r₁ r₂` is:
1. Realized identically as the strict-winner cell of the 3-class degree-2 quadratic/bilinear classifier
   `quadAnnulusLogit r₁ r₂`;
2. Path-connected (`β₀ = 1`, invisible to `H₀`);
3. Impossible for ANY linear `StrictGreedyCell` or `ClosedGreedyCell`;
4. Equipped with 4 convex open slices covering `euclidAnnulus (√2 · r₁) r₂` whose Čech nerve is the
   hollow 4-cycle `C₄` with nontrivial `H₁` cocycle! -/
theorem quadAnnulus_realizes_h1_annulus {r₁ r₂ : ℝ} (hr₁ : 0 < r₁)
    (hr : Real.sqrt 2 * r₁ < r₂) :
    ({x : EuclideanSpace ℝ (Fin 2) | IsStrictWinner (quadAnnulusLogit r₁ r₂) 1 x} =
        euclidAnnulus r₁ r₂) ∧
    IsPathConnected (euclidAnnulus r₁ r₂) ∧
    (∀ (K : Type) (a : K → EuclideanSpace ℝ (Fin 2)) (c : K → ℝ) (k : K),
      StrictGreedyCell a c k ≠ euclidAnnulus r₁ r₂ ∧
      ClosedGreedyCell a c k ≠ euclidAnnulus r₁ r₂) ∧
    (euclidAnnulus (Real.sqrt 2 * r₁) r₂ ⊆ ⋃ i : Fin 4, euclidAnnulusChart r₁ r₂ i) ∧
    IsHollowCycleNerve (by decide : 0 < 4) (euclidAnnulusChart r₁ r₂) ∧
    ¬ IsExact (cycleGraph 4 (by decide)) (fun _ => (1 : ℝ)) := by
  have hr12 : r₁ < r₂ := by
    have h1lt : (1 : ℝ) < Real.sqrt 2 := by rw [Real.lt_sqrt (by norm_num : (0 : ℝ) ≤ 1)]; norm_num
    nlinarith
  have hnerve := euclidAnnulusChart_isHollowCycleNerve hr₁ hr
  exact ⟨Set.ext fun x => (euclidAnnulus_eq_quad_strictWinner hr₁ hr12 x).symm,
    euclidAnnulus_isPathConnected hr₁ hr12,
    fun _ a c k => ⟨euclidAnnulus_not_strictGreedyCell a c k hr₁ hr12,
      euclidAnnulus_not_closedGreedyCell a c k hr₁ hr12⟩,
    euclidAnnulusChart_covers_subAnnulus hr₁, hnerve,
    (hollow_cycle_nerve_h1_obstruction (le_refl 4) hnerve).2.1⟩

/-- 1-hidden-layer 4-neuron ReLU realization of the 2-D `L₁` norm `|x 0| + |x 1|`. -/
noncomputable def reluL1Norm (x : Fin 2 → ℝ) : ℝ :=
  max 0 (x 0) + max 0 (-x 0) + max 0 (x 1) + max 0 (-x 1)

theorem reluL1Norm_eq_abs_add (x : Fin 2 → ℝ) :
    reluL1Norm x = |x 0| + |x 1| := by
  unfold reluL1Norm
  have habs : ∀ t : ℝ, max 0 t + max 0 (-t) = |t| := fun t => by
    rcases le_total 0 t with ht | ht
    · rw [max_eq_right ht, max_eq_left (by linarith), abs_of_nonneg ht]; ring
    · rw [max_eq_left ht, max_eq_right (by linarith), abs_of_nonpos ht]; ring
  linarith [habs (x 0), habs (x 1)]

/-- Exact 45° `L₁`–`L∞` identity: `|a| + |b| = max |a + b| |a - b|`. -/
theorem abs_add_eq_max_rot (a b : ℝ) :
    |a| + |b| = max |a + b| |a - b| := by
  rcases le_total 0 a with ha | ha <;> rcases le_total 0 b with hb | hb
  · rw [abs_of_nonneg ha, abs_of_nonneg hb,
      max_eq_left (by rw [abs_of_nonneg (by linarith : 0 ≤ a + b)]; exact abs_le.mpr ⟨by linarith, by linarith⟩),
      abs_of_nonneg (by linarith : 0 ≤ a + b)]
  · rw [abs_of_nonneg ha, abs_of_nonpos hb,
      max_eq_right (by rw [abs_of_nonneg (by linarith : 0 ≤ a - b)]; exact abs_le.mpr ⟨by linarith, by linarith⟩),
      abs_of_nonneg (by linarith : 0 ≤ a - b)]; ring
  · rw [abs_of_nonpos ha, abs_of_nonneg hb,
      max_eq_right (by rw [abs_of_nonpos (by linarith : a - b ≤ 0)]; exact abs_le.mpr ⟨by linarith, by linarith⟩),
      abs_of_nonpos (by linarith : a - b ≤ 0)]; ring
  · rw [abs_of_nonpos ha, abs_of_nonpos hb,
      max_eq_left (by rw [abs_of_nonpos (by linarith : a + b ≤ 0)]; exact abs_le.mpr ⟨by linarith, by linarith⟩),
      abs_of_nonpos (by linarith : a + b ≤ 0)]; ring

/-- 2-D `L₁` (diamond) annulus `{x : Fin 2 → ℝ | r₁ < reluL1Norm x ∧ reluL1Norm x < r₂}`. -/
def diamondAnnulus (r₁ r₂ : ℝ) : Set (Fin 2 → ℝ) :=
  {x : Fin 2 → ℝ | r₁ < reluL1Norm x ∧ reluL1Norm x < r₂}

/-- 3-class 1-hidden-layer 4-neuron ReLU classifier realizing `diamondAnnulus r₁ r₂`. -/
noncomputable def reluAnnulusLogit (r₁ r₂ : ℝ) : Fin 3 → (Fin 2 → ℝ) → ℝ
  | ⟨0, _⟩ => fun x => r₁ - reluL1Norm x
  | ⟨1, _⟩ => fun _ => 0
  | ⟨2, _⟩ => fun x => reluL1Norm x - r₂

/-- Explicit linear 45° homeomorphism `(x₀, x₁) ↦ (x₀ + x₁, x₀ - x₁)` intertwining `diamondAnnulus`
and `boxAnnulus`. -/
noncomputable def rot45Homeomorph : (Fin 2 → ℝ) ≃ₜ (Fin 2 → ℝ) where
  toFun := fun x => ![x 0 + x 1, x 0 - x 1]
  invFun := fun y => ![(y 0 + y 1) / 2, (y 0 - y 1) / 2]
  left_inv := fun x => funext fun i => by fin_cases i <;> simp
  right_inv := fun y => funext fun i => by fin_cases i <;> simp <;> ring
  continuous_toFun := continuous_pi fun i => by
    fin_cases i
    · exact Continuous.add (continuous_apply 0) (continuous_apply 1)
    · exact Continuous.sub (continuous_apply 0) (continuous_apply 1)
  continuous_invFun := continuous_pi fun i => by
    fin_cases i
    · exact (Continuous.add (continuous_apply 0) (continuous_apply 1)).div_const 2
    · exact (Continuous.sub (continuous_apply 0) (continuous_apply 1)).div_const 2

private theorem rot45Homeomorph_apply (x : Fin 2 → ℝ) :
    rot45Homeomorph x = ![x 0 + x 1, x 0 - x 1] := rfl

theorem diamondAnnulus_eq_preimage_boxAnnulus (r₁ r₂ : ℝ) :
    diamondAnnulus r₁ r₂ = rot45Homeomorph ⁻¹' boxAnnulus r₁ r₂ := by
  ext x
  simp only [diamondAnnulus, boxAnnulus, normAnnulus, Set.mem_preimage, Set.mem_setOf_eq,
    pi_fin2_norm_eq', rot45Homeomorph_apply, Matrix.cons_val_zero, Matrix.cons_val_one,
    reluL1Norm_eq_abs_add, abs_add_eq_max_rot]

theorem diamondAnnulus_eq_relu_strictWinner (r₁ r₂ : ℝ) (x : Fin 2 → ℝ) :
    x ∈ diamondAnnulus r₁ r₂ ↔ IsStrictWinner (reluAnnulusLogit r₁ r₂) 1 x := by
  constructor
  · intro hx j hj
    fin_cases j
    · simp only [reluAnnulusLogit]; linarith [hx.1]
    · exact absurd rfl hj
    · simp only [reluAnnulusLogit]; linarith [hx.2]
  · intro hwin
    have h0 : r₁ - reluL1Norm x < 0 := hwin 0 (by decide)
    have h2 : reluL1Norm x - r₂ < 0 := hwin 2 (by decide)
    exact ⟨by linarith, by linarith⟩

/-- **Complete 1-Layer 4-Neuron ReLU `H₁` Annulus Theorem (`diamondAnnulus_complete_h1_theorem`):**
For EVERY `0 < r₁ < r₂`, the 1-hidden-layer 4-neuron ReLU decision cell `diamondAnnulus r₁ r₂` is:
1. Realized identically by `reluAnnulusLogit r₁ r₂` (4 ReLU neurons, depth 1);
2. Path-connected (`β₀ = 1`, invisible to `H₀` disconnection) and strictly non-convex;
3. Covered **100% identically** by 4 convex open sets (`rot45Homeomorph ⁻¹' boxAnnulusChart r₁ r₂ i`)
   whose Čech nerve is the exact hollow 4-cycle `C₄` with zero 2-simplices and a non-exact unit
   1-cocycle forcing irreducible harmonic energy `≥ 4`! -/
theorem diamondAnnulus_complete_h1_theorem {r₁ r₂ : ℝ} (hr₁ : 0 < r₁) (hr : r₁ < r₂) :
    let U : Fin 4 → Set (Fin 2 → ℝ) := fun i => rot45Homeomorph ⁻¹' boxAnnulusChart r₁ r₂ i
    ({x : Fin 2 → ℝ | IsStrictWinner (reluAnnulusLogit r₁ r₂) 1 x} = diamondAnnulus r₁ r₂) ∧
    IsPathConnected (diamondAnnulus r₁ r₂) ∧
    ¬ Convex ℝ (diamondAnnulus r₁ r₂) ∧
    (∀ i : Fin 4, IsOpen (U i) ∧ Convex ℝ (U i)) ∧
    (⋃ i : Fin 4, U i) = diamondAnnulus r₁ r₂ ∧
    IsHollowCycleNerve (by decide : 0 < 4) U ∧
    ¬ IsExact (cycleGraph 4 (by decide)) (fun _ => (1 : ℝ)) := by
  intro U
  have hpre_eq_img : ∀ S : Set (Fin 2 → ℝ), rot45Homeomorph ⁻¹' S = rot45Homeomorph.symm '' S :=
    fun S => (rot45Homeomorph.image_symm_eq_preimage S).symm
  have hU_img : U = fun i => rot45Homeomorph.symm '' boxAnnulusChart r₁ r₂ i :=
    funext fun i => hpre_eq_img _
  have hdiam_img : diamondAnnulus r₁ r₂ = rot45Homeomorph.symm '' boxAnnulus r₁ r₂ := by
    rw [diamondAnnulus_eq_preimage_boxAnnulus, hpre_eq_img]
  have hnerve_U : IsHollowCycleNerve (by decide : 0 < 4) U := by
    rw [hU_img]
    exact (hollow_cycle_nerve_homeomorph_iff (by decide : 0 < 4) rot45Homeomorph.symm
      (boxAnnulusChart r₁ r₂)).1.mpr (boxAnnulusChart_isHollowCycleNerve hr₁ hr)
  have hrot_comb : ∀ (x y : Fin 2 → ℝ) (α β : ℝ),
      rot45Homeomorph (α • x + β • y) = α • rot45Homeomorph x + β • rot45Homeomorph y :=
    fun x y α β => funext fun i => by fin_cases i <;> simp [rot45Homeomorph] <;> ring
  refine ⟨Set.ext fun x => (diamondAnnulus_eq_relu_strictWinner r₁ r₂ x).symm,
    hdiam_img ▸ (boxAnnulus_isPathConnected hr₁ hr).image rot45Homeomorph.symm.continuous,
    ?_, fun i => ?_, ?_, hnerve_U, (hollow_cycle_nerve_h1_obstruction (le_refl 4) hnerve_U).2.1⟩
  · intro hconv
    refine boxAnnulus_not_convex hr₁ hr fun y₁ hy₁ y₂ hy₂ α β hα hβ hαβ => ?_
    have hx₁ : rot45Homeomorph.symm y₁ ∈ diamondAnnulus r₁ r₂ := by
      rw [diamondAnnulus_eq_preimage_boxAnnulus]; simpa using hy₁
    have hx₂ : rot45Homeomorph.symm y₂ ∈ diamondAnnulus r₁ r₂ := by
      rw [diamondAnnulus_eq_preimage_boxAnnulus]; simpa using hy₂
    have hmid := hconv hx₁ hx₂ hα hβ hαβ
    rwa [diamondAnnulus_eq_preimage_boxAnnulus, Set.mem_preimage, hrot_comb,
      rot45Homeomorph.apply_symm_apply, rot45Homeomorph.apply_symm_apply] at hmid
  · have hbc := boxAnnulusChart_isOpen_and_convex r₁ r₂ i
    exact ⟨hbc.1.preimage rot45Homeomorph.continuous, fun x hx y hy α β hα hβ hαβ => by
      simp only [U, Set.mem_preimage] at hx hy ⊢; rw [hrot_comb]; exact hbc.2 hx hy hα hβ hαβ⟩
  · rw [hU_img, (hollow_cycle_nerve_homeomorph_iff (by decide : 0 < 4) rot45Homeomorph.symm
      (boxAnnulusChart r₁ r₂)).2, boxAnnulusChart_iUnion_eq hr₁, hdiam_img]

end PositiveRealizations


/-! ## Part I.5: Simplicial Čech Nerve, `f`-Vector & Euler Characteristic -/






section SimplicialNerveEulerCharacteristic

/-- The finset of `k`-simplices (`(k + 1)`-element subsets with nonempty intersection) in the Čech
nerve of a finite cover `U : ι → Set X`. -/
def nerveSimplices {X ι : Type*} [Fintype ι] [DecidableEq ι] (U : ι → Set X) (k : ℕ) :
    Finset (Finset ι) :=
  @Finset.filter (Finset ι) (fun S => S.card = k + 1 ∧ CechSimplex U S) (Classical.decPred _)
    Finset.univ

private theorem mem_nerveSimplices_iff {X ι : Type*} [Fintype ι] [DecidableEq ι]
    {U : ι → Set X} {k : ℕ} {S : Finset ι} :
    S ∈ nerveSimplices U k ↔ S.card = k + 1 ∧ CechSimplex U S := by
  simp [nerveSimplices]

/-- The finset of all nonempty simplices in the Čech nerve of a finite cover `U : ι → Set X`. -/
def nerveNonemptySimplices {X ι : Type*} [Fintype ι] [DecidableEq ι] (U : ι → Set X) :
    Finset (Finset ι) :=
  @Finset.filter (Finset ι) (fun S => S.Nonempty ∧ CechSimplex U S) (Classical.decPred _)
    Finset.univ

private theorem mem_nerveNonemptySimplices_iff {X ι : Type*} [Fintype ι] [DecidableEq ι]
    {U : ι → Set X} {S : Finset ι} :
    S ∈ nerveNonemptySimplices U ↔ S.Nonempty ∧ CechSimplex U S := by
  simp [nerveNonemptySimplices]

/-- Simplicial nerve `f`-vector: `f_k(N(U)) = |{S ⊆ ι | |S| = k + 1 ∧ ⋂_{i ∈ S} U_i ≠ ∅}|`. -/
def nerveFVec {X ι : Type*} [Fintype ι] [DecidableEq ι] (U : ι → Set X) (k : ℕ) : ℕ :=
  (nerveSimplices U k).card

/-- Simplicial nerve Euler characteristic `χ(N(U)) = ∑_{k=0}^{|ι|-1} (-1)^k f_k(N(U))`. -/
def nerveEulerChar {X ι : Type*} [Fintype ι] [DecidableEq ι] (U : ι → Set X) : ℤ :=
  ∑ k ∈ Finset.range (Fintype.card ι), (-1 : ℤ) ^ k * (nerveFVec U k : ℤ)

private theorem nerveFVec_zero_eq_card {X ι : Type*} [Fintype ι] [DecidableEq ι]
    {U : ι → Set X} (hne : ∀ i : ι, (U i).Nonempty) :
    nerveFVec U 0 = Fintype.card ι := by
  classical
  unfold nerveFVec
  have hset : nerveSimplices U 0 = Finset.univ.image (fun i : ι => ({i} : Finset ι)) := by
    ext S
    simp only [mem_nerveSimplices_iff, Finset.mem_image, Finset.mem_univ, true_and]
    exact ⟨fun ⟨hc1, _⟩ => by obtain ⟨i, rfl⟩ := Finset.card_eq_one.mp hc1; exact ⟨i, rfl⟩,
      fun ⟨i, hS⟩ => hS ▸ ⟨Finset.card_singleton i, by simpa [CechSimplex] using hne i⟩⟩
  rw [hset, Finset.card_image_of_injective _ Finset.singleton_injective, Finset.card_univ]

/-- Equivalent direct sum over all nonempty Čech simplices:
`nerveEulerChar U = ∑_{S nonempty simplex} (-1)^{|S| - 1}`. -/
theorem nerveEulerChar_eq_sum_simplices {X ι : Type*} [Fintype ι] [DecidableEq ι]
    (U : ι → Set X) :
    nerveEulerChar U =
      ∑ S ∈ nerveNonemptySimplices U, (-1 : ℤ) ^ (S.card - 1) := by
  classical
  have hmaps : ∀ S ∈ nerveNonemptySimplices U, S.card - 1 ∈ Finset.range (Fintype.card ι) := fun S hS => by
    have hpos := Finset.card_pos.mpr (mem_nerveNonemptySimplices_iff.mp hS).1
    have hle := Finset.card_le_univ S
    exact Finset.mem_range.mpr (by omega)
  rw [← Finset.sum_fiberwise_of_maps_to hmaps]
  unfold nerveEulerChar nerveFVec
  refine Finset.sum_congr rfl fun k _ => ?_
  have hfilt : (nerveNonemptySimplices U).filter (fun S => S.card - 1 = k) = nerveSimplices U k := by
    ext S
    rw [Finset.mem_filter, mem_nerveNonemptySimplices_iff, mem_nerveSimplices_iff]
    exact ⟨fun ⟨⟨hne, hs⟩, hc⟩ => ⟨by have := Finset.card_pos.mpr hne; omega, hs⟩,
      fun ⟨hc, hs⟩ => ⟨⟨Finset.card_pos.mp (by omega), hs⟩, by omega⟩⟩
  rw [hfilt]
  rw [Finset.sum_congr rfl fun S hS => by rw [(mem_nerveSimplices_iff.mp hS).1, Nat.add_sub_cancel],
    Finset.sum_const, nsmul_eq_mul, mul_comm]

/-- **Contractible Simplicial Cone Theorem (`χ(Cone) = 1`):** -/
theorem nerveEulerChar_cone_one {X ι : Type*} [Fintype ι] [DecidableEq ι]
    {U : ι → Set X} (i₀ : ι) (hne : (U i₀).Nonempty)
    (hcone : ∀ S : Finset ι, CechSimplex U S → CechSimplex U (insert i₀ S)) :
    nerveEulerChar U = 1 := by
  classical
  rw [nerveEulerChar_eq_sum_simplices]
  have hsing : ({i₀} : Finset ι) ∈ nerveNonemptySimplices U :=
    mem_nerveNonemptySimplices_iff.mpr ⟨Finset.singleton_nonempty i₀, by simpa [CechSimplex] using hne⟩
  let rest := (nerveNonemptySimplices U).erase {i₀}
  rw [← Finset.add_sum_erase _ _ hsing]
  have hbase : (-1 : ℤ) ^ (({i₀} : Finset ι).card - 1) = 1 := by simp
  rw [hbase]
  let A := rest.filter fun S => i₀ ∉ S
  let B := rest.filter fun S => i₀ ∈ S
  have hsplit : ∑ S ∈ rest, (-1 : ℤ) ^ (S.card - 1) =
      (∑ S ∈ A, (-1 : ℤ) ^ (S.card - 1)) + ∑ S ∈ B, (-1 : ℤ) ^ (S.card - 1) := by
    rw [← Finset.sum_union (Finset.disjoint_filter.mpr fun _ _ h1 h2 => h1 h2)]
    congr 1; ext S; simp only [Finset.mem_union, Finset.mem_filter]; tauto
  have hB_eq : ∑ S ∈ B, (-1 : ℤ) ^ (S.card - 1) = - ∑ S ∈ A, (-1 : ℤ) ^ (S.card - 1) := by
    rw [← Finset.sum_neg_distrib]
    refine Finset.sum_bij (fun T _ => T.erase i₀) ?_ ?_ ?_ ?_
    · intro T hT
      obtain ⟨hT_rest, hi₀T⟩ := Finset.mem_filter.mp hT
      have hT_all := Finset.mem_of_mem_erase hT_rest
      have hT_ne := Finset.ne_of_mem_erase hT_rest
      have hne_er : (T.erase i₀).Nonempty := by_contra fun hempty => hT_ne (by
        rw [Finset.not_nonempty_iff_eq_empty] at hempty
        ext j; simp only [Finset.mem_singleton]
        exact ⟨fun hj => by_contra fun hne' => Finset.notMem_empty j (hempty ▸ Finset.mem_erase.mpr ⟨hne', hj⟩),
          fun h => h ▸ hi₀T⟩)
      have hsimp_er : CechSimplex U (T.erase i₀) := by
        obtain ⟨x, hx⟩ := (mem_nerveNonemptySimplices_iff.mp hT_all).2
        exact ⟨x, Set.mem_iInter₂.mpr fun j hj => Set.mem_iInter₂.mp hx j (Finset.mem_of_mem_erase hj)⟩
      exact Finset.mem_filter.mpr ⟨Finset.mem_erase.mpr
        ⟨fun h => Finset.notMem_erase i₀ T (h ▸ Finset.mem_singleton_self i₀),
          mem_nerveNonemptySimplices_iff.mpr ⟨hne_er, hsimp_er⟩⟩, Finset.notMem_erase i₀ T⟩
    · intro T₁ h1 T₂ h2 hEq
      rw [← Finset.insert_erase (Finset.mem_filter.mp h1).2,
        ← Finset.insert_erase (Finset.mem_filter.mp h2).2, hEq]
    · intro S hS
      obtain ⟨hS_rest, hi₀S⟩ := Finset.mem_filter.mp hS
      obtain ⟨hS_ne, hS_simp⟩ := mem_nerveNonemptySimplices_iff.mp (Finset.mem_of_mem_erase hS_rest)
      refine ⟨insert i₀ S, Finset.mem_filter.mpr ⟨Finset.mem_erase.mpr ⟨?_,
        mem_nerveNonemptySimplices_iff.mpr ⟨Finset.insert_nonempty i₀ S, hcone S hS_simp⟩⟩,
        Finset.mem_insert_self i₀ S⟩, Finset.erase_insert hi₀S⟩
      obtain ⟨j, hj⟩ := hS_ne
      exact fun h => hi₀S ((Finset.mem_singleton.mp (h ▸ Finset.mem_insert_of_mem hj)) ▸ hj)
    · intro T hT
      obtain ⟨hT_rest, hi₀T⟩ := Finset.mem_filter.mp hT
      have hT_ne := Finset.ne_of_mem_erase hT_rest
      have hcard_ge2 : 2 ≤ T.card := by_contra fun hlt => by
        have hpos := Finset.card_pos.mpr ⟨i₀, hi₀T⟩
        obtain ⟨a, rfl⟩ := Finset.card_eq_one.mp (by omega : T.card = 1)
        exact hT_ne ((Finset.mem_singleton.mp hi₀T) ▸ rfl)
      have hexp : T.card - 1 = ((T.erase i₀).card - 1) + 1 := by rw [Finset.card_erase_of_mem hi₀T]; omega
      rw [hexp, pow_succ]; ring
  rw [hsplit, hB_eq, add_neg_cancel, add_zero]

/-- **Contractible Star Cover Corollary (`χ(Star) = 1`):** -/
theorem nerveEulerChar_star_cover_one {X ι : Type*} [Fintype ι] [DecidableEq ι] [Nonempty ι]
    {U : ι → Set X} {x₀ : X} (hx₀ : ∀ i : ι, x₀ ∈ U i) :
    nerveEulerChar U = 1 := by
  obtain ⟨i₀⟩ := ‹Nonempty ι›
  exact nerveEulerChar_cone_one i₀ ⟨x₀, hx₀ i₀⟩ fun _ _ => ⟨x₀, Set.mem_iInter₂.mpr fun j _ => hx₀ j⟩

/-- **Hollow `n`-Cycle `H₁` Euler Characteristic (`χ(C_n) = 0`, `n ≥ 4`):** -/
theorem nerveEulerChar_hollow_cycle_zero {X : Type*} {n : ℕ} (hn4 : 4 ≤ n)
    {U : Fin n → Set X} (hnerve : IsHollowCycleNerve (by omega : 0 < n) U) :
    nerveFVec U 0 = n ∧ nerveFVec U 1 = n ∧
      (∀ k : ℕ, 2 ≤ k → nerveFVec U k = 0) ∧
      nerveEulerChar U = 0 := by
  classical
  have hn : 0 < n := by omega
  have hf0 : nerveFVec U 0 = n := by
    rw [nerveFVec_zero_eq_card fun i => let ⟨x, hx⟩ := hnerve.1 i; ⟨x, hx.1⟩, Fintype.card_fin]
  have hcyc_ne : ∀ i : Fin n, cycNext hn i ≠ i := fun i h => by
    have hval : (i.val + 1) % n = i.val := congrArg Fin.val h
    have hi := i.isLt
    by_cases hlt : i.val + 1 < n
    · rw [Nat.mod_eq_of_lt hlt] at hval; omega
    · rw [show i.val + 1 = n by omega, Nat.mod_self] at hval; omega
  have hcyc_not_inv : ∀ i : Fin n, cycNext hn (cycNext hn i) ≠ i := fun i h => by
    have hval : ((i.val + 1) % n + 1) % n = i.val := congrArg Fin.val h
    have hi := i.isLt
    by_cases h1 : i.val + 1 < n
    · rw [Nat.mod_eq_of_lt h1] at hval
      by_cases h2 : i.val + 2 < n
      · rw [Nat.mod_eq_of_lt h2] at hval; omega
      · rw [show i.val + 2 = n by omega, Nat.mod_self] at hval; omega
    · rw [show i.val + 1 = n by omega, Nat.mod_self, zero_add, Nat.mod_eq_of_lt (by omega)] at hval; omega
  have hf1 : nerveFVec U 1 = n := by
    unfold nerveFVec
    have hset : nerveSimplices U 1 =
        (Finset.univ : Finset (Fin n)).image (fun i => ({i, cycNext hn i} : Finset (Fin n))) := by
      ext S
      simp only [mem_nerveSimplices_iff, Finset.mem_image, Finset.mem_univ, true_and]
      constructor
      · rintro ⟨hc2, x, hx⟩
        obtain ⟨a, b, hab, rfl⟩ := Finset.card_eq_two.mp hc2
        have hxa := Set.mem_iInter₂.mp hx a (Finset.mem_insert_self a {b})
        have hxb := Set.mem_iInter₂.mp hx b (Finset.mem_insert_of_mem (Finset.mem_singleton_self b))
        have hadj : b = cycNext hn a ∨ a = cycNext hn b := by_contra fun hnot => by
          push Not at hnot
          exact Set.notMem_empty x ((hnerve.2 a b hab hnot.1 hnot.2) ▸ ⟨hxa, hxb⟩)
        rcases hadj with rfl | rfl
        · exact ⟨a, rfl⟩
        · exact ⟨b, Finset.pair_comm b (cycNext hn b)⟩
      · rintro ⟨i, rfl⟩
        obtain ⟨x, hx⟩ := hnerve.1 i
        exact ⟨Finset.card_pair (hcyc_ne i).symm, x, Set.mem_iInter₂.mpr fun j hj =>
          (Finset.mem_insert.mp hj).elim (fun h => h ▸ hx.1) (fun h => (Finset.mem_singleton.mp h) ▸ hx.2)⟩
    rw [hset, Finset.card_image_of_injective]
    · simp
    · intro i₁ i₂ hEq
      dsimp only at hEq
      have hm1 : i₁ ∈ ({i₂, cycNext hn i₂} : Finset (Fin n)) :=
        hEq ▸ Finset.mem_insert_self i₁ {cycNext hn i₁}
      rcases Finset.mem_insert.mp hm1 with h1 | h1
      · exact h1
      · have h1' := Finset.mem_singleton.mp h1
        have hm2 : cycNext hn i₁ ∈ ({i₂, cycNext hn i₂} : Finset (Fin n)) :=
          hEq ▸ Finset.mem_insert_of_mem (Finset.mem_singleton_self (cycNext hn i₁))
        rcases Finset.mem_insert.mp hm2 with h2 | h2
        · exact (hcyc_not_inv i₂ (h1' ▸ h2)).elim
        · exact cycNext_injective hn (Finset.mem_singleton.mp h2)
  have hfk : ∀ k : ℕ, 2 ≤ k → nerveFVec U k = 0 := fun k hk => by
    unfold nerveFVec
    rw [Finset.card_eq_zero, Finset.eq_empty_iff_forall_notMem]
    intro S hS
    obtain ⟨hcard, x, hx⟩ := mem_nerveSimplices_iff.mp hS
    obtain ⟨a, ha⟩ := Finset.card_pos.mp (by omega : 0 < S.card)
    obtain ⟨b, hb⟩ := Finset.card_pos.mp (by rw [Finset.card_erase_of_mem ha]; omega : 0 < (S.erase a).card)
    obtain ⟨c, hc⟩ := Finset.card_pos.mp
      (by rw [Finset.card_erase_of_mem hb, Finset.card_erase_of_mem ha]; omega : 0 < ((S.erase a).erase b).card)
    have hmem : x ∈ U a ∩ U b ∩ U c :=
      ⟨⟨Set.mem_iInter₂.mp hx a ha, Set.mem_iInter₂.mp hx b (Finset.mem_of_mem_erase hb)⟩,
        Set.mem_iInter₂.mp hx c (Finset.mem_of_mem_erase (Finset.mem_of_mem_erase hc))⟩
    exact Set.notMem_empty x ((hollowCycleNerve_triple_empty hn4 hnerve (Finset.ne_of_mem_erase hb).symm
      (Finset.ne_of_mem_erase hc).symm (Finset.ne_of_mem_erase (Finset.mem_of_mem_erase hc)).symm) ▸ hmem)
  refine ⟨hf0, hf1, hfk, ?_⟩
  unfold nerveEulerChar
  rw [Fintype.card_fin]
  have hsplit : Finset.range n = insert 0 (insert 1 ((Finset.range n).filter fun k => 2 ≤ k)) := by
    ext k; simp only [Finset.mem_range, Finset.mem_insert, Finset.mem_filter]; omega
  rw [hsplit, Finset.sum_insert (by simp), Finset.sum_insert (by simp),
    Finset.sum_eq_zero fun k hk => by rw [hfk k (Finset.mem_filter.mp hk).2]; simp, hf0, hf1]
  ring

/-- **Annular Decision Cells Have Euler Characteristic `χ = 0` (`HigherHomologyBettiWall` Bridge):** -/
theorem nerveEulerChar_annulus_covers_zero {r₁ r₂ : ℝ} (h₁ : 0 < r₁)
    (hsq : Real.sqrt 2 * r₁ < r₂) :
    nerveEulerChar (boxAnnulusChart r₁ r₂) = 0 ∧
      nerveEulerChar (euclidAnnulusChart r₁ r₂) = 0 := by
  have h1lt : (1 : ℝ) < Real.sqrt 2 := by rw [← Real.sqrt_one]; exact Real.sqrt_lt_sqrt zero_le_one (by norm_num)
  exact ⟨(nerveEulerChar_hollow_cycle_zero le_rfl (boxAnnulusChart_isHollowCycleNerve h₁ (by nlinarith))).2.2.2,
    (nerveEulerChar_hollow_cycle_zero le_rfl (euclidAnnulusChart_isHollowCycleNerve h₁ hsq)).2.2.2⟩

/-- **`β₀` Disjoint Islands Have Euler Characteristic `χ = β₀`:** -/
theorem nerveEulerChar_disjoint_islands_eq_card {X : Type*} {β₀ : ℕ} {U : Fin β₀ → Set X}
    (hne : ∀ i : Fin β₀, (U i).Nonempty)
    (hdisj : ∀ i j : Fin β₀, i ≠ j → U i ∩ U j = ∅) :
    nerveFVec U 0 = β₀ ∧ (∀ k : ℕ, 1 ≤ k → nerveFVec U k = 0) ∧
      nerveEulerChar U = (β₀ : ℤ) := by
  classical
  have hf0 : nerveFVec U 0 = β₀ := by rw [nerveFVec_zero_eq_card hne, Fintype.card_fin]
  have hfk : ∀ k : ℕ, 1 ≤ k → nerveFVec U k = 0 := fun k hk => by
    unfold nerveFVec
    rw [Finset.card_eq_zero, Finset.eq_empty_iff_forall_notMem]
    intro S hS
    obtain ⟨hcard, x, hx⟩ := mem_nerveSimplices_iff.mp hS
    obtain ⟨a, ha⟩ := Finset.card_pos.mp (by omega : 0 < S.card)
    obtain ⟨b, hb⟩ := Finset.card_pos.mp (by rw [Finset.card_erase_of_mem ha]; omega : 0 < (S.erase a).card)
    exact Set.notMem_empty x ((hdisj a b (Finset.ne_of_mem_erase hb).symm) ▸
      ⟨Set.mem_iInter₂.mp hx a ha, Set.mem_iInter₂.mp hx b (Finset.mem_of_mem_erase hb)⟩)
  refine ⟨hf0, hfk, ?_⟩
  unfold nerveEulerChar
  rw [Fintype.card_fin]
  cases β₀ with
  | zero => simp
  | succ m =>
    have hsplit : Finset.range (m + 1) = insert 0 ((Finset.range (m + 1)).filter fun k => 1 ≤ k) := by
      ext k; simp only [Finset.mem_range, Finset.mem_insert, Finset.mem_filter]; omega
    rw [hsplit, Finset.sum_insert (by simp),
      Finset.sum_eq_zero fun k hk => by rw [hfk k (Finset.mem_filter.mp hk).2]; simp, hf0]
    simp

/-- **Disjoint-Union Additivity of Simplicial Nerve Euler Characteristic (`χ(U ⊔ V) = χ(U) + χ(V)`):** -/
theorem nerveEulerChar_disjoint_add {X ι₁ ι₂ : Type*}
    [Fintype ι₁] [DecidableEq ι₁] [Fintype ι₂] [DecidableEq ι₂]
    {U : ι₁ → Set X} {V : ι₂ → Set X}
    (hdisj : ∀ (i : ι₁) (j : ι₂), U i ∩ V j = ∅) :
    nerveEulerChar (Sum.elim U V) = nerveEulerChar U + nerveEulerChar V := by
  classical
  rw [nerveEulerChar_eq_sum_simplices, nerveEulerChar_eq_sum_simplices, nerveEulerChar_eq_sum_simplices]
  let allU := nerveNonemptySimplices U
  let allV := nerveNonemptySimplices V
  let liftL : Finset ι₁ → Finset (ι₁ ⊕ ι₂) := fun S => S.map ⟨Sum.inl, Sum.inl_injective⟩
  let liftR : Finset ι₂ → Finset (ι₁ ⊕ ι₂) := fun S => S.map ⟨Sum.inr, Sum.inr_injective⟩
  have hdisj_img : Disjoint (allU.image liftL) (allV.image liftR) := Finset.disjoint_left.mpr fun S hSL hSR => by
    obtain ⟨S₁, hS₁, rfl⟩ := Finset.mem_image.mp hSL
    obtain ⟨S₂, _, hEq⟩ := Finset.mem_image.mp hSR
    obtain ⟨i, hi⟩ := (mem_nerveNonemptySimplices_iff.mp hS₁).1
    have hm : Sum.inl i ∈ liftR S₂ := hEq ▸ Finset.mem_map.mpr ⟨i, hi, rfl⟩
    obtain ⟨_, _, hj⟩ := Finset.mem_map.mp hm
    exact Sum.inl_ne_inr hj.symm
  have hunion : nerveNonemptySimplices (Sum.elim U V) = allU.image liftL ∪ allV.image liftR := by
    ext S
    simp only [allU, allV, Finset.mem_union, Finset.mem_image, mem_nerveNonemptySimplices_iff]
    constructor
    · rintro ⟨⟨e₀, he₀⟩, x, hx⟩
      cases e₀ with
      | inl i₀ =>
        left
        have hnoR : ∀ j, Sum.inr j ∉ S := fun j hj => Set.notMem_empty x
          ((hdisj i₀ j) ▸ ⟨Set.mem_iInter₂.mp hx (Sum.inl i₀) he₀, Set.mem_iInter₂.mp hx (Sum.inr j) hj⟩)
        refine ⟨S.preimage Sum.inl (fun _ _ _ _ h => Sum.inl_injective h),
          ⟨⟨i₀, Finset.mem_preimage.mpr he₀⟩, x,
            Set.mem_iInter₂.mpr fun i hi => Set.mem_iInter₂.mp hx (Sum.inl i) (Finset.mem_preimage.mp hi)⟩, ?_⟩
        ext e; cases e with | inl i => simp [liftL] | inr j => simp [liftL, hnoR j]
      | inr j₀ =>
        right
        have hnoL : ∀ i, Sum.inl i ∉ S := fun i hi => Set.notMem_empty x
          ((hdisj i j₀) ▸ ⟨Set.mem_iInter₂.mp hx (Sum.inl i) hi, Set.mem_iInter₂.mp hx (Sum.inr j₀) he₀⟩)
        refine ⟨S.preimage Sum.inr (fun _ _ _ _ h => Sum.inr_injective h),
          ⟨⟨j₀, Finset.mem_preimage.mpr he₀⟩, x,
            Set.mem_iInter₂.mpr fun j hj => Set.mem_iInter₂.mp hx (Sum.inr j) (Finset.mem_preimage.mp hj)⟩, ?_⟩
        ext e; cases e with | inl i => simp [liftR, hnoL i] | inr j => simp [liftR]
    · rintro (⟨S₁, ⟨hne, x, hx⟩, rfl⟩ | ⟨S₂, ⟨hne, x, hx⟩, rfl⟩)
      · exact ⟨hne.map, x, Set.mem_iInter₂.mpr fun e he => by
          obtain ⟨i, hi, rfl⟩ := Finset.mem_map.mp he; exact Set.mem_iInter₂.mp hx i hi⟩
      · exact ⟨hne.map, x, Set.mem_iInter₂.mpr fun e he => by
          obtain ⟨j, hj, rfl⟩ := Finset.mem_map.mp he; exact Set.mem_iInter₂.mp hx j hj⟩
  have hL_inj : Function.Injective liftL := fun S₁ S₂ h => by
    ext i; simpa [liftL] using Finset.ext_iff.mp h (Sum.inl i)
  have hR_inj : Function.Injective liftR := fun S₁ S₂ h => by
    ext j; simpa [liftR] using Finset.ext_iff.mp h (Sum.inr j)
  rw [hunion, Finset.sum_union hdisj_img,
    Finset.sum_image (fun _ _ _ _ h => hL_inj h), Finset.sum_image (fun _ _ _ _ h => hR_inj h)]
  congr 1 <;> refine Finset.sum_congr rfl fun _ _ => by simp [liftL, liftR]

/-- **Homeomorphism Invariance of the Full Simplicial Nerve `f`-Vector & Euler Characteristic:** -/
theorem nerveEulerChar_homeomorph_invariant {X Y ι : Type*}
    [TopologicalSpace X] [TopologicalSpace Y] [Fintype ι] [DecidableEq ι]
    (h : X ≃ₜ Y) (U : ι → Set X) :
    (∀ k : ℕ, nerveFVec (fun i => h '' U i) k = nerveFVec U k) ∧
      nerveEulerChar (fun i => h '' U i) = nerveEulerChar U := by
  have hsimp_iff : ∀ S : Finset ι, CechSimplex (fun i => h '' U i) S ↔ CechSimplex U S := fun S =>
    ⟨fun ⟨y, hy⟩ => ⟨h.symm y, Set.mem_iInter₂.mpr fun i hi => by
        obtain ⟨x, hx, hxy⟩ := Set.mem_iInter₂.mp hy i hi; simpa [← hxy] using hx⟩,
      fun ⟨x, hx⟩ => ⟨h x, Set.mem_iInter₂.mpr fun i hi => ⟨x, Set.mem_iInter₂.mp hx i hi, rfl⟩⟩⟩
  have hfvec : ∀ k, nerveFVec (fun i => h '' U i) k = nerveFVec U k := fun k => by
    unfold nerveFVec nerveSimplices; congr 1; ext S; simp [hsimp_iff S]
  exact ⟨hfvec, Finset.sum_congr rfl fun k _ => by rw [hfvec k]⟩

/-- **Contractive Residual-Stack Invariance of `f`-Vector & Euler Characteristic:** -/
theorem nerveEulerChar_resStack_invariant {X ι : Type*}
    [NormedAddCommGroup X] [CompleteSpace X] [Fintype ι] [DecidableEq ι]
    (blocks : List ((X → X) × ℝ))
    (h : ∀ b ∈ blocks, 0 ≤ b.2 ∧ b.2 < 1 ∧ ∀ x y : X, ‖b.1 x - b.1 y‖ ≤ b.2 * ‖x - y‖)
    (U : ι → Set X) :
    (∀ k : ℕ, nerveFVec (fun i => evalResStack (blocks.map Prod.fst) '' U i) k = nerveFVec U k) ∧
      nerveEulerChar (fun i => evalResStack (blocks.map Prod.fst) '' U i) = nerveEulerChar U := by
  let e := evalResStackHomeomorph blocks h
  have hfun : (fun i => evalResStack (blocks.map Prod.fst) '' U i) = fun i => e '' U i := by
    funext i; ext y; simp [e, evalResStackHomeomorph_apply]
  rw [hfun]
  exact nerveEulerChar_homeomorph_invariant e U

end SimplicialNerveEulerCharacteristic



/-! ## Part I.6: Local Čech-Nerve Constancy on Positive-Margin Basins -/

section LocalNerveConstancy

/-- Strict winner cell of class `c : Fin C` for parameterized scores `f : Θ → X → Fin C → ℝ`. -/
def strictWinnerSet {Θ X : Type*} {C : ℕ} (f : Θ → X → Fin C → ℝ) (θ : Θ) (c : Fin C) : Set X :=
  {x : X | ∀ j : Fin C, j ≠ c → f θ x j < f θ x c}

/-- Uniform positive margin `η` on a domain `K ⊆ X` at parameter `θ`: every `x ∈ K` has a class
`c` beating all rivals by at least `η`. -/
def HasUniformMarginOn {Θ X : Type*} {C : ℕ} (f : Θ → X → Fin C → ℝ) (θ : Θ) (K : Set X)
    (η : ℝ) : Prop :=
  ∀ x ∈ K, ∃ c : Fin C, ∀ j : Fin C, j ≠ c → η ≤ f θ x c - f θ x j

/-- Finite simplicial Čech decision nerve on `K` for cover `U : I → Set X`: simplex `σ : Finset I`
is realized in class `c` at parameter `θ` iff `K ∩ strictWinnerSet f θ c ∩ ⋂_{i ∈ σ} U i` is
nonempty. -/
def CechDecisionSimplex {Θ X I : Type*} {C : ℕ} (f : Θ → X → Fin C → ℝ) (θ : Θ) (K : Set X)
    (U : I → Set X) (c : Fin C) (σ : Finset I) : Prop :=
  (K ∩ strictWinnerSet f θ c ∩ ⋂ i ∈ σ, U i).Nonempty

/-- Restricted boundary adjacency nerve edge on `K` between classes `c₁` and `c₂` at parameter `θ`. -/
def RestrictedBoundaryAdj {Θ X : Type*} [TopologicalSpace X] {C : ℕ}
    (f : Θ → X → Fin C → ℝ) (θ : Θ) (K : Set X) (c₁ c₂ : Fin C) : Prop :=
  (closure (K ∩ strictWinnerSet f θ c₁) ∩ closure (K ∩ strictWinnerSet f θ c₂)).Nonempty

/-- Bridge to `IsStrictWinner`: `x ∈ strictWinnerSet f θ c` is definitionally
`IsStrictWinner (fun j y => f θ y j) c x`. -/
theorem mem_strictWinnerSet_iff_isStrictWinner {Θ X : Type*} {C : ℕ}
    (f : Θ → X → Fin C → ℝ) (θ : Θ) (c : Fin C) (x : X) :
    x ∈ strictWinnerSet f θ c ↔ IsStrictWinner (fun j y => f θ y j) c x :=
  Iff.rfl

/-- Strict winners are unique: a point cannot belong to two distinct strict winner cells. -/
theorem strictWinnerSet_unique {Θ X : Type*} {C : ℕ}
    {f : Θ → X → Fin C → ℝ} {θ : Θ} {c₁ c₂ : Fin C} {x : X}
    (h1 : x ∈ strictWinnerSet f θ c₁) (h2 : x ∈ strictWinnerSet f θ c₂) :
    c₁ = c₂ := by
  by_contra hne
  have hlt1 := h1 c₂ (Ne.symm hne)
  have hlt2 := h2 c₁ hne
  linarith

/-- Uniform score drift strictly below `η₀ / 2` preserves every strict winner, every restricted
strict cell, every finite Čech decision simplex, and every restricted boundary adjacency on `K`. -/
theorem nerve_constancy_of_uniform_score_drift {Θ X I : Type*} [TopologicalSpace X] {C : ℕ}
    (f : Θ → X → Fin C → ℝ) {K : Set X} {θ₀ θ : Θ} {η₀ : ℝ}
    (hη : 0 < η₀) (hm : HasUniformMarginOn f θ₀ K η₀)
    (hdrift : ∀ x ∈ K, ∀ c : Fin C, |f θ x c - f θ₀ x c| < η₀ / 2) :
    (∀ x ∈ K, ∀ c : Fin C, x ∈ strictWinnerSet f θ c ↔ x ∈ strictWinnerSet f θ₀ c) ∧
      (∀ c : Fin C, K ∩ strictWinnerSet f θ c = K ∩ strictWinnerSet f θ₀ c) ∧
      (∀ (U : I → Set X) (c : Fin C) (σ : Finset I),
        CechDecisionSimplex f θ K U c σ ↔ CechDecisionSimplex f θ₀ K U c σ) ∧
      (∀ c₁ c₂ : Fin C,
        RestrictedBoundaryAdj f θ K c₁ c₂ ↔ RestrictedBoundaryAdj f θ₀ K c₁ c₂) := by
  have hwin : ∀ x ∈ K, ∀ c : Fin C, x ∈ strictWinnerSet f θ c ↔ x ∈ strictWinnerSet f θ₀ c := by
    intro x hx c
    obtain ⟨c₀, hc₀⟩ := hm x hx
    have h0 : x ∈ strictWinnerSet f θ₀ c₀ := fun j hj => by linarith [hc₀ j hj]
    have h1 : x ∈ strictWinnerSet f θ c₀ := by
      intro j hj
      have hgap := hc₀ j hj
      have hd_c := abs_lt.mp (hdrift x hx c₀)
      have hd_j := abs_lt.mp (hdrift x hx j)
      linarith
    constructor
    · intro hc
      have heq : c = c₀ := strictWinnerSet_unique hc h1
      rwa [heq]
    · intro hc
      have heq : c = c₀ := strictWinnerSet_unique hc h0
      rwa [heq]
  have hcells : ∀ c : Fin C, K ∩ strictWinnerSet f θ c = K ∩ strictWinnerSet f θ₀ c := by
    intro c
    ext x
    simp only [Set.mem_inter_iff]
    exact and_congr_right (fun hx => hwin x hx c)
  refine ⟨hwin, hcells, ?_, ?_⟩
  · intro U c σ
    unfold CechDecisionSimplex
    rw [hcells c]
  · intro c₁ c₂
    unfold RestrictedBoundaryAdj
    rw [hcells c₁, hcells c₂]

/-- Tube-lemma uniform score continuity on a compact domain `K`: for any jointly continuous
`f : Θ → X → Fin C → ℝ`, parameter `θ₀`, and `ε > 0`, there is an open metric ball `ball θ₀ ρ`
(`ρ > 0`) on which `|f θ x c - f θ₀ x c| < ε` uniformly across all `x ∈ K` and `c : Fin C`. -/
theorem exists_ball_uniform_score_drift_on_compact {Θ X : Type*}
    [PseudoMetricSpace Θ] [TopologicalSpace X] {C : ℕ}
    (f : Θ → X → Fin C → ℝ)
    (hf : ∀ c : Fin C, Continuous (fun p : Θ × X => f p.1 p.2 c))
    {K : Set X} (hK : IsCompact K) (θ₀ : Θ) {ε : ℝ} (hε : 0 < ε) :
    ∃ ρ : ℝ, 0 < ρ ∧
      ∀ θ ∈ Metric.ball θ₀ ρ, ∀ x ∈ K, ∀ c : Fin C, |f θ x c - f θ₀ x c| < ε := by
  by_cases hC0 : C = 0
  · subst hC0
    exact ⟨1, zero_lt_one, fun _ _ _ _ c => Fin.elim0 c⟩
  have hC_pos : 0 < C := Nat.pos_of_ne_zero hC0
  have hC_ne : (Finset.univ : Finset (Fin C)).Nonempty :=
    Finset.univ_nonempty_iff.mpr (Fin.pos_iff_nonempty.mp hC_pos)
  have hpt : ∀ x : X, ∃ r : ℝ, ∃ V : Set X,
      0 < r ∧ IsOpen V ∧ x ∈ V ∧
        ∀ θ ∈ Metric.ball θ₀ r, ∀ y ∈ V, ∀ c : Fin C, |f θ y c - f θ₀ x c| < ε / 2 := by
    intro x
    have hper : ∀ c : Fin C, ∃ r : ℝ, ∃ V : Set X,
        0 < r ∧ IsOpen V ∧ x ∈ V ∧
          ∀ θ ∈ Metric.ball θ₀ r, ∀ y ∈ V, |f θ y c - f θ₀ x c| < ε / 2 := by
      intro c
      have hcont : ContinuousAt (fun p : Θ × X => f p.1 p.2 c) (θ₀, x) := (hf c).continuousAt
      have hmem : (fun p : Θ × X => f p.1 p.2 c) ⁻¹' Metric.ball (f θ₀ x c) (ε / 2) ∈
          nhds (θ₀, x) :=
        hcont.preimage_mem_nhds (Metric.ball_mem_nhds _ (half_pos hε))
      rw [nhds_prod_eq] at hmem
      have hbasis := (Metric.nhds_basis_ball (x := θ₀)).prod (nhds_basis_opens x)
      rcases hbasis.mem_iff.mp hmem with ⟨⟨r, V⟩, ⟨hr, hxV, hVopen⟩, hsub⟩
      refine ⟨r, V, hr, hVopen, hxV, fun θ hθ y hy => ?_⟩
      have hpair : (θ, y) ∈ Metric.ball θ₀ r ×ˢ V := ⟨hθ, hy⟩
      have hball := hsub hpair
      simpa [Set.mem_preimage, Metric.mem_ball, Real.dist_eq] using hball
    choose rc Vc hrc hVopen hxV hbound using hper
    let r : ℝ := Finset.univ.inf' hC_ne rc
    let V : Set X := ⋂ c : Fin C, Vc c
    have hr_pos : 0 < r := (Finset.lt_inf'_iff hC_ne).mpr (fun c _ => hrc c)
    have hV_open : IsOpen V := isOpen_iInter_of_finite hVopen
    have hx_mem : x ∈ V := Set.mem_iInter.mpr hxV
    refine ⟨r, V, hr_pos, hV_open, hx_mem, fun θ hθ y hy c => ?_⟩
    have hθc : θ ∈ Metric.ball θ₀ (rc c) :=
      Metric.ball_subset_ball (Finset.inf'_le rc (Finset.mem_univ c)) hθ
    have hyc : y ∈ Vc c := Set.mem_iInter.mp hy c
    exact hbound c θ hθc y hyc
  choose r V hr_pos hV_open hx_mem hbound using hpt
  have hcov : K ⊆ ⋃ x : X, V x := fun x _ => Set.mem_iUnion.mpr ⟨x, hx_mem x⟩
  rcases hK.elim_finite_subcover V hV_open hcov with ⟨s, hs⟩
  by_cases hs_empty : s = ∅
  · subst hs_empty
    refine ⟨1, zero_lt_one, fun _ _ y hy _ => ?_⟩
    have hmem := hs hy
    simp at hmem
  have hs_ne : s.Nonempty := Finset.nonempty_iff_ne_empty.mpr hs_empty
  let ρ : ℝ := s.inf' hs_ne r
  have hρ_pos : 0 < ρ := (Finset.lt_inf'_iff hs_ne).mpr (fun x _ => hr_pos x)
  refine ⟨ρ, hρ_pos, fun θ hθ y hy c => ?_⟩
  rcases Set.mem_iUnion₂.mp (hs hy) with ⟨x, hxs, hyV⟩
  have hρ_le : ρ ≤ r x := Finset.inf'_le r hxs
  have hθx : θ ∈ Metric.ball θ₀ (r x) := Metric.ball_subset_ball hρ_le hθ
  have hθ0x : θ₀ ∈ Metric.ball θ₀ (r x) := Metric.mem_ball_self (hr_pos x)
  have h1 := hbound x θ hθx y hyV c
  have h2 := hbound x θ₀ hθ0x y hyV c
  have htri : |f θ y c - f θ₀ y c| ≤ |f θ y c - f θ₀ x c| + |f θ₀ y c - f θ₀ x c| := by
    have heq : f θ y c - f θ₀ y c = (f θ y c - f θ₀ x c) + -(f θ₀ y c - f θ₀ x c) := by ring
    rw [heq]
    calc |(f θ y c - f θ₀ x c) + -(f θ₀ y c - f θ₀ x c)|
        ≤ |f θ y c - f θ₀ x c| + |-(f θ₀ y c - f θ₀ x c)| := abs_add_le _ _
      _ = |f θ y c - f θ₀ x c| + |f θ₀ y c - f θ₀ x c| := by rw [abs_neg]
  linarith

/-- **MAIN THEOREM 1 — Local Čech-Nerve Constancy on Positive-Margin Parameter Basins:**
For jointly continuous scores `f : Θ → X → Fin C → ℝ` on compact `K`, any parameter `θ₀` with
uniform positive margin `η₀ > 0` lies inside an open metric ball `ball θ₀ ρ` (`ρ > 0`) on which
every strict decision cell on `K` and the entire finite simplicial Čech decision nerve are
identically constant! -/
theorem local_nerve_constancy_on_positive_margin_basin {Θ X I : Type*}
    [PseudoMetricSpace Θ] [TopologicalSpace X] {C : ℕ}
    (f : Θ → X → Fin C → ℝ)
    (hf : ∀ c : Fin C, Continuous (fun p : Θ × X => f p.1 p.2 c))
    {K : Set X} (hK : IsCompact K) (θ₀ : Θ) {η₀ : ℝ}
    (hη : 0 < η₀) (hm : HasUniformMarginOn f θ₀ K η₀) :
    ∃ ρ : ℝ, 0 < ρ ∧
      ∀ θ ∈ Metric.ball θ₀ ρ,
        (∀ c : Fin C, K ∩ strictWinnerSet f θ c = K ∩ strictWinnerSet f θ₀ c) ∧
        (∀ (U : I → Set X) (c : Fin C) (σ : Finset I),
          CechDecisionSimplex f θ K U c σ ↔ CechDecisionSimplex f θ₀ K U c σ) := by
  obtain ⟨ρ, hρ_pos, hdrift⟩ :=
    exists_ball_uniform_score_drift_on_compact f hf hK θ₀ (half_pos hη)
  refine ⟨ρ, hρ_pos, fun θ hθ => ?_⟩
  have hconst := nerve_constancy_of_uniform_score_drift (I := I) f hη hm (hdrift θ hθ)
  exact ⟨hconst.2.1, hconst.2.2.1⟩

/-- **Quantitative Lipschitz Parameter-Basin Nerve Constancy (`ρ = η₀ / (2 L_θ)`):**
When `f` is `L_θ`-Lipschitz in `θ` uniformly on `K` (`0 < L_θ`), every `θ` in the explicit open
ball `Metric.ball θ₀ (η₀ / (2 L_θ))` preserves all strict cells and the entire finite Čech
decision nerve identically (without requiring compactness of `K`). -/
theorem lipschitz_parameter_basin_nerve_constancy {Θ X I : Type*}
    [PseudoMetricSpace Θ] {C : ℕ}
    (f : Θ → X → Fin C → ℝ) {K : Set X} (θ₀ : Θ) {η₀ L_θ : ℝ}
    (hη : 0 < η₀) (hL : 0 < L_θ) (hm : HasUniformMarginOn f θ₀ K η₀)
    (hLip : ∀ θ : Θ, ∀ x ∈ K, ∀ c : Fin C, |f θ x c - f θ₀ x c| ≤ L_θ * dist θ θ₀) :
    ∀ θ ∈ Metric.ball θ₀ (η₀ / (2 * L_θ)),
      (∀ c : Fin C, K ∩ strictWinnerSet f θ c = K ∩ strictWinnerSet f θ₀ c) ∧
      (∀ (U : I → Set X) (c : Fin C) (σ : Finset I),
        CechDecisionSimplex f θ K U c σ ↔ CechDecisionSimplex f θ₀ K U c σ) := by
  intro θ hθ
  rw [Metric.mem_ball] at hθ
  have hdrift : ∀ x ∈ K, ∀ c : Fin C, |f θ x c - f θ₀ x c| < η₀ / 2 := by
    intro x hx c
    have h1 := hLip θ x hx c
    have h2 : L_θ * dist θ θ₀ < L_θ * (η₀ / (2 * L_θ)) := mul_lt_mul_of_pos_left hθ hL
    have h3 : L_θ * (η₀ / (2 * L_θ)) = η₀ / 2 := by
      field_simp [hL.ne']
    linarith
  letI : TopologicalSpace X := ⊥
  have hconst := nerve_constancy_of_uniform_score_drift (I := I) f hη hm hdrift
  exact ⟨hconst.2.1, hconst.2.2.1⟩

end LocalNerveConstancy

/-! ## Part II.1: Arbitrary-Dimension Hollow-Simplex Nerve Obstruction (∂Δ^{k+1}) -/






section HollowSimplexSphereObstruction

/-- A `(k + 2)`-chart cover `U : Fin (k + 2) → Set X` has the combinatorial hollow `(k + 1)`-simplex
Čech nerve `∂Δ^{k+1}` iff every proper nonempty subset has nonempty intersection while the full
`(k + 2)`-fold intersection is empty. -/
def IsHollowSimplexNerve {X : Type*} {k : ℕ} (U : Fin (k + 2) → Set X) : Prop :=
  (∀ S : Finset (Fin (k + 2)), S.Nonempty → S ≠ Finset.univ → CechSimplex U S) ∧
  (⋂ i : Fin (k + 2), U i) = ∅

/-- Explicit `ℝ^{k+1}` open-convex half-space cover realizing `∂Δ^{k+1}` on `ℝ^{k+1} \ {0}`:
for `j < k + 1`, `U_j = {x | 0 < x j}`; for `i = k + 1`, `U_{k+1} = {x | ∑ j, x j < 0}`. -/
def hollowSphereChart (k : ℕ) (i : Fin (k + 2)) : Set (Fin (k + 1) → ℝ) :=
  if h : i.val < k + 1 then
    {x : Fin (k + 1) → ℝ | 0 < x ⟨i.val, h⟩}
  else
    {x : Fin (k + 1) → ℝ | ∑ j : Fin (k + 1), x j < 0}

/-- In a hollow `(k + 1)`-simplex nerve, the top `(k + 1)`-simplex `Finset.univ` is not realized. -/
theorem hollowSimplexNerve_not_cechSimplex_univ {X : Type*} {k : ℕ} {U : Fin (k + 2) → Set X}
    (hU : IsHollowSimplexNerve U) : ¬ CechSimplex U Finset.univ := by
  rintro ⟨x, hx⟩
  simp only [Set.mem_iInter, Finset.mem_univ, forall_const] at hx
  exact Set.notMem_empty x (hU.2 ▸ Set.mem_iInter.mpr hx)

/-- **`f`-vector below top dimension (`j ≤ k`):**
for every `j ≤ k`, `nerveFVec U j = Nat.choose (k + 2) (j + 1)`. -/
theorem hollowSimplexNerve_fVec_le {X : Type*} {k : ℕ} {U : Fin (k + 2) → Set X}
    (hU : IsHollowSimplexNerve U) {j : ℕ} (hj : j ≤ k) :
    nerveFVec U j = Nat.choose (k + 2) (j + 1) := by
  classical
  unfold nerveFVec nerveSimplices
  have hset : (@Finset.filter (Finset (Fin (k + 2))) (fun S => S.card = j + 1 ∧ CechSimplex U S)
      (Classical.decPred _) Finset.univ) =
      (Finset.univ : Finset (Fin (k + 2))).powersetCard (j + 1) := by
    ext S
    simp only [Finset.mem_filter, Finset.mem_univ, true_and, Finset.mem_powersetCard,
      Finset.subset_univ]
    exact ⟨fun h => h.1, fun hcard => ⟨hcard, hU.1 S (Finset.card_pos.mp (by omega)) fun huniv => by
      rw [huniv, Finset.card_univ, Fintype.card_fin] at hcard; omega⟩⟩
  rw [hset, Finset.card_powersetCard, Finset.card_univ, Fintype.card_fin]

/-- **Vanishing above dimension `k` (`k + 1 ≤ j`):**
for every `j ≥ k + 1`, `nerveFVec U j = 0` (the top `(k + 1)`-simplex is absent). -/
theorem hollowSimplexNerve_fVec_gt {X : Type*} {k : ℕ} {U : Fin (k + 2) → Set X}
    (hU : IsHollowSimplexNerve U) {j : ℕ} (hj : k + 1 ≤ j) :
    nerveFVec U j = 0 := by
  classical
  unfold nerveFVec nerveSimplices
  rw [Finset.card_eq_zero, Finset.eq_empty_iff_forall_notMem]
  intro S hS
  simp only [Finset.mem_filter, Finset.mem_univ, true_and] at hS
  have hle : S.card ≤ k + 2 := by simpa only [Fintype.card_fin] using Finset.card_le_univ S
  have huniv : S = Finset.univ :=
    Finset.eq_univ_of_card S (by simpa only [Fintype.card_fin] using (by omega : S.card = k + 2))
  exact hollowSimplexNerve_not_cechSimplex_univ hU (huniv ▸ hS.2)

/-- **Arbitrary-dimension hollow-simplex Euler characteristic (`χ(∂Δ^{k+1}) = 1 + (-1)^k`):**
for every `k : ℕ` and cover `U : Fin (k + 2) → Set X` with `IsHollowSimplexNerve U`,
`nerveEulerChar U = 1 + (-1 : ℤ) ^ k`. -/
theorem hollowSimplexNerve_eulerChar {X : Type*} {k : ℕ} {U : Fin (k + 2) → Set X}
    (hU : IsHollowSimplexNerve U) :
    nerveEulerChar U = 1 + (-1 : ℤ) ^ k := by
  unfold nerveEulerChar
  rw [Fintype.card_fin, Finset.sum_range_succ, hollowSimplexNerve_fVec_gt hU le_rfl]
  simp only [Nat.cast_zero, mul_zero, add_zero]
  rw [Finset.sum_congr rfl fun j hj => by
    rw [hollowSimplexNerve_fVec_le hU (Nat.lt_succ_iff.mp (Finset.mem_range.mp hj))]]
  have hbin : ∑ m ∈ Finset.range (k + 3), (-1 : ℤ) ^ m * (Nat.choose (k + 2) m : ℤ) = 0 := by
    have hpow : ((-1 : ℤ) + 1) ^ (k + 2) = 0 := by simp
    rw [add_pow] at hpow; simpa only [one_pow, mul_one] using hpow
  rw [Finset.sum_range_succ, Finset.sum_range_succ'] at hbin
  simp only [pow_zero, Nat.choose_zero_right, Nat.cast_one, mul_one, Nat.choose_self] at hbin
  have hneg : ∑ j ∈ Finset.range (k + 1), (-1 : ℤ) ^ (j + 1) * (Nat.choose (k + 2) (j + 1) : ℤ) =
      -(∑ j ∈ Finset.range (k + 1), (-1 : ℤ) ^ j * (Nat.choose (k + 2) (j + 1) : ℤ)) := by
    rw [← Finset.sum_neg_distrib]
    exact Finset.sum_congr rfl fun j _ => by rw [pow_succ]; ring
  rw [hneg, show (-1 : ℤ) ^ (k + 2) = (-1 : ℤ) ^ k by rw [pow_succ, pow_succ]; ring] at hbin
  linarith

/-- Odd-sphere corollary (`S^1, S^3, S^5, ...`): `χ(∂Δ^{2m+2}) = 0`. -/
theorem hollowSimplexNerve_eulerChar_odd {X : Type*} {m : ℕ}
    {U : Fin (2 * m + 1 + 2) → Set X} (hU : IsHollowSimplexNerve U) :
    nerveEulerChar U = 0 := by
  rw [hollowSimplexNerve_eulerChar hU, pow_succ, pow_mul]; norm_num

/-- Even-sphere corollary (`S^0, S^2, S^4, ...`): `χ(∂Δ^{2m+1}) = 2`. -/
theorem hollowSimplexNerve_eulerChar_even {X : Type*} {m : ℕ}
    {U : Fin (2 * m + 2) → Set X} (hU : IsHollowSimplexNerve U) :
    nerveEulerChar U = 2 := by
  rw [hollowSimplexNerve_eulerChar hU, pow_mul]; norm_num

/-- **Non-conical obstruction across all dimensions `k : ℕ`:**
for every `k : ℕ`, a hollow `(k + 1)`-simplex cover satisfies `χ(∂Δ^{k+1}) ≠ 1`, ruling out any
simplicial cone or star cover (`nerveEulerChar_cone_one`). -/
theorem hollowSimplexNerve_not_cone {X : Type*} {k : ℕ} {U : Fin (k + 2) → Set X}
    (hU : IsHollowSimplexNerve U) :
    nerveEulerChar U ≠ 1 ∧
    ¬ ∃ i₀ : Fin (k + 2), ∀ S : Finset (Fin (k + 2)),
        CechSimplex U S → CechSimplex U (insert i₀ S) := by
  have hne1 : nerveEulerChar U ≠ 1 := by
    rw [hollowSimplexNerve_eulerChar hU]
    rcases Nat.even_or_odd k with ⟨m, rfl⟩ | ⟨m, rfl⟩
    · rw [show m + m = 2 * m by omega, pow_mul]; norm_num
    · rw [pow_succ, pow_mul]; norm_num
  refine ⟨hne1, ?_⟩
  rintro ⟨i₀, hcone⟩
  have hne_i0 : (U i₀).Nonempty := by
    simpa [CechSimplex] using hU.1 {i₀} (Finset.singleton_nonempty i₀) fun huniv => by
      have hc := congrArg Finset.card huniv; simp at hc
  exact hne1 (nerveEulerChar_cone_one i₀ hne_i0 hcone)

/-- Homeomorphism invariance of `IsHollowSimplexNerve`. -/
theorem hollowSimplexNerve_homeomorph_iff {X Y : Type*} [TopologicalSpace X] [TopologicalSpace Y]
    {k : ℕ} (h : X ≃ₜ Y) (U : Fin (k + 2) → Set X) :
    IsHollowSimplexNerve (fun i => h '' U i) ↔ IsHollowSimplexNerve U := by
  have hsimp : ∀ S : Finset (Fin (k + 2)),
      CechSimplex (fun i => h '' U i) S ↔ CechSimplex U S := fun S =>
    ⟨fun ⟨y, hy⟩ => ⟨h.symm y, Set.mem_iInter₂.mpr fun i hi => by
        obtain ⟨x, hx, hxy⟩ := Set.mem_iInter₂.mp hy i hi; simpa [← hxy] using hx⟩,
     fun ⟨x, hx⟩ => ⟨h x, Set.mem_iInter₂.mpr fun i hi => ⟨x, Set.mem_iInter₂.mp hx i hi, rfl⟩⟩⟩
  have hempty : (⋂ i : Fin (k + 2), h '' U i) = ∅ ↔ (⋂ i : Fin (k + 2), U i) = ∅ := by
    rw [← Set.not_nonempty_iff_eq_empty, ← Set.not_nonempty_iff_eq_empty]
    exact not_congr (by simpa only [CechSimplex, Finset.mem_univ, Set.iInter_true] using hsimp Finset.univ)
  exact and_congr (forall_congr' fun S => imp_congr_right fun _ => imp_congr_right fun _ => hsimp S) hempty

/-- Contractive residual-stack invariance of `IsHollowSimplexNerve` (`evalResStackHomeomorph`). -/
theorem hollowSimplexNerve_resStack_invariant {X : Type*} [NormedAddCommGroup X] [CompleteSpace X]
    {k : ℕ} (blocks : List ((X → X) × ℝ))
    (h : ∀ b ∈ blocks, 0 ≤ b.2 ∧ b.2 < 1 ∧ ∀ x y : X, ‖b.1 x - b.1 y‖ ≤ b.2 * ‖x - y‖)
    (U : Fin (k + 2) → Set X) :
    IsHollowSimplexNerve (fun i => evalResStack (blocks.map Prod.fst) '' U i) ↔
      IsHollowSimplexNerve U := by
  let e := evalResStackHomeomorph blocks h
  have hfun : (fun i => evalResStack (blocks.map Prod.fst) '' U i) = fun i => e '' U i :=
    funext fun i => Set.ext fun y => by simp [e, evalResStackHomeomorph_apply]
  rw [hfun]; exact hollowSimplexNerve_homeomorph_iff e U

/-- Every chart of `hollowSphereChart k` is open and convex in `Fin (k + 1) → ℝ`. -/
theorem hollowSphereChart_isOpen_and_convex (k : ℕ) (i : Fin (k + 2)) :
    IsOpen (hollowSphereChart k i) ∧ Convex ℝ (hollowSphereChart k i) := by
  unfold hollowSphereChart
  split_ifs with hlt
  · refine ⟨isOpen_lt continuous_const (continuous_apply (⟨i.val, hlt⟩ : Fin (k + 1))),
      fun x hx y hy a b ha hb hab => ?_⟩
    change 0 < a * x ⟨i.val, hlt⟩ + b * y ⟨i.val, hlt⟩
    change 0 < x ⟨i.val, hlt⟩ at hx; change 0 < y ⟨i.val, hlt⟩ at hy
    rcases eq_or_lt_of_le ha with rfl | ha_pos
    · rw [show b = 1 by linarith]; linarith
    · linarith [mul_pos ha_pos hx, mul_nonneg hb hy.le]
  · refine ⟨isOpen_lt (continuous_finsetSum _ fun j _ => continuous_apply j) continuous_const,
      fun x hx y hy a b ha hb hab => ?_⟩
    change ∑ j : Fin (k + 1), (a * x j + b * y j) < 0
    change ∑ j : Fin (k + 1), x j < 0 at hx; change ∑ j : Fin (k + 1), y j < 0 at hy
    rw [Finset.sum_add_distrib, ← Finset.mul_sum, ← Finset.mul_sum]
    rcases eq_or_lt_of_le ha with rfl | ha_pos
    · rw [show b = 1 by linarith]; linarith
    · linarith [mul_neg_of_pos_of_neg ha_pos hx, mul_nonpos_of_nonneg_of_nonpos hb hy.le]

/-- The `k + 2` charts of `hollowSphereChart k` cover the punctured space `ℝ^{k+1} \ {0}`. -/
theorem hollowSphereChart_iUnion_eq_punctured (k : ℕ) :
    (⋃ i : Fin (k + 2), hollowSphereChart k i) = {x : Fin (k + 1) → ℝ | x ≠ 0} := by
  ext x
  simp only [Set.mem_iUnion, Set.mem_setOf_eq]
  constructor
  · rintro ⟨i, hi⟩ rfl
    unfold hollowSphereChart at hi
    split_ifs at hi with hlt
    · exact lt_irrefl (0 : ℝ) hi
    · simp at hi
  · intro hne
    by_cases hpos : ∃ j : Fin (k + 1), 0 < x j
    · obtain ⟨j, hj⟩ := hpos
      have hlt : j.castSucc.val < k + 1 := j.isLt
      exact ⟨j.castSucc, by unfold hollowSphereChart; simp only [hlt, ↓reduceDIte, Set.mem_setOf_eq]; exact hj⟩
    · push Not at hpos
      have hex_neg : ∃ j₀ : Fin (k + 1), x j₀ < 0 := by_contra fun hall => by
        push Not at hall; exact hne (funext fun j => le_antisymm (hpos j) (hall j))
      obtain ⟨j₀, hj₀⟩ := hex_neg
      refine ⟨Fin.last (k + 1), ?_⟩
      unfold hollowSphereChart
      simp only [show ¬ (Fin.last (k + 1)).val < k + 1 by simp, ↓reduceDIte, Set.mem_setOf_eq]
      have hsplit := (Finset.add_sum_erase Finset.univ x (Finset.mem_univ j₀)).symm
      have hrest : ∑ j ∈ Finset.univ.erase j₀, x j ≤ 0 := Finset.sum_nonpos fun j _ => hpos j
      linarith

/-- **Geometric realization of `∂Δ^{k+1}` in `ℝ^{k+1}`:**
for every `k : ℕ`, `hollowSphereChart k` satisfies `IsHollowSimplexNerve (hollowSphereChart k)`. -/
theorem hollowSphereChart_isHollowSimplexNerve (k : ℕ) :
    IsHollowSimplexNerve (hollowSphereChart k) := by
  constructor
  · intro S _ hne_univ
    have ⟨i₀, hi₀⟩ : ∃ i₀ : Fin (k + 2), i₀ ∉ S := by_contra fun hall => by
      push Not at hall; exact hne_univ (Finset.eq_univ_iff_forall.mpr hall)
    by_cases hlt0 : i₀.val < k + 1
    · let j₀ : Fin (k + 1) := ⟨i₀.val, hlt0⟩
      let x : Fin (k + 1) → ℝ := fun j => if j = j₀ then -((k + 2 : ℕ) : ℝ) else 1
      refine ⟨x, Set.mem_iInter₂.mpr fun i hiS => ?_⟩
      have hne : i ≠ i₀ := fun h => hi₀ (h ▸ hiS)
      unfold hollowSphereChart
      split_ifs with hlt
      · change 0 < x ⟨i.val, hlt⟩
        have hjne : (⟨i.val, hlt⟩ : Fin (k + 1)) ≠ j₀ := fun h => by
          have hv := congrArg Fin.val h; exact hne (Fin.ext hv)
        simp [x, hjne]
      · change ∑ j : Fin (k + 1), x j < 0
        rw [← Finset.add_sum_erase _ _ (Finset.mem_univ j₀)]
        have hrest : ∑ j ∈ Finset.univ.erase j₀, x j = (k : ℝ) := by
          have h1 : ∀ j ∈ Finset.univ.erase j₀, x j = (1 : ℝ) := fun j hj => by
            simp [x, (Finset.mem_erase.mp hj).1]
          rw [Finset.sum_congr rfl h1, Finset.sum_const,
            Finset.card_erase_of_mem (Finset.mem_univ j₀), Finset.card_univ, Fintype.card_fin]
          simp
        rw [show x j₀ = -((k + 2 : ℕ) : ℝ) by simp [x], hrest]; push_cast; linarith
    · refine ⟨fun _ => (1 : ℝ), Set.mem_iInter₂.mpr fun i hiS => ?_⟩
      have hne : i ≠ i₀ := fun h => hi₀ (h ▸ hiS)
      have hlt : i.val < k + 1 := by
        have := i.isLt; by_contra hge; exact hne (Fin.ext (by omega))
      unfold hollowSphereChart; simp only [hlt, ↓reduceDIte, Set.mem_setOf_eq]; norm_num
  · ext x
    simp only [Set.mem_iInter, Set.mem_empty_iff_false, iff_false]
    intro hall
    have hpos : ∀ j : Fin (k + 1), 0 < x j := fun j => by
      have hj := hall j.castSucc; unfold hollowSphereChart at hj
      have hlt : j.castSucc.val < k + 1 := j.isLt
      simp only [hlt, ↓reduceDIte, Set.mem_setOf_eq] at hj
      exact hj
    have hneg : ∑ j : Fin (k + 1), x j < 0 := by
      have hlast := hall (Fin.last (k + 1)); unfold hollowSphereChart at hlast
      simpa only [show ¬ (Fin.last (k + 1)).val < k + 1 by simp, ↓reduceDIte, Set.mem_setOf_eq] using hlast
    linarith [Finset.sum_pos (fun j _ => hpos j) Finset.univ_nonempty]

/-- **Arbitrary-`k` geometric `∂Δ^{k+1}` nerve obstruction package:**
unites open-convex charts, exact cover of `ℝ^{k+1} \ {0}`, hollow-simplex nerve, `f`-vector,
Euler characteristic `1 + (-1)^k`, `χ ≠ 1`, and non-convexity of `ℝ^{k+1} \ {0}`. -/
theorem hollowSphereChart_complete_obstruction (k : ℕ) :
    (∀ i : Fin (k + 2), IsOpen (hollowSphereChart k i) ∧ Convex ℝ (hollowSphereChart k i)) ∧
    (⋃ i : Fin (k + 2), hollowSphereChart k i) = {x : Fin (k + 1) → ℝ | x ≠ 0} ∧
    IsHollowSimplexNerve (hollowSphereChart k) ∧
    (∀ j : ℕ, j ≤ k → nerveFVec (hollowSphereChart k) j = Nat.choose (k + 2) (j + 1)) ∧
    nerveFVec (hollowSphereChart k) (k + 1) = 0 ∧
    nerveEulerChar (hollowSphereChart k) = 1 + (-1 : ℤ) ^ k ∧
    nerveEulerChar (hollowSphereChart k) ≠ 1 ∧
    ¬ Convex ℝ {x : Fin (k + 1) → ℝ | x ≠ 0} := by
  have hnerve := hollowSphereChart_isHollowSimplexNerve k
  have hnot_conv : ¬ Convex ℝ {x : Fin (k + 1) → ℝ | x ≠ 0} := fun hconv => by
    let e : Fin (k + 1) → ℝ := fun _ => 1
    have he : e ∈ {x : Fin (k + 1) → ℝ | x ≠ 0} := fun h0 => by
      have := congrFun h0 (0 : Fin (k + 1)); norm_num [e] at this
    have hne : -e ∈ {x : Fin (k + 1) → ℝ | x ≠ 0} := fun h0 => by
      have := congrFun h0 (0 : Fin (k + 1)); norm_num [e] at this
    exact (hconv he hne (by norm_num : (0 : ℝ) ≤ 1 / 2) (by norm_num : (0 : ℝ) ≤ 1 / 2) (by norm_num))
      (funext fun _ => by simp [e])
  exact ⟨hollowSphereChart_isOpen_and_convex k, hollowSphereChart_iUnion_eq_punctured k, hnerve,
    fun _ hj => hollowSimplexNerve_fVec_le hnerve hj, hollowSimplexNerve_fVec_gt hnerve le_rfl,
    hollowSimplexNerve_eulerChar hnerve, (hollowSimplexNerve_not_cone hnerve).1, hnot_conv⟩

/-- **3-D hollow-simplex (`k = 2`) obstruction (`f = (4, 6, 4, 0)`, `χ = 2`):**
certifies the combinatorial `∂Δ³` nerve obstruction on `ℝ³ \ {0}` with `χ(∂Δ³) = 4 - 6 + 4 = 2 ≠ 1`. -/
theorem hollowShell_S2_eulerChar_two :
    nerveFVec (hollowSphereChart 2) 0 = 4 ∧
    nerveFVec (hollowSphereChart 2) 1 = 6 ∧
    nerveFVec (hollowSphereChart 2) 2 = 4 ∧
    nerveFVec (hollowSphereChart 2) 3 = 0 ∧
    nerveEulerChar (hollowSphereChart 2) = 2 := by
  have h := hollowSphereChart_isHollowSimplexNerve 2
  exact ⟨by rw [hollowSimplexNerve_fVec_le h (j := 0) (by omega)]; decide,
    by rw [hollowSimplexNerve_fVec_le h (j := 1) (by omega)]; decide,
    by rw [hollowSimplexNerve_fVec_le h (j := 2) (by omega)]; decide,
    hollowSimplexNerve_fVec_gt h (j := 3) (by omega),
    hollowSimplexNerve_eulerChar_even (m := 1) h⟩

end HollowSimplexSphereObstruction



/-! ## Part II.2: Discrete Mayer-Vietoris & Cover Gluing Loop Birth -/






section DiscreteMayerVietorisCalculus

/-- `k`-simplex count (`f_k`) of an arbitrary finite simplicial complex `K : Finset (Finset ι)`. -/
def complexFVec {ι : Type*} [DecidableEq ι] (K : Finset (Finset ι)) (k : ℕ) : ℕ :=
  (K.filter fun S => S.card = k + 1).card

/-- Euler characteristic `χ(K) = ∑_{S ∈ K, S ≠ ∅} (-1)^{|S| - 1}` of a finite simplicial complex. -/
def complexEulerChar {ι : Type*} [DecidableEq ι] (K : Finset (Finset ι)) : ℤ :=
  ∑ S ∈ K.filter Finset.Nonempty, (-1 : ℤ) ^ (S.card - 1)

/-- Explicit `ℝ²` open-convex cover gluing two contractible star subcovers (`A = ℝ × (0, 2)` and
`B = ℝ × (-2, 0)`) along `c` pairwise-disjoint open convex overlap boxes `W_k = (3k - 1/2, 3k + 1/2)
× (-1/2, 1/2)` (`k < c`). -/
def gluedLoopCover (c : ℕ) (i : Fin (c + 2)) : Set (Fin 2 → ℝ) :=
  if i.val < c then
    {p : Fin 2 → ℝ | |p 0 - (3 * (i.val : ℝ))| < 1 / 2 ∧ |p 1| < 1 / 2}
  else if i.val = c then
    {p : Fin 2 → ℝ | 0 < p 1 ∧ p 1 < 2}
  else
    {p : Fin 2 → ℝ | -2 < p 1 ∧ p 1 < 0}

/-- Exact consistency with `nerveEulerChar`:
`complexEulerChar (nerveNonemptySimplices U) = nerveEulerChar U`. -/
theorem complexEulerChar_nerve_eq {X ι : Type*} [Fintype ι] [DecidableEq ι] (U : ι → Set X) :
    complexEulerChar (nerveNonemptySimplices U) = nerveEulerChar U := by
  classical
  rw [nerveEulerChar_eq_sum_simplices]
  unfold complexEulerChar
  have hfilt : (nerveNonemptySimplices U).filter Finset.Nonempty = nerveNonemptySimplices U := by
    ext S; simp only [Finset.mem_filter, nerveNonemptySimplices, Finset.mem_univ, true_and]; tauto
  rw [hfilt]

/-- Alternating `f`-vector expansion for arbitrary finite simplicial complexes:
`complexEulerChar K = ∑_{k < |ι|} (-1)^k f_k(K)`. -/
theorem complexEulerChar_eq_alternating_fVec {ι : Type*} [Fintype ι] [DecidableEq ι]
    (K : Finset (Finset ι)) :
    complexEulerChar K =
      ∑ k ∈ Finset.range (Fintype.card ι), (-1 : ℤ) ^ k * (complexFVec K k : ℤ) := by
  unfold complexEulerChar
  have hmaps : ∀ S ∈ K.filter Finset.Nonempty, S.card - 1 ∈ Finset.range (Fintype.card ι) := fun S hS => by
    have hpos := Finset.card_pos.mpr (Finset.mem_filter.mp hS).2
    have hle := Finset.card_le_univ S
    exact Finset.mem_range.mpr (by omega)
  rw [← Finset.sum_fiberwise_of_maps_to hmaps]
  refine Finset.sum_congr rfl fun k _ => ?_
  have hfilt : (K.filter Finset.Nonempty).filter (fun S => S.card - 1 = k) =
      K.filter (fun S => S.card = k + 1) := by
    ext S; simp only [Finset.mem_filter]
    exact ⟨fun ⟨⟨hK, hne⟩, hc⟩ => ⟨hK, by have := Finset.card_pos.mpr hne; omega⟩,
      fun ⟨hK, hc⟩ => ⟨⟨hK, Finset.card_pos.mp (by omega)⟩, by omega⟩⟩
  rw [hfilt, Finset.sum_congr rfl fun S hS => by rw [(Finset.mem_filter.mp hS).2, Nat.add_sub_cancel],
    Finset.sum_const, nsmul_eq_mul, mul_comm]; rfl

/-- **Inclusion–exclusion Euler-characteristic additivity (`mayerVietoris_eulerChar_add`):**
for any two finite simplicial complexes `K₁, K₂ : Finset (Finset ι)`,
`χ(K₁ ∪ K₂) = χ(K₁) + χ(K₂) - χ(K₁ ∩ K₂)`. -/
theorem mayerVietoris_eulerChar_add {ι : Type*} [DecidableEq ι]
    (K₁ K₂ : Finset (Finset ι)) :
    complexEulerChar (K₁ ∪ K₂) =
      complexEulerChar K₁ + complexEulerChar K₂ - complexEulerChar (K₁ ∩ K₂) := by
  unfold complexEulerChar
  have hu : (K₁ ∪ K₂).filter Finset.Nonempty =
      K₁.filter Finset.Nonempty ∪ K₂.filter Finset.Nonempty := by
    ext S; simp only [Finset.mem_filter, Finset.mem_union]; tauto
  have hi : (K₁ ∩ K₂).filter Finset.Nonempty =
      K₁.filter Finset.Nonempty ∩ K₂.filter Finset.Nonempty := by
    ext S; simp only [Finset.mem_filter, Finset.mem_inter]; tauto
  rw [hu, hi]
  linarith [Finset.sum_union_inter (s₁ := K₁.filter Finset.Nonempty)
    (s₂ := K₂.filter Finset.Nonempty) (f := fun S : Finset ι => (-1 : ℤ) ^ (S.card - 1))]

/-- A `0`-dimensional discrete complex consisting of isolated vertices `V` has `χ = |V|`. -/
theorem complexEulerChar_isolated_vertices {ι : Type*} [DecidableEq ι]
    {K : Finset (Finset ι)} {V : Finset ι}
    (hV : K.filter Finset.Nonempty = V.image (fun v => ({v} : Finset ι))) :
    complexEulerChar K = (V.card : ℤ) := by
  unfold complexEulerChar
  rw [hV, Finset.sum_image (fun _ _ _ _ h => Finset.singleton_injective h)]; simp

/-- **Euler-characteristic gluing drop from disconnected overlap:**
gluing two complexes with `χ(K₁) = 1`, `χ(K₂) = 1` along `c` isolated vertices
(`(K₁ ∩ K₂).filter Nonempty = V.image singleton`, `V.card = c`) yields:
1. `χ(K₁ ∩ K₂) = c`,
2. `χ(K₁ ∪ K₂) = 2 - c`,
3. Whenever `2 ≤ c`: `χ(K₁ ∪ K₂) ≤ 0`, `1 - χ(K₁ ∪ K₂) = c - 1 ≥ 1`, and `χ(K₁ ∪ K₂) ≠ 1`
   (ruling out a conical nerve; topological loop-birth inference additionally requires acyclic
   pieces). -/
theorem mayerVietoris_loop_birth_from_disconnected_overlap {ι : Type*} [DecidableEq ι]
    {K₁ K₂ : Finset (Finset ι)} {V : Finset ι}
    (h1 : complexEulerChar K₁ = 1) (h2 : complexEulerChar K₂ = 1)
    (hinter : (K₁ ∩ K₂).filter Finset.Nonempty = V.image (fun v => ({v} : Finset ι))) :
    complexEulerChar (K₁ ∩ K₂) = (V.card : ℤ) ∧
    complexEulerChar (K₁ ∪ K₂) = 2 - (V.card : ℤ) ∧
    (2 ≤ V.card →
      complexEulerChar (K₁ ∪ K₂) ≤ 0 ∧
      1 - complexEulerChar (K₁ ∪ K₂) = (V.card : ℤ) - 1 ∧
      complexEulerChar (K₁ ∪ K₂) ≠ 1) := by
  have hi := complexEulerChar_isolated_vertices hinter
  have hchi : complexEulerChar (K₁ ∪ K₂) = 2 - (V.card : ℤ) := by
    linarith [mayerVietoris_eulerChar_add K₁ K₂]
  refine ⟨hi, hchi, fun hc => ?_⟩
  have hc_z : (2 : ℤ) ≤ (V.card : ℤ) := by exact_mod_cast hc
  exact ⟨by linarith, by linarith, by linarith⟩

/-- **1-dimensional simplicial graph Euler identity (`χ = |V| - |E|`):**
for any 1-dimensional simplicial complex `K` (no simplices of cardinality `≥ 3`),
`complexEulerChar K = f_0(K) - f_1(K)`. -/
theorem complexEulerChar_graph_eq_v_sub_e {ι : Type*} [Fintype ι] [DecidableEq ι]
    {K : Finset (Finset ι)} (hdim : ∀ S ∈ K, S.card ≤ 2) :
    complexEulerChar K = (complexFVec K 0 : ℤ) - (complexFVec K 1 : ℤ) := by
  unfold complexEulerChar complexFVec
  have hsplit : K.filter Finset.Nonempty =
      K.filter (fun S => S.card = 1) ∪ K.filter (fun S => S.card = 2) := by
    ext S; simp only [Finset.mem_filter, Finset.mem_union]
    exact ⟨fun ⟨hK, hne⟩ => by
        have hpos := Finset.card_pos.mpr hne; have hle := hdim S hK
        by_cases h1 : S.card = 1
        · exact Or.inl ⟨hK, h1⟩
        · exact Or.inr ⟨hK, by omega⟩,
      fun h => h.elim (fun ⟨hK, h1⟩ => ⟨hK, Finset.card_pos.mp (by omega)⟩)
        (fun ⟨hK, h2⟩ => ⟨hK, Finset.card_pos.mp (by omega)⟩)⟩
  have hdisj : Disjoint (K.filter fun S => S.card = 1) (K.filter fun S => S.card = 2) :=
    Finset.disjoint_left.mpr fun _ h1 h2 => by
      have := (Finset.mem_filter.mp h1).2; have := (Finset.mem_filter.mp h2).2; omega
  have hs1 : ∑ S ∈ K.filter (fun S => S.card = 1), (-1 : ℤ) ^ (S.card - 1) =
      ((K.filter fun S => S.card = 1).card : ℤ) := by
    have hconst : ∀ S ∈ K.filter (fun S => S.card = 1), (-1 : ℤ) ^ (S.card - 1) = 1 :=
      fun S hS => by rw [(Finset.mem_filter.mp hS).2]; norm_num
    rw [Finset.sum_congr rfl hconst, Finset.sum_const, nsmul_eq_mul, mul_one]
  have hs2 : ∑ S ∈ K.filter (fun S => S.card = 2), (-1 : ℤ) ^ (S.card - 1) =
      -((K.filter fun S => S.card = 2).card : ℤ) := by
    have hconst : ∀ S ∈ K.filter (fun S => S.card = 2), (-1 : ℤ) ^ (S.card - 1) = -1 :=
      fun S hS => by rw [(Finset.mem_filter.mp hS).2]; norm_num
    rw [Finset.sum_congr rfl hconst, Finset.sum_const, nsmul_eq_mul]; ring
  rw [hsplit, Finset.sum_union hdisj, hs1, hs2]; ring

/-- Subcover Euler characteristic identity: `nerveEulerChar (U|_A)` equals `complexEulerChar` of
the simplices of `U` contained in `A`. -/
theorem nerveEulerChar_subcover_eq_filter {X ι : Type*} [Fintype ι] [DecidableEq ι]
    (U : ι → Set X) (A : Finset ι) :
    nerveEulerChar (fun i : A => U i.val) =
      complexEulerChar ((nerveNonemptySimplices U).filter fun S => S ⊆ A) := by
  classical
  rw [nerveEulerChar_eq_sum_simplices]
  unfold complexEulerChar
  have hfilt_ne : ((nerveNonemptySimplices U).filter fun S => S ⊆ A).filter Finset.Nonempty =
      (nerveNonemptySimplices U).filter fun S => S ⊆ A := by
    ext S; simp only [Finset.mem_filter, nerveNonemptySimplices, Finset.mem_univ, true_and]; tauto
  rw [hfilt_ne]
  refine Finset.sum_bij (fun (T : Finset A) _ => T.map ⟨Subtype.val, Subtype.val_injective⟩)
    ?_ ?_ ?_ (fun _ _ => by simp)
  · intro T hT
    simp only [nerveNonemptySimplices, Finset.mem_filter, Finset.mem_univ, true_and] at hT ⊢
    obtain ⟨x, hx⟩ := hT.2
    exact ⟨⟨hT.1.map, x, Set.mem_iInter₂.mpr fun i hi => by
        obtain ⟨j, hj, rfl⟩ := Finset.mem_map.mp hi; exact Set.mem_iInter₂.mp hx j hj⟩,
      fun i hi => by obtain ⟨j, _, rfl⟩ := Finset.mem_map.mp hi; exact j.2⟩
  · intro T₁ _ T₂ _ hEq
    ext j
    simpa only [Finset.mem_map, Function.Embedding.coeFn_mk, Subtype.val_inj, exists_eq_right]
      using Finset.ext_iff.mp hEq j.val
  · intro S hS
    simp only [nerveNonemptySimplices, Finset.mem_filter, Finset.mem_univ, true_and] at hS
    refine ⟨S.attach.map ⟨fun x => ⟨x.val, hS.2 x.2⟩,
      fun _ _ h => by have hv := congrArg Subtype.val h; exact Subtype.ext hv⟩, ?_, ?_⟩
    · simp only [nerveNonemptySimplices, Finset.mem_filter, Finset.mem_univ, true_and]
      obtain ⟨i₀, hi₀⟩ := hS.1.1; obtain ⟨x, hx⟩ := hS.1.2
      exact ⟨⟨⟨i₀, hS.2 hi₀⟩, Finset.mem_map.mpr ⟨⟨i₀, hi₀⟩, Finset.mem_attach _ _, rfl⟩⟩,
        x, Set.mem_iInter₂.mpr fun j hj => by
          obtain ⟨y, _, hy⟩ := Finset.mem_map.mp hj
          dsimp only; rw [congrArg Subtype.val hy.symm]; exact Set.mem_iInter₂.mp hx y.val y.2⟩
    · ext i
      simp only [Finset.mem_map, Function.Embedding.coeFn_mk, Finset.mem_attach, true_and]
      exact ⟨fun ⟨_, ⟨b, hba⟩, hab⟩ => ((congrArg Subtype.val hba).trans hab) ▸ b.2,
        fun hi => ⟨⟨i, hS.2 hi⟩, ⟨⟨i, hi⟩, rfl⟩, rfl⟩⟩

/-- **Cover-level Euler-characteristic gluing (`cover_mayerVietoris_subcover_eulerChar`):**
whenever a finite cover `U : ι → Set X` is decomposed into two subcovers `I₁ ∪ I₂ = Finset.univ`
with no cross-intersections outside the overlap (`∀ i ∈ I₁ \ I₂, ∀ j ∈ I₂ \ I₁, U i ∩ U j = ∅`),
`nerveEulerChar U = nerveEulerChar (U|_{I₁}) + nerveEulerChar (U|_{I₂}) - nerveEulerChar (U|_{I₁ ∩ I₂})`. -/
theorem cover_mayerVietoris_subcover_eulerChar {X ι : Type*} [Fintype ι] [DecidableEq ι]
    (U : ι → Set X) (I₁ I₂ : Finset ι)
    (hcov : I₁ ∪ I₂ = Finset.univ)
    (hglue : ∀ i ∈ I₁, i ∉ I₂ → ∀ j ∈ I₂, j ∉ I₁ → U i ∩ U j = ∅) :
    nerveEulerChar U =
      nerveEulerChar (fun i : I₁ => U i.val) +
      nerveEulerChar (fun i : I₂ => U i.val) -
      nerveEulerChar (fun i : (I₁ ∩ I₂ : Finset ι) => U i.val) := by
  classical
  rw [← complexEulerChar_nerve_eq U, nerveEulerChar_subcover_eq_filter U I₁,
    nerveEulerChar_subcover_eq_filter U I₂, nerveEulerChar_subcover_eq_filter U (I₁ ∩ I₂)]
  let K₁ := (nerveNonemptySimplices U).filter fun S => S ⊆ I₁
  let K₂ := (nerveNonemptySimplices U).filter fun S => S ⊆ I₂
  have hunion : nerveNonemptySimplices U = K₁ ∪ K₂ := by
    ext S
    simp only [K₁, K₂, Finset.mem_union, Finset.mem_filter]
    refine ⟨fun hS => ?_, fun h => h.elim And.left And.left⟩
    by_cases h1 : S ⊆ I₁
    · exact Or.inl ⟨hS, h1⟩
    · refine Or.inr ⟨hS, fun j hjS => by_contra fun hj2 => ?_⟩
      obtain ⟨i, hiS, hi1⟩ := Finset.not_subset.mp h1
      have hi2 : i ∈ I₂ := (Finset.mem_union.mp (hcov ▸ Finset.mem_univ i)).resolve_left hi1
      have hj1 : j ∈ I₁ := (Finset.mem_union.mp (hcov ▸ Finset.mem_univ j)).resolve_right hj2
      simp only [nerveNonemptySimplices, Finset.mem_filter, Finset.mem_univ, true_and] at hS
      obtain ⟨x, hx⟩ := hS.2
      exact Set.notMem_empty x
        (hglue j hj1 hj2 i hi2 hi1 ▸ ⟨Set.mem_iInter₂.mp hx j hjS, Set.mem_iInter₂.mp hx i hiS⟩)
  have hinter : K₁ ∩ K₂ = (nerveNonemptySimplices U).filter fun S => S ⊆ I₁ ∩ I₂ := by
    ext S; simp only [K₁, K₂, Finset.mem_inter, Finset.mem_filter, Finset.subset_inter_iff]; tauto
  change complexEulerChar (nerveNonemptySimplices U) =
    complexEulerChar K₁ + complexEulerChar K₂ -
      complexEulerChar ((nerveNonemptySimplices U).filter fun S => S ⊆ I₁ ∩ I₂)
  rw [← hinter, hunion]; exact mayerVietoris_eulerChar_add K₁ K₂

/-- **Cover-level Euler-characteristic drop and non-conical obstruction (`cover_gluing_loop_birth`):**
gluing two `χ = 1` subcovers (`nerveEulerChar (U|_{I₁}) = 1`, `nerveEulerChar (U|_{I₂}) = 1`) along
`c = (I₁ ∩ I₂).card` nonempty pairwise-disjoint overlap charts gives `nerveEulerChar U = 2 - c`;
whenever `2 ≤ c`, `nerveEulerChar U ≤ 0`, `1 - nerveEulerChar U = c - 1`, and no cone vertex `i₀`
can exist. (Inferring topological `H₁` loop birth additionally requires acyclic pieces.) -/
theorem cover_gluing_loop_birth {X ι : Type*} [Fintype ι] [DecidableEq ι]
    (U : ι → Set X) (I₁ I₂ : Finset ι)
    (hcov : I₁ ∪ I₂ = Finset.univ)
    (hglue : ∀ i ∈ I₁, i ∉ I₂ → ∀ j ∈ I₂, j ∉ I₁ → U i ∩ U j = ∅)
    (hchi1 : nerveEulerChar (fun i : I₁ => U i.val) = 1)
    (hchi2 : nerveEulerChar (fun i : I₂ => U i.val) = 1)
    (hne : ∀ i ∈ I₁ ∩ I₂, (U i).Nonempty)
    (hdisj : ∀ i ∈ I₁ ∩ I₂, ∀ j ∈ I₁ ∩ I₂, i ≠ j → U i ∩ U j = ∅) :
    nerveEulerChar (fun i : (I₁ ∩ I₂ : Finset ι) => U i.val) = ((I₁ ∩ I₂).card : ℤ) ∧
    nerveEulerChar U = 2 - ((I₁ ∩ I₂).card : ℤ) ∧
    (2 ≤ (I₁ ∩ I₂).card →
      nerveEulerChar U ≤ 0 ∧
      1 - nerveEulerChar U = ((I₁ ∩ I₂).card : ℤ) - 1 ∧
      ¬ ∃ i₀ : ι, (U i₀).Nonempty ∧ ∀ S : Finset ι, CechSimplex U S → CechSimplex U (insert i₀ S)) := by
  classical
  have hchi12 : nerveEulerChar (fun i : (I₁ ∩ I₂ : Finset ι) => U i.val) = ((I₁ ∩ I₂).card : ℤ) := by
    rw [nerveEulerChar_subcover_eq_filter U (I₁ ∩ I₂)]
    apply complexEulerChar_isolated_vertices (V := I₁ ∩ I₂)
    ext S
    simp only [Finset.mem_filter, nerveNonemptySimplices, Finset.mem_univ, true_and, Finset.mem_image]
    constructor
    · rintro ⟨⟨⟨⟨a, ha⟩, x, hx⟩, hsub⟩, _⟩
      refine ⟨a, hsub ha, Finset.ext fun b => ?_⟩
      simp only [Finset.mem_singleton]
      exact ⟨fun h => h ▸ ha, fun hb => by_contra fun hba => Set.notMem_empty x
          (hdisj b (hsub hb) a (hsub ha) hba ▸ ⟨Set.mem_iInter₂.mp hx b hb, Set.mem_iInter₂.mp hx a ha⟩)⟩
    · rintro ⟨a, ha, rfl⟩
      exact ⟨⟨⟨Finset.singleton_nonempty a, by simpa [CechSimplex] using hne a ha⟩,
        Finset.singleton_subset_iff.mpr ha⟩, Finset.singleton_nonempty a⟩
  have hchi : nerveEulerChar U = 2 - ((I₁ ∩ I₂).card : ℤ) := by
    linarith [cover_mayerVietoris_subcover_eulerChar U I₁ I₂ hcov hglue]
  refine ⟨hchi12, hchi, fun hc => ?_⟩
  have hc_z : (2 : ℤ) ≤ ((I₁ ∩ I₂).card : ℤ) := by exact_mod_cast hc
  exact ⟨by linarith, by linarith, fun ⟨i₀, hi₀, hcone⟩ => by
    linarith [nerveEulerChar_cone_one i₀ hi₀ hcone]⟩

/-- Every chart of `gluedLoopCover c` is open and convex in `ℝ²` (`Fin 2 → ℝ`). -/
theorem gluedLoopCover_isOpen_and_convex (c : ℕ) (i : Fin (c + 2)) :
    IsOpen (gluedLoopCover c i) ∧ Convex ℝ (gluedLoopCover c i) := by
  have hstrip : ∀ lo hi : ℝ,
      IsOpen {p : Fin 2 → ℝ | lo < p 1 ∧ p 1 < hi} ∧
      Convex ℝ {p : Fin 2 → ℝ | lo < p 1 ∧ p 1 < hi} := fun lo hi =>
    ⟨(isOpen_lt continuous_const (continuous_apply 1)).inter (isOpen_lt (continuous_apply 1) continuous_const),
     fun x hx y hy a b ha hb hab => by
       change lo < a * x 1 + b * y 1 ∧ a * x 1 + b * y 1 < hi
       rcases eq_or_lt_of_le ha with rfl | ha_pos
       · rw [show b = 1 by linarith]; constructor <;> linarith [hy.1, hy.2]
       · have hlo : a * lo + b * lo = lo := by linear_combination lo * hab
         have hhi : a * hi + b * hi = hi := by linear_combination hi * hab
         exact ⟨by nlinarith [mul_lt_mul_of_pos_left hx.1 ha_pos, mul_le_mul_of_nonneg_left hy.1.le hb],
           by nlinarith [mul_lt_mul_of_pos_left hx.2 ha_pos, mul_le_mul_of_nonneg_left hy.2.le hb]⟩⟩
  unfold gluedLoopCover
  split_ifs with hlt heq
  · refine ⟨(isOpen_lt ((continuous_apply 0).sub continuous_const).abs continuous_const).inter
        (isOpen_lt (continuous_apply 1).abs continuous_const),
      fun x hx y hy a b ha hb hab => ?_⟩
    change |a * x 0 + b * y 0 - 3 * (i.val : ℝ)| < 1 / 2 ∧ |a * x 1 + b * y 1| < 1 / 2
    have hx0 := abs_lt.mp hx.1; have hy0 := abs_lt.mp hy.1
    have hx1 := abs_lt.mp hx.2; have hy1 := abs_lt.mp hy.2
    rcases eq_or_lt_of_le ha with rfl | ha_pos
    · rw [show b = 1 by linarith]; constructor <;> rw [abs_lt] <;> constructor <;> linarith
    · constructor <;> rw [abs_lt] <;> constructor <;> nlinarith
  · exact hstrip 0 2
  · exact hstrip (-2) 0

private theorem gluedLoopCover_boxes_disjoint (c : ℕ) {i j : Fin (c + 2)}
    (hi : i.val < c) (hj : j.val < c) (hne : i ≠ j) :
    gluedLoopCover c i ∩ gluedLoopCover c j = ∅ := by
  ext p
  simp only [Set.mem_inter_iff, Set.mem_empty_iff_false, iff_false, not_and]
  intro hpi hpj
  unfold gluedLoopCover at hpi hpj
  simp only [hi, hj, ↓reduceIte, Set.mem_setOf_eq] at hpi hpj
  have h1 := abs_lt.mp hpi.1; have h2 := abs_lt.mp hpj.1
  rcases lt_or_gt_of_ne (fun h => hne (Fin.ext h)) with hlt | hgt
  · have : (i.val : ℝ) + 1 ≤ (j.val : ℝ) := by exact_mod_cast hlt
    linarith
  · have : (j.val : ℝ) + 1 ≤ (i.val : ℝ) := by exact_mod_cast hgt
    linarith

/-- Unified cone contraction helper for both the upper half (`iA`) and lower half (`iB`) of
`gluedLoopCover c`. -/
private theorem gluedLoopCover_half_cone_one (c : ℕ) (I : Finset (Fin (c + 2)))
    (i₀ : Fin (c + 2)) (hi₀ : i₀ ∈ I) (y_full y_box : ℝ)
    (hfull : ![0, y_full] ∈ gluedLoopCover c i₀)
    (hstrip : ∀ k : ℕ, ![3 * (k : ℝ), y_box] ∈ gluedLoopCover c i₀)
    (hy_box : |y_box| < 1 / 2)
    (honly : ∀ j ∈ I, ¬ j.val < c → j = i₀) :
    nerveEulerChar (fun i : I => gluedLoopCover c i.val) = 1 := by
  refine nerveEulerChar_cone_one (⟨i₀, hi₀⟩ : I) ⟨![0, y_full], hfull⟩ fun S ⟨p, hp⟩ => ?_
  simp only [Set.mem_iInter] at hp
  by_cases hex : ∃ k : I, k ∈ S ∧ k.val.val < c
  · obtain ⟨k, hkS, hklt⟩ := hex
    refine ⟨![3 * (k.val.val : ℝ), y_box], Set.mem_iInter₂.mpr fun j hj => ?_⟩
    rcases Finset.mem_insert.mp hj with rfl | hjS
    · exact hstrip k.val.val
    · by_cases hjlt : j.val.val < c
      · have hjk : j = k := by_contra fun hne => Set.notMem_empty p
          (gluedLoopCover_boxes_disjoint c hjlt hklt (fun h => hne (Subtype.ext h)) ▸
            ⟨hp j hjS, hp k hkS⟩)
        subst hjk
        unfold gluedLoopCover
        simp only [hklt, ↓reduceIte, Set.mem_setOf_eq, Matrix.cons_val_zero, Matrix.cons_val_one,
          sub_self, abs_zero]
        exact ⟨by norm_num, hy_box⟩
      · dsimp only; rw [honly j.val j.2 hjlt]; exact hstrip k.val.val
  · push Not at hex
    refine ⟨![0, y_full], Set.mem_iInter₂.mpr fun j hj => ?_⟩
    rcases Finset.mem_insert.mp hj with rfl | hjS
    · exact hfull
    · dsimp only; rw [honly j.val j.2 (Nat.not_lt.mpr (hex j hjS))]; exact hfull

/-- **Explicit `ℝ²` open-convex Euler-characteristic gluing witness (`c ≥ 2` disjoint overlap →
`χ = 2 - c`):**
for every `c ≥ 2`, `gluedLoopCover c` glues two cone subcovers (`χ = 1`) along `c`
pairwise-disjoint open convex boxes in `ℝ²`, realizing `nerveEulerChar = 2 - c ≤ 0` and
`1 - nerveEulerChar = c - 1 ≥ 1`. -/
theorem gluedLoopCover_loop_birth_witness {c : ℕ} (hc : 2 ≤ c) :
    let iA : Fin (c + 2) := ⟨c, by omega⟩
    let iB : Fin (c + 2) := ⟨c + 1, by omega⟩
    let I₁ : Finset (Fin (c + 2)) := Finset.univ.erase iB
    let I₂ : Finset (Fin (c + 2)) := Finset.univ.erase iA
    (∀ i : Fin (c + 2), IsOpen (gluedLoopCover c i) ∧ Convex ℝ (gluedLoopCover c i)) ∧
    nerveEulerChar (fun i : I₁ => gluedLoopCover c i.val) = 1 ∧
    nerveEulerChar (fun i : I₂ => gluedLoopCover c i.val) = 1 ∧
    (I₁ ∩ I₂).card = c ∧
    nerveEulerChar (gluedLoopCover c) = 2 - (c : ℤ) ∧
    nerveEulerChar (gluedLoopCover c) ≤ 0 ∧
    1 - nerveEulerChar (gluedLoopCover c) = (c : ℤ) - 1 := by
  intro iA iB I₁ I₂
  have hAB : iA ≠ iB := fun h => by have := congrArg Fin.val h; dsimp only [iA, iB] at this; omega
  have hcov : I₁ ∪ I₂ = Finset.univ := by
    ext i; simp only [I₁, I₂, Finset.mem_union, Finset.mem_erase, Finset.mem_univ, and_true, iff_true]
    by_cases h : i = iB
    · exact Or.inr (h ▸ hAB.symm)
    · exact Or.inl h
  have hinter_eq : I₁ ∩ I₂ = Finset.univ.filter fun i : Fin (c + 2) => i.val < c := by
    ext i
    simp only [I₁, I₂, Finset.mem_inter, Finset.mem_erase, Finset.mem_univ, and_true,
      Finset.mem_filter, true_and]
    have hi := i.isLt
    exact ⟨fun ⟨hB, hA⟩ => by
        have : i.val ≠ c + 1 := fun h => hB (Fin.ext h)
        have : i.val ≠ c := fun h => hA (Fin.ext h); omega,
      fun hlt => ⟨fun h => by have := congrArg Fin.val h; dsimp only [iB] at this; omega,
        fun h => by have := congrArg Fin.val h; dsimp only [iA] at this; omega⟩⟩
  have hinter_card : (I₁ ∩ I₂).card = c := by
    rw [hinter_eq]
    have hbij : (Finset.univ.filter fun i : Fin (c + 2) => i.val < c).card =
        (Finset.univ : Finset (Fin c)).card :=
      Finset.card_bij (fun i hi => ⟨i.val, (Finset.mem_filter.mp hi).2⟩)
        (fun _ _ => Finset.mem_univ _) (fun _ _ _ _ h => by have hv := congrArg Fin.val h; exact Fin.ext hv)
        (fun j _ => ⟨⟨j.val, by omega⟩, Finset.mem_filter.mpr ⟨Finset.mem_univ _, j.isLt⟩, rfl⟩)
    rw [hbij, Finset.card_univ, Fintype.card_fin]
  have hglue : ∀ i ∈ I₁, i ∉ I₂ → ∀ j ∈ I₂, j ∉ I₁ →
      gluedLoopCover c i ∩ gluedLoopCover c j = ∅ := by
    intro i _ hi2 j _ hj1
    have hiA : i = iA := by simpa [I₂] using hi2
    have hjB : j = iB := by simpa [I₁] using hj1
    subst hiA hjB
    ext p; simp only [Set.mem_inter_iff, Set.mem_empty_iff_false, iff_false, not_and]
    intro hA hB; unfold gluedLoopCover at hA hB
    have hA' : 0 < p 1 ∧ p 1 < 2 := by simpa [iA] using hA
    have hB' : -2 < p 1 ∧ p 1 < 0 := by
      simpa [iB, show ¬ (c + 1 < c) by omega, show ¬ (c + 1 = c) by omega] using hB
    linarith
  have hne_box : ∀ i ∈ I₁ ∩ I₂, (gluedLoopCover c i).Nonempty := fun i hi => by
    rw [hinter_eq] at hi
    have hlt : i.val < c := (Finset.mem_filter.mp hi).2
    refine ⟨![3 * (i.val : ℝ), 0], ?_⟩
    unfold gluedLoopCover; simp only [hlt, ↓reduceIte, Set.mem_setOf_eq,
      Matrix.cons_val_zero, Matrix.cons_val_one]; norm_num
  have hdisj_inter : ∀ i ∈ I₁ ∩ I₂, ∀ j ∈ I₁ ∩ I₂, i ≠ j →
      gluedLoopCover c i ∩ gluedLoopCover c j = ∅ := fun i hi j hj hne => by
    rw [hinter_eq] at hi hj
    exact gluedLoopCover_boxes_disjoint c (Finset.mem_filter.mp hi).2
      (Finset.mem_filter.mp hj).2 hne
  have hchi1 : nerveEulerChar (fun i : I₁ => gluedLoopCover c i.val) = 1 :=
    gluedLoopCover_half_cone_one c I₁ iA (Finset.mem_erase.mpr ⟨hAB, Finset.mem_univ _⟩) 1 (1 / 4)
      (by unfold gluedLoopCover; simp [iA])
      (fun _ => by unfold gluedLoopCover; simp [iA]; norm_num) (by norm_num)
      (fun j hj hjlt => Fin.ext (by
        have h1 : j.val ≠ c + 1 := fun h => (Finset.mem_erase.mp hj).1 (Fin.ext h)
        have h2 := j.isLt; dsimp only [iA]; omega))
  have hchi2 : nerveEulerChar (fun i : I₂ => gluedLoopCover c i.val) = 1 :=
    gluedLoopCover_half_cone_one c I₂ iB (Finset.mem_erase.mpr ⟨hAB.symm, Finset.mem_univ _⟩) (-1) (-(1 / 4))
      (by unfold gluedLoopCover; simp [iB, show ¬ (c + 1 < c) by omega])
      (fun _ => by unfold gluedLoopCover; simp [iB, show ¬ (c + 1 < c) by omega]; norm_num) (by norm_num)
      (fun j hj hjlt => Fin.ext (by
        have h1 : j.val ≠ c := fun h => (Finset.mem_erase.mp hj).1 (Fin.ext h)
        have h2 := j.isLt; dsimp only [iB]; omega))
  have hbirth := cover_gluing_loop_birth (gluedLoopCover c) I₁ I₂ hcov hglue hchi1 hchi2 hne_box hdisj_inter
  rw [hinter_card] at hbirth
  exact ⟨gluedLoopCover_isOpen_and_convex c, hchi1, hchi2, hinter_card,
    hbirth.2.1, (hbirth.2.2 hc).1, (hbirth.2.2 hc).2.1⟩

end DiscreteMayerVietorisCalculus



/-! ## Part III: Arbitrary-Degree Simplicial Eckmann-Hodge Betti Calculus -/






section SimplicialEckmannHodgeBetti

-- =============================================================================
-- Section 1: Abstract Simplicial Complexes, Cochains, Coboundary & Hodge Laplacians
-- =============================================================================

/-- Abstract finite simplicial complex predicate: does not contain `∅` and is downward-closed
under nonempty subsets. -/
def IsSimplicialComplex {ι : Type*} (K : Finset (Finset ι)) : Prop :=
  ∅ ∉ K ∧ ∀ ⦃T S : Finset ι⦄, T ∈ K → S.Nonempty → S ⊆ T → S ∈ K

/-- Union of two simplicial complexes is a simplicial complex. -/
theorem IsSimplicialComplex.union {ι : Type*} [DecidableEq ι]
    {K₁ K₂ : Finset (Finset ι)} (h₁ : IsSimplicialComplex K₁) (h₂ : IsSimplicialComplex K₂) :
    IsSimplicialComplex (K₁ ∪ K₂) := by
  refine ⟨fun h => (Finset.mem_union.mp h).elim h₁.1 h₂.1, fun T S hT hSne hST => ?_⟩
  rcases Finset.mem_union.mp hT with hT₁ | hT₂
  · exact Finset.mem_union_left K₂ (h₁.2 hT₁ hSne hST)
  · exact Finset.mem_union_right K₁ (h₂.2 hT₂ hSne hST)

/-- Intersection of two simplicial complexes is a simplicial complex. -/
theorem IsSimplicialComplex.inter {ι : Type*} [DecidableEq ι]
    {K₁ K₂ : Finset (Finset ι)} (h₁ : IsSimplicialComplex K₁) (h₂ : IsSimplicialComplex K₂) :
    IsSimplicialComplex (K₁ ∩ K₂) := by
  refine ⟨fun h => h₁.1 (Finset.mem_inter.mp h).1, fun T S hT hSne hST => ?_⟩
  rcases Finset.mem_inter.mp hT with ⟨hT₁, hT₂⟩
  exact Finset.mem_inter.mpr ⟨h₁.2 hT₁ hSne hST, h₂.2 hT₂ hSne hST⟩

/-- The Čech nerve `nerveNonemptySimplices U` of any finite cover is a simplicial complex. -/
theorem nerve_isSimplicialComplex {X ι : Type*} [Fintype ι] [DecidableEq ι] (U : ι → Set X) :
    IsSimplicialComplex (nerveNonemptySimplices U) := by
  classical
  refine ⟨?_, fun T S hT hSne hST => ?_⟩
  · simp [nerveNonemptySimplices]
  · simp only [nerveNonemptySimplices, Finset.mem_filter, Finset.mem_univ, true_and] at hT ⊢
    obtain ⟨x, hx⟩ := hT.2
    exact ⟨hSne, x, Set.mem_iInter₂.mpr fun i hi => Set.mem_iInter₂.mp hx i (hST hi)⟩

/-- Real `q`-cochain Euclidean space `C^q(K; ℝ)` indexed by `q`-simplices (`|S| = q + 1`) of `K`. -/
abbrev SimplicialCochain {ι : Type*} (K : Finset (Finset ι)) (q : ℕ) : Type _ :=
  EuclideanSpace ℝ {S : Finset ι // S ∈ K ∧ S.card = q + 1}

/-- The `j`-th codimension-1 face of a `(q + 1)`-simplex `τ` in sorted vertex order. -/
def faceSimplex {ι : Type*} [LinearOrder ι] {K : Finset (Finset ι)}
    (hK : IsSimplicialComplex K) {q : ℕ}
    (τ : {S : Finset ι // S ∈ K ∧ S.card = q + 2}) (j : Fin (q + 2)) :
    {S : Finset ι // S ∈ K ∧ S.card = q + 1} :=
  let v := τ.1.orderEmbOfFin τ.2.2 j
  have hv : v ∈ τ.1 := Finset.orderEmbOfFin_mem τ.1 τ.2.2 j
  have hcard : (τ.1.erase v).card = q + 1 := by rw [Finset.card_erase_of_mem hv, τ.2.2]; omega
  ⟨τ.1.erase v, hK.2 τ.2.1 (Finset.card_pos.mp (by omega)) (Finset.erase_subset v τ.1), hcard⟩

/-- Arbitrary-degree simplicial coboundary operator `d_q : C^q(K; ℝ) → C^{q+1}(K; ℝ)`:
`(d_q ω)(τ) = ∑_{j=0}^{q+1} (-1)^j ω(∂_j τ)`. -/
noncomputable def simplicialCoboundary {ι : Type*} [Fintype ι] [LinearOrder ι]
    (K : Finset (Finset ι)) (hK : IsSimplicialComplex K) (q : ℕ) :
    SimplicialCochain K q →ₗ[ℝ] SimplicialCochain K (q + 1) where
  toFun ω := (EuclideanSpace.equiv _ ℝ).symm fun τ =>
    ∑ j : Fin (q + 2), (-1 : ℝ) ^ (j : ℕ) * ω (faceSimplex hK τ j)
  map_add' _ _ := by ext τ; simp [mul_add, Finset.sum_add_distrib]
  map_smul' _ _ := by ext τ; simp [mul_left_comm, Finset.mul_sum]

/-- Up-Laplacian `L_q^up = d_q^* ∘ d_q : C^q(K; ℝ) → C^q(K; ℝ)`. -/
noncomputable def upLaplacian {ι : Type*} [Fintype ι] [LinearOrder ι]
    (K : Finset (Finset ι)) (hK : IsSimplicialComplex K) (q : ℕ) :
    SimplicialCochain K q →ₗ[ℝ] SimplicialCochain K q :=
  (LinearMap.adjoint (simplicialCoboundary K hK q)).comp (simplicialCoboundary K hK q)

/-- Down-Laplacian `L_q^down = d_{q-1} ∘ d_{q-1}^* : C^q(K; ℝ) → C^q(K; ℝ)` (`0` at `q = 0`). -/
noncomputable def downLaplacian {ι : Type*} [Fintype ι] [LinearOrder ι]
    (K : Finset (Finset ι)) (hK : IsSimplicialComplex K) :
    (q : ℕ) → SimplicialCochain K q →ₗ[ℝ] SimplicialCochain K q
  | 0 => 0
  | q + 1 => (simplicialCoboundary K hK q).comp (LinearMap.adjoint (simplicialCoboundary K hK q))

/-- Total Eckmann–Hodge Laplacian `L_q = L_q^down + L_q^up : C^q(K; ℝ) → C^q(K; ℝ)`. -/
noncomputable def hodgeLaplacian {ι : Type*} [Fintype ι] [LinearOrder ι]
    (K : Finset (Finset ι)) (hK : IsSimplicialComplex K) (q : ℕ) :
    SimplicialCochain K q →ₗ[ℝ] SimplicialCochain K q :=
  downLaplacian K hK q + upLaplacian K hK q

/-- Exact `q`-th real simplicial Betti number `β_q(K) = dim(ker d_q) - dim(range d_{q-1})`. -/
noncomputable def simplicialBetti {ι : Type*} [Fintype ι] [LinearOrder ι]
    (K : Finset (Finset ι)) (hK : IsSimplicialComplex K) : ℕ → ℕ
  | 0 => Module.finrank ℝ (LinearMap.ker (simplicialCoboundary K hK 0))
  | q + 1 =>
      Module.finrank ℝ (LinearMap.ker (simplicialCoboundary K hK (q + 1))) -
        Module.finrank ℝ (LinearMap.range (simplicialCoboundary K hK q))

/-- Dimension of the `q`-cochain space equals the combinatorial `f`-vector entry `complexFVec K q`. -/
theorem simplicialCochain_finrank_eq_complexFVec {ι : Type*} [Fintype ι] [LinearOrder ι]
    (K : Finset (Finset ι)) (q : ℕ) :
    Module.finrank ℝ (SimplicialCochain K q) = complexFVec K q := by
  have heq : Module.finrank ℝ (SimplicialCochain K q) =
      Fintype.card {S : Finset ι // S ∈ K ∧ S.card = q + 1} := by
    rw [(EuclideanSpace.equiv {S : Finset ι // S ∈ K ∧ S.card = q + 1} ℝ).finrank_eq,
      Module.finrank_pi]
  rw [heq]
  unfold complexFVec
  rw [Fintype.card_subtype]
  congr 1
  ext S
  simp

-- =============================================================================
-- Section 2: Order-Embedding Helpers & Arbitrary-Degree Cochain Identity d² = 0
-- =============================================================================

private lemma strictMono_eq_of_range_eq {ι : Type*} [LinearOrder ι] {n : ℕ}
    {f g : Fin n → ι} (hf : StrictMono f) (hg : StrictMono g)
    (hrange : ∀ x, (∃ i, f i = x) ↔ (∃ i, g i = x)) :
    f = g := by
  funext i
  induction hval : i.val using Nat.strong_induction_on generalizing i with
  | h m ih =>
    subst hval
    have hle1 : g i ≤ f i := by
      obtain ⟨k, hk⟩ := (hrange (f i)).mp ⟨i, rfl⟩
      rw [← hk]
      apply hg.monotone
      by_contra hlt
      push Not at hlt
      have hfk : f k = g k := ih k.val hlt k rfl
      have : f k < f i := hf hlt
      rw [hfk, hk] at this
      exact lt_irrefl _ this
    have hle2 : f i ≤ g i := by
      obtain ⟨k, hk⟩ := (hrange (g i)).mpr ⟨i, rfl⟩
      rw [← hk]
      apply hf.monotone
      by_contra hlt
      push Not at hlt
      have hgk : f k = g k := ih k.val hlt k rfl
      have : g k < g i := hg hlt
      rw [← hgk, hk] at this
      exact lt_irrefl _ this
    exact le_antisymm hle2 hle1

private lemma orderEmbOfFin_erase_eq {ι : Type*} [LinearOrder ι] {s : Finset ι} {n : ℕ}
    (hs : s.card = n + 1) (j : Fin (n + 1)) :
    let v := s.orderEmbOfFin hs j
    have hv : v ∈ s := Finset.orderEmbOfFin_mem s hs j
    have hcard : (s.erase v).card = n := by rw [Finset.card_erase_of_mem hv, hs]; omega
    ∀ i : Fin n, (s.erase v).orderEmbOfFin hcard i = s.orderEmbOfFin hs (j.succAbove i) := by
  intro v hv hcard
  have hfn : (s.erase v).orderEmbOfFin hcard = fun i : Fin n => s.orderEmbOfFin hs (j.succAbove i) := by
    apply strictMono_eq_of_range_eq (Finset.orderEmbOfFin _ hcard).strictMono
    · exact (Finset.orderEmbOfFin s hs).strictMono.comp (Fin.strictMono_succAbove j)
    · intro x
      constructor
      · rintro ⟨i, hi⟩
        have hmem := Finset.orderEmbOfFin_mem (s.erase v) hcard i
        rw [hi] at hmem
        obtain ⟨hnev, hxs⟩ := Finset.mem_erase.mp hmem
        have hrange := Finset.range_orderEmbOfFin s hs
        have hxmem : x ∈ Set.range (s.orderEmbOfFin hs) := by rw [hrange]; exact hxs
        obtain ⟨k, hk⟩ := hxmem
        have hkj : k ≠ j := fun h => hnev (by rw [← hk, h])
        obtain ⟨r, rfl⟩ := Fin.exists_succAbove_eq hkj
        exact ⟨r, hk⟩
      · rintro ⟨i, hi⟩
        have hmem_s := Finset.orderEmbOfFin_mem s hs (j.succAbove i)
        have hne : s.orderEmbOfFin hs (j.succAbove i) ≠ v := fun h =>
          Fin.succAbove_ne j i ((s.orderEmbOfFin hs).injective h)
        have hmem_er : s.orderEmbOfFin hs (j.succAbove i) ∈ s.erase v :=
          Finset.mem_erase.mpr ⟨hne, hmem_s⟩
        have hrange := Finset.range_orderEmbOfFin (s.erase v) hcard
        have hxmem : s.orderEmbOfFin hs (j.succAbove i) ∈ Set.range ((s.erase v).orderEmbOfFin hcard) := by
          rw [hrange]; exact hmem_er
        rw [← hi]
        exact hxmem
  intro i
  exact congrFun hfn i

private def cosimplicialSwap {q : ℕ} (p : Fin (q + 3) × Fin (q + 2)) :
    Fin (q + 3) × Fin (q + 2) :=
  if h : p.2.val < p.1.val then
    (⟨p.2.val, by omega⟩, ⟨p.1.val - 1, by omega⟩)
  else
    (⟨p.2.val + 1, by omega⟩, ⟨p.1.val, by omega⟩)

private lemma cosimplicialSwap_involutive {q : ℕ} (p : Fin (q + 3) × Fin (q + 2)) :
    cosimplicialSwap (cosimplicialSwap p) = p := by
  rcases p with ⟨j, i⟩
  unfold cosimplicialSwap
  split_ifs with h1 h2 h3
  · dsimp only at h1 h2; omega
  · dsimp only at h1 h2; exact Prod.ext (Fin.ext (by dsimp only; omega)) (Fin.ext rfl)
  · dsimp only at h1 h3; exact Prod.ext (Fin.ext rfl) (Fin.ext (by dsimp only; omega))
  · dsimp only at h1 h3; omega

private lemma cosimplicialSwap_face_eq {ι : Type*} [LinearOrder ι] {K : Finset (Finset ι)}
    (hK : IsSimplicialComplex K) {q : ℕ}
    (τ : {S : Finset ι // S ∈ K ∧ S.card = q + 3})
    (p : Fin (q + 3) × Fin (q + 2)) :
    faceSimplex hK (faceSimplex hK τ (cosimplicialSwap p).1) (cosimplicialSwap p).2 =
      faceSimplex hK (faceSimplex hK τ p.1) p.2 := by
  rcases p with ⟨j, i⟩
  apply Subtype.ext
  have hface : ∀ (a : Fin (q + 3)) (b : Fin (q + 2)),
      (faceSimplex hK (faceSimplex hK τ a) b).1 =
        (τ.1.erase (τ.1.orderEmbOfFin τ.2.2 a)).erase
          (τ.1.orderEmbOfFin τ.2.2 (a.succAbove b)) := fun a b => by
    change ((faceSimplex hK τ a).1.erase
      ((faceSimplex hK τ a).1.orderEmbOfFin (faceSimplex hK τ a).2.2 b)) = _
    have h1 := orderEmbOfFin_erase_eq τ.2.2 a b
    change (τ.1.erase (τ.1.orderEmbOfFin τ.2.2 a)).erase
      ((τ.1.erase (τ.1.orderEmbOfFin τ.2.2 a)).orderEmbOfFin _ b) = _
    rw [h1]
  rw [hface, hface]
  unfold cosimplicialSwap
  split_ifs with hlt
  · dsimp only at hlt
    have hsucc1 : j.succAbove i = ⟨i.val, by omega⟩ := by
      unfold Fin.succAbove
      have hcast : i.castSucc < j := hlt
      simp only [hcast, ↓reduceIte]; rfl
    have hsucc2 : (⟨i.val, by omega⟩ : Fin (q + 3)).succAbove ⟨j.val - 1, by omega⟩ = j := by
      unfold Fin.succAbove
      have hnot : ¬ (⟨j.val - 1, by omega⟩ : Fin (q + 2)).castSucc < (⟨i.val, by omega⟩ : Fin (q + 3)) := by
        show ¬ (j.val - 1 < i.val); omega
      simp only [hnot, ↓reduceIte]
      ext; show j.val - 1 + 1 = j.val; omega
    rw [hsucc1, hsucc2, Finset.erase_right_comm]
  · dsimp only at hlt
    have hsucc1 : j.succAbove i = ⟨i.val + 1, by omega⟩ := by
      unfold Fin.succAbove
      have hnot : ¬ i.castSucc < j := hlt
      simp only [hnot, ↓reduceIte]; rfl
    have hsucc2 : (⟨i.val + 1, by omega⟩ : Fin (q + 3)).succAbove ⟨j.val, by omega⟩ = j := by
      unfold Fin.succAbove
      have hcast : (⟨j.val, by omega⟩ : Fin (q + 2)).castSucc < (⟨i.val + 1, by omega⟩ : Fin (q + 3)) := by
        show j.val < i.val + 1; omega
      simp only [hcast, ↓reduceIte]
      ext; rfl
    rw [hsucc1, hsucc2, Finset.erase_right_comm]

private lemma cosimplicialSwap_sign {q : ℕ} (p : Fin (q + 3) × Fin (q + 2)) :
    (-1 : ℝ) ^ ((cosimplicialSwap p).1.val + (cosimplicialSwap p).2.val) =
      -((-1 : ℝ) ^ (p.1.val + p.2.val)) := by
  rcases p with ⟨j, i⟩
  unfold cosimplicialSwap
  dsimp only
  split_ifs with hlt
  · have hsum : j.val + i.val = (i.val + (j.val - 1)) + 1 := by omega
    rw [hsum, pow_succ]; ring
  · have hsum : i.val + 1 + j.val = (j.val + i.val) + 1 := by omega
    rw [hsum, pow_succ]; ring

/-- **Arbitrary-degree cochain complex identity (`d_{q+1} ∘ d_q = 0`):**
for every finite simplicial complex `K` and degree `q : ℕ`, successive coboundary maps compose
to zero. -/
theorem simplicialCoboundary_comp_zero {ι : Type*} [Fintype ι] [LinearOrder ι]
    (K : Finset (Finset ι)) (hK : IsSimplicialComplex K) (q : ℕ) :
    (simplicialCoboundary K hK (q + 1)).comp (simplicialCoboundary K hK q) = 0 := by
  ext ω τ
  simp only [LinearMap.comp_apply, LinearMap.zero_apply]
  change (∑ j : Fin (q + 3), (-1 : ℝ) ^ (j : ℕ) *
      (∑ i : Fin (q + 2), (-1 : ℝ) ^ (i : ℕ) * ω (faceSimplex hK (faceSimplex hK τ j) i))) = 0
  have hexp : (∑ j : Fin (q + 3), (-1 : ℝ) ^ (j : ℕ) *
      (∑ i : Fin (q + 2), (-1 : ℝ) ^ (i : ℕ) * ω (faceSimplex hK (faceSimplex hK τ j) i))) =
      ∑ p : Fin (q + 3) × Fin (q + 2),
        (-1 : ℝ) ^ (p.1.val + p.2.val) * ω (faceSimplex hK (faceSimplex hK τ p.1) p.2) := by
    rw [Fintype.sum_prod_type]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [pow_add]; ring
  rw [hexp]
  let f : Fin (q + 3) × Fin (q + 2) → ℝ := fun p =>
    (-1 : ℝ) ^ (p.1.val + p.2.val) * ω (faceSimplex hK (faceSimplex hK τ p.1) p.2)
  have hbij : ∑ p : Fin (q + 3) × Fin (q + 2), f (cosimplicialSwap p) =
      ∑ p : Fin (q + 3) × Fin (q + 2), f p :=
    Fintype.sum_bijective cosimplicialSwap
      (Function.Involutive.bijective cosimplicialSwap_involutive) _ _ fun _ => rfl
  have hneg : ∀ p, f (cosimplicialSwap p) = -f p := fun p => by
    dsimp only [f]
    rw [cosimplicialSwap_face_eq hK τ p, cosimplicialSwap_sign p]; ring
  have hsum_neg : ∑ p : Fin (q + 3) × Fin (q + 2), f (cosimplicialSwap p) =
      -(∑ p : Fin (q + 3) × Fin (q + 2), f p) := by
    rw [← Finset.sum_neg_distrib]
    exact Finset.sum_congr rfl fun p _ => hneg p
  linarith

/-- Coboundary image inclusion `range d_q ≤ ker d_{q+1}` for all `q : ℕ`. -/
theorem simplicialCoboundary_range_le_ker {ι : Type*} [Fintype ι] [LinearOrder ι]
    (K : Finset (Finset ι)) (hK : IsSimplicialComplex K) (q : ℕ) :
    LinearMap.range (simplicialCoboundary K hK q) ≤
      LinearMap.ker (simplicialCoboundary K hK (q + 1)) :=
  LinearMap.range_le_ker_iff.mpr (simplicialCoboundary_comp_zero K hK q)

-- =============================================================================
-- Section 3: Eckmann–Hodge Harmonic Kernel Theorem & Euler–Poincaré Identity
-- =============================================================================

/-- Degree-0 Eckmann–Hodge kernel characterization: `ker L₀ = ker d₀`. -/
theorem hodgeLaplacian_ker_eq_zero {ι : Type*} [Fintype ι] [LinearOrder ι]
    (K : Finset (Finset ι)) (hK : IsSimplicialComplex K) :
    LinearMap.ker (hodgeLaplacian K hK 0) =
      LinearMap.ker (simplicialCoboundary K hK 0) := by
  ext ω
  simp only [LinearMap.mem_ker, hodgeLaplacian, downLaplacian, zero_add, upLaplacian,
    LinearMap.comp_apply]
  constructor
  · intro h
    have hinner : inner ℝ (simplicialCoboundary K hK 0 ω) (simplicialCoboundary K hK 0 ω) = 0 := by
      rw [← LinearMap.adjoint_inner_left, h, inner_zero_left]
    exact inner_self_eq_zero.mp hinner
  · intro h
    rw [h, map_zero]

/-- Degree-`(q + 1)` Eckmann–Hodge kernel characterization:
`ker L_{q+1} = ker d_{q+1} ⊓ (range d_q)ᗮ`. -/
theorem hodgeLaplacian_ker_eq_succ {ι : Type*} [Fintype ι] [LinearOrder ι]
    (K : Finset (Finset ι)) (hK : IsSimplicialComplex K) (q : ℕ) :
    LinearMap.ker (hodgeLaplacian K hK (q + 1)) =
      LinearMap.ker (simplicialCoboundary K hK (q + 1)) ⊓
        (LinearMap.range (simplicialCoboundary K hK q))ᗮ := by
  ext ω
  simp only [LinearMap.mem_ker, Submodule.mem_inf, Submodule.mem_orthogonal,
    LinearMap.mem_range, hodgeLaplacian, downLaplacian, upLaplacian,
    LinearMap.add_apply, LinearMap.comp_apply]
  constructor
  · intro h
    have hsum :
        inner ℝ (LinearMap.adjoint (simplicialCoboundary K hK q) ω)
          (LinearMap.adjoint (simplicialCoboundary K hK q) ω) +
        inner ℝ (simplicialCoboundary K hK (q + 1) ω) (simplicialCoboundary K hK (q + 1) ω) = 0 := by
      have h1 : inner ℝ (simplicialCoboundary K hK q
          (LinearMap.adjoint (simplicialCoboundary K hK q) ω)) ω =
          inner ℝ (LinearMap.adjoint (simplicialCoboundary K hK q) ω)
            (LinearMap.adjoint (simplicialCoboundary K hK q) ω) := by
        rw [← LinearMap.adjoint_inner_right]
      have h2 : inner ℝ (LinearMap.adjoint (simplicialCoboundary K hK (q + 1))
          (simplicialCoboundary K hK (q + 1) ω)) ω =
          inner ℝ (simplicialCoboundary K hK (q + 1) ω) (simplicialCoboundary K hK (q + 1) ω) := by
        rw [LinearMap.adjoint_inner_left]
      rw [← h1, ← h2, ← inner_add_left, h, inner_zero_left]
    have hnn1 : 0 ≤ inner ℝ (LinearMap.adjoint (simplicialCoboundary K hK q) ω)
        (LinearMap.adjoint (simplicialCoboundary K hK q) ω) := real_inner_self_nonneg
    have hnn2 : 0 ≤ inner ℝ (simplicialCoboundary K hK (q + 1) ω)
        (simplicialCoboundary K hK (q + 1) ω) := real_inner_self_nonneg
    have hup0 : inner ℝ (simplicialCoboundary K hK (q + 1) ω)
        (simplicialCoboundary K hK (q + 1) ω) = 0 := by linarith
    have hadj0 : inner ℝ (LinearMap.adjoint (simplicialCoboundary K hK q) ω)
        (LinearMap.adjoint (simplicialCoboundary K hK q) ω) = 0 := by linarith
    have hker_up : simplicialCoboundary K hK (q + 1) ω = 0 :=
      inner_self_eq_zero.mp hup0
    have hker_adj : LinearMap.adjoint (simplicialCoboundary K hK q) ω = 0 :=
      inner_self_eq_zero.mp hadj0
    refine ⟨hker_up, ?_⟩
    rintro _ ⟨η, rfl⟩
    rw [← LinearMap.adjoint_inner_right, hker_adj, inner_zero_right]
  · rintro ⟨hup, horth⟩
    have hadj : LinearMap.adjoint (simplicialCoboundary K hK q) ω = 0 := by
      apply ext_inner_left ℝ
      intro η
      rw [LinearMap.adjoint_inner_right, inner_zero_right]
      exact horth (simplicialCoboundary K hK q η) ⟨η, rfl⟩
    rw [hadj, hup, map_zero, map_zero, add_zero]

/-- **Discrete Eckmann–Hodge Theorem (`hodge_harmonic_finrank_eq_betti`):**
for every finite simplicial complex `K` and every degree `q : ℕ`, the dimension of the harmonic
space `ker (hodgeLaplacian K hK q)` equals the exact simplicial Betti number `simplicialBetti K hK q`. -/
theorem hodge_harmonic_finrank_eq_betti {ι : Type*} [Fintype ι] [LinearOrder ι]
    (K : Finset (Finset ι)) (hK : IsSimplicialComplex K) (q : ℕ) :
    Module.finrank ℝ (LinearMap.ker (hodgeLaplacian K hK q)) = simplicialBetti K hK q := by
  cases q with
  | zero =>
    rw [hodgeLaplacian_ker_eq_zero K hK]
    rfl
  | succ q =>
    rw [hodgeLaplacian_ker_eq_succ K hK q]
    simp only [simplicialBetti]
    set A := LinearMap.range (simplicialCoboundary K hK q)
    set B := LinearMap.ker (simplicialCoboundary K hK (q + 1))
    have hAB : A ≤ B := simplicialCoboundary_range_le_ker K hK q
    have hsup : A ⊔ (B ⊓ Aᗮ) = B := by
      apply le_antisymm
      · exact sup_le hAB inf_le_left
      · intro x hxB
        have hmem : x ∈ A ⊔ Aᗮ := by
          rw [Submodule.sup_orthogonal_of_hasOrthogonalProjection]; trivial
        obtain ⟨a, ha, c, hc, rfl⟩ := Submodule.mem_sup.mp hmem
        have hcB : c ∈ B := by
          have := B.sub_mem hxB (hAB ha)
          simpa using this
        exact Submodule.mem_sup.mpr ⟨a, ha, c, ⟨hcB, hc⟩, rfl⟩
    have hinf : A ⊓ (B ⊓ Aᗮ) = ⊥ := by
      rw [eq_bot_iff]
      intro x ⟨hxA, _, hxOrth⟩
      have : x ∈ A ⊓ Aᗮ := ⟨hxA, hxOrth⟩
      rw [Submodule.inf_orthogonal_eq_bot] at this
      exact this
    have hdim := Submodule.finrank_sup_add_finrank_inf_eq A (B ⊓ Aᗮ)
    rw [hsup, hinf, finrank_bot, add_zero] at hdim
    omega

/-- All simplicial Betti numbers vanish at degrees `q ≥ Fintype.card ι`. -/
theorem simplicialBetti_eq_zero_of_card_le {ι : Type*} [Fintype ι] [LinearOrder ι]
    (K : Finset (Finset ι)) (hK : IsSimplicialComplex K) {q : ℕ} (hq : Fintype.card ι ≤ q) :
    simplicialBetti K hK q = 0 := by
  have hf0 : complexFVec K q = 0 := by
    unfold complexFVec
    rw [Finset.card_eq_zero, Finset.eq_empty_iff_forall_notMem]
    intro S hS
    have hcard := (Finset.mem_filter.mp hS).2
    have hle := Finset.card_le_univ S
    omega
  have hdim0 : Module.finrank ℝ (SimplicialCochain K q) = 0 := by
    rw [simplicialCochain_finrank_eq_complexFVec, hf0]
  have hker0 : Module.finrank ℝ (LinearMap.ker (simplicialCoboundary K hK q)) = 0 :=
    Nat.eq_zero_of_le_zero (hdim0 ▸ Submodule.finrank_le _)
  cases q with
  | zero => exact hker0
  | succ q =>
    simp only [simplicialBetti]
    rw [hker0, Nat.zero_sub]

/-- **Euler–Poincaré Betti Identity (`euler_poincare_betti_identity`):**
for every finite simplicial complex `K`, the alternating `f`-vector sum `complexEulerChar K`
equals the alternating sum of exact simplicial Betti numbers `∑_{q < |ι|} (-1)^q β_q(K)`. -/
theorem euler_poincare_betti_identity {ι : Type*} [Fintype ι] [LinearOrder ι]
    (K : Finset (Finset ι)) (hK : IsSimplicialComplex K) :
    complexEulerChar K =
      ∑ q ∈ Finset.range (Fintype.card ι), (-1 : ℤ) ^ q * (simplicialBetti K hK q : ℤ) := by
  rw [complexEulerChar_eq_alternating_fVec]
  set N := Fintype.card ι
  let c : ℕ → ℕ := fun q => Module.finrank ℝ (SimplicialCochain K q)
  let z : ℕ → ℕ := fun q => Module.finrank ℝ (LinearMap.ker (simplicialCoboundary K hK q))
  let b : ℕ → ℕ := fun q => Module.finrank ℝ (LinearMap.range (simplicialCoboundary K hK q))
  have hrn : ∀ q, b q + z q = c q := fun q =>
    LinearMap.finrank_range_add_finrank_ker (simplicialCoboundary K hK q)
  have hble : ∀ q, b q ≤ z (q + 1) := fun q =>
    Submodule.finrank_mono (simplicialCoboundary_range_le_ker K hK q)
  have hcf : ∀ q, c q = complexFVec K q := fun q =>
    simplicialCochain_finrank_eq_complexFVec K q
  have htelescope : ∀ m : ℕ, 1 ≤ m →
      ∑ q ∈ Finset.range m, (-1 : ℤ) ^ q * (simplicialBetti K hK q : ℤ) =
        (∑ q ∈ Finset.range m, (-1 : ℤ) ^ q * (c q : ℤ)) -
          (-1 : ℤ) ^ (m - 1) * (b (m - 1) : ℤ) := by
    intro m hm
    induction m with
    | zero => omega
    | succ m ih =>
      cases m with
      | zero =>
        rw [zero_add, Finset.sum_range_one, Finset.sum_range_one]
        simp only [pow_zero, one_mul, Nat.sub_self]
        have h0 := hrn 0
        have hbetti0 : simplicialBetti K hK 0 = z 0 := rfl
        rw [hbetti0]
        omega
      | succ k =>
        rw [Finset.sum_range_succ (n := k + 1), Finset.sum_range_succ (n := k + 1), ih (by omega)]
        have hbetti : (simplicialBetti K hK (k + 1) : ℤ) = (z (k + 1) : ℤ) - (b k : ℤ) := by
          simp only [simplicialBetti]
          exact Nat.cast_sub (hble k)
        have hrnk : (b (k + 1) : ℤ) + (z (k + 1) : ℤ) = (c (k + 1) : ℤ) := by
          exact_mod_cast hrn (k + 1)
        simp only [Nat.add_sub_cancel]
        rw [hbetti, pow_succ (-1 : ℤ) k, ← hrnk]
        ring
  cases hN : N with
  | zero => simp
  | succ m =>
    have htele := htelescope (m + 1) (by omega)
    have hbm : b m = 0 := by
      have hf0 : complexFVec K (m + 1) = 0 := by
        unfold complexFVec
        rw [Finset.card_eq_zero, Finset.eq_empty_iff_forall_notMem]
        intro S hS
        have hcard := (Finset.mem_filter.mp hS).2
        have hle : S.card ≤ m + 1 := hN ▸ Finset.card_le_univ S
        omega
      have hdim0 : Module.finrank ℝ (SimplicialCochain K (m + 1)) = 0 := by
        rw [simplicialCochain_finrank_eq_complexFVec, hf0]
      exact Nat.eq_zero_of_le_zero (hdim0 ▸ Submodule.finrank_le _)
    simp only [Nat.add_sub_cancel] at htele
    rw [hbm, Nat.cast_zero, mul_zero, sub_zero] at htele
    rw [htele]
    exact Finset.sum_congr rfl fun q _ => by rw [hcf q]

-- =============================================================================
-- Section 4: Arbitrary-Apex Cone Acyclicity & Exact Hollow-Simplex Betti Numbers
-- =============================================================================

/-- Signed cone homotopy `h_q : C^{q+1}(K; ℝ) → C^q(K; ℝ)` for an arbitrary cone apex `i₀ : ι`:
`(h_q ω)(σ) = (-1)^{|{v ∈ σ | v < i₀}|} ω(insert i₀ σ)` if `i₀ ∉ σ`, and `0` if `i₀ ∈ σ`. -/
noncomputable def coneHomotopy {ι : Type*} [Fintype ι] [LinearOrder ι]
    {K : Finset (Finset ι)} (i₀ : ι) (hcone : ∀ S ∈ K, insert i₀ S ∈ K) (q : ℕ) :
    SimplicialCochain K (q + 1) →ₗ[ℝ] SimplicialCochain K q where
  toFun ω := (EuclideanSpace.equiv _ ℝ).symm fun σ =>
    if hmem : i₀ ∈ σ.1 then 0
    else
      have hcard : (insert i₀ σ.1).card = q + 2 := by
        rw [Finset.card_insert_of_notMem hmem, σ.2.2]
      (-1 : ℝ) ^ ((σ.1.filter (· < i₀)).card) *
        ω ⟨insert i₀ σ.1, hcone σ.1 σ.2.1, hcard⟩
  map_add' ω₁ ω₂ := by
    ext σ
    change (if hmem : i₀ ∈ σ.1 then (0 : ℝ) else
        (-1 : ℝ) ^ ((σ.1.filter (· < i₀)).card) * (ω₁ _ + ω₂ _)) =
      (if hmem : i₀ ∈ σ.1 then (0 : ℝ) else (-1 : ℝ) ^ ((σ.1.filter (· < i₀)).card) * ω₁ _) +
      (if hmem : i₀ ∈ σ.1 then (0 : ℝ) else (-1 : ℝ) ^ ((σ.1.filter (· < i₀)).card) * ω₂ _)
    split_ifs <;> ring
  map_smul' r ω := by
    ext σ
    change (if hmem : i₀ ∈ σ.1 then (0 : ℝ) else
        (-1 : ℝ) ^ ((σ.1.filter (· < i₀)).card) * (r * ω _)) =
      r * (if hmem : i₀ ∈ σ.1 then (0 : ℝ) else (-1 : ℝ) ^ ((σ.1.filter (· < i₀)).card) * ω _)
    split_ifs <;> ring

private lemma orderEmbOfFin_lt_iff {ι : Type*} [LinearOrder ι] {s : Finset ι} {n : ℕ}
    (hs : s.card = n) (i₀ : ι) (r : Fin n) :
    s.orderEmbOfFin hs r < i₀ ↔ r.val < (s.filter (· < i₀)).card := by
  set p := (s.filter (· < i₀)).card
  have hcard_eq : (Finset.univ.filter fun j : Fin n => s.orderEmbOfFin hs j < i₀).card = p := by
    have himg : (Finset.univ.filter fun j : Fin n => s.orderEmbOfFin hs j < i₀).image
        (s.orderEmbOfFin hs) = s.filter (· < i₀) := by
      ext x
      simp only [Finset.mem_image, Finset.mem_filter, Finset.mem_univ, true_and]
      constructor
      · rintro ⟨j, hj, rfl⟩
        exact ⟨Finset.orderEmbOfFin_mem s hs j, hj⟩
      · rintro ⟨hxs, hxlt⟩
        have hrange := Finset.range_orderEmbOfFin s hs
        have hxmem : x ∈ Set.range (s.orderEmbOfFin hs) := by rw [hrange]; exact hxs
        obtain ⟨j, hj⟩ := hxmem
        exact ⟨j, hj.symm ▸ hxlt, hj⟩
    rw [show p = (s.filter (· < i₀)).card from rfl, ← himg,
      Finset.card_image_of_injective _ (s.orderEmbOfFin hs).injective]
  constructor
  · intro hlt
    by_contra hge
    push Not at hge
    have hsub : (Finset.univ.filter fun j : Fin n => j.val ≤ r.val) ⊆
        (Finset.univ.filter fun j : Fin n => s.orderEmbOfFin hs j < i₀) := by
      intro j hj
      simp only [Finset.mem_filter, Finset.mem_univ, true_and] at hj ⊢
      exact lt_of_le_of_lt ((s.orderEmbOfFin hs).monotone hj) hlt
    have hcard_le := Finset.card_le_card hsub
    have hcard_left : (Finset.univ.filter fun j : Fin n => j.val ≤ r.val).card = r.val + 1 := by
      have hbij : (Finset.univ.filter fun j : Fin n => j.val ≤ r.val).card =
          (Finset.range (r.val + 1)).card :=
        Finset.card_bij (fun j _ => j.val)
          (fun j hj => Finset.mem_range.mpr (by
            have := (Finset.mem_filter.mp hj).2; omega))
          (fun _ _ _ _ h => Fin.ext h)
          (fun k hk => ⟨⟨k, by have := Finset.mem_range.mp hk; have := r.isLt; omega⟩,
            Finset.mem_filter.mpr ⟨Finset.mem_univ _, by
              have := Finset.mem_range.mp hk; dsimp only; omega⟩, rfl⟩)
      rw [hbij, Finset.card_range]
    rw [hcard_eq, hcard_left] at hcard_le
    omega
  · intro hrlt
    by_contra hnotlt
    have hsub : (Finset.univ.filter fun j : Fin n => s.orderEmbOfFin hs j < i₀) ⊆
        (Finset.univ.filter fun j : Fin n => j.val < r.val) := by
      intro j hj
      simp only [Finset.mem_filter, Finset.mem_univ, true_and] at hj ⊢
      by_contra hge
      push Not at hge
      exact hnotlt (lt_of_le_of_lt ((s.orderEmbOfFin hs).monotone hge) hj)
    have hcard_le := Finset.card_le_card hsub
    have hcard_right : (Finset.univ.filter fun j : Fin n => j.val < r.val).card = r.val := by
      have hbij : (Finset.univ.filter fun j : Fin n => j.val < r.val).card =
          (Finset.range r.val).card :=
        Finset.card_bij (fun j _ => j.val)
          (fun j hj => Finset.mem_range.mpr (Finset.mem_filter.mp hj).2)
          (fun _ _ _ _ h => Fin.ext h)
          (fun k hk => ⟨⟨k, by have := Finset.mem_range.mp hk; have := r.isLt; omega⟩,
            Finset.mem_filter.mpr ⟨Finset.mem_univ _, Finset.mem_range.mp hk⟩, rfl⟩)
      rw [hbij, Finset.card_range]
    rw [hcard_eq, hcard_right] at hcard_le
    omega

private lemma orderEmbOfFin_insert_eq {ι : Type*} [LinearOrder ι] {s : Finset ι} {n : ℕ}
    (hs : s.card = n) {i₀ : ι} (hi₀ : i₀ ∉ s) :
    let p := (s.filter (· < i₀)).card
    have hp : p ≤ n := hs ▸ Finset.card_filter_le s (· < i₀)
    have hcard : (insert i₀ s).card = n + 1 := by rw [Finset.card_insert_of_notMem hi₀, hs]
    ∀ j : Fin (n + 1),
      (insert i₀ s).orderEmbOfFin hcard j =
        if hlt : j.val < p then s.orderEmbOfFin hs ⟨j.val, by omega⟩
        else if heq : j.val = p then i₀
        else s.orderEmbOfFin hs ⟨j.val - 1, by have := j.isLt; omega⟩ := by
  intro p hp hcard
  let g : Fin (n + 1) → ι := fun j =>
    if hlt : j.val < p then s.orderEmbOfFin hs ⟨j.val, by have := j.isLt; omega⟩
    else if heq : j.val = p then i₀
    else s.orderEmbOfFin hs ⟨j.val - 1, by have := j.isLt; omega⟩
  have hgt_i0 : ∀ r : Fin n, p ≤ r.val → i₀ < s.orderEmbOfFin hs r := fun r hr => by
    have hnotlt : ¬ s.orderEmbOfFin hs r < i₀ := by
      rw [orderEmbOfFin_lt_iff hs i₀ r]; omega
    have hne : s.orderEmbOfFin hs r ≠ i₀ := fun h =>
      hi₀ (h ▸ Finset.orderEmbOfFin_mem s hs r)
    exact lt_of_le_of_ne (le_of_not_gt hnotlt) hne.symm
  have hg_mono : StrictMono g := by
    intro a b hab
    have habv : a.val < b.val := hab
    have ha_lt := a.isLt
    have hb_lt := b.isLt
    dsimp only [g]
    split_ifs with h1 h2 h3 h4 h5 h6
    · exact (s.orderEmbOfFin hs).strictMono (show (⟨a.val, by omega⟩ : Fin n) < ⟨b.val, by omega⟩ from habv)
    · exact (orderEmbOfFin_lt_iff hs i₀ ⟨a.val, by omega⟩).mpr h1
    · exact (s.orderEmbOfFin hs).strictMono (show (⟨a.val, by omega⟩ : Fin n) < ⟨b.val - 1, by omega⟩ by
        show a.val < b.val - 1; omega)
    · omega
    · omega
    · exact hgt_i0 ⟨b.val - 1, by omega⟩ (by show p ≤ b.val - 1; omega)
    · omega
    · omega
    · exact (s.orderEmbOfFin hs).strictMono (show (⟨a.val - 1, by omega⟩ : Fin n) < ⟨b.val - 1, by omega⟩ by
        show a.val - 1 < b.val - 1; omega)
  have hfn : (insert i₀ s).orderEmbOfFin hcard = g := by
    apply strictMono_eq_of_range_eq (Finset.orderEmbOfFin _ hcard).strictMono hg_mono
    intro x
    constructor
    · rintro ⟨j, hj⟩
      have hmem := Finset.orderEmbOfFin_mem (insert i₀ s) hcard j
      rw [hj] at hmem
      rcases Finset.mem_insert.mp hmem with hxi | hxs
      · refine ⟨⟨p, by omega⟩, ?_⟩
        dsimp only [g]; simp [hxi]
      · have hrange := Finset.range_orderEmbOfFin s hs
        have hxmem : x ∈ Set.range (s.orderEmbOfFin hs) := by rw [hrange]; exact hxs
        obtain ⟨r, hr_eq⟩ := hxmem
        by_cases hr : r.val < p
        · refine ⟨⟨r.val, by omega⟩, ?_⟩
          dsimp only [g]; simp [hr, hr_eq]
        · refine ⟨⟨r.val + 1, by omega⟩, ?_⟩
          have h1 : ¬ r.val + 1 < p := by omega
          have h2 : ¬ r.val + 1 = p := by omega
          dsimp only [g]; simp [h1, h2, hr_eq]
    · rintro ⟨j, hj⟩
      have hmem : g j ∈ insert i₀ s := by
        dsimp only [g]
        split_ifs
        · exact Finset.mem_insert_of_mem (Finset.orderEmbOfFin_mem s hs _)
        · exact Finset.mem_insert_self i₀ s
        · exact Finset.mem_insert_of_mem (Finset.orderEmbOfFin_mem s hs _)
      have hrange := Finset.range_orderEmbOfFin (insert i₀ s) hcard
      have hxmem : x ∈ Set.range ((insert i₀ s).orderEmbOfFin hcard) := by
        rw [hrange, ← hj]; exact hmem
      exact hxmem
  intro j
  exact congrFun hfn j

private lemma coneHomotopy_identity {ι : Type*} [Fintype ι] [LinearOrder ι]
    {K : Finset (Finset ι)} (hK : IsSimplicialComplex K)
    (i₀ : ι) (hcone : ∀ S ∈ K, insert i₀ S ∈ K) (q : ℕ)
    (ω : SimplicialCochain K (q + 1)) :
    simplicialCoboundary K hK q (coneHomotopy i₀ hcone q ω) +
      coneHomotopy i₀ hcone (q + 1) (simplicialCoboundary K hK (q + 1) ω) = ω := by
  ext σ
  simp only [PiLp.add_apply]
  by_cases hi₀ : i₀ ∈ σ.1
  · -- Subcase A: i₀ ∈ σ. Second term vanishes; only j with σ_j = i₀ survives in first term.
    have hterm2 : coneHomotopy i₀ hcone (q + 1) (simplicialCoboundary K hK (q + 1) ω) σ = 0 := by
      change (if hmem : i₀ ∈ σ.1 then (0 : ℝ) else _) = 0
      simp [hi₀]
    rw [hterm2, add_zero]
    change (∑ j : Fin (q + 2), (-1 : ℝ) ^ (j : ℕ) *
      (coneHomotopy i₀ hcone q ω) (faceSimplex hK σ j)) = ω σ
    have hrange := Finset.range_orderEmbOfFin σ.1 σ.2.2
    have hi0_rng : i₀ ∈ Set.range (σ.1.orderEmbOfFin σ.2.2) := by rw [hrange]; exact hi₀
    obtain ⟨j₀, hj₀⟩ := hi0_rng
    rw [Finset.sum_eq_single j₀]
    · have hnotmem : i₀ ∉ (faceSimplex hK σ j₀).1 := by
        change i₀ ∉ σ.1.erase (σ.1.orderEmbOfFin σ.2.2 j₀)
        rw [hj₀]; exact Finset.notMem_erase i₀ σ.1
      have hins : insert i₀ (faceSimplex hK σ j₀).1 = σ.1 := by
        change insert i₀ (σ.1.erase (σ.1.orderEmbOfFin σ.2.2 j₀)) = σ.1
        rw [hj₀, Finset.insert_erase hi₀]
      have hflt : ((faceSimplex hK σ j₀).1.filter (· < i₀)).card = j₀.val := by
        have hfilt_eq : (faceSimplex hK σ j₀).1.filter (· < i₀) = σ.1.filter (· < i₀) := by
          change (σ.1.erase (σ.1.orderEmbOfFin σ.2.2 j₀)).filter (· < i₀) = σ.1.filter (· < i₀)
          rw [hj₀]
          ext x
          simp only [Finset.mem_filter, Finset.mem_erase]
          exact ⟨fun ⟨⟨_, hxs⟩, hlt⟩ => ⟨hxs, hlt⟩, fun ⟨hxs, hlt⟩ => ⟨⟨ne_of_lt hlt, hxs⟩, hlt⟩⟩
        rw [hfilt_eq]
        have hlt_iff := orderEmbOfFin_lt_iff σ.2.2 i₀
        by_contra hne
        rcases lt_or_gt_of_ne hne with hlt | hgt
        · have hlt2 : σ.1.orderEmbOfFin σ.2.2 ⟨(σ.1.filter (· < i₀)).card, by omega⟩ < i₀ := by
            have hsm := (σ.1.orderEmbOfFin σ.2.2).strictMono
              (show (⟨(σ.1.filter (· < i₀)).card, by omega⟩ : Fin (q + 2)) < j₀ from hlt)
            rwa [hj₀] at hsm
          have := (hlt_iff ⟨(σ.1.filter (· < i₀)).card, by omega⟩).mp hlt2
          dsimp only at this; omega
        · have h2 : σ.1.orderEmbOfFin σ.2.2 j₀ < i₀ := (hlt_iff j₀).mpr hgt
          rw [hj₀] at h2
          exact lt_irrefl _ h2
      have hsubeq : (⟨insert i₀ (faceSimplex hK σ j₀).1, hcone _ (faceSimplex hK σ j₀).2.1,
          by rw [Finset.card_insert_of_notMem hnotmem, (faceSimplex hK σ j₀).2.2]⟩ :
            {S : Finset ι // S ∈ K ∧ S.card = q + 2}) = σ := Subtype.ext hins
      have hcone_eval : (coneHomotopy i₀ hcone q ω) (faceSimplex hK σ j₀) =
          (-1 : ℝ) ^ j₀.val * ω σ := by
        change (if hmem : i₀ ∈ (faceSimplex hK σ j₀).1 then (0 : ℝ) else _) = _
        simp only [hnotmem, ↓reduceDIte, hflt, hsubeq]
      rw [hcone_eval, ← mul_assoc, ← pow_add, show j₀.val + j₀.val = 2 * j₀.val by omega, pow_mul]
      norm_num
    · intro j _ hne
      have hmem : i₀ ∈ (faceSimplex hK σ j).1 := by
        change i₀ ∈ σ.1.erase (σ.1.orderEmbOfFin σ.2.2 j)
        refine Finset.mem_erase.mpr ⟨fun h => hne ((σ.1.orderEmbOfFin σ.2.2).injective (hj₀.trans h)).symm, hi₀⟩
      have hzero : (coneHomotopy i₀ hcone q ω) (faceSimplex hK σ j) = 0 := by
        change (if h : i₀ ∈ (faceSimplex hK σ j).1 then (0 : ℝ) else _) = 0
        simp [hmem]
      rw [hzero, mul_zero]
    · intro h; exact absurd (Finset.mem_univ j₀) h
  · -- Subcase B: i₀ ∉ σ. Split τ = insert i₀ σ at position p = (σ.filter (· < i₀)).card.
    set p := (σ.1.filter (· < i₀)).card
    have hp_le : p ≤ q + 2 := σ.2.2 ▸ Finset.card_filter_le σ.1 (· < i₀)
    have hτ_card : (insert i₀ σ.1).card = q + 3 := by rw [Finset.card_insert_of_notMem hi₀, σ.2.2]
    let τ : {S : Finset ι // S ∈ K ∧ S.card = q + 3} := ⟨insert i₀ σ.1, hcone σ.1 σ.2.1, hτ_card⟩
    let j₀ : Fin (q + 3) := ⟨p, by omega⟩
    have hterm1 : simplicialCoboundary K hK q (coneHomotopy i₀ hcone q ω) σ =
        ∑ r : Fin (q + 2), (-1 : ℝ) ^ (r : ℕ) *
          ((-1 : ℝ) ^ (if r.val < p then p - 1 else p) *
            ω (faceSimplex hK τ (j₀.succAbove r))) := by
      change (∑ r : Fin (q + 2), (-1 : ℝ) ^ (r : ℕ) *
        (coneHomotopy i₀ hcone q ω) (faceSimplex hK σ r)) = _
      refine Finset.sum_congr rfl fun r _ => ?_
      have hr_notmem : i₀ ∉ (faceSimplex hK σ r).1 := fun h =>
        hi₀ (Finset.mem_of_mem_erase h)
      have hflt_r : ((faceSimplex hK σ r).1.filter (· < i₀)).card =
          if r.val < p then p - 1 else p := by
        change ((σ.1.erase (σ.1.orderEmbOfFin σ.2.2 r)).filter (· < i₀)).card = _
        have hlt_iff := orderEmbOfFin_lt_iff σ.2.2 i₀ r
        split_ifs with hlt
        · have hvlt : σ.1.orderEmbOfFin σ.2.2 r < i₀ := hlt_iff.mpr hlt
          have hvmem : σ.1.orderEmbOfFin σ.2.2 r ∈ σ.1.filter (· < i₀) :=
            Finset.mem_filter.mpr ⟨Finset.orderEmbOfFin_mem σ.1 σ.2.2 r, hvlt⟩
          have hfeq : (σ.1.erase (σ.1.orderEmbOfFin σ.2.2 r)).filter (· < i₀) =
              (σ.1.filter (· < i₀)).erase (σ.1.orderEmbOfFin σ.2.2 r) := by
            ext x; simp only [Finset.mem_filter, Finset.mem_erase]; tauto
          rw [hfeq, Finset.card_erase_of_mem hvmem]
        · have hvnotlt : ¬ σ.1.orderEmbOfFin σ.2.2 r < i₀ := fun h => hlt (hlt_iff.mp h)
          have hfeq : (σ.1.erase (σ.1.orderEmbOfFin σ.2.2 r)).filter (· < i₀) =
              σ.1.filter (· < i₀) := by
            ext x; simp only [Finset.mem_filter, Finset.mem_erase]
            exact ⟨fun ⟨⟨_, hxs⟩, hxlt⟩ => ⟨hxs, hxlt⟩,
              fun ⟨hxs, hxlt⟩ => ⟨⟨fun heq => hvnotlt (heq ▸ hxlt), hxs⟩, hxlt⟩⟩
          rw [hfeq]
      have hface_eq : (⟨insert i₀ (faceSimplex hK σ r).1, hcone _ (faceSimplex hK σ r).2.1,
          by rw [Finset.card_insert_of_notMem hr_notmem, (faceSimplex hK σ r).2.2]⟩ :
            {S : Finset ι // S ∈ K ∧ S.card = q + 2}) = faceSimplex hK τ (j₀.succAbove r) := by
        apply Subtype.ext
        change insert i₀ (σ.1.erase (σ.1.orderEmbOfFin σ.2.2 r)) =
          (insert i₀ σ.1).erase ((insert i₀ σ.1).orderEmbOfFin hτ_card (j₀.succAbove r))
        have hord := orderEmbOfFin_insert_eq σ.2.2 hi₀ (j₀.succAbove r)
        have hne : σ.1.orderEmbOfFin σ.2.2 r ≠ i₀ := fun h =>
          hi₀ (h ▸ Finset.orderEmbOfFin_mem σ.1 σ.2.2 r)
        have hval_eq : (insert i₀ σ.1).orderEmbOfFin hτ_card (j₀.succAbove r) =
            σ.1.orderEmbOfFin σ.2.2 r := by
          rw [hord]
          unfold Fin.succAbove
          by_cases hlt : r.val < p
          · have hrc : r.castSucc < j₀ := hlt
            simp only [hrc, ↓reduceIte, Fin.val_castSucc]
            rw [dif_pos hlt]
          · have hrc : ¬ r.castSucc < j₀ := hlt
            have h1 : ¬ r.val + 1 < p := by omega
            have h2 : ¬ r.val + 1 = p := by omega
            simp only [hrc, ↓reduceIte, Fin.val_succ]
            rw [dif_neg h1, dif_neg h2]
            exact congrArg (σ.1.orderEmbOfFin σ.2.2) (Fin.ext (Nat.add_sub_cancel r.val 1))
        rw [hval_eq, Finset.erase_insert_of_ne hne.symm]
      have hcone_r : (coneHomotopy i₀ hcone q ω) (faceSimplex hK σ r) =
          (-1 : ℝ) ^ (if r.val < p then p - 1 else p) * ω (faceSimplex hK τ (j₀.succAbove r)) := by
        change (if hmem : i₀ ∈ (faceSimplex hK σ r).1 then (0 : ℝ) else _) = _
        simp only [hr_notmem, ↓reduceDIte, hflt_r, hface_eq]
      rw [hcone_r]
    have hterm2 : coneHomotopy i₀ hcone (q + 1) (simplicialCoboundary K hK (q + 1) ω) σ =
        ω σ + ∑ r : Fin (q + 2), (-1 : ℝ) ^ p *
          ((-1 : ℝ) ^ ((j₀.succAbove r : Fin (q + 3)).val) *
            ω (faceSimplex hK τ (j₀.succAbove r))) := by
      have hcone_s : coneHomotopy i₀ hcone (q + 1) (simplicialCoboundary K hK (q + 1) ω) σ =
          (-1 : ℝ) ^ p * (simplicialCoboundary K hK (q + 1) ω) τ := by
        change (if hmem : i₀ ∈ σ.1 then (0 : ℝ) else _) = _
        simp only [hi₀, ↓reduceDIte]
        rfl
      rw [hcone_s]
      change (-1 : ℝ) ^ p * (∑ j : Fin (q + 3), (-1 : ℝ) ^ (j : ℕ) * ω (faceSimplex hK τ j)) = _
      rw [Fin.sum_univ_succAbove _ j₀, mul_add, Finset.mul_sum]
      congr 1
      have hface_j0 : faceSimplex hK τ j₀ = σ := by
        apply Subtype.ext
        change (insert i₀ σ.1).erase ((insert i₀ σ.1).orderEmbOfFin hτ_card j₀) = σ.1
        have hord := orderEmbOfFin_insert_eq σ.2.2 hi₀ j₀
        have hlt_p : ¬ j₀.val < p := by show ¬ p < p; exact lt_irrefl p
        have heq_p : j₀.val = p := rfl
        rw [hord, dif_neg hlt_p, dif_pos heq_p, Finset.erase_insert hi₀]
      rw [hface_j0]
      change (-1 : ℝ) ^ p * ((-1 : ℝ) ^ p * ω σ) = ω σ
      rw [← mul_assoc, ← pow_add, show p + p = 2 * p by omega, pow_mul]; norm_num
    rw [hterm1, hterm2]
    have hcancel :
        (∑ r : Fin (q + 2), (-1 : ℝ) ^ (r : ℕ) *
          ((-1 : ℝ) ^ (if r.val < p then p - 1 else p) *
            ω (faceSimplex hK τ (j₀.succAbove r)))) +
        (∑ r : Fin (q + 2), (-1 : ℝ) ^ p *
          ((-1 : ℝ) ^ ((j₀.succAbove r : Fin (q + 3)).val) *
            ω (faceSimplex hK τ (j₀.succAbove r)))) = 0 := by
      rw [← Finset.sum_add_distrib]
      refine Finset.sum_eq_zero fun r _ => ?_
      unfold Fin.succAbove
      by_cases hlt : r.val < p
      · have hrc : r.castSucc < j₀ := hlt
        simp only [hlt, ↓reduceIte, hrc, Fin.val_castSucc]
        have hp_eq : p = (p - 1) + 1 := by omega
        calc (-1 : ℝ) ^ r.val * ((-1 : ℝ) ^ (p - 1) * ω (faceSimplex hK τ r.castSucc)) +
              (-1 : ℝ) ^ p * ((-1 : ℝ) ^ r.val * ω (faceSimplex hK τ r.castSucc))
            = ((-1 : ℝ) ^ r.val * (-1 : ℝ) ^ (p - 1) + (-1 : ℝ) ^ ((p - 1) + 1) * (-1 : ℝ) ^ r.val) *
                ω (faceSimplex hK τ r.castSucc) := by rw [← hp_eq]; ring
          _ = 0 := by rw [pow_succ]; ring
      · have hrc : ¬ r.castSucc < j₀ := hlt
        simp only [hlt, ↓reduceIte, hrc, Fin.val_succ]
        rw [pow_succ (-1 : ℝ) r.val]; ring
    linarith

/-- **Arbitrary-apex cone acyclicity (`cone_complex_betti_acyclic`):**
if `K` is a simplicial complex containing `{i₀}` and closed under `insert i₀`, then
`β_0(K) = 1` and `β_q(K) = 0` for every `q ≥ 1` (works for any `i₀ : ι`, not only the minimum). -/
theorem cone_complex_betti_acyclic {ι : Type*} [Fintype ι] [LinearOrder ι]
    {K : Finset (Finset ι)} (hK : IsSimplicialComplex K) (i₀ : ι) (hi₀ : ({i₀} : Finset ι) ∈ K)
    (hcone : ∀ S ∈ K, insert i₀ S ∈ K) (q : ℕ) :
    simplicialBetti K hK q = if q = 0 then 1 else 0 := by
  cases q with
  | zero =>
    simp only [↓reduceIte]
    unfold simplicialBetti
    let v₀ : {S : Finset ι // S ∈ K ∧ S.card = 1} := ⟨{i₀}, hi₀, Finset.card_singleton i₀⟩
    let one0 : SimplicialCochain K 0 := (EuclideanSpace.equiv _ ℝ).symm fun _ => 1
    have hone_ker : one0 ∈ LinearMap.ker (simplicialCoboundary K hK 0) := by
      rw [LinearMap.mem_ker]
      ext e
      change (∑ j : Fin 2, (-1 : ℝ) ^ (j : ℕ) * one0 (faceSimplex hK e j)) = 0
      rw [Fin.sum_univ_two]
      simp [one0]
    have hker_eq_span : LinearMap.ker (simplicialCoboundary K hK 0) = Submodule.span ℝ {one0} := by
      apply le_antisymm
      · intro ω hω
        rw [LinearMap.mem_ker] at hω
        have hconst : ∀ σ : {S : Finset ι // S ∈ K ∧ S.card = 1}, ω σ = ω v₀ := fun σ => by
          obtain ⟨v, hv⟩ := Finset.card_eq_one.mp σ.2.2
          by_cases hvi : v = i₀
          · have hseq : σ = v₀ := Subtype.ext (by rw [hv, hvi])
            rw [hseq]
          · have hpair_mem : ({i₀, v} : Finset ι) ∈ K := by
              have := hcone σ.1 σ.2.1; rw [hv] at this; exact this
            let e : {S : Finset ι // S ∈ K ∧ S.card = 2} :=
              ⟨{i₀, v}, hpair_mem, Finset.card_pair (Ne.symm hvi)⟩
            have he0 : simplicialCoboundary K hK 0 ω e = 0 := by rw [hω]; rfl
            change (∑ j : Fin 2, (-1 : ℝ) ^ (j : ℕ) * ω (faceSimplex hK e j)) = 0 at he0
            rw [Fin.sum_univ_two] at he0
            have h01 : faceSimplex hK e 0 = σ ∧ faceSimplex hK e 1 = v₀ ∨
                faceSimplex hK e 0 = v₀ ∧ faceSimplex hK e 1 = σ := by
              have hne_ord : e.1.orderEmbOfFin e.2.2 0 ≠ e.1.orderEmbOfFin e.2.2 1 :=
                fun h => by have := (e.1.orderEmbOfFin e.2.2).injective h; exact absurd this (by decide)
              have hm0 := Finset.orderEmbOfFin_mem e.1 e.2.2 0
              have hm1 := Finset.orderEmbOfFin_mem e.1 e.2.2 1
              rcases Finset.mem_insert.mp hm0 with h0 | h0
              · left
                have h1 : e.1.orderEmbOfFin e.2.2 1 = v := by
                  rcases Finset.mem_insert.mp hm1 with h1 | h1
                  · exact absurd (h0.trans h1.symm) hne_ord
                  · exact Finset.mem_singleton.mp h1
                constructor <;> apply Subtype.ext
                · change ({i₀, v} : Finset ι).erase (e.1.orderEmbOfFin e.2.2 0) = σ.1
                  rw [h0, hv, Finset.erase_insert (Finset.notMem_singleton.mpr (Ne.symm hvi))]
                · change ({i₀, v} : Finset ι).erase (e.1.orderEmbOfFin e.2.2 1) = {i₀}
                  rw [h1, Finset.pair_comm, Finset.erase_insert (Finset.notMem_singleton.mpr hvi)]
              · right
                have h0' := Finset.mem_singleton.mp h0
                have h1 : e.1.orderEmbOfFin e.2.2 1 = i₀ := by
                  rcases Finset.mem_insert.mp hm1 with h1 | h1
                  · exact h1
                  · exact absurd (h0'.trans (Finset.mem_singleton.mp h1).symm) hne_ord
                constructor <;> apply Subtype.ext
                · change ({i₀, v} : Finset ι).erase (e.1.orderEmbOfFin e.2.2 0) = {i₀}
                  rw [h0', Finset.pair_comm, Finset.erase_insert (Finset.notMem_singleton.mpr hvi)]
                · change ({i₀, v} : Finset ι).erase (e.1.orderEmbOfFin e.2.2 1) = σ.1
                  rw [h1, hv, Finset.erase_insert (Finset.notMem_singleton.mpr (Ne.symm hvi))]
            rcases h01 with ⟨ha, hb⟩ | ⟨ha, hb⟩
            · rw [ha, hb] at he0; simp at he0; linarith
            · rw [ha, hb] at he0; simp at he0; linarith
        have hEq : ω = ω v₀ • one0 := by ext σ; simp [one0, hconst σ]
        rw [hEq]
        exact Submodule.smul_mem _ _ (Submodule.subset_span (Set.mem_singleton one0))
      · exact Submodule.span_le.mpr (Set.singleton_subset_iff.mpr hone_ker)
    rw [hker_eq_span, finrank_span_singleton]
    intro h0
    have : one0 v₀ = 0 := by rw [h0]; rfl
    simp [one0] at this
  | succ q =>
    simp only [Nat.succ_ne_zero, ↓reduceIte]
    simp only [simplicialBetti]
    have heq : LinearMap.ker (simplicialCoboundary K hK (q + 1)) =
        LinearMap.range (simplicialCoboundary K hK q) := by
      apply le_antisymm
      · intro ω hω
        rw [LinearMap.mem_ker] at hω
        have hid := coneHomotopy_identity hK i₀ hcone q ω
        rw [hω, map_zero, add_zero] at hid
        exact ⟨coneHomotopy i₀ hcone q ω, hid⟩
      · exact simplicialCoboundary_range_le_ker K hK q
    rw [heq, Nat.sub_self]

private lemma simplicialBetti_eq_of_skeleton_eq {ι : Type*} [Fintype ι] [LinearOrder ι]
    {K₁ K₂ : Finset (Finset ι)} (hK₁ : IsSimplicialComplex K₁) (hK₂ : IsSimplicialComplex K₂)
    {q : ℕ}
    (hmatch : ∀ d : ℕ, d ≤ q + 1 → ∀ S : Finset ι, S.card = d + 1 → (S ∈ K₁ ↔ S ∈ K₂)) :
    simplicialBetti K₁ hK₁ q = simplicialBetti K₂ hK₂ q := by
  let equiv_d : ∀ d : ℕ, d ≤ q + 1 →
      SimplicialCochain K₁ d ≃ₗ[ℝ] SimplicialCochain K₂ d := fun d hd =>
    { toFun := fun ω => (EuclideanSpace.equiv _ ℝ).symm fun σ =>
        ω ⟨σ.1, (hmatch d hd σ.1 σ.2.2).mpr σ.2.1, σ.2.2⟩
      invFun := fun ω => (EuclideanSpace.equiv _ ℝ).symm fun σ =>
        ω ⟨σ.1, (hmatch d hd σ.1 σ.2.2).mp σ.2.1, σ.2.2⟩
      left_inv := fun ω => by ext σ; rfl
      right_inv := fun ω => by ext σ; rfl
      map_add' := fun _ _ => by ext σ; rfl
      map_smul' := fun _ _ => by ext σ; rfl }
  have hcomm : ∀ d : ℕ, (hd : d ≤ q) →
      ∀ ω : SimplicialCochain K₁ d,
        equiv_d (d + 1) (by omega) (simplicialCoboundary K₁ hK₁ d ω) =
          simplicialCoboundary K₂ hK₂ d (equiv_d d (by omega) ω) := fun d hd ω => by
    ext τ
    change (∑ j : Fin (d + 2), (-1 : ℝ) ^ (j : ℕ) *
        ω (faceSimplex hK₁ ⟨τ.1, (hmatch (d + 1) (by omega) τ.1 τ.2.2).mpr τ.2.1, τ.2.2⟩ j)) =
      ∑ j : Fin (d + 2), (-1 : ℝ) ^ (j : ℕ) *
        ω ⟨(faceSimplex hK₂ τ j).1, (hmatch d (by omega) _ (faceSimplex hK₂ τ j).2.2).mpr
          (faceSimplex hK₂ τ j).2.1, (faceSimplex hK₂ τ j).2.2⟩
    refine Finset.sum_congr rfl fun j _ => ?_
    congr 2
  have hker_eq : ∀ d : ℕ, (hd : d ≤ q) →
      Module.finrank ℝ (LinearMap.ker (simplicialCoboundary K₁ hK₁ d)) =
        Module.finrank ℝ (LinearMap.ker (simplicialCoboundary K₂ hK₂ d)) := fun d hd => by
    have hmap : (LinearMap.ker (simplicialCoboundary K₁ hK₁ d)).map (equiv_d d (by omega)).toLinearMap =
        LinearMap.ker (simplicialCoboundary K₂ hK₂ d) := by
      ext η
      simp only [Submodule.mem_map, LinearMap.mem_ker, LinearEquiv.coe_coe]
      constructor
      · rintro ⟨ω, hω, rfl⟩
        rw [← hcomm d hd ω, hω, map_zero]
      · intro hη
        refine ⟨(equiv_d d (by omega)).symm η, ?_, (equiv_d d (by omega)).apply_symm_apply η⟩
        have h1 := hcomm d hd ((equiv_d d (by omega)).symm η)
        rw [(equiv_d d (by omega)).apply_symm_apply η, hη] at h1
        exact (equiv_d (d + 1) (by omega)).injective (h1.trans (map_zero _).symm)
    rw [← hmap, LinearEquiv.finrank_map_eq]
  cases q with
  | zero => exact hker_eq 0 le_rfl
  | succ m =>
    simp only [simplicialBetti]
    have hker := hker_eq (m + 1) le_rfl
    have hrng : Module.finrank ℝ (LinearMap.range (simplicialCoboundary K₁ hK₁ m)) =
        Module.finrank ℝ (LinearMap.range (simplicialCoboundary K₂ hK₂ m)) := by
      have hmap : (LinearMap.range (simplicialCoboundary K₁ hK₁ m)).map
          (equiv_d (m + 1) (by omega)).toLinearMap =
          LinearMap.range (simplicialCoboundary K₂ hK₂ m) := by
        ext η
        simp only [Submodule.mem_map, LinearMap.mem_range, LinearEquiv.coe_coe]
        constructor
        · rintro ⟨_, ⟨ω, rfl⟩, rfl⟩
          exact ⟨equiv_d m (by omega) ω, (hcomm m (by omega) ω).symm⟩
        · rintro ⟨ω₂, rfl⟩
          exact ⟨simplicialCoboundary K₁ hK₁ m ((equiv_d m (by omega)).symm ω₂),
            ⟨_, rfl⟩, by rw [hcomm m (by omega), (equiv_d m (by omega)).apply_symm_apply]⟩
      rw [← hmap, LinearEquiv.finrank_map_eq]
    rw [hker, hrng]

/-- **Exact Arbitrary-Dimension Hollow-Simplex Betti Law (`hollowSimplexNerve_betti_exact`):**
for every `k : ℕ` and every cover `U : Fin (k + 2) → Set X` realizing `∂Δ^{k+1}`,
`β_q(∂Δ^{k+1}) = (if q = 0 then 1 else 0) + (if q = k then 1 else 0)` for all `q : ℕ`. -/
theorem hollowSimplexNerve_betti_exact {X : Type*} {k : ℕ}
    {U : Fin (k + 2) → Set X} (hU : IsHollowSimplexNerve U) (q : ℕ) :
    simplicialBetti (nerveNonemptySimplices U) (nerve_isSimplicialComplex U) q =
      (if q = 0 then 1 else 0) + (if q = k then 1 else 0) := by
  classical
  set K := nerveNonemptySimplices U
  have hK : IsSimplicialComplex K := nerve_isSimplicialComplex U
  have hmemK : ∀ S : Finset (Fin (k + 2)), S ∈ K ↔ S.Nonempty ∧ S ≠ Finset.univ := fun S => by
    simp only [K, nerveNonemptySimplices, Finset.mem_filter, Finset.mem_univ, true_and]
    exact ⟨fun ⟨hne, hsimp⟩ => ⟨hne, fun hu => hollowSimplexNerve_not_cechSimplex_univ hU (hu ▸ hsimp)⟩,
      fun ⟨hne, hne_u⟩ => ⟨hne, hU.1 S hne hne_u⟩⟩
  let Δ : Finset (Finset (Fin (k + 2))) := Finset.univ.filter Finset.Nonempty
  have hΔ : IsSimplicialComplex Δ :=
    ⟨by simp [Δ], fun _ S _ hSne _ => Finset.mem_filter.mpr ⟨Finset.mem_univ S, hSne⟩⟩
  have hΔ_cone : ∀ r : ℕ, simplicialBetti Δ hΔ r = if r = 0 then 1 else 0 :=
    cone_complex_betti_acyclic hΔ (0 : Fin (k + 2))
      (Finset.mem_filter.mpr ⟨Finset.mem_univ _, Finset.singleton_nonempty _⟩)
      (fun S _ => Finset.mem_filter.mpr ⟨Finset.mem_univ _, Finset.insert_nonempty _ S⟩)
  have hbetti_lt : ∀ r : ℕ, r < k → simplicialBetti K hK r = if r = 0 then 1 else 0 := fun r hr => by
    rw [← hΔ_cone r]
    apply simplicialBetti_eq_of_skeleton_eq hK hΔ
    intro d hd S hcard
    rw [hmemK S]
    simp only [Δ, Finset.mem_filter, Finset.mem_univ, true_and]
    have hne_u : S ≠ Finset.univ := fun hu => by
      have hc := congrArg Finset.card hu
      rw [Finset.card_univ, Fintype.card_fin] at hc; omega
    exact ⟨And.left, fun hne => ⟨hne, hne_u⟩⟩
  have hbetti_gt : ∀ r : ℕ, k < r → simplicialBetti K hK r = 0 := fun r hr => by
    have hf0 : complexFVec K r = 0 := by
      unfold complexFVec
      rw [Finset.card_eq_zero, Finset.eq_empty_iff_forall_notMem]
      intro S hS
      obtain ⟨hSK, hcard⟩ := Finset.mem_filter.mp hS
      have hle : S.card ≤ k + 2 := by simpa using Finset.card_le_univ S
      have hu : S = Finset.univ := Finset.eq_univ_of_card S (by simpa using (by omega : S.card = k + 2))
      exact ((hmemK S).mp hSK).2 hu
    have hdim0 : Module.finrank ℝ (SimplicialCochain K r) = 0 := by
      rw [simplicialCochain_finrank_eq_complexFVec, hf0]
    have hker0 : Module.finrank ℝ (LinearMap.ker (simplicialCoboundary K hK r)) = 0 :=
      Nat.eq_zero_of_le_zero (hdim0 ▸ Submodule.finrank_le _)
    cases r with
    | zero => omega
    | succ r' => simp only [simplicialBetti]; rw [hker0, Nat.zero_sub]
  cases k with
  | zero =>
    cases q with
    | zero =>
      simp only [↓reduceIte]
      simp only [simplicialBetti]
      have hf0 : complexFVec K 0 = 2 := by
        have h : K.filter (fun S => S.card = 1) = (Finset.univ : Finset (Fin 2)).powersetCard 1 := by
          ext S
          simp only [Finset.mem_filter, Finset.mem_powersetCard, Finset.subset_univ, true_and, hmemK]
          exact ⟨fun ⟨_, hc⟩ => hc, fun hc => ⟨⟨Finset.card_pos.mp (by omega), fun hu => by
            have := congrArg Finset.card hu; simp at this; omega⟩, hc⟩⟩
        unfold complexFVec
        rw [h, Finset.card_powersetCard, Finset.card_univ, Fintype.card_fin]
        decide
      have hf1 : complexFVec K 1 = 0 := by
        unfold complexFVec
        rw [Finset.card_eq_zero, Finset.eq_empty_iff_forall_notMem]
        intro S hS
        obtain ⟨hSK, hc⟩ := Finset.mem_filter.mp hS
        exact ((hmemK S).mp hSK).2 (Finset.eq_univ_of_card S (by simpa using hc))
      have hdim1 : Module.finrank ℝ (SimplicialCochain K 1) = 0 := by
        rw [simplicialCochain_finrank_eq_complexFVec, hf1]
      have hrange0 : Module.finrank ℝ (LinearMap.range (simplicialCoboundary K hK 0)) = 0 := by
        have hle : Module.finrank ℝ (LinearMap.range (simplicialCoboundary K hK 0)) ≤
            Module.finrank ℝ (SimplicialCochain K 1) :=
          Submodule.finrank_le _
        omega
      have hrn := LinearMap.finrank_range_add_finrank_ker (simplicialCoboundary K hK 0)
      rw [hrange0, zero_add, simplicialCochain_finrank_eq_complexFVec, hf0] at hrn
      exact hrn
    | succ q' =>
      simp only [Nat.succ_ne_zero, ↓reduceIte, add_zero]
      exact hbetti_gt (q' + 1) (by omega)
  | succ k' =>
    rcases lt_trichotomy q (k' + 1) with hlt | rfl | hgt
    · rw [hbetti_lt q hlt, if_neg (ne_of_lt hlt), add_zero]
    · -- q = k' + 1 ≥ 1: deduce β_{k'+1} = 1 directly from Euler–Poincaré + hollowSimplexNerve_eulerChar!
      simp only [Nat.succ_ne_zero, ↓reduceIte, zero_add]
      have hep := euler_poincare_betti_identity K hK
      have hchi : complexEulerChar K = 1 + (-1 : ℤ) ^ (k' + 1) := by
        rw [complexEulerChar_nerve_eq U, hollowSimplexNerve_eulerChar hU]
      rw [hchi, Fintype.card_fin] at hep
      rw [Finset.sum_range_succ, hbetti_gt (k' + 2) (by omega), Nat.cast_zero, mul_zero, add_zero] at hep
      rw [Finset.sum_range_succ, Finset.sum_range_succ'] at hep
      have hmid : ∑ j ∈ Finset.range k', (-1 : ℤ) ^ (j + 1) * (simplicialBetti K hK (j + 1) : ℤ) = 0 :=
        Finset.sum_eq_zero fun j hj => by
          rw [hbetti_lt (j + 1) (by have := Finset.mem_range.mp hj; omega)]
          simp
      rw [hmid, zero_add, hbetti_lt 0 (by omega)] at hep
      simp only [↓reduceIte, pow_zero, Nat.cast_one, one_mul] at hep
      have hmul : (-1 : ℤ) ^ (k' + 1) * (simplicialBetti K hK (k' + 1) : ℤ) =
          (-1 : ℤ) ^ (k' + 1) * 1 := by linarith
      have hne0 : (-1 : ℤ) ^ (k' + 1) ≠ 0 := pow_ne_zero _ (by norm_num)
      have hcast : (simplicialBetti K hK (k' + 1) : ℤ) = 1 := mul_left_cancel₀ hne0 hmul
      exact_mod_cast hcast
    · rw [hbetti_gt q hgt, if_neg (by omega), if_neg (ne_of_gt hgt)]

/-- Geometric realization corollary on `hollowSphereChart k`:
the Čech nerve of `hollowSphereChart k` on `ℝ^{k+1} \ {0}` has exact Betti numbers
`β_0 = 1`, `β_k = 1` (or `β_0 = 2` at `k = 0`), and `β_q = 0` for all other `q`. -/
theorem hollowSphereChart_betti_exact (k q : ℕ) :
    simplicialBetti (nerveNonemptySimplices (hollowSphereChart k))
      (nerve_isSimplicialComplex (hollowSphereChart k)) q =
      (if q = 0 then 1 else 0) + (if q = k then 1 else 0) :=
  hollowSimplexNerve_betti_exact (hollowSphereChart_isHollowSimplexNerve k) q

-- =============================================================================
-- Section 5: Split Exact Mayer–Vietoris Loop-Birth Calculus (β₀ & β₁)
-- =============================================================================

private noncomputable def cochainRestrict {ι : Type*} [Fintype ι] [LinearOrder ι]
    {K L : Finset (Finset ι)} (hsub : K ⊆ L) (q : ℕ) :
    SimplicialCochain L q →ₗ[ℝ] SimplicialCochain K q where
  toFun ω := (EuclideanSpace.equiv _ ℝ).symm fun σ => ω ⟨σ.1, hsub σ.2.1, σ.2.2⟩
  map_add' _ _ := by ext σ; rfl
  map_smul' _ _ := by ext σ; rfl

private lemma cochainRestrict_comm_coboundary {ι : Type*} [Fintype ι] [LinearOrder ι]
    {K L : Finset (Finset ι)} (hK : IsSimplicialComplex K) (hL : IsSimplicialComplex L)
    (hsub : K ⊆ L) (q : ℕ) (ω : SimplicialCochain L q) :
    cochainRestrict hsub (q + 1) (simplicialCoboundary L hL q ω) =
      simplicialCoboundary K hK q (cochainRestrict hsub q ω) := by
  ext τ
  change (∑ j : Fin (q + 2), (-1 : ℝ) ^ (j : ℕ) *
      ω (faceSimplex hL ⟨τ.1, hsub τ.2.1, τ.2.2⟩ j)) =
    ∑ j : Fin (q + 2), (-1 : ℝ) ^ (j : ℕ) *
      ω ⟨(faceSimplex hK τ j).1, hsub (faceSimplex hK τ j).2.1, (faceSimplex hK τ j).2.2⟩
  refine Finset.sum_congr rfl fun j _ => ?_
  congr 2

private noncomputable def cochainZeroExt {ι : Type*} [Fintype ι] [LinearOrder ι]
    {K L : Finset (Finset ι)} (q : ℕ) :
    SimplicialCochain K q →ₗ[ℝ] SimplicialCochain L q where
  toFun ω := (EuclideanSpace.equiv _ ℝ).symm fun σ =>
    if h : σ.1 ∈ K then ω ⟨σ.1, h, σ.2.2⟩ else 0
  map_add' ω₁ ω₂ := by
    ext σ
    by_cases h : σ.1 ∈ K
    · show (if h' : σ.1 ∈ K then (ω₁ + ω₂) ⟨σ.1, h', σ.2.2⟩ else (0 : ℝ)) =
        (if h' : σ.1 ∈ K then ω₁ ⟨σ.1, h', σ.2.2⟩ else (0 : ℝ)) +
        (if h' : σ.1 ∈ K then ω₂ ⟨σ.1, h', σ.2.2⟩ else (0 : ℝ))
      simp [h]
    · show (if h' : σ.1 ∈ K then (ω₁ + ω₂) ⟨σ.1, h', σ.2.2⟩ else (0 : ℝ)) =
        (if h' : σ.1 ∈ K then ω₁ ⟨σ.1, h', σ.2.2⟩ else (0 : ℝ)) +
        (if h' : σ.1 ∈ K then ω₂ ⟨σ.1, h', σ.2.2⟩ else (0 : ℝ))
      simp [h]
  map_smul' r ω := by
    ext σ
    by_cases h : σ.1 ∈ K
    · show (if h' : σ.1 ∈ K then (r • ω) ⟨σ.1, h', σ.2.2⟩ else (0 : ℝ)) =
        r * (if h' : σ.1 ∈ K then ω ⟨σ.1, h', σ.2.2⟩ else (0 : ℝ))
      simp [h]
    · show (if h' : σ.1 ∈ K then (r • ω) ⟨σ.1, h', σ.2.2⟩ else (0 : ℝ)) =
        r * (if h' : σ.1 ∈ K then ω ⟨σ.1, h', σ.2.2⟩ else (0 : ℝ))
      simp [h]

private noncomputable def mvRes {ι : Type*} [Fintype ι] [LinearOrder ι]
    (K₁ K₂ : Finset (Finset ι)) (q : ℕ) :
    SimplicialCochain (K₁ ∪ K₂) q →ₗ[ℝ] SimplicialCochain K₁ q × SimplicialCochain K₂ q :=
  LinearMap.prod (cochainRestrict Finset.subset_union_left q)
    (cochainRestrict Finset.subset_union_right q)

private noncomputable def mvDiff {ι : Type*} [Fintype ι] [LinearOrder ι]
    (K₁ K₂ : Finset (Finset ι)) (q : ℕ) :
    SimplicialCochain K₁ q × SimplicialCochain K₂ q →ₗ[ℝ] SimplicialCochain (K₁ ∩ K₂) q :=
  (cochainRestrict Finset.inter_subset_left q).comp (LinearMap.fst ℝ _ _) -
    (cochainRestrict Finset.inter_subset_right q).comp (LinearMap.snd ℝ _ _)

private lemma mvRes_injective {ι : Type*} [Fintype ι] [LinearOrder ι]
    (K₁ K₂ : Finset (Finset ι)) (q : ℕ) :
    Function.Injective (mvRes K₁ K₂ q) := by
  intro ω₁ ω₂ h
  ext σ
  rcases Finset.mem_union.mp σ.2.1 with h1 | h2
  · have hfst : cochainRestrict Finset.subset_union_left q ω₁ =
        cochainRestrict Finset.subset_union_left q ω₂ := congrArg Prod.fst h
    exact congrFun (congrArg (EuclideanSpace.equiv _ ℝ) hfst) ⟨σ.1, h1, σ.2.2⟩
  · have hsnd : cochainRestrict Finset.subset_union_right q ω₁ =
        cochainRestrict Finset.subset_union_right q ω₂ := congrArg Prod.snd h
    exact congrFun (congrArg (EuclideanSpace.equiv _ ℝ) hsnd) ⟨σ.1, h2, σ.2.2⟩

private lemma mvDiff_comp_mvRes {ι : Type*} [Fintype ι] [LinearOrder ι]
    (K₁ K₂ : Finset (Finset ι)) (q : ℕ) (ω : SimplicialCochain (K₁ ∪ K₂) q) :
    mvDiff K₁ K₂ q (mvRes K₁ K₂ q ω) = 0 := by
  ext σ
  have h1 : σ.1 ∈ K₁ ∪ K₂ := Finset.mem_union_left K₂ (Finset.mem_inter.mp σ.2.1).1
  change ω ⟨σ.1, h1, σ.2.2⟩ - ω ⟨σ.1, h1, σ.2.2⟩ = 0
  exact sub_self _

private lemma mvExact_ker_diff_le_range_res {ι : Type*} [Fintype ι] [LinearOrder ι]
    (K₁ K₂ : Finset (Finset ι)) (q : ℕ)
    {p : SimplicialCochain K₁ q × SimplicialCochain K₂ q}
    (hp : mvDiff K₁ K₂ q p = 0) :
    ∃ ω : SimplicialCochain (K₁ ∪ K₂) q, mvRes K₁ K₂ q ω = p := by
  let ω : SimplicialCochain (K₁ ∪ K₂) q := (EuclideanSpace.equiv _ ℝ).symm fun σ =>
    if h1 : σ.1 ∈ K₁ then p.1 ⟨σ.1, h1, σ.2.2⟩
    else p.2 ⟨σ.1, (Finset.mem_union.mp σ.2.1).resolve_left h1, σ.2.2⟩
  refine ⟨ω, Prod.ext ?_ ?_⟩
  · ext σ
    change (if h1 : σ.1 ∈ K₁ then p.1 ⟨σ.1, h1, σ.2.2⟩ else _) = p.1 σ
    simp [σ.2.1]
  · ext σ
    change (if h1 : σ.1 ∈ K₁ then p.1 ⟨σ.1, h1, σ.2.2⟩ else _) = p.2 σ
    split_ifs with h1
    · have h0 : (mvDiff K₁ K₂ q p) ⟨σ.1, Finset.mem_inter.mpr ⟨h1, σ.2.1⟩, σ.2.2⟩ = 0 := by
        rw [hp]; rfl
      change p.1 ⟨σ.1, h1, σ.2.2⟩ - p.2 σ = 0 at h0
      linarith
    · rfl

private noncomputable def mvD0Map {ι : Type*} [Fintype ι] [LinearOrder ι]
    {K₁ K₂ : Finset (Finset ι)} (hK₁ : IsSimplicialComplex K₁) (hK₂ : IsSimplicialComplex K₂) :
    (LinearMap.ker (simplicialCoboundary K₁ hK₁ 0) ×
        LinearMap.ker (simplicialCoboundary K₂ hK₂ 0)) →ₗ[ℝ]
      LinearMap.ker (simplicialCoboundary (K₁ ∩ K₂) (hK₁.inter hK₂) 0) where
  toFun p :=
    ⟨mvDiff K₁ K₂ 0 (p.1.1, p.2.1), by
      rw [LinearMap.mem_ker]
      have hc1 := cochainRestrict_comm_coboundary (hK₁.inter hK₂) hK₁ Finset.inter_subset_left 0 p.1.1
      have hc2 := cochainRestrict_comm_coboundary (hK₁.inter hK₂) hK₂ Finset.inter_subset_right 0 p.2.1
      have h1 : simplicialCoboundary K₁ hK₁ 0 p.1.1 = 0 := p.1.2
      have h2 : simplicialCoboundary K₂ hK₂ 0 p.2.1 = 0 := p.2.2
      change simplicialCoboundary (K₁ ∩ K₂) (hK₁.inter hK₂) 0
        (cochainRestrict Finset.inter_subset_left 0 p.1.1 -
          cochainRestrict Finset.inter_subset_right 0 p.2.1) = 0
      rw [map_sub, ← hc1, ← hc2, h1, h2, map_zero, map_zero, sub_self]⟩
  map_add' p₁ p₂ := by
    apply Subtype.ext
    exact map_add (mvDiff K₁ K₂ 0) (p₁.1.1, p₁.2.1) (p₂.1.1, p₂.2.1)
  map_smul' r p := by
    apply Subtype.ext
    exact map_smul (mvDiff K₁ K₂ 0) r (p.1.1, p.2.1)

private lemma mv_h0_finranks {ι : Type*} [Fintype ι] [LinearOrder ι]
    {K₁ K₂ : Finset (Finset ι)} (hK₁ : IsSimplicialComplex K₁) (hK₂ : IsSimplicialComplex K₂)
    (hb0₁ : simplicialBetti K₁ hK₁ 0 = 1) (hb0₂ : simplicialBetti K₂ hK₂ 0 = 1)
    (hinter : 1 ≤ simplicialBetti (K₁ ∩ K₂) (hK₁.inter hK₂) 0) :
    simplicialBetti (K₁ ∪ K₂) (hK₁.union hK₂) 0 = 1 ∧
      Module.finrank ℝ (LinearMap.range (mvD0Map hK₁ hK₂)) = 1 := by
  -- 1. ker (mvD0Map) ≃ ker (d₀^{K₁ ∪ K₂})
  let R₀ : LinearMap.ker (simplicialCoboundary (K₁ ∪ K₂) (hK₁.union hK₂) 0) →ₗ[ℝ]
      (LinearMap.ker (simplicialCoboundary K₁ hK₁ 0) ×
        LinearMap.ker (simplicialCoboundary K₂ hK₂ 0)) :=
    { toFun := fun ω =>
        (⟨cochainRestrict Finset.subset_union_left 0 ω.1, by
            rw [LinearMap.mem_ker, ← cochainRestrict_comm_coboundary hK₁ (hK₁.union hK₂), ω.2, map_zero]⟩,
         ⟨cochainRestrict Finset.subset_union_right 0 ω.1, by
            rw [LinearMap.mem_ker, ← cochainRestrict_comm_coboundary hK₂ (hK₁.union hK₂), ω.2, map_zero]⟩)
      map_add' := fun _ _ => by ext <;> rfl
      map_smul' := fun _ _ => by ext <;> rfl }
  have hR0_inj : Function.Injective R₀ := fun a b hab => by
    apply Subtype.ext
    apply mvRes_injective K₁ K₂ 0
    exact Prod.ext (congrArg (fun x => x.1.1) hab) (congrArg (fun x => x.2.1) hab)
  have hR0_rng : LinearMap.range R₀ = LinearMap.ker (mvD0Map hK₁ hK₂) := by
    ext p
    simp only [LinearMap.mem_range, LinearMap.mem_ker]
    constructor
    · rintro ⟨ω, rfl⟩
      apply Subtype.ext
      exact mvDiff_comp_mvRes K₁ K₂ 0 ω.1
    · intro hp
      have hp0 : mvDiff K₁ K₂ 0 (p.1.1, p.2.1) = 0 := congrArg Subtype.val hp
      obtain ⟨ω, hω⟩ := mvExact_ker_diff_le_range_res K₁ K₂ 0 hp0
      have hd0 : simplicialCoboundary (K₁ ∪ K₂) (hK₁.union hK₂) 0 ω = 0 := by
        apply mvRes_injective K₁ K₂ 1
        refine Prod.ext ?_ ?_
        · change cochainRestrict Finset.subset_union_left 1 _ = 0
          rw [cochainRestrict_comm_coboundary hK₁ (hK₁.union hK₂)]
          have hfst : cochainRestrict Finset.subset_union_left 0 ω = p.1.1 := congrArg Prod.fst hω
          rw [hfst]; exact p.1.2
        · change cochainRestrict Finset.subset_union_right 1 _ = 0
          rw [cochainRestrict_comm_coboundary hK₂ (hK₁.union hK₂)]
          have hsnd : cochainRestrict Finset.subset_union_right 0 ω = p.2.1 := congrArg Prod.snd hω
          rw [hsnd]; exact p.2.2
      refine ⟨⟨ω, hd0⟩, Prod.ext (Subtype.ext (congrArg Prod.fst hω))
        (Subtype.ext (congrArg Prod.snd hω))⟩
  have hker_eq : Module.finrank ℝ (LinearMap.ker (mvD0Map hK₁ hK₂)) =
      simplicialBetti (K₁ ∪ K₂) (hK₁.union hK₂) 0 := by
    rw [← hR0_rng, LinearMap.finrank_range_of_inj hR0_inj]
    rfl
  -- 2. K₁ ∩ K₂ has a 0-simplex v₀ because β₀(K₁ ∩ K₂) ≥ 1.
  have hv0_ex : Nonempty {S : Finset ι // S ∈ K₁ ∩ K₂ ∧ S.card = 1} := by
    by_contra hempty
    rw [not_nonempty_iff] at hempty
    have hdim0 : Module.finrank ℝ (SimplicialCochain (K₁ ∩ K₂) 0) = 0 := by
      rw [(EuclideanSpace.equiv _ ℝ).finrank_eq, Module.finrank_pi, Fintype.card_eq_zero]
    have hle : Module.finrank ℝ (LinearMap.ker (simplicialCoboundary (K₁ ∩ K₂) (hK₁.inter hK₂) 0)) ≤
        Module.finrank ℝ (SimplicialCochain (K₁ ∩ K₂) 0) := Submodule.finrank_le _
    have hb0 : simplicialBetti (K₁ ∩ K₂) (hK₁.inter hK₂) 0 = 0 := by
      change Module.finrank ℝ (LinearMap.ker (simplicialCoboundary (K₁ ∩ K₂) (hK₁.inter hK₂) 0)) = 0
      omega
    omega
  obtain ⟨v₀⟩ := hv0_ex
  -- 3. Constant 1-cochain on K₁ ∪ K₂ is nonzero in ker d₀^{K₁ ∪ K₂} → β₀(K₁ ∪ K₂) ≥ 1.
  let oneU : SimplicialCochain (K₁ ∪ K₂) 0 := (EuclideanSpace.equiv _ ℝ).symm fun _ => 1
  have honeU_ker : oneU ∈ LinearMap.ker (simplicialCoboundary (K₁ ∪ K₂) (hK₁.union hK₂) 0) := by
    rw [LinearMap.mem_ker]; ext e
    change (∑ j : Fin 2, (-1 : ℝ) ^ (j : ℕ) * oneU (faceSimplex (hK₁.union hK₂) e j)) = 0
    rw [Fin.sum_univ_two]; simp [oneU]
  have honeU_ne : (⟨oneU, honeU_ker⟩ : LinearMap.ker (simplicialCoboundary (K₁ ∪ K₂) (hK₁.union hK₂) 0)) ≠ 0 := by
    intro h0
    have := congrFun (congrArg (EuclideanSpace.equiv _ ℝ) (congrArg Subtype.val h0))
      ⟨v₀.1, Finset.mem_union_left K₂ (Finset.mem_inter.mp v₀.2.1).1, v₀.2.2⟩
    simp [oneU] at this
  have hge_ker : 1 ≤ simplicialBetti (K₁ ∪ K₂) (hK₁.union hK₂) 0 := by
    have hsp : Module.finrank ℝ (Submodule.span ℝ
        {(⟨oneU, honeU_ker⟩ : LinearMap.ker (simplicialCoboundary (K₁ ∪ K₂) (hK₁.union hK₂) 0))}) = 1 :=
      finrank_span_singleton honeU_ne
    exact hsp ▸ Submodule.finrank_le _
  -- 4. Constant (1_{K₁}, 0) maps to nonzero 1_{K₁ ∩ K₂} under mvD0Map → finrank (range mvD0Map) ≥ 1.
  let one1 : SimplicialCochain K₁ 0 := (EuclideanSpace.equiv _ ℝ).symm fun _ => 1
  have hone1_ker : one1 ∈ LinearMap.ker (simplicialCoboundary K₁ hK₁ 0) := by
    rw [LinearMap.mem_ker]; ext e
    change (∑ j : Fin 2, (-1 : ℝ) ^ (j : ℕ) * one1 (faceSimplex hK₁ e j)) = 0
    rw [Fin.sum_univ_two]; simp [one1]
  have hmv_ne : mvD0Map hK₁ hK₂ (⟨one1, hone1_ker⟩, 0) ≠ 0 := by
    intro h0
    have := congrFun (congrArg (EuclideanSpace.equiv _ ℝ) (congrArg Subtype.val h0)) v₀
    change (1 : ℝ) - 0 = 0 at this
    norm_num at this
  have hge_rng : 1 ≤ Module.finrank ℝ (LinearMap.range (mvD0Map hK₁ hK₂)) := by
    let y : LinearMap.range (mvD0Map hK₁ hK₂) := ⟨mvD0Map hK₁ hK₂ (⟨one1, hone1_ker⟩, 0), ⟨_, rfl⟩⟩
    have hy : y ≠ 0 := fun h => hmv_ne (congrArg Subtype.val h)
    have hsp : Module.finrank ℝ (Submodule.span ℝ {y}) = 1 := finrank_span_singleton hy
    have hle : Module.finrank ℝ (Submodule.span ℝ {y}) ≤
        Module.finrank ℝ (LinearMap.range (mvD0Map hK₁ hK₂)) := Submodule.finrank_le _
    omega
  -- 5. Rank-nullity on mvD0Map: finrank (range) + finrank (ker) = 1 + 1 = 2.
  have hrn := LinearMap.finrank_range_add_finrank_ker (mvD0Map hK₁ hK₂)
  rw [Module.finrank_prod, hker_eq] at hrn
  have hsum2 : Module.finrank ℝ (LinearMap.range (mvD0Map hK₁ hK₂)) +
      simplicialBetti (K₁ ∪ K₂) (hK₁.union hK₂) 0 = 2 := by
    have hb1 : Module.finrank ℝ (LinearMap.ker (simplicialCoboundary K₁ hK₁ 0)) = 1 := hb0₁
    have hb2 : Module.finrank ℝ (LinearMap.ker (simplicialCoboundary K₂ hK₂ 0)) = 1 := hb0₂
    omega
  exact ⟨by omega, by omega⟩

/-- **Exact Mayer–Vietoris `β₀` Gluing Theorem (`mayerVietoris_h0_connected_exact`):**
gluing two connected simplicial complexes `K₁, K₂` (`β₀ = 1`) along a nonempty overlap
(`β₀(K₁ ∩ K₂) ≥ 1`) yields a connected union (`β₀(K₁ ∪ K₂) = 1`). -/
theorem mayerVietoris_h0_connected_exact {ι : Type*} [Fintype ι] [LinearOrder ι]
    {K₁ K₂ : Finset (Finset ι)} (hK₁ : IsSimplicialComplex K₁) (hK₂ : IsSimplicialComplex K₂)
    (hb0₁ : simplicialBetti K₁ hK₁ 0 = 1) (hb0₂ : simplicialBetti K₂ hK₂ 0 = 1)
    (hinter : 1 ≤ simplicialBetti (K₁ ∩ K₂) (hK₁.inter hK₂) 0) :
    simplicialBetti (K₁ ∪ K₂) (hK₁.union hK₂) 0 = 1 :=
  (mv_h0_finranks hK₁ hK₂ hb0₁ hb0₂ hinter).1

/-- **Exact Mayer–Vietoris `β₁` Loop-Birth Theorem (`mayerVietoris_h1_loop_birth_exact`):**
gluing two `H₁`-acyclic connected simplicial complexes (`β₀ = 1, β₁ = 0`) along an overlap
with `β₀(K₁ ∩ K₂) ≥ 1` connected components creates exactly `β₁(K₁ ∪ K₂) = β₀(K₁ ∩ K₂) - 1`
independent 1-dimensional loops (with zero restriction on higher homology or `β₁(K₁ ∩ K₂)`). -/
theorem mayerVietoris_h1_loop_birth_exact {ι : Type*} [Fintype ι] [LinearOrder ι]
    {K₁ K₂ : Finset (Finset ι)} (hK₁ : IsSimplicialComplex K₁) (hK₂ : IsSimplicialComplex K₂)
    (hb0₁ : simplicialBetti K₁ hK₁ 0 = 1) (hb0₂ : simplicialBetti K₂ hK₂ 0 = 1)
    (hb1₁ : simplicialBetti K₁ hK₁ 1 = 0) (hb1₂ : simplicialBetti K₂ hK₂ 1 = 0)
    (hinter : 1 ≤ simplicialBetti (K₁ ∩ K₂) (hK₁.inter hK₂) 0) :
    simplicialBetti (K₁ ∪ K₂) (hK₁.union hK₂) 1 =
      simplicialBetti (K₁ ∩ K₂) (hK₁.inter hK₂) 0 - 1 := by
  have hrngD0 := (mv_h0_finranks hK₁ hK₂ hb0₁ hb0₂ hinter).2
  -- β₁(K_i) = 0 implies ker d₁^{K_i} = range d₀^{K_i}.
  have hker_eq_rng1 : LinearMap.ker (simplicialCoboundary K₁ hK₁ 1) =
      LinearMap.range (simplicialCoboundary K₁ hK₁ 0) := by
    have hle := simplicialCoboundary_range_le_ker K₁ hK₁ 0
    have hdim_le := Submodule.finrank_mono hle
    have hb1' : Module.finrank ℝ (LinearMap.ker (simplicialCoboundary K₁ hK₁ (0 + 1))) -
        Module.finrank ℝ (LinearMap.range (simplicialCoboundary K₁ hK₁ 0)) = 0 := hb1₁
    have hdim_eq : Module.finrank ℝ (LinearMap.range (simplicialCoboundary K₁ hK₁ 0)) =
        Module.finrank ℝ (LinearMap.ker (simplicialCoboundary K₁ hK₁ (0 + 1))) := by omega
    exact (Submodule.eq_of_le_of_finrank_eq hle hdim_eq).symm
  have hker_eq_rng2 : LinearMap.ker (simplicialCoboundary K₂ hK₂ 1) =
      LinearMap.range (simplicialCoboundary K₂ hK₂ 0) := by
    have hle := simplicialCoboundary_range_le_ker K₂ hK₂ 0
    have hdim_le := Submodule.finrank_mono hle
    have hb2' : Module.finrank ℝ (LinearMap.ker (simplicialCoboundary K₂ hK₂ (0 + 1))) -
        Module.finrank ℝ (LinearMap.range (simplicialCoboundary K₂ hK₂ 0)) = 0 := hb1₂
    have hdim_eq : Module.finrank ℝ (LinearMap.range (simplicialCoboundary K₂ hK₂ 0)) =
        Module.finrank ℝ (LinearMap.ker (simplicialCoboundary K₂ hK₂ (0 + 1))) := by omega
    exact (Submodule.eq_of_le_of_finrank_eq hle hdim_eq).symm
  -- Zero-extension lift0 : C^0(K₁ ∩ K₂) → C^0(K₁)
  let lift0 : SimplicialCochain (K₁ ∩ K₂) 0 →ₗ[ℝ] SimplicialCochain K₁ 0 :=
    cochainZeroExt (K := K₁ ∩ K₂) (L := K₁) 0
  have hlift0_res : ∀ η, cochainRestrict Finset.inter_subset_left 0 (lift0 η) = η := fun η => by
    ext σ
    show (if h : σ.1 ∈ K₁ ∩ K₂ then η ⟨σ.1, h, σ.2.2⟩ else 0) = η σ
    rw [dif_pos σ.2.1]
  have hlift0_diff : ∀ η, mvDiff K₁ K₂ 0 (lift0 η, 0) = η := fun η => by
    ext σ
    change (if h : σ.1 ∈ K₁ ∩ K₂ then η ⟨σ.1, h, σ.2.2⟩ else 0) - 0 = η σ
    simp [σ.2.1]
  -- Explicit connecting lift δ_raw : ker d₀^{K₁ ∩ K₂} → ker d₁^{K₁ ∪ K₂}
  let rawC1 : LinearMap.ker (simplicialCoboundary (K₁ ∩ K₂) (hK₁.inter hK₂) 0) →ₗ[ℝ]
      SimplicialCochain (K₁ ∪ K₂) 1 :=
    (cochainZeroExt (K := K₁) (L := K₁ ∪ K₂) 1).comp
      ((simplicialCoboundary K₁ hK₁ 0).comp
        (lift0.comp (LinearMap.ker (simplicialCoboundary (K₁ ∩ K₂) (hK₁.inter hK₂) 0)).subtype))
  have hraw_res : ∀ η : LinearMap.ker (simplicialCoboundary (K₁ ∩ K₂) (hK₁.inter hK₂) 0),
      mvRes K₁ K₂ 1 (rawC1 η) = (simplicialCoboundary K₁ hK₁ 0 (lift0 η.1), 0) := fun η => by
    refine Prod.ext ?_ ?_
    · ext e; simp [mvRes, cochainRestrict, rawC1, cochainZeroExt, e.2.1]
    · ext e
      change (if h1 : e.1 ∈ K₁ then simplicialCoboundary K₁ hK₁ 0 (lift0 η.1) ⟨e.1, h1, e.2.2⟩ else 0) = 0
      split_ifs with h1
      · have hcomm := cochainRestrict_comm_coboundary (hK₁.inter hK₂) hK₁
          Finset.inter_subset_left 0 (lift0 η.1)
        rw [hlift0_res η.1, η.2] at hcomm
        exact congrFun (congrArg (EuclideanSpace.equiv _ ℝ) hcomm)
          ⟨e.1, Finset.mem_inter.mpr ⟨h1, e.2.1⟩, e.2.2⟩
      · rfl
  let δRaw : LinearMap.ker (simplicialCoboundary (K₁ ∩ K₂) (hK₁.inter hK₂) 0) →ₗ[ℝ]
      LinearMap.ker (simplicialCoboundary (K₁ ∪ K₂) (hK₁.union hK₂) 1) :=
    LinearMap.codRestrict _ rawC1 fun η => by
      rw [LinearMap.mem_ker]
      apply mvRes_injective K₁ K₂ 2
      refine Prod.ext ?_ ?_
      · change cochainRestrict Finset.subset_union_left 2 _ = 0
        rw [cochainRestrict_comm_coboundary hK₁ (hK₁.union hK₂)]
        have hfst : cochainRestrict Finset.subset_union_left 1 (rawC1 η) =
            simplicialCoboundary K₁ hK₁ 0 (lift0 η.1) := congrArg Prod.fst (hraw_res η)
        rw [hfst]
        have hcomp := LinearMap.congr_fun (simplicialCoboundary_comp_zero K₁ hK₁ 0) (lift0 η.1)
        exact hcomp
      · change cochainRestrict Finset.subset_union_right 2 _ = 0
        rw [cochainRestrict_comm_coboundary hK₂ (hK₁.union hK₂)]
        have hsnd : cochainRestrict Finset.subset_union_right 1 (rawC1 η) = 0 :=
          congrArg Prod.snd (hraw_res η)
        rw [hsnd, map_zero]
  -- Coboundary submodule B ≤ ker d₁^{K₁ ∪ K₂} and connecting homomorphism δ : ker d₀^{K₁∩K₂} → ker d₁ / B
  let Z1 := LinearMap.ker (simplicialCoboundary (K₁ ∪ K₂) (hK₁.union hK₂) 1)
  let B1 : Submodule ℝ Z1 :=
    (LinearMap.range (simplicialCoboundary (K₁ ∪ K₂) (hK₁.union hK₂) 0)).comap Z1.subtype
  let δ : LinearMap.ker (simplicialCoboundary (K₁ ∩ K₂) (hK₁.inter hK₂) 0) →ₗ[ℝ] (Z1 ⧸ B1) :=
    B1.mkQ.comp δRaw
  have hδRaw_sub : ∀ η, Z1.subtype (δRaw η) = rawC1 η := fun _ => rfl
  -- Fact 1: δ is surjective
  have hδ_surj : Function.Surjective δ := by
    intro qα
    obtain ⟨α, rfl⟩ := Submodule.Quotient.mk_surjective B1 qα
    have hα1_ker : cochainRestrict Finset.subset_union_left 1 α.1 ∈
        LinearMap.ker (simplicialCoboundary K₁ hK₁ 1) := by
      rw [LinearMap.mem_ker, ← cochainRestrict_comm_coboundary hK₁ (hK₁.union hK₂), α.2, map_zero]
    have hα2_ker : cochainRestrict Finset.subset_union_right 1 α.1 ∈
        LinearMap.ker (simplicialCoboundary K₂ hK₂ 1) := by
      rw [LinearMap.mem_ker, ← cochainRestrict_comm_coboundary hK₂ (hK₁.union hK₂), α.2, map_zero]
    rw [hker_eq_rng1] at hα1_ker
    rw [hker_eq_rng2] at hα2_ker
    obtain ⟨f₁, hf₁⟩ := hα1_ker
    obtain ⟨f₂, hf₂⟩ := hα2_ker
    let η0 : SimplicialCochain (K₁ ∩ K₂) 0 := mvDiff K₁ K₂ 0 (f₁, f₂)
    have hη0_ker : η0 ∈ LinearMap.ker (simplicialCoboundary (K₁ ∩ K₂) (hK₁.inter hK₂) 0) := by
      rw [LinearMap.mem_ker]
      change simplicialCoboundary (K₁ ∩ K₂) (hK₁.inter hK₂) 0
        (cochainRestrict Finset.inter_subset_left 0 f₁ -
          cochainRestrict Finset.inter_subset_right 0 f₂) = 0
      rw [map_sub, ← cochainRestrict_comm_coboundary (hK₁.inter hK₂) hK₁,
        ← cochainRestrict_comm_coboundary (hK₁.inter hK₂) hK₂, hf₁, hf₂]
      exact mvDiff_comp_mvRes K₁ K₂ 1 α.1
    refine ⟨⟨η0, hη0_ker⟩, ?_⟩
    change Submodule.Quotient.mk (δRaw ⟨η0, hη0_ker⟩) = Submodule.Quotient.mk α
    rw [Submodule.Quotient.eq]
    -- Show δRaw ⟨η0, _⟩ - α ∈ B1, i.e. (rawC1 ⟨η0, _⟩ - α.1) ∈ range d₀^{K₁ ∪ K₂}
    have hdiff0 : mvDiff K₁ K₂ 0 (lift0 η0 - f₁, -f₂) = 0 := by
      have h1 : (lift0 η0 - f₁, -f₂) = (lift0 η0, 0) - (f₁, f₂) := by ext <;> simp
      rw [h1, map_sub, hlift0_diff η0]; exact sub_self _
    obtain ⟨g, hg⟩ := mvExact_ker_diff_le_range_res K₁ K₂ 0 hdiff0
    refine ⟨g, ?_⟩
    apply mvRes_injective K₁ K₂ 1
    rw [map_sub, hδRaw_sub, map_sub, hraw_res ⟨η0, hη0_ker⟩]
    refine Prod.ext ?_ ?_
    · change cochainRestrict Finset.subset_union_left 1 _ =
        simplicialCoboundary K₁ hK₁ 0 (lift0 η0) - cochainRestrict Finset.subset_union_left 1 α.1
      rw [cochainRestrict_comm_coboundary hK₁ (hK₁.union hK₂)]
      have hfst : cochainRestrict Finset.subset_union_left 0 g = lift0 η0 - f₁ := congrArg Prod.fst hg
      rw [hfst, map_sub, hf₁]
    · change cochainRestrict Finset.subset_union_right 1 _ =
        0 - cochainRestrict Finset.subset_union_right 1 α.1
      rw [cochainRestrict_comm_coboundary hK₂ (hK₁.union hK₂)]
      have hsnd : cochainRestrict Finset.subset_union_right 0 g = -f₂ := congrArg Prod.snd hg
      rw [hsnd, map_neg, hf₂, zero_sub]
  -- Fact 2: ker δ = range (mvD0Map hK₁ hK₂)
  have hδ_ker : LinearMap.ker δ = LinearMap.range (mvD0Map hK₁ hK₂) := by
    ext η
    simp only [LinearMap.mem_ker, LinearMap.mem_range, δ, LinearMap.comp_apply,
      Submodule.mkQ_apply, Submodule.Quotient.mk_eq_zero]
    constructor
    · rintro ⟨g, hg⟩
      rw [hδRaw_sub] at hg
      have hres : mvRes K₁ K₂ 1 (simplicialCoboundary (K₁ ∪ K₂) (hK₁.union hK₂) 0 g) =
          mvRes K₁ K₂ 1 (rawC1 η) := congrArg (mvRes K₁ K₂ 1) hg
      rw [hraw_res η] at hres
      let g₁ := cochainRestrict Finset.subset_union_left 0 g
      let g₂ := cochainRestrict Finset.subset_union_right 0 g
      have hc1 : lift0 η.1 - g₁ ∈ LinearMap.ker (simplicialCoboundary K₁ hK₁ 0) := by
        rw [LinearMap.mem_ker, map_sub, ← cochainRestrict_comm_coboundary hK₁ (hK₁.union hK₂)]
        have hfst : cochainRestrict Finset.subset_union_left 1
            (simplicialCoboundary (K₁ ∪ K₂) (hK₁.union hK₂) 0 g) =
            simplicialCoboundary K₁ hK₁ 0 (lift0 η.1) := congrArg Prod.fst hres
        rw [hfst, sub_self]
      have hc2 : -g₂ ∈ LinearMap.ker (simplicialCoboundary K₂ hK₂ 0) := by
        rw [LinearMap.mem_ker, map_neg, ← cochainRestrict_comm_coboundary hK₂ (hK₁.union hK₂)]
        have hsnd : cochainRestrict Finset.subset_union_right 1
            (simplicialCoboundary (K₁ ∪ K₂) (hK₁.union hK₂) 0 g) = 0 := congrArg Prod.snd hres
        rw [hsnd, neg_zero]
      refine ⟨(⟨lift0 η.1 - g₁, hc1⟩, ⟨-g₂, hc2⟩), Subtype.ext ?_⟩
      change mvDiff K₁ K₂ 0 (lift0 η.1 - g₁, -g₂) = η.1
      have hsplit : (lift0 η.1 - g₁, -g₂) = (lift0 η.1, 0) - mvRes K₁ K₂ 0 g := by
        ext <;> simp [g₁, g₂, mvRes]
      rw [hsplit, map_sub, hlift0_diff η.1, mvDiff_comp_mvRes K₁ K₂ 0 g, sub_zero]
    · rintro ⟨⟨c₁, c₂⟩, hEq⟩
      have hη : mvDiff K₁ K₂ 0 (c₁.1, c₂.1) = η.1 := congrArg Subtype.val hEq
      have hdiff0 : mvDiff K₁ K₂ 0 (lift0 η.1 - c₁.1, -c₂.1) = 0 := by
        have hsplit : (lift0 η.1 - c₁.1, -c₂.1) = (lift0 η.1, 0) - (c₁.1, c₂.1) := by ext <;> simp
        rw [hsplit, map_sub, hlift0_diff η.1, hη, sub_self]
      obtain ⟨g, hg⟩ := mvExact_ker_diff_le_range_res K₁ K₂ 0 hdiff0
      refine ⟨g, ?_⟩
      apply mvRes_injective K₁ K₂ 1
      rw [hδRaw_sub, hraw_res η]
      refine Prod.ext ?_ ?_
      · change cochainRestrict Finset.subset_union_left 1 _ = simplicialCoboundary K₁ hK₁ 0 (lift0 η.1)
        rw [cochainRestrict_comm_coboundary hK₁ (hK₁.union hK₂)]
        have hfst : cochainRestrict Finset.subset_union_left 0 g = lift0 η.1 - c₁.1 :=
          congrArg Prod.fst hg
        rw [hfst, map_sub, c₁.2, sub_zero]
      · change cochainRestrict Finset.subset_union_right 1 _ = 0
        rw [cochainRestrict_comm_coboundary hK₂ (hK₁.union hK₂)]
        have hsnd : cochainRestrict Finset.subset_union_right 0 g = -c₂.1 :=
          congrArg Prod.snd hg
        rw [hsnd, map_neg, c₂.2, neg_zero]
  -- Rank-nullity on δ and quotient finrank formula
  have hrn_δ := LinearMap.finrank_range_add_finrank_ker δ
  rw [LinearMap.range_eq_top.mpr hδ_surj, finrank_top, hδ_ker, hrngD0] at hrn_δ
  have hquot := Submodule.finrank_quotient_add_finrank B1
  have hB1_dim : Module.finrank ℝ B1 =
      Module.finrank ℝ (LinearMap.range (simplicialCoboundary (K₁ ∪ K₂) (hK₁.union hK₂) 0)) := by
    have hmap : B1.map Z1.subtype =
        LinearMap.range (simplicialCoboundary (K₁ ∪ K₂) (hK₁.union hK₂) 0) :=
      Submodule.map_comap_eq_of_le (by
        rw [Submodule.range_subtype]
        exact simplicialCoboundary_range_le_ker (K₁ ∪ K₂) (hK₁.union hK₂) 0)
    rw [← hmap, (Submodule.equivMapOfInjective Z1.subtype Subtype.val_injective B1).finrank_eq]
  rw [hB1_dim] at hquot
  change Module.finrank ℝ (LinearMap.ker (simplicialCoboundary (K₁ ∪ K₂) (hK₁.union hK₂) 1)) -
      Module.finrank ℝ (LinearMap.range (simplicialCoboundary (K₁ ∪ K₂) (hK₁.union hK₂) 0)) =
    Module.finrank ℝ (LinearMap.ker (simplicialCoboundary (K₁ ∩ K₂) (hK₁.inter hK₂) 0)) - 1
  have hZ1_eq : Module.finrank ℝ Z1 =
      Module.finrank ℝ (LinearMap.ker (simplicialCoboundary (K₁ ∪ K₂) (hK₁.union hK₂) 1)) := rfl
  omega

-- =============================================================================
-- Section 6: Concrete ∂Δ³ ∪ C₃ Euler-Proxy Failure Witness (χ = 0 while β₁ = 2)
-- =============================================================================

/-- Hollow tetrahedron `∂Δ³` embedded on vertices `{0, 1, 2, 3} ⊆ Fin 6`. -/
def hollowTetrahedronComplex : Finset (Finset (Fin 6)) :=
  (({0, 1, 2, 3} : Finset (Fin 6)).powerset.erase ∅).erase {0, 1, 2, 3}

/-- Hollow 3-cycle `C₃` on vertices `{0, 4, 5} ⊆ Fin 6` (wedged at vertex `0`). -/
def wedgeTriangleCycleComplex : Finset (Finset (Fin 6)) :=
  {{0}, {4}, {5}, {0, 4}, {4, 5}, {0, 5}}

/-- Piece `K₁ = ∂Δ³ ∪ C₃` on `Fin 6`: has `χ(K₁) = 1` despite non-trivial `β₁ = 1, β₂ = 1`. -/
def eulerProxyFailurePieceK1 : Finset (Finset (Fin 6)) :=
  hollowTetrahedronComplex ∪ wedgeTriangleCycleComplex

/-- Acyclic 1-simplex bridge `K₂ = {{3}, {4}, {3, 4}}` on `Fin 6` (cone with apex `3`). -/
def eulerProxyFailureBridgeK2 : Finset (Finset (Fin 6)) :=
  {{3}, {4}, {3, 4}}

/-- Glued complex `K₁ ∪ K₂` on `Fin 6`: `χ = 0` (Euler loop proxy `1 - χ = 1`) while `β₁ = 2`. -/
def eulerProxyFailureUnion : Finset (Finset (Fin 6)) :=
  eulerProxyFailurePieceK1 ∪ eulerProxyFailureBridgeK2

/-- `K₁ = ∂Δ³ ∪ C₃` is a valid simplicial complex. -/
theorem eulerProxyFailurePieceK1_isSimplicialComplex :
    IsSimplicialComplex eulerProxyFailurePieceK1 := by
  have h1 : IsSimplicialComplex hollowTetrahedronComplex := by
    refine ⟨by decide, fun T S hT hSne hST => ?_⟩
    simp only [hollowTetrahedronComplex, Finset.mem_erase, Finset.mem_powerset] at hT ⊢
    refine ⟨fun hu => hT.1 (Finset.Subset.antisymm hT.2.2 (hu ▸ hST)),
      Finset.Nonempty.ne_empty hSne, hST.trans hT.2.2⟩
  have h2 : IsSimplicialComplex wedgeTriangleCycleComplex := by
    refine ⟨by decide, fun T S hT hSne hST => ?_⟩
    have hmem : S ∈ T.powerset.erase ∅ :=
      Finset.mem_erase.mpr ⟨Finset.Nonempty.ne_empty hSne, Finset.mem_powerset.mpr hST⟩
    have hsub : ∀ T' ∈ wedgeTriangleCycleComplex, T'.powerset.erase ∅ ⊆ wedgeTriangleCycleComplex := by
      decide
    exact hsub T hT hmem
  exact h1.union h2

/-- `K₂ = {{3}, {4}, {3, 4}}` is a valid simplicial complex. -/
theorem eulerProxyFailureBridgeK2_isSimplicialComplex :
    IsSimplicialComplex eulerProxyFailureBridgeK2 := by
  refine ⟨by decide, fun T S hT hSne hST => ?_⟩
  have hmem : S ∈ T.powerset.erase ∅ :=
    Finset.mem_erase.mpr ⟨Finset.Nonempty.ne_empty hSne, Finset.mem_powerset.mpr hST⟩
  have hsub : ∀ T' ∈ eulerProxyFailureBridgeK2, T'.powerset.erase ∅ ⊆ eulerProxyFailureBridgeK2 := by
    decide
  exact hsub T hT hmem

/-- `K₁ ∪ K₂` is a valid simplicial complex. -/
theorem eulerProxyFailureUnion_isSimplicialComplex :
    IsSimplicialComplex eulerProxyFailureUnion :=
  eulerProxyFailurePieceK1_isSimplicialComplex.union eulerProxyFailureBridgeK2_isSimplicialComplex

private lemma star_vertex0_betti0_one {K : Finset (Finset (Fin 6))} (hK : IsSimplicialComplex K)
    (h0 : ({0} : Finset (Fin 6)) ∈ K)
    (hstar : ∀ v : Fin 6, v ≠ 0 → ({v} : Finset (Fin 6)) ∈ K → ({0, v} : Finset (Fin 6)) ∈ K) :
    simplicialBetti K hK 0 = 1 := by
  unfold simplicialBetti
  let v₀ : {S : Finset (Fin 6) // S ∈ K ∧ S.card = 1} := ⟨{0}, h0, Finset.card_singleton 0⟩
  let one0 : SimplicialCochain K 0 := (EuclideanSpace.equiv _ ℝ).symm fun _ => 1
  have hone_ker : one0 ∈ LinearMap.ker (simplicialCoboundary K hK 0) := by
    rw [LinearMap.mem_ker]; ext e
    change (∑ j : Fin 2, (-1 : ℝ) ^ (j : ℕ) * one0 (faceSimplex hK e j)) = 0
    rw [Fin.sum_univ_two]; simp [one0]
  have hker_eq : LinearMap.ker (simplicialCoboundary K hK 0) = Submodule.span ℝ {one0} := by
    apply le_antisymm
    · intro ω hω
      rw [LinearMap.mem_ker] at hω
      have hconst : ∀ σ : {S : Finset (Fin 6) // S ∈ K ∧ S.card = 1}, ω σ = ω v₀ := fun σ => by
        obtain ⟨v, hv⟩ := Finset.card_eq_one.mp σ.2.2
        by_cases hv0 : v = 0
        · exact congrArg ω (Subtype.ext (by rw [hv, hv0]))
        · have he_mem : ({0, v} : Finset (Fin 6)) ∈ K := hstar v hv0 (hv ▸ σ.2.1)
          let e : {S : Finset (Fin 6) // S ∈ K ∧ S.card = 2} :=
            ⟨{0, v}, he_mem, Finset.card_pair (Ne.symm hv0)⟩
          have he0 : simplicialCoboundary K hK 0 ω e = 0 := by rw [hω]; rfl
          change (∑ j : Fin 2, (-1 : ℝ) ^ (j : ℕ) * ω (faceSimplex hK e j)) = 0 at he0
          rw [Fin.sum_univ_two] at he0
          have h0lt : (0 : Fin 6) < v := Fin.pos_iff_ne_zero.mpr hv0
          have hord0 : e.1.orderEmbOfFin e.2.2 0 = 0 := by
            have hm0 := Finset.orderEmbOfFin_mem e.1 e.2.2 0
            have hm1 := Finset.orderEmbOfFin_mem e.1 e.2.2 1
            have hlt01 := (e.1.orderEmbOfFin e.2.2).strictMono (show (0 : Fin 2) < 1 by decide)
            rcases Finset.mem_insert.mp hm0 with h | h
            · exact h
            · rcases Finset.mem_insert.mp hm1 with h1 | h1
              · rw [Finset.mem_singleton.mp h, h1] at hlt01; exact absurd hlt01 (not_lt.mpr (Fin.zero_le v))
              · rw [Finset.mem_singleton.mp h, Finset.mem_singleton.mp h1] at hlt01; exact absurd hlt01 (lt_irrefl _)
          have hord1 : e.1.orderEmbOfFin e.2.2 1 = v := by
            have hm1 := Finset.orderEmbOfFin_mem e.1 e.2.2 1
            have hlt01 := (e.1.orderEmbOfFin e.2.2).strictMono (show (0 : Fin 2) < 1 by decide)
            rcases Finset.mem_insert.mp hm1 with h1 | h1
            · rw [hord0, h1] at hlt01; exact absurd hlt01 (lt_irrefl _)
            · exact Finset.mem_singleton.mp h1
          have hf0 : faceSimplex hK e 0 = σ := Subtype.ext (by
            change ({0, v} : Finset (Fin 6)).erase (e.1.orderEmbOfFin e.2.2 0) = σ.1
            rw [hord0, hv, Finset.erase_insert (Finset.notMem_singleton.mpr (Ne.symm hv0))])
          have hf1 : faceSimplex hK e 1 = v₀ := Subtype.ext (by
            change ({0, v} : Finset (Fin 6)).erase (e.1.orderEmbOfFin e.2.2 1) = {0}
            rw [hord1, Finset.pair_comm, Finset.erase_insert (Finset.notMem_singleton.mpr hv0)])
          rw [hf0, hf1] at he0; simp at he0; linarith
      have hEq : ω = ω v₀ • one0 := by ext σ; simp [one0, hconst σ]
      rw [hEq]
      exact Submodule.smul_mem _ _ (Submodule.subset_span (Set.mem_singleton one0))
    · exact Submodule.span_le.mpr (Set.singleton_subset_iff.mpr hone_ker)
  rw [hker_eq, finrank_span_singleton]
  intro h0'
  have : one0 v₀ = 0 := by rw [h0']; rfl
  simp [one0] at this

private lemma betti2_eq_one_of_same_triangles_as_d3
    {K : Finset (Finset (Fin 6))} (hK : IsSimplicialComplex K)
    (hdim : ∀ S ∈ K, S.card ≤ 3)
    (htri : ∀ S : Finset (Fin 6), S.card = 3 → (S ∈ K ↔ S ⊆ ({0, 1, 2, 3} : Finset (Fin 6))))
    (hedge : ∀ S : Finset (Fin 6), S.card = 2 → S ⊆ ({0, 1, 2, 3} : Finset (Fin 6)) → S ∈ K) :
    simplicialBetti K hK 2 = 1 := by
  classical
  set D3 := nerveNonemptySimplices (hollowSphereChart 2)
  have hD3 : IsSimplicialComplex D3 := nerve_isSimplicialComplex (hollowSphereChart 2)
  have hD3_b2 : simplicialBetti D3 hD3 2 = 1 := by
    simpa using hollowSphereChart_betti_exact 2 2
  have hD3_mem : ∀ T : Finset (Fin 4), T ∈ D3 ↔ T.Nonempty ∧ T ≠ Finset.univ := fun T => by
    have hU := hollowSphereChart_isHollowSimplexNerve 2
    simp only [D3, nerveNonemptySimplices, Finset.mem_filter, Finset.mem_univ, true_and]
    exact ⟨fun ⟨hne, hs⟩ => ⟨hne, fun hu => hollowSimplexNerve_not_cechSimplex_univ hU (hu ▸ hs)⟩,
      fun ⟨hne, hnu⟩ => ⟨hne, hU.1 T hne hnu⟩⟩
  let emb : Fin 4 ↪o Fin 6 := Fin.castLEOrderEmb (by omega)
  let mapS : Finset (Fin 4) → Finset (Fin 6) := fun T => T.map emb.toEmbedding
  have hmapS_sub : ∀ T : Finset (Fin 4), mapS T ⊆ ({0, 1, 2, 3} : Finset (Fin 6)) := fun T x hx => by
    obtain ⟨a, _, ha⟩ := Finset.mem_map.mp hx
    rw [← ha]
    fin_cases a <;> simp [emb]
  have hmapS_card : ∀ T : Finset (Fin 4), (mapS T).card = T.card := fun T =>
    Finset.card_map emb.toEmbedding
  have hmapS_ord : ∀ (T : Finset (Fin 4)) {n : ℕ} (hT : T.card = n) (hM : (mapS T).card = n) (j : Fin n),
      (mapS T).orderEmbOfFin hM j = emb (T.orderEmbOfFin hT j) := fun T n hT hM => by
    have hfn : (mapS T).orderEmbOfFin hM = fun j : Fin n => emb (T.orderEmbOfFin hT j) := by
      apply strictMono_eq_of_range_eq (Finset.orderEmbOfFin _ hM).strictMono
        (emb.strictMono.comp (T.orderEmbOfFin hT).strictMono)
      intro x
      constructor
      · rintro ⟨j, hj⟩
        have hm := Finset.orderEmbOfFin_mem (mapS T) hM j
        rw [hj] at hm
        obtain ⟨a, haT, ha⟩ := Finset.mem_map.mp hm
        have hrange := Finset.range_orderEmbOfFin T hT
        have hamem : a ∈ Set.range (T.orderEmbOfFin hT) := by rw [hrange]; exact haT
        obtain ⟨k, hk⟩ := hamem
        exact ⟨k, by change emb (T.orderEmbOfFin hT k) = x; rw [hk]; exact ha⟩
      · rintro ⟨j, hj⟩
        have hm : emb (T.orderEmbOfFin hT j) ∈ mapS T :=
          Finset.mem_map.mpr ⟨T.orderEmbOfFin hT j, Finset.orderEmbOfFin_mem T hT j, rfl⟩
        have hrange := Finset.range_orderEmbOfFin (mapS T) hM
        have hxmem : x ∈ Set.range ((mapS T).orderEmbOfFin hM) := by
          rw [hrange, ← hj]; exact hm
        exact hxmem
    intro j; exact congrFun hfn j
  let unmapS : Finset (Fin 6) → Finset (Fin 4) := fun S =>
    S.preimage emb (fun _ _ _ _ h => emb.injective h)
  have hmap_unmap : ∀ S : Finset (Fin 6), S ⊆ ({0, 1, 2, 3} : Finset (Fin 6)) → mapS (unmapS S) = S := by
    intro S hS
    ext x
    simp only [mapS, unmapS, Finset.mem_map, Finset.mem_preimage, RelEmbedding.coe_toEmbedding]
    constructor
    · rintro ⟨a, ha, rfl⟩; exact ha
    · intro hx
      have hx4 : x.val < 4 := by
        have := hS hx
        fin_cases x <;> simp at this ⊢
      exact ⟨⟨x.val, hx4⟩, by simpa [emb] using hx, Fin.ext rfl⟩
  have hunmap_map : ∀ T : Finset (Fin 4), unmapS (mapS T) = T := fun T => by
    ext a
    simp [mapS, unmapS]
  have hunmap_card : ∀ S : Finset (Fin 6), S ⊆ ({0, 1, 2, 3} : Finset (Fin 6)) →
      (unmapS S).card = S.card := fun S hS => by
    rw [← hmapS_card (unmapS S), hmap_unmap S hS]
  -- Linear equivalence Φ₂ : C²(D3) ≃ₗ C²(K)
  let Φ₂ : SimplicialCochain D3 2 ≃ₗ[ℝ] SimplicialCochain K 2 :=
    { toFun := fun ω => (EuclideanSpace.equiv _ ℝ).symm fun τ =>
        have hsub := (htri τ.1 τ.2.2).mp τ.2.1
        have hcard : (unmapS τ.1).card = 3 := by rw [hunmap_card τ.1 hsub, τ.2.2]
        have hmem : unmapS τ.1 ∈ D3 := (hD3_mem _).mpr ⟨Finset.card_pos.mp (by omega), fun hu => by
          have := congrArg Finset.card hu; simp at this; omega⟩
        ω ⟨unmapS τ.1, hmem, hcard⟩
      invFun := fun ω => (EuclideanSpace.equiv _ ℝ).symm fun τ =>
        have hcard : (mapS τ.1).card = 3 := by rw [hmapS_card, τ.2.2]
        have hmem : mapS τ.1 ∈ K := (htri (mapS τ.1) hcard).mpr (hmapS_sub τ.1)
        ω ⟨mapS τ.1, hmem, hcard⟩
      left_inv := fun ω => by ext τ; simp [hunmap_map]
      right_inv := fun ω => by
        ext τ
        have hsub := (htri τ.1 τ.2.2).mp τ.2.1
        simp [hmap_unmap τ.1 hsub]
      map_add' := fun _ _ => by ext τ; rfl
      map_smul' := fun _ _ => by ext τ; rfl }
  -- Restriction R₁ : C¹(K) →ₗ C¹(D3) and zero-extension E₁ : C¹(D3) →ₗ C¹(K)
  let R₁ : SimplicialCochain K 1 →ₗ[ℝ] SimplicialCochain D3 1 :=
    { toFun := fun ω => (EuclideanSpace.equiv _ ℝ).symm fun e =>
        have hcard : (mapS e.1).card = 2 := by rw [hmapS_card, e.2.2]
        have hmem : mapS e.1 ∈ K := hedge (mapS e.1) hcard (hmapS_sub e.1)
        ω ⟨mapS e.1, hmem, hcard⟩
      map_add' := fun _ _ => by ext e; rfl
      map_smul' := fun _ _ => by ext e; rfl }
  let toD3Edge : ∀ (e : {S : Finset (Fin 6) // S ∈ K ∧ S.card = 2}),
      e.1 ⊆ ({0, 1, 2, 3} : Finset (Fin 6)) → {S : Finset (Fin 4) // S ∈ D3 ∧ S.card = 2} :=
    fun e hsub =>
      have hcard : (unmapS e.1).card = 2 := by rw [hunmap_card e.1 hsub, e.2.2]
      have hmem : unmapS e.1 ∈ D3 := (hD3_mem _).mpr ⟨Finset.card_pos.mp (by omega), fun hu => by
        have := congrArg Finset.card hu; simp at this; omega⟩
      ⟨unmapS e.1, hmem, hcard⟩
  let E₁ : SimplicialCochain D3 1 →ₗ[ℝ] SimplicialCochain K 1 :=
    { toFun := fun ω => (EuclideanSpace.equiv _ ℝ).symm fun e =>
        if hsub : e.1 ⊆ ({0, 1, 2, 3} : Finset (Fin 6)) then ω (toD3Edge e hsub) else 0
      map_add' := fun ω₁ ω₂ => by
        ext e
        show (if hsub : e.1 ⊆ ({0, 1, 2, 3} : Finset (Fin 6)) then (ω₁ + ω₂) (toD3Edge e hsub) else (0 : ℝ)) =
          (if hsub : e.1 ⊆ ({0, 1, 2, 3} : Finset (Fin 6)) then ω₁ (toD3Edge e hsub) else (0 : ℝ)) +
          (if hsub : e.1 ⊆ ({0, 1, 2, 3} : Finset (Fin 6)) then ω₂ (toD3Edge e hsub) else (0 : ℝ))
        split_ifs <;> simp
      map_smul' := fun r ω => by
        ext e
        show (if hsub : e.1 ⊆ ({0, 1, 2, 3} : Finset (Fin 6)) then (r • ω) (toD3Edge e hsub) else (0 : ℝ)) =
          r * (if hsub : e.1 ⊆ ({0, 1, 2, 3} : Finset (Fin 6)) then ω (toD3Edge e hsub) else (0 : ℝ))
        split_ifs <;> simp }
  have hRE : ∀ η : SimplicialCochain D3 1, R₁ (E₁ η) = η := fun η => by
    ext e
    have hsub := hmapS_sub e.1
    have hcard : (mapS e.1).card = 2 := by rw [hmapS_card, e.2.2]
    have hmem : mapS e.1 ∈ K := hedge (mapS e.1) hcard hsub
    show (if h' : mapS e.1 ⊆ ({0, 1, 2, 3} : Finset (Fin 6)) then
      η (toD3Edge ⟨mapS e.1, hmem, hcard⟩ h') else (0 : ℝ)) = η e
    rw [dif_pos hsub]
    exact congrArg (fun x => η x) (Subtype.ext (hunmap_map e.1))
  have hcomm : ∀ ω : SimplicialCochain K 1,
      simplicialCoboundary K hK 1 ω = Φ₂ (simplicialCoboundary D3 hD3 1 (R₁ ω)) := fun ω => by
    ext τ
    have hsub := (htri τ.1 τ.2.2).mp τ.2.1
    set T := unmapS τ.1
    have hT_card : T.card = 3 := by rw [hunmap_card τ.1 hsub, τ.2.2]
    have hT_mem : T ∈ D3 := (hD3_mem T).mpr ⟨Finset.card_pos.mp (by omega), fun hu => by
      have := congrArg Finset.card hu; simp at this; omega⟩
    have hT_map : mapS T = τ.1 := hmap_unmap τ.1 hsub
    show (∑ j : Fin 3, (-1 : ℝ) ^ (j : ℕ) * ω (faceSimplex hK τ j)) =
      ∑ j : Fin 3, (-1 : ℝ) ^ (j : ℕ) *
        ω ⟨mapS (faceSimplex hD3 ⟨T, hT_mem, hT_card⟩ j).1,
          hedge _ (by rw [hmapS_card, (faceSimplex hD3 ⟨T, hT_mem, hT_card⟩ j).2.2])
            (hmapS_sub _),
          by rw [hmapS_card, (faceSimplex hD3 ⟨T, hT_mem, hT_card⟩ j).2.2]⟩
    refine Finset.sum_congr rfl fun j _ => ?_
    congr 1
    refine congrArg (fun x => ω x) (Subtype.ext ?_)
    change τ.1.erase (τ.1.orderEmbOfFin τ.2.2 j) =
      mapS (T.erase (T.orderEmbOfFin hT_card j))
    have hord := hmapS_ord T hT_card (by rw [hT_map, τ.2.2]) j
    have hord' : τ.1.orderEmbOfFin τ.2.2 j = emb (T.orderEmbOfFin hT_card j) := by
      simpa [hT_map] using hord
    rw [hord', ← hT_map]
    ext x
    simp only [mapS, Finset.mem_erase, Finset.mem_map, RelEmbedding.coe_toEmbedding]
    constructor
    · rintro ⟨hne, a, haT, rfl⟩
      exact ⟨a, ⟨fun h => hne (by rw [h]), haT⟩, rfl⟩
    · rintro ⟨a, ⟨hne, haT⟩, rfl⟩
      exact ⟨fun h => hne (emb.injective h), a, haT, rfl⟩
  -- Range equality up to Φ₂
  have hrng_map : (LinearMap.range (simplicialCoboundary D3 hD3 1)).map Φ₂.toLinearMap =
      LinearMap.range (simplicialCoboundary K hK 1) := by
    ext α
    simp only [Submodule.mem_map, LinearMap.mem_range, LinearEquiv.coe_coe]
    constructor
    · rintro ⟨_, ⟨η, rfl⟩, rfl⟩
      refine ⟨E₁ η, ?_⟩
      rw [hcomm (E₁ η), hRE η]
    · rintro ⟨ω, rfl⟩
      exact ⟨simplicialCoboundary D3 hD3 1 (R₁ ω), ⟨R₁ ω, rfl⟩, (hcomm ω).symm⟩
  have hrng_dim : Module.finrank ℝ (LinearMap.range (simplicialCoboundary K hK 1)) =
      Module.finrank ℝ (LinearMap.range (simplicialCoboundary D3 hD3 1)) := by
    rw [← hrng_map, LinearEquiv.finrank_map_eq]
  -- Both K and D3 have no 3-simplices, so ker d₂ = ⊤ in both!
  have hK_no3 : complexFVec K 3 = 0 := by
    unfold complexFVec
    rw [Finset.card_eq_zero, Finset.eq_empty_iff_forall_notMem]
    intro S hS
    obtain ⟨hSK, hc⟩ := Finset.mem_filter.mp hS
    have := hdim S hSK; omega
  have hD3_no3 : complexFVec D3 3 = 0 := by
    unfold complexFVec
    rw [Finset.card_eq_zero, Finset.eq_empty_iff_forall_notMem]
    intro S hS
    obtain ⟨hSD, hc⟩ := Finset.mem_filter.mp hS
    exact ((hD3_mem S).mp hSD).2 (Finset.eq_univ_of_card S (by simpa using hc))
  have hkerK : Module.finrank ℝ (LinearMap.ker (simplicialCoboundary K hK 2)) =
      Module.finrank ℝ (SimplicialCochain K 2) := by
    have h0 : Module.finrank ℝ (SimplicialCochain K 3) = 0 := by
      rw [simplicialCochain_finrank_eq_complexFVec, hK_no3]
    have hr0 : Module.finrank ℝ (LinearMap.range (simplicialCoboundary K hK 2)) = 0 :=
      Nat.eq_zero_of_le_zero (h0 ▸ Submodule.finrank_le _)
    have hrn := LinearMap.finrank_range_add_finrank_ker (simplicialCoboundary K hK 2)
    omega
  have hkerD3 : Module.finrank ℝ (LinearMap.ker (simplicialCoboundary D3 hD3 2)) =
      Module.finrank ℝ (SimplicialCochain D3 2) := by
    have h0 : Module.finrank ℝ (SimplicialCochain D3 3) = 0 := by
      rw [simplicialCochain_finrank_eq_complexFVec, hD3_no3]
    have hr0 : Module.finrank ℝ (LinearMap.range (simplicialCoboundary D3 hD3 2)) = 0 :=
      Nat.eq_zero_of_le_zero (h0 ▸ Submodule.finrank_le _)
    have hrn := LinearMap.finrank_range_add_finrank_ker (simplicialCoboundary D3 hD3 2)
    omega
  simp only [simplicialBetti] at hD3_b2 ⊢
  rw [hkerK, hrng_dim, ← Φ₂.finrank_eq, ← hkerD3]
  exact hD3_b2

private lemma betti_ge3_zero_of_dim2 {K : Finset (Finset (Fin 6))} (hK : IsSimplicialComplex K)
    (hdim : ∀ S ∈ K, S.card ≤ 3) {q : ℕ} (hq : 3 ≤ q) :
    simplicialBetti K hK q = 0 := by
  have hf0 : complexFVec K q = 0 := by
    unfold complexFVec
    rw [Finset.card_eq_zero, Finset.eq_empty_iff_forall_notMem]
    intro S hS
    obtain ⟨hSK, hc⟩ := Finset.mem_filter.mp hS
    have := hdim S hSK; omega
  have hdim0 : Module.finrank ℝ (SimplicialCochain K q) = 0 := by
    rw [simplicialCochain_finrank_eq_complexFVec, hf0]
  have hker0 : Module.finrank ℝ (LinearMap.ker (simplicialCoboundary K hK q)) = 0 :=
    Nat.eq_zero_of_le_zero (hdim0 ▸ Submodule.finrank_le _)
  cases q with
  | zero => omega
  | succ q' => simp only [simplicialBetti]; rw [hker0, Nat.zero_sub]

/-- Piece `K₁ = ∂Δ³ ∪ C₃` has Euler characteristic `χ(K₁) = 1` (masquerading as acyclic to `χ`). -/
theorem eulerProxyFailurePieceK1_eulerChar :
    complexEulerChar eulerProxyFailurePieceK1 = 1 := by
  decide

/-- Piece `K₁ = ∂Δ³ ∪ C₃` is connected: `β₀(K₁) = 1`. -/
theorem eulerProxyFailurePieceK1_betti0 :
    simplicialBetti eulerProxyFailurePieceK1 eulerProxyFailurePieceK1_isSimplicialComplex 0 = 1 :=
  star_vertex0_betti0_one eulerProxyFailurePieceK1_isSimplicialComplex (by decide) (by decide)

/-- Piece `K₁ = ∂Δ³ ∪ C₃` retains the hollow `∂Δ³` 2-cavity: `β₂(K₁) = 1`. -/
theorem eulerProxyFailurePieceK1_betti2 :
    simplicialBetti eulerProxyFailurePieceK1 eulerProxyFailurePieceK1_isSimplicialComplex 2 = 1 :=
  betti2_eq_one_of_same_triangles_as_d3 eulerProxyFailurePieceK1_isSimplicialComplex
    (by decide) (by decide) (by decide)

/-- Piece `K₁ = ∂Δ³ ∪ C₃` has a 1-cycle `β₁(K₁) = 1` despite `χ(K₁) = 1`. -/
theorem eulerProxyFailurePieceK1_betti1 :
    simplicialBetti eulerProxyFailurePieceK1 eulerProxyFailurePieceK1_isSimplicialComplex 1 = 1 := by
  have hep := euler_poincare_betti_identity eulerProxyFailurePieceK1
    eulerProxyFailurePieceK1_isSimplicialComplex
  rw [eulerProxyFailurePieceK1_eulerChar, Fintype.card_fin] at hep
  have hdim : ∀ S ∈ eulerProxyFailurePieceK1, S.card ≤ 3 := by decide
  have hb3 := betti_ge3_zero_of_dim2 eulerProxyFailurePieceK1_isSimplicialComplex hdim (q := 3) (by omega)
  have hb4 := betti_ge3_zero_of_dim2 eulerProxyFailurePieceK1_isSimplicialComplex hdim (q := 4) (by omega)
  have hb5 := betti_ge3_zero_of_dim2 eulerProxyFailurePieceK1_isSimplicialComplex hdim (q := 5) (by omega)
  rw [show Finset.range 6 = {0, 1, 2, 3, 4, 5} by decide] at hep
  simp only [Finset.sum_insert, Finset.mem_insert, Finset.mem_singleton, Finset.sum_singleton,
    OfNat.zero_ne_ofNat, OfNat.one_ne_ofNat, Nat.reduceEqDiff, or_self, not_false_eq_true,
    eulerProxyFailurePieceK1_betti0, eulerProxyFailurePieceK1_betti2, hb3, hb4, hb5] at hep
  norm_num at hep
  omega

/-- Bridge `K₂ = {{3}, {4}, {3, 4}}` is an acyclic cone: `β_q(K₂) = if q = 0 then 1 else 0`. -/
theorem eulerProxyFailureBridgeK2_betti (q : ℕ) :
    simplicialBetti eulerProxyFailureBridgeK2 eulerProxyFailureBridgeK2_isSimplicialComplex q =
      if q = 0 then 1 else 0 :=
  cone_complex_betti_acyclic eulerProxyFailureBridgeK2_isSimplicialComplex 3 (by decide) (by decide) q

/-- The glued union `K₁ ∪ K₂` has `χ(K₁ ∪ K₂) = 0` (Euler loop proxy `1 - χ = 1`). -/
theorem eulerProxyFailureUnion_eulerChar :
    complexEulerChar eulerProxyFailureUnion = 0 := by
  decide

/-- The glued union `K₁ ∪ K₂` is connected: `β₀(K₁ ∪ K₂) = 1`. -/
theorem eulerProxyFailureUnion_betti0 :
    simplicialBetti eulerProxyFailureUnion eulerProxyFailureUnion_isSimplicialComplex 0 = 1 :=
  star_vertex0_betti0_one eulerProxyFailureUnion_isSimplicialComplex (by decide) (by decide)

/-- The glued union `K₁ ∪ K₂` preserves the `∂Δ³` 2-cavity: `β₂(K₁ ∪ K₂) = 1`. -/
theorem eulerProxyFailureUnion_betti2 :
    simplicialBetti eulerProxyFailureUnion eulerProxyFailureUnion_isSimplicialComplex 2 = 1 :=
  betti2_eq_one_of_same_triangles_as_d3 eulerProxyFailureUnion_isSimplicialComplex
    (by decide) (by decide) (by decide)

/-- **Euler-Proxy Failure Witness (`eulerProxyFailureUnion_betti1`):**
gluing `K₁ = ∂Δ³ ∪ C₃` (`χ = 1`) to the acyclic bridge `K₂ = {{3}, {4}, {3, 4}}` (`χ = 1`)
along two vertices yields `χ(K₁ ∪ K₂) = 0` (so the Euler proxy `1 - χ` predicts `1` loop),
whereas the true first Betti number is `β₁(K₁ ∪ K₂) = 2`. -/
theorem eulerProxyFailureUnion_betti1 :
    simplicialBetti eulerProxyFailureUnion eulerProxyFailureUnion_isSimplicialComplex 1 = 2 := by
  have hep := euler_poincare_betti_identity eulerProxyFailureUnion
    eulerProxyFailureUnion_isSimplicialComplex
  rw [eulerProxyFailureUnion_eulerChar, Fintype.card_fin] at hep
  have hdim : ∀ S ∈ eulerProxyFailureUnion, S.card ≤ 3 := by decide
  have hb3 := betti_ge3_zero_of_dim2 eulerProxyFailureUnion_isSimplicialComplex hdim (q := 3) (by omega)
  have hb4 := betti_ge3_zero_of_dim2 eulerProxyFailureUnion_isSimplicialComplex hdim (q := 4) (by omega)
  have hb5 := betti_ge3_zero_of_dim2 eulerProxyFailureUnion_isSimplicialComplex hdim (q := 5) (by omega)
  rw [show Finset.range 6 = {0, 1, 2, 3, 4, 5} by decide] at hep
  simp only [Finset.sum_insert, Finset.mem_insert, Finset.mem_singleton, Finset.sum_singleton,
    OfNat.zero_ne_ofNat, OfNat.one_ne_ofNat, Nat.reduceEqDiff, or_self, not_false_eq_true,
    eulerProxyFailureUnion_betti0, eulerProxyFailureUnion_betti2, hb3, hb4, hb5] at hep
  norm_num at hep
  omega

end SimplicialEckmannHodgeBetti



/-! ## Part IV: White-Box Lipschitz Margin Persistence Stability -/






section WhiteBoxMarginPersistenceStability

/-- Cover restricted to the strict winner cell of class `c` on domain `K` at parameter `θ`:
`i ↦ K ∩ strictWinnerSet f θ c ∩ U i`. -/
def decisionRestrictedCover {Θ X ι : Type*} {C : ℕ}
    (f : Θ → X → Fin C → ℝ) (θ : Θ) (K : Set X) (c : Fin C) (U : ι → Set X) : ι → Set X :=
  fun i => K ∩ strictWinnerSet f θ c ∩ U i

/-- Exact bridge between `CechSimplex` on `decisionRestrictedCover` and
`CechDecisionSimplex` for every nonempty simplex `S`. -/
theorem cechSimplex_decisionRestrictedCover_iff {Θ X ι : Type*} {C : ℕ}
    (f : Θ → X → Fin C → ℝ) (θ : Θ) (K : Set X) (c : Fin C) (U : ι → Set X)
    {S : Finset ι} (hS : S.Nonempty) :
    CechSimplex (decisionRestrictedCover f θ K c U) S ↔ CechDecisionSimplex f θ K U c S := by
  unfold CechSimplex CechDecisionSimplex decisionRestrictedCover
  constructor
  · rintro ⟨x, hx⟩
    simp only [Set.mem_iInter, Set.mem_inter_iff] at hx
    obtain ⟨i₀, hi₀⟩ := hS
    exact ⟨x, (hx i₀ hi₀).1, Set.mem_iInter₂.mpr fun i hi => (hx i hi).2⟩
  · rintro ⟨x, hxKc, hxU⟩
    exact ⟨x, Set.mem_iInter₂.mpr fun i hi => ⟨hxKc, Set.mem_iInter₂.mp hxU i hi⟩⟩

/-- **General nerve-equivalence persistence transfer (`nerve_invariants_eq_of_simplex_iff`):**
whenever two covers `U₁, U₂ : ι → Set X` realize the same nonempty simplices, their combinatorial
simplicial nerve invariants (`nerveSimplices`, `nerveFVec`, `nerveEulerChar`) are identical. -/
theorem nerve_invariants_eq_of_simplex_iff {X ι : Type*} [Fintype ι] [DecidableEq ι]
    (U₁ U₂ : ι → Set X)
    (hiff : ∀ S : Finset ι, S.Nonempty → (CechSimplex U₁ S ↔ CechSimplex U₂ S)) :
    (∀ k : ℕ, nerveSimplices U₁ k = nerveSimplices U₂ k) ∧
    (∀ k : ℕ, nerveFVec U₁ k = nerveFVec U₂ k) ∧
    nerveEulerChar U₁ = nerveEulerChar U₂ := by
  classical
  have hsimps : ∀ k : ℕ, nerveSimplices U₁ k = nerveSimplices U₂ k := fun k => by
    unfold nerveSimplices; ext S
    simp only [Finset.mem_filter, Finset.mem_univ, true_and]
    exact ⟨fun ⟨hc, h1⟩ => ⟨hc, (hiff S (Finset.card_pos.mp (by omega))).mp h1⟩,
      fun ⟨hc, h2⟩ => ⟨hc, (hiff S (Finset.card_pos.mp (by omega))).mpr h2⟩⟩
  have hfvec : ∀ k : ℕ, nerveFVec U₁ k = nerveFVec U₂ k := fun k => by unfold nerveFVec; rw [hsimps k]
  exact ⟨hsimps, hfvec, Finset.sum_congr rfl fun k _ => by rw [hfvec k]⟩

private theorem decisionRestrictedCover_eq_of_cell_eq {Θ X α : Type*} {C : ℕ}
    (f : Θ → X → Fin C → ℝ) {θ θ₀ : Θ} {K : Set X} {c : Fin C}
    (hcell : K ∩ strictWinnerSet f θ c = K ∩ strictWinnerSet f θ₀ c) (U : α → Set X) :
    decisionRestrictedCover f θ K c U = decisionRestrictedCover f θ₀ K c U :=
  funext fun _ => by unfold decisionRestrictedCover; rw [hcell]

/-- **White-box Lipschitz margin persistence stability
(`whitebox_lipschitz_margin_persistence_stability`):**
Wired to `lipschitz_parameter_basin_nerve_constancy` and
`nerveEulerChar`:
for an `L_θ`-Lipschitz score family `f : Θ → X → Fin C → ℝ` (`0 < L_θ`) with uniform positive
margin `HasUniformMarginOn f θ₀ K η₀` (`0 < η₀`), every perturbed parameter `θ` inside the ball
`dist θ θ₀ < η₀ / (2 * L_θ)` preserves identically:
1. Every strict decision cell `K ∩ strictWinnerSet f θ c = K ∩ strictWinnerSet f θ₀ c`,
2. Every `CechDecisionSimplex f θ K U c σ ↔ CechDecisionSimplex f θ₀ K U c σ`,
3. Every `f`-vector entry `nerveFVec (decisionRestrictedCover f θ K c U) k`,
4. The simplicial Euler characteristic `nerveEulerChar (decisionRestrictedCover f θ K c U)`,
5. Arbitrary-`m` hollow-simplex `IsHollowSimplexNerve` status (`∂Δ^{m+1}`), and
6. Arbitrary-`n` hollow-cycle `IsHollowCycleNerve` status (`C_n`). -/
theorem whitebox_lipschitz_margin_persistence_stability {Θ X ι : Type*}
    [PseudoMetricSpace Θ] [Fintype ι] [DecidableEq ι] {C : ℕ}
    (f : Θ → X → Fin C → ℝ) {K : Set X} (θ₀ : Θ) {η₀ L_θ : ℝ}
    (hη : 0 < η₀) (hL : 0 < L_θ) (hm : HasUniformMarginOn f θ₀ K η₀)
    (hLip : ∀ θ : Θ, ∀ x ∈ K, ∀ c : Fin C, |f θ x c - f θ₀ x c| ≤ L_θ * dist θ θ₀)
    (θ : Θ) (hθ : dist θ θ₀ < η₀ / (2 * L_θ)) :
    (∀ c : Fin C, K ∩ strictWinnerSet f θ c = K ∩ strictWinnerSet f θ₀ c) ∧
    (∀ (U : ι → Set X) (c : Fin C) (σ : Finset ι),
      CechDecisionSimplex f θ K U c σ ↔ CechDecisionSimplex f θ₀ K U c σ) ∧
    (∀ (U : ι → Set X) (c : Fin C) (k : ℕ),
      nerveFVec (decisionRestrictedCover f θ K c U) k =
        nerveFVec (decisionRestrictedCover f θ₀ K c U) k) ∧
    (∀ (U : ι → Set X) (c : Fin C),
      nerveEulerChar (decisionRestrictedCover f θ K c U) =
        nerveEulerChar (decisionRestrictedCover f θ₀ K c U)) ∧
    (∀ (m : ℕ) (U : Fin (m + 2) → Set X) (c : Fin C),
      IsHollowSimplexNerve (decisionRestrictedCover f θ K c U) ↔
        IsHollowSimplexNerve (decisionRestrictedCover f θ₀ K c U)) ∧
    (∀ (n : ℕ) (hn : 0 < n) (U : Fin n → Set X) (c : Fin C),
      IsHollowCycleNerve hn (decisionRestrictedCover f θ K c U) ↔
        IsHollowCycleNerve hn (decisionRestrictedCover f θ₀ K c U)) := by
  have hconst := lipschitz_parameter_basin_nerve_constancy (I := ι) f θ₀ hη hL hm hLip θ
    (Metric.mem_ball.mpr hθ)
  exact ⟨hconst.1, hconst.2,
    fun U c k => by rw [decisionRestrictedCover_eq_of_cell_eq f (hconst.1 c) U],
    fun U c => by rw [decisionRestrictedCover_eq_of_cell_eq f (hconst.1 c) U],
    fun _ U c => by rw [decisionRestrictedCover_eq_of_cell_eq f (hconst.1 c) U],
    fun _ _ U c => by rw [decisionRestrictedCover_eq_of_cell_eq f (hconst.1 c) U]⟩

/-- **Compact-domain tube-lemma persistence stability (`whitebox_compact_basin_persistence_stability`):**
wired to `local_nerve_constancy_on_positive_margin_basin`
for any jointly continuous score family `f` on any compact domain `K` (no global Lipschitz constant
required). -/
theorem whitebox_compact_basin_persistence_stability {Θ X ι : Type*}
    [PseudoMetricSpace Θ] [TopologicalSpace X] [Fintype ι] [DecidableEq ι] {C : ℕ}
    (f : Θ → X → Fin C → ℝ)
    (hf : ∀ c : Fin C, Continuous (fun p : Θ × X => f p.1 p.2 c))
    {K : Set X} (hK : IsCompact K) (θ₀ : Θ) {η₀ : ℝ}
    (hη : 0 < η₀) (hm : HasUniformMarginOn f θ₀ K η₀) :
    ∃ ρ : ℝ, 0 < ρ ∧
      ∀ θ ∈ Metric.ball θ₀ ρ,
        (∀ (U : ι → Set X) (c : Fin C) (k : ℕ),
          nerveFVec (decisionRestrictedCover f θ K c U) k =
            nerveFVec (decisionRestrictedCover f θ₀ K c U) k) ∧
        (∀ (U : ι → Set X) (c : Fin C),
          nerveEulerChar (decisionRestrictedCover f θ K c U) =
            nerveEulerChar (decisionRestrictedCover f θ₀ K c U)) ∧
        (∀ (m : ℕ) (U : Fin (m + 2) → Set X) (c : Fin C),
          IsHollowSimplexNerve (decisionRestrictedCover f θ K c U) ↔
            IsHollowSimplexNerve (decisionRestrictedCover f θ₀ K c U)) := by
  obtain ⟨ρ, hρ, hloc⟩ :=
    local_nerve_constancy_on_positive_margin_basin (I := ι) f hf hK θ₀ hη hm
  refine ⟨ρ, hρ, fun θ hθ => ?_⟩
  have hcell := (hloc θ hθ).1
  exact ⟨fun U c k => by rw [decisionRestrictedCover_eq_of_cell_eq f (hcell c) U],
    fun U c => by rw [decisionRestrictedCover_eq_of_cell_eq f (hcell c) U],
    fun _ U c => by rw [decisionRestrictedCover_eq_of_cell_eq f (hcell c) U]⟩

/-- **Quantitative persistence-change lower bound (`persistence_stability_contrapositive_margin_collapse`):**
any parameter edit `θ₀ → θ` that alters any `f`-vector entry, changes `nerveEulerChar`, or breaks /
creates a hollow `∂Δ^{m+1}` simplex-nerve obstruction on `K` must move by at least `η₀ / (2 L_θ)`. -/
theorem persistence_stability_contrapositive_margin_collapse {Θ X ι : Type*}
    [PseudoMetricSpace Θ] [Fintype ι] [DecidableEq ι] {C : ℕ}
    (f : Θ → X → Fin C → ℝ) {K : Set X} (θ₀ θ : Θ) {η₀ L_θ : ℝ}
    (hη : 0 < η₀) (hL : 0 < L_θ) (hm : HasUniformMarginOn f θ₀ K η₀)
    (hLip : ∀ θ' : Θ, ∀ x ∈ K, ∀ c : Fin C, |f θ' x c - f θ₀ x c| ≤ L_θ * dist θ' θ₀)
    (hchange :
      (∃ (U : ι → Set X) (c : Fin C) (k : ℕ),
        nerveFVec (decisionRestrictedCover f θ K c U) k ≠
          nerveFVec (decisionRestrictedCover f θ₀ K c U) k) ∨
      (∃ (U : ι → Set X) (c : Fin C),
        nerveEulerChar (decisionRestrictedCover f θ K c U) ≠
          nerveEulerChar (decisionRestrictedCover f θ₀ K c U)) ∨
      (∃ (m : ℕ) (U : Fin (m + 2) → Set X) (c : Fin C),
        ¬ (IsHollowSimplexNerve (decisionRestrictedCover f θ K c U) ↔
            IsHollowSimplexNerve (decisionRestrictedCover f θ₀ K c U)))) :
    η₀ / (2 * L_θ) ≤ dist θ θ₀ := by
  by_contra hlt; push Not at hlt
  have hstab := whitebox_lipschitz_margin_persistence_stability (ι := ι) f θ₀ hη hL hm hLip θ hlt
  rcases hchange with ⟨U, c, k, hne⟩ | ⟨U, c, hne⟩ | ⟨m, U, c, hne⟩
  · exact hne (hstab.2.2.1 U c k)
  · exact hne (hstab.2.2.2.1 U c)
  · exact hne (hstab.2.2.2.2.1 m U c)

private theorem hollowSphereChart2_shell_nerve :
    IsHollowSimplexNerve (fun i => {x : Fin 3 → ℝ | 1 ≤ ‖x‖ ∧ ‖x‖ ≤ 4} ∩ hollowSphereChart 2 i) := by
  let K : Set (Fin 3 → ℝ) := {x : Fin 3 → ℝ | 1 ≤ ‖x‖ ∧ ‖x‖ ≤ 4}
  constructor
  · intro S _ hne_univ
    have ⟨i₀, hi₀⟩ : ∃ i₀ : Fin 4, i₀ ∉ S := by_contra fun hall => by
      push Not at hall; exact hne_univ (Finset.eq_univ_iff_forall.mpr hall)
    by_cases hlt0 : i₀.val < 3
    · let j₀ : Fin 3 := ⟨i₀.val, hlt0⟩
      let x : Fin 3 → ℝ := fun j => if j = j₀ then -4 else 1
      have hxK : x ∈ K := by
        have hnorm : ‖x‖ = 4 := by
          rw [Pi.norm_def]
          have hle : (Finset.univ.sup fun j : Fin 3 => ‖x j‖₊) = (4 : NNReal) :=
            le_antisymm (Finset.sup_le fun j _ => by by_cases hj : j = j₀ <;> simp [x, hj])
              (by simpa [x] using Finset.le_sup (f := fun j : Fin 3 => ‖x j‖₊) (Finset.mem_univ j₀))
          rw [hle]; norm_cast
        exact ⟨by rw [hnorm]; norm_num, by rw [hnorm]⟩
      refine ⟨x, Set.mem_iInter₂.mpr fun i hiS => ⟨hxK, ?_⟩⟩
      have hne : i ≠ i₀ := fun h => hi₀ (h ▸ hiS)
      unfold hollowSphereChart
      split_ifs with hlt
      · change 0 < x ⟨i.val, hlt⟩
        have hjne : (⟨i.val, hlt⟩ : Fin 3) ≠ j₀ := fun h => by
          have hv := congrArg Fin.val h; exact hne (Fin.ext hv)
        simp [x, hjne]
      · change ∑ j : Fin 3, x j < 0
        rw [Fin.sum_univ_three]
        have hj0_cases : j₀ = 0 ∨ j₀ = 1 ∨ j₀ = 2 := by
          have hlt3 := j₀.isLt
          by_cases h0 : j₀.val = 0
          · exact Or.inl (Fin.ext h0)
          · by_cases h1 : j₀.val = 1
            · exact Or.inr (Or.inl (Fin.ext h1))
            · exact Or.inr (Or.inr (Fin.ext (by omega)))
        rcases hj0_cases with h | h | h <;> (simp [x, h]; norm_num)
    · let x : Fin 3 → ℝ := fun _ => 1
      have hxK : x ∈ K := by
        have hnorm : ‖x‖ = 1 := by
          rw [Pi.norm_def]
          have hle : (Finset.univ.sup fun j : Fin 3 => ‖x j‖₊) = (1 : NNReal) :=
            le_antisymm (Finset.sup_le fun _ _ => by simp [x])
              (by have := Finset.le_sup (f := fun j : Fin 3 => ‖x j‖₊) (Finset.mem_univ (0 : Fin 3)); simp [x])
          rw [hle]; norm_cast
        exact ⟨by rw [hnorm], by rw [hnorm]; norm_num⟩
      refine ⟨x, Set.mem_iInter₂.mpr fun i hiS => ⟨hxK, ?_⟩⟩
      have hne : i ≠ i₀ := fun h => hi₀ (h ▸ hiS)
      have hlt : i.val < 3 := by have := i.isLt; by_contra hge; exact hne (Fin.ext (by omega))
      unfold hollowSphereChart; simp only [hlt, ↓reduceDIte, Set.mem_setOf_eq, x]; norm_num
  · ext x; simp only [Set.mem_iInter, Set.mem_empty_iff_false, iff_false]
    intro hall
    exact Set.notMem_empty x
      ((hollowSphereChart_isHollowSimplexNerve 2).2 ▸ Set.mem_iInter.mpr fun i => (hall i).2)

/-- **Non-vacuous 3-D (`k = 2`, `χ = 2`) decision-shell nerve persistence witness:**
Constructs a concrete 2-class parameterized score family `f θ x = ![θ + 1, 0]` on the compact 3-D
annular shell `K = {x : Fin 3 → ℝ | 1 ≤ ‖x‖ ∧ ‖x‖ ≤ 4}` (`η₀ = 1`, `L_θ = 1`) covered by the
4-chart convex open cover `hollowSphereChart 2`:
1. `HasUniformMarginOn f 0 K 1` and `1`-Lipschitz parameter drift;
2. At `θ = 0`, `decisionRestrictedCover f 0 K 0 (hollowSphereChart 2)` satisfies
   `IsHollowSimplexNerve` with `f = (4, 6, 4, 0)` and `χ = 2`;
3. For every perturbed parameter `θ : ℝ` with `|θ| < 1 / 2`, the perturbed decision cover
   preserves `IsHollowSimplexNerve`, `f = (4, 6, 4, 0)`, and `nerveEulerChar = 2`. -/
theorem whitebox_persistence_stability_nonvacuous_witness :
    let K : Set (Fin 3 → ℝ) := {x : Fin 3 → ℝ | 1 ≤ ‖x‖ ∧ ‖x‖ ≤ 4}
    let f : ℝ → (Fin 3 → ℝ) → Fin 2 → ℝ := fun θ _ c => if c = 0 then θ + 1 else 0
    HasUniformMarginOn f 0 K 1 ∧
    (∀ θ : ℝ, ∀ x ∈ K, ∀ c : Fin 2, |f θ x c - f 0 x c| ≤ 1 * dist θ 0) ∧
    IsHollowSimplexNerve (decisionRestrictedCover f 0 K 0 (hollowSphereChart 2)) ∧
    nerveEulerChar (decisionRestrictedCover f 0 K 0 (hollowSphereChart 2)) = 2 ∧
    ∀ θ : ℝ, |θ| < (1 : ℝ) / 2 →
      IsHollowSimplexNerve (decisionRestrictedCover f θ K 0 (hollowSphereChart 2)) ∧
      nerveFVec (decisionRestrictedCover f θ K 0 (hollowSphereChart 2)) 0 = 4 ∧
      nerveFVec (decisionRestrictedCover f θ K 0 (hollowSphereChart 2)) 1 = 6 ∧
      nerveFVec (decisionRestrictedCover f θ K 0 (hollowSphereChart 2)) 2 = 4 ∧
      nerveFVec (decisionRestrictedCover f θ K 0 (hollowSphereChart 2)) 3 = 0 ∧
      nerveEulerChar (decisionRestrictedCover f θ K 0 (hollowSphereChart 2)) = 2 := by
  intro K f
  have hm : HasUniformMarginOn f 0 K 1 := fun _ _ => ⟨0, fun j hj => by
    fin_cases j
    · exact absurd rfl hj
    · simp [f]⟩
  have hLip : ∀ θ : ℝ, ∀ x ∈ K, ∀ c : Fin 2, |f θ x c - f 0 x c| ≤ 1 * dist θ 0 := fun _ _ _ c => by
    fin_cases c <;> simp [f]
  have hwin0 : K ∩ strictWinnerSet f 0 0 = K := Set.ext fun _ => by
    simp only [Set.mem_inter_iff, and_iff_left_iff_imp]
    intro _ j hj; fin_cases j
    · exact absurd rfl hj
    · simp [f]
  have hnerve0 : IsHollowSimplexNerve (decisionRestrictedCover f 0 K 0 (hollowSphereChart 2)) := by
    have hcov : decisionRestrictedCover f 0 K 0 (hollowSphereChart 2) =
        fun i => K ∩ hollowSphereChart 2 i := funext fun i => by unfold decisionRestrictedCover; rw [hwin0]
    rw [hcov]; exact hollowSphereChart2_shell_nerve
  have hchi0 : nerveEulerChar (decisionRestrictedCover f 0 K 0 (hollowSphereChart 2)) = 2 :=
    hollowSimplexNerve_eulerChar_even (m := 1) hnerve0
  refine ⟨hm, hLip, hnerve0, hchi0, fun θ hθ => ?_⟩
  have hdist : dist θ 0 < 1 / (2 * 1) := by rw [Real.dist_eq, sub_zero]; linarith
  have hstab := whitebox_lipschitz_margin_persistence_stability (ι := Fin 4) f 0 zero_lt_one
    zero_lt_one hm hLip θ hdist
  have hnerveθ := (hstab.2.2.2.2.1 2 (hollowSphereChart 2) 0).mpr hnerve0
  exact ⟨hnerveθ,
    by rw [hollowSimplexNerve_fVec_le hnerveθ (j := 0) (by omega)]; decide,
    by rw [hollowSimplexNerve_fVec_le hnerveθ (j := 1) (by omega)]; decide,
    by rw [hollowSimplexNerve_fVec_le hnerveθ (j := 2) (by omega)]; decide,
    hollowSimplexNerve_fVec_gt hnerveθ (j := 3) (by omega),
    by rw [hstab.2.2.2.1 (hollowSphereChart 2) 0, hchi0]⟩

end WhiteBoxMarginPersistenceStability



/-! ## Part V.1: Simplex-Attachment Betti Dichotomy & Edit Budgets -/

section SimplexAttachmentBettiSection



variable {ι : Type*} [Fintype ι] [LinearOrder ι]
variable {K L : Finset (Finset ι)}


def restrictCochain (h : K ⊆ L) (q : ℕ) :
    SimplicialCochain L q →ₗ[ℝ] SimplicialCochain K q where
  toFun ω := (EuclideanSpace.equiv _ ℝ).symm fun σ => ω ⟨σ.1, h σ.2.1, σ.2.2⟩
  map_add' _ _ := by ext σ; rfl
  map_smul' _ _ := by ext σ; rfl

omit [Fintype ι] in
private theorem restrictCochain_surjective (h : K ⊆ L) (q : ℕ) :
    Function.Surjective (restrictCochain h q) := by
  intro ω
  refine ⟨(EuclideanSpace.equiv _ ℝ).symm (fun σ =>
    if hs : σ.1 ∈ K then ω ⟨σ.1, hs, σ.2.2⟩ else 0), ?_⟩
  ext σ
  change (if hs : σ.1 ∈ K then ω ⟨σ.1, hs, σ.2.2⟩ else 0) = ω σ
  simp [σ.2.1]

theorem restrict_coboundary (hK : IsSimplicialComplex K) (hL : IsSimplicialComplex L)
    (h : K ⊆ L) (q : ℕ) (ω : SimplicialCochain L q) :
    restrictCochain h (q + 1) (simplicialCoboundary L hL q ω) =
      simplicialCoboundary K hK q (restrictCochain h q ω) := by
  ext τ
  change (∑ j : Fin (q + 2), (-1 : ℝ) ^ (j : ℕ) *
      ω (faceSimplex hL ⟨τ.1, h τ.2.1, τ.2.2⟩ j)) =
    ∑ j : Fin (q + 2), (-1 : ℝ) ^ (j : ℕ) *
      ω ⟨(faceSimplex hK τ j).1, h (faceSimplex hK τ j).2.1, (faceSimplex hK τ j).2.2⟩
  refine Finset.sum_congr rfl fun j _ => ?_
  congr 2

/-- Rank of the coboundary leaving degree `q`. -/
def coboundaryRank (K : Finset (Finset ι)) (hK : IsSimplicialComplex K) (q : ℕ) : ℕ :=
  Module.finrank ℝ (LinearMap.range (simplicialCoboundary K hK q))

/-- Rank of the coboundaries arriving in a degree, including the unreduced degree-zero case. -/
def incomingRank (K : Finset (Finset ι)) (hK : IsSimplicialComplex K) : ℕ → ℕ
  | 0 => 0
  | q + 1 => coboundaryRank K hK q

theorem betti_rank_balance (hK : IsSimplicialComplex K) (q : ℕ) :
    simplicialBetti K hK q + incomingRank K hK q + coboundaryRank K hK q = complexFVec K q := by
  have hr := (simplicialCoboundary K hK q).finrank_range_add_finrank_ker
  rw [simplicialCochain_finrank_eq_complexFVec] at hr
  cases q with
  | zero =>
    change Module.finrank ℝ (LinearMap.ker (simplicialCoboundary K hK 0)) + 0 +
      Module.finrank ℝ (LinearMap.range (simplicialCoboundary K hK 0)) = _
    omega
  | succ q =>
    have hle := Submodule.finrank_mono (simplicialCoboundary_range_le_ker K hK q)
    simp only [simplicialBetti, incomingRank, coboundaryRank]
    omega

/-- Restriction of coboundaries is onto. The rank it loses is bounded by the dimension that
restriction loses on all cochains, namely the number of added simplices in the target degree. -/
theorem coboundary_rank_inclusion (hK : IsSimplicialComplex K) (hL : IsSimplicialComplex L)
    (h : K ⊆ L) (q : ℕ) :
    coboundaryRank K hK q ≤ coboundaryRank L hL q ∧
    coboundaryRank L hL q + complexFVec K (q + 1) ≤
      coboundaryRank K hK q + complexFVec L (q + 1) := by
  let R := restrictCochain h (q + 1)
  let B := LinearMap.range (simplicialCoboundary L hL q)
  let D := R.domRestrict B
  have hd : LinearMap.range D = LinearMap.range (simplicialCoboundary K hK q) := by
    ext η
    constructor
    · rintro ⟨⟨_, ⟨ω, rfl⟩⟩, rfl⟩
      exact ⟨restrictCochain h q ω, (restrict_coboundary hK hL h q ω).symm⟩
    · rintro ⟨ω, rfl⟩
      obtain ⟨η, rfl⟩ := restrictCochain_surjective h q ω
      exact ⟨⟨_, LinearMap.mem_range_self _ η⟩, restrict_coboundary hK hL h q η⟩
  let inclusion : LinearMap.ker D →ₗ[ℝ] LinearMap.ker R :=
    (B.subtype.comp (LinearMap.ker D).subtype).codRestrict _ (fun z => z.2)
  have hinj : Function.Injective inclusion := by
    intro x y hxy
    apply Subtype.ext
    apply Subtype.ext
    exact congrArg (fun z : LinearMap.ker R => (z : SimplicialCochain L (q + 1))) hxy
  have hle := LinearMap.finrank_le_finrank_of_injective hinj
  have hr := R.finrank_range_add_finrank_ker
  have hs := D.finrank_range_add_finrank_ker
  have htop : LinearMap.range R = ⊤ :=
    LinearMap.range_eq_top.mpr (restrictCochain_surjective h (q + 1))
  rw [htop, finrank_top, simplicialCochain_finrank_eq_complexFVec,
    simplicialCochain_finrank_eq_complexFVec] at hr
  rw [hd] at hs
  change coboundaryRank K hK q + Module.finrank ℝ (LinearMap.ker D) = coboundaryRank L hL q at hs
  omega

omit [Fintype ι] in
private theorem face_count_insert (T : Finset ι) (hf : T ∉ K) (q : ℕ) :
    complexFVec (insert T K) q = complexFVec K q + if T.card = q + 1 then 1 else 0 := by
  unfold complexFVec
  by_cases hc : T.card = q + 1 <;> simp [Finset.filter_insert, hc, hf]

private theorem coboundary_rank_insert_of_ne (T : Finset ι) (hK : IsSimplicialComplex K)
    (hL : IsSimplicialComplex (insert T K)) (hf : T ∉ K) (q : ℕ) (hne : T.card ≠ q + 2) :
    coboundaryRank (insert T K) hL q = coboundaryRank K hK q := by
  have hr := coboundary_rank_inclusion hK hL (Finset.subset_insert T K) q
  have hc := face_count_insert T hf (q + 1)
  rw [if_neg hne] at hc
  omega

/-- All Betti numbers outside the two incident degrees survive an elementary attachment. -/
theorem simplex_attachment_betti_away (T : Finset ι) (hK : IsSimplicialComplex K)
    (hL : IsSimplicialComplex (insert T K)) (hf : T ∉ K) (q : ℕ)
    (h₁ : T.card ≠ q + 1) (h₂ : T.card ≠ q + 2) :
    simplicialBetti (insert T K) hL q = simplicialBetti K hK q := by
  have hc := face_count_insert T hf q
  rw [if_neg h₁] at hc
  have hr := coboundary_rank_insert_of_ne T hK hL hf q h₂
  have hi : incomingRank (insert T K) hL q = incomingRank K hK q := by
    cases q with
    | zero => rfl
    | succ k => exact coboundary_rank_insert_of_ne T hK hL hf k h₁
  have b₀ := betti_rank_balance hK q
  have b₁ := betti_rank_balance hL q
  omega

/-- Attaching a simplex of dimension p+1 either destroys one p-class or creates one
(p+1)-class. Both alternatives can occur. -/
theorem simplex_attachment_betti_dichotomy (K : Finset (Finset ι)) (T : Finset ι) (p : ℕ)
    (hK : IsSimplicialComplex K) (hL : IsSimplicialComplex (insert T K))
    (hf : T ∉ K) (hd : T.card = p + 2) :
    (simplicialBetti (insert T K) hL p + 1 = simplicialBetti K hK p ∧
      simplicialBetti (insert T K) hL (p + 1) = simplicialBetti K hK (p + 1)) ∨
    (simplicialBetti (insert T K) hL p = simplicialBetti K hK p ∧
      simplicialBetti (insert T K) hL (p + 1) = simplicialBetti K hK (p + 1) + 1) := by
  have hsub : K ⊆ insert T K := Finset.subset_insert _ _
  have counts (q : ℕ) := face_count_insert T hf q
  have fixed (q : ℕ) (hne : q ≠ p) :
      coboundaryRank (insert T K) hL q = coboundaryRank K hK q := by
    exact coboundary_rank_insert_of_ne T hK hL hf q (by omega)
  have prev : incomingRank (insert T K) hL p = incomingRank K hK p := by
    cases p with
    | zero => rfl
    | succ k => exact fixed k (by omega)
  have hr := coboundary_rank_inclusion hK hL hsub p
  have hnext := fixed (p + 1) (by omega)
  have c := counts p
  have c' := counts (p + 1)
  rw [if_neg (by omega)] at c
  rw [if_pos (by omega)] at c'
  have b₀ := betti_rank_balance hK p
  have b₁ := betti_rank_balance hL p
  have b₂ := betti_rank_balance hK (p + 1)
  have b₃ := betti_rank_balance hL (p + 1)
  simp only [incomingRank] at b₂ b₃
  omega

private theorem face_count_sum (hK : IsSimplicialComplex K) :
    (∑ q ∈ Finset.range (Fintype.card ι), complexFVec K q) = K.card := by
  have pos (S : Finset ι) (hS : S ∈ K) : 0 < S.card := by
    apply Finset.card_pos.mpr
    exact Finset.nonempty_iff_ne_empty.mpr (fun he => hK.1 (he ▸ hS))
  have maps : (K : Set (Finset ι)).MapsTo (fun S => S.card - 1)
      (Finset.range (Fintype.card ι)) := by
    intro S hS
    apply Finset.mem_range.mpr
    change S.card - 1 < Fintype.card ι
    have := Finset.card_le_univ S
    have := pos S hS
    omega
  rw [Finset.card_eq_sum_card_fiberwise maps]
  apply Finset.sum_congr rfl
  intro q _
  apply congrArg Finset.card
  apply Finset.filter_congr
  intro S hS
  have := pos S hS
  omega

private theorem face_count_at_vertex_count (K : Finset (Finset ι)) :
    complexFVec K (Fintype.card ι) = 0 := by
  unfold complexFVec
  rw [Finset.card_eq_zero, Finset.eq_empty_iff_forall_notMem]
  intro S hS
  have hcard := (Finset.mem_filter.mp hS).2
  have := Finset.card_le_univ S
  omega

/-- On a nested pair, the spectral change and all old faces fit within the new face count. -/
theorem betti_spectrum_inclusion_budget (hK : IsSimplicialComplex K)
    (hL : IsSimplicialComplex L) (h : K ⊆ L) :
    (∑ q ∈ Finset.range (Fintype.card ι),
      Nat.dist (simplicialBetti K hK q) (simplicialBetti L hL q)) + K.card ≤ L.card := by
  have incoming (q : ℕ) :
      incomingRank K hK q ≤ incomingRank L hL q ∧
      incomingRank L hL q + complexFVec K q ≤ incomingRank K hK q + complexFVec L q := by
    cases q with
    | zero =>
      refine ⟨le_rfl, ?_⟩
      simp only [incomingRank, zero_add]
      exact Finset.card_le_card (Finset.filter_subset_filter _ h)
    | succ q => exact coboundary_rank_inclusion hK hL h q
  have step (q : ℕ) :
      Nat.dist (simplicialBetti K hK q) (simplicialBetti L hL q) +
        complexFVec K q + incomingRank L hL q + coboundaryRank K hK q ≤
      complexFVec L q + incomingRank K hK q + coboundaryRank L hL q := by
    have hi := incoming q
    have ho := (coboundary_rank_inclusion hK hL h q).1
    have bk := betti_rank_balance hK q
    have bl := betti_rank_balance hL q
    unfold Nat.dist
    omega
  -- The outgoing rank for a degree is the incoming rank for the next one.
  have prefix_bound (m : ℕ) :
      (∑ q ∈ Finset.range m, Nat.dist (simplicialBetti K hK q) (simplicialBetti L hL q)) +
        (∑ q ∈ Finset.range m, complexFVec K q) + incomingRank K hK m ≤
      (∑ q ∈ Finset.range m, complexFVec L q) + incomingRank L hL m := by
    induction m with
    | zero => simp [incomingRank]
    | succ m ih =>
      simp only [Finset.sum_range_succ, incomingRank]
      have := step m
      omega
  have bound := prefix_bound (Fintype.card ι)
  rw [face_count_sum hK, face_count_sum hL] at bound
  have last := betti_rank_balance hL (Fintype.card ι)
  rw [face_count_at_vertex_count] at last
  omega

/-- For arbitrary finite simplicial complexes on common vertices, the full ℓ¹ distance of
the real Betti spectra is bounded by the number of differing nonempty faces. -/
theorem betti_spectrum_edit_budget (K L : Finset (Finset ι)) (hK : IsSimplicialComplex K)
    (hL : IsSimplicialComplex L) :
    (∑ q ∈ Finset.range (Fintype.card ι), Nat.dist (simplicialBetti K hK q)
      (simplicialBetti L hL q)) ≤ (K \ L).card + (L \ K).card := by
  let I := K ∩ L
  have hI : IsSimplicialComplex I := hK.inter hL
  have hk := betti_spectrum_inclusion_budget hI hK Finset.inter_subset_left
  have hl := betti_spectrum_inclusion_budget hI hL Finset.inter_subset_right
  have ck : (K \ L).card + I.card = K.card := Finset.card_sdiff_add_card_inter K L
  have cl : (L \ K).card + I.card = L.card := by
    simpa [I, Finset.inter_comm] using Finset.card_sdiff_add_card_inter L K
  calc
    _ ≤ ∑ q ∈ Finset.range (Fintype.card ι),
          (Nat.dist (simplicialBetti I hI q) (simplicialBetti K hK q) +
           Nat.dist (simplicialBetti I hI q) (simplicialBetti L hL q)) := by
      apply Finset.sum_le_sum
      intro q _
      rw [Nat.dist_comm (simplicialBetti I hI q) (simplicialBetti K hK q)]
      exact Nat.dist.triangle_inequality _ _ _
    _ ≤ _ := by rw [Finset.sum_add_distrib]; omega

/-- Every valid attachment of a positive-dimensional simplex attains the spectrum budget. -/
theorem simplex_attachment_spectrum_distance_one (T : Finset ι) (p : ℕ)
    (hK : IsSimplicialComplex K) (hL : IsSimplicialComplex (insert T K))
    (hf : T ∉ K) (hd : T.card = p + 2) :
    (∑ q ∈ Finset.range (Fintype.card ι), Nat.dist (simplicialBetti K hK q)
      (simplicialBetti (insert T K) hL q)) = 1 := by
  let d (q : ℕ) := Nat.dist (simplicialBetti K hK q) (simplicialBetti (insert T K) hL q)
  have small : K \ insert T K = ∅ := Finset.sdiff_eq_empty_iff_subset.mpr (Finset.subset_insert _ _)
  have large : insert T K \ K = {T} := by
    ext S
    simp only [Finset.mem_sdiff, Finset.mem_insert, Finset.mem_singleton]
    grind
  have hu := betti_spectrum_edit_budget K (insert T K) hK hL
  rw [small, large, Finset.card_empty, Finset.card_singleton, zero_add] at hu
  have hcard := Finset.card_le_univ T
  have one (q : ℕ) (hq : q < Fintype.card ι)
      (hs : simplicialBetti K hK q ≠ simplicialBetti (insert T K) hL q) :
      1 ≤ ∑ i ∈ Finset.range (Fintype.card ι), d i :=
    (Nat.dist_pos_of_ne hs).trans_le (Finset.single_le_sum (f := d) (fun _ _ => Nat.zero_le _)
      (Finset.mem_range.mpr hq))
  apply le_antisymm hu
  rcases simplex_attachment_betti_dichotomy K T p hK hL hf hd with h | h
  · exact one p (by omega) (by omega)
  · exact one (p + 1) (by omega) (by omega)

end SimplexAttachmentBettiSection

/-! ## Part V.2: Exact Persistent Nerve Rank -/

section PersistentNerveRankSection
open Module




section Algebra

variable {X Y Z W : Type*}
  [AddCommGroup X] [Module ℝ X] [FiniteDimensional ℝ X]
  [AddCommGroup Y] [Module ℝ Y] [FiniteDimensional ℝ Y]
  [AddCommGroup Z] [Module ℝ Z] [FiniteDimensional ℝ Z]
  [AddCommGroup W] [Module ℝ W] [FiniteDimensional ℝ W]

omit [FiniteDimensional ℝ Y] in
private theorem map_rank_nullity (S : Submodule ℝ X) (f : X →ₗ[ℝ] Y) :
    finrank ℝ (S.map f) + finrank ℝ (S ⊓ f.ker : Submodule ℝ X) = finrank ℝ S := by
  have h := (f.domRestrict S).finrank_range_add_finrank_ker
  rw [LinearMap.range_domRestrict] at h
  have hker := Submodule.finrank_map_subtype_eq S (f.domRestrict S).ker
  rw [LinearMap.ker_domRestrict, Submodule.map_comap_subtype] at hker
  rw [LinearMap.ker_domRestrict, ← hker] at h
  exact h

omit [FiniteDimensional ℝ Y] [FiniteDimensional ℝ Z] in
private theorem joint_rank (D : X →ₗ[ℝ] Y) (F : X →ₗ[ℝ] Z) :
    finrank ℝ (D.prod F).range = finrank ℝ D.range + finrank ℝ (D.ker.map F) := by
  have h1 := (D.prod F).finrank_range_add_finrank_ker
  rw [LinearMap.ker_prod] at h1
  have h2 := D.finrank_range_add_finrank_ker
  have h3 := map_rank_nullity D.ker F
  omega

/-- The lower triangular block sends (x,y) to (Dx,Rx+By). -/
def incidenceBlock (D : X →ₗ[ℝ] Y) (R : X →ₗ[ℝ] Z) (B : W →ₗ[ℝ] Z) :
    (X × W) →ₗ[ℝ] Y × Z :=
  (D.comp (LinearMap.fst ℝ X W)).prod
    ((R.comp (LinearMap.fst ℝ X W)) + (B.comp (LinearMap.snd ℝ X W)))

omit [FiniteDimensional ℝ Y] in
/-- Its excess rank is the image of the outer nullspace in the inner quotient. -/
theorem incidenceBlock_rank (D : X →ₗ[ℝ] Y) (R : X →ₗ[ℝ] Z) (B : W →ₗ[ℝ] Z) :
    finrank ℝ (incidenceBlock D R B).range =
      finrank ℝ D.range + finrank ℝ B.range +
        finrank ℝ (D.ker.map (B.range.mkQ.comp R)) := by
  let A := D.comp (LinearMap.fst ℝ X W)
  let F := R.comp (LinearMap.fst ℝ X W) + B.comp (LinearMap.snd ℝ X W)
  have hA : A.range = D.range := by
    ext z
    constructor
    · rintro ⟨p, rfl⟩
      exact ⟨p.1, rfl⟩
    · rintro ⟨x, rfl⟩
      exact ⟨(x, 0), rfl⟩
  have hF : A.ker.map F = D.ker.map R ⊔ B.range := by
    ext z
    constructor
    · rintro ⟨p, hp, rfl⟩
      exact Submodule.mem_sup.mpr ⟨R p.1, ⟨p.1,hp,rfl⟩, B p.2, ⟨p.2,rfl⟩, rfl⟩
    · intro hz
      obtain ⟨_, ⟨x,hx,rfl⟩, _, ⟨y,rfl⟩, rfl⟩ := Submodule.mem_sup.mp hz
      exact ⟨(x,y), hx, rfl⟩
  have hq := map_rank_nullity (D.ker.map R ⊔ B.range) B.range.mkQ
  rw [Submodule.ker_mkQ, inf_eq_right.mpr le_sup_right, Submodule.map_sup,
      ← Submodule.map_comp] at hq
  have hz : B.range.map B.range.mkQ = ⊥ := by
    apply bot_unique
    rintro _ ⟨x,hx,rfl⟩
    exact (Submodule.Quotient.mk_eq_zero B.range).mpr hx
  rw [hz, sup_bot_eq] at hq
  have hj := joint_rank A F
  rw [hA, hF] at hj
  change finrank ℝ (A.prod F).range = _
  omega

end Algebra

section Nerves

variable {ι : Type*} [Fintype ι] [LinearOrder ι]
variable {K M L : Finset (Finset ι)}

/-- The previous coboundary image; degree zero has no incoming differential. -/
def boundaries (hK : IsSimplicialComplex K) : (q : ℕ) → Submodule ℝ (SimplicialCochain K q)
  | 0 => ⊥
  | q+1 => (simplicialCoboundary K hK q).range

private theorem boundaries_le_cycles (hK : IsSimplicialComplex K) (q : ℕ) :
    boundaries hK q ≤ (simplicialCoboundary K hK q).ker := by
  cases q with
  | zero => exact bot_le
  | succ q => exact simplicialCoboundary_range_le_ker K hK q

private theorem restrict_boundaries (hK : IsSimplicialComplex K) (hL : IsSimplicialComplex L)
    (h : K ⊆ L) (q : ℕ) :
    boundaries hL q ≤ (boundaries hK q).comap (restrictCochain h q) := by
  cases q with
  | zero => exact bot_le
  | succ q =>
    rintro _ ⟨x,rfl⟩
    exact ⟨restrictCochain h q x, (restrict_coboundary hK hL h q x).symm⟩

/-- Number of independent outer cocycles after restriction and quotient by inner boundaries. -/
def persistentRank (hK : IsSimplicialComplex K) (hL : IsSimplicialComplex L)
    (h : K ⊆ L) (q : ℕ) : ℕ :=
  finrank ℝ ((simplicialCoboundary L hL q).ker.map
    ((boundaries hK q).mkQ.comp (restrictCochain h q)))

private theorem quotient_cycles_rank (hM : IsSimplicialComplex M) (q : ℕ) :
    finrank ℝ ((simplicialCoboundary M hM q).ker.map (boundaries hM q).mkQ) =
      simplicialBetti M hM q := by
  have hr := map_rank_nullity (simplicialCoboundary M hM q).ker (boundaries hM q).mkQ
  rw [Submodule.ker_mkQ, inf_eq_right.mpr (boundaries_le_cycles hM q)] at hr
  cases q with
  | zero =>
    change finrank ℝ _ + finrank ℝ (⊥ : Submodule ℝ (SimplicialCochain M 0)) = _ at hr
    rw [finrank_bot, Nat.add_zero] at hr
    exact hr
  | succ q =>
    exact Nat.eq_sub_of_add_eq hr

/-- Every intermediate nerve has at least as many classes as survive from L to K. -/
theorem persistentRank_le_middle_betti
    (hK : IsSimplicialComplex K) (hM : IsSimplicialComplex M) (hL : IsSimplicialComplex L)
    (hKM : K ⊆ M) (hML : M ⊆ L) (q : ℕ) :
    persistentRank hK hL (hKM.trans hML) q ≤ simplicialBetti M hM q := by
  let T := (boundaries hM q).mapQ (boundaries hK q) (restrictCochain hKM q)
    (restrict_boundaries hK hM hKM q)
  let C := (simplicialCoboundary M hM q).ker.map (boundaries hM q).mkQ
  have hb : (simplicialCoboundary L hL q).ker.map
      ((boundaries hK q).mkQ.comp (restrictCochain (hKM.trans hML) q)) ≤ C.map T := by
    rintro _ ⟨x,hx,rfl⟩
    refine ⟨(boundaries hM q).mkQ (restrictCochain hML q x), ?_, ?_⟩
    · refine ⟨restrictCochain hML q x, ?_, rfl⟩
      change simplicialCoboundary M hM q (restrictCochain hML q x) = 0
      rw [← restrict_coboundary hM hL, show simplicialCoboundary L hL q x = 0 from hx, map_zero]
    · rfl
  exact (Submodule.finrank_mono hb).trans <|
    (Submodule.finrank_map_le T C).trans_eq (quotient_cycles_rank hM q)

/-- With identical endpoints the certificate gives the ordinary Betti number exactly. -/
theorem persistentRank_self (hK : IsSimplicialComplex K) (q : ℕ) :
    persistentRank hK hK (Finset.Subset.refl K) q = simplicialBetti K hK q := by
  have h : restrictCochain (Finset.Subset.refl K) q = LinearMap.id := by ext x σ; rfl
  unfold persistentRank
  rw [h, LinearMap.comp_id]
  exact quotient_cycles_rank hK q

/-- Closed-form numerical certificate, including complexes with empty simplex degrees. -/
theorem persistentRank_block (hK : IsSimplicialComplex K) (hL : IsSimplicialComplex L)
    (h : K ⊆ L) (q : ℕ) :
    persistentRank hK hL h q =
      finrank ℝ (incidenceBlock (simplicialCoboundary L hL q) (restrictCochain h q)
        (boundaries hK q).subtype).range - finrank ℝ (simplicialCoboundary L hL q).range -
        finrank ℝ (boundaries hK q) := by
  have hr := incidenceBlock_rank (simplicialCoboundary L hL q) (restrictCochain h q)
    (boundaries hK q).subtype
  rw [Submodule.range_subtype] at hr
  unfold persistentRank
  omega

/-- The positive-degree block uses the actual previous coboundary matrix directly. -/
theorem persistentRank_succ_block (hK : IsSimplicialComplex K) (hL : IsSimplicialComplex L)
    (h : K ⊆ L) (q : ℕ) :
    persistentRank hK hL h (q+1) =
      finrank ℝ (incidenceBlock (simplicialCoboundary L hL (q+1)) (restrictCochain h (q+1))
        (simplicialCoboundary K hK q)).range - finrank ℝ (simplicialCoboundary L hL (q+1)).range -
        finrank ℝ (simplicialCoboundary K hK q).range := by
  have hr := incidenceBlock_rank (simplicialCoboundary L hL (q+1)) (restrictCochain h (q+1))
    (simplicialCoboundary K hK q)
  unfold persistentRank
  rw [hr]
  rw [Nat.sub_sub, Nat.add_sub_cancel_left]
  rfl

/-- The cohomology space is the cycle image inside cochains modulo coboundaries. -/
def cohomology (hK : IsSimplicialComplex K) (q : ℕ) :
    Submodule ℝ (SimplicialCochain K q ⧸ boundaries hK q) :=
  (simplicialCoboundary K hK q).ker.map (boundaries hK q).mkQ

/-- The ordinary induced restriction, with the target included in its ambient quotient. -/
def restrictionOnClasses (hK : IsSimplicialComplex K) (hL : IsSimplicialComplex L)
    (h : K ⊆ L) (q : ℕ) :
    cohomology hL q →ₗ[ℝ] (SimplicialCochain K q ⧸ boundaries hK q) :=
  ((boundaries hL q).mapQ (boundaries hK q) (restrictCochain h q)
    (restrict_boundaries hK hL h q)).domRestrict (cohomology hL q)

/-- The certificate computes the rank of the induced map on actual cohomology classes. -/
theorem restrictionOnClasses_rank (hK : IsSimplicialComplex K) (hL : IsSimplicialComplex L)
    (h : K ⊆ L) (q : ℕ) :
    finrank ℝ (restrictionOnClasses hK hL h q).range = persistentRank hK hL h q := by
  unfold restrictionOnClasses persistentRank cohomology
  rw [LinearMap.range_domRestrict, ← Submodule.map_comp, Submodule.mapQ_mkQ]

theorem restrictionOnClasses_lands_in_cohomology
    (hK : IsSimplicialComplex K) (hL : IsSimplicialComplex L) (h : K ⊆ L) (q : ℕ) :
    (restrictionOnClasses hK hL h q).range ≤ cohomology hK q := by
  rintro _ ⟨⟨_,x,hx,rfl⟩,rfl⟩
  refine ⟨restrictCochain h q x, ?_, rfl⟩
  change simplicialCoboundary K hK q (restrictCochain h q x) = 0
  rw [← restrict_coboundary hK hL, show simplicialCoboundary L hL q x = 0 from hx, map_zero]

/-- Chartwise inclusion preserves every nonempty simplex of the finite Čech nerve. -/
theorem nerve_mono {X : Type*} {U V : ι → Set X} (h : ∀ i, U i ⊆ V i) :
    nerveNonemptySimplices U ⊆ nerveNonemptySimplices V := by
  classical
  intro S hS
  simp only [nerveNonemptySimplices, Finset.mem_filter, Finset.mem_univ, true_and] at hS ⊢
  obtain ⟨hn,x,hx⟩ := hS
  exact ⟨hn,x, Set.mem_iInter₂.mpr fun i hi => h i (Set.mem_iInter₂.mp hx i hi)⟩

/-- Chartwise certified inner and outer sets bound the Betti number of the true Čech nerve. -/
theorem cech_persistentRank_le_middle {X : Type*} {U V W : ι → Set X}
    (hu : ∀ i, U i ⊆ V i) (hw : ∀ i, V i ⊆ W i) (q : ℕ) :
    persistentRank (nerve_isSimplicialComplex U) (nerve_isSimplicialComplex W)
      ((nerve_mono hu).trans (nerve_mono hw)) q ≤
        simplicialBetti (nerveNonemptySimplices V) (nerve_isSimplicialComplex V) q :=
  persistentRank_le_middle_betti _ _ _ (nerve_mono hu) (nerve_mono hw) q

/-- Restrict each chart by a witnessed lower bound on every estimated score contrast. -/
def contrastCover {X : Type*} {n : ℕ} (s : X → Fin n → ℝ) (c : Fin n) (t : ℝ)
    (A : Set X) (U : ι → Set X) (i : ι) : Set X :=
  {x | (x ∈ A ∧ ∀ j, j ≠ c → t < s x c - s x j) ∧ x ∈ U i}

omit [Fintype ι] [LinearOrder ι] in
/-- Certified per-logit errors bracket the strict-winner decision nerve even with ties. -/
theorem decisionCover_sandwich {X Θ : Type*} {n : ℕ} (s : X → Fin n → ℝ)
    (f : Θ → X → Fin n → ℝ) (θ : Θ) (A : Set X) (U : ι → Set X) (c : Fin n)
    (ε : ℝ) (herr : ∀ x ∈ A, ∀ j, |s x j - f θ x j| ≤ ε) :
    (∀ i, contrastCover s c (2*ε) A U i ⊆ decisionRestrictedCover f θ A c U i) ∧
    (∀ i, decisionRestrictedCover f θ A c U i ⊆ contrastCover s c (-(2*ε)) A U i) := by
  constructor
  · rintro i x ⟨⟨hx,hm⟩,hu⟩
    refine ⟨⟨hx,fun j hj => ?_⟩,hu⟩
    linarith [(abs_le.mp (herr x hx c)).2, (abs_le.mp (herr x hx j)).1, hm j hj]
  · rintro i x ⟨⟨hx,hm⟩,hu⟩
    refine ⟨⟨hx,fun j hj => ?_⟩,hu⟩
    have hwin : f θ x j < f θ x c := hm j hj
    linarith [(abs_le.mp (herr x hx c)).1, (abs_le.mp (herr x hx j)).2]

/-- Exact endpoint rank certifies a lower bound for the unknown strict-winner nerve. -/
theorem decisionCover_persistentRank {X Θ : Type*} {n : ℕ} (s : X → Fin n → ℝ)
    (f : Θ → X → Fin n → ℝ) (θ : Θ) (A : Set X) (U : ι → Set X) (c : Fin n)
    (ε : ℝ) (herr : ∀ x ∈ A, ∀ j, |s x j - f θ x j| ≤ ε) (q : ℕ) :
    let bracket := decisionCover_sandwich s f θ A U c ε herr
    persistentRank (nerve_isSimplicialComplex (contrastCover s c (2*ε) A U))
        (nerve_isSimplicialComplex (contrastCover s c (-(2*ε)) A U))
        ((nerve_mono bracket.1).trans (nerve_mono bracket.2)) q ≤
      simplicialBetti (nerveNonemptySimplices (decisionRestrictedCover f θ A c U))
        (nerve_isSimplicialComplex _) q := by
  let bracket := decisionCover_sandwich s f θ A U c ε herr
  exact cech_persistentRank_le_middle bracket.1 bracket.2 q

end Nerves
end PersistentNerveRankSection

end

end StandaloneProofs.SheafDescentAndTopology.SimplicialEckmannHodgeBettiAndHollowSimplexObstruction
