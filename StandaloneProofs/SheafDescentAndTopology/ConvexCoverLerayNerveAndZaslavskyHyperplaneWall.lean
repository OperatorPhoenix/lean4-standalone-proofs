import Mathlib

/-!
# Convex-Cover Leray Nerve Completeness, Zaslavsky Hyperplane Capacity Wall & Joint Decision Nerves

Self-contained Lean 4 formalization uniting:
1. **Convex-Cover Leray Nerve Completeness:** zero-Lebesgue-number `IsClopen` completeness for
   finite closed covers and arbitrary open covers, canonical `π₀ / H₀` bijection between cover
   overlap components and path components (`cover_components_equiv_pathComponents`), exact
   certified ball-cover equivalence (`certified_cover_decisionCell_pi0_equiv`), triple-overlap
   2-simplex Čech 1-cocycle exactness (`leray_H1_exact_of_all_cycles_filled`), and a concrete
   geometric `ℝ²` separation between a 4-ball annular ring (`H¹ ≠ 0`) and a 5-ball filled disk
   (`H¹ = 0`).
2. **Zaslavsky Hyperplane-Arrangement Capacity Wall, 2D Sharpness & Finite Stone ROBDD
   Compression:** arbitrary-dimension `ℝ^d` deletion-restriction region bound
   `R(m, d) ≤ ∑_{i=0}^d C(m, i)`, 1-hidden-layer ReLU disconnected-island capacity wall, exact 2D
   sharpness attainment `1 + m + m(m-1)/2` via parabola tangents, simplicial Čech nerve `f`-vector
   and Euler characteristic laws (cone `χ = 1`, hollow `n`-cycle `χ = 0`, disjoint-union
   additivity, homeomorphism & contractive residual-stack invariance), and finite Stone-duality
   quotient collapse compressing the hyperplane Boolean guard algebra to `2^{R(m, d)}` elements
   with chamberwise-affine finite-atom patching.
3. **Joint Decision Nerves & Multi-Motif Product Atlas Gluing:** Hall's distinct-representatives
   criterion for simultaneous multi-class decision nerves from pointwise score intervals, and
   product-atlas operator commutation, disjoint-support non-interference, and shared-hub margin
   gluing bounds.

## Prior Art & Attribution

- **Thomas Zaslavsky (1975)**, *"Facing up to arrangements: Face-count formulas for partitions of
  space by hyperplanes"*, *Memoirs of the American Mathematical Society* No. 154 — exact region
  count `R(m, d) ≤ ∑_{i=0}^d C(m, i)` for `m` hyperplanes in `ℝ^d`, attained in general position.
- **Jean Leray (1945)**, *"Sur la forme des espaces topologiques et sur les points fixes des
  représentations"*, *Journal de Mathématiques Pures et Appliquées* 24, pp. 95-167 — foundational
  Nerve Theorem relating cover intersections to ambient topology.
- **Ulrich Bauer, Michael Kerber, Fabian Roll, and Alexander Rolle (2023)**, *"A unified view on
  the functorial nerve theorem and its variations"*, *Journal of the European Mathematical Society*
  (`arXiv:2203.03571`) — modern unified nerve theorems for closed and open convex covers.
- **Philip Hall (1935)**, *"On representatives of subsets"*, *Journal of the London Mathematical
  Society* 10(1), pp. 26-30 — finite distinct-representatives criterion (via Mathlib's
  `Finset.all_card_le_biUnion_card_iff_existsInjective'`).

## Scope & Non-Claims

Formalizes the low-degree (`π₀` and Čech `H¹`) combinatorial nerve equivalences for finite covers
by path-connected / convex subsets; does not formalize the full homotopy-equivalence statement of
the general Leray Nerve Theorem for arbitrary good covers in all homotopy dimensions `π_k`
(`k ≥ 2`). The Zaslavsky capacity wall applies to single-hidden-layer (`depth = 1`)
piecewise-affine ReLU networks with `m` hidden units on `ℝ^d`; multi-layer (`depth ≥ 2`) ReLU
networks can achieve exponentially more linear regions via composition and are not bounded by the
single-layer Zaslavsky sum.
-/

set_option autoImplicit false

namespace StandaloneProofs.SheafDescentAndTopology.ConvexCoverLerayNerveAndZaslavskyHyperplaneWall

open scoped BigOperators
open Finset Metric

noncomputable section

/-! ## Part 0: Self-Contained Core Prerequisites -/

section CoreDecisionAndResidual

def DecisionCell {X L : Type*} (D : X → L) (y : L) : Set X :=
  {x : X | D x = y}

def CellJoined {X L : Type*} [TopologicalSpace X] (D : X → L) (y : L) (x₁ x₂ : X) : Prop :=
  JoinedIn (DecisionCell D y) x₁ x₂

theorem cellJoined_symm {X L : Type*} [TopologicalSpace X] {D : X → L} {y : L} {x₁ x₂ : X}
    (h : CellJoined D y x₁ x₂) : CellJoined D y x₂ x₁ := h.symm

theorem cellJoined_trans {X L : Type*} [TopologicalSpace X] {D : X → L} {y : L} {x₁ x₂ x₃ : X}
    (h12 : CellJoined D y x₁ x₂) (h23 : CellJoined D y x₂ x₃) : CellJoined D y x₁ x₃ :=
  h12.trans h23

def resBlock {E : Type*} [Add E] (f : E → E) (x : E) : E := x + f x

theorem resBlock_bilipschitz {E : Type*} [NormedAddCommGroup E] {f : E → E} {L : ℝ}
    (hLip : ∀ x y : E, ‖f x - f y‖ ≤ L * ‖x - y‖) (x y : E) :
    (1 - L) * ‖x - y‖ ≤ ‖resBlock f x - resBlock f y‖ ∧
      ‖resBlock f x - resBlock f y‖ ≤ (1 + L) * ‖x - y‖ := by
  have hdiff : resBlock f x - resBlock f y = (x - y) + (f x - f y) := by unfold resBlock; abel
  have hfx := hLip x y
  constructor
  · have htri : ‖x - y‖ ≤ ‖(x - y) + (f x - f y)‖ + ‖f x - f y‖ := by
      have h1 : x - y = ((x - y) + (f x - f y)) - (f x - f y) := by abel
      calc ‖x - y‖ = ‖((x - y) + (f x - f y)) - (f x - f y)‖ := by rw [← h1]
        _ ≤ ‖(x - y) + (f x - f y)‖ + ‖f x - f y‖ := norm_sub_le _ _
    rw [hdiff]; nlinarith
  · rw [hdiff]; have htri := norm_add_le (x - y) (f x - f y); nlinarith

theorem resBlock_injective {E : Type*} [NormedAddCommGroup E] {f : E → E} {L : ℝ}
    (hL1 : L < 1) (hLip : ∀ x y : E, ‖f x - f y‖ ≤ L * ‖x - y‖) :
    Function.Injective (resBlock f) := by
  intro x y hxy
  have hlo := (resBlock_bilipschitz hLip x y).1
  rw [hxy, sub_self, norm_zero] at hlo
  exact sub_eq_zero.mp (norm_le_zero_iff.mp (nonpos_of_mul_nonpos_right hlo (sub_pos.mpr hL1)))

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
  exact ⟨x, (sub_eq_iff_eq_add.mp hx_fix).symm⟩

def evalResStack {E : Type*} [NormedAddCommGroup E] : List (E → E) → E → E
  | [], x => x
  | f :: fs, x => evalResStack fs (resBlock f x)

def homeomorphOfBiLipschitz {E : Type*} [NormedAddCommGroup E] (F : E → E) {cLo cHi : ℝ}
    (hcLo : 0 < cLo) (hcHi : 0 ≤ cHi) (hbij : Function.Bijective F)
    (hbilip : ∀ x y : E, cLo * ‖x - y‖ ≤ ‖F x - F y‖ ∧ ‖F x - F y‖ ≤ cHi * ‖x - y‖) :
    E ≃ₜ E :=
  let e := Equiv.ofBijective F hbij
  { toEquiv := e
    continuous_toFun :=
      (lipschitzWith_iff_dist_le_mul.mpr fun x y => by
        rw [dist_eq_norm, dist_eq_norm]; exact (hbilip x y).2 : LipschitzWith ⟨cHi, hcHi⟩ e).continuous
    continuous_invFun :=
      (lipschitzWith_iff_dist_le_mul.mpr fun a b => by
        rw [dist_eq_norm, dist_eq_norm]
        change ‖e.symm a - e.symm b‖ ≤ cLo⁻¹ * ‖a - b‖
        have hlo := (hbilip (e.symm a) (e.symm b)).1
        have ha : F (e.symm a) = a := e.apply_symm_apply a
        have hb : F (e.symm b) = b := e.apply_symm_apply b
        rw [ha, hb] at hlo
        exact (le_inv_mul_iff₀ hcLo).mpr hlo : LipschitzWith ⟨cLo⁻¹, inv_nonneg.mpr hcLo.le⟩ e.symm).continuous }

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

structure BallCover (E : Type*) [NormedAddCommGroup E] (Y I : Type*) where
  center : I → E
  radius : I → ℝ
  label : I → Y

def IsCertifiedCover {E Y I : Type*} [NormedAddCommGroup E]
    (D : E → Y) (K : Set E) (S : Finset I) (C : BallCover E Y I) : Prop :=
  (K ⊆ ⋃ i ∈ S, Metric.closedBall (C.center i) (C.radius i)) ∧
    (∀ i ∈ S, Metric.closedBall (C.center i) (C.radius i) ⊆ DecisionCell D (C.label i))

theorem zero_missed_island_of_finite_cover {E Y I : Type*} [NormedAddCommGroup E]
    {D : E → Y} {K : Set E} {S : Finset I}
    {C : BallCover E Y I} (hcert : IsCertifiedCover D K S C) :
    ∀ x ∈ K, ∃ i ∈ S, x ∈ Metric.closedBall (C.center i) (C.radius i) ∧ D x = C.label i := fun x hx => by
  have hmem := hcert.1 hx; simp only [Set.mem_iUnion, exists_prop] at hmem
  rcases hmem with ⟨i, hi, hball⟩; exact ⟨i, hi, hball, hcert.2 i hi hball⟩

def OverlapAdj {E Y I : Type*} [NormedAddCommGroup E] (C : BallCover E Y I) (S : Finset I)
    (i j : I) : Prop :=
  i ∈ S ∧ j ∈ S ∧ C.label i = C.label j ∧
    (Metric.closedBall (C.center i) (C.radius i) ∩
      Metric.closedBall (C.center j) (C.radius j)).Nonempty

inductive CoverWalk {E Y I : Type*} [NormedAddCommGroup E] (C : BallCover E Y I) (S : Finset I) :
    I → I → Prop
  | refl {i : I} (hi : i ∈ S) : CoverWalk C S i i
  | step {i j k : I} (hadj : OverlapAdj C S i j) (hrest : CoverWalk C S j k) : CoverWalk C S i k

theorem coverWalk_trans {E Y I : Type*} [NormedAddCommGroup E]
    {C : BallCover E Y I} {S : Finset I} {i j k : I}
    (h1 : CoverWalk C S i j) (h2 : CoverWalk C S j k) : CoverWalk C S i k := by
  induction h1 with
  | refl _ => exact h2
  | step hadj _ ih => exact CoverWalk.step hadj (ih h2)

theorem coverWalk_label_eq {E Y I : Type*} [NormedAddCommGroup E]
    {C : BallCover E Y I} {S : Finset I} {i j : I}
    (h : CoverWalk C S i j) : C.label i = C.label j := by
  induction h with
  | refl _ => rfl
  | step hadj _ ih => exact hadj.2.2.1.trans ih

theorem joinedIn_closedBall {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    (c : E) (r : ℝ) {x₁ x₂ : E}
    (hx₁ : x₁ ∈ Metric.closedBall c r) (hx₂ : x₂ ∈ Metric.closedBall c r) :
    JoinedIn (Metric.closedBall c r) x₁ x₂ :=
  ((convex_closedBall c r).isPathConnected ⟨x₁, hx₁⟩).joinedIn x₁ hx₁ x₂ hx₂

theorem certified_path_connected_in_cover_union {E Y I : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    {D : E → Y} {C : BallCover E Y I} {S : Finset I}
    (hsound : ∀ k ∈ S, Metric.closedBall (C.center k) (C.radius k) ⊆ DecisionCell D (C.label k))
    {i j : I} (hwalk : CoverWalk C S i j) :
    ∀ {x₁ x₂ : E},
      x₁ ∈ Metric.closedBall (C.center i) (C.radius i) →
      x₂ ∈ Metric.closedBall (C.center j) (C.radius j) →
      JoinedIn (DecisionCell D (C.label i) ∩
        ⋃ k ∈ S, Metric.closedBall (C.center k) (C.radius k)) x₁ x₂ := by
  have hball_sub : ∀ k ∈ S, Metric.closedBall (C.center k) (C.radius k) ⊆
      DecisionCell D (C.label k) ∩ ⋃ m ∈ S, Metric.closedBall (C.center m) (C.radius m) :=
    fun k hk _ hx => ⟨hsound k hk hx, Set.mem_biUnion hk hx⟩
  induction hwalk with
  | refl hi => intro x₁ x₂ hx₁ hx₂; exact (joinedIn_closedBall _ _ hx₁ hx₂).mono (hball_sub _ hi)
  | @step i j k hadj _ ih =>
    intro x₁ x₂ hx₁ hx₂; rcases hadj.2.2.2 with ⟨p, hpi, hpj⟩
    exact ((joinedIn_closedBall _ _ hx₁ hpi).mono (hball_sub i hadj.1)).trans (hadj.2.2.1 ▸ ih hpj hx₂)

abbrev TopoOp (S : Type*) := S → S

def Preserves {S : Type*} (P : S → Prop) (f : TopoOp S) : Prop :=
  ∀ s, P s → P (f s)

def ProgramReachable {S : Type*} (ops : Set (TopoOp S)) (s₀ s : S) : Prop :=
  Relation.ReflTransGen (fun x y => ∃ f ∈ ops, f x = y) s₀ s

theorem invariant_blocks_program_reachability {S : Type*}
    (ops : Set (TopoOp S)) (P : S → Prop)
    (hinv : ∀ f ∈ ops, Preserves P f) {s₀ s : S}
    (hreach : ProgramReachable ops s₀ s) : P s₀ → P s := by
  intro h0
  induction hreach with
  | refl => exact h0
  | tail _ hstep ih => rcases hstep with ⟨f, hf, rfl⟩; exact hinv f hf _ ih

def execProgram {S : Type*} (ops : List (TopoOp S)) (prog : List (Fin ops.length)) (s₀ : S) : S :=
  prog.foldl (fun cur i => ops.get i cur) s₀

end CoreDecisionAndResidual


/-! ### 0.2 Discrete Hodge Coboundary, Cycle Space & Čech Overlap Graph -/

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

private theorem abs_walkSum_le_length_mul_bound (η : E → ℝ) (γ : List (E × Bool))
    (M : ℝ) (hM : ∀ s ∈ γ, |η s.1| ≤ M) :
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

private theorem abs_walkSum_lt_length_mul_bound (η : E → ℝ) (γ : List (E × Bool))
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

end GraphWalksAndHodge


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

end CechGluingBridge


/-! ### 0.3 Zaslavsky Deletion-Restriction Hyperplane-Arrangement Bound -/

section ZaslavskyAndDepthL

/-- Zaslavsky's maximum region count for `m` affine hyperplanes in dimension `d`:
`R(m, d) = ∑_{k=0}^d C(m, k)`. -/
def zaslavskySum (m d : ℕ) : ℕ :=
  ∑ k ∈ Finset.range (d + 1), Nat.choose m k

theorem zaslavskySum_zero_left (d : ℕ) : zaslavskySum 0 d = 1 := by
  unfold zaslavskySum; rw [Finset.sum_range_succ']; simp [Nat.choose_zero_succ]

theorem zaslavskySum_zero_right (m : ℕ) : zaslavskySum m 0 = 1 := by
  unfold zaslavskySum; simp

theorem zaslavskySum_one_right (m : ℕ) : zaslavskySum m 1 = m + 1 := by
  unfold zaslavskySum; simp [Finset.sum_range_succ]; omega

/-- Exact Zaslavsky deletion–restriction Pascal recurrence:
`R(m + 1, d + 1) = R(m, d + 1) + R(m, d)`. -/
theorem zaslavskySum_succ_succ (m d : ℕ) :
    zaslavskySum (m + 1) (d + 1) = zaslavskySum m (d + 1) + zaslavskySum m d := by
  unfold zaslavskySum
  rw [Finset.sum_range_succ' _ (d + 1)]
  simp only [Nat.choose_zero_right]
  have hsplit : ∑ k ∈ Finset.range (d + 1), Nat.choose (m + 1) (k + 1) =
      ∑ k ∈ Finset.range (d + 1), (Nat.choose m k + Nat.choose m (k + 1)) :=
    Finset.sum_congr rfl fun k _ => Nat.choose_succ_succ m k
  have hright : (∑ k ∈ Finset.range (d + 1), Nat.choose m (k + 1)) + 1 =
      ∑ k ∈ Finset.range (d + 1 + 1), Nat.choose m k := by
    rw [Finset.sum_range_succ' _ (d + 1)]; simp only [Nat.choose_zero_right]
  rw [hsplit, Finset.sum_add_distrib]; omega

/-- Exact saturation at `d ≥ m`: `R(m, d) = 2^m`. -/
theorem zaslavskySum_eq_two_pow_of_le {m d : ℕ} (h : m ≤ d) :
    zaslavskySum m d = 2 ^ m := by
  unfold zaslavskySum; rw [← Nat.sum_range_choose m]; symm
  exact Finset.sum_subset (Finset.range_mono (Nat.succ_le_succ h)) fun k _ hk =>
    Nat.choose_eq_zero_of_lt (by rw [Finset.mem_range] at hk; omega)

/-- Global upper bound `R(m, d) ≤ 2^m`. -/
theorem zaslavskySum_le_two_pow (m d : ℕ) : zaslavskySum m d ≤ 2 ^ m := by
  rcases le_total m d with h | h
  · rw [zaslavskySum_eq_two_pow_of_le h]
  · unfold zaslavskySum; rw [← Nat.sum_range_choose m]
    exact Finset.sum_le_sum_of_subset (Finset.range_mono (Nat.succ_le_succ h))

/-- Strict open sign-pattern realization for `m` affine hyperplanes `(L_i, b_i)` on a real
vector space `V`. -/
def RealizesSign {V : Type*} [AddCommGroup V] [Module ℝ V] {m : ℕ}
    (L : Fin m → V →ₗ[ℝ] ℝ) (b : Fin m → ℝ) (σ : Fin m → Bool) (x : V) : Prop :=
  ∀ i : Fin m, if σ i then 0 < L i x + b i else L i x + b i < 0

private theorem realizesSign_convex_comb {V : Type*} [AddCommGroup V] [Module ℝ V] {m : ℕ}
    {L : Fin m → V →ₗ[ℝ] ℝ} {b : Fin m → ℝ} {σ : Fin m → Bool} {x y : V} {t : ℝ}
    (ht0 : 0 < t) (ht1 : t < 1)
    (hx : RealizesSign L b σ x) (hy : RealizesSign L b σ y) :
    RealizesSign L b σ ((1 - t) • x + t • y) := fun i => by
  have hlin : L i ((1 - t) • x + t • y) + b i =
      (1 - t) * (L i x + b i) + t * (L i y + b i) := by
    rw [map_add, map_smul, map_smul, smul_eq_mul, smul_eq_mul]; ring
  have hxi := hx i; have hyi := hy i
  cases hσ : σ i <;> simp only [hσ, Bool.false_eq_true, ↓reduceIte] at hxi hyi ⊢ <;>
    (rw [hlin]; nlinarith)

/-- Combinatorial deletion–restriction cardinality split: dropping the last coordinate splits
`S` into its projection `S_proj` plus the fiber-doubled subset `S_split`. -/
private theorem card_le_proj_add_split {m : ℕ} (S : Finset (Fin (m + 1) → Bool)) :
    let dropLast : (Fin (m + 1) → Bool) → (Fin m → Bool) := fun σ i => σ i.castSucc
    let S_proj := S.image dropLast
    let S_split := S_proj.filter (fun τ => Fin.snoc τ true ∈ S ∧ Fin.snoc τ false ∈ S)
    S.card ≤ S_proj.card + S_split.card := by
  intro dropLast S_proj S_split
  have hfib : S.card = ∑ τ ∈ S_proj, (S.filter (fun σ => dropLast σ = τ)).card := by
    simpa [S_proj] using Finset.card_eq_sum_card_fiberwise (f := dropLast) (s := S) (t := S_proj)
      (fun σ hσ => Finset.mem_image_of_mem dropLast hσ)
  have hper : ∀ τ ∈ S_proj,
      (S.filter (fun σ => dropLast σ = τ)).card ≤ 1 + if τ ∈ S_split then 1 else 0 := by
    intro τ hτ
    have hsub_pair : S.filter (fun σ => dropLast σ = τ) ⊆
        ({Fin.snoc τ true, Fin.snoc τ false} : Finset (Fin (m + 1) → Bool)) := by
      intro σ hσ
      have hsnoc : σ = Fin.snoc τ (σ (Fin.last m)) := by
        funext i; refine Fin.lastCases (by simp) (fun j => ?_) i
        rw [Fin.snoc_castSucc]; exact congrFun (Finset.mem_filter.mp hσ).2 j
      cases hlast : σ (Fin.last m) <;> (rw [hlast] at hsnoc; simp [hsnoc])
    by_cases hmem : τ ∈ S_split
    · rw [if_pos hmem]; exact (Finset.card_le_card hsub_pair).trans Finset.card_le_two
    · rw [if_neg hmem, add_zero]
      have hnotboth : ¬ (Fin.snoc τ true ∈ S ∧ Fin.snoc τ false ∈ S) :=
        fun hb => hmem (Finset.mem_filter.mpr ⟨hτ, hb⟩)
      refine Finset.card_le_one.mpr fun σ₁ hσ₁ σ₂ hσ₂ => ?_
      have h1 := Finset.mem_insert.mp (hsub_pair hσ₁)
      have h2 := Finset.mem_insert.mp (hsub_pair hσ₂)
      rcases h1 with rfl | h1' <;> rcases h2 with rfl | h2'
      · rfl
      · rw [Finset.mem_singleton] at h2'; subst h2'
        exact (hnotboth ⟨(Finset.mem_filter.mp hσ₁).1, (Finset.mem_filter.mp hσ₂).1⟩).elim
      · rw [Finset.mem_singleton] at h1'; subst h1'
        exact (hnotboth ⟨(Finset.mem_filter.mp hσ₂).1, (Finset.mem_filter.mp hσ₁).1⟩).elim
      · rw [Finset.mem_singleton] at h1' h2'; rw [h1', h2']
  calc S.card = ∑ τ ∈ S_proj, (S.filter (fun σ => dropLast σ = τ)).card := hfib
    _ ≤ ∑ τ ∈ S_proj, (1 + if τ ∈ S_split then 1 else 0) := Finset.sum_le_sum hper
    _ = S_proj.card + S_split.card := by
        rw [Finset.sum_add_distrib, Finset.sum_const, smul_eq_mul, mul_one,
          ← Finset.sum_filter (p := fun τ => τ ∈ S_split), Finset.sum_const, smul_eq_mul, mul_one,
          Finset.filter_mem_eq_inter, Finset.inter_eq_right.mpr (Finset.filter_subset _ _)]

/-- Intermediate-value interpolation: any sign prefix realized on both sides of the last
hyperplane has a convex-combination witness lying directly ON the hyperplane. -/
private theorem exists_witness_on_last_hyperplane {V : Type*} [AddCommGroup V] [Module ℝ V] {m : ℕ}
    {L : Fin (m + 1) → V →ₗ[ℝ] ℝ} {b : Fin (m + 1) → ℝ} {τ : Fin m → Bool} {xp xm : V}
    (hxp : RealizesSign L b (Fin.snoc τ true) xp)
    (hxm : RealizesSign L b (Fin.snoc τ false) xm) :
    ∃ x : V, L (Fin.last m) x + b (Fin.last m) = 0 ∧
      RealizesSign (fun i => L i.castSucc) (fun i => b i.castSucc) τ x := by
  have hvp : 0 < L (Fin.last m) xp + b (Fin.last m) := by simpa using hxp (Fin.last m)
  have hvm : L (Fin.last m) xm + b (Fin.last m) < 0 := by simpa using hxm (Fin.last m)
  set vp := L (Fin.last m) xp + b (Fin.last m)
  set vm := L (Fin.last m) xm + b (Fin.last m)
  set t := (-vm) / (vp - vm)
  have hden : 0 < vp - vm := by linarith
  refine ⟨(1 - t) • xm + t • xp, ?_, ?_⟩
  · have hlin : L (Fin.last m) ((1 - t) • xm + t • xp) + b (Fin.last m) =
        (1 - t) * vm + t * vp := by
      rw [map_add, map_smul, map_smul, smul_eq_mul, smul_eq_mul]; dsimp only [vp, vm]; ring
    rw [hlin]; dsimp only [t]; field_simp [hden.ne']; ring
  · exact realizesSign_convex_comb (div_pos (by linarith) hden)
      ((div_lt_one hden).mpr (by linarith))
      (fun i => by simpa using hxm i.castSucc) (fun i => by simpa using hxp i.castSucc)

/-- **Exact Zaslavsky Hyperplane-Arrangement Region Bound (`zaslavsky_region_bound`):**
In ANY finite-dimensional real vector space `V` with `dim V ≤ d`, any finite set `S` of
realizable strict open sign patterns of `m` affine hyperplanes `(L_i, b_i)` satisfies
`S.card ≤ ∑_{k=0}^d Nat.choose m k`. -/
theorem zaslavsky_region_bound (m d : ℕ)
    {V : Type*} [AddCommGroup V] [Module ℝ V] [FiniteDimensional ℝ V]
    (hdim : Module.finrank ℝ V ≤ d)
    (L : Fin m → V →ₗ[ℝ] ℝ) (b : Fin m → ℝ)
    (S : Finset (Fin m → Bool))
    (hS : ∀ σ ∈ S, ∃ x : V, RealizesSign L b σ x) :
    S.card ≤ zaslavskySum m d := by
  induction m generalizing d V with
  | zero =>
    rw [zaslavskySum_zero_left]
    exact Finset.card_le_one.mpr fun _ _ _ _ => funext fun i => Fin.elim0 i
  | succ m ih =>
    cases d with
    | zero =>
      rw [zaslavskySum_zero_right]
      have hsub : Subsingleton V := Module.finrank_zero_iff.mp (Nat.le_zero.mp hdim)
      refine Finset.card_le_one.mpr fun σ₁ hσ₁ σ₂ hσ₂ => ?_
      obtain ⟨x₁, hx₁⟩ := hS σ₁ hσ₁; obtain ⟨x₂, hx₂⟩ := hS σ₂ hσ₂
      have hx : x₁ = x₂ := Subsingleton.elim x₁ x₂; subst hx
      funext i; have h1 := hx₁ i; have h2 := hx₂ i
      cases h1' : σ₁ i <;> cases h2' : σ₂ i <;>
        simp only [h1', h2', Bool.false_eq_true, ↓reduceIte] at h1 h2 ⊢ <;> linarith
    | succ d =>
      let dropLast : (Fin (m + 1) → Bool) → (Fin m → Bool) := fun σ i => σ i.castSucc
      let S_proj : Finset (Fin m → Bool) := S.image dropLast
      let S_split : Finset (Fin m → Bool) :=
        S_proj.filter (fun τ => Fin.snoc τ true ∈ S ∧ Fin.snoc τ false ∈ S)
      have hcard_split : S.card ≤ S_proj.card + S_split.card := card_le_proj_add_split S
      let L_init : Fin m → V →ₗ[ℝ] ℝ := fun i => L i.castSucc
      let b_init : Fin m → ℝ := fun i => b i.castSucc
      have hproj_bound : S_proj.card ≤ zaslavskySum m (d + 1) :=
        ih (d + 1) hdim L_init b_init S_proj fun τ hτ => by
          obtain ⟨σ, hσS, rfl⟩ := Finset.mem_image.mp hτ
          obtain ⟨x, hx⟩ := hS σ hσS
          exact ⟨x, fun i => hx i.castSucc⟩
      have hsplit_bound : S_split.card ≤ zaslavskySum m d := by
        by_cases hne : S_split.Nonempty
        · let L_last := L (Fin.last m); let b_last := b (Fin.last m)
          have hon_plane : ∀ τ ∈ S_split,
              ∃ x : V, L_last x + b_last = 0 ∧ RealizesSign L_init b_init τ x := fun τ hτ => by
            have hb := (Finset.mem_filter.mp hτ).2
            obtain ⟨xp, hxp⟩ := hS _ hb.1; obtain ⟨xm, hxm⟩ := hS _ hb.2
            exact exists_witness_on_last_hyperplane hxp hxm
          obtain ⟨τ₀, hτ₀⟩ := hne
          obtain ⟨p₀, hp₀_zero, _⟩ := hon_plane τ₀ hτ₀
          have hboth₀ := (Finset.mem_filter.mp hτ₀).2
          obtain ⟨xp₀, hxp₀⟩ := hS _ hboth₀.1; obtain ⟨xm₀, hxm₀⟩ := hS _ hboth₀.2
          have hvp₀ : 0 < L_last xp₀ + b_last := by simpa [L_last, b_last] using hxp₀ (Fin.last m)
          have hvm₀ : L_last xm₀ + b_last < 0 := by simpa [L_last, b_last] using hxm₀ (Fin.last m)
          have hne_val : L_last (xp₀ - xm₀) ≠ 0 := by rw [map_sub]; linarith
          have hrange_top : LinearMap.range L_last = ⊤ := Submodule.eq_top_iff'.mpr fun r =>
            ⟨(r / L_last (xp₀ - xm₀)) • (xp₀ - xm₀), by
              rw [map_smul, smul_eq_mul, div_mul_cancel₀ _ hne_val]⟩
          have hker_dim : Module.finrank ℝ (LinearMap.ker L_last) ≤ d := by
            have hrk := LinearMap.finrank_range_add_finrank_ker L_last
            rw [hrange_top, finrank_top, Module.finrank_self] at hrk; omega
          let W := LinearMap.ker L_last
          refine ih d hker_dim (fun i => (L_init i).comp W.subtype)
            (fun i => L_init i p₀ + b_init i) S_split fun τ hτ => ?_
          obtain ⟨x, hx_zero, hx_sign⟩ := hon_plane τ hτ
          have hker_mem : x - p₀ ∈ W := by rw [LinearMap.mem_ker, map_sub]; linarith
          refine ⟨⟨x - p₀, hker_mem⟩, fun i => ?_⟩
          have hval : (L_init i).comp W.subtype ⟨x - p₀, hker_mem⟩ + (L_init i p₀ + b_init i) =
              L_init i x + b_init i := by
            simp only [LinearMap.comp_apply, Submodule.coe_subtype, map_sub]; ring
          rw [hval]; exact hx_sign i
        · rw [Finset.not_nonempty_iff_eq_empty.mp hne, Finset.card_empty]; exact Nat.zero_le _
      rw [zaslavskySum_succ_succ]; omega

/-- Inner-product specialization of `zaslavsky_region_bound` for `m` affine hyperplanes
`⟨w_i, x⟩ + b_i = 0` in a finite-dimensional real inner-product space `E`. -/
theorem zaslavsky_inner_product_bound (m d : ℕ)
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
    (hdim : Module.finrank ℝ E ≤ d)
    (w : Fin m → E) (b : Fin m → ℝ)
    (S : Finset (Fin m → Bool))
    (hS : ∀ σ ∈ S, ∃ x : E,
      ∀ i : Fin m, if σ i then 0 < inner ℝ (w i) x + b i else inner ℝ (w i) x + b i < 0) :
    S.card ≤ zaslavskySum m d :=
  zaslavsky_region_bound m d hdim (fun i => innerSL ℝ (w i)) b S fun σ hσ =>
    let ⟨x, hx⟩ := hS σ hσ; ⟨x, fun i => by simpa using hx i⟩

/-- **Exact 1D Tightness Witness for Zaslavsky's Bound (`R(m, 1) = m + 1`):**
In `ℝ` (`dim = 1`), `m` distinct affine points `x = 1/2, 3/2, …, m - 1/2` realize exactly
`m + 1 = zaslavskySum m 1` distinct strict open sign patterns. -/
theorem zaslavsky_1d_tight_witness (m : ℕ) :
    ∃ (L : Fin m → ℝ →ₗ[ℝ] ℝ) (b : Fin m → ℝ) (S : Finset (Fin m → Bool)),
      S.card = zaslavskySum m 1 ∧
      ∀ σ ∈ S, ∃ x : ℝ, RealizesSign L b σ x := by
  let L : Fin m → ℝ →ₗ[ℝ] ℝ := fun _ => LinearMap.id
  let b : Fin m → ℝ := fun i => -(i.val : ℝ) - (1 / 2 : ℝ)
  let pat : Fin (m + 1) → (Fin m → Bool) := fun k i => decide (i.val < k.val)
  have hpat_inj : Function.Injective pat := fun k₁ k₂ hEq => by_contra fun hne => by
    rcases lt_or_gt_of_ne (fun h => hne (Fin.ext h)) with hlt | hlt
    · have hidx := congrFun hEq ⟨k₁.val, by omega⟩; simp [pat, hlt] at hidx
    · have hidx := congrFun hEq ⟨k₂.val, by omega⟩; simp [pat, hlt] at hidx
  refine ⟨L, b, Finset.univ.image pat, ?_, fun σ hσ => ?_⟩
  · rw [Finset.card_image_of_injective _ hpat_inj, Finset.card_univ, Fintype.card_fin,
      zaslavskySum_one_right]
  · obtain ⟨k, _, rfl⟩ := Finset.mem_image.mp hσ
    refine ⟨(k.val : ℝ), fun i => ?_⟩
    dsimp only [L, b, pat, LinearMap.id_apply]
    by_cases hik : i.val < k.val
    · simp only [hik, decide_true, ↓reduceIte]
      have : (i.val : ℝ) + 1 ≤ (k.val : ℝ) := by exact_mod_cast (hik : i.val + 1 ≤ k.val)
      linarith
    · simp only [hik, decide_false, Bool.false_eq_true, ↓reduceIte]
      have : (k.val : ℝ) ≤ (i.val : ℝ) := by exact_mod_cast not_lt.mp hik
      linarith

end ZaslavskyAndDepthL


/-! ### 0.4 Concrete Boolean Guard Algebra, Stone Spectrum & Finite-Atom Patching -/

section BooleanGuardStoneCore
universe uX uY uZ uB₀ uB₁ uB₂ uK uι uM uR
open Function Set Topology TopologicalSpace





/-! ## Concrete Boolean guard quotient -/

/-- An extensional Boolean algebra of actual subsets of `X`. -/
abbrev ConcreteGuardAlgebra (X : Type uX) :=
  BooleanSubalgebra (Set X)

/-- Equality of complete guard-membership profiles. -/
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

/-- Membership of a quotient class in a guard, descended without choosing a
representative. -/
def quotientMembership {X : Type uX} (B : ConcreteGuardAlgebra X) (U : B) :
    GuardQuotient B → Prop :=
  Quotient.lift (fun x => x ∈ (U : Set X)) (fun _ _ h => propext (h U))

@[simp] theorem quotientMembership_mk {X : Type uX} (B : ConcreteGuardAlgebra X)
    (U : B) (x : X) :
    quotientMembership B U (guardQuotientMap B x) ↔ x ∈ (U : Set X) := Iff.rfl

/-- Every concrete guard descends to the set of quotient classes on which it
holds. -/
def guardRepresentation {X : Type uX} (B : ConcreteGuardAlgebra X) :
    BoundedLatticeHom B (Set (GuardQuotient B)) where
  toFun U := {q | quotientMembership B U q}
  map_bot' := Set.ext fun q => by induction q using Quotient.inductionOn with | _ x => simp [quotientMembership]
  map_top' := Set.ext fun q => by induction q using Quotient.inductionOn with | _ x => simp [quotientMembership]
  map_sup' U V := Set.ext fun q => by induction q using Quotient.inductionOn with | _ x => simp [quotientMembership]
  map_inf' U V := Set.ext fun q => by induction q using Quotient.inductionOn with | _ x => simp [quotientMembership]

@[simp] theorem mem_guardRepresentation {X : Type uX} (B : ConcreteGuardAlgebra X)
    (U : B) (q : GuardQuotient B) :
    q ∈ guardRepresentation B U ↔ quotientMembership B U q := Iff.rfl

/-- Extensionality of the concrete algebra makes the canonical guard
representation injective. -/
theorem guardRepresentation_injective {X : Type uX} (B : ConcreteGuardAlgebra X) :
    Function.Injective (guardRepresentation B) :=
  fun _ _ h => Subtype.ext <| Set.ext fun x => Set.ext_iff.mp h (guardQuotientMap B x)


/-! ## Representative-free finite class cells -/

/-- Membership in a finite meet of concrete guard elements. -/
theorem mem_finset_inf_guard {X : Type uX} (B : ConcreteGuardAlgebra X)
    {ι : Type*} (s : Finset ι) (f : ι → B) (x : X) :
    x ∈ ((s.inf f : B) : Set X) ↔ ∀ i ∈ s, x ∈ ((f i : B) : Set X) := by
  classical
  induction s using Finset.induction_on with
  | empty => simp
  | @insert _ s _ ih => simp [ih]

/-- The canonical class cell attached to a quotient class.  Its finite meet
uses only the quotient's descended membership profile, never a selected
carrier representative. -/
noncomputable def classCell {X : Type uX} (B : ConcreteGuardAlgebra X) [Finite B]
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

/-- Canonical cells are precisely minimal nonempty guard elements. -/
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

/-- Every atom is one canonical class cell.  Extracting a point from the
nonempty concrete atom is the explicitly classical step. -/
theorem atom_eq_classCell {X : Type uX} (B : ConcreteGuardAlgebra X) [Finite B]
    (A : B) (hA : IsAtom A) :
    ∃ q : GuardQuotient B, A = classCell B q := by
  classical
  have hNe : ((A : B) : Set X).Nonempty := by
    by_contra hE; exact hA.ne_bot (Subtype.ext (not_nonempty_iff_eq_empty.mp hE))
  obtain ⟨x, hx⟩ := hNe
  refine ⟨guardQuotientMap B x, le_antisymm ?_ ?_⟩
  · intro y hy
    refine (mem_classCell_iff B (guardQuotientMap B x) y).2 (Quotient.sound fun U => ?_)
    rcases hA.le_iff.mp (inf_le_left (a := A) (b := U)) with hbot | hall
    · have hd : Disjoint A U := disjoint_iff.mpr hbot
      exact ⟨fun hyU => (hd.le_bot ⟨hy, hyU⟩).elim, fun hxU => (hd.le_bot ⟨hx, hxU⟩).elim⟩
    · have hle : A ≤ U := inf_eq_left.mp hall
      exact ⟨fun _ => hle hx, fun _ => hle hy⟩
  · intro y hy
    exact (Quotient.exact ((mem_classCell_iff B _ y).1 hy) A).2 hx

/-- Quotient classes and nonempty Boolean atoms are canonically in bijection
in the finite case.  The forward map is representative free; the inverse is
packaged classically from atom realization. -/
noncomputable def guardQuotientAtomEquiv {X : Type uX} (B : ConcreteGuardAlgebra X) [Finite B] :
    GuardQuotient B ≃ {A : B // IsAtom A} := by
  classical
  refine Equiv.ofBijective (fun q => ⟨classCell B q, classCell_isAtom B q⟩) ⟨?_, ?_⟩
  · intro q r h
    have hCell : classCell B q = classCell B r := congrArg Subtype.val h
    obtain ⟨x, hx⟩ := classCell_nonempty B q
    have hxR : x ∈ (classCell B r : Set X) := hCell ▸ hx
    exact ((mem_classCell_iff B q x).1 hx).symm.trans ((mem_classCell_iff B r x).1 hxR)
  · rintro ⟨A, hA⟩
    obtain ⟨q, hq⟩ := atom_eq_classCell B A hA
    exact ⟨q, Subtype.ext hq.symm⟩

/-! ## Finiteness and the finite powerset presentation -/

/-- A quotient class is determined by its Boolean membership profile. -/
def guardProfile {X : Type uX} (B : ConcreteGuardAlgebra X) : GuardQuotient B → (B → Prop) :=
  fun q U => quotientMembership B U q

theorem guardProfile_injective {X : Type uX} (B : ConcreteGuardAlgebra X) :
    Function.Injective (guardProfile B) := by
  intro q r h
  induction q using Quotient.inductionOn with
  | _ x => induction r using Quotient.inductionOn with
    | _ y => exact Quotient.sound fun U => propext_iff.mp (congrFun h U)

/-- Exact one-carrier finiteness classification. -/
theorem finite_guardAlgebra_iff_guardQuotient {X : Type uX} (B : ConcreteGuardAlgebra X) :
    Finite B ↔ Finite (GuardQuotient B) := by
  classical
  exact ⟨fun _ => Finite.of_injective (guardProfile B) (guardProfile_injective B),
         fun _ => Finite.of_injective (guardRepresentation B) (guardRepresentation_injective B)⟩

/-- Classical finite inverse presentation: every subset of quotient classes
is a finite union of canonical class cells. -/
noncomputable def guardOfQuotientSet {X : Type uX} (B : ConcreteGuardAlgebra X) [Finite B]
    (S : Set (GuardQuotient B)) : B := by
  classical
  letI : Fintype B := Fintype.ofFinite B
  letI : Finite (GuardQuotient B) := (finite_guardAlgebra_iff_guardQuotient B).1 inferInstance
  letI : Fintype (GuardQuotient B) := Fintype.ofFinite _
  exact Finset.univ.sup fun q => if q ∈ S then classCell B q else ⊥

/-- Membership in a finite join of concrete guard elements. -/
theorem mem_finset_sup_guard {X : Type uX} (B : ConcreteGuardAlgebra X)
    {ι : Type*} (s : Finset ι) (f : ι → B) (x : X) :
    x ∈ ((s.sup f : B) : Set X) ↔ ∃ i ∈ s, x ∈ ((f i : B) : Set X) := by
  classical
  induction s using Finset.induction_on with
  | empty => simp
  | @insert _ s _ ih => simp [ih]

theorem guardRepresentation_guardOfQuotientSet {X : Type uX} (B : ConcreteGuardAlgebra X)
    [Finite B] (S : Set (GuardQuotient B)) :
    guardRepresentation B (guardOfQuotientSet B S) = S := by
  classical
  letI : Fintype B := Fintype.ofFinite B
  letI : Finite (GuardQuotient B) := (finite_guardAlgebra_iff_guardQuotient B).1 inferInstance
  letI : Fintype (GuardQuotient B) := Fintype.ofFinite _
  ext q
  induction q using Quotient.inductionOn with
  | _ x =>
    change x ∈ ((guardOfQuotientSet B S : B) : Set X) ↔ guardQuotientMap B x ∈ S
    unfold guardOfQuotientSet
    rw [mem_finset_sup_guard]
    simp only [Finset.mem_univ, true_and]
    constructor
    · rintro ⟨q, hq⟩
      by_cases hqS : q ∈ S
      · rw [if_pos hqS] at hq
        exact (mem_classCell_iff B q x).1 hq ▸ hqS
      · simp [hqS] at hq
    · intro hxS
      exact ⟨guardQuotientMap B x, by rw [if_pos hxS]; exact (mem_classCell_iff B _ x).2 rfl⟩

/-- The finite concrete guard algebra is exactly the full powerset algebra of
its realized quotient. -/
noncomputable def finiteGuardPowersetEquiv {X : Type uX} (B : ConcreteGuardAlgebra X) [Finite B] :
    B ≃ Set (GuardQuotient B) :=
  Equiv.ofBijective (guardRepresentation B)
    ⟨guardRepresentation_injective B,
     fun S => ⟨guardOfQuotientSet B S, guardRepresentation_guardOfQuotientSet B S⟩⟩


/-- The Boolean Stone spectrum as bounded-lattice homomorphisms to `Bool`.
No ultrafilter choice is built into the definition. -/
abbrev StoneSpectrum (B : Type uB₀) [BooleanAlgebra B] :=
  BoundedLatticeHom B Bool

/-- One selected Stone basic. -/
def stoneBasic {B : Type uB₀} [BooleanAlgebra B] (U : B) : Set (StoneSpectrum B) :=
  {p | p U = true}

/-- The selected Stone topology is generated by the Boolean basics. -/
@[reducible] def stoneTopology (B : Type uB₀) [BooleanAlgebra B] :
    TopologicalSpace (StoneSpectrum B) :=
  TopologicalSpace.generateFrom (Set.range stoneBasic)

instance stoneSpectrumTopologicalSpace (B : Type uB₀) [BooleanAlgebra B] :
    TopologicalSpace (StoneSpectrum B) :=
  stoneTopology B

@[simp] theorem stoneBasic_top {B : Type uB₀} [BooleanAlgebra B] :
    stoneBasic (⊤ : B) = Set.univ := by ext p; simp [stoneBasic]

@[simp] theorem stoneBasic_bot {B : Type uB₀} [BooleanAlgebra B] :
    stoneBasic (⊥ : B) = ∅ := by ext p; simp [stoneBasic]

@[simp] theorem stoneBasic_inf {B : Type uB₀} [BooleanAlgebra B] (U V : B) :
    stoneBasic (U ⊓ V) = stoneBasic U ∩ stoneBasic V := by ext p; simp [stoneBasic]

@[simp] theorem stoneBasic_compl {B : Type uB₀} [BooleanAlgebra B] (U : B) :
    (stoneBasic U)ᶜ = stoneBasic Uᶜ := by ext p; simp [stoneBasic]

theorem stoneBasic_isOpen {B : Type uB₀} [BooleanAlgebra B] (U : B) :
    IsOpen (stoneBasic U) :=
  TopologicalSpace.isOpen_generateFrom_of_mem (Set.mem_range_self U)

/-- Every selected basic is clopen.  No converse claim that every clopen is
one basic is made. -/
theorem stoneBasic_isClopen {B : Type uB₀} [BooleanAlgebra B] (U : B) :
    IsClopen (stoneBasic U) :=
  ⟨by simpa using (stoneBasic_isOpen Uᶜ).isClosed_compl, stoneBasic_isOpen U⟩

theorem stoneBasic_finiteInter {B : Type uB₀} [BooleanAlgebra B] :
    FiniteInter (Set.range (stoneBasic (B := B))) := by
  refine ⟨by simpa using Set.mem_range_self (f := stoneBasic (B := B)) ⊤, ?_⟩
  rintro _ ⟨U, rfl⟩ _ ⟨V, rfl⟩
  rw [← stoneBasic_inf]
  exact Set.mem_range_self (U ⊓ V)

/-- The selected Boolean basics form a genuine topological basis because
they already contain `univ` and are closed under finite intersections. -/
theorem stoneBasic_isBasis {B : Type uB₀} [BooleanAlgebra B] :
    IsTopologicalBasis (Set.range (stoneBasic (B := B))) :=
  TopologicalSpace.isTopologicalBasis_of_subbasis_of_finiteInter rfl
    (stoneBasic_finiteInter (B := B))

/-- Selected basics separate distinct Boolean points. -/
instance stoneSpectrumT2 (B : Type uB₀) [BooleanAlgebra B] : T2Space (StoneSpectrum B) where
  t2 p q hpq := by
    have ⟨U, hU⟩ : ∃ U : B, p U ≠ q U := by
      by_contra h; push Not at h; exact hpq (BoundedLatticeHom.ext h)
    cases hp : p U <;> cases hq : q U
    · exact absurd (hp.trans hq.symm) hU
    · exact ⟨stoneBasic Uᶜ, stoneBasic U, stoneBasic_isOpen Uᶜ, stoneBasic_isOpen U,
        by change p Uᶜ = true; rw [map_compl']; simp [hp], hq,
        by rw [← stoneBasic_compl]; exact disjoint_compl_left⟩
    · exact ⟨stoneBasic U, stoneBasic Uᶜ, stoneBasic_isOpen U, stoneBasic_isOpen Uᶜ,
        hp, by change q Uᶜ = true; rw [map_compl']; simp [hq],
        by rw [← stoneBasic_compl]; exact disjoint_compl_right⟩
    · exact absurd (hp.trans hq.symm) hU

/-! ## Concrete evaluation, kernel, quotient injection, and density -/

/-- Concrete membership evaluation.  Deciding membership is the explicitly
classical concrete-evaluation layer. -/
noncomputable def stoneEvaluation {X : Type uX} (B : ConcreteGuardAlgebra X) (x : X) :
    StoneSpectrum B := by
  classical
  exact {
    toFun := fun U => if x ∈ (U : Set X) then true else false
    map_bot' := by simp
    map_top' := by simp
    map_sup' := fun U V => by by_cases hU : x ∈ (U : Set X) <;> by_cases hV : x ∈ (V : Set X) <;> simp [hU, hV]
    map_inf' := fun U V => by by_cases hU : x ∈ (U : Set X) <;> by_cases hV : x ∈ (V : Set X) <;> simp [hU, hV] }

@[simp] theorem stoneEvaluation_apply_true_iff {X : Type uX} (B : ConcreteGuardAlgebra X)
    (x : X) (U : B) :
    stoneEvaluation B x U = true ↔ x ∈ (U : Set X) := by
  classical
  simp [stoneEvaluation]

@[simp] theorem stoneEvaluation_mem_basic {X : Type uX} (B : ConcreteGuardAlgebra X)
    (x : X) (U : B) :
    stoneEvaluation B x ∈ stoneBasic U ↔ x ∈ (U : Set X) :=
  stoneEvaluation_apply_true_iff B x U

/-- Guard equivalence is exactly the kernel of concrete Stone evaluation. -/
theorem stoneEvaluation_eq_iff_guardRel {X : Type uX} (B : ConcreteGuardAlgebra X) (x y : X) :
    stoneEvaluation B x = stoneEvaluation B y ↔ GuardRel B x y :=
  ⟨fun h U => by rw [← stoneEvaluation_apply_true_iff B x U, h, stoneEvaluation_apply_true_iff],
   fun h => BoundedLatticeHom.ext fun U => Bool.eq_iff_iff.2 (by simpa using h U)⟩

/-- Effective guard quotient injection into the Stone spectrum. -/
def guardQuotientStoneEmbedding {X : Type uX} (B : ConcreteGuardAlgebra X) :
    GuardQuotient B ↪ StoneSpectrum B where
  toFun := Quotient.lift (stoneEvaluation B)
    (fun _ _ h => (stoneEvaluation_eq_iff_guardRel B _ _).2 h)
  inj' := fun q r h => by
    induction q using Quotient.inductionOn with
    | _ x => induction r using Quotient.inductionOn with
      | _ y => exact Quotient.sound ((stoneEvaluation_eq_iff_guardRel B x y).1 h)

@[simp] theorem guardQuotientStoneEmbedding_mk {X : Type uX} (B : ConcreteGuardAlgebra X) (x : X) :
    guardQuotientStoneEmbedding B (guardQuotientMap B x) = stoneEvaluation B x := rfl

/-- A Stone point taking a concrete guard to true certifies that the actual
guard subset is nonempty. -/
theorem guard_nonempty_of_stone_true {X : Type uX} (B : ConcreteGuardAlgebra X)
    (p : StoneSpectrum B) (U : B) (hp : p U = true) :
    (U : Set X).Nonempty := by
  classical
  by_contra hE
  have hU : U = ⊥ := Subtype.ext (not_nonempty_iff_eq_empty.mp hE)
  subst hU; simp at hp






/-! ## Finite selected covers and exact Boolean masks -/

/-- A finite selected chart family covers every carrier point.  Finiteness is
carried by the `Fintype` instance on the chart index, not by the carrier. -/
def GuardCover
    {K : Type uK}
    {ι : Type uι}
    [Fintype ι]
    (B : ConcreteGuardAlgebra K)
    (chart : ι → B) : Prop :=
  ∀ x : K, ∃ i : ι, x ∈ ((chart i : B) : Set K)

/-- Pointwise coverage is exactly equality of the finite chart join with
top. -/
theorem guardCover_iff_finset_sup_eq_top
    {K : Type uK}
    {ι : Type uι}
    [Fintype ι]
    (B : ConcreteGuardAlgebra K)
    (chart : ι → B) :
    GuardCover B chart ↔ Finset.univ.sup chart = ⊤ := by
  constructor
  · intro cover
    apply le_antisymm le_top
    intro x _
    obtain ⟨i, hxi⟩ := cover x
    exact
      (mem_finset_sup_guard B Finset.univ chart x).2
        ⟨i, Finset.mem_univ i, hxi⟩
  · intro joined x
    have hx :
        x ∈ (((Finset.univ.sup chart : B)) : Set K) := by
      rw [joined]
      simp
    obtain ⟨i, _, hxi⟩ :=
      (mem_finset_sup_guard B Finset.univ chart x).1 hx
    exact ⟨i, hxi⟩

/-- An exact action of Boolean guards by pointwise masks.  Only the on-guard
and off-guard equations are needed for atom patching. -/
structure BooleanMaskAction
    {K : Type uK}
    (B : ConcreteGuardAlgebra K)
    (M : Type uM)
    [Zero M] where
  mask : B → (K → M) → (K → M)
  on_guard :
    ∀ (U : B) (f : K → M) (x : K),
      x ∈ (U : Set K) → mask U f x = f x
  off_guard :
    ∀ (U : B) (f : K → M) (x : K),
      x ∉ (U : Set K) → mask U f x = 0

/-- Closure of an additive function class under every selected Boolean
mask. -/
def MaskStable
    {K : Type uK}
    {B : ConcreteGuardAlgebra K}
    {M : Type uM}
    [AddCommMonoid M]
    (A : BooleanMaskAction B M)
    (C : AddSubmonoid (K → M)) : Prop :=
  ∀ (U : B) (f : K → M), f ∈ C → A.mask U f ∈ C

/-- Local admitted extension of `f` from every selected chart. -/
def LocallyExtendable
    {K : Type uK}
    {ι : Type uι}
    {B : ConcreteGuardAlgebra K}
    {M : Type uM}
    [AddCommMonoid M]
    (C : AddSubmonoid (K → M))
    (chart : ι → B)
    (f : K → M) : Prop :=
  ∀ i : ι,
    ∃ g : K → M,
      g ∈ C ∧ Set.EqOn g f (chart i : Set K)

/-! ## Canonical class-cell partition -/

/-- Every point lies in its canonical Unit 8 class cell. -/
theorem mem_own_classCell
    {K : Type uK}
    (B : ConcreteGuardAlgebra K)
    [Finite B]
    (x : K) :
    x ∈ (classCell B (guardQuotientMap B x) : Set K) :=
  (mem_classCell_iff B (guardQuotientMap B x) x).2 rfl

/-- Every cell in the canonical partition is a genuine Boolean atom. -/
theorem classCell_is_partition_atom
    {K : Type uK}
    (B : ConcreteGuardAlgebra K)
    [Finite B]
    (q : GuardQuotient B) :
    IsAtom (classCell B q) :=
  classCell_isAtom B q

/-- A point belongs to at most one canonical class cell. -/
theorem classCell_membership_unique
    {K : Type uK}
    (B : ConcreteGuardAlgebra K)
    [Finite B]
    {x : K}
    {q r : GuardQuotient B}
    (hxq : x ∈ (classCell B q : Set K))
    (hxr : x ∈ (classCell B r : Set K)) :
    q = r :=
  ((mem_classCell_iff B q x).1 hxq).symm.trans
    ((mem_classCell_iff B r x).1 hxr)

/-- Distinct canonical class cells are disjoint. -/
theorem classCell_disjoint
    {K : Type uK}
    (B : ConcreteGuardAlgebra K)
    [Finite B]
    {q r : GuardQuotient B}
    (hqr : q ≠ r) :
    Disjoint (classCell B q) (classCell B r) := by
  rw [disjoint_iff]
  apply le_antisymm
  · intro x hx
    exact
      (hqr
        (classCell_membership_unique B hx.1 hx.2)).elim
  · exact bot_le

/-- Every canonical class cell is wholly contained in some chart of a
pointwise cover.  The proof eliminates one existential point only inside the
proposition; it does not construct a quotient-representative selector. -/
theorem classCell_le_some_chart
    {K : Type uK}
    {ι : Type uι}
    [Fintype ι]
    (B : ConcreteGuardAlgebra K)
    [Finite B]
    (chart : ι → B)
    (cover : GuardCover B chart)
    (q : GuardQuotient B) :
    ∃ i : ι, classCell B q ≤ chart i := by
  obtain ⟨x, hxCell⟩ := classCell_nonempty B q
  obtain ⟨i, hxi⟩ := cover x
  refine ⟨i, ?_⟩
  intro y hyCell
  have hyClass :
      guardQuotientMap B y = q :=
    (mem_classCell_iff B q y).1 hyCell
  have hxClass :
      guardQuotientMap B x = q :=
    (mem_classCell_iff B q x).1 hxCell
  have profile : GuardRel B y x :=
    Quotient.exact (hyClass.trans hxClass.symm)
  exact (profile (chart i)).2 hxi

/-! ## Explicit finite atom patch data and deterministic reconstruction -/

/-- All choices needed by the finite atom sum, made explicit.

The index is a guard-quotient class, its patch is supported on the canonical
`classCell`, and its local extension comes from one chart containing that
whole cell. -/
structure AtomPatchData
    {K : Type uK}
    {ι : Type uι}
    [Fintype ι]
    (B : ConcreteGuardAlgebra K)
    [Finite B]
    {M : Type uM}
    [AddCommMonoid M]
    (C : AddSubmonoid (K → M))
    (chart : ι → B)
    (f : K → M) where
  selectedChart : GuardQuotient B → ι
  cell_le_chart :
    ∀ q : GuardQuotient B,
      classCell B q ≤ chart (selectedChart q)
  extension : GuardQuotient B → (K → M)
  extension_mem :
    ∀ q : GuardQuotient B, extension q ∈ C
  extension_agrees :
    ∀ q : GuardQuotient B,
      Set.EqOn (extension q) f
        (chart (selectedChart q) : Set K)

/-- Finite enumeration of the realized guard quotient, derived from Unit 8's
exact finite-algebra/finite-quotient theorem. -/
@[reducible] noncomputable def guardQuotientFintype
    {K : Type uK}
    (B : ConcreteGuardAlgebra K)
    [Finite B] :
    Fintype (GuardQuotient B) := by
  letI : Finite (GuardQuotient B) :=
    (finite_guardAlgebra_iff_guardQuotient B).1 inferInstance
  exact Fintype.ofFinite _

/-- The explicit finite sum over canonical class cells. -/
noncomputable def AtomPatchData.patchSum
    {K : Type uK}
    {ι : Type uι}
    [Fintype ι]
    {B : ConcreteGuardAlgebra K}
    [Finite B]
    {M : Type uM}
    [AddCommMonoid M]
    {C : AddSubmonoid (K → M)}
    {chart : ι → B}
    {f : K → M}
    (A : BooleanMaskAction B M)
    (D : AtomPatchData B C chart f) :
    K → M := by
  letI := guardQuotientFintype B
  exact
    ∑ q : GuardQuotient B,
      A.mask (classCell B q) (D.extension q)

/-- Mask stability puts the entire explicit finite atom sum in the admitted
class. -/
theorem AtomPatchData.patchSum_mem
    {K : Type uK}
    {ι : Type uι}
    [Fintype ι]
    {B : ConcreteGuardAlgebra K}
    [Finite B]
    {M : Type uM}
    [AddCommMonoid M]
    {C : AddSubmonoid (K → M)}
    {chart : ι → B}
    {f : K → M}
    (A : BooleanMaskAction B M)
    (stable : MaskStable A C)
    (D : AtomPatchData B C chart f) :
    D.patchSum A ∈ C := by
  classical
  letI := guardQuotientFintype B
  change
    (∑ q : GuardQuotient B,
      A.mask (classCell B q) (D.extension q)) ∈ C
  exact
    C.sum_mem fun q _ =>
      stable (classCell B q) (D.extension q)
        (D.extension_mem q)

/-- The explicit finite atom sum reconstructs the target function
pointwise. -/
theorem AtomPatchData.patchSum_eq
    {K : Type uK}
    {ι : Type uι}
    [Fintype ι]
    {B : ConcreteGuardAlgebra K}
    [Finite B]
    {M : Type uM}
    [AddCommMonoid M]
    {C : AddSubmonoid (K → M)}
    {chart : ι → B}
    {f : K → M}
    (A : BooleanMaskAction B M)
    (D : AtomPatchData B C chart f) :
    D.patchSum A = f := by
  classical
  letI := guardQuotientFintype B
  funext x
  change
    (∑ q : GuardQuotient B,
      A.mask (classCell B q) (D.extension q)) x = f x
  rw [Finset.sum_apply]
  let qx : GuardQuotient B := guardQuotientMap B x
  rw [Finset.sum_eq_single qx]
  · have hxCell :
        x ∈ (classCell B qx : Set K) :=
      mem_own_classCell B x
    rw [A.on_guard (classCell B qx) (D.extension qx) x hxCell]
    exact
      D.extension_agrees qx
        (D.cell_le_chart qx hxCell)
  · intro q _ hq
    apply A.off_guard
    intro hxq
    have equality :
        qx = q :=
      (mem_classCell_iff B q x).1 hxq
    exact hq equality.symm
  · simp

/-- A finite chart cover plus local admitted extensions supplies explicit
atom patch data.  This is the sole witness-selection layer of the generic
equalizer theorem. -/
theorem exists_atomPatchData
    {K : Type uK}
    {ι : Type uι}
    [Fintype ι]
    (B : ConcreteGuardAlgebra K)
    [Finite B]
    {M : Type uM}
    [AddCommMonoid M]
    (C : AddSubmonoid (K → M))
    (chart : ι → B)
    (cover : GuardCover B chart)
    (f : K → M)
    (hLocal : LocallyExtendable C chart f) :
    Nonempty (AtomPatchData B C chart f) := by
  classical
  let selectedChart : GuardQuotient B → ι :=
    fun q => Classical.choose
      (classCell_le_some_chart B chart cover q)
  have selectedChart_spec :
      ∀ q : GuardQuotient B,
        classCell B q ≤ chart (selectedChart q) :=
    fun q => Classical.choose_spec
      (classCell_le_some_chart B chart cover q)
  let selectedExtension : GuardQuotient B → (K → M) :=
    fun q => Classical.choose (hLocal (selectedChart q))
  have selectedExtension_spec :
      ∀ q : GuardQuotient B,
        selectedExtension q ∈ C ∧
          Set.EqOn (selectedExtension q) f
            (chart (selectedChart q) : Set K) :=
    fun q => Classical.choose_spec (hLocal (selectedChart q))
  exact
    ⟨{
      selectedChart := selectedChart
      cell_le_chart := selectedChart_spec
      extension := selectedExtension
      extension_mem := fun q => (selectedExtension_spec q).1
      extension_agrees := fun q => (selectedExtension_spec q).2
    }⟩

/-! ## Exact membership equalizer and uniqueness -/

/-- Membership in a mask-stable additive function class is equivalent to
admitting a class member extending the function on every selected chart. -/
theorem mem_iff_locallyExtendable
    {K : Type uK}
    {ι : Type uι}
    [Fintype ι]
    (B : ConcreteGuardAlgebra K)
    [Finite B]
    {M : Type uM}
    [AddCommMonoid M]
    (A : BooleanMaskAction B M)
    (C : AddSubmonoid (K → M))
    (stable : MaskStable A C)
    (chart : ι → B)
    (cover : GuardCover B chart)
    (f : K → M) :
    f ∈ C ↔ LocallyExtendable C chart f := by
  constructor
  · intro hf i
    exact ⟨f, hf, fun _ _ => rfl⟩
  · intro hLocal
    obtain ⟨D⟩ :=
      exists_atomPatchData B C chart cover f hLocal
    have sum_mem : D.patchSum A ∈ C :=
      D.patchSum_mem A stable
    rw [D.patchSum_eq A] at sum_mem
    exact sum_mem

/-- Compatible restrictions on a covering chart family determine at most one
global function. -/
theorem eq_of_eqOn_cover
    {K : Type uK}
    {ι : Type uι}
    [Fintype ι]
    (B : ConcreteGuardAlgebra K)
    (chart : ι → B)
    (cover : GuardCover B chart)
    {M : Type uM}
    {f g : K → M}
    (localEquality :
      ∀ i : ι, Set.EqOn f g (chart i : Set K)) :
    f = g := by
  funext x
  obtain ⟨i, hxi⟩ := cover x
  exact localEquality i hxi

/-- The admitted global extension furnished by the equalizer theorem is
unique once its restrictions are fixed. -/
theorem unique_global_of_local_restrictions
    {K : Type uK}
    {ι : Type uι}
    [Fintype ι]
    (B : ConcreteGuardAlgebra K)
    (chart : ι → B)
    (cover : GuardCover B chart)
    {M : Type uM}
    (localValue : ι → K → M)
    (f g : K → M)
    (hf :
      ∀ i : ι, Set.EqOn f (localValue i) (chart i : Set K))
    (hg :
      ∀ i : ι, Set.EqOn g (localValue i) (chart i : Set K)) :
    f = g := by
  apply eq_of_eqOn_cover B chart cover
  intro i x hxi
  exact (hf i hxi).trans (hg i hxi).symm

/-! ## Honest Subalgebra and Submodule bridges -/

/-- Exact finite atom patching for a selected function subalgebra.  Boolean
mask stability is an explicit hypothesis; it is not inferred from algebra
closure alone. -/
theorem subalgebra_mem_iff_locallyExtendable
    {K : Type uK}
    {ι : Type uι}
    [Fintype ι]
    (B : ConcreteGuardAlgebra K)
    [Finite B]
    {R : Type uR}
    [CommSemiring R]
    (A : BooleanMaskAction B R)
    (S : Subalgebra R (K → R))
    (stable :
      ∀ (U : B) (f : K → R),
        f ∈ S → A.mask U f ∈ S)
    (chart : ι → B)
    (cover : GuardCover B chart)
    (f : K → R) :
    f ∈ S ↔
      ∀ i : ι,
        ∃ g : K → R,
          g ∈ S ∧ Set.EqOn g f (chart i : Set K) := by
  exact
    mem_iff_locallyExtendable B A
      S.toSubsemiring.toAddSubmonoid
      stable chart cover f

/-- Exact finite atom patching for a selected function submodule.  Boolean
mask stability is an explicit hypothesis; module closure under constant
scalars alone does not supply it. -/
theorem submodule_mem_iff_locallyExtendable
    {K : Type uK}
    {ι : Type uι}
    [Fintype ι]
    (B : ConcreteGuardAlgebra K)
    [Finite B]
    {R : Type uR}
    {M : Type uM}
    [Semiring R]
    [AddCommMonoid M]
    [Module R M]
    (A : BooleanMaskAction B M)
    (N : Submodule R (K → M))
    (stable :
      ∀ (U : B) (f : K → M),
        f ∈ N → A.mask U f ∈ N)
    (chart : ι → B)
    (cover : GuardCover B chart)
    (f : K → M) :
    f ∈ N ↔
      ∀ i : ι,
        ∃ g : K → M,
          g ∈ N ∧ Set.EqOn g f (chart i : Set K) := by
  exact
    mem_iff_locallyExtendable B A N.toAddSubmonoid
      stable chart cover f

/-!
## Trust and scope note

The deterministic reconstruction from explicit `AtomPatchData` uses only
finite sums, Unit 8 class-cell exactness, and the supplied mask equations.
`Classical.choice` enters the public existential equalizer through finite
enumeration and the construction of `AtomPatchData`: one covering chart and
one admitted local extension are selected for each finite guard class.  No
map `GuardQuotient B → K`, quotient section, or representative selector is
defined.

The checked declaration surface has exactly the standard axioms
`propext`, `Classical.choice`, and `Quot.sound` (or a subset).  Choice is
inherited from Unit 8's finite class-cell enumeration and the finite witness
selection just described; it is never used to choose quotient
representatives.

No statement here promotes the additive equalizer to a complete packet,
frame, locale, operation-closure, path, receipt, or coherence theorem.
-/

end BooleanGuardStoneCore


/-! ### 0.5 Hollow-Cycle Nerve & Annular Charts -/

section HollowCycleCore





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

end CycleNerveH1

end HollowCycleCore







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


/-! ## Part I: Convex-Cover Leray Nerve Completeness -/


/-! ### I.1 Leray `π₀ / H₀` Bijection and Certified Ball-Cover Equivalence -/





section LerayPi0Bijection

/-- Overlap-graph adjacency on a family of sets `B : I → Set X`: `i ~ j` iff `B i ∩ B j ≠ ∅`. -/
def CoverAdj {X I : Type*} (B : I → Set X) (i j : I) : Prop :=
  (B i ∩ B j).Nonempty

/-- Connected-component equivalence relation of the cover overlap graph. -/
def CoverRel {X I : Type*} (B : I → Set X) : I → I → Prop :=
  Relation.ReflTransGen (CoverAdj B)

/-- Total union covered by the family `B : I → Set X`. -/
def coverUnion {X I : Type*} (B : I → Set X) : Set X :=
  ⋃ i : I, B i

/-- Path-connectedness equivalence relation on the subtype `{x : X // x ∈ U}`. -/
def PathRel {X : Type*} [TopologicalSpace X] (U : Set X)
    (p q : {x : X // x ∈ U}) : Prop :=
  JoinedIn U p.1 q.1

theorem coverAdj_symm {X I : Type*} {B : I → Set X} {i j : I}
    (h : CoverAdj B i j) : CoverAdj B j i := by
  unfold CoverAdj at h ⊢; rwa [Set.inter_comm]

theorem coverRel_symm {X I : Type*} {B : I → Set X} {i j : I}
    (h : CoverRel B i j) : CoverRel B j i := by
  induction h with
  | refl => exact Relation.ReflTransGen.refl
  | tail _ hab ih => exact Relation.ReflTransGen.head (coverAdj_symm hab) ih

theorem coverRel_equivalence {X I : Type*} (B : I → Set X) :
    Equivalence (CoverRel B) :=
  ⟨fun _ => Relation.ReflTransGen.refl, fun h => coverRel_symm h, fun h1 h2 => h1.trans h2⟩

theorem pathRel_equivalence {X : Type*} [TopologicalSpace X] (U : Set X) :
    Equivalence (PathRel U) :=
  ⟨fun p => JoinedIn.refl p.2, fun h => h.symm, fun h1 h2 => h1.trans h2⟩

/-- **Soundness (`CoverRel → JoinedIn`):**
For any family `B : I → Set X` of path-connected sets, any overlap-graph walk `CoverRel B i j`
certifies a continuous path `JoinedIn (coverUnion B) x y` between any `x ∈ B i` and `y ∈ B j`. -/
theorem coverRel_sound_joinedIn {X I : Type*} [TopologicalSpace X]
    {B : I → Set X} (hpc : ∀ k : I, IsPathConnected (B k))
    {i j : I} (hrel : CoverRel B i j) :
    ∀ {x y : X}, x ∈ B i → y ∈ B j → JoinedIn (coverUnion B) x y := by
  induction hrel with
  | refl => intro x y hx hy; exact ((hpc i).joinedIn x hx y hy).mono (Set.subset_iUnion B i)
  | @tail b c _ hab ih =>
    intro x y hx hy; rcases hab with ⟨p, hpb, hpc'⟩
    exact (ih hx hpb).trans (((hpc c).joinedIn p hpc' y hy).mono (Set.subset_iUnion B c))

/-- Shared `IsClopen` pullback core powering both closed-cover and open-cover completeness. -/
private lemma cover_completeness_core {X I : Type*} [TopologicalSpace X]
    (B : I → Set X) {i j : I} {x y : X} (hx : x ∈ B i) (hy : y ∈ B j)
    (hjoin : JoinedIn (coverUnion B) x y)
    (hsep : let C : Set I := {k : I | CoverRel B i k}
      (IsClosed (⋃ k ∈ C, B k) ∧ IsClosed (⋃ k ∈ Cᶜ, B k)) ∨
      (IsOpen (⋃ k ∈ C, B k) ∧ IsOpen (⋃ k ∈ Cᶜ, B k))) :
    CoverRel B i j := by
  rcases hjoin with ⟨γ, hγ⟩
  let C : Set I := {k : I | CoverRel B i k}
  let U_C : Set X := ⋃ k ∈ C, B k
  let U_rest : Set X := ⋃ k ∈ Cᶜ, B k
  have hdisj : Disjoint U_C U_rest := Set.disjoint_left.mpr fun z hzC hzR => by
    simp only [U_C, U_rest, Set.mem_iUnion, exists_prop] at hzC hzR
    rcases hzC with ⟨k₁, hk₁, hzk₁⟩; rcases hzR with ⟨k₂, hk₂, hzk₂⟩
    exact hk₂ (Relation.ReflTransGen.tail hk₁ ⟨z, hzk₁, hzk₂⟩)
  let A : Set unitInterval := γ ⁻¹' U_C
  let A' : Set unitInterval := γ ⁻¹' U_rest
  have hA_compl : Aᶜ = A' := by
    ext t; simp only [Set.mem_compl_iff, Set.mem_preimage, A, A']
    refine ⟨fun hnot => ?_, fun hrest hC => Set.disjoint_left.mp hdisj hC hrest⟩
    rcases Set.mem_iUnion.mp (hγ t) with ⟨k, hkt⟩
    by_cases hk : k ∈ C
    · exact absurd (Set.mem_biUnion hk hkt) hnot
    · exact Set.mem_biUnion hk hkt
  have hA_eq : A = A'ᶜ := by rw [← hA_compl, compl_compl]
  have hA_clopen : IsClopen A := by
    rcases hsep with ⟨hc1, hc2⟩ | ⟨ho1, ho2⟩
    · exact ⟨hc1.preimage γ.continuous, hA_eq ▸ (hc2.preimage γ.continuous).isOpen_compl⟩
    · exact ⟨hA_eq ▸ (ho2.preimage γ.continuous).isClosed_compl, ho1.preimage γ.continuous⟩
  have h0_mem : (0 : unitInterval) ∈ A := by
    show γ 0 ∈ U_C; rw [γ.source]
    exact Set.mem_biUnion (Relation.ReflTransGen.refl : CoverRel B i i) hx
  have h1_mem : (1 : unitInterval) ∈ A := by rw [hA_clopen.eq_univ ⟨0, h0_mem⟩]; trivial
  have hy_mem : y ∈ U_C := by have h1' : γ 1 ∈ U_C := h1_mem; rwa [γ.target] at h1'
  simp only [U_C, Set.mem_iUnion, exists_prop] at hy_mem
  rcases hy_mem with ⟨k, hkC, hyk⟩
  exact Relation.ReflTransGen.tail hkC ⟨y, hyk, hy⟩

/-- **Leray `π₀` Completeness for Finite Closed Covers (Zero-Lebesgue-Number `IsClopen` Proof):**
For any finite family `B : I → Set X` of closed sets, if `x ∈ B i` and `y ∈ B j` are joined by a
continuous path inside `⋃ k, B k`, then `CoverRel B i j` holds. -/
theorem closed_cover_completeness {X I : Type*} [TopologicalSpace X] [Fintype I]
    (B : I → Set X) (hclosed : ∀ k : I, IsClosed (B k))
    {i j : I} {x y : X} (hx : x ∈ B i) (hy : y ∈ B j)
    (hjoin : JoinedIn (coverUnion B) x y) :
    CoverRel B i j :=
  cover_completeness_core B hx hy hjoin (Or.inl
    ⟨(Set.toFinite _).isClosed_biUnion fun k _ => hclosed k,
     (Set.toFinite _).isClosed_biUnion fun k _ => hclosed k⟩)

/-- **Leray `π₀` Completeness for Arbitrary Open Covers:**
For any family `B : I → Set X` of open sets, if `x ∈ B i` and `y ∈ B j` are joined by a continuous
path inside `⋃ k, B k`, then `CoverRel B i j` holds. -/
theorem open_cover_completeness {X I : Type*} [TopologicalSpace X]
    (B : I → Set X) (hopen : ∀ k : I, IsOpen (B k))
    {i j : I} {x y : X} (hx : x ∈ B i) (hy : y ∈ B j)
    (hjoin : JoinedIn (coverUnion B) x y) :
    CoverRel B i j :=
  cover_completeness_core B hx hy hjoin (Or.inr
    ⟨isOpen_biUnion fun k _ => hopen k, isOpen_biUnion fun k _ => hopen k⟩)

/-- Exact `iff` between `JoinedIn (⋃ B)` and `CoverRel B` for finite closed path-connected covers. -/
theorem closed_cover_joinedIn_iff_coverRel {X I : Type*} [TopologicalSpace X] [Fintype I]
    (B : I → Set X) (hclosed : ∀ k : I, IsClosed (B k)) (hpc : ∀ k : I, IsPathConnected (B k))
    {i j : I} {x y : X} (hx : x ∈ B i) (hy : y ∈ B j) :
    JoinedIn (coverUnion B) x y ↔ CoverRel B i j :=
  ⟨closed_cover_completeness B hclosed hx hy, fun h => coverRel_sound_joinedIn hpc h hx hy⟩

/-- Exact `iff` between `JoinedIn (⋃ B)` and `CoverRel B` for arbitrary open path-connected covers. -/
theorem open_cover_joinedIn_iff_coverRel {X I : Type*} [TopologicalSpace X]
    (B : I → Set X) (hopen : ∀ k : I, IsOpen (B k)) (hpc : ∀ k : I, IsPathConnected (B k))
    {i j : I} {x y : X} (hx : x ∈ B i) (hy : y ∈ B j) :
    JoinedIn (coverUnion B) x y ↔ CoverRel B i j :=
  ⟨open_cover_completeness B hopen hx hy, fun h => coverRel_sound_joinedIn hpc h hx hy⟩

/-- **Exact Leray `π₀ / H₀` Bijection (`Quot (CoverRel B) ≃ Quot (PathRel (⋃ B))`):**
Constructs the canonical explicit 1-to-1 `Equiv` between connected components of the overlap graph
and continuous path components of `⋃ i, B i`. -/
noncomputable def cover_components_equiv_pathComponents {X I : Type*} [TopologicalSpace X]
    (B : I → Set X)
    (hne : ∀ i : I, (B i).Nonempty)
    (hpc : ∀ i : I, IsPathConnected (B i))
    (hcomp : ∀ {i j : I} {x y : X}, x ∈ B i → y ∈ B j →
      JoinedIn (coverUnion B) x y → CoverRel B i j) :
    Quot (CoverRel B) ≃ Quot (PathRel (coverUnion B)) where
  toFun := Quot.lift
    (fun i => Quot.mk (PathRel (coverUnion B))
      ⟨(hne i).choose, Set.mem_iUnion.mpr ⟨i, (hne i).choose_spec⟩⟩)
    (fun i j hij => Quot.sound
      (coverRel_sound_joinedIn hpc hij (hne i).choose_spec (hne j).choose_spec))
  invFun := Quot.lift
    (fun p => Quot.mk (CoverRel B) (Set.mem_iUnion.mp p.2).choose)
    (fun p q hpq => Quot.sound (hcomp (Set.mem_iUnion.mp p.2).choose_spec
      (Set.mem_iUnion.mp q.2).choose_spec hpq))
  left_inv := fun q => Quot.inductionOn q fun i =>
    Quot.sound (Relation.ReflTransGen.single ⟨(hne i).choose,
      (Set.mem_iUnion.mp (Set.mem_iUnion.mpr ⟨i, (hne i).choose_spec⟩)).choose_spec,
      (hne i).choose_spec⟩)
  right_inv := fun q => Quot.inductionOn q fun p =>
    let i := (Set.mem_iUnion.mp p.2).choose
    Quot.sound (((hpc i).joinedIn (hne i).choose (hne i).choose_spec p.1
      (Set.mem_iUnion.mp p.2).choose_spec).mono (Set.subset_iUnion B i))

/-- **Leray `π₀` Bijection for Finite Closed Path-Connected Covers.** -/
noncomputable def closed_cover_components_equiv_pathComponents {X I : Type*} [TopologicalSpace X]
    [Fintype I] (B : I → Set X)
    (hne : ∀ i : I, (B i).Nonempty)
    (hclosed : ∀ i : I, IsClosed (B i))
    (hpc : ∀ i : I, IsPathConnected (B i)) :
    Quot (CoverRel B) ≃ Quot (PathRel (coverUnion B)) :=
  cover_components_equiv_pathComponents B hne hpc
    (fun hx hy hj => closed_cover_completeness B hclosed hx hy hj)

/-- **Leray `π₀` Bijection for Arbitrary Open Path-Connected Covers.** -/
noncomputable def open_cover_components_equiv_pathComponents {X I : Type*} [TopologicalSpace X]
    (B : I → Set X)
    (hne : ∀ i : I, (B i).Nonempty)
    (hopen : ∀ i : I, IsOpen (B i))
    (hpc : ∀ i : I, IsPathConnected (B i)) :
    Quot (CoverRel B) ≃ Quot (PathRel (coverUnion B)) :=
  cover_components_equiv_pathComponents B hne hpc
    (fun hx hy hj => open_cover_completeness B hopen hx hy hj)

/-- **Exact Leray `π₀` Bijection for Finite Closed-Ball Covers in Any Real Normed Space `E`.** -/
noncomputable def closedBall_cover_components_equiv_pathComponents
    {E I : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [Fintype I]
    (c : I → E) (r : I → ℝ) (hr : ∀ i : I, 0 ≤ r i) :
    Quot (CoverRel (fun i => Metric.closedBall (c i) (r i))) ≃
      Quot (PathRel (coverUnion (fun i => Metric.closedBall (c i) (r i)))) :=
  closed_cover_components_equiv_pathComponents (fun i => Metric.closedBall (c i) (r i))
    (fun i => ⟨c i, Metric.mem_closedBall_self (hr i)⟩) (fun _ => Metric.isClosed_closedBall)
    (fun i => (convex_closedBall (c i) (r i)).isPathConnected ⟨c i, Metric.mem_closedBall_self (hr i)⟩)

/-- **Exact Leray `π₀` Bijection for Arbitrary Open-Ball Covers in Any Real Normed Space `E`.** -/
noncomputable def openBall_cover_components_equiv_pathComponents
    {E I : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    (c : I → E) (r : I → ℝ) (hr : ∀ i : I, 0 < r i) :
    Quot (CoverRel (fun i => Metric.ball (c i) (r i))) ≃
      Quot (PathRel (coverUnion (fun i => Metric.ball (c i) (r i)))) :=
  open_cover_components_equiv_pathComponents (fun i => Metric.ball (c i) (r i))
    (fun i => ⟨c i, Metric.mem_ball_self (hr i)⟩) (fun _ => Metric.isOpen_ball)
    (fun i => (convex_ball (c i) (r i)).isPathConnected ⟨c i, Metric.mem_ball_self (hr i)⟩)

private lemma certified_label_union_eq
    {E Y I : Type*} [NormedAddCommGroup E] [DecidableEq Y]
    {D : E → Y} {K : Set E} {S : Finset I} {C : BallCover E Y I} (y : Y)
    (hcert : IsCertifiedCover D K S C)
    (hsub : ∀ k ∈ S, Metric.closedBall (C.center k) (C.radius k) ⊆ K) :
    coverUnion (fun k : {k : I // k ∈ S.filter (fun m => C.label m = y)} =>
      Metric.closedBall (C.center k.1) (C.radius k.1)) = DecisionCell D y ∩ K := by
  ext z
  simp only [coverUnion, Set.mem_iUnion, Set.mem_inter_iff, DecisionCell, Set.mem_setOf_eq]
  constructor
  · rintro ⟨⟨k, hk⟩, hzk⟩
    rw [Finset.mem_filter] at hk
    exact ⟨(hcert.2 k hk.1 hzk).trans hk.2, hsub k hk.1 hzk⟩
  · rintro ⟨hDz, hzK⟩
    rcases zero_missed_island_of_finite_cover hcert z hzK with ⟨k, hkS, hzk, hDk⟩
    exact ⟨⟨k, Finset.mem_filter.mpr ⟨hkS, hDk.symm.trans hDz⟩⟩, hzk⟩

/-- **Exact `CertifiedCoverNerve` × `DecisionTopologyNerve` Completeness (`CoverWalk ↔ JoinedIn`):**
For any finite certified ball cover `IsCertifiedCover D K S C` whose balls lie in `K`, two points
`x ∈ B_i`, `y ∈ B_j` (`i, j ∈ S`) are connected by a finite overlap-graph walk `CoverWalk C S i j`
if and only if `C.label i = C.label j` and they are joined by a continuous path inside
`DecisionCell D (C.label i) ∩ K`. -/
theorem certified_ballCover_coverWalk_iff_joinedIn
    {E Y I : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [DecidableEq Y]
    {D : E → Y} {K : Set E} {S : Finset I} {C : BallCover E Y I}
    (hcert : IsCertifiedCover D K S C)
    (hsub : ∀ k ∈ S, Metric.closedBall (C.center k) (C.radius k) ⊆ K)
    {i j : I} (hi : i ∈ S) (hj : j ∈ S)
    {x y : E} (hx : x ∈ Metric.closedBall (C.center i) (C.radius i))
    (hy : y ∈ Metric.closedBall (C.center j) (C.radius j)) :
    CoverWalk C S i j ↔ JoinedIn (DecisionCell D (C.label i) ∩ K) x y ∧ C.label i = C.label j := by
  let Sy : Finset I := S.filter (fun k => C.label k = C.label i)
  let By : {k : I // k ∈ Sy} → Set E := fun k => Metric.closedBall (C.center k.1) (C.radius k.1)
  have hU_eq : coverUnion By = DecisionCell D (C.label i) ∩ K :=
    certified_label_union_eq (C.label i) hcert hsub
  refine ⟨fun hwalk => ⟨(certified_path_connected_in_cover_union hcert.2 hwalk hx hy).mono ?_,
      coverWalk_label_eq hwalk⟩, fun ⟨hjoin, hlab⟩ => ?_⟩
  · rintro z ⟨hDz, hzU⟩
    simp only [Set.mem_iUnion, exists_prop] at hzU
    rcases hzU with ⟨k, hk, hzk⟩; exact ⟨hDz, hsub k hk hzk⟩
  · rw [← hU_eq] at hjoin
    have hrel : CoverRel By ⟨i, Finset.mem_filter.mpr ⟨hi, rfl⟩⟩
        ⟨j, Finset.mem_filter.mpr ⟨hj, hlab.symm⟩⟩ :=
      closed_cover_completeness By (fun _ => Metric.isClosed_closedBall) hx hy hjoin
    have hlift : ∀ {a b : {k : I // k ∈ Sy}}, CoverRel By a b → CoverWalk C S a.1 b.1 := by
      intro a b h; induction h with
      | refl => exact CoverWalk.refl (Finset.mem_filter.mp a.2).1
      | @tail u v _ huv ih =>
        have hu := Finset.mem_filter.mp u.2; have hv := Finset.mem_filter.mp v.2
        exact coverWalk_trans ih (CoverWalk.step ⟨hu.1, hv.1, hu.2.trans hv.2.symm, huv⟩ (CoverWalk.refl hv.1))
    exact hlift hrel

/-- **Exact `π₀` Bijection Between Certified `y`-Ball Overlap Components and True Path Components
of `DecisionCell D y ∩ K`.** -/
noncomputable def certified_cover_decisionCell_pi0_equiv
    {E Y I : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [DecidableEq Y]
    {D : E → Y} {K : Set E} {S : Finset I} {C : BallCover E Y I} (y : Y)
    (hcert : IsCertifiedCover D K S C)
    (hsub : ∀ k ∈ S, Metric.closedBall (C.center k) (C.radius k) ⊆ K)
    (hr : ∀ k ∈ S, 0 ≤ C.radius k) :
    Quot (fun a b : {k : I // k ∈ S.filter (fun m => C.label m = y)} =>
        CoverWalk C S a.1 b.1) ≃
      Quot (PathRel (DecisionCell D y ∩ K)) := by
  let Sy : Finset I := S.filter (fun m => C.label m = y)
  let By : {k : I // k ∈ Sy} → Set E := fun k => Metric.closedBall (C.center k.1) (C.radius k.1)
  have hU_eq : coverUnion By = DecisionCell D y ∩ K := certified_label_union_eq y hcert hsub
  have hrel_iff : ∀ a b : {k : I // k ∈ Sy}, CoverWalk C S a.1 b.1 ↔ CoverRel By a b := fun a b => by
    have ha := Finset.mem_filter.mp a.2; have hb := Finset.mem_filter.mp b.2
    have hca : C.center a.1 ∈ By a := Metric.mem_closedBall_self (hr a.1 ha.1)
    have hcb : C.center b.1 ∈ By b := Metric.mem_closedBall_self (hr b.1 hb.1)
    have hcw := certified_ballCover_coverWalk_iff_joinedIn hcert hsub ha.1 hb.1 hca hcb
    rw [ha.2, hb.2, ← hU_eq] at hcw
    have hcr := closed_cover_joinedIn_iff_coverRel By (fun _ => Metric.isClosed_closedBall)
      (fun k => (convex_closedBall _ _).isPathConnected
        ⟨C.center k.1, Metric.mem_closedBall_self (hr k.1 (Finset.mem_filter.mp k.2).1)⟩) hca hcb
    exact ⟨fun hw => hcr.mp (hcw.mp hw).1, fun hr' => hcw.mpr ⟨hcr.mpr hr', rfl⟩⟩
  refine Equiv.trans
    { toFun := Quot.lift (Quot.mk (CoverRel By)) (fun _ _ h => Quot.sound ((hrel_iff _ _).mp h))
      invFun := Quot.lift (Quot.mk _) (fun _ _ h => Quot.sound ((hrel_iff _ _).mpr h))
      left_inv := fun q => Quot.inductionOn q fun _ => rfl
      right_inv := fun q => Quot.inductionOn q fun _ => rfl }
    ((closedBall_cover_components_equiv_pathComponents
      (fun k : {k : I // k ∈ Sy} => C.center k.1) (fun k : {k : I // k ∈ Sy} => C.radius k.1)
      (fun k => hr k.1 (Finset.mem_filter.mp k.2).1)).trans (Equiv.cast (by rw [hU_eq])))

/-- **Exact Path-Connectedness `iff` for Certified Ball Covers:**
`DecisionCell D y ∩ K` is path-connected if and only if the certified `y`-ball set `S_y` is
nonempty and every pair of `y`-balls in `S_y` is connected by a finite `CoverWalk C S i j`. -/
theorem certified_cover_decisionCell_isPathConnected_iff
    {E Y I : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [DecidableEq Y]
    {D : E → Y} {K : Set E} {S : Finset I} {C : BallCover E Y I} (y : Y)
    (hcert : IsCertifiedCover D K S C)
    (hsub : ∀ k ∈ S, Metric.closedBall (C.center k) (C.radius k) ⊆ K)
    (hr : ∀ k ∈ S, 0 ≤ C.radius k) :
    IsPathConnected (DecisionCell D y ∩ K) ↔
      (S.filter (fun m => C.label m = y)).Nonempty ∧
        ∀ i ∈ S.filter (fun m => C.label m = y),
          ∀ j ∈ S.filter (fun m => C.label m = y), CoverWalk C S i j := by
  constructor
  · rintro ⟨x₀, hx₀, hjoin⟩
    rcases zero_missed_island_of_finite_cover hcert x₀ hx₀.2 with ⟨i₀, hi₀, _, hlab₀⟩
    refine ⟨⟨i₀, Finset.mem_filter.mpr ⟨hi₀, hlab₀.symm.trans hx₀.1⟩⟩, fun i hi j hj => ?_⟩
    have hi' := Finset.mem_filter.mp hi; have hj' := Finset.mem_filter.mp hj
    have hci := Metric.mem_closedBall_self (x := C.center i) (hr i hi'.1)
    have hcj := Metric.mem_closedBall_self (x := C.center j) (hr j hj'.1)
    have hji : JoinedIn (DecisionCell D (C.label i) ∩ K) (C.center i) (C.center j) := by
      rw [hi'.2]
      exact (hjoin ⟨(hcert.2 i hi'.1 hci).trans hi'.2, hsub i hi'.1 hci⟩).symm.trans
        (hjoin ⟨(hcert.2 j hj'.1 hcj).trans hj'.2, hsub j hj'.1 hcj⟩)
    exact (certified_ballCover_coverWalk_iff_joinedIn hcert hsub hi'.1 hj'.1 hci hcj).mpr
      ⟨hji, hi'.2.trans hj'.2.symm⟩
  · rintro ⟨⟨i₀, hi₀⟩, hall⟩
    have hi₀' := Finset.mem_filter.mp hi₀
    have hc₀ := Metric.mem_closedBall_self (x := C.center i₀) (hr i₀ hi₀'.1)
    refine ⟨C.center i₀, ⟨(hcert.2 i₀ hi₀'.1 hc₀).trans hi₀'.2, hsub i₀ hi₀'.1 hc₀⟩, fun x hx => ?_⟩
    rcases zero_missed_island_of_finite_cover hcert x hx.2 with ⟨j, hjS, hxj, hlabj⟩
    have hj_in := (certified_ballCover_coverWalk_iff_joinedIn hcert hsub hi₀'.1 hjS hc₀ hxj).mp
      (hall i₀ hi₀ j (Finset.mem_filter.mpr ⟨hjS, hlabj.symm.trans hx.1⟩))
    rw [hi₀'.2] at hj_in; exact hj_in.1

end LerayPi0Bijection


/-! ### I.2 Triple-Overlap 2-Simplex Čech 1-Cocycles and Leray `H¹` Exactness -/





section LerayH1Exactness

variable {X I : Type*}

/-- Triple-overlap 2-simplex predicate on a cover `B : I → Set X`. -/
def TripleOverlap (B : I → Set X) (i j k : I) : Prop :=
  (B i ∩ B j ∩ B k).Nonempty

/-- Directed overlap edge subtype `{ (i, j) | B i ∩ B j ≠ ∅ }`. -/
abbrev OverlapEdge (B : I → Set X) :=
  { p : I × I // (B p.1 ∩ B p.2).Nonempty }

/-- Directed overlap nerve 1-skeleton wired directly to `overlapGraph`. -/
def nerveGraph (B : I → Set X) : DirGraph I (OverlapEdge B) :=
  overlapGraph (fun e => e.1.1) (fun e => e.1.2)

/-- Abelian (`ℝ`-valued) Čech 1-cocycle on the 2-skeleton of the cover nerve:
antisymmetric on pairwise overlaps and vanishing around every triple-overlap 2-simplex. -/
def IsCech1Cocycle (B : I → Set X) (ω : I → I → ℝ) : Prop :=
  (∀ i j : I, (B i ∩ B j).Nonempty → ω i j = -ω j i) ∧
    (∀ i j k : I, TripleOverlap B i j k → ω i j + ω j k + ω k i = 0)

/-- View `ω : I → I → ℝ` as a `DiscreteHodge` 1-cochain on `nerveGraph B`. -/
def nerveCochain (B : I → Set X) (ω : I → I → ℝ) (e : OverlapEdge B) : ℝ :=
  ω e.1.1 e.1.2

/-- Unit edge indicator 1-chain on `OverlapEdge B`. -/
def edgeIndicator [DecidableEq I] {B : I → Set X} (e₀ : OverlapEdge B) : OverlapEdge B → ℝ :=
  fun e => if e = e₀ then 1 else 0

/-- Extract the three directed boundary edges `(i, j), (j, k), (k, i)` of a triple overlap. -/
def triEdge1 {B : I → Set X} {i j k : I} (htri : TripleOverlap B i j k) : OverlapEdge B :=
  ⟨(i, j), let ⟨x, hx⟩ := htri; ⟨x, hx.1.1, hx.1.2⟩⟩

def triEdge2 {B : I → Set X} {i j k : I} (htri : TripleOverlap B i j k) : OverlapEdge B :=
  ⟨(j, k), let ⟨x, hx⟩ := htri; ⟨x, hx.1.2, hx.2⟩⟩

def triEdge3 {B : I → Set X} {i j k : I} (htri : TripleOverlap B i j k) : OverlapEdge B :=
  ⟨(k, i), let ⟨x, hx⟩ := htri; ⟨x, hx.2, hx.1.1⟩⟩

/-- Oriented 3-step boundary walk `i → j → k → i` of a filled triple-overlap 2-simplex. -/
def triangleWalk (B : I → Set X) {i j k : I} (htri : TripleOverlap B i j k) :
    List (OverlapEdge B × Bool) :=
  [(triEdge1 htri, true), (triEdge2 htri, true), (triEdge3 htri, true)]

/-- Simplicial 2-boundary 1-chain `∂₂[i, j, k] = 1_{(i,j)} + 1_{(j,k)} + 1_{(k,i)}`. -/
def triangleBoundaryChain [DecidableEq I] (B : I → Set X) {i j k : I}
    (htri : TripleOverlap B i j k) : OverlapEdge B → ℝ :=
  edgeIndicator (triEdge1 htri) + edgeIndicator (triEdge2 htri) + edgeIndicator (triEdge3 htri)

/-- 1-chain associated to an oriented walk `γ` in `nerveGraph B`. -/
def walkChain [DecidableEq I] {B : I → Set X} : List (OverlapEdge B × Bool) → OverlapEdge B → ℝ
  | [] => 0
  | s :: ws =>
      fun e => (if s.2 then edgeIndicator s.1 e else -edgeIndicator s.1 e) + walkChain ws e

theorem cech1Cocycle_diag_zero {B : I → Set X} {ω : I → I → ℝ}
    (hω : IsCech1Cocycle B ω) {i : I} (hi : (B i).Nonempty) :
    ω i i = 0 := by
  have hii : (B i ∩ B i).Nonempty := by rwa [Set.inter_self]
  linarith [hω.1 i i hii]

theorem triangleWalk_isWalk (B : I → Set X) {i j k : I} (htri : TripleOverlap B i j k) :
    IsWalk (nerveGraph B) i i (triangleWalk B htri) := by
  simp [triangleWalk, IsWalk, stepStart, stepEnd, nerveGraph, overlapGraph,
    triEdge1, triEdge2, triEdge3]

/-- **Every Triple-Overlap 3-Cycle Has Zero `DiscreteHodge` Residue:**
For every `IsCech1Cocycle B ω` and every triple overlap `htri`, `walkSum` vanishes. -/
theorem tripleOverlap_triangle_residue_zero {B : I → Set X} {ω : I → I → ℝ}
    (hω : IsCech1Cocycle B ω) {i j k : I} (htri : TripleOverlap B i j k) :
    walkSum (nerveCochain B ω) (triangleWalk B htri) = 0 := by
  simp only [triangleWalk, walkSum, stepEval, ↓reduceIte, nerveCochain, triEdge1, triEdge2, triEdge3,
    add_zero]
  linarith [hω.2 i j k htri]

theorem sum_mul_edgeIndicator [DecidableEq I] {B : I → Set X} [Fintype (OverlapEdge B)]
    (c : OverlapEdge B → ℝ) (e₀ : OverlapEdge B) :
    ∑ e : OverlapEdge B, c e * edgeIndicator e₀ e = c e₀ := by
  rw [Finset.sum_eq_single e₀]
  · simp [edgeIndicator]
  · intro e _ he; simp [edgeIndicator, he]
  · intro hmem; exact absurd (Finset.mem_univ e₀) hmem

private lemma sum_mul_triangleBoundaryChain [DecidableEq I] {B : I → Set X} [Fintype (OverlapEdge B)]
    (c : OverlapEdge B → ℝ) {i j k : I} (htri : TripleOverlap B i j k) :
    ∑ e : OverlapEdge B, c e * triangleBoundaryChain B htri e =
      c (triEdge1 htri) + c (triEdge2 htri) + c (triEdge3 htri) := by
  have hterm : ∀ e : OverlapEdge B, c e * triangleBoundaryChain B htri e =
      c e * edgeIndicator (triEdge1 htri) e + c e * edgeIndicator (triEdge2 htri) e +
        c e * edgeIndicator (triEdge3 htri) e := fun _ => by
    simp only [triangleBoundaryChain, Pi.add_apply]; ring
  rw [Finset.sum_congr rfl fun e _ => hterm e, Finset.sum_add_distrib, Finset.sum_add_distrib,
    sum_mul_edgeIndicator, sum_mul_edgeIndicator, sum_mul_edgeIndicator]

/-- **Simplicial `∂₁ ∘ ∂₂ = 0` (`triangleBoundaryChain ∈ ker B`):**
Every filled triple-overlap 2-simplex boundary chain lies in the `DiscreteHodge` cycle space. -/
theorem triangleBoundaryChain_in_cycleSpace [DecidableEq I] [Fintype I]
    (B : I → Set X) [Fintype (OverlapEdge B)]
    {i j k : I} (htri : TripleOverlap B i j k) :
    boundary (nerveGraph B) (triangleBoundaryChain B htri) = 0 := by
  change IsHarmonic (nerveGraph B) (fun _ => 1) (triangleBoundaryChain B htri)
  rw [isHarmonic_iff_ortho_d0]; intro φ; unfold inner1
  simp only [one_mul]
  rw [sum_mul_triangleBoundaryChain]
  simp only [d0, nerveGraph, overlapGraph, triEdge1, triEdge2, triEdge3]; ring

/-- Every `IsCech1Cocycle` annihilates every elementary triple-overlap 2-boundary chain. -/
theorem cech1Cocycle_annihilates_triangleBoundary [DecidableEq I] {B : I → Set X}
    [Fintype (OverlapEdge B)] {ω : I → I → ℝ} (hω : IsCech1Cocycle B ω)
    {i j k : I} (htri : TripleOverlap B i j k) :
    ∑ e : OverlapEdge B, nerveCochain B ω e * triangleBoundaryChain B htri e = 0 := by
  rw [sum_mul_triangleBoundaryChain]
  simpa [nerveCochain, triEdge1, triEdge2, triEdge3] using hω.2 i j k htri

/-- **Simplicial 2-Boundary Annihilation:**
Every `IsCech1Cocycle` annihilates every finite linear combination of filled triple-overlap
2-simplex boundaries (`im ∂₂ ⊥ Z¹_Čech`). -/
theorem cech1Cocycle_annihilates_2boundary [DecidableEq I] {B : I → Set X}
    [Fintype (OverlapEdge B)] {ω : I → I → ℝ} (hω : IsCech1Cocycle B ω)
    {M : Type*} (T : Finset M) (coeff : M → ℝ) (i j k : M → I)
    (htri : ∀ m ∈ T, TripleOverlap B (i m) (j m) (k m))
    (z : OverlapEdge B → ℝ)
    (hz : ∀ e : OverlapEdge B,
      z e = ∑ m ∈ T.attach, coeff m.1 * triangleBoundaryChain B (htri m.1 m.2) e) :
    ∑ e : OverlapEdge B, nerveCochain B ω e * z e = 0 := by
  have h1 : ∀ e : OverlapEdge B, nerveCochain B ω e * z e =
      ∑ m ∈ T.attach, coeff m.1 * (nerveCochain B ω e * triangleBoundaryChain B (htri m.1 m.2) e) :=
    fun e => by rw [hz e, Finset.mul_sum]; exact Finset.sum_congr rfl fun _ _ => by ring
  rw [Finset.sum_congr rfl fun e _ => h1 e, Finset.sum_comm]
  refine Finset.sum_eq_zero fun m _ => ?_
  rw [← Finset.mul_sum, cech1Cocycle_annihilates_triangleBoundary hω (htri m.1 m.2), mul_zero]

/-- Exact duality between combinatorial `walkSum` and inner product with `walkChain`. -/
theorem walkSum_eq_inner_walkChain [DecidableEq I] {B : I → Set X} [Fintype (OverlapEdge B)]
    (c : OverlapEdge B → ℝ) (γ : List (OverlapEdge B × Bool)) :
    walkSum c γ = ∑ e : OverlapEdge B, c e * walkChain γ e := by
  induction γ with
  | nil => simp [walkSum, walkChain]
  | cons s ws ih =>
    simp only [walkSum, walkChain, ih]
    have hterm : ∀ e : OverlapEdge B,
        c e * ((if s.2 then edgeIndicator s.1 e else -edgeIndicator s.1 e) + walkChain ws e) =
          (if s.2 then c e * edgeIndicator s.1 e else -(c e * edgeIndicator s.1 e)) +
            c e * walkChain ws e := fun _ => by cases s.2 <;> simp <;> ring
    rw [Finset.sum_congr rfl fun e _ => hterm e, Finset.sum_add_distrib]
    congr 1; cases h : s.2 <;> simp [stepEval, h, Finset.sum_neg_distrib, sum_mul_edgeIndicator]

/-- **Null-Homologous Walk Residue Vanishing:**
Any oriented walk `γ` whose 1-chain `walkChain γ` equals a finite linear combination of filled
triple-overlap 2-boundaries has `walkSum (nerveCochain B ω) γ = 0` for every `IsCech1Cocycle`. -/
theorem cech_walk_residue_zero_of_simplicial_2boundary [DecidableEq I] {B : I → Set X}
    [Fintype (OverlapEdge B)] {ω : I → I → ℝ} (hω : IsCech1Cocycle B ω)
    (γ : List (OverlapEdge B × Bool))
    {M : Type*} (T : Finset M) (coeff : M → ℝ) (i j k : M → I)
    (htri : ∀ m ∈ T, TripleOverlap B (i m) (j m) (k m))
    (hbdry : ∀ e : OverlapEdge B,
      walkChain γ e = ∑ m ∈ T.attach, coeff m.1 * triangleBoundaryChain B (htri m.1 m.2) e) :
    walkSum (nerveCochain B ω) γ = 0 := by
  rw [walkSum_eq_inner_walkChain]
  exact cech1Cocycle_annihilates_2boundary hω T coeff i j k htri (walkChain γ) hbdry

/-- **Finite Discrete Leray `H¹` Exactness Theorem (`GluingObstructionSpine` Bridge):**
If every 1-cycle `z ∈ ker (boundary (nerveGraph B))` is a finite linear combination of filled
triple-overlap 2-simplex boundaries (`H₁(Nerve(B)) = 0`), then every `IsCech1Cocycle B ω` is
globally exact. -/
theorem leray_H1_exact_of_all_cycles_filled [DecidableEq I] [Fintype I]
    (B : I → Set X) [Fintype (OverlapEdge B)]
    (hH1_zero : ∀ z : OverlapEdge B → ℝ, boundary (nerveGraph B) z = 0 →
      ∃ (m : ℕ) (coeff : Fin m → ℝ) (i j k : Fin m → I)
        (htri : ∀ t : Fin m, TripleOverlap B (i t) (j t) (k t)),
        ∀ e : OverlapEdge B, z e = ∑ t : Fin m, coeff t * triangleBoundaryChain B (htri t) e)
    {ω : I → I → ℝ} (hω : IsCech1Cocycle B ω) :
    ∃ s : I → ℝ, ∀ e : OverlapEdge B, ω e.1.1 e.1.2 = s e.1.2 - s e.1.1 :=
  (cech_1cocycle_gluing_iff (fun e : OverlapEdge B => e.1.1) (fun e : OverlapEdge B => e.1.2)
    (nerveCochain B ω)).2.mpr fun z hz => by
      rcases hH1_zero z hz with ⟨m, coeff, i, j, k, htri, hrep⟩
      exact cech1Cocycle_annihilates_2boundary hω Finset.univ coeff i j k
        (fun t _ => htri t) z (fun e => by rw [hrep e, ← Finset.sum_attach Finset.univ])

end LerayH1Exactness


/-! ### I.3 Concrete Geometric 4-Ball Annulus vs. 5-Ball Filled Disk in `ℝ²` -/





section ConcreteAnnulusVsDisk

/-- Construct a 2-D Euclidean point `(x, y) ∈ EuclideanSpace ℝ (Fin 2)`. -/
def pt2 (x y : ℝ) : EuclideanSpace ℝ (Fin 2) :=
  WithLp.toLp 2 ![x, y]

private theorem norm_sq_pt2_sub (x₁ y₁ x₂ y₂ : ℝ) :
    ‖pt2 x₁ y₁ - pt2 x₂ y₂‖ ^ 2 = (x₁ - x₂) ^ 2 + (y₁ - y₂) ^ 2 := by
  rw [EuclideanSpace.norm_sq_eq]; simp [pt2, Fin.sum_univ_two, Real.norm_eq_abs, sq_abs]

private theorem mem_closedBall_pt2_of_sq {x y cx cy r : ℝ} (hr : 0 ≤ r)
    (hsq : (x - cx) ^ 2 + (y - cy) ^ 2 ≤ r ^ 2) :
    pt2 x y ∈ Metric.closedBall (pt2 cx cy) r := by
  rw [Metric.mem_closedBall, dist_eq_norm]
  have hnorm_sq : ‖pt2 x y - pt2 cx cy‖ ^ 2 ≤ r ^ 2 := by rw [norm_sq_pt2_sub]; exact hsq
  nlinarith [norm_nonneg (pt2 x y - pt2 cx cy), sq_nonneg (r - ‖pt2 x y - pt2 cx cy‖)]

private theorem disjoint_closedBall_of_dist_gt {c₁ c₂ : EuclideanSpace ℝ (Fin 2)} {r : ℝ}
    (hgt : (2 * r) ^ 2 < ‖c₁ - c₂‖ ^ 2) :
    ¬ (Metric.closedBall c₁ r ∩ Metric.closedBall c₂ r).Nonempty := by
  rintro ⟨p, hp1, hp2⟩
  rw [Metric.mem_closedBall, dist_eq_norm] at hp1 hp2
  have htri : ‖c₁ - c₂‖ ≤ ‖p - c₁‖ + ‖p - c₂‖ := by
    rw [show c₁ - c₂ = -(p - c₁) + (p - c₂) by abel]
    exact (norm_add_le _ _).trans_eq (by rw [norm_neg])
  have hsq_le : ‖c₁ - c₂‖ ^ 2 ≤ (2 * r) ^ 2 := pow_le_pow_left₀ (norm_nonneg _) (by linarith) 2
  linarith

/-- The 4 square-corner ball centers `(±1, ±1)` in `ℝ²`. -/
def ring4Center : Fin 4 → EuclideanSpace ℝ (Fin 2)
  | 0 => pt2 (-1) (-1)
  | 1 => pt2 1 (-1)
  | 2 => pt2 1 1
  | 3 => pt2 (-1) 1

/-- 4-ball open-center annulus cover in `ℝ²` with radius `6 / 5`. -/
def ring4Ball (i : Fin 4) : Set (EuclideanSpace ℝ (Fin 2)) :=
  Metric.closedBall (ring4Center i) (6 / 5)

/-- Unit winding 1-cocycle on the 4-ball annulus (`+1` along `0 → 1 → 2 → 3 → 0`, `-1` reversed). -/
def ring4Cocycle (i j : Fin 4) : ℝ :=
  match i.1, j.1 with
  | 0, 1 => 1 | 1, 2 => 1 | 2, 3 => 1 | 3, 0 => 1
  | 1, 0 => -1 | 2, 1 => -1 | 3, 2 => -1 | 0, 3 => -1
  | _, _ => 0

/-- All 4 cyclic boundary edges of `ring4Ball` overlap (witnessed by exact edge midpoints). -/
theorem ring4_adj_overlaps :
    (ring4Ball 0 ∩ ring4Ball 1).Nonempty ∧
    (ring4Ball 1 ∩ ring4Ball 2).Nonempty ∧
    (ring4Ball 2 ∩ ring4Ball 3).Nonempty ∧
    (ring4Ball 3 ∩ ring4Ball 0).Nonempty := by
  refine ⟨⟨pt2 0 (-1), ?_, ?_⟩, ⟨pt2 1 0, ?_, ?_⟩, ⟨pt2 0 1, ?_, ?_⟩, ⟨pt2 (-1) 0, ?_, ?_⟩⟩
  all_goals exact mem_closedBall_pt2_of_sq (by norm_num) (by norm_num)

/-- Opposite diagonal balls `(0, 2)` and `(1, 3)` in `ring4Ball` are strictly disjoint. -/
theorem ring4_diag_disjoint :
    ¬ (ring4Ball 0 ∩ ring4Ball 2).Nonempty ∧
    ¬ (ring4Ball 1 ∩ ring4Ball 3).Nonempty :=
  ⟨disjoint_closedBall_of_dist_gt (by change (2 * (6 / 5 : ℝ)) ^ 2 < ‖pt2 (-1) (-1) - pt2 1 1‖ ^ 2; rw [norm_sq_pt2_sub]; norm_num),
   disjoint_closedBall_of_dist_gt (by change (2 * (6 / 5 : ℝ)) ^ 2 < ‖pt2 1 (-1) - pt2 (-1) 1‖ ^ 2; rw [norm_sq_pt2_sub]; norm_num)⟩

/-- **Zero Distinct Triple Overlaps on the 4-Ball Ring:**
Any triple overlap in `ring4Ball` must repeat an index (no filled 2-simplices). -/
theorem ring4_no_distinct_tripleOverlap {i j k : Fin 4}
    (hij : i ≠ j) (hjk : j ≠ k) (hki : k ≠ i) :
    ¬ TripleOverlap ring4Ball i j k := by
  rintro ⟨p, ⟨hpi, hpj⟩, hpk⟩
  have h02 := ring4_diag_disjoint.1; have h13 := ring4_diag_disjoint.2
  fin_cases i <;> fin_cases j <;> fin_cases k
  all_goals
    first
    | exact hij rfl | exact hjk rfl | exact hki rfl
    | exact h02 ⟨p, hpi, hpj⟩ | exact h02 ⟨p, hpj, hpi⟩
    | exact h02 ⟨p, hpi, hpk⟩ | exact h02 ⟨p, hpk, hpi⟩
    | exact h02 ⟨p, hpj, hpk⟩ | exact h02 ⟨p, hpk, hpj⟩
    | exact h13 ⟨p, hpi, hpj⟩ | exact h13 ⟨p, hpj, hpi⟩
    | exact h13 ⟨p, hpi, hpk⟩ | exact h13 ⟨p, hpk, hpi⟩
    | exact h13 ⟨p, hpj, hpk⟩ | exact h13 ⟨p, hpk, hpj⟩

/-- `ring4Cocycle` is a genuine `IsCech1Cocycle` on `ring4Ball`. -/
theorem ring4Cocycle_isCech1Cocycle : IsCech1Cocycle ring4Ball ring4Cocycle := by
  refine ⟨fun i j _ => by fin_cases i <;> fin_cases j <;> norm_num [ring4Cocycle], fun i j k htri => ?_⟩
  by_cases hij : i = j
  · subst hij; fin_cases i <;> fin_cases k <;> norm_num [ring4Cocycle]
  · by_cases hjk : j = k
    · subst hjk; fin_cases i <;> fin_cases j <;> norm_num [ring4Cocycle]
    · by_cases hki : k = i
      · subst hki; fin_cases k <;> fin_cases j <;> norm_num [ring4Cocycle]
      · exact absurd htri (ring4_no_distinct_tripleOverlap hij hjk hki)

/-- The oriented boundary 4-cycle `0 → 1 → 2 → 3 → 0` in `nerveGraph ring4Ball`. -/
def ring4Cycle : List (OverlapEdge ring4Ball × Bool) :=
  [ (⟨(0, 1), ring4_adj_overlaps.1⟩, true),
    (⟨(1, 2), ring4_adj_overlaps.2.1⟩, true),
    (⟨(2, 3), ring4_adj_overlaps.2.2.1⟩, true),
    (⟨(3, 0), ring4_adj_overlaps.2.2.2⟩, true) ]

theorem ring4Cycle_isWalk : IsWalk (nerveGraph ring4Ball) 0 0 ring4Cycle := by
  simp [ring4Cycle, IsWalk, stepStart, stepEnd, nerveGraph, overlapGraph]

/-- **Non-Exactness and Coupled `L²`/`L∞` Hodge Obstruction of the 4-Ball Annulus (`H¹ ≠ 0`):**
Boundary 4-cycle residue equals `4`, `ring4Cocycle` is not globally exact, and every global
potential pays worst-overlap `L∞` floor `1`. -/
theorem ring4Cocycle_cycle_residue_four_and_nonExact :
    walkSum (nerveCochain ring4Ball ring4Cocycle) ring4Cycle = 4 ∧
    (¬ ∃ s : Fin 4 → ℝ, ∀ i j : Fin 4, (ring4Ball i ∩ ring4Ball j).Nonempty →
      ring4Cocycle i j = s j - s i) ∧
    (∀ s : Fin 4 → ℝ,
      ∃ i j : Fin 4, (ring4Ball i ∩ ring4Ball j).Nonempty ∧
        1 ≤ |ring4Cocycle i j - (s j - s i)|) := by
  have hres : walkSum (nerveCochain ring4Ball ring4Cocycle) ring4Cycle = 4 := by
    norm_num [ring4Cycle, walkSum, stepEval, nerveCochain, ring4Cocycle]
  have hnonexact : ¬ ∃ s : Fin 4 → ℝ, ∀ i j : Fin 4, (ring4Ball i ∩ ring4Ball j).Nonempty →
      ring4Cocycle i j = s j - s i := by
    rintro ⟨s, hs⟩
    have h01 := hs 0 1 ring4_adj_overlaps.1; have h12 := hs 1 2 ring4_adj_overlaps.2.1
    have h23 := hs 2 3 ring4_adj_overlaps.2.2.1; have h30 := hs 3 0 ring4_adj_overlaps.2.2.2
    norm_num [ring4Cocycle] at h01 h12 h23 h30; linarith
  refine ⟨hres, hnonexact, fun s => ?_⟩
  rcases cycle_residue_linf_lower (nerveGraph ring4Ball) (nerveCochain ring4Ball ring4Cocycle) s
    ring4Cycle_isWalk (by simp [ring4Cycle]) with ⟨step, _, hbound⟩
  rw [hres, show (ring4Cycle.length : ℝ) = 4 by norm_num [ring4Cycle],
    show |(4 : ℝ)| / 4 = 1 by norm_num] at hbound
  exact ⟨step.1.1.1, step.1.1.2, step.1.2, by simpa [nerveCochain, d0, nerveGraph, overlapGraph] using hbound⟩

/-- 5-ball filled disk centers in `ℝ²`: the 4 corners of `ring4Center` plus center ball `4 ↦ (0, 0)`. -/
def disk5Center : Fin 5 → EuclideanSpace ℝ (Fin 2)
  | 0 => pt2 (-1) (-1)
  | 1 => pt2 1 (-1)
  | 2 => pt2 1 1
  | 3 => pt2 (-1) 1
  | 4 => pt2 0 0

/-- 5-ball filled disk cover in `ℝ²` (radius `6 / 5`), filling the hole of `ring4Ball`. -/
def disk5Ball (i : Fin 5) : Set (EuclideanSpace ℝ (Fin 2)) :=
  Metric.closedBall (disk5Center i) (6 / 5)

/-- Adding center ball `4` at `(0, 0)` creates all 4 boundary triple overlaps `(0,1,4)`,
`(1,2,4)`, `(2,3,4)`, `(3,0,4)` witnessed by the 4 edge midpoints. -/
theorem disk5_four_tripleOverlaps :
    TripleOverlap disk5Ball 0 1 4 ∧
    TripleOverlap disk5Ball 1 2 4 ∧
    TripleOverlap disk5Ball 2 3 4 ∧
    TripleOverlap disk5Ball 3 0 4 := by
  refine ⟨⟨pt2 0 (-1), ⟨?_, ?_⟩, ?_⟩, ⟨pt2 1 0, ⟨?_, ?_⟩, ?_⟩,
    ⟨pt2 0 1, ⟨?_, ?_⟩, ?_⟩, ⟨pt2 (-1) 0, ⟨?_, ?_⟩, ?_⟩⟩
  all_goals exact mem_closedBall_pt2_of_sq (by norm_num) (by norm_num)

private theorem disk5_diag_disjoint :
    ¬ (disk5Ball 0 ∩ disk5Ball 2).Nonempty ∧
    ¬ (disk5Ball 1 ∩ disk5Ball 3).Nonempty :=
  ⟨disjoint_closedBall_of_dist_gt (by change (2 * (6 / 5 : ℝ)) ^ 2 < ‖pt2 (-1) (-1) - pt2 1 1‖ ^ 2; rw [norm_sq_pt2_sub]; norm_num),
   disjoint_closedBall_of_dist_gt (by change (2 * (6 / 5 : ℝ)) ^ 2 < ‖pt2 1 (-1) - pt2 (-1) 1‖ ^ 2; rw [norm_sq_pt2_sub]; norm_num)⟩

/-- **Boundary 4-Cycle Residue Vanishes Identically on `disk5Ball`:**
For every `IsCech1Cocycle disk5Ball ω`, summing the 4 filled triple-overlap identities cancels
all 4 interior spokes and forces `ω 0 1 + ω 1 2 + ω 2 3 + ω 3 0 = 0`. -/
theorem disk5_boundary_residue_zero_for_all_cocycles {ω : Fin 5 → Fin 5 → ℝ}
    (hω : IsCech1Cocycle disk5Ball ω) :
    ω 0 1 + ω 1 2 + ω 2 3 + ω 3 0 = 0 := by
  have ht := disk5_four_tripleOverlaps
  linarith [hω.2 0 1 4 ht.1, hω.2 1 2 4 ht.2.1, hω.2 2 3 4 ht.2.2.1, hω.2 3 0 4 ht.2.2.2,
    hω.1 0 4 (let ⟨x, hx⟩ := ht.1; ⟨x, hx.1.1, hx.2⟩),
    hω.1 1 4 (let ⟨x, hx⟩ := ht.1; ⟨x, hx.1.2, hx.2⟩),
    hω.1 2 4 (let ⟨x, hx⟩ := ht.2.1; ⟨x, hx.1.2, hx.2⟩),
    hω.1 3 4 (let ⟨x, hx⟩ := ht.2.2.1; ⟨x, hx.1.2, hx.2⟩)]

/-- **Universal Global Exactness on the 5-Ball Filled Disk (`H¹(Nerve(disk5Ball)) = 0`):**
Every `IsCech1Cocycle disk5Ball ω` is globally exact, witnessed explicitly by `s i := ω 4 i`. -/
theorem disk5_all_cocycles_globally_exact {ω : Fin 5 → Fin 5 → ℝ}
    (hω : IsCech1Cocycle disk5Ball ω) :
    ∃ s : Fin 5 → ℝ, ∀ i j : Fin 5, (disk5Ball i ∩ disk5Ball j).Nonempty →
      ω i j = s j - s i := by
  refine ⟨fun i => ω 4 i, fun i j hij => ?_⟩
  dsimp only
  have h44 : ω 4 4 = 0 := cech1Cocycle_diag_zero hω ⟨disk5Center 4, Metric.mem_closedBall_self (by norm_num)⟩
  have htri4 : ∀ {a b : Fin 5}, TripleOverlap disk5Ball a b 4 → ω a b = ω 4 b - ω 4 a := fun hab => by
    linarith [hω.2 _ _ 4 hab, hω.1 _ 4 (let ⟨x, hx⟩ := hab; ⟨x, hx.1.2, hx.2⟩)]
  have hflip : ∀ {a b : Fin 5}, TripleOverlap disk5Ball a b 4 → TripleOverlap disk5Ball b a 4 :=
    fun ⟨x, ⟨ha, hb⟩, h4⟩ => ⟨x, ⟨hb, ha⟩, h4⟩
  have ht := disk5_four_tripleOverlaps
  have h02 := disk5_diag_disjoint.1; have h13 := disk5_diag_disjoint.2
  by_cases heq : i = j
  · subst heq; rw [cech1Cocycle_diag_zero hω ⟨disk5Center i, Metric.mem_closedBall_self (by norm_num)⟩]; ring
  by_cases hi4 : i = 4
  · subst hi4; rw [h44]; ring
  by_cases hj4 : j = 4
  · subst hj4; rw [hω.1 i 4 hij, h44]; ring
  have hcase : ∀ a b : Fin 5, a ≠ b → a ≠ 4 → b ≠ 4 →
      (a = 0 ∧ b = 1) ∨ (a = 1 ∧ b = 0) ∨ (a = 1 ∧ b = 2) ∨ (a = 2 ∧ b = 1) ∨
      (a = 2 ∧ b = 3) ∨ (a = 3 ∧ b = 2) ∨ (a = 3 ∧ b = 0) ∨ (a = 0 ∧ b = 3) ∨
      (a = 0 ∧ b = 2) ∨ (a = 2 ∧ b = 0) ∨ (a = 1 ∧ b = 3) ∨ (a = 3 ∧ b = 1) := by decide
  rcases hcase i j heq hi4 hj4 with
    ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ |
    ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
  · exact htri4 ht.1
  · exact htri4 (hflip ht.1)
  · exact htri4 ht.2.1
  · exact htri4 (hflip ht.2.1)
  · exact htri4 ht.2.2.1
  · exact htri4 (hflip ht.2.2.1)
  · exact htri4 ht.2.2.2
  · exact htri4 (hflip ht.2.2.2)
  · exact absurd hij h02
  · exact absurd (by rwa [Set.inter_comm] at hij) h02
  · exact absurd hij h13
  · exact absurd (by rwa [Set.inter_comm] at hij) h13

/-- **Master Annulus-vs-Disk Leray `H¹` Separation Theorem:**
There exist concrete closed-ball covers `B4` (4-ball ring) and `B5` (5-ball filled disk) in `ℝ²`
such that `B4` admits a non-exact Čech 1-cocycle (`H¹ ≠ 0`), while adding the single center ball
in `B5` forces every Čech 1-cocycle to be globally exact (`H¹ = 0`). -/
theorem ring4_vs_disk5_leray_H1_separation :
    ∃ (B4 : Fin 4 → Set (EuclideanSpace ℝ (Fin 2)))
      (B5 : Fin 5 → Set (EuclideanSpace ℝ (Fin 2)))
      (ω4 : Fin 4 → Fin 4 → ℝ),
      IsCech1Cocycle B4 ω4 ∧
      (¬ ∃ s : Fin 4 → ℝ, ∀ i j : Fin 4, (B4 i ∩ B4 j).Nonempty → ω4 i j = s j - s i) ∧
      (∀ ω5 : Fin 5 → Fin 5 → ℝ, IsCech1Cocycle B5 ω5 →
        ∃ s : Fin 5 → ℝ, ∀ i j : Fin 5, (B5 i ∩ B5 j).Nonempty → ω5 i j = s j - s i) :=
  ⟨ring4Ball, disk5Ball, ring4Cocycle, ring4Cocycle_isCech1Cocycle,
   ring4Cocycle_cycle_residue_four_and_nonExact.2.1,
   fun _ hω5 => disk5_all_cocycles_globally_exact hω5⟩

end ConcreteAnnulusVsDisk


/-! ## Part II: Zaslavsky Hyperplane Capacity Wall, Nerve Euler Characteristic & Finite Stone ROBDD Compression -/


/-! ### II.1 Exact 2-D Zaslavsky Sharpness Attainment -/






section Zaslavsky2DSharpness

/-- Exact closed form for `d = 2`: `zaslavskySum m 2 = 1 + m + m * (m - 1) / 2`. -/
theorem zaslavskySum_two_eq (m : ℕ) :
    zaslavskySum m 2 = 1 + m + m * (m - 1) / 2 := by
  unfold zaslavskySum
  rw [Finset.sum_range_succ, Finset.sum_range_succ, Finset.sum_range_one]
  simp [Nat.choose_two_right]

/-- Monotonicity of `zaslavskySum m d` in the hyperplane count `m`. -/
theorem zaslavskySum_mono_left {k m : ℕ} (hkm : k ≤ m) (d : ℕ) :
    zaslavskySum k d ≤ zaslavskySum m d :=
  Finset.sum_le_sum fun j _ => Nat.choose_le_choose j hkm

/-- Parabola-tangent normal vector `w_i = (2 i, -1)` in `EuclideanSpace ℝ (Fin 2)`. -/
def parabolaTangentW (m : ℕ) (i : Fin m) : EuclideanSpace ℝ (Fin 2) :=
  WithLp.toLp 2 ![2 * (i.val : ℝ), -1]

/-- Parabola-tangent bias `b_i = -i²` so `⟨w_i, (x, y)⟩ + b_i = (x² - y) - (x - i)²`. -/
def parabolaTangentB (m : ℕ) (i : Fin m) : ℝ :=
  -((i.val : ℝ) ^ 2)

/-- Exact parabola-tangent evaluation: `⟨w_i, (x, y)⟩ + b_i = (x² - y) - (x - i)²`. -/
theorem parabolaTangent_eval (m : ℕ) (i : Fin m) (x y : ℝ) :
    inner ℝ (parabolaTangentW m i) (WithLp.toLp 2 ![x, y]) + parabolaTangentB m i =
      (x ^ 2 - y) - (x - (i.val : ℝ)) ^ 2 := by
  unfold parabolaTangentW parabolaTangentB
  rw [EuclideanSpace.inner_eq_star_dotProduct]
  simp only [star_trivial, dotProduct, Fin.sum_univ_two, Matrix.cons_val_zero, Matrix.cons_val_one]
  ring

/-- Interval indicator sign pattern on `Fin m`: `true` iff `a ≤ i ≤ b`. -/
def intervalSign (m : ℕ) (a b : ℕ) : Fin m → Bool :=
  fun i => decide (a ≤ i.val ∧ i.val ≤ b)

/-- Empty sign pattern (`false` on every hyperplane). -/
def allFalseSign (m : ℕ) : Fin m → Bool :=
  fun _ => false

/-- Every nonempty interval `a ≤ b` is realized as a strict open chamber of the
parabola-tangent arrangement at `x = (a + b) / 2`, `y = x² - ((b - a) / 2 + 1/4)²`. -/
theorem parabolaTangent_realizes_interval (m : ℕ) {a b : ℕ} (hab : a ≤ b) :
    ∃ p : EuclideanSpace ℝ (Fin 2),
      RealizesSign (fun i => innerSL ℝ (parabolaTangentW m i)) (parabolaTangentB m)
        (intervalSign m a b) p := by
  let x : ℝ := ((a : ℝ) + (b : ℝ)) / 2
  let rad : ℝ := ((b : ℝ) - (a : ℝ)) / 2 + (1 / 4 : ℝ)
  let y : ℝ := x ^ 2 - rad ^ 2
  have hab_r : (a : ℝ) ≤ (b : ℝ) := by exact_mod_cast hab
  refine ⟨WithLp.toLp 2 ![x, y], fun i => ?_⟩
  have heval : inner ℝ (parabolaTangentW m i) (WithLp.toLp 2 ![x, y]) + parabolaTangentB m i =
      rad ^ 2 - (x - (i.val : ℝ)) ^ 2 := by
    rw [parabolaTangent_eval]; dsimp only [y]; ring
  simp only [ContinuousLinearMap.coe_coe, innerSL_apply_apply, heval, intervalSign]
  by_cases hmem : a ≤ i.val ∧ i.val ≤ b
  · rw [if_pos (decide_eq_true hmem)]
    have ha_r : (a : ℝ) ≤ (i.val : ℝ) := by exact_mod_cast hmem.1
    have hb_r : (i.val : ℝ) ≤ (b : ℝ) := by exact_mod_cast hmem.2
    have hdiff_lt : |x - (i.val : ℝ)| < rad := by
      dsimp only [x, rad]; rw [abs_lt]; constructor <;> linarith
    have := sq_lt_sq' (by linarith [abs_nonneg (x - (i.val : ℝ))]) hdiff_lt
    rw [sq_abs] at this; linarith
  · rw [if_neg (by simp [hmem])]
    have hrad_lt : rad < |x - (i.val : ℝ)| := by
      dsimp only [x, rad]
      rcases (by omega : i.val < a ∨ b < i.val) with hlt | hgt
      · have hle : (i.val : ℝ) + 1 ≤ (a : ℝ) := by exact_mod_cast hlt
        rw [abs_of_nonneg (by linarith)]; linarith
      · have hle : (b : ℝ) + 1 ≤ (i.val : ℝ) := by exact_mod_cast hgt
        rw [abs_of_nonpos (by linarith)]; linarith
    have := sq_lt_sq' (by dsimp only [rad]; linarith [abs_nonneg (x - (i.val : ℝ))]) hrad_lt
    rw [sq_abs] at this; linarith

/-- The empty sign pattern `allFalseSign m` is realized at `(0, 1)` (strictly above the parabola). -/
theorem parabolaTangent_realizes_empty (m : ℕ) :
    ∃ p : EuclideanSpace ℝ (Fin 2),
      RealizesSign (fun i => innerSL ℝ (parabolaTangentW m i)) (parabolaTangentB m)
        (allFalseSign m) p := by
  refine ⟨WithLp.toLp 2 ![(0 : ℝ), (1 : ℝ)], fun i => ?_⟩
  change if false then _ else inner ℝ (parabolaTangentW m i) (WithLp.toLp 2 ![0, 1]) +
    parabolaTangentB m i < 0
  rw [if_neg Bool.false_ne_true, parabolaTangent_eval]
  nlinarith [sq_nonneg ((0 : ℝ) - (i.val : ℝ))]

private theorem card_pairs_le (k : ℕ) :
    (Finset.univ.filter (fun p : Fin k × Fin k => p.1.val ≤ p.2.val)).card =
      k + k * (k - 1) / 2 := by
  have hsum : ∀ n : ℕ,
      (Finset.univ.filter (fun p : Fin n × Fin n => p.1.val ≤ p.2.val)).card =
        ∑ b : Fin n, (b.val + 1) := fun n => by
    have h1 : (Finset.univ.filter (fun p : Fin n × Fin n => p.1.val ≤ p.2.val)).card =
        (Finset.univ.sigma fun b : Fin n => Finset.univ.filter (fun a : Fin n => a.val ≤ b.val)).card :=
      Finset.card_bij (fun p _ => ⟨p.2, p.1⟩)
        (fun p hp => by simpa using (Finset.mem_filter.mp hp).2)
        (fun _ _ _ _ h => by simp only [Sigma.mk.inj_iff, heq_eq_eq] at h; exact Prod.ext h.2 h.1)
        (fun s hs => ⟨(s.2, s.1), Finset.mem_filter.mpr ⟨Finset.mem_univ _, by simpa using hs⟩, rfl⟩)
    rw [h1, Finset.card_sigma]
    refine Finset.sum_congr rfl fun b _ => ?_
    rw [← Finset.card_range (b.val + 1)]
    exact Finset.card_bij (fun a _ => a.val)
      (fun a ha => Finset.mem_range.mpr (by have := (Finset.mem_filter.mp ha).2; omega))
      (fun _ _ _ _ h => Fin.ext h)
      (fun j hj => ⟨⟨j, by have := Finset.mem_range.mp hj; omega⟩,
        Finset.mem_filter.mpr ⟨Finset.mem_univ _, by have := Finset.mem_range.mp hj; dsimp; omega⟩, rfl⟩)
  rw [hsum k]
  induction k with
  | zero => simp
  | succ r ih =>
    rw [Fin.sum_univ_castSucc]
    simp only [Fin.val_castSucc, Fin.val_last, Nat.add_sub_cancel]
    rw [ih]
    cases r with
    | zero => simp
    | succ q =>
      have h2 : (q + 1 + 1) * (q + 1) = (q + 1) * q + 2 * (q + 1) := by ring
      rw [Nat.add_sub_cancel, h2, Nat.add_mul_div_left _ _ (by norm_num : 0 < 2)]
      omega

/-- **Exact 2-D Zaslavsky Sharpness Attainment (`R(m, 2) = 1 + m + m (m - 1) / 2`):**
the parabola-tangent arrangement in `EuclideanSpace ℝ (Fin 2)` realizes exact
`S.card = zaslavskySum m 2` strict open chambers for every `m : ℕ`. -/
theorem zaslavsky_2d_exact_attainment (m : ℕ) :
    ∃ (w : Fin m → EuclideanSpace ℝ (Fin 2)) (b : Fin m → ℝ) (S : Finset (Fin m → Bool)),
      (∀ σ ∈ S, ∃ p : EuclideanSpace ℝ (Fin 2), RealizesSign (fun i => innerSL ℝ (w i)) b σ p) ∧
      S.card = zaslavskySum m 2 ∧
      zaslavskySum m 2 = 1 + m + m * (m - 1) / 2 ∧
      ∀ S' : Finset (Fin m → Bool),
        (∀ σ ∈ S', ∃ p : EuclideanSpace ℝ (Fin 2), RealizesSign (fun i => innerSL ℝ (w i)) b σ p) →
        S'.card ≤ S.card := by
  let pairs : Finset (Fin m × Fin m) := Finset.univ.filter fun p => p.1.val ≤ p.2.val
  let S_int : Finset (Fin m → Bool) := pairs.image fun p => intervalSign m p.1.val p.2.val
  let S : Finset (Fin m → Bool) := insert (allFalseSign m) S_int
  have hnotmem : allFalseSign m ∉ S_int := by
    rintro hmem
    obtain ⟨⟨a, b⟩, hab, heq⟩ := Finset.mem_image.mp hmem
    have hAtA := congrFun heq a
    simp [intervalSign, allFalseSign, (Finset.mem_filter.mp hab).2] at hAtA
  have hinj : Set.InjOn (fun p : Fin m × Fin m => intervalSign m p.1.val p.2.val) pairs := by
    rintro ⟨a₁, b₁⟩ h1 ⟨a₂, b₂⟩ h2 heq
    have hle1 : a₁.val ≤ b₁.val := (Finset.mem_filter.mp h1).2
    have hle2 : a₂.val ≤ b₂.val := (Finset.mem_filter.mp h2).2
    have ha1 : a₂.val ≤ a₁.val ∧ a₁.val ≤ b₂.val := by simpa [intervalSign, hle1] using (congrFun heq a₁).symm
    have hb1 : a₂.val ≤ b₁.val ∧ b₁.val ≤ b₂.val := by simpa [intervalSign, hle1] using (congrFun heq b₁).symm
    have ha2 : a₁.val ≤ a₂.val ∧ a₂.val ≤ b₁.val := by simpa [intervalSign, hle2] using congrFun heq a₂
    have hb2 : a₁.val ≤ b₂.val ∧ b₂.val ≤ b₁.val := by simpa [intervalSign, hle2] using congrFun heq b₂
    exact Prod.ext (Fin.ext (Nat.le_antisymm ha2.1 ha1.1)) (Fin.ext (Nat.le_antisymm hb1.2 hb2.2))
  have hcard : S.card = zaslavskySum m 2 := by
    rw [Finset.card_insert_of_notMem hnotmem, Finset.card_image_of_injOn hinj, card_pairs_le m,
      zaslavskySum_two_eq]
    omega
  refine ⟨parabolaTangentW m, parabolaTangentB m, S, ?_, hcard, zaslavskySum_two_eq m, ?_⟩
  · intro σ hσ
    rcases Finset.mem_insert.mp hσ with rfl | hmem
    · exact parabolaTangent_realizes_empty m
    · obtain ⟨⟨a, b⟩, hab, rfl⟩ := Finset.mem_image.mp hmem
      exact parabolaTangent_realizes_interval m (Finset.mem_filter.mp hab).2
  · intro S' hS'
    rw [hcard]
    refine zaslavsky_inner_product_bound m 2 (by simp) (parabolaTangentW m) (parabolaTangentB m) S' ?_
    intro σ hσ; obtain ⟨p, hp⟩ := hS' σ hσ
    exact ⟨p, fun i => by simpa [RealizesSign] using hp i⟩

/-- **Unified 1-D & 2-D Exact Zaslavsky Sharpness Theorem:** -/
theorem zaslavsky_1d_and_2d_exact_sharpness (m : ℕ) :
    (∃ (L : Fin m → ℝ →ₗ[ℝ] ℝ) (b : Fin m → ℝ) (S : Finset (Fin m → Bool)),
      S.card = m + 1 ∧ ∀ σ ∈ S, ∃ x : ℝ, RealizesSign L b σ x) ∧
    (∃ (w : Fin m → EuclideanSpace ℝ (Fin 2)) (b : Fin m → ℝ) (S : Finset (Fin m → Bool)),
      S.card = 1 + m + m * (m - 1) / 2 ∧
      ∀ σ ∈ S, ∃ p : EuclideanSpace ℝ (Fin 2), RealizesSign (fun i => innerSL ℝ (w i)) b σ p) := by
  constructor
  · obtain ⟨L, b, S, hcard, hreal⟩ := zaslavsky_1d_tight_witness m
    have h1 : zaslavskySum m 1 = m + 1 := by
      unfold zaslavskySum; rw [Finset.sum_range_succ, Finset.sum_range_one]; simp; omega
    exact ⟨L, b, S, hcard.trans h1, hreal⟩
  · obtain ⟨w, b, S, hreal, hcard, h2, _⟩ := zaslavsky_2d_exact_attainment m
    exact ⟨w, b, S, hcard.trans h2, hreal⟩

end Zaslavsky2DSharpness



/-! ### II.2 Arbitrary-Dimension `ℝ^d` 1-Layer ReLU Capacity Wall -/






section ReLUArbitraryDimWall

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- General 1-hidden-layer ReLU MLP with arbitrary linear skip `⟨u, x⟩` on `E`. -/
def relu1Layer {m : ℕ} (c : ℝ) (u : E) (a b : Fin m → ℝ) (w : Fin m → E) (x : E) : ℝ :=
  c + inner ℝ u x + ∑ i : Fin m, a i * max (inner ℝ (w i) x + b i) 0

/-- Continuity of `relu1Layer` on any real inner-product space `E`. -/
theorem relu1Layer_continuous {m : ℕ} (c : ℝ) (u : E) (a b : Fin m → ℝ) (w : Fin m → E) :
    Continuous (relu1Layer c u a b w) :=
  (continuous_const.add (continuous_const.inner continuous_id)).add
    (continuous_finsetSum _ fun _ _ =>
      continuous_const.mul
        (((continuous_const.inner continuous_id).add continuous_const).max continuous_const))

/-- Closed hyperplane sign cell `C_σ`. -/
def ClosedSignCell {m : ℕ} (w : Fin m → E) (b : Fin m → ℝ) (σ : Fin m → Bool) : Set E :=
  {x : E | ∀ i : Fin m, if σ i then 0 ≤ inner ℝ (w i) x + b i else inner ℝ (w i) x + b i ≤ 0}

/-- On every `ClosedSignCell w b σ`, `relu1Layer` equals an exact affine functional. -/
theorem relu1Layer_eq_affine_on_signCell {m : ℕ} (c : ℝ) (u : E) (a b : Fin m → ℝ)
    (w : Fin m → E) (σ : Fin m → Bool) :
    ∃ (cσ : ℝ) (uσ : E), ∀ x ∈ ClosedSignCell w b σ,
      relu1Layer c u a b w x = cσ + inner ℝ uσ x := by
  refine ⟨c + ∑ i : Fin m, if σ i then a i * b i else 0,
    u + ∑ i : Fin m, if σ i then a i • w i else 0, fun x hx => ?_⟩
  unfold relu1Layer
  rw [inner_add_left, sum_inner]
  have hterm : ∀ i : Fin m,
      a i * max (inner ℝ (w i) x + b i) 0 =
        (if σ i then a i * b i else 0) + inner ℝ (if σ i then a i • w i else 0) x := fun i => by
    have hi := hx i
    cases hσ : σ i
    · simp only [hσ, Bool.false_eq_true, ↓reduceIte, inner_zero_left, add_zero] at hi ⊢
      rw [max_eq_right hi, mul_zero]
    · simp only [hσ, ↓reduceIte] at hi ⊢
      rw [max_eq_left hi, real_inner_smul_left]; ring
  simp_rw [hterm, Finset.sum_add_distrib]; ring

/-- For every sign pattern `σ`, `{x ∈ ClosedSignCell w b σ | 0 < relu1Layer ... x}` is convex. -/
theorem relu1Layer_pos_on_signCell_convex {m : ℕ} (c : ℝ) (u : E) (a b : Fin m → ℝ)
    (w : Fin m → E) (σ : Fin m → Bool) :
    Convex ℝ {x : E | x ∈ ClosedSignCell w b σ ∧ 0 < relu1Layer c u a b w x} := by
  obtain ⟨cσ, uσ, haff⟩ := relu1Layer_eq_affine_on_signCell c u a b w σ
  intro x hx y hy t₁ t₂ ht₁ ht₂ hsum
  have hcell : t₁ • x + t₂ • y ∈ ClosedSignCell w b σ := fun i => by
    have hxi := hx.1 i; have hyi := hy.1 i
    have hlin : inner ℝ (w i) (t₁ • x + t₂ • y) + b i =
        t₁ * (inner ℝ (w i) x + b i) + t₂ * (inner ℝ (w i) y + b i) := by
      rw [inner_add_right, real_inner_smul_right, real_inner_smul_right]
      linear_combination -b i * hsum
    cases hσ : σ i <;> simp only [hσ, Bool.false_eq_true, ↓reduceIte] at hxi hyi ⊢ <;>
      rw [hlin] <;> nlinarith
  refine ⟨hcell, ?_⟩
  rw [haff _ hcell, inner_add_right, real_inner_smul_right, real_inner_smul_right]
  have hpx : 0 < cσ + inner ℝ uσ x := haff x hx.1 ▸ hx.2
  have hpy : 0 < cσ + inner ℝ uσ y := haff y hy.1 ▸ hy.2
  have hrew : cσ + (t₁ * inner ℝ uσ x + t₂ * inner ℝ uσ y) =
      t₁ * (cσ + inner ℝ uσ x) + t₂ * (cσ + inner ℝ uσ y) := by linear_combination -cσ * hsum
  rw [hrew]
  rcases eq_or_lt_of_le ht₁ with rfl | ht₁p
  · have : t₂ = 1 := by linarith
    rw [zero_mul, zero_add, this, one_mul]; exact hpy
  · linarith [mul_pos ht₁p hpx, mul_nonneg ht₂ hpy.le]

/-- Elementary algebraic avoidance: any finite set of nonzero vectors admits a direction
non-orthogonal to all of them. -/
theorem exists_vec_not_ortho_all {ι : Type*} [DecidableEq ι] (s : Finset ι) (w : ι → E)
    (hw : ∀ i ∈ s, w i ≠ 0) :
    ∃ v : E, ∀ i ∈ s, inner ℝ (w i) v ≠ 0 := by
  induction s using Finset.induction_on with
  | empty => exact ⟨0, by simp⟩
  | @insert j s hjs ih =>
    obtain ⟨v₀, hv₀⟩ := ih fun i hi => hw i (Finset.mem_insert_of_mem hi)
    by_cases hj0 : inner ℝ (w j) v₀ ≠ 0
    · exact ⟨v₀, fun i hi => (Finset.mem_insert.mp hi).elim (fun h => h ▸ hj0) (hv₀ i)⟩
    · push Not at hj0
      have hwj_pos : 0 < inner ℝ (w j) (w j) := by
        rw [real_inner_self_eq_norm_sq]
        exact sq_pos_of_pos (norm_pos_iff.mpr (hw j (Finset.mem_insert_self j s)))
      let M : ℝ := 1 + ∑ i ∈ s, |inner ℝ (w i) (w j)| / |inner ℝ (w i) v₀|
      have hM_pos : 0 < M := by
        have := Finset.sum_nonneg (s := s) fun i _ =>
          div_nonneg (abs_nonneg (inner ℝ (w i) (w j))) (abs_nonneg (inner ℝ (w i) v₀))
        dsimp only [M]; linarith
      refine ⟨v₀ + M⁻¹ • w j, fun i hi => ?_⟩
      rcases Finset.mem_insert.mp hi with rfl | his
      · rw [inner_add_right, hj0, zero_add, real_inner_smul_right]
        exact (mul_pos (inv_pos.mpr hM_pos) hwj_pos).ne'
      · rw [inner_add_right, real_inner_smul_right]
        have hvi_pos : 0 < |inner ℝ (w i) v₀| := abs_pos.mpr (hv₀ i his)
        have hle := Finset.single_le_sum (f := fun k => |inner ℝ (w k) (w j)| / |inner ℝ (w k) v₀|)
          (fun k _ => div_nonneg (abs_nonneg _) (abs_nonneg _)) his
        have hmul_lt : M⁻¹ * |inner ℝ (w i) (w j)| < |inner ℝ (w i) v₀| := by
          rw [inv_mul_lt_iff₀ hM_pos]
          have : |inner ℝ (w i) (w j)| / |inner ℝ (w i) v₀| < M := by dsimp only [M]; linarith
          linarith [(div_lt_iff₀ hvi_pos).mp this]
        intro hzero
        have habs : |inner ℝ (w i) v₀| = M⁻¹ * |inner ℝ (w i) (w j)| := by
          rw [show inner ℝ (w i) v₀ = -(M⁻¹ * inner ℝ (w i) (w j)) by linarith,
            abs_neg, abs_mul, abs_of_pos (inv_pos.mpr hM_pos)]
        linarith

/-- Elementary open-ball hyperplane avoidance: every open ball `Metric.ball x₀ r` (`r > 0`)
contains a point avoiding finitely many proper affine hyperplanes. -/
theorem exists_ball_point_avoiding_hyperplanes {ι : Type*} [DecidableEq ι] (s : Finset ι)
    (w : ι → E) (b : ι → ℝ) (hw : ∀ i ∈ s, w i ≠ 0) (x₀ : E) {r : ℝ} (hr : 0 < r) :
    ∃ y ∈ Metric.ball x₀ r, ∀ i ∈ s, inner ℝ (w i) y + b i ≠ 0 := by
  by_cases hs : s.Nonempty
  · obtain ⟨v, hv⟩ := exists_vec_not_ortho_all s w hw
    obtain ⟨i₀, hi₀⟩ := hs
    have hvn_pos : 0 < ‖v‖ := norm_pos_iff.mpr fun h0 => hv i₀ hi₀ (by rw [h0, inner_zero_right])
    let s₁ : Finset ι := s.filter (fun i => inner ℝ (w i) x₀ + b i ≠ 0)
    let M : ℝ := 1 + (‖v‖ / r) + ∑ i ∈ s₁, |inner ℝ (w i) v| / |inner ℝ (w i) x₀ + b i|
    have hsum_nn : 0 ≤ ∑ i ∈ s₁, |inner ℝ (w i) v| / |inner ℝ (w i) x₀ + b i| :=
      Finset.sum_nonneg fun _ _ => div_nonneg (abs_nonneg _) (abs_nonneg _)
    have hvr_pos : 0 < ‖v‖ / r := div_pos hvn_pos hr
    have hM_pos : 0 < M := by dsimp only [M]; linarith
    refine ⟨x₀ + M⁻¹ • v, ?_, ?_⟩
    · rw [Metric.mem_ball, dist_eq_norm, add_sub_cancel_left, norm_smul, Real.norm_eq_abs,
        abs_of_pos (inv_pos.mpr hM_pos), inv_mul_lt_iff₀ hM_pos]
      linarith [(div_lt_iff₀ hr).mp (show ‖v‖ / r < M by dsimp only [M]; linarith)]
    · intro i hi
      rw [inner_add_right, real_inner_smul_right]
      by_cases h0 : inner ℝ (w i) x₀ + b i = 0
      · rw [show inner ℝ (w i) x₀ + M⁻¹ * inner ℝ (w i) v + b i = M⁻¹ * inner ℝ (w i) v by linarith]
        exact mul_ne_zero (inv_pos.mpr hM_pos).ne' (hv i hi)
      · have hi1 : i ∈ s₁ := Finset.mem_filter.mpr ⟨hi, h0⟩
        have hle := Finset.single_le_sum (f := fun k => |inner ℝ (w k) v| / |inner ℝ (w k) x₀ + b k|)
          (fun _ _ => div_nonneg (abs_nonneg _) (abs_nonneg _)) hi1
        have hmul_lt : M⁻¹ * |inner ℝ (w i) v| < |inner ℝ (w i) x₀ + b i| := by
          rw [inv_mul_lt_iff₀ hM_pos]
          linarith [(div_lt_iff₀ (abs_pos.mpr h0)).mp (show |inner ℝ (w i) v| / |inner ℝ (w i) x₀ + b i| < M by dsimp only [M]; linarith)]
        intro hzero
        have habs : |inner ℝ (w i) x₀ + b i| = M⁻¹ * |inner ℝ (w i) v| := by
          rw [show inner ℝ (w i) x₀ + b i = -(M⁻¹ * inner ℝ (w i) v) by linarith,
            abs_neg, abs_mul, abs_of_pos (inv_pos.mpr hM_pos)]
        linarith
  · rw [Finset.not_nonempty_iff_eq_empty] at hs; subst hs
    exact ⟨x₀, Metric.mem_ball_self hr, by simp⟩

/-- **Arbitrary-Dimension `ℝ^d` 1-Layer ReLU Disconnected-Island Capacity Wall:**
any `N` pairwise-disconnected positive decision islands of a 1-hidden-layer ReLU MLP on `E`
satisfy `N ≤ zaslavskySum m (Module.finrank ℝ E)`. -/
theorem relu1Layer_disconnected_islands_le_zaslavsky [FiniteDimensional ℝ E] {m N : ℕ}
    (c : ℝ) (u : E) (a b : Fin m → ℝ) (w : Fin m → E) (pts : Fin N → E)
    (hpos : ∀ k : Fin N, 0 < relu1Layer c u a b w (pts k))
    (hdisconn : ∀ j k : Fin N, j ≠ k →
      ¬ CellJoined (fun x => @decide (0 < relu1Layer c u a b w x) (Classical.propDecidable _))
          true (pts j) (pts k)) :
    N ≤ zaslavskySum m (Module.finrank ℝ E) := by
  classical
  let D : E → Bool := fun x => @decide (0 < relu1Layer c u a b w x) (Classical.propDecidable _)
  let act : Finset (Fin m) := Finset.univ.filter fun i => w i ≠ 0
  have hopen : IsOpen (DecisionCell D true) := by
    have : DecisionCell D true = (relu1Layer c u a b w) ⁻¹' Set.Ioi 0 := by ext x; simp [DecisionCell, D]
    rw [this]; exact isOpen_Ioi.preimage (relu1Layer_continuous c u a b w)
  have hex_int : ∀ k : Fin N, ∃ y : E,
      CellJoined D true (pts k) y ∧ 0 < relu1Layer c u a b w y ∧
      ∀ i ∈ act, inner ℝ (w i) y + b i ≠ 0 := fun k => by
    obtain ⟨r, hr, hball⟩ := Metric.isOpen_iff.mp hopen (pts k) (by simp [DecisionCell, D, hpos k])
    obtain ⟨y, hy_ball, hy_avoid⟩ := exists_ball_point_avoiding_hyperplanes act w b
      (fun _ hi => (Finset.mem_filter.mp hi).2) (pts k) hr
    have hj := ((convex_ball (pts k) r).isPathConnected ⟨pts k, Metric.mem_ball_self hr⟩).joinedIn
      (pts k) (Metric.mem_ball_self hr) y hy_ball
    exact ⟨y, hj.mono hball, by simpa [DecisionCell, D] using hball hy_ball, hy_avoid⟩
  choose y hy_join hy_pos hy_avoid using hex_int
  let kAct : ℕ := act.card
  let eAct : Fin kAct ≃ {i : Fin m // i ∈ act} := (Fintype.equivFinOfCardEq (Fintype.card_coe act)).symm
  let wAct : Fin kAct → E := fun j => w (eAct j).1
  let bAct : Fin kAct → ℝ := fun j => b (eAct j).1
  let sig : Fin N → (Fin kAct → Bool) := fun p j => decide (0 < inner ℝ (wAct j) (y p) + bAct j)
  have hsig_inj : Function.Injective sig := fun p₁ p₂ hEq => by_contra fun hne => by
    let σFull : Fin m → Bool := fun i => decide (0 ≤ inner ℝ (w i) (y p₁) + b i)
    have hp1 : y p₁ ∈ ClosedSignCell w b σFull := fun i => by
      dsimp only [σFull]
      by_cases h : 0 ≤ inner ℝ (w i) (y p₁) + b i
      · simp [h]
      · simp [h]; linarith
    have hp2 : y p₂ ∈ ClosedSignCell w b σFull := fun i => by
      dsimp only [σFull]
      by_cases hact : i ∈ act
      · let j := eAct.symm ⟨i, hact⟩
        have hsig_j := congrFun hEq j
        have hj_eq : (eAct j).1 = i := congrArg Subtype.val (eAct.apply_symm_apply ⟨i, hact⟩)
        simp only [sig, wAct, bAct, hj_eq] at hsig_j
        by_cases h1 : 0 < inner ℝ (w i) (y p₁) + b i
        · have h2 : 0 < inner ℝ (w i) (y p₂) + b i :=
            of_decide_eq_true (hsig_j ▸ decide_eq_true h1)
          simp [h1.le, h2.le]
        · have hlt1 : inner ℝ (w i) (y p₁) + b i < 0 := lt_of_le_of_ne (not_lt.mp h1) (hy_avoid p₁ i hact)
          have h2 : ¬ 0 < inner ℝ (w i) (y p₂) + b i :=
            of_decide_eq_false (hsig_j ▸ decide_eq_false h1)
          have hlt2 : inner ℝ (w i) (y p₂) + b i < 0 := lt_of_le_of_ne (not_lt.mp h2) (hy_avoid p₂ i hact)
          simp [not_le.mpr hlt1, hlt2.le]
      · have hw0 : w i = 0 := by_contra fun h => hact (Finset.mem_filter.mpr ⟨Finset.mem_univ i, h⟩)
        simp only [hw0, inner_zero_left, zero_add]
        by_cases hbi : 0 ≤ b i
        · simp [hbi]
        · simp [hbi]; linarith
    have hjoin_y : CellJoined D true (y p₁) (y p₂) :=
      (((relu1Layer_pos_on_signCell_convex c u a b w σFull).isPathConnected
        ⟨y p₁, hp1, hy_pos p₁⟩).joinedIn (y p₁) ⟨hp1, hy_pos p₁⟩ (y p₂) ⟨hp2, hy_pos p₂⟩).mono
        fun z hz => by simp [DecisionCell, D, hz.2]
    exact hdisconn p₁ p₂ hne
      (cellJoined_trans (hy_join p₁) (cellJoined_trans hjoin_y (cellJoined_symm (hy_join p₂))))
  let S : Finset (Fin kAct → Bool) := Finset.univ.image sig
  have hS_card : S.card = N := by rw [Finset.card_image_of_injective _ hsig_inj, Finset.card_fin]
  have hS_real : ∀ σ ∈ S, ∃ x : E,
      ∀ j : Fin kAct, if σ j then 0 < inner ℝ (wAct j) x + bAct j else inner ℝ (wAct j) x + bAct j < 0 := by
    intro σ hσ; obtain ⟨p, _, rfl⟩ := Finset.mem_image.mp hσ
    refine ⟨y p, fun j => ?_⟩
    dsimp only [sig]; by_cases h : 0 < inner ℝ (wAct j) (y p) + bAct j
    · simp [h]
    · simp only [h, decide_false, Bool.false_eq_true, ↓reduceIte]
      exact lt_of_le_of_ne (not_lt.mp h) (hy_avoid p (eAct j).1 (eAct j).2)
  exact le_trans (hS_card ▸ zaslavsky_inner_product_bound kAct (Module.finrank ℝ E) le_rfl wAct bAct S hS_real)
    (zaslavskySum_mono_left ((Finset.card_le_univ act).trans_eq (Fintype.card_fin m)) (Module.finrank ℝ E))

/-- Strict open chamber bound for any 1-layer ReLU network in `E` (`dim E = d`). -/
theorem relu1Layer_strict_chambers_le_zaslavsky [FiniteDimensional ℝ E] {m : ℕ}
    (w : Fin m → E) (b : Fin m → ℝ) (S : Finset (Fin m → Bool))
    (hS : ∀ σ ∈ S, ∃ x : E,
      ∀ i : Fin m, if σ i then 0 < inner ℝ (w i) x + b i else inner ℝ (w i) x + b i < 0) :
    S.card ≤ zaslavskySum m (Module.finrank ℝ E) :=
  zaslavsky_inner_product_bound m (Module.finrank ℝ E) le_rfl w b S hS

end ReLUArbitraryDimWall



/-! ### II.3 Simplicial Čech Nerve `f`-Vector & Euler Characteristic -/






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

/-- **Annular Decision Cells Have Euler Characteristic `χ = 0` (`HollowCycleNerveTheory` Bridge):** -/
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



/-! ### II.4 Finite Stone-Quotient Collapse & Zaslavsky Polyhedral ROBDD Compression -/

section FiniteStoneZaslavskyROBDDSection
open Function Set Topology





/-! ## Section 1: Finite Stone-Quotient Collapse -/

section FiniteStoneCollapse

private lemma stonePoint_finset_inf_eq_true {B : Type*} [BooleanAlgebra B]
    (p : StoneSpectrum B) {ι : Type*} (s : Finset ι) (f : ι → B)
    (hf : ∀ i ∈ s, p (f i) = true) :
    p (s.inf f) = true := by
  classical
  induction s using Finset.induction_on with
  | empty => simp
  | @insert a s _ ih =>
    rw [Finset.inf_insert, map_inf, hf a (Finset.mem_insert_self a s),
      ih fun i hi => hf i (Finset.mem_insert_of_mem hi)]
    rfl

/-- Every Stone point of a finite concrete Boolean guard algebra is realized by an actual point
of the carrier `X`, making `guardQuotientStoneEmbedding B` surjective. -/
theorem guardQuotientStoneEmbedding_surjective {X : Type*} (B : ConcreteGuardAlgebra X)
    [Finite B] :
    Function.Surjective (guardQuotientStoneEmbedding B) := by
  classical
  letI : Fintype B := Fintype.ofFinite B
  intro p
  let A : B := Finset.univ.inf fun U : B => if p U = true then U else Uᶜ
  have hpA : p A = true := by
    apply stonePoint_finset_inf_eq_true p Finset.univ
    intro U _
    by_cases hU : p U = true
    · simp [hU]
    · simp [hU]
  obtain ⟨x, hxA⟩ := guard_nonempty_of_stone_true B p A hpA
  have hxAll : ∀ U : B, x ∈ ((if p U = true then U else Uᶜ : B) : Set X) := fun U =>
    (mem_finset_inf_guard B Finset.univ (fun V : B => if p V = true then V else Vᶜ) x).1 hxA U
      (Finset.mem_univ U)
  refine ⟨guardQuotientMap B x, ?_⟩
  rw [guardQuotientStoneEmbedding_mk]
  apply BoundedLatticeHom.ext
  intro U
  have hxU := hxAll U
  by_cases hU : p U = true
  · simp only [hU, ↓reduceIte] at hxU
    rw [hU]
    exact (stoneEvaluation_apply_true_iff B x U).2 hxU
  · have hUf : p U = false := Bool.eq_false_iff.mpr hU
    rw [if_neg hU] at hxU
    rw [hUf]
    exact Bool.eq_false_iff.mpr fun htrue =>
      hxU ((stoneEvaluation_apply_true_iff B x U).1 htrue)

/-- **Finite Stone-Quotient Collapse (`GuardQuotient B ≃ StoneSpectrum B`):**
For any finite concrete guard algebra `B`, the realized guard quotient is canonically equivalent
to the full Stone spectrum of `B`. -/
noncomputable def guardQuotientStoneEquiv {X : Type*} (B : ConcreteGuardAlgebra X) [Finite B] :
    GuardQuotient B ≃ StoneSpectrum B :=
  Equiv.ofBijective (guardQuotientStoneEmbedding B)
    ⟨(guardQuotientStoneEmbedding B).injective, guardQuotientStoneEmbedding_surjective B⟩

@[simp] theorem guardQuotientStoneEquiv_apply {X : Type*} (B : ConcreteGuardAlgebra X) [Finite B]
    (q : GuardQuotient B) :
    guardQuotientStoneEquiv B q = guardQuotientStoneEmbedding B q := rfl

@[simp] theorem guardQuotientStoneEquiv_mk {X : Type*} (B : ConcreteGuardAlgebra X) [Finite B]
    (x : X) :
    guardQuotientStoneEquiv B (guardQuotientMap B x) = stoneEvaluation B x := rfl

/-- Cardinality of the Stone spectrum equals cardinality of the realized guard quotient. -/
theorem card_stoneSpectrum_eq_card_guardQuotient {X : Type*} (B : ConcreteGuardAlgebra X)
    [Finite B] :
    Nat.card (StoneSpectrum B) = Nat.card (GuardQuotient B) :=
  (Nat.card_congr (guardQuotientStoneEquiv B)).symm

/-- Cardinality of a finite concrete guard algebra equals `2 ^ Nat.card (GuardQuotient B)`. -/
theorem card_concreteGuardAlgebra_eq_two_pow_card_guardQuotient {X : Type*}
    (B : ConcreteGuardAlgebra X) [Finite B] :
    Nat.card B = 2 ^ Nat.card (GuardQuotient B) := by
  classical
  letI : Finite (GuardQuotient B) := (finite_guardAlgebra_iff_guardQuotient B).1 inferInstance
  letI : Fintype (GuardQuotient B) := Fintype.ofFinite (GuardQuotient B)
  let eBool : Set (GuardQuotient B) ≃ (GuardQuotient B → Bool) :=
    { toFun := fun S q => decide (q ∈ S)
      invFun := fun f => {q | f q = true}
      left_inv := fun S => by ext q; simp
      right_inv := fun f => by funext q; simp }
  calc
    Nat.card B = Nat.card (Set (GuardQuotient B)) :=
      Nat.card_congr (finiteGuardPowersetEquiv B)
    _ = Nat.card (GuardQuotient B → Bool) := Nat.card_congr eBool
    _ = Fintype.card (GuardQuotient B → Bool) := Nat.card_eq_fintype_card
    _ = 2 ^ Fintype.card (GuardQuotient B) := by
      rw [Fintype.card_fun, Fintype.card_bool]
    _ = 2 ^ Nat.card (GuardQuotient B) := by rw [Nat.card_eq_fintype_card]

end FiniteStoneCollapse

/-! ## Section 2: Hyperplane-Arrangement Guard Algebra & Zaslavsky ROBDD Compression -/

section HyperplaneGuardAlgebra

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Complement of the finite affine hyperplane arrangement `{⟨w_i, x⟩ + b_i = 0}_{i < m}` in `E`. -/
abbrev HyperplaneComplement {m : ℕ} (w : Fin m → E) (b : Fin m → ℝ) : Type _ :=
  {x : E // ∀ i : Fin m, inner ℝ (w i) x + b i ≠ 0}

/-- Exact strict sign profile of a point in `HyperplaneComplement w b`. -/
noncomputable def signProfile {m : ℕ} (w : Fin m → E) (b : Fin m → ℝ)
    (x : HyperplaneComplement w b) : Fin m → Bool :=
  fun i => @decide (0 < inner ℝ (w i) x.1 + b i) (Classical.propDecidable _)

/-- Pullback bounded-lattice homomorphism from Boolean functions on `Fin m → Bool` to subsets of
`HyperplaneComplement w b`. -/
noncomputable def signPreimageHom {m : ℕ} (w : Fin m → E) (b : Fin m → ℝ) :
    BoundedLatticeHom (Set (Fin m → Bool)) (Set (HyperplaneComplement w b)) where
  toFun S := signProfile w b ⁻¹' S
  map_sup' _ _ := rfl
  map_inf' _ _ := rfl
  map_top' := rfl
  map_bot' := rfl

/-- The concrete Boolean guard algebra generated by the `m` affine hyperplane sign predicates on
`HyperplaneComplement w b`. -/
noncomputable def hyperplaneGuardAlgebra {m : ℕ} (w : Fin m → E) (b : Fin m → ℝ) :
    ConcreteGuardAlgebra (HyperplaneComplement w b) :=
  (⊤ : BooleanSubalgebra (Set (Fin m → Bool))).map (signPreimageHom w b)

/-- Every hyperplane-arrangement guard algebra is finite (image of the finite algebra
`Set (Fin m → Bool)`). -/
instance hyperplaneGuardAlgebra_finite {m : ℕ} (w : Fin m → E) (b : Fin m → ℝ) :
    Finite (hyperplaneGuardAlgebra w b) :=
  Finite.Set.subset (Set.range (signPreimageHom w b)) fun _ ⟨S, _, hS⟩ => ⟨S, hS⟩

/-- Two points of `HyperplaneComplement w b` are guard-equivalent under `hyperplaneGuardAlgebra w b`
if and only if they share the exact same sign profile `signProfile w b`. -/
theorem hyperplaneGuardRel_iff_signProfile_eq {m : ℕ} (w : Fin m → E) (b : Fin m → ℝ)
    (x y : HyperplaneComplement w b) :
    GuardRel (hyperplaneGuardAlgebra w b) x y ↔ signProfile w b x = signProfile w b y := by
  constructor
  · intro h
    let U : hyperplaneGuardAlgebra w b :=
      ⟨signPreimageHom w b {signProfile w b x}, ⟨{signProfile w b x}, trivial, rfl⟩⟩
    have hxU : x ∈ (U : Set (HyperplaneComplement w b)) := rfl
    have hyU : y ∈ (U : Set (HyperplaneComplement w b)) := (h U).1 hxU
    exact (Set.mem_singleton_iff.mp hyU).symm
  · intro hxy U
    rcases U.2 with ⟨S, _, hS⟩
    have hmem : ∀ z : HyperplaneComplement w b,
        z ∈ (U : Set (HyperplaneComplement w b)) ↔ signProfile w b z ∈ S := fun z => by
      change z ∈ (U : Set (HyperplaneComplement w b)) ↔ z ∈ signPreimageHom w b S
      rw [hS]
    rw [hmem x, hmem y, hxy]

/-- Canonical bijection between the realized guard quotient of `hyperplaneGuardAlgebra w b` and
the realized range of `signProfile w b`. -/
noncomputable def hyperplaneGuardQuotient_equiv_signProfileRange {m : ℕ}
    (w : Fin m → E) (b : Fin m → ℝ) :
    GuardQuotient (hyperplaneGuardAlgebra w b) ≃ Set.range (signProfile w b) where
  toFun := Quotient.lift (fun x => ⟨signProfile w b x, x, rfl⟩)
    (fun x y h => Subtype.ext ((hyperplaneGuardRel_iff_signProfile_eq w b x y).1 h))
  invFun σ := guardQuotientMap (hyperplaneGuardAlgebra w b) σ.2.choose
  left_inv q := by
    induction q using Quotient.inductionOn with
    | _ x =>
      exact Quotient.sound ((hyperplaneGuardRel_iff_signProfile_eq w b _ x).2
        (Exists.choose_spec (⟨x, rfl⟩ : signProfile w b x ∈ Set.range (signProfile w b))))
  right_inv σ := Subtype.ext σ.2.choose_spec

/-- Strict sign inequalities characterized by `signProfile w b`. -/
theorem signProfile_strict_ineq {m : ℕ} (w : Fin m → E) (b : Fin m → ℝ)
    (x : HyperplaneComplement w b) (i : Fin m) :
    if signProfile w b x i then 0 < inner ℝ (w i) x.1 + b i
    else inner ℝ (w i) x.1 + b i < 0 := by
  classical
  unfold signProfile
  by_cases h : 0 < inner ℝ (w i) x.1 + b i
  · simp [h]
  · simp only [h, decide_false, Bool.false_eq_true, ↓reduceIte]
    exact lt_of_le_of_ne (not_lt.mp h) (x.2 i)

/-- **Stone–Zaslavsky Compression Law (Part 1: Stone-Quotient Cardinality Collapse):**
The Stone spectrum of `hyperplaneGuardAlgebra w b` has the exact same cardinality as its realized
guard quotient. -/
theorem hyperplaneGuard_card_stoneSpectrum_eq_card_quotient [FiniteDimensional ℝ E] {m : ℕ}
    (w : Fin m → E) (b : Fin m → ℝ) :
    Nat.card (StoneSpectrum (hyperplaneGuardAlgebra w b)) =
      Nat.card (GuardQuotient (hyperplaneGuardAlgebra w b)) :=
  card_stoneSpectrum_eq_card_guardQuotient (hyperplaneGuardAlgebra w b)

/-- **Stone–Zaslavsky Compression Law (Part 2: Guard-Quotient Zaslavsky Wall):**
The realized guard quotient of `hyperplaneGuardAlgebra w b` has at most
`zaslavskySum m (Module.finrank ℝ E)` chambers. -/
theorem hyperplaneGuard_card_quotient_le_zaslavsky [FiniteDimensional ℝ E] {m : ℕ}
    (w : Fin m → E) (b : Fin m → ℝ) :
    Nat.card (GuardQuotient (hyperplaneGuardAlgebra w b)) ≤
      zaslavskySum m (Module.finrank ℝ E) := by
  classical
  let S : Finset (Fin m → Bool) :=
    Finset.univ.filter fun σ => σ ∈ Set.range (signProfile w b)
  have hcard : Nat.card (GuardQuotient (hyperplaneGuardAlgebra w b)) = S.card := by
    calc
      Nat.card (GuardQuotient (hyperplaneGuardAlgebra w b))
          = Nat.card (Set.range (signProfile w b)) :=
        Nat.card_congr (hyperplaneGuardQuotient_equiv_signProfileRange w b)
      _ = Fintype.card {σ : Fin m → Bool // σ ∈ Set.range (signProfile w b)} :=
        Nat.card_eq_fintype_card
      _ = S.card := by
        simpa [S] using
          (Fintype.card_subtype (p := fun σ : Fin m → Bool => σ ∈ Set.range (signProfile w b)))
  rw [hcard]
  apply relu1Layer_strict_chambers_le_zaslavsky w b S
  intro σ hσ
  obtain ⟨x, rfl⟩ := (Finset.mem_filter.mp hσ).2
  exact ⟨x.1, fun i => signProfile_strict_ineq w b x i⟩

/-- **Stone–Zaslavsky Compression Law (Part 3: Stone-Spectrum Zaslavsky Wall):**
The Stone spectrum of `hyperplaneGuardAlgebra w b` has cardinality at most
`zaslavskySum m (Module.finrank ℝ E)`. -/
theorem hyperplaneGuard_card_stoneSpectrum_le_zaslavsky [FiniteDimensional ℝ E] {m : ℕ}
    (w : Fin m → E) (b : Fin m → ℝ) :
    Nat.card (StoneSpectrum (hyperplaneGuardAlgebra w b)) ≤
      zaslavskySum m (Module.finrank ℝ E) := by
  rw [hyperplaneGuard_card_stoneSpectrum_eq_card_quotient]
  exact hyperplaneGuard_card_quotient_le_zaslavsky w b

/-- **Stone–Zaslavsky Compression Law (Part 4: Exact ROBDD Powerset Size):**
The Boolean algebra `hyperplaneGuardAlgebra w b` has exact cardinality
`2 ^ Nat.card (GuardQuotient (hyperplaneGuardAlgebra w b))`. -/
theorem hyperplaneGuard_card_algebra_eq_two_pow_quotient [FiniteDimensional ℝ E] {m : ℕ}
    (w : Fin m → E) (b : Fin m → ℝ) :
    Nat.card (hyperplaneGuardAlgebra w b) =
      2 ^ Nat.card (GuardQuotient (hyperplaneGuardAlgebra w b)) :=
  card_concreteGuardAlgebra_eq_two_pow_card_guardQuotient (hyperplaneGuardAlgebra w b)

/-- **Stone–Zaslavsky Compression Law (Part 5: Polyhedral ROBDD Compression Wall):**
The number of distinct guard predicates in `hyperplaneGuardAlgebra w b` is compressed from `2 ^ 2^m`
to at most `2 ^ zaslavskySum m (Module.finrank ℝ E)`. -/
theorem hyperplaneGuard_card_algebra_le_two_pow_zaslavsky [FiniteDimensional ℝ E] {m : ℕ}
    (w : Fin m → E) (b : Fin m → ℝ) :
    Nat.card (hyperplaneGuardAlgebra w b) ≤
      2 ^ zaslavskySum m (Module.finrank ℝ E) := by
  rw [hyperplaneGuard_card_algebra_eq_two_pow_quotient]
  exact Nat.pow_le_pow_right (by norm_num) (hyperplaneGuard_card_quotient_le_zaslavsky w b)

end HyperplaneGuardAlgebra

/-! ## Section 3: Clopen-Atom `π₀` Bijection (`LerayPi0Bijection` Bridge) -/

section ClopenPi0Bijection

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Membership in the canonical `classCell` of `guardQuotientMap _ x₀` is exact equality of
`signProfile w b`. -/
theorem mem_classCell_hyperplaneGuard_iff_signProfile_eq {m : ℕ}
    (w : Fin m → E) (b : Fin m → ℝ) (x₀ y : HyperplaneComplement w b) :
    y ∈ (classCell (hyperplaneGuardAlgebra w b)
        (guardQuotientMap (hyperplaneGuardAlgebra w b) x₀) : Set (HyperplaneComplement w b)) ↔
      signProfile w b y = signProfile w b x₀ := by
  rw [mem_classCell_iff]
  constructor
  · intro h
    exact (hyperplaneGuardRel_iff_signProfile_eq w b y x₀).1 (Quotient.exact h)
  · intro h
    exact Quotient.sound ((hyperplaneGuardRel_iff_signProfile_eq w b y x₀).2 h)

/-- Membership in `classCell` of `guardQuotientMap _ x₀` is equivalent to satisfying the `m`
strict linear inequalities determined by `signProfile w b x₀`. -/
theorem mem_classCell_hyperplaneGuard_iff_strict_signs {m : ℕ}
    (w : Fin m → E) (b : Fin m → ℝ) (x₀ y : HyperplaneComplement w b) :
    y ∈ (classCell (hyperplaneGuardAlgebra w b)
        (guardQuotientMap (hyperplaneGuardAlgebra w b) x₀) : Set (HyperplaneComplement w b)) ↔
      ∀ i : Fin m, if signProfile w b x₀ i then 0 < inner ℝ (w i) y.1 + b i
        else inner ℝ (w i) y.1 + b i < 0 := by
  rw [mem_classCell_hyperplaneGuard_iff_signProfile_eq]
  constructor
  · intro h i
    rw [← h]
    exact signProfile_strict_ineq w b y i
  · intro h
    funext i
    have hi := h i
    cases hs : signProfile w b x₀ i
    · simp only [hs, Bool.false_eq_true, ↓reduceIte] at hi
      simp [signProfile, not_lt.mpr hi.le]
    · simp only [hs, ↓reduceIte] at hi
      simp [signProfile, hi]

/-- Every canonical `classCell` of `hyperplaneGuardAlgebra w b` is open in
`HyperplaneComplement w b`. -/
theorem classCell_hyperplaneGuard_isOpen {m : ℕ} (w : Fin m → E) (b : Fin m → ℝ)
    (q : GuardQuotient (hyperplaneGuardAlgebra w b)) :
    IsOpen (classCell (hyperplaneGuardAlgebra w b) q : Set (HyperplaneComplement w b)) := by
  induction q using Quotient.inductionOn with
  | _ x₀ =>
    change IsOpen (classCell (hyperplaneGuardAlgebra w b)
      (guardQuotientMap (hyperplaneGuardAlgebra w b) x₀) : Set (HyperplaneComplement w b))
    have heq :
        (classCell (hyperplaneGuardAlgebra w b)
            (guardQuotientMap (hyperplaneGuardAlgebra w b) x₀) : Set (HyperplaneComplement w b)) =
          ⋂ i : Fin m, {y : HyperplaneComplement w b |
            if signProfile w b x₀ i then 0 < inner ℝ (w i) y.1 + b i
            else inner ℝ (w i) y.1 + b i < 0} := by
      ext y
      simp only [Set.mem_iInter, Set.mem_setOf_eq]
      exact mem_classCell_hyperplaneGuard_iff_strict_signs w b x₀ y
    rw [heq]
    apply isOpen_iInter_of_finite
    intro i
    have hcont : Continuous (fun y : HyperplaneComplement w b => inner ℝ (w i) y.1 + b i) :=
      (continuous_const.inner continuous_subtype_val).add continuous_const
    cases hs : signProfile w b x₀ i
    · simpa [hs, Set.preimage, Set.Iio] using isOpen_Iio.preimage hcont
    · simpa [hs, Set.preimage, Set.Ioi] using isOpen_Ioi.preimage hcont

/-- Every guard `U : hyperplaneGuardAlgebra w b` decomposes as the disjoint union of the
canonical `classCell`s belonging to its quotient representation. -/
theorem hyperplaneGuard_eq_iUnion_classCell {m : ℕ} (w : Fin m → E) (b : Fin m → ℝ)
    (U : hyperplaneGuardAlgebra w b) :
    coverUnion (fun q : {q : GuardQuotient (hyperplaneGuardAlgebra w b) //
        quotientMembership (hyperplaneGuardAlgebra w b) U q} =>
      (classCell (hyperplaneGuardAlgebra w b) q.1 : Set (HyperplaneComplement w b))) =
      (U : Set (HyperplaneComplement w b)) := by
  ext x
  simp only [coverUnion, Set.mem_iUnion, Subtype.exists]
  constructor
  · rintro ⟨q, hqU, hxq⟩
    have hqx : guardQuotientMap (hyperplaneGuardAlgebra w b) x = q :=
      (mem_classCell_iff (hyperplaneGuardAlgebra w b) q x).1 hxq
    rw [← hqx] at hqU
    exact (quotientMembership_mk (hyperplaneGuardAlgebra w b) U x).1 hqU
  · intro hxU
    refine ⟨guardQuotientMap (hyperplaneGuardAlgebra w b) x,
      (quotientMembership_mk (hyperplaneGuardAlgebra w b) U x).2 hxU,
      mem_own_classCell (hyperplaneGuardAlgebra w b) x⟩

/-- Every guard element `U : hyperplaneGuardAlgebra w b` is open in `HyperplaneComplement w b`. -/
theorem hyperplaneGuard_isOpen {m : ℕ} (w : Fin m → E) (b : Fin m → ℝ)
    (U : hyperplaneGuardAlgebra w b) :
    IsOpen (U : Set (HyperplaneComplement w b)) := by
  rw [← hyperplaneGuard_eq_iUnion_classCell w b U]
  exact isOpen_iUnion fun q => classCell_hyperplaneGuard_isOpen w b q.1

/-- Every guard element `U : hyperplaneGuardAlgebra w b` is clopen in `HyperplaneComplement w b`. -/
theorem hyperplaneGuard_isClopen {m : ℕ} (w : Fin m → E) (b : Fin m → ℝ)
    (U : hyperplaneGuardAlgebra w b) :
    IsClopen (U : Set (HyperplaneComplement w b)) :=
  ⟨by
      have hcompl : ((Uᶜ : hyperplaneGuardAlgebra w b) : Set (HyperplaneComplement w b)) =
          (U : Set (HyperplaneComplement w b))ᶜ := rfl
      have hopen : IsOpen ((U : Set (HyperplaneComplement w b))ᶜ) := by
        rw [← hcompl]
        exact hyperplaneGuard_isOpen w b Uᶜ
      simpa [compl_compl] using hopen.isClosed_compl,
   hyperplaneGuard_isOpen w b U⟩

/-- Every canonical `classCell` of `hyperplaneGuardAlgebra w b` is clopen in
`HyperplaneComplement w b`. -/
theorem classCell_hyperplaneGuard_isClopen {m : ℕ} (w : Fin m → E) (b : Fin m → ℝ)
    (q : GuardQuotient (hyperplaneGuardAlgebra w b)) :
    IsClopen (classCell (hyperplaneGuardAlgebra w b) q : Set (HyperplaneComplement w b)) :=
  hyperplaneGuard_isClopen w b (classCell (hyperplaneGuardAlgebra w b) q)

/-- Every canonical `classCell` of `hyperplaneGuardAlgebra w b` is path-connected via straight-line
convex segments inside `HyperplaneComplement w b`. -/
theorem classCell_hyperplaneGuard_isPathConnected {m : ℕ} (w : Fin m → E) (b : Fin m → ℝ)
    (q : GuardQuotient (hyperplaneGuardAlgebra w b)) :
    IsPathConnected (classCell (hyperplaneGuardAlgebra w b) q : Set (HyperplaneComplement w b)) := by
  induction q using Quotient.inductionOn with
  | _ x₀ =>
    refine ⟨x₀, mem_own_classCell (hyperplaneGuardAlgebra w b) x₀, fun y hy => ?_⟩
    have hx₀_signs : ∀ i : Fin m,
        if signProfile w b x₀ i then 0 < inner ℝ (w i) x₀.1 + b i
        else inner ℝ (w i) x₀.1 + b i < 0 := fun i => signProfile_strict_ineq w b x₀ i
    have hy_signs : ∀ i : Fin m,
        if signProfile w b x₀ i then 0 < inner ℝ (w i) y.1 + b i
        else inner ℝ (w i) y.1 + b i < 0 :=
      (mem_classCell_hyperplaneGuard_iff_strict_signs w b x₀ y).1 hy
    let segE : unitInterval → E := fun t => (1 - (t : ℝ)) • x₀.1 + (t : ℝ) • y.1
    have hseg_signs : ∀ (t : unitInterval) (i : Fin m),
        if signProfile w b x₀ i then 0 < inner ℝ (w i) (segE t) + b i
        else inner ℝ (w i) (segE t) + b i < 0 := by
      intro t i
      have ht0 : 0 ≤ (t : ℝ) := t.2.1
      have ht1 : 0 ≤ 1 - (t : ℝ) := sub_nonneg.mpr t.2.2
      have hlin : inner ℝ (w i) (segE t) + b i =
          (1 - (t : ℝ)) * (inner ℝ (w i) x₀.1 + b i) +
            (t : ℝ) * (inner ℝ (w i) y.1 + b i) := by
        dsimp only [segE]
        rw [inner_add_right, real_inner_smul_right, real_inner_smul_right]
        ring
      have hxi := hx₀_signs i
      have hyi := hy_signs i
      cases hs : signProfile w b x₀ i
      · simp only [hs, Bool.false_eq_true, ↓reduceIte] at hxi hyi ⊢
        rw [hlin]
        rcases eq_or_lt_of_le ht0 with ht0eq | ht0pos
        · rw [← ht0eq]; linarith
        · nlinarith
      · simp only [hs, ↓reduceIte] at hxi hyi ⊢
        rw [hlin]
        rcases eq_or_lt_of_le ht0 with ht0eq | ht0pos
        · rw [← ht0eq]; linarith
        · nlinarith
    have hseg_ne : ∀ (t : unitInterval) (i : Fin m), inner ℝ (w i) (segE t) + b i ≠ 0 := by
      intro t i
      have hti := hseg_signs t i
      cases hs : signProfile w b x₀ i <;> simp only [hs, Bool.false_eq_true, ↓reduceIte] at hti
      · exact hti.ne
      · exact hti.ne'
    let γ : Path x₀ y :=
      { toFun := fun t => ⟨segE t, hseg_ne t⟩
        continuous_toFun := by
          refine Continuous.subtype_mk ?_ _
          exact ((continuous_const.sub continuous_subtype_val).smul continuous_const).add
            (continuous_subtype_val.smul continuous_const)
        source' := Subtype.ext (by simp [segE])
        target' := Subtype.ext (by simp [segE]) }
    refine ⟨γ, fun t => ?_⟩
    exact (mem_classCell_hyperplaneGuard_iff_strict_signs w b x₀ (γ t)).2 (hseg_signs t)

/-- **Clopen-Atom `π₀` Bijection (`hyperplaneGuard_representation_equiv_pathComponents`):**
For every guard `U : hyperplaneGuardAlgebra w b`, the set of realized quotient atoms contained
in `U` is canonically in bijection with the topological path components `Quot (PathRel U)`. -/
noncomputable def hyperplaneGuard_representation_equiv_pathComponents {m : ℕ}
    (w : Fin m → E) (b : Fin m → ℝ) (U : hyperplaneGuardAlgebra w b) :
    {q : GuardQuotient (hyperplaneGuardAlgebra w b) //
      quotientMembership (hyperplaneGuardAlgebra w b) U q} ≃
      Quot (PathRel (U : Set (HyperplaneComplement w b))) := by
  let B := hyperplaneGuardAlgebra w b
  let I := {q : GuardQuotient B // quotientMembership B U q}
  let C : I → Set (HyperplaneComplement w b) :=
    fun q => (classCell B q.1 : Set (HyperplaneComplement w b))
  have hcoverRel_eq : ∀ q₁ q₂ : I, CoverRel C q₁ q₂ → q₁ = q₂ := by
    intro q₁ q₂ hrel
    induction hrel with
    | refl => rfl
    | @tail a c _ hac ih =>
      rcases hac with ⟨z, hza, hzc⟩
      exact ih.trans (Subtype.ext (classCell_membership_unique B hza hzc))
  let eQuot : I ≃ Quot (CoverRel C) :=
    { toFun := Quot.mk (CoverRel C)
      invFun := Quot.lift id (fun _ _ h => hcoverRel_eq _ _ h)
      left_inv := fun _ => rfl
      right_inv := fun q => Quot.inductionOn q fun _ => rfl }
  have hne : ∀ q : I, (C q).Nonempty := fun q => classCell_nonempty B q.1
  have hopen : ∀ q : I, IsOpen (C q) := fun q => classCell_hyperplaneGuard_isOpen w b q.1
  have hpc : ∀ q : I, IsPathConnected (C q) :=
    fun q => classCell_hyperplaneGuard_isPathConnected w b q.1
  have hunion : coverUnion C = (U : Set (HyperplaneComplement w b)) :=
    hyperplaneGuard_eq_iUnion_classCell w b U
  exact eQuot.trans
    ((open_cover_components_equiv_pathComponents C hne hopen hpc).trans
      (Equiv.cast (by rw [hunion])))

/-- Exact path-component count of any guard `U : hyperplaneGuardAlgebra w b`: the number of
topological path components of `U` equals the number of guard-quotient atoms inside `U`. -/
theorem hyperplaneGuard_card_pathComponents_eq_card_atoms {m : ℕ}
    (w : Fin m → E) (b : Fin m → ℝ) (U : hyperplaneGuardAlgebra w b) :
    Nat.card (Quot (PathRel (U : Set (HyperplaneComplement w b)))) =
      Nat.card {q : GuardQuotient (hyperplaneGuardAlgebra w b) //
        quotientMembership (hyperplaneGuardAlgebra w b) U q} :=
  (Nat.card_congr (hyperplaneGuard_representation_equiv_pathComponents w b U)).symm

/-- Topological path components of the full hyperplane complement `⊤ : hyperplaneGuardAlgebra w b`
are bounded by `zaslavskySum m (Module.finrank ℝ E)`. -/
theorem hyperplaneGuard_top_card_pathComponents_le_zaslavsky [FiniteDimensional ℝ E] {m : ℕ}
    (w : Fin m → E) (b : Fin m → ℝ) :
    Nat.card (Quot (PathRel ((⊤ : hyperplaneGuardAlgebra w b) : Set (HyperplaneComplement w b)))) ≤
      zaslavskySum m (Module.finrank ℝ E) := by
  let B := hyperplaneGuardAlgebra w b
  have htop : {q : GuardQuotient B // quotientMembership B ⊤ q} ≃ GuardQuotient B :=
    { toFun := Subtype.val
      invFun := fun q => ⟨q, by
        induction q using Quotient.inductionOn with
        | _ x => exact trivial⟩
      left_inv := fun _ => Subtype.ext rfl
      right_inv := fun _ => rfl }
  rw [hyperplaneGuard_card_pathComponents_eq_card_atoms w b ⊤, Nat.card_congr htop]
  exact hyperplaneGuard_card_quotient_le_zaslavsky w b

end ClopenPi0Bijection

/-! ## Section 4: Chamberwise-Affine Submodule & Finite-Atom Patching (`FiniteAtomPatching` Bridge) -/

section ChamberwiseAffinePatching

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Functions on `HyperplaneComplement w b` that are affine on every canonical hyperplane chamber
`classCell (hyperplaneGuardAlgebra w b) q`. -/
noncomputable def ChamberwiseAffineSubmodule {m : ℕ} (w : Fin m → E) (b : Fin m → ℝ) :
    Submodule ℝ (HyperplaneComplement w b → ℝ) where
  carrier := {f | ∀ q : GuardQuotient (hyperplaneGuardAlgebra w b),
    ∃ (c_q : ℝ) (u_q : E), ∀ x : HyperplaneComplement w b,
      x ∈ (classCell (hyperplaneGuardAlgebra w b) q : Set (HyperplaneComplement w b)) →
        f x = c_q + inner ℝ u_q x.1}
  zero_mem' := fun _ => ⟨0, 0, fun _ _ => by simp⟩
  add_mem' := fun hf hg q => by
    obtain ⟨c₁, u₁, h₁⟩ := hf q
    obtain ⟨c₂, u₂, h₂⟩ := hg q
    exact ⟨c₁ + c₂, u₁ + u₂, fun x hx => by
      simp [h₁ x hx, h₂ x hx, inner_add_left]
      ring⟩
  smul_mem' := fun r f hf q => by
    obtain ⟨c₁, u₁, h₁⟩ := hf q
    exact ⟨r * c₁, r • u₁, fun x hx => by
      simp [h₁ x hx, real_inner_smul_left]
      ring⟩

/-- Pointwise indicator mask action of `hyperplaneGuardAlgebra w b` on real-valued functions over
`HyperplaneComplement w b`. -/
noncomputable def hyperplaneIndicatorMask {m : ℕ} (w : Fin m → E) (b : Fin m → ℝ) :
    BooleanMaskAction (hyperplaneGuardAlgebra w b) ℝ where
  mask U f x := by
    classical
    exact if x ∈ (U : Set (HyperplaneComplement w b)) then f x else 0
  on_guard U f x hx := by
    classical
    simp [hx]
  off_guard U f x hx := by
    classical
    simp [hx]

/-- `ChamberwiseAffineSubmodule w b` is closed under every Boolean guard mask from
`hyperplaneGuardAlgebra w b` because every canonical atom `classCell` lies wholly inside or wholly
outside any guard `U`. -/
theorem chamberwiseAffineSubmodule_maskStable {m : ℕ} (w : Fin m → E) (b : Fin m → ℝ) :
    MaskStable (hyperplaneIndicatorMask w b) (ChamberwiseAffineSubmodule w b).toAddSubmonoid := by
  intro U f hf q
  let B := hyperplaneGuardAlgebra w b
  by_cases hq : quotientMembership B U q
  · obtain ⟨c_q, u_q, haff⟩ := hf q
    refine ⟨c_q, u_q, fun x hx => ?_⟩
    have hxU : x ∈ (U : Set (HyperplaneComplement w b)) := by
      have hqx : guardQuotientMap B x = q := (mem_classCell_iff B q x).1 hx
      rw [← hqx] at hq
      exact (quotientMembership_mk B U x).1 hq
    rw [(hyperplaneIndicatorMask w b).on_guard U f x hxU]
    exact haff x hx
  · refine ⟨0, 0, fun x hx => ?_⟩
    have hxNotU : x ∉ (U : Set (HyperplaneComplement w b)) := by
      intro hxU
      have hqx : guardQuotientMap B x = q := (mem_classCell_iff B q x).1 hx
      have : quotientMembership B U q := hqx ▸ (quotientMembership_mk B U x).2 hxU
      exact hq this
    rw [(hyperplaneIndicatorMask w b).off_guard U f x hxNotU]
    simp

/-- **Chamberwise-Affine Finite-Atom Patching Equalizer:**
A function `f : HyperplaneComplement w b → ℝ` is globally chamberwise-affine if and only if on
every chart of any finite guard cover `chart`, `f` agrees with some chamberwise-affine function. -/
theorem hyperplaneGuard_chamberwiseAffine_iff_locallyExtendable
    {m : ℕ} {ι : Type*} [Fintype ι] (w : Fin m → E) (b : Fin m → ℝ)
    (chart : ι → hyperplaneGuardAlgebra w b)
    (hcover : GuardCover (hyperplaneGuardAlgebra w b) chart)
    (f : HyperplaneComplement w b → ℝ) :
    f ∈ ChamberwiseAffineSubmodule w b ↔
      ∀ i : ι, ∃ g ∈ ChamberwiseAffineSubmodule w b,
        Set.EqOn g f (chart i : Set (HyperplaneComplement w b)) :=
  submodule_mem_iff_locallyExtendable (hyperplaneGuardAlgebra w b)
    (hyperplaneIndicatorMask w b) (ChamberwiseAffineSubmodule w b)
    (chamberwiseAffineSubmodule_maskStable w b) chart hcover f

/-- Every 1-hidden-layer ReLU network `relu1Layer c u a b w` restricted to `HyperplaneComplement w b`
belongs to `ChamberwiseAffineSubmodule w b`. -/
theorem relu1Layer_mem_chamberwiseAffineSubmodule {m : ℕ}
    (c : ℝ) (u : E) (a b : Fin m → ℝ) (w : Fin m → E) :
    (fun x : HyperplaneComplement w b => relu1Layer c u a b w x.1) ∈
      ChamberwiseAffineSubmodule w b := by
  intro q
  induction q using Quotient.inductionOn with
  | _ x₀ =>
    obtain ⟨cσ, uσ, haff⟩ := relu1Layer_eq_affine_on_signCell c u a b w (signProfile w b x₀)
    refine ⟨cσ, uσ, fun x hx => haff x.1 fun i => ?_⟩
    have hi := (mem_classCell_hyperplaneGuard_iff_strict_signs w b x₀ x).1 hx i
    cases hs : signProfile w b x₀ i <;> simp only [hs, Bool.false_eq_true, ↓reduceIte] at hi ⊢
    · exact hi.le
    · exact hi.le

end ChamberwiseAffinePatching

/-! ## Section 5: Non-Vacuity Attainment & Strict Polyhedral Compression Witnesses -/

section ConcreteWitnesses

/-- Coordinate hyperplane normals `e_0, …, e_{d-1}` in `EuclideanSpace ℝ (Fin d)`. -/
noncomputable def orthCoordNormals (d : ℕ) : Fin d → EuclideanSpace ℝ (Fin d) :=
  fun i => EuclideanSpace.single i 1

/-- **Attainment Witness (`m = d`):** `d` orthogonal coordinate hyperplanes through the origin in
`EuclideanSpace ℝ (Fin d)` realize all `2 ^ d` sign profiles, attaining `Nat.card (GuardQuotient B) = 2 ^ d`. -/
theorem orthCoord_hyperplaneGuard_card_quotient (d : ℕ) :
    Nat.card (GuardQuotient (hyperplaneGuardAlgebra (orthCoordNormals d) (fun _ => (0 : ℝ)))) =
      2 ^ d := by
  classical
  have hsurj : Function.Surjective
      (signProfile (orthCoordNormals d) (fun _ => (0 : ℝ))) := by
    intro σ
    let v : EuclideanSpace ℝ (Fin d) :=
      (EuclideanSpace.equiv (Fin d) ℝ).symm fun i => if σ i then (1 : ℝ) else (-1 : ℝ)
    have hinner : ∀ i : Fin d,
        inner ℝ (orthCoordNormals d i) v + 0 = if σ i then (1 : ℝ) else (-1 : ℝ) := by
      intro i
      rw [add_zero, orthCoordNormals, EuclideanSpace.inner_single_left]
      simp [v]
    have hne : ∀ i : Fin d, inner ℝ (orthCoordNormals d i) v + 0 ≠ 0 := by
      intro i
      rw [hinner i]
      cases σ i <;> norm_num
    refine ⟨⟨v, hne⟩, funext fun i => ?_⟩
    unfold signProfile
    rw [hinner i]
    cases hs : σ i <;> simp
  have hrange : Set.range (signProfile (orthCoordNormals d) (fun _ => (0 : ℝ))) = Set.univ :=
    Set.range_eq_univ.mpr hsurj
  calc
    Nat.card (GuardQuotient (hyperplaneGuardAlgebra (orthCoordNormals d) (fun _ => (0 : ℝ))))
        = Nat.card (Set.range (signProfile (orthCoordNormals d) (fun _ => (0 : ℝ)))) :=
      Nat.card_congr (hyperplaneGuardQuotient_equiv_signProfileRange _ _)
    _ = Nat.card (Fin d → Bool) := by
      rw [hrange]
      exact Nat.card_congr (Equiv.Set.univ (Fin d → Bool))
    _ = 2 ^ d := by
      rw [Nat.card_eq_fintype_card, Fintype.card_fun, Fintype.card_bool, Fintype.card_fin]

/-- Two distinct point hyperplanes (`x - 1 = 0` and `x + 1 = 0`) on `ℝ` (`m = 2, d = 1`). -/
def lineTwoPointNormals : Fin 2 → ℝ := fun _ => 1

/-- Offsets `(-1, 1)` for the two-point arrangement on `ℝ` (`x - 1 = 0` and `x + 1 = 0`). -/
def lineTwoPointBiases : Fin 2 → ℝ := ![-1, 1]

private lemma lineTwoPoint_signProfile_range :
    Set.range (signProfile lineTwoPointNormals lineTwoPointBiases) =
      {![false, false], ![false, true], ![true, true]} := by
  ext σ
  constructor
  · rintro ⟨x, rfl⟩
    have h0 := signProfile_strict_ineq lineTwoPointNormals lineTwoPointBiases x 0
    have h1 := signProfile_strict_ineq lineTwoPointNormals lineTwoPointBiases x 1
    cases hs0 : signProfile lineTwoPointNormals lineTwoPointBiases x 0 <;>
      cases hs1 : signProfile lineTwoPointNormals lineTwoPointBiases x 1
    · left
      ext i; fin_cases i <;> simp [hs0, hs1]
    · right; left
      ext i; fin_cases i <;> simp [hs0, hs1]
    · rw [hs0] at h0
      rw [hs1] at h1
      simp only [Bool.false_eq_true, ↓reduceIte, lineTwoPointNormals,
        lineTwoPointBiases, Matrix.cons_val_zero, Matrix.cons_val_one, RCLike.inner_apply,
        conj_trivial, mul_one] at h0 h1
      linarith
    · right; right
      ext i; fin_cases i <;> simp [hs0, hs1]
  · intro hσ
    rcases hσ with rfl | rfl | rfl
    · refine ⟨⟨-2, fun i => by
        fin_cases i <;>
          simp [lineTwoPointNormals, lineTwoPointBiases, RCLike.inner_apply] <;> norm_num⟩, ?_⟩
      ext i; fin_cases i <;>
        (simp [signProfile, lineTwoPointNormals, lineTwoPointBiases]; try norm_num)
    · refine ⟨⟨0, fun i => by
        fin_cases i <;>
          simp [lineTwoPointNormals, lineTwoPointBiases, RCLike.inner_apply]⟩, ?_⟩
      ext i; fin_cases i <;>
        simp [signProfile, lineTwoPointNormals, lineTwoPointBiases]
    · refine ⟨⟨2, fun i => by
        fin_cases i <;>
          simp [lineTwoPointNormals, lineTwoPointBiases, RCLike.inner_apply] <;> norm_num⟩, ?_⟩
      ext i; fin_cases i <;>
        (simp [signProfile, lineTwoPointNormals, lineTwoPointBiases]; try norm_num)

/-- **Strict Polyhedral Compression Witness (Quotient, `m = 2, d = 1`):**
Two distinct points on `ℝ` realize exactly `3 = zaslavskySum 2 1 < 2 ^ 2` chambers because the
contradictory sign profile `(x > 1, x < -1)` is unrealizable. -/
theorem lineTwoPoint_card_quotient_eq_three :
    Nat.card (GuardQuotient (hyperplaneGuardAlgebra lineTwoPointNormals lineTwoPointBiases)) = 3 := by
  classical
  have h1 :
      Nat.card (GuardQuotient (hyperplaneGuardAlgebra lineTwoPointNormals lineTwoPointBiases)) =
        Nat.card (Set.range (signProfile lineTwoPointNormals lineTwoPointBiases)) :=
    Nat.card_congr (hyperplaneGuardQuotient_equiv_signProfileRange _ _)
  rw [h1, lineTwoPoint_signProfile_range]
  have hset :
      ({![false, false], ![false, true], ![true, true]} : Set (Fin 2 → Bool)) =
        (({![false, false], ![false, true], ![true, true]} : Finset (Fin 2 → Bool)) :
          Set (Fin 2 → Bool)) := by
    simp
  rw [hset, Nat.card_coe_set_eq, Set.ncard_coe_finset]
  decide

/-- **Strict Polyhedral Compression Witness (ROBDD Algebra, `m = 2, d = 1`):**
The concrete guard algebra for two points on `ℝ` has exactly `2 ^ 3 = 8 < 16 = 2 ^ (2 ^ 2)`
distinct Boolean predicates. -/
theorem lineTwoPoint_card_algebra_eq_eight :
    Nat.card (hyperplaneGuardAlgebra lineTwoPointNormals lineTwoPointBiases) = 8 := by
  rw [hyperplaneGuard_card_algebra_eq_two_pow_quotient, lineTwoPoint_card_quotient_eq_three]
  norm_num

end ConcreteWitnesses


end FiniteStoneZaslavskyROBDDSection


/-! ## Part III: Joint Decision Nerves (Hall Criterion) & Multi-Motif Product Atlas Gluing -/


section AttainableDecisionNerveCore

def IsSimplicialComplex {ι : Type*} (K : Finset (Finset ι)) : Prop :=
  ∅ ∉ K ∧ ∀ {S T : Finset ι}, S ∈ K → T.Nonempty → T ⊆ S → T ∈ K

def strictWinnerSet {Θ X : Type*} {C : ℕ} (f : Θ → X → Fin C → ℝ) (θ : Θ) (c : Fin C) : Set X :=
  {x : X | ∀ j : Fin C, j ≠ c → f θ x j < f θ x c}



section Scores

variable {X : Type*} {n : ℕ}

/-- A class wins at an input only when it strictly beats every rival. -/
abbrev winners (f : X → Fin n → ℝ) (c : Fin n) : Set X :=
  strictWinnerSet (fun _ : Unit => f) () c

/-- Compare one target endpoint with every opposing endpoint. -/
def dominates (target rivals : X → Fin n → ℝ) (c : Fin n) : Set X :=
  {x | ∀ j, j ≠ c → rivals x j < target x c}

/-- Exact attainable winner sets, including ties and single-class score tables. -/
theorem winner_set_realizable_iff (lo hi : X → Fin n → ℝ) (hbox : ∀ x j, lo x j ≤ hi x j)
    (c : Fin n) (S : Set X) :
    (∃ f : X → Fin n → ℝ, (∀ x j, lo x j ≤ f x j ∧ f x j ≤ hi x j) ∧
      winners f c = S) ↔ dominates lo hi c ⊆ S ∧ S ⊆ dominates hi lo c := by
  classical
  constructor
  · rintro ⟨f,hf,rfl⟩
    exact ⟨fun x hx j hj => ((hf x j).2.trans_lt (hx j hj)).trans_le (hf x c).1,
           fun x hx j hj => ((hf x j).1.trans_lt (hx j hj)).trans_le (hf x c).2⟩
  · rintro ⟨hforced,hpossible⟩
    let f := fun (x : X) (j : Fin n) =>
      if x ∈ S then (if j = c then hi x j else lo x j)
      else (if j = c then lo x j else hi x j)
    refine ⟨f, fun x j => ?_, ?_⟩
    · dsimp [f]
      split_ifs <;> exact ⟨by first | apply le_rfl | apply hbox,
        by first | apply le_rfl | apply hbox⟩
    · ext x
      by_cases hx : x ∈ S
      · constructor
        · exact fun _ => hx
        · intro _ j hj
          simpa [f,hx,hj] using hpossible hx j hj
      · constructor
        · intro hw
          apply hforced
          intro j hj
          simpa [f,hx,hj] using hw j hj
        · exact fun h => (hx h).elim

end Scores


variable {X ι : Type*} [Fintype ι] [DecidableEq ι]

/-- Čech nerve of the charts restricted to the selected input sites. -/
def siteNerve (U : ι → Set X) (S : Set X) : Finset (Finset ι) :=
  nerveNonemptySimplices (fun i => S ∩ U i)

/-- All input sites whose every nonempty chart face is allowed by the candidate. -/
def compatibleSites (U : ι → Set X) (K : Finset (Finset ι)) : Set X :=
  {x | ∀ T : Finset ι, T.Nonempty → (∀ i ∈ T, x ∈ U i) → T ∈ K}

theorem mem_siteNerve_iff (U : ι → Set X) (S : Set X) (T : Finset ι) :
    T ∈ siteNerve U S ↔ T.Nonempty ∧ ∃ x ∈ S, ∀ i ∈ T, x ∈ U i := by
  classical
  simp only [siteNerve, nerveNonemptySimplices, Finset.mem_filter, Finset.mem_univ, true_and]
  constructor
  · rintro ⟨hn,x,hx⟩
    obtain ⟨i,hi⟩ := hn
    exact ⟨⟨i,hi⟩,x,(Set.mem_iInter₂.mp hx i hi).1,fun j hj => (Set.mem_iInter₂.mp hx j hj).2⟩
  · rintro ⟨hn,x,hx,hu⟩
    exact ⟨hn,x,Set.mem_iInter₂.mpr fun i hi => ⟨hx,hu i hi⟩⟩

/-- The site/face incidence Galois connection. Uncovered sites are allowed. -/
theorem siteNerve_gc (U : ι → Set X) : GaloisConnection (siteNerve U) (compatibleSites U) := by
  intro S K
  constructor
  · intro h x hx T hn hu
    exact h ((mem_siteNerve_iff U S T).mpr ⟨hn,x,hx,hu⟩)
  · intro h T hT
    obtain ⟨hn,x,hx,hu⟩ := (mem_siteNerve_iff U S T).mp hT
    exact h hx T hn hu

/-- Exact criterion and constructive largest realizing set for uncertain witnesses. -/
theorem siteNerve_realizable_iff (U : ι → Set X) {A B : Set X} (hAB : A ⊆ B)
    (K : Finset (Finset ι)) :
    (∃ S : Set X, A ⊆ S ∧ S ⊆ B ∧ siteNerve U S = K) ↔
      siteNerve U A ⊆ K ∧ K ⊆ siteNerve U (B ∩ compatibleSites U K) := by
  have gc := siteNerve_gc U
  constructor
  · rintro ⟨S,hAS,hSB,hSK⟩
    have hs : S ⊆ compatibleSites U K := (gc S K).mp hSK.le
    exact ⟨(gc.monotone_l hAS).trans hSK.le,
      hSK.ge.trans (gc.monotone_l (Set.subset_inter hSB hs))⟩
  · rintro ⟨hA,hK⟩
    refine ⟨B ∩ compatibleSites U K, Set.subset_inter hAB ((gc A K).mp hA),
      Set.inter_subset_left, le_antisymm ?_ hK⟩
    exact (gc _ _).mpr Set.inter_subset_right

/-- For a realizable candidate, all realizing selections lie inside this realizing selection. -/
theorem greatest_realizing_sites (U : ι → Set X) {A B : Set X} (hAB : A ⊆ B)
    (K : Finset (Finset ι)) (hex : ∃ S : Set X, A ⊆ S ∧ S ⊆ B ∧ siteNerve U S = K) :
    IsGreatest {S : Set X | A ⊆ S ∧ S ⊆ B ∧ siteNerve U S = K}
      (B ∩ compatibleSites U K) := by
  have gc := siteNerve_gc U
  obtain ⟨hA,hK⟩ := (siteNerve_realizable_iff U hAB K).mp hex
  refine ⟨⟨Set.subset_inter hAB ((gc A K).mp hA), Set.inter_subset_left,
    le_antisymm ((gc _ _).mpr Set.inter_subset_right) hK⟩, ?_⟩
  intro S hS
  exact Set.subset_inter hS.2.1 ((gc S K).mp hS.2.2.le)

/-- Endpoint comparisons and face witnesses completely decide realizability by
a score table in the product of the stated intervals. -/
theorem score_nerve_realizable_iff {n : ℕ} (lo hi : X → Fin n → ℝ)
    (hbox : ∀ x j, lo x j ≤ hi x j) (c : Fin n) (U : ι → Set X) (K : Finset (Finset ι)) :
    (∃ f : X → Fin n → ℝ, (∀ x j, lo x j ≤ f x j ∧ f x j ≤ hi x j) ∧
      siteNerve U (winners f c) = K) ↔
      siteNerve U (dominates lo hi c) ⊆ K ∧
        K ⊆ siteNerve U (dominates hi lo c ∩ compatibleSites U K) := by
  have hAB : dominates lo hi c ⊆ dominates hi lo c :=
    fun x hx j hj => ((hbox x j).trans_lt (hx j hj)).trans_le (hbox x c)
  rw [← siteNerve_realizable_iff U hAB K]
  constructor
  · rintro ⟨f,hf,hK⟩
    obtain ⟨hA,hB⟩ := (winner_set_realizable_iff lo hi hbox c _).mp ⟨f,hf,rfl⟩
    exact ⟨_,hA,hB,hK⟩
  · rintro ⟨S,hA,hB,hK⟩
    obtain ⟨f,hf,hS⟩ := (winner_set_realizable_iff lo hi hbox c S).mpr ⟨hA,hB⟩
    exact ⟨f,hf,hS ▸ hK⟩

/-- All chart indices occurring at one input. -/
def chartSupport (U : ι → Set X) (x : X) : Finset ι := by
  classical
  exact Finset.univ.filter (fun i => x ∈ U i)

omit [DecidableEq ι] in
@[simp] theorem mem_chartSupport (U : ι → Set X) (x : X) (i : ι) :
    i ∈ chartSupport U x ↔ x ∈ U i := by
  classical
  simp [chartSupport]

/-- The maximal faces of a proposed finite nerve. -/
def facets (K : Finset (Finset ι)) : Finset (Finset ι) := by
  classical
  exact K.filter (Maximal (· ∈ K))

omit [Fintype ι] [DecidableEq ι] in
@[simp] theorem mem_facets {K : Finset (Finset ι)} {T : Finset ι} :
    T ∈ facets K ↔ Maximal (· ∈ K) T := by
  classical
  exact ⟨fun h => (Finset.mem_filter.mp h).2, fun h => Finset.mem_filter.mpr ⟨h.1,h⟩⟩

/-- A maximal face of a realized nerve is the full chart support of a selected site. -/
theorem facet_has_exact_witness (U : ι → Set X) (S : Set X) {T : Finset ι}
    (h : T ∈ facets (siteNerve U S)) : ∃ x ∈ S, chartSupport U x = T := by
  have hm := mem_facets.mp h
  obtain ⟨hne,x,hx,hw⟩ := (mem_siteNerve_iff U S T).mp hm.1
  have hsub : T ⊆ chartSupport U x := fun i hi => (mem_chartSupport U x i).mpr (hw i hi)
  have hfull : chartSupport U x ∈ siteNerve U S :=
    (mem_siteNerve_iff _ _ _).mpr ⟨hne.mono hsub,x,hx,fun i hi => (mem_chartSupport U x i).mp hi⟩
  exact ⟨x,hx,(hm.eq_of_le hfull hsub).symm⟩

/-- Exact finite certificate: the largest selected site never introduces an extra
face, and every required maximal face equals the whole support of an available site. -/
theorem realizable_facets_iff (U : ι → Set X) {A B : Set X} (hAB : A ⊆ B)
    (K : Finset (Finset ι)) (hK : IsSimplicialComplex K) :
    (∃ S : Set X, A ⊆ S ∧ S ⊆ B ∧ siteNerve U S = K) ↔
      siteNerve U A ⊆ K ∧ ∀ T ∈ facets K, ∃ x ∈ B, chartSupport U x = T := by
  constructor
  · rintro ⟨S,hAS,hSB,rfl⟩
    refine ⟨(siteNerve_gc U).monotone_l hAS, ?_⟩
    intro T hT
    obtain ⟨x,hx,he⟩ := facet_has_exact_witness U S hT
    exact ⟨x,hSB hx,he⟩
  · rintro ⟨hA,hfac⟩
    apply (siteNerve_realizable_iff U hAB K).mpr
    refine ⟨hA,?_⟩
    intro T hT
    obtain ⟨F,hTF,hm⟩ := K.exists_le_maximal hT
    obtain ⟨x,hx,he⟩ := hfac F (mem_facets.mpr hm)
    have hs : x ∈ compatibleSites U K := by
      intro T' hn hU
      apply hK.2 hm.1 hn
      intro i hi
      rw [← he]
      exact (mem_chartSupport U x i).mpr (hU i hi)
    have hn : T.Nonempty := Finset.nonempty_iff_ne_empty.mpr fun he => hK.1 (he ▸ hT)
    exact (mem_siteNerve_iff _ _ _).mpr ⟨hn,x,⟨hx,hs⟩,fun i hi =>
      (mem_chartSupport U x i).mp (he ▸ hTF hi)⟩

/-- Among all finite realizing choices with mandatory sites A, the minimum
additional site count is exactly the number of facets missing a witness in A. -/
theorem minimum_optional_sites [DecidableEq X] (U : ι → Set X)
    (A B : Finset X) (K : Finset (Finset ι))
    (hex : ∃ S : Finset X, A ⊆ S ∧ S ⊆ B ∧ siteNerve U (S : Set X) = K) :
    IsLeast {k : ℕ | ∃ S : Finset X,
      A ⊆ S ∧ S ⊆ B ∧ siteNerve U (S : Set X) = K ∧ (S \ A).card = k}
      ((facets K) \ A.image (chartSupport U)).card := by
  classical
  let p := chartSupport U
  let missing := facets K \ A.image p
  have covers (S : Finset X) (hS : siteNerve U (S : Set X) = K) :
      missing ⊆ (S \ A).image p := by
    intro T hT
    obtain ⟨hF,hNA⟩ := Finset.mem_sdiff.mp hT
    rw [← hS] at hF
    obtain ⟨x,hx,hp⟩ := facet_has_exact_witness U (S : Set X) hF
    have hnot : x ∉ A := fun ha => hNA (Finset.mem_image.mpr ⟨x,ha,hp⟩)
    exact Finset.mem_image.mpr ⟨x,Finset.mem_sdiff.mpr ⟨hx,hnot⟩,hp⟩
  have lower (S : Finset X) (hS : siteNerve U (S : Set X) = K) :
      missing.card ≤ (S \ A).card :=
    (Finset.card_le_card (covers S hS)).trans Finset.card_image_le
  obtain ⟨S0,hAS,hSB,hSK⟩ := hex
  have hs : (↑(S0 \ A) : Set X).SurjOn p (↑missing : Set (Finset ι)) := by
    intro T hT
    obtain ⟨x,hx,hp⟩ := Finset.mem_image.mp (covers S0 hSK hT)
    exact ⟨x,hx,hp⟩
  obtain ⟨W,hW,hinj,himg⟩ := Finset.exists_subset_injOn_image_eq_of_surjOn _ missing hs
  have hcard : W.card = missing.card := (Finset.card_image_of_injOn hinj).symm.trans (congrArg Finset.card himg)
  have inside : A ∪ W ⊆ S0 := Finset.union_subset hAS (fun _ hw => (Finset.mem_sdiff.mp (hW hw)).1)
  have realize : siteNerve U (↑(A ∪ W) : Set X) = K := by
    apply le_antisymm (((siteNerve_gc U).monotone_l (show (↑(A ∪ W) : Set X) ⊆ S0 from inside)).trans hSK.le)
    intro T hT
    obtain ⟨F,hTF,hm⟩ := K.exists_le_maximal hT
    have hpick : F ∈ (A ∪ W).image p := by
      rw [Finset.image_union]
      by_cases hFA : F ∈ A.image p
      · exact Finset.mem_union_left _ hFA
      · exact Finset.mem_union_right _ (himg.symm ▸ Finset.mem_sdiff.mpr ⟨mem_facets.mpr hm,hFA⟩)
    obtain ⟨x,hx,hp⟩ := Finset.mem_image.mp hpick
    obtain ⟨hn,-⟩ := (mem_siteNerve_iff _ _ T).mp (hSK.symm ▸ hT)
    have hs : chartSupport U x = F := hp
    exact (mem_siteNerve_iff _ _ _).mpr ⟨hn,x,hx,fun i hi =>
      (mem_chartSupport U x i).mp (hs ▸ hTF hi)⟩
  have hsmall : ((A ∪ W) \ A) ⊆ W := by
    intro x hx
    obtain ⟨hu,ha⟩ := Finset.mem_sdiff.mp hx
    exact (Finset.mem_union.mp hu).resolve_left ha
  refine ⟨⟨A ∪ W,Finset.subset_union_left,inside.trans hSB,realize,
    le_antisymm ((Finset.card_le_card hsmall).trans_eq hcard) (lower _ realize)⟩,?_⟩
  rintro k ⟨S,_,_,hS,rfl⟩
  exact lower S hS

end AttainableDecisionNerveCore


/-! ### III.1 Hall Criterion for Simultaneous Decision Nerves -/

section JointDecisionNerveSection



variable {X C I : Type*} [Fintype X] [Fintype C] [Fintype I]
  [DecidableEq X] [DecidableEq C] [DecidableEq I]

/-- A required face with its class label. -/
abbrev Obligation (F : C → Finset (Finset I)) :=
  {o : C × Finset I // o.2 ∈ F o.1}

/-- Sites that could act as the unique witness for a particular label and face. -/
def neighboringSites (L : X → Finset C) (p : X → Finset I)
    {F : C → Finset (Finset I)} (o : Obligation F) : Finset X :=
  Finset.univ.filter fun x => o.1.1 ∈ L x ∧ p x = o.1.2

/-- Label requirements have a common assignment precisely under the finite Hall inequalities. -/
theorem labeled_facets_hall (L : X → Finset C) (p : X → Finset I) (F : C → Finset (Finset I)) :
    (∃ a : X → C, (∀ x, a x ∈ L x) ∧ ∀ c T, T ∈ F c → ∃ x, a x = c ∧ p x = T) ↔
      (∀ x, (L x).Nonempty) ∧ ∀ Q : Finset (Obligation F),
        Q.card ≤ (Q.biUnion (neighboringSites L p)).card := by
  classical
  let N := neighboringSites L p (F := F)
  have memN (o : Obligation F) (x : X) : x ∈ N o ↔ o.1.1 ∈ L x ∧ p x = o.1.2 := by
    simp [N,neighboringSites]
  constructor
  · rintro ⟨a,ha,hF⟩
    have existsSite (o : Obligation F) : ∃ x, a x = o.1.1 ∧ p x = o.1.2 :=
      hF o.1.1 o.1.2 o.2
    choose r hr using existsSite
    refine ⟨fun x => ⟨a x,ha x⟩, (Finset.all_card_le_biUnion_card_iff_existsInjective' N).mpr
      ⟨r,?_,?_⟩⟩
    · intro i j he
      apply Subtype.ext
      apply Prod.ext
      · exact (hr i).1.symm.trans ((congrArg a he).trans (hr j).1)
      · exact (hr i).2.symm.trans ((congrArg p he).trans (hr j).2)
    · intro i
      exact (memN i _).mpr ⟨(hr i).1 ▸ ha _,(hr i).2⟩
  · rintro ⟨hlegal,hall⟩
    obtain ⟨r,hinj,hr⟩ := (Finset.all_card_le_biUnion_card_iff_existsInjective' N).mp hall
    let a : X → C := fun x => if h : ∃ o, r o = x then h.choose.1.1 else (hlegal x).choose
    have matched (o : Obligation F) : a (r o) = o.1.1 := by
      have he : ∃ i, r i = r o := ⟨o,rfl⟩
      simp only [a,dif_pos he]
      exact congrArg (fun t : Obligation F => t.1.1) (hinj he.choose_spec)
    refine ⟨a,?_,?_⟩
    · intro x
      by_cases he : ∃ o, r o = x
      · obtain ⟨o,rfl⟩ := he
        rw [matched]
        exact ((memN o _).mp (hr o)).1
      · simpa only [a,dif_neg he] using (hlegal x).choose_spec
    · intro c T hT
      let o : Obligation F := ⟨(c,T),hT⟩
      exact ⟨r o, matched o, ((memN o _).mp (hr o)).2⟩

/-- A class is legal at a site only if every face witnessed there is allowed. -/
noncomputable def safeLabels (L : X → Finset C) (U : I → Set X)
    (K : C → Finset (Finset I)) (x : X) : Finset C := by
  classical
  exact (L x).filter fun c => x ∈ compatibleSites U (K c)

omit [Fintype X] [DecidableEq X] in
private theorem single_class_facets (U : I → Set X) (S : Set X) (K : Finset (Finset I))
    (hK : IsSimplicialComplex K) :
    siteNerve U S = K ↔ S ⊆ compatibleSites U K ∧
      ∀ T ∈ facets K, ∃ x ∈ S, chartSupport U x = T := by
  have h := realizable_facets_iff U (A:=S) (B:=S) (le_rfl) K hK
  rw [← (siteNerve_gc U) S K]
  constructor
  · intro hEq
    exact h.mp ⟨S,le_rfl,le_rfl,hEq⟩
  · intro hh
    obtain ⟨S',h₁,h₂,he⟩ := h.mpr hh
    exact (Set.Subset.antisymm h₁ h₂) ▸ he

/-- Full criterion for all target complexes using the actual chart-restricted nerves. -/
theorem joint_nerve_hall (L : X → Finset C) (U : I → Set X)
    (K : C → Finset (Finset I)) (hK : ∀ c, IsSimplicialComplex (K c)) :
    (∃ a : X → C, (∀ x, a x ∈ L x) ∧
      ∀ c, siteNerve U {x | a x = c} = K c) ↔
      (∀ x, (safeLabels L U K x).Nonempty) ∧
        ∀ Q : Finset (Obligation (fun c => facets (K c))),
          Q.card ≤ (Q.biUnion (neighboringSites (safeLabels L U K) (chartSupport U))).card := by
  classical
  rw [← labeled_facets_hall]
  constructor
  · rintro ⟨a,ha,hn⟩
    have hc c := (single_class_facets U {x | a x = c} (K c) (hK c)).mp (hn c)
    refine ⟨a,fun x => Finset.mem_filter.mpr ⟨ha x,(hc (a x)).1 rfl⟩,?_⟩
    exact fun c T ht => (hc c).2 T ht
  · rintro ⟨a,ha,hf⟩
    have hh (x : X) : a x ∈ L x ∧ x ∈ compatibleSites U (K (a x)) :=
      Finset.mem_filter.mp (ha x)
    refine ⟨a,fun x => (hh x).1, fun c => (single_class_facets U _ _ (hK c)).mpr ⟨?_, hf c⟩⟩
    intro x hx
    change a x = c at hx
    exact hx ▸ (hh x).2

/-- Classes for which the upper target endpoint strictly beats all lower rivals. -/
noncomputable def possibleLabels {n : ℕ} (lo hi : X → Fin n → ℝ) (x : X) : Finset (Fin n) := by
  classical
  exact Finset.univ.filter fun c => x ∈ dominates hi lo c

omit [Fintype X] [DecidableEq X] in
private theorem unique_winner {n : ℕ} {f : X → Fin n → ℝ} {x : X} {c d : Fin n}
    (hc : x ∈ winners f c) (hd : x ∈ winners f d) : c = d := by
  by_contra hn
  exact (lt_asymm (hd c hn)) (hc d (Ne.symm hn))

/-- Exact synthesis of a score table in which every site has a strict unique
winner and all class nerves are realized simultaneously. -/
theorem score_joint_nerve_hall {n : ℕ} (lo hi : X → Fin n → ℝ) (hbox : ∀ x c, lo x c ≤ hi x c)
    (U : I → Set X) (K : Fin n → Finset (Finset I)) (hK : ∀ c, IsSimplicialComplex (K c)) :
    (∃ f : X → Fin n → ℝ, (∀ x j, lo x j ≤ f x j ∧ f x j ≤ hi x j) ∧
      (∀ x, ∃ c, x ∈ winners f c) ∧ ∀ c, siteNerve U (winners f c) = K c) ↔
      (∀ x, (safeLabels (possibleLabels lo hi) U K x).Nonempty) ∧
        ∀ Q : Finset (Obligation (fun c => facets (K c))), Q.card ≤
          (Q.biUnion (neighboringSites (safeLabels (possibleLabels lo hi) U K) (chartSupport U))).card := by
  classical
  rw [← joint_nerve_hall _ _ _ hK]
  constructor
  · rintro ⟨f,hf,hwin,hnerve⟩
    choose a ha using hwin
    refine ⟨a,?_,?_⟩
    · intro x
      apply Finset.mem_filter.mpr
      exact ⟨Finset.mem_univ _,fun j hj => ((hf _ _).1.trans_lt (ha x j hj)).trans_le (hf _ _).2⟩
    · intro c
      have he : {x | a x = c} = winners f c := by
        ext x
        exact ⟨fun hx => (show a x = c from hx) ▸ ha x,fun hx => unique_winner (ha x) hx⟩
      exact he ▸ hnerve c
  · rintro ⟨a,ha,hn⟩
    let f := fun x j => if j = a x then hi x j else lo x j
    have hw (x : X) : x ∈ winners f (a x) := by
      have hp : x ∈ dominates hi lo (a x) := (Finset.mem_filter.mp (ha x)).2
      intro j hj
      simpa [f,hj] using hp j hj
    refine ⟨f,fun x j => ?_,fun x => ⟨_,hw x⟩,fun c => ?_⟩
    · dsimp [f]
      split_ifs <;> exact ⟨by first | apply le_rfl | apply hbox,by first | apply le_rfl | apply hbox⟩
    · have he : winners f c = {x | a x = c} := by
        ext x
        exact ⟨fun hx => unique_winner (hw x) hx, fun hx => (show a x = c from hx) ▸ hw x⟩
      exact he ▸ hn c

end JointDecisionNerveSection


/-! ### III.2 Multi-Motif Product Atlas Gluing, Support Disjointness & Cross-Motif Interference -/

section MultiMotifProductAtlasSection




/-! ## Section 1 (`MM1`): Product Atlas Factorizability, Commutation & Dual-Invariant Lifting -/

/-- Executing a Motif 1 program on concrete state `x` transports `q1` along `ops1Q` and
leaves the orthogonal Motif 2 quotient `q2` invariant. -/
theorem ortho_program_factors_fst
    {X Q1 Q2 : Type*}
    (ops1X : List (TopoOp X)) (ops1Q : List (TopoOp Q1))
    (hlen : ops1X.length = ops1Q.length)
    (q1 : X → Q1) (q2 : X → Q2)
    (h11 : ∀ (i : Fin ops1X.length) (x : X),
      q1 (ops1X.get i x) = ops1Q.get (i.cast hlen) (q1 x))
    (h12 : ∀ (i : Fin ops1X.length) (x : X), q2 (ops1X.get i x) = q2 x)
    (p1 : List (Fin ops1X.length)) (x : X) :
    q1 (execProgram ops1X p1 x) = execProgram ops1Q (p1.map (Fin.cast hlen)) (q1 x) ∧
    q2 (execProgram ops1X p1 x) = q2 x := by
  induction p1 generalizing x with
  | nil => exact ⟨rfl, rfl⟩
  | cons idx rest ih =>
    unfold execProgram
    simp only [List.map_cons, List.foldl_cons]
    obtain ⟨h_fst, h_snd⟩ := ih (ops1X.get idx x)
    unfold execProgram at h_fst h_snd
    constructor
    · rw [h_fst, h11 idx x]
    · rw [h_snd, h12 idx x]

/-- Symmetric factor transport for Motif 2 programs (`q2` follows `ops2Q`, `q1` stays invariant). -/
theorem ortho_program_factors_snd
    {X Q1 Q2 : Type*}
    (ops2X : List (TopoOp X)) (ops2Q : List (TopoOp Q2))
    (hlen : ops2X.length = ops2Q.length)
    (q1 : X → Q1) (q2 : X → Q2)
    (h22 : ∀ (i : Fin ops2X.length) (x : X),
      q2 (ops2X.get i x) = ops2Q.get (i.cast hlen) (q2 x))
    (h21 : ∀ (i : Fin ops2X.length) (x : X), q1 (ops2X.get i x) = q1 x)
    (p2 : List (Fin ops2X.length)) (x : X) :
    q2 (execProgram ops2X p2 x) = execProgram ops2Q (p2.map (Fin.cast hlen)) (q2 x) ∧
    q1 (execProgram ops2X p2 x) = q1 x :=
  ortho_program_factors_fst ops2X ops2Q hlen q2 q1 h22 h21 p2 x

/-- **Product Atlas Commutation & Independent Factorization (`MM1`):**
Running a Motif 1 program `p1` followed by a Motif 2 program `p2` lands in the exact same
product quotient state `(q1', q2')` as running `p2` followed by `p1`, and both match the
independent quotient-level executions on `Q1` and `Q2`. -/
theorem product_execProgram_commutes_and_factors
    {X Q1 Q2 : Type*}
    (ops1X : List (TopoOp X)) (ops1Q : List (TopoOp Q1)) (hlen1 : ops1X.length = ops1Q.length)
    (ops2X : List (TopoOp X)) (ops2Q : List (TopoOp Q2)) (hlen2 : ops2X.length = ops2Q.length)
    (q1 : X → Q1) (q2 : X → Q2)
    (h11 : ∀ (i : Fin ops1X.length) (x : X),
      q1 (ops1X.get i x) = ops1Q.get (i.cast hlen1) (q1 x))
    (h12 : ∀ (i : Fin ops1X.length) (x : X), q2 (ops1X.get i x) = q2 x)
    (h22 : ∀ (i : Fin ops2X.length) (x : X),
      q2 (ops2X.get i x) = ops2Q.get (i.cast hlen2) (q2 x))
    (h21 : ∀ (i : Fin ops2X.length) (x : X), q1 (ops2X.get i x) = q1 x)
    (p1 : List (Fin ops1X.length)) (p2 : List (Fin ops2X.length)) (x : X) :
    let x12 := execProgram ops2X p2 (execProgram ops1X p1 x)
    let x21 := execProgram ops1X p1 (execProgram ops2X p2 x)
    (q1 x12, q2 x12) = (q1 x21, q2 x21) ∧
    (q1 x12, q2 x12) =
      (execProgram ops1Q (p1.map (Fin.cast hlen1)) (q1 x),
       execProgram ops2Q (p2.map (Fin.cast hlen2)) (q2 x)) := by
  dsimp only
  obtain ⟨hf1_x, hq2_x⟩ := ortho_program_factors_fst ops1X ops1Q hlen1 q1 q2 h11 h12 p1 x
  obtain ⟨hf2_1, hq1_1⟩ :=
    ortho_program_factors_snd ops2X ops2Q hlen2 q1 q2 h22 h21 p2 (execProgram ops1X p1 x)
  obtain ⟨hf2_x, hq1_x⟩ := ortho_program_factors_snd ops2X ops2Q hlen2 q1 q2 h22 h21 p2 x
  obtain ⟨hf1_2, hq2_2⟩ :=
    ortho_program_factors_fst ops1X ops1Q hlen1 q1 q2 h11 h12 p1 (execProgram ops2X p2 x)
  have h12_eq :
      (q1 (execProgram ops2X p2 (execProgram ops1X p1 x)),
       q2 (execProgram ops2X p2 (execProgram ops1X p1 x))) =
      (execProgram ops1Q (p1.map (Fin.cast hlen1)) (q1 x),
       execProgram ops2Q (p2.map (Fin.cast hlen2)) (q2 x)) := by
    apply Prod.ext
    · rw [hq1_1, hf1_x]
    · rw [hf2_1, hq2_x]
  have h21_eq :
      (q1 (execProgram ops1X p1 (execProgram ops2X p2 x)),
       q2 (execProgram ops1X p1 (execProgram ops2X p2 x))) =
      (execProgram ops1Q (p1.map (Fin.cast hlen1)) (q1 x),
       execProgram ops2Q (p2.map (Fin.cast hlen2)) (q2 x)) := by
    apply Prod.ext
    · rw [hf1_2, hq1_x]
    · rw [hq2_2, hf2_x]
  exact ⟨h12_eq.trans h21_eq.symm, h12_eq⟩

/-- **Product Dual-Invariant Preservation under Orthogonal Motif Gluing (`MM1`):**
Adding Motif 2's orthogonal operator pool (`ops2`, every operator of which preserves `q1`) to
Motif 1's operator pool (`ops1`) can NEVER break a valid Motif 1 impossibility invariant
`I1 : Q1 → Prop`: any concrete target `x_t` with `¬ I1 (q1 x_t)` remains strictly unreachable
under the combined operator pool `ops1 ∪ ops2`. -/
theorem product_dual_invariant_lifts_under_orthogonal_ops
    {X Q1 : Type*}
    (ops1 ops2 : Set (TopoOp X))
    (q1 : X → Q1) (I1 : Q1 → Prop)
    (h1_closed : ∀ f ∈ ops1, ∀ x, I1 (q1 x) → I1 (q1 (f x)))
    (h2_ortho : ∀ f ∈ ops2, ∀ x, q1 (f x) = q1 x)
    (x₀ x_t : X)
    (h0 : I1 (q1 x₀)) (ht : ¬ I1 (q1 x_t)) :
    ¬ ProgramReachable (ops1 ∪ ops2) x₀ x_t := by
  intro hreach
  have hinv : ∀ f ∈ (ops1 ∪ ops2), Preserves (fun x : X => I1 (q1 x)) f := by
    intro f hf x hx
    rcases hf with hf1 | hf2
    · exact h1_closed f hf1 x hx
    · rw [h2_ortho f hf2 x]
      exact hx
  exact ht (invariant_blocks_program_reachability (ops1 ∪ ops2) (fun x => I1 (q1 x)) hinv hreach h0)

/-! ## Section 2 (`MM2`): Support-Disjoint Additive Mechanism Exact Non-Interference -/

/-- **Disjoint Component Support ⇒ Zero Cross-Motif Drift (`MM2`):**
In an exact additive component decomposition (all attention heads + MLPs), if Motif 1's
active component support `S1` is disjoint from Motif 2's perturbed support `S2`, then
toggling Motif 2 produces identically zero logit drift on Motif 1's additive sum. -/
theorem disjoint_support_additive_zero_cross_coupling
    {ι : Type*} [DecidableEq ι]
    (S1 S2 : Finset ι) (hdisj : Disjoint S1 S2)
    (c c' : ι → ℝ)
    (hunchanged : ∀ i, i ∉ S2 → c' i = c i) :
    (∑ i ∈ S1, c' i) = ∑ i ∈ S1, c i := by
  apply Finset.sum_congr rfl
  intro i hi
  exact hunchanged i (Finset.disjoint_left.mp hdisj hi)

/-! ## Section 3 (`MM3`): Quantitative Cross-Motif Product Gluing Guard & Sharp Flip Witness -/

/-- **Quantitative Cross-Motif Product Gluing Guard (`MM3`):**
If Motif 1 has standalone winning margin `m1` and cross-motif coupling bound `d1` with
`2 * d1 < m1`, and Motif 2 has standalone winning margin `m2` and cross-motif coupling
bound `d2` with `2 * d2 < m2`, then BOTH winning decisions survive simultaneously in the
glued joint prompt. -/
theorem cross_motif_coupling_guard_preserves_product_decisions
    {C1 C2 : Type*}
    (s1 s1' : C1 → ℝ) (s2 s2' : C2 → ℝ)
    (w1 : C1) (w2 : C2)
    (m1 m2 d1 d2 : ℝ)
    (hm1 : ∀ c, c ≠ w1 → m1 ≤ s1 w1 - s1 c)
    (hm2 : ∀ c, c ≠ w2 → m2 ≤ s2 w2 - s2 c)
    (hd1 : ∀ c, |s1' c - s1 c| ≤ d1)
    (hd2 : ∀ c, |s2' c - s2 c| ≤ d2)
    (hg1 : 2 * d1 < m1) (hg2 : 2 * d2 < m2) :
    (∀ c, c ≠ w1 → s1' c < s1' w1) ∧ (∀ c, c ≠ w2 → s2' c < s2' w2) := by
  constructor
  · intro c hc
    have h1 := hm1 c hc
    have hdw := abs_le.mp (hd1 w1)
    have hdc := abs_le.mp (hd1 c)
    linarith
  · intro c hc
    have h2 := hm2 c hc
    have hdw := abs_le.mp (hd2 w2)
    have hdc := abs_le.mp (hd2 c)
    linarith

/-- **Sharpness / Interference Flip Witness (`MM3`):**
For any standalone margin `m > 0` and any cross-motif interference `d` strictly exceeding
`m / 2`, there exist 2-class scores `s, s' : Bool → ℝ` with standalone margin `m` (winner
`false`) and uniform cross-coupling `|s' c - s c| ≤ d` whose winning class strictly FLIPS
(`false → true`). -/
theorem cross_motif_interference_flip_witness
    (m d : ℝ) (hm : 0 < m) (hbreach : m < 2 * d) :
    ∃ (s s' : Bool → ℝ),
      (∀ c : Bool, c ≠ false → m ≤ s false - s c) ∧
      (∀ c : Bool, |s' c - s c| ≤ d) ∧
      s' false < s' true := by
  have hd_pos : 0 < d := by linarith
  refine ⟨fun c => if c then 0 else m, fun c => if c then d else m - d, ?_, ?_, ?_⟩
  · intro c hc
    cases c
    · exact absurd rfl hc
    · simp
  · intro c
    cases c
    · simp only [Bool.false_eq_true, ↓reduceIte, sub_sub_cancel_left, abs_neg]
      rw [abs_of_pos hd_pos]
    · simp only [↓reduceIte, sub_zero]
      rw [abs_of_pos hd_pos]
  · simp only [Bool.false_eq_true, ↓reduceIte]
    linarith

/-! ## Section 4 (`MM4`): Shared-Hub Additive Interference Bound & Sparse Hub Gluing Criterion -/

/-- **Shared-Hub Additive Drift Bound (`MM4`):**
When an additive component pool `I` (e.g. `144` heads + `12` MLPs) splits into shared hub
components `S_shared ⊆ I` and non-interfering components `I \ S_shared`, total cross-motif
logit drift is bounded strictly by the sum of per-hub bounds `∑ i ∈ S_shared, B i`. -/
theorem shared_hub_coupling_bounds_cross_drift
    {ι : Type*} [DecidableEq ι]
    (I S_shared : Finset ι) (hsub : S_shared ⊆ I)
    (c c' B : ι → ℝ)
    (hzero : ∀ i ∈ I, i ∉ S_shared → c' i = c i)
    (hbound : ∀ i ∈ S_shared, |c' i - c i| ≤ B i) :
    |(∑ i ∈ I, c' i) - (∑ i ∈ I, c i)| ≤ ∑ i ∈ S_shared, B i := by
  have hdiff : (∑ i ∈ I, c' i) - (∑ i ∈ I, c i) = ∑ i ∈ I, (c' i - c i) := by
    rw [Finset.sum_sub_distrib]
  rw [hdiff]
  have hrestrict : (∑ i ∈ I, (c' i - c i)) = ∑ i ∈ S_shared, (c' i - c i) := by
    symm
    apply Finset.sum_subset hsub
    intro i hi hnot
    rw [hzero i hi hnot, sub_self]
  rw [hrestrict]
  calc |∑ i ∈ S_shared, (c' i - c i)|
      ≤ ∑ i ∈ S_shared, |c' i - c i| := Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ i ∈ S_shared, B i := Finset.sum_le_sum hbound

/-- **Sparse Hub Gluing Criterion (`MM4` Corollary):**
Even when two motifs share multi-motif hub heads `S_shared ⊆ I`, if twice the aggregate
shared-hub perturbation budget is strictly smaller than the standalone winning margin `m`,
gluing Motif 2 onto Motif 1 strictly preserves Motif 1's winning argmax class. -/
theorem sparse_hub_gluing_preserves_argmax
    {C ι : Type*} [DecidableEq ι]
    (I S_shared : Finset ι) (hsub : S_shared ⊆ I)
    (comp comp' : C → ι → ℝ) (B : ι → ℝ)
    (w : C) (m : ℝ)
    (hm : ∀ c, c ≠ w → m ≤ (∑ i ∈ I, comp w i) - (∑ i ∈ I, comp c i))
    (hzero : ∀ c, ∀ i ∈ I, i ∉ S_shared → comp' c i = comp c i)
    (hbound : ∀ c, ∀ i ∈ S_shared, |comp' c i - comp c i| ≤ B i)
    (hguard : 2 * (∑ i ∈ S_shared, B i) < m) :
    ∀ c, c ≠ w → (∑ i ∈ I, comp' c i) < (∑ i ∈ I, comp' w i) := by
  have hdrift : ∀ c, |(∑ i ∈ I, comp' c i) - (∑ i ∈ I, comp c i)| ≤ ∑ i ∈ S_shared, B i :=
    fun c => shared_hub_coupling_bounds_cross_drift I S_shared hsub (comp c) (comp' c) B
      (hzero c) (hbound c)
  intro c hc
  have h1 := hm c hc
  have hdw := abs_le.mp (hdrift w)
  have hdc := abs_le.mp (hdrift c)
  linarith

end MultiMotifProductAtlasSection


end

end StandaloneProofs.SheafDescentAndTopology.ConvexCoverLerayNerveAndZaslavskyHyperplaneWall
