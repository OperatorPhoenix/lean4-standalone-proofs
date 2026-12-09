import Mathlib

/-!
# Weighted Discrete Hodge Decomposition, Cycle-Holonomy Arbitrage Obstructions & Conservative–Dissipative Splitting

Self-contained Lean 4 (`import Mathlib`-only, `0 sorry`) formalization uniting weighted discrete
Helmholtz–Hodge theory on finite directed multigraphs with Bellman–Ford / Johnson
conservative–dissipative cost holonomy, Farkas arbitrage duality, and DPO 4-cycle Hodge floors:

1. **Discrete Graphs, Coboundary, Oriented Walks & Discrete Poincaré Gluing:**
   - Directed multigraphs `DirGraph V E`, discrete gradient `d0`, oriented walk line integrals
     `walkSum`, telescoping `walkSum_d0`, exact discrete Poincaré lemma
     `exact_iff_zero_cycle_residue`, connected gauge uniqueness `d0_eq_iff_loadedEquivalent`, and
     anchored uniqueness `d0_eq_and_anchor_iff`.
2. **Weighted Discrete Hodge Orthogonal Decomposition & Cycle-Resistance Bounds:**
   - Weighted 1-cochain inner product `inner1`, Dirichlet energy `energy`, adjoint divergence
     `wdiv`, boundary operator `boundary`, and discrete integration by parts
     `inner1_d0_eq_sum_wdiv`.
   - Existence, uniqueness, Pythagorean energy split, and minimum-`L²` optimality of the weighted
     Hodge decomposition (`hodge_decomposition`, `hodge_decomposition_unique`, `hodge_min_l2`).
   - Cauchy–Schwarz cycle-resistance lower bound (`cycle_residue_sq_le_resistance_mul_energy`),
     cycle-space orthogonality (`exact_iff_cycleSpace_ortho`, `exact_iff_harmonic_energy_zero`,
     `vector_exact_iff_cycleSpace_ortho`), and `L∞` worst-edge lower bound
     (`cycle_residue_linf_lower`).
3. **2×2 Square 4-Cycle Obstruction Bridge & Edge-Set Refinement Monotonicity:**
   - Exact 4-cycle residue equivalence `square_additive_iff_exact_iff_zero_residue`, exact `L²`
     floor `squareCochain_min_l2_lower` and attainment `squareCochain_exact_harmonic_energy`,
     and checkerboard sign obstruction (`checkerboard_certified_cycle_residue_neg`,
     `checkerboard_no_additive_certificate_via_hodge`).
   - Refinement towers (`coboundaryTower`, `supportCoboundaryTower`), Beck–Chevalley non-vacuity
     (`supportCoboundaryTower_bc_nontrivial`), exactness antitonicity (`isExactOn_antitone`),
     and harmonic-energy monotonicity under edge-set refinement (`harmonic_energy_mono_sub`).
4. **Conservative–Dissipative Potential Theorem, Loop Holonomy & Suppressed-Edge False Equilibrium:**
   - Constructive Bellman–Ford potential (`bellmanFordConservativePotential_nonneg`), 3-way
     potential equivalence (`conservative_dissipative_potential_iff`,
     `conservative_dissipative_potential_iff_bounded`), and Farkas duality
     (`no_dissipative_potential_iff_farkas_circulation`).
   - Gauge-invariant loop holonomy (`dissipation_cycle_holonomy_gauge_invariant`), zero-dissipation
     characterization (`zero_dissipation_iff_conservative_isExact`), positive-holonomy hotspot
     floor (`pos_holonomy_dissipation_floor`), `n`-cycle Hodge `L²` floor
     (`cycle_dissipation_hodge_l2_floor`), and the suppressed-edge false equilibrium theorem
     (`deleted_edge_cycle_is_dag`, `suppressed_edge_false_equilibrium`,
     `suppressed_edge_dissipation_uniquely_forced`, `suppressed_edge_n_times_energy_concentration`).
5. **Cost Holonomy, Hodge-vs-Johnson Energy Gap, Graph FTAP & Schnakenberg Dissipation:**
   - 4-way Cyclic Budget Bound (CBB) equivalence (`cbb_iff_dissipative_decomp`), dissipative
     quasi-metric axioms (`dissipativeDist_self_eq_zero`, `dissipativeDist_nonneg`,
     `dissipativeDist_triangle`), and signed minimum-cost shift
     (`signedMinCost_eq_dissipativeDist_add_potential`).
   - Exact Pythagorean Hodge-vs-Johnson gap (`dissipative_energy_ge_hodge_floor`,
     `dissipative_hits_hodge_floor_iff_harmonic_nonneg`,
     `negative_harmonic_edge_forces_strict_dissipative_gap`), bare-cycle gauge degeneracy
     (`bare_cycle_uniform_dissipation_gauge`), multiplicative no-arbitrage FTAP
     (`multiplicative_no_arbitrage_iff_pricing_potential`), Kolmogorov reversibility and
     Schnakenberg steady-state harmonic entropy production
     (`kolmogorov_reversibility_iff_detailed_balance`,
     `edge_entropy_production_nonneg_and_eq_zero_iff`,
     `schnakenberg_steady_state_harmonic_entropy_production`), orthogonal windup-pump split
     (`windup_pump_vs_dissipation_orthogonal_split`), and concrete non-vacuity witnesses
     (`hodge_negative_edge_strict_gap_witness`, `asymmetric_quasimetric_signed_negative_witness`).
6. **DPO Implicit-Reward 4-Cycle `L²` & `L∞` Hodge Floors:**
   - Exact partition cancellation (`dpo_partition_cancellation`), 4-cycle residue scaling
     (`dpo_squareCycle_eq`, `dpo_hodge_flat_iff_additive_reward`), simultaneous `L²`/`L∞`
     non-additivity floors (`dpo_logRatio_hodge_l2_and_linf_floors`), and exact linear scaling of
     global 4-cycle Hodge oscillation (`dpo_hodgeOscillation_eq`).

## Prior Art & Attribution

- **Weighted Discrete Hodge Decomposition & Cycle-Resistance Bounds** (`Mechanization of Known Theorem`):
  - Beno Eckmann (1944), *"Harmonische Funktionen und Randwertaufgaben in einem Komplex"*,
    *Commentarii Mathematici Helvetici* 17, pp. 240–255 — founded combinatorial Hodge theory and
    harmonic cochains on finite complexes.
  - Xiaoye Jiang, Lek-Heng Lim, Yuan Yao, and Yinyu Ye (2011), *"Statistical ranking and
    combinatorial Hodge theory"*, *Mathematical Programming* 127(1), pp. 203–244 — orthogonal
    decomposition of weighted graph 1-cochains into gradient (`im d_0`) and divergence-free/cyclic
    (`ker d_0^*`) components (HodgeRank).
  - Lek-Heng Lim (2020), *"Hodge Laplacians on Graphs"*, *SIAM Review* 62(3), pp. 685–715 — modern
    linear-algebraic exposition of discrete coboundaries, graph Laplacians, and Hodge
    decompositions.
- **Conservative–Dissipative Cost Holonomy & Hodge-vs-Johnson Energy Gap** (`Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`):
  - Lester R. Ford Jr. (1956) and Richard Bellman (1958), *"On a routing problem"*, *Quarterly of
    Applied Mathematics* 16(1), pp. 87–90 — shortest-path potentials exist if and only if no
    negative directed cycle exists.
  - Donald B. Johnson (1977), *"Efficient Algorithms for Shortest Paths in Sparse Networks"*,
    *Journal of the ACM* 24(1), pp. 1–13 — potential reweighting `C(e) + Φ(tgt e) - Φ(src e) ≥ 0`.
  - Richard M. Karp (1978), *"A characterization of the minimum cycle mean in a digraph"*,
    *Discrete Mathematics* 23(3), pp. 309–311.
  - Jürgen Schnakenberg (1976), *"Network theory of microscopic and macroscopic behavior of master
    equation systems"*, *Reviews of Modern Physics* 48(4), pp. 571–585 — gauge-invariant cycle
    affinities and thermodynamic dissipation.
  - Andrei N. Kolmogorov (1936) — cycle criterion for Markov chain reversibility and detailed
    balance; Rafael Rafailov et al. (NeurIPS 2023) — Direct Preference Optimization (DPO)
    implicit-reward log-ratio partition cancellation.

## Scope & Non-Claims

- **Weighted Discrete Hodge Decomposition:** Applies to finite directed multigraphs `(V, E)` with
  strictly positive edge weights `W : E → ℝ` and real-valued 0- and 1-cochains. Proves the
  1-complex (graph) gradient/harmonic orthogonal decomposition (`im d_0 ⊕ ker d_0^*`), discrete
  Poincaré exactness, and Cauchy–Schwarz cycle-resistance floors; does not include higher-degree
  (`q ≥ 2`) simplicial curl decompositions or continuous manifold Hodge theory.
- **Conservative–Dissipative Cost Holonomy & Arbitrage:** Applies to finite directed multigraphs
  with real edge costs `C : E → ℝ`. Formalizes the exact algebraic equivalence between
  no-negative-cycle conditions, potential reweightings, Farkas circulations, and the `L²` Hodge
  energy gap; does not model continuous-time stochastic arbitrage or infinite state spaces.
-/

set_option autoImplicit false

namespace StandaloneProofs.DiscreteHodgeAndTransport.WeightedDiscreteHodgeAndCycleArbitrageObstructions

open scoped BigOperators Matrix
open Finset

/-! ## 1. Directed Graphs, Cochains, Coboundary, Oriented Walks & Discrete Poincaré -/

section WalksAndPoincare

/-- Minimizer predicate for a real-valued boundary profile `f : B → ℝ`. -/
def Minimizes {B : Type*} (f : B → ℝ) (b : B) : Prop := ∀ x, f b ≤ f x

/-- Equality of minimizing sets of two profiles `f, g : B → ℝ`. -/
def SameMinima {B : Type*} (f g : B → ℝ) : Prop := ∀ b, Minimizes f b ↔ Minimizes g b

/-- Two profiles are load-equivalent iff they induce identical minimizers under every additive load `L`. -/
def LoadedEquivalent {B : Type*} (f g : B → ℝ) : Prop :=
  ∀ L : B → ℝ, SameMinima (fun b => f b + L b) (fun b => g b + L b)

theorem offset_preserves_minima {B : Type*} (f g : B → ℝ) (c : ℝ)
    (h : ∀ b, g b = f b + c) : SameMinima f g := by
  intro b
  constructor <;> intro hm x
  · rw [h b, h x]; linarith [hm x]
  · have hx := hm x; rw [h b, h x] at hx; exact (add_le_add_iff_right c).mp hx

theorem offset_loaded {B : Type*} (f g : B → ℝ) (c : ℝ)
    (h : ∀ b, g b = f b + c) : LoadedEquivalent f g := by
  intro L; apply offset_preserves_minima _ _ c; intro b; rw [h b]; ring

theorem loaded_iff_offset {B : Type*} [Nonempty B] (f g : B → ℝ) :
    LoadedEquivalent f g ↔ ∃ c, ∀ b, g b = f b + c := by
  constructor
  · intro h
    obtain ⟨b0⟩ := ‹Nonempty B›
    have hall : ∀ b, Minimizes (fun x => g x - f x) b := by
      intro b
      have hm : Minimizes (fun x => f x + -f x) b := by intro x; simp
      simpa only [sub_eq_add_neg] using (h (fun x => -f x) b).mp hm
    refine ⟨g b0 - f b0, fun b => ?_⟩
    have h1 := hall b b0; have h2 := hall b0 b; linarith
  · rintro ⟨c, hc⟩; exact offset_loaded f g c hc

theorem loaded_and_anchor_iff {B : Type*} (f g : B → ℝ) (b0 : B) :
    (LoadedEquivalent f g ∧ g b0 = f b0) ↔ g = f := by
  letI : Nonempty B := ⟨b0⟩
  constructor
  · rintro ⟨hl, ha⟩
    obtain ⟨c, hc⟩ := (loaded_iff_offset f g).mp hl
    have hz : c = 0 := by have h := hc b0; linarith
    funext b; simpa [hz] using hc b
  · intro he; subst g; exact ⟨offset_loaded f f 0 (by simp), rfl⟩

/-- A directed multigraph with vertex type `V`, edge type `E`, and incidence maps `src`, `tgt`. -/
structure DirGraph (V E : Type*) where
  src : E → V
  tgt : E → V

variable {V E : Type*}

/-- Discrete 0-to-1 coboundary (graph gradient): `(d₀ φ)(e) = φ(tgt e) - φ(src e)`. -/
def d0 (G : DirGraph V E) (φ : V → ℝ) (e : E) : ℝ :=
  φ (G.tgt e) - φ (G.src e)

/-- A 1-cochain `ω : E → ℝ` is exact if it is the coboundary of some 0-cochain `φ : V → ℝ`. -/
def IsExact (G : DirGraph V E) (ω : E → ℝ) : Prop :=
  ∃ φ : V → ℝ, ω = d0 G φ

@[simp] theorem d0_zero (G : DirGraph V E) : d0 G 0 = 0 := by funext e; simp [d0]
@[simp] theorem d0_const (G : DirGraph V E) (c : ℝ) : d0 G (fun _ => c) = 0 := by funext e; simp [d0]
theorem d0_add (G : DirGraph V E) (φ ψ : V → ℝ) : d0 G (φ + ψ) = d0 G φ + d0 G ψ := by
  funext e; simp [d0]; ring
theorem d0_sub (G : DirGraph V E) (φ ψ : V → ℝ) : d0 G (φ - ψ) = d0 G φ - d0 G ψ := by
  funext e; simp [d0]; ring
theorem d0_neg (G : DirGraph V E) (φ : V → ℝ) : d0 G (-φ) = -d0 G φ := by
  funext e; simp [d0]; ring
theorem d0_smul (G : DirGraph V E) (c : ℝ) (φ : V → ℝ) : d0 G (c • φ) = c • d0 G φ := by
  funext e; simp [d0]; ring

/-- Start vertex of an oriented step `(e, dir)`. -/
def stepStart (G : DirGraph V E) (s : E × Bool) : V :=
  if s.2 then G.src s.1 else G.tgt s.1

/-- End vertex of an oriented step `(e, dir)`. -/
def stepEnd (G : DirGraph V E) (s : E × Bool) : V :=
  if s.2 then G.tgt s.1 else G.src s.1

/-- Reversing the orientation of a single step. -/
def stepRev (s : E × Bool) : E × Bool := (s.1, !s.2)

/-- Signed evaluation of a 1-cochain `ω` on an oriented step. -/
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

theorem stepEval_neg (ω : E → ℝ) (s : E × Bool) :
    stepEval (-ω) s = -stepEval ω s := by
  cases h : s.2 <;> simp [stepEval, h]

/-- `IsWalk G u v w` holds when `w` is an oriented walk from `u` to `v`. -/
def IsWalk (G : DirGraph V E) : V → V → List (E × Bool) → Prop
  | u, v, [] => u = v
  | u, v, s :: ws => stepStart G s = u ∧ IsWalk G (stepEnd G s) v ws

/-- Line integral / circulation `∮_w ω` of a 1-cochain `ω` along a walk `w`. -/
def walkSum (ω : E → ℝ) : List (E × Bool) → ℝ
  | [] => 0
  | s :: ws => stepEval ω s + walkSum ω ws

/-- Reversal of an oriented walk. -/
def revWalk (w : List (E × Bool)) : List (E × Bool) :=
  (w.map stepRev).reverse

theorem isWalk_nil (G : DirGraph V E) (u : V) : IsWalk G u u [] := rfl
theorem isWalk_singleton_fwd (G : DirGraph V E) (e : E) : IsWalk G (G.src e) (G.tgt e) [(e, true)] := ⟨rfl, rfl⟩
theorem isWalk_singleton_bwd (G : DirGraph V E) (e : E) : IsWalk G (G.tgt e) (G.src e) [(e, false)] := ⟨rfl, rfl⟩

theorem isWalk_append (G : DirGraph V E) {u v x : V} {w₁ w₂ : List (E × Bool)}
    (h₁ : IsWalk G u v w₁) (h₂ : IsWalk G v x w₂) : IsWalk G u x (w₁ ++ w₂) := by
  induction w₁ generalizing u with
  | nil => cases h₁; exact h₂
  | cons s ws ih => exact ⟨h₁.1, ih h₁.2⟩

theorem walkSum_append (ω : E → ℝ) (w₁ w₂ : List (E × Bool)) :
    walkSum ω (w₁ ++ w₂) = walkSum ω w₁ + walkSum ω w₂ := by
  induction w₁ with
  | nil => simp [walkSum]
  | cons s ws ih => simp [walkSum, ih, add_assoc]

theorem isWalk_rev (G : DirGraph V E) {u v : V} {w : List (E × Bool)}
    (hw : IsWalk G u v w) : IsWalk G v u (revWalk w) := by
  induction w generalizing u with
  | nil => cases hw; rfl
  | cons s ws ih =>
    rcases hw with ⟨hs, hws⟩
    have h1 : IsWalk G v (stepEnd G s) (revWalk ws) := ih hws
    have h2 : IsWalk G (stepEnd G s) u [stepRev s] := by
      refine ⟨stepStart_rev G s, ?_⟩; rw [stepEnd_rev, hs]; rfl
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
  | cons s ws ih => simp only [walkSum, stepEval_add, ih]; ring

theorem walkSum_sub (ω η : E → ℝ) (w : List (E × Bool)) :
    walkSum (ω - η) w = walkSum ω w - walkSum η w := by
  induction w with
  | nil => simp [walkSum]
  | cons s ws ih => simp only [walkSum, stepEval_sub, ih]; ring

@[simp] theorem walkSum_zero (w : List (E × Bool)) : walkSum (0 : E → ℝ) w = 0 := by
  induction w with
  | nil => rfl
  | cons s ws ih => cases h : s.2 <;> simp [walkSum, stepEval, h, ih]

/-- **Fundamental Theorem of Discrete Line Integrals:**
`walkSum (d0 G φ) w = φ v - φ u` for any oriented walk `w` from `u` to `v`. -/
theorem walkSum_d0 (G : DirGraph V E) (φ : V → ℝ) {u v : V} {w : List (E × Bool)}
    (hw : IsWalk G u v w) : walkSum (d0 G φ) w = φ v - φ u := by
  induction w generalizing u with
  | nil => cases hw; simp [walkSum]
  | cons s ws ih =>
    rcases hw with ⟨hs, hws⟩
    rw [walkSum, stepEval_d0, hs, ih hws]; ring

theorem d0_cycleSum_zero (G : DirGraph V E) (φ : V → ℝ) {u : V} {γ : List (E × Bool)}
    (hγ : IsWalk G u u γ) : walkSum (d0 G φ) γ = 0 := by
  rw [walkSum_d0 G φ hγ, sub_self]

theorem exact_cycleSum_zero (G : DirGraph V E) {ω : E → ℝ} (hex : IsExact G ω)
    {u : V} {γ : List (E × Bool)} (hγ : IsWalk G u u γ) : walkSum ω γ = 0 := by
  rcases hex with ⟨φ, rfl⟩; exact d0_cycleSum_zero G φ hγ

def Reachable (G : DirGraph V E) (u v : V) : Prop :=
  ∃ w : List (E × Bool), IsWalk G u v w

theorem reachable_equivalence (G : DirGraph V E) : Equivalence (Reachable G) where
  refl u := ⟨[], isWalk_nil G u⟩
  symm := fun ⟨w, hw⟩ => ⟨revWalk w, isWalk_rev G hw⟩
  trans := fun ⟨w₁, h₁⟩ ⟨w₂, h₂⟩ => ⟨w₁ ++ w₂, isWalk_append G h₁ h₂⟩

def IsConnected (G : DirGraph V E) : Prop := ∀ u v : V, Reachable G u v

/-- **Discrete Poincaré / Gluing Theorem:** on any directed graph `G`, a 1-cochain `ω` is exact
(`∃ φ, ω = d0 G φ`) iff `walkSum ω γ = 0` on every closed oriented walk `γ`. -/
theorem exact_iff_zero_cycle_residue (G : DirGraph V E) (ω : E → ℝ) :
    IsExact G ω ↔ ∀ (u : V) (γ : List (E × Bool)), IsWalk G u u γ → walkSum ω γ = 0 := by
  constructor
  · intro hex u γ hγ; exact exact_cycleSum_zero G hex hγ
  · intro hzero
    let S : Setoid V := ⟨Reachable G, reachable_equivalence G⟩
    let root : V → V := fun v => @Quotient.out V S (Quotient.mk S v)
    have hroot_reach : ∀ v : V, Reachable G (root v) v := fun v =>
      @Quotient.exact V S (root v) v (Quotient.out_eq (Quotient.mk S v))
    choose path hpath using hroot_reach
    refine ⟨fun v => walkSum ω (path v), ?_⟩
    funext e
    have hrel : Reachable G (G.src e) (G.tgt e) := ⟨[(e, true)], isWalk_singleton_fwd G e⟩
    have hroot_eq : root (G.src e) = root (G.tgt e) :=
      congrArg (@Quotient.out V S) (Quotient.sound hrel)
    have hwalk_src : IsWalk G (root (G.src e)) (G.src e) (path (G.src e)) := hpath (G.src e)
    have hwalk_tgt : IsWalk G (root (G.src e)) (G.tgt e) (path (G.tgt e)) := by
      simpa only [hroot_eq] using hpath (G.tgt e)
    let γ : List (E × Bool) := path (G.src e) ++ [(e, true)] ++ revWalk (path (G.tgt e))
    have hclosed : IsWalk G (root (G.src e)) (root (G.src e)) γ := by
      apply isWalk_append G
      · exact isWalk_append G hwalk_src (isWalk_singleton_fwd G e)
      · exact isWalk_rev G hwalk_tgt
    have hsum := hzero (root (G.src e)) γ hclosed
    simp only [γ, walkSum_append, walkSum, stepEval, ↓reduceIte, add_zero, walkSum_rev] at hsum
    dsimp only [d0]; linarith

theorem exact_anchored (G : DirGraph V E) (r : V) (ω : E → ℝ)
    (hzero : ∀ (u : V) (γ : List (E × Bool)), IsWalk G u u γ → walkSum ω γ = 0) :
    ∃ φ : V → ℝ, φ r = 0 ∧ ω = d0 G φ := by
  rcases (exact_iff_zero_cycle_residue G ω).mpr hzero with ⟨φ₀, hφ₀⟩
  refine ⟨fun v => φ₀ v - φ₀ r, sub_self _, ?_⟩
  rw [hφ₀]; funext e; simp [d0]

theorem d0_eq_iff_offset_of_connected [Nonempty V] (G : DirGraph V E) (hconn : IsConnected G)
    (φ ψ : V → ℝ) :
    d0 G φ = d0 G ψ ↔ ∃ c : ℝ, ∀ v : V, ψ v = φ v + c := by
  constructor
  · intro heq
    obtain ⟨r⟩ := ‹Nonempty V›
    refine ⟨ψ r - φ r, fun v => ?_⟩
    rcases hconn r v with ⟨w, hw⟩
    have h1 := walkSum_d0 G φ hw; have h2 := walkSum_d0 G ψ hw
    rw [heq] at h1; linarith
  · rintro ⟨c, hc⟩; funext e; simp only [d0, hc]; ring

/-- On a connected nonempty graph, `ker d₀` coincides with additive-load equivalence `LoadedEquivalent`. -/
theorem d0_eq_iff_loadedEquivalent [Nonempty V] (G : DirGraph V E) (hconn : IsConnected G)
    (φ ψ : V → ℝ) :
    d0 G φ = d0 G ψ ↔ LoadedEquivalent φ ψ := by
  rw [d0_eq_iff_offset_of_connected G hconn φ ψ, loaded_iff_offset φ ψ]

/-- Anchoring one vertex on a connected graph fixes the coboundary potential uniquely. -/
theorem d0_eq_and_anchor_iff (G : DirGraph V E) (hconn : IsConnected G) (r : V) (φ ψ : V → ℝ) :
    (d0 G φ = d0 G ψ ∧ ψ r = φ r) ↔ ψ = φ := by
  letI : Nonempty V := ⟨r⟩
  rw [d0_eq_iff_loadedEquivalent G hconn φ ψ, loaded_and_anchor_iff φ ψ r]

end WalksAndPoincare

/-! ## 2. Weighted Discrete Hodge Decomposition & Cycle-Resistance Bounds -/

section WeightedHodgeDecomposition

variable {V E : Type*} [DecidableEq V] [Fintype V] [Fintype E]

/-- Weighted inner product on 1-cochains: `⟨ω, η⟩_W = ∑ e, W e * ω e * η e`. -/
def inner1 (W : E → ℝ) (ω η : E → ℝ) : ℝ :=
  ∑ e : E, W e * ω e * η e

/-- Weighted `L²` Dirichlet energy of a 1-cochain: `‖ω‖_W² = ∑ e, W e * (ω e)²`. -/
def energy (W : E → ℝ) (ω : E → ℝ) : ℝ :=
  inner1 W ω ω

/-- Weighted divergence (adjoint `d₀*` of coboundary `d₀`) at vertex `v`. -/
def wdiv (G : DirGraph V E) (W : E → ℝ) (η : E → ℝ) (v : V) : ℝ :=
  (∑ e : E, if G.tgt e = v then W e * η e else 0) -
    (∑ e : E, if G.src e = v then W e * η e else 0)

/-- Unit-weight boundary operator (`B c`): vertex net inflow minus outflow. -/
def boundary (G : DirGraph V E) (c : E → ℝ) (v : V) : ℝ :=
  wdiv G (fun _ => 1) c v

/-- A 1-cochain `h` is weighted harmonic (co-closed / divergence-free) when `wdiv G W h = 0`. -/
def IsHarmonic (G : DirGraph V E) (W : E → ℝ) (h : E → ℝ) : Prop :=
  wdiv G W h = 0

omit [DecidableEq V] [Fintype V] in
theorem inner1_symm (W ω η : E → ℝ) : inner1 W ω η = inner1 W η ω :=
  Finset.sum_congr rfl fun _ _ => by ring

omit [DecidableEq V] [Fintype V] in
theorem inner1_add_left (W ω₁ ω₂ η : E → ℝ) :
    inner1 W (ω₁ + ω₂) η = inner1 W ω₁ η + inner1 W ω₂ η := by
  simp only [inner1, Pi.add_apply, ← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun _ _ => by ring

omit [DecidableEq V] [Fintype V] in
theorem inner1_add_right (W ω η₁ η₂ : E → ℝ) :
    inner1 W ω (η₁ + η₂) = inner1 W ω η₁ + inner1 W ω η₂ := by
  rw [inner1_symm, inner1_add_left, inner1_symm, inner1_symm W η₂]

omit [DecidableEq V] [Fintype V] in
theorem energy_eq_sum_sq (W ω : E → ℝ) :
    energy W ω = ∑ e : E, W e * (ω e) ^ 2 :=
  Finset.sum_congr rfl fun _ _ => by ring

omit [DecidableEq V] [Fintype V] in
theorem energy_nonneg (W : E → ℝ) (hW : ∀ e, 0 ≤ W e) (ω : E → ℝ) : 0 ≤ energy W ω := by
  rw [energy_eq_sum_sq]; exact Finset.sum_nonneg fun e _ => mul_nonneg (hW e) (sq_nonneg (ω e))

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

omit [DecidableEq V] [Fintype V] in
theorem energy_pos_of_ne_zero (W : E → ℝ) (hW : ∀ e, 0 < W e) {ω : E → ℝ} (hne : ω ≠ 0) :
    0 < energy W ω :=
  lt_of_le_of_ne (energy_nonneg W (fun e => (hW e).le) ω)
    (Ne.symm (mt (energy_eq_zero_iff W hW ω).mp hne))

omit [DecidableEq V] [Fintype V] in
theorem energy_add_of_ortho (W ω η : E → ℝ) (hortho : inner1 W ω η = 0) :
    energy W (ω + η) = energy W ω + energy W η := by
  unfold energy
  rw [inner1_add_left, inner1_add_right, inner1_add_right, inner1_symm W η ω, hortho]; ring

/-- **Discrete Integration by Parts (Adjointness of `d₀` and `wdiv`):**
`⟨d₀ φ, η⟩_W = ∑ v, φ v * (wdiv G W η) v`. -/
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
  · intro hortho; funext v
    have hv := hortho (fun u => if u = v then 1 else 0)
    rw [inner1_d0_eq_sum_wdiv] at hv; simpa using hv

theorem energy_hodge_split (G : DirGraph V E) (W : E → ℝ) (φ : V → ℝ) {h : E → ℝ}
    (hh : IsHarmonic G W h) : energy W (d0 G φ + h) = energy W (d0 G φ) + energy W h :=
  energy_add_of_ortho W (d0 G φ) h (inner_exact_harmonic_zero G W φ hh)

/-- **Uniqueness of the Weighted Discrete Hodge Decomposition.** -/
theorem hodge_decomposition_unique (G : DirGraph V E) (W : E → ℝ) (hW : ∀ e, 0 < W e)
    {ω : E → ℝ} {φ₁ φ₂ : V → ℝ} {h₁ h₂ : E → ℝ}
    (h1 : ω = d0 G φ₁ + h₁) (hh₁ : IsHarmonic G W h₁)
    (h2 : ω = d0 G φ₂ + h₂) (hh₂ : IsHarmonic G W h₂) :
    d0 G φ₁ = d0 G φ₂ ∧ h₁ = h₂ := by
  have hdiff : h₁ - h₂ = d0 G (φ₂ - φ₁) := by
    rw [d0_sub]; funext e
    have he := congrFun (h1.symm.trans h2) e
    simp only [Pi.add_apply, Pi.sub_apply] at he ⊢; linarith
  have hharm : IsHarmonic G W (h₁ - h₂) := by
    rw [isHarmonic_iff_ortho_d0]; intro ψ
    have hsub : inner1 W (d0 G ψ) (h₁ - h₂) = inner1 W (d0 G ψ) h₁ - inner1 W (d0 G ψ) h₂ := by
      simp only [inner1, Pi.sub_apply, ← Finset.sum_sub_distrib]
      exact Finset.sum_congr rfl fun _ _ => by ring
    rw [hsub, inner_exact_harmonic_zero G W ψ hh₁, inner_exact_harmonic_zero G W ψ hh₂, sub_self]
  have henergy : energy W (h₁ - h₂) = 0 := by
    change inner1 W (h₁ - h₂) (h₁ - h₂) = 0
    rw [hdiff]; exact inner_exact_harmonic_zero G W (φ₂ - φ₁) (hdiff ▸ hharm)
  have hheq : h₁ = h₂ := sub_eq_zero.mp ((energy_eq_zero_iff W hW _).mp henergy)
  exact ⟨add_right_cancel (hheq ▸ h1.symm.trans h2), hheq⟩

/-- **Existence of the Weighted Discrete Hodge Orthogonal Decomposition (`im d₀ ⊕_W ker d₀*`).** -/
theorem hodge_decomposition (G : DirGraph V E) (W : E → ℝ) (hW : ∀ e, 0 < W e) (ω : E → ℝ) :
    ∃ (φ : V → ℝ) (h : E → ℝ),
      ω = d0 G φ + h ∧
      IsHarmonic G W h ∧
      inner1 W (d0 G φ) h = 0 ∧
      energy W ω = energy W (d0 G φ) + energy W h := by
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
  exact ⟨φ, h, hdecomp, hharm, inner_exact_harmonic_zero G W φ hharm,
    by rw [hdecomp]; exact energy_hodge_split G W φ hharm⟩

/-- **Minimum `L²` Optimality of the Hodge Potential.** -/
theorem hodge_min_l2 (G : DirGraph V E) (W : E → ℝ) (hW : ∀ e, 0 < W e)
    {ω : E → ℝ} {φ : V → ℝ} {h : E → ℝ}
    (hdecomp : ω = d0 G φ + h) (hh : IsHarmonic G W h) (ψ : V → ℝ) :
    energy W (ω - d0 G ψ) = energy W h + energy W (d0 G (φ - ψ)) ∧
    energy W h ≤ energy W (ω - d0 G ψ) ∧
    (energy W (ω - d0 G ψ) = energy W h ↔ d0 G ψ = d0 G φ) := by
  have hrew : ω - d0 G ψ = d0 G (φ - ψ) + h := by
    rw [hdecomp, d0_sub]; funext e; simp only [Pi.add_apply, Pi.sub_apply]; ring
  have hsplit : energy W (ω - d0 G ψ) = energy W (d0 G (φ - ψ)) + energy W h :=
    hrew ▸ energy_hodge_split G W (φ - ψ) hh
  have hnonneg : 0 ≤ energy W (d0 G (φ - ψ)) := energy_nonneg W (fun e => (hW e).le) _
  refine ⟨by linarith, by linarith, ⟨fun heq => ?_, fun heq => ?_⟩⟩
  · have hd0z : d0 G (φ - ψ) = 0 := (energy_eq_zero_iff W hW _).mp (by linarith)
    rw [d0_sub] at hd0z; exact (sub_eq_zero.mp hd0z).symm
  · have hd0z : d0 G (φ - ψ) = 0 := by rw [d0_sub, heq, sub_self]
    rw [hsplit, hd0z, (energy_eq_zero_iff W hW 0).mpr rfl, zero_add]

omit [DecidableEq V] [Fintype V] [Fintype E] in
theorem walkSum_eq_walkSum_harmonic (G : DirGraph V E) {ω : E → ℝ} {φ : V → ℝ} {h : E → ℝ}
    (hdecomp : ω = d0 G φ + h) {u : V} {γ : List (E × Bool)} (hγ : IsWalk G u u γ) :
    walkSum ω γ = walkSum h γ := by
  rw [hdecomp, walkSum_add, d0_cycleSum_zero G φ hγ, zero_add]

omit [DecidableEq V] [Fintype V] in
theorem nonzero_cycle_residue_pos_energy (G : DirGraph V E) (W : E → ℝ) (hW : ∀ e, 0 < W e)
    {ω : E → ℝ} {φ : V → ℝ} {h : E → ℝ} (hdecomp : ω = d0 G φ + h)
    {u : V} {γ : List (E × Bool)} (hγ : IsWalk G u u γ) (hne : walkSum ω γ ≠ 0) :
    0 < energy W h :=
  energy_pos_of_ne_zero W hW fun hh0 => hne (by rw [walkSum_eq_walkSum_harmonic G hdecomp hγ, hh0, walkSum_zero])

/-- Signed edge multiplicity of edge `e` along an oriented walk `γ`. -/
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

/-- Effective weighted resistance of a closed walk `γ`: `R_W(γ) = ∑ e, (count_γ(e))² / W(e)`. -/
noncomputable def cycleResistance [DecidableEq E] (W : E → ℝ) (γ : List (E × Bool)) : ℝ :=
  ∑ e : E, (walkCount γ e) ^ 2 / W e

omit [DecidableEq V] [Fintype V] in
/-- **Quantitative Cauchy–Schwarz Cycle-Resistance Lower Bound:**
`(walkSum ω γ)² ≤ cycleResistance W γ * energy W h`. -/
theorem cycle_residue_sq_le_resistance_mul_energy [DecidableEq E]
    (G : DirGraph V E) (W : E → ℝ) (hW : ∀ e, 0 < W e)
    {ω : E → ℝ} {φ : V → ℝ} {h : E → ℝ} (hdecomp : ω = d0 G φ + h)
    {u : V} {γ : List (E × Bool)} (hγ : IsWalk G u u γ) :
    (walkSum ω γ) ^ 2 ≤ cycleResistance W γ * energy W h := by
  rw [walkSum_eq_walkSum_harmonic G hdecomp hγ, walkSum_eq_sum_walkCount]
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

/-- **Algebraic Cycle-Space Exactness Law (`IsExact G ω ↔ ker B ⊥ ω`).** -/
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
      ⟨φ, h, hdecomp, hharm, hinner, _⟩
    have hzero := hortho h hharm
    have hsum : inner1 (fun _ => 1) ω h = ∑ e : E, ω e * h e :=
      Finset.sum_congr rfl fun _ _ => by ring
    have h2 : inner1 (fun _ => 1) ω h = inner1 (fun _ => 1) (d0 G φ) h + energy (fun _ => 1) h := by
      rw [hdecomp, inner1_add_left]; rfl
    have hh0 : h = 0 := (energy_eq_zero_iff (fun _ => 1) (fun _ => zero_lt_one) h).mp (by linarith)
    exact ⟨φ, by rw [hdecomp, hh0, add_zero]⟩

theorem zero_cycle_residue_iff_cycleSpace_ortho (G : DirGraph V E) (ω : E → ℝ) :
    (∀ (u : V) (γ : List (E × Bool)), IsWalk G u u γ → walkSum ω γ = 0) ↔
      (∀ c : E → ℝ, boundary G c = 0 → (∑ e : E, ω e * c e) = 0) :=
  (exact_iff_zero_cycle_residue G ω).symm.trans (exact_iff_cycleSpace_ortho G ω)

omit [Fintype V] in
theorem exact_iff_harmonic_energy_zero (G : DirGraph V E) (W : E → ℝ) (hW : ∀ e, 0 < W e)
    (ω : E → ℝ) :
    IsExact G ω ↔
      ∃ (φ : V → ℝ) (h : E → ℝ), ω = d0 G φ + h ∧ IsHarmonic G W h ∧ energy W h = 0 := by
  constructor
  · rintro ⟨φ, rfl⟩
    exact ⟨φ, 0, by simp, funext fun _ => by simp [wdiv], (energy_eq_zero_iff W hW 0).mpr rfl⟩
  · rintro ⟨φ, h, hdecomp, _, henergy⟩
    exact ⟨φ, by rw [hdecomp, (energy_eq_zero_iff W hW h).mp henergy, add_zero]⟩

/-- Vector-valued 1-cochain exactness iff orthogonal to the cycle space `ker B`. -/
theorem vector_exact_iff_cycleSpace_ortho {M : Type*} (G : DirGraph V E) (η : E → M → ℝ) :
    (∃ Φ : V → M → ℝ, ∀ e m, η e m = Φ (G.tgt e) m - Φ (G.src e) m) ↔
      (∀ c : E → ℝ, boundary G c = 0 → ∀ m : M, (∑ e : E, η e m * c e) = 0) := by
  constructor
  · rintro ⟨Φ, hΦ⟩ c hc m
    exact (exact_iff_cycleSpace_ortho G (fun e => η e m)).mp
      ⟨fun v => Φ v m, funext fun e => hΦ e m⟩ c hc
  · intro hortho
    have hcoord : ∀ m : M, ∃ φ : V → ℝ, ∀ e, η e m = φ (G.tgt e) - φ (G.src e) := fun m => by
      rcases (exact_iff_cycleSpace_ortho G (fun e => η e m)).mpr (fun c hc => hortho c hc m) with ⟨φ, hφ⟩
      exact ⟨φ, fun e => congrFun hφ e⟩
    choose Φ hΦ using hcoord
    exact ⟨fun v m => Φ m v, fun e m => hΦ m e⟩

omit [DecidableEq V] [Fintype V] [Fintype E] in
theorem abs_walkSum_le_length_mul_bound (η : E → ℝ) (γ : List (E × Bool)) (M : ℝ)
    (hM : ∀ s ∈ γ, |η s.1| ≤ M) : |walkSum η γ| ≤ (γ.length : ℝ) * M := by
  induction γ with
  | nil => simp [walkSum]
  | cons s ws ih =>
    have hs : |stepEval η s| ≤ M := by
      have h1 := hM s List.mem_cons_self; cases hb : s.2 <;> simp [stepEval, hb, h1]
    have hws := ih (fun t ht => hM t (List.mem_cons_of_mem s ht))
    have htri := abs_add_le (stepEval η s) (walkSum η ws)
    simp only [walkSum, List.length_cons, Nat.cast_add, Nat.cast_one]; linarith

omit [DecidableEq V] [Fintype V] [Fintype E] in
theorem abs_walkSum_lt_length_mul_bound (η : E → ℝ) (γ : List (E × Bool))
    (hne : γ ≠ []) (M : ℝ) (hM : ∀ s ∈ γ, |η s.1| < M) :
    |walkSum η γ| < (γ.length : ℝ) * M := by
  cases γ with
  | nil => exact absurd rfl hne
  | cons s ws =>
    have hs : |stepEval η s| < M := by
      have h1 := hM s List.mem_cons_self; cases hb : s.2 <;> simp [stepEval, hb, h1]
    have hws := abs_walkSum_le_length_mul_bound η ws M
      (fun t ht => (hM t (List.mem_cons_of_mem s ht)).le)
    have htri := abs_add_le (stepEval η s) (walkSum η ws)
    simp only [walkSum, List.length_cons, Nat.cast_add, Nat.cast_one]; linarith

omit [DecidableEq V] [Fintype V] [Fintype E] in
/-- **Sharp `L∞` Worst-Edge Coboundary Impossibility Bound:**
every global potential `φ : V → ℝ` incurs pointwise error `|ω e - d₀ φ e| ≥ |∮_γ ω| / |γ|`
on at least one edge of every nonempty closed walk `γ`. -/
theorem cycle_residue_linf_lower (G : DirGraph V E) (ω : E → ℝ) (φ : V → ℝ)
    {u : V} {γ : List (E × Bool)} (hγ : IsWalk G u u γ) (hne : γ ≠ []) :
    ∃ s ∈ γ, |walkSum ω γ| / (γ.length : ℝ) ≤ |ω s.1 - d0 G φ s.1| := by
  by_contra hnone; push Not at hnone
  have hlen_pos : (0 : ℝ) < (γ.length : ℝ) := Nat.cast_pos.mpr (List.length_pos_of_ne_nil hne)
  have hlt := abs_walkSum_lt_length_mul_bound (ω - d0 G φ) γ hne
    (|walkSum ω γ| / (γ.length : ℝ)) (fun s hs => hnone s hs)
  have hres : walkSum (ω - d0 G φ) γ = walkSum ω γ := by
    rw [walkSum_sub, d0_cycleSum_zero G φ hγ, sub_zero]
  rw [hres, mul_div_cancel₀ _ (ne_of_gt hlen_pos)] at hlt
  exact lt_irrefl _ hlt

end WeightedHodgeDecomposition

/-! ## 3. 2×2 Square 4-Cycle Obstruction Bridge & Refinement-Tower Energy Monotonicity -/

section SquareAndSaturationBridges

/-- Strict sign-certificate predicate: `h` lies on `g`'s side of zero by more than `|g - h|`. -/
def certified (g h : ℝ) : Prop := (0 < g ∧ |g - h| < h) ∨ (g < 0 ∧ |g - h| < -h)

theorem certified_sign {g h : ℝ} (c : certified g h) : (0 < g ∧ 0 < h) ∨ (g < 0 ∧ h < 0) := by
  rcases c with ⟨hg, hc⟩ | ⟨hg, hc⟩
  · left; exact ⟨hg, lt_of_le_of_lt (abs_nonneg _) hc⟩
  · right; refine ⟨hg, ?_⟩; have := abs_nonneg (g - h); linarith

theorem cert_pos {g h : ℝ} (c : certified g h) (hg : 0 < g) : 0 < h := by
  rcases certified_sign c with ⟨_, q⟩ | ⟨m, _⟩
  · exact q
  · linarith

theorem cert_neg {g h : ℝ} (c : certified g h) (hg : g < 0) : h < 0 := by
  rcases certified_sign c with ⟨m, _⟩ | ⟨_, q⟩
  · linarith
  · exact q

/-- The directed 4-cycle graph on the `2 × 2` square. -/
def squareGraph : DirGraph (Fin 2 × Fin 2) (Fin 4) where
  src
    | ⟨0, _⟩ => (0, 0)
    | ⟨1, _⟩ => (0, 1)
    | ⟨2, _⟩ => (1, 1)
    | ⟨3, _⟩ => (1, 0)
  tgt
    | ⟨0, _⟩ => (0, 1)
    | ⟨1, _⟩ => (1, 1)
    | ⟨2, _⟩ => (1, 0)
    | ⟨3, _⟩ => (0, 0)

def squareCycle : List (Fin 4 × Bool) :=
  [(0, true), (1, true), (2, true), (3, true)]

theorem squareCycle_isWalk : IsWalk squareGraph (0, 0) (0, 0) squareCycle :=
  ⟨rfl, rfl, rfl, rfl, rfl⟩

def squareCochain (h : Fin 2 → Fin 2 → ℝ) : Fin 4 → ℝ
  | ⟨0, _⟩ => h 0 0
  | ⟨1, _⟩ => -h 0 1
  | ⟨2, _⟩ => h 1 1
  | ⟨3, _⟩ => -h 1 0

theorem squareCycle_residue_eq_four_corner (h : Fin 2 → Fin 2 → ℝ) :
    walkSum (squareCochain h) squareCycle = h 1 1 - h 0 1 - h 1 0 + h 0 0 := by
  simp only [squareCycle, walkSum, stepEval, ↓reduceIte, squareCochain]; ring

def additiveSquarePotential (l r : Fin 2 → ℝ) : Fin 2 × Fin 2 → ℝ
  | (0, 0) => 0
  | (0, 1) => l 0 + r 0
  | (1, 1) => r 0 - r 1
  | (1, 0) => l 1 + r 0

theorem additive_squareCochain_eq_d0 (l r : Fin 2 → ℝ) :
    squareCochain (fun i j => l i + r j) = d0 squareGraph (additiveSquarePotential l r) := by
  funext e; fin_cases e <;> simp [squareCochain, d0, squareGraph, additiveSquarePotential] <;> ring

theorem additive_squareCochain_exact (l r : Fin 2 → ℝ) :
    IsExact squareGraph (squareCochain (fun i j => l i + r j)) :=
  ⟨additiveSquarePotential l r, additive_squareCochain_eq_d0 l r⟩

theorem square_additive_iff_exact_iff_zero_residue (h : Fin 2 → Fin 2 → ℝ) :
    ((∃ l r : Fin 2 → ℝ, ∀ i j, h i j = l i + r j) ↔
      IsExact squareGraph (squareCochain h)) ∧
    (IsExact squareGraph (squareCochain h) ↔ h 1 1 - h 0 1 - h 1 0 + h 0 0 = 0) := by
  have h1 : (∃ l r : Fin 2 → ℝ, ∀ i j, h i j = l i + r j) →
      IsExact squareGraph (squareCochain h) := by
    rintro ⟨l, r, hlr⟩
    have heq : h = fun i j => l i + r j := by funext i j; exact hlr i j
    rw [heq]; exact additive_squareCochain_exact l r
  have h2 : IsExact squareGraph (squareCochain h) → h 1 1 - h 0 1 - h 1 0 + h 0 0 = 0 := by
    intro hex; rw [← squareCycle_residue_eq_four_corner h]
    exact exact_cycleSum_zero squareGraph hex squareCycle_isWalk
  have h3 : h 1 1 - h 0 1 - h 1 0 + h 0 0 = 0 →
      ∃ l r : Fin 2 → ℝ, ∀ i j, h i j = l i + r j := by
    intro hz
    refine ⟨fun i => if i = 0 then h 0 0 else h 1 0,
      fun j => if j = 0 then 0 else h 0 1 - h 0 0, ?_⟩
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
  have hdecomp : ω = d0 squareGraph φ + err := by funext e; simp [err]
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

theorem squareCochain_exact_harmonic_energy (h : Fin 2 → Fin 2 → ℝ) :
    ∃ (φ : Fin 2 × Fin 2 → ℝ) (harm : Fin 4 → ℝ),
      squareCochain h = d0 squareGraph φ + harm ∧
      IsHarmonic squareGraph (fun _ => 1) harm ∧
      energy (fun _ => 1) harm = (h 1 1 - h 0 1 - h 1 0 + h 0 0) ^ 2 / 4 := by
  let ρ : ℝ := (h 1 1 - h 0 1 - h 1 0 + h 0 0) / 4
  let harm : Fin 4 → ℝ := fun _ => ρ
  let φ : Fin 2 × Fin 2 → ℝ := fun
    | (0, 0) => 0
    | (0, 1) => h 0 0 - ρ
    | (1, 1) => h 0 0 - h 0 1 - 2 * ρ
    | (1, 0) => h 1 0 + ρ
  refine ⟨φ, harm, ?_, ?_, ?_⟩
  · funext e; fin_cases e <;> simp only [squareCochain, d0, squareGraph, φ, harm, Pi.add_apply, ρ] <;> ring
  · funext v; rcases v with ⟨i, j⟩
    fin_cases i <;> fin_cases j <;> simp [wdiv, squareGraph, harm, Fin.sum_univ_four]
  · rw [energy_eq_sum_sq, Fin.sum_univ_four]; simp only [harm, ρ, one_mul]; ring

theorem checkerboard_certified_cycle_residue_neg (g h : Fin 2 → Fin 2 → ℝ)
    (s₀₀ : g 0 0 < 0) (s₀₁ : 0 < g 0 1) (s₁₀ : 0 < g 1 0) (s₁₁ : g 1 1 < 0)
    (hcert : ∀ i j, certified (g i j) (h i j)) :
    walkSum (squareCochain h) squareCycle < 0 ∧
    ¬ IsExact squareGraph (squareCochain h) := by
  have h00 : h 0 0 < 0 := cert_neg (hcert 0 0) s₀₀
  have h01 : 0 < h 0 1 := cert_pos (hcert 0 1) s₀₁
  have h10 : 0 < h 1 0 := cert_pos (hcert 1 0) s₁₀
  have h11 : h 1 1 < 0 := cert_neg (hcert 1 1) s₁₁
  have hneg : walkSum (squareCochain h) squareCycle < 0 := by
    rw [squareCycle_residue_eq_four_corner]; linarith
  exact ⟨hneg, fun hex => by linarith [exact_cycleSum_zero squareGraph hex squareCycle_isWalk]⟩

theorem checkerboard_no_additive_certificate_via_hodge (l₀ l₁ r₀ r₁ : ℝ) (g₀₀ g₀₁ g₁₀ g₁₁ : ℝ)
    (s₀₀ : g₀₀ < 0) (s₀₁ : 0 < g₀₁) (s₁₀ : 0 < g₁₀) (s₁₁ : g₁₁ < 0) :
    ¬ (certified g₀₀ (l₀ + r₀) ∧ certified g₀₁ (l₀ + r₁) ∧
       certified g₁₀ (l₁ + r₀) ∧ certified g₁₁ (l₁ + r₁)) := by
  rintro ⟨c₀₀, c₀₁, c₁₀, c₁₁⟩
  let l : Fin 2 → ℝ := fun i => if i = 0 then l₀ else l₁
  let r : Fin 2 → ℝ := fun j => if j = 0 then r₀ else r₁
  let g : Fin 2 → Fin 2 → ℝ := fun i j =>
    match i, j with
    | ⟨0, _⟩, ⟨0, _⟩ => g₀₀
    | ⟨0, _⟩, ⟨1, _⟩ => g₀₁
    | ⟨1, _⟩, ⟨0, _⟩ => g₁₀
    | ⟨1, _⟩, ⟨1, _⟩ => g₁₁
  have hcert : ∀ i j, certified (g i j) (l i + r j) := fun i j => by
    fin_cases i <;> fin_cases j <;> simpa [g, l, r]
  exact (checkerboard_certified_cycle_residue_neg g (fun i j => l i + r j)
    s₀₀ s₀₁ s₁₀ s₁₁ hcert).2 (additive_squareCochain_exact l r)

/-- A refinement poset `P` with monotone carriers `R p ⊆ R q` and trace-factorizing equivalences `E p`. -/
structure RefinementTower (P U : Type*) [PartialOrder P] where
  R : P → Set U
  monoR : ∀ {p q : P}, p ≤ q → R p ⊆ R q
  E : P → U → U → Prop
  equivE : ∀ p : P, Equivalence (E p)
  traceFactor : ∀ {p q : P}, p ≤ q → ∀ {x y : U}, x ∈ R p → y ∈ R p → E q x y → E p x y

/-- Pointwise Beck–Chevalley realized-support saturation cell `BC(k, j, i)`. -/
def RefinementTower.BC {P U : Type*} [PartialOrder P] (T : RefinementTower P U) (k j i : P) : Prop :=
  ∀ y ∈ T.R j, ∀ a ∈ T.R i, T.E j y a → ∃ a' ∈ T.R i, T.E k y a'

variable {V E : Type*}

def d0Eq (G : DirGraph V E) (S : Finset E) (φ ψ : V → ℝ) : Prop :=
  ∀ e ∈ S, d0 G φ e = d0 G ψ e

def coboundaryTower (G : DirGraph V E) : RefinementTower (Finset E) (V → ℝ) where
  R _ := Set.univ
  monoR _ _ _ := trivial
  E S := d0Eq G S
  equivE _ :=
    ⟨fun _ _ _ => rfl,
     fun h e he => (h e he).symm,
     fun h1 h2 e he => (h1 e he).trans (h2 e he)⟩
  traceFactor := fun hST _ _ _ _ hT e he => hT e (hST he)

theorem coboundaryTower_top_iff_loadedEquivalent [Fintype E] [Nonempty V]
    (G : DirGraph V E) (hconn : IsConnected G) (φ ψ : V → ℝ) :
    (coboundaryTower G).E Finset.univ φ ψ ↔ LoadedEquivalent φ ψ := by
  have h1 : (coboundaryTower G).E Finset.univ φ ψ ↔ d0 G φ = d0 G ψ :=
    ⟨fun h => funext fun e => h e (Finset.mem_univ e), fun h e _ => congrFun h e⟩
  exact h1.trans (d0_eq_iff_loadedEquivalent G hconn φ ψ)

def supportCoboundaryTower (G : DirGraph V E) : RefinementTower (Finset E) (V → ℝ) where
  R S := {φ : V → ℝ | ∀ v : V, (∀ e ∈ S, G.src e ≠ v ∧ G.tgt e ≠ v) → φ v = 0}
  monoR := fun hST _ hφ v hv => hφ v (fun e he => hv e (hST he))
  E S := d0Eq G S
  equivE _ :=
    ⟨fun _ _ _ => rfl,
     fun h e he => (h e he).symm,
     fun h1 h2 e he => (h1 e he).trans (h2 e he)⟩
  traceFactor := fun hST _ _ _ _ hT e he => hT e (hST he)

theorem supportCoboundaryTower_bc_nontrivial :
    let G : DirGraph (Fin 3) (Fin 2) :=
      { src := fun e => if e = 0 then 0 else 1
        tgt := fun e => if e = 0 then 1 else 2 }
    ¬ (supportCoboundaryTower G).BC ({0, 1} : Finset (Fin 2)) {0} ∅ := by
  intro G hbc
  let y : Fin 3 → ℝ := fun v => if v = 2 then 0 else 1
  have hy : y ∈ (supportCoboundaryTower G).R {0} := by
    intro v hv; have h0 := hv 0 (by simp)
    fin_cases v
    · exact absurd rfl h0.1
    · exact absurd rfl h0.2
    · rfl
  have ha : (0 : Fin 3 → ℝ) ∈ (supportCoboundaryTower G).R ∅ := fun _ _ => rfl
  have hE : (supportCoboundaryTower G).E {0} y 0 := by
    intro e he; have he0 : e = 0 := Finset.mem_singleton.mp he; subst he0; simp [d0, G, y]
  rcases hbc y hy 0 ha hE with ⟨a', ha', hEk⟩
  have ha'_zero : ∀ v : Fin 3, a' v = 0 := fun v => ha' v (by simp)
  have he1 := hEk 1 (by simp)
  have h10 : (1 : Fin 2) ≠ 0 := by decide
  have h12 : (1 : Fin 3) ≠ 2 := by decide
  simp only [d0, G, y, ha'_zero, h10, h12, ↓reduceIte, sub_self] at he1
  norm_num at he1

def IsExactOn (G : DirGraph V E) (S : Finset E) (ω : E → ℝ) : Prop :=
  ∃ φ : V → ℝ, ∀ e ∈ S, ω e = d0 G φ e

theorem isExactOn_antitone (G : DirGraph V E) {S T : Finset E} (hST : S ⊆ T) {ω : E → ℝ}
    (hT : IsExactOn G T ω) : IsExactOn G S ω := by
  rcases hT with ⟨φ, hφ⟩; exact ⟨φ, fun e he => hφ e (hST he)⟩

def subGraph (G : DirGraph V E) (S : Finset E) : DirGraph V {e : E // e ∈ S} where
  src e := G.src e.1
  tgt e := G.tgt e.1

/-- **Monotonicity of Irreducible Hodge Energy under Edge-Set Refinement (`S ⊆ T`).** -/
theorem harmonic_energy_mono_sub [DecidableEq V] [Fintype V]
    (G : DirGraph V E) (W : E → ℝ) (hW : ∀ e, 0 < W e)
    {S T : Finset E} (hST : S ⊆ T) (ω : E → ℝ)
    {φS φT : V → ℝ} {hS : {e : E // e ∈ S} → ℝ} {hT : {e : E // e ∈ T} → ℝ}
    (hdS : (fun e : {e : E // e ∈ S} => ω e.1) = d0 (subGraph G S) φS + hS)
    (hhS : IsHarmonic (subGraph G S) (fun e => W e.1) hS)
    (hdT : (fun e : {e : E // e ∈ T} => ω e.1) = d0 (subGraph G T) φT + hT) :
    energy (fun e : {e : E // e ∈ S} => W e.1) hS ≤
      energy (fun e : {e : E // e ∈ T} => W e.1) hT := by
  have hmin := (hodge_min_l2 (subGraph G S) (fun e => W e.1) (fun e => hW e.1) hdS hhS φT).2.1
  have hle : energy (fun e : {e : E // e ∈ S} => W e.1)
      ((fun e : {e : E // e ∈ S} => ω e.1) - d0 (subGraph G S) φT) ≤
      energy (fun e : {e : E // e ∈ T} => W e.1) hT := by
    rw [energy_eq_sum_sq, energy_eq_sum_sq]
    have hT_eq : ∀ e : {e : E // e ∈ T}, hT e = ω e.1 - d0 (subGraph G T) φT e := fun e => by
      have he := congrFun hdT e; simp only [Pi.add_apply] at he; linarith
    have hS_sum : (∑ e : {e : E // e ∈ S},
        W e.1 * (((fun e : {e : E // e ∈ S} => ω e.1) - d0 (subGraph G S) φT) e) ^ 2) =
        ∑ e ∈ S, W e * (ω e - d0 G φT e) ^ 2 := by rw [← Finset.sum_attach S]; rfl
    have hT_sum : (∑ e : {e : E // e ∈ T}, W e.1 * (hT e) ^ 2) =
        ∑ e ∈ T, W e * (ω e - d0 G φT e) ^ 2 := by
      rw [← Finset.sum_attach T]
      exact Finset.sum_congr rfl fun e _ => by rw [hT_eq e]; rfl
    rw [hS_sum, hT_sum]
    exact Finset.sum_le_sum_of_subset_of_nonneg hST (fun e _ _ => mul_nonneg (hW e).le (sq_nonneg _))
  exact le_trans hmin hle

end SquareAndSaturationBridges

/-! ## 4. Directed Forward Walks, Bellman–Ford, Farkas Duality & Directed `n`-Cycle -/

section DirectedWalkAndCycleHelpers

def diffGraph {n K : ℕ} (src dst : Fin K → Fin n) : DirGraph (Fin n) (Fin K) := ⟨src, dst⟩

def fwdWalk {K : ℕ} (γ : List (Fin K)) : List (Fin K × Bool) := γ.map (fun e => (e, true))

def IsFwdWalk {n K : ℕ} (src dst : Fin K → Fin n) : Fin n → Fin n → List (Fin K) → Prop
  | u, v, [] => u = v
  | u, v, e :: tl => src e = u ∧ IsFwdWalk src dst (dst e) v tl

theorem isFwdWalk_iff_hodge_isWalk {n K : ℕ} (src dst : Fin K → Fin n) :
    ∀ (u v : Fin n) (γ : List (Fin K)),
      IsFwdWalk src dst u v γ ↔ IsWalk (diffGraph src dst) u v (fwdWalk γ)
  | _, _, [] => Iff.rfl
  | _, v, e :: tl => by
      simp only [IsFwdWalk, fwdWalk, List.map_cons, IsWalk, stepStart, stepEnd, diffGraph, ↓reduceIte]
      exact and_congr Iff.rfl (isFwdWalk_iff_hodge_isWalk src dst (dst e) v tl)

theorem isFwdWalk_append {n K : ℕ} {src dst : Fin K → Fin n} {u v x : Fin n}
    {γ₁ γ₂ : List (Fin K)} (h₁ : IsFwdWalk src dst u v γ₁) (h₂ : IsFwdWalk src dst v x γ₂) :
    IsFwdWalk src dst u x (γ₁ ++ γ₂) := by
  induction γ₁ generalizing u with
  | nil => cases h₁; exact h₂
  | cons _ _ ih => exact ⟨h₁.1, ih h₁.2⟩

def dirWalkSum {K : ℕ} (w : Fin K → ℝ) (γ : List (Fin K)) : ℝ := (γ.map w).sum

theorem dirWalkSum_cons {K : ℕ} (w : Fin K → ℝ) (e : Fin K) (tl : List (Fin K)) :
    dirWalkSum w (e :: tl) = w e + dirWalkSum w tl := rfl

theorem dirWalkSum_append {K : ℕ} (w : Fin K → ℝ) (γ₁ γ₂ : List (Fin K)) :
    dirWalkSum w (γ₁ ++ γ₂) = dirWalkSum w γ₁ + dirWalkSum w γ₂ := by simp [dirWalkSum]

theorem dirWalkSum_eq_hodge_walkSum {K : ℕ} (w : Fin K → ℝ) :
    ∀ γ : List (Fin K), dirWalkSum w γ = walkSum w (fwdWalk γ)
  | [] => rfl
  | e :: tl => by
      simp only [dirWalkSum_cons, fwdWalk, List.map_cons, walkSum, stepEval, ↓reduceIte]
      rw [dirWalkSum_eq_hodge_walkSum w tl]; rfl

def walkVertices {n K : ℕ} (dst : Fin K → Fin n) : Fin n → List (Fin K) → List (Fin n)
  | u, [] => [u]
  | u, e :: tl => u :: walkVertices dst (dst e) tl

theorem walkVertices_length {n K : ℕ} (dst : Fin K → Fin n) :
    ∀ (u : Fin n) (γ : List (Fin K)), (walkVertices dst u γ).length = γ.length + 1
  | _, [] => rfl
  | _, e :: tl => by simp [walkVertices, walkVertices_length dst (dst e) tl]

theorem isFwdWalk_take_drop {n K : ℕ} {src dst : Fin K → Fin n} :
    ∀ (γ : List (Fin K)) {u v : Fin n} (_h : IsFwdWalk src dst u v γ) (i : ℕ) (hi : i ≤ γ.length),
      let p := (walkVertices dst u γ)[i]'(by rw [walkVertices_length]; omega)
      IsFwdWalk src dst u p (γ.take i) ∧ IsFwdWalk src dst p v (γ.drop i)
  | [], _, _, h, 0, _ => ⟨rfl, h⟩
  | [], _, _, _, _ + 1, hi => by simp at hi
  | _ :: _, _, _, h, 0, _ => ⟨rfl, h⟩
  | _ :: tl, _, _, h, i + 1, hi =>
      let hih := isFwdWalk_take_drop tl h.2 i (Nat.le_of_succ_le_succ hi)
      ⟨⟨h.1, hih.1⟩, hih.2⟩

theorem walkVertices_drop {n K : ℕ} (dst : Fin K → Fin n) :
    ∀ (γ : List (Fin K)) (u : Fin n) (i : ℕ) (hi : i ≤ γ.length),
      (walkVertices dst u γ).drop i =
        walkVertices dst ((walkVertices dst u γ)[i]'(by rw [walkVertices_length]; omega)) (γ.drop i)
  | [], _, 0, _ => rfl
  | [], _, _ + 1, hi => by simp at hi
  | _ :: _, _, 0, _ => rfl
  | e :: tl, _, i + 1, hi => by
      simpa [walkVertices] using walkVertices_drop dst tl (dst e) i (Nat.le_of_succ_le_succ hi)

theorem extract_bounded_cycle_of_length_ge {n K : ℕ} {src dst : Fin K → Fin n}
    {u v : Fin n} {γ : List (Fin K)} (h : IsFwdWalk src dst u v γ) (hlen : n ≤ γ.length) :
    ∃ (p : Fin n) (γ₁ γ_cyc γ₂ : List (Fin K)),
      γ = γ₁ ++ γ_cyc ++ γ₂ ∧
      IsFwdWalk src dst u p γ₁ ∧ IsFwdWalk src dst p p γ_cyc ∧ IsFwdWalk src dst p v γ₂ ∧
      0 < γ_cyc.length ∧ γ_cyc.length ≤ n := by
  let f : Fin (n + 1) → Fin n := fun k =>
    (walkVertices dst u γ)[k.1]'(by rw [walkVertices_length]; omega)
  obtain ⟨a, b, hab, hfab⟩ := Fintype.exists_ne_map_eq_of_card_lt f (by simp)
  obtain ⟨i, j, hij, hj_le, hveq⟩ :
      ∃ (i j : ℕ) (_hij : i < j) (_hj_le : j ≤ n),
        (walkVertices dst u γ)[i]'(by rw [walkVertices_length]; omega) =
        (walkVertices dst u γ)[j]'(by rw [walkVertices_length]; omega) := by
    rcases Nat.lt_or_gt.mp (Fin.val_ne_of_ne hab) with hlt | hlt
    · exact ⟨a.1, b.1, hlt, Nat.le_of_lt_succ b.2, hfab⟩
    · exact ⟨b.1, a.1, hlt, Nat.le_of_lt_succ a.2, hfab.symm⟩
  have hi_le : i ≤ γ.length := by omega
  let p : Fin n := (walkVertices dst u γ)[i]'(by rw [walkVertices_length]; omega)
  have hsplit1 := isFwdWalk_take_drop γ h i hi_le
  have hji_le : j - i ≤ (γ.drop i).length := by simp; omega
  have hsplit2 := isFwdWalk_take_drop (γ.drop i) hsplit1.2 (j - i) hji_le
  have hq_eq :
      (walkVertices dst p (γ.drop i))[j - i]'(by rw [walkVertices_length]; omega) = p := by
    have hidx : (walkVertices dst p (γ.drop i))[j - i]'(by rw [walkVertices_length]; omega) =
        ((walkVertices dst u γ).drop i)[j - i]'(by rw [List.length_drop, walkVertices_length]; omega) := by
      simp [p, walkVertices_drop dst γ u i hi_le]
    rw [hidx, List.getElem_drop]; convert hveq.symm using 1; simp [Nat.add_sub_of_le hij.le]
  refine ⟨p, γ.take i, (γ.drop i).take (j - i), (γ.drop i).drop (j - i),
    by rw [List.append_assoc, List.take_append_drop, List.take_append_drop],
    hsplit1.1, ?_, ?_, by simp; omega, by simp; omega⟩
  · have htmp := hsplit2.1; rwa [hq_eq] at htmp
  · have htmp := hsplit2.2; rwa [hq_eq] at htmp

theorem exists_short_walk_le {n K : ℕ} {src dst : Fin K → Fin n} (w : Fin K → ℝ)
    (hcyc : ∀ (p : Fin n) (c : List (Fin K)),
      0 < c.length → c.length ≤ n → IsFwdWalk src dst p p c → 0 ≤ dirWalkSum w c) :
    ∀ (L : ℕ) (u v : Fin n) (γ : List (Fin K)),
      γ.length = L → IsFwdWalk src dst u v γ →
      ∃ γ' : List (Fin K), γ'.length < n ∧ IsFwdWalk src dst u v γ' ∧
        dirWalkSum w γ' ≤ dirWalkSum w γ := by
  intro L; induction L using Nat.strong_induction_on with
  | h L ih =>
    intro u v γ hlen hwalk
    by_cases hlt : L < n
    · exact ⟨γ, hlen ▸ hlt, hwalk, le_rfl⟩
    · obtain ⟨p, γ₁, γ_cyc, γ₂, hEq, h1, hc, h2, hc_pos, hc_le⟩ :=
        extract_bounded_cycle_of_length_ge hwalk (hlen ▸ Nat.le_of_not_lt hlt)
      have hshort_len : (γ₁ ++ γ₂).length < L := by
        have := congrArg List.length hEq; simp only [List.length_append] at this ⊢; omega
      have hsum_le : dirWalkSum w (γ₁ ++ γ₂) ≤ dirWalkSum w γ := by
        rw [hEq, dirWalkSum_append, dirWalkSum_append, dirWalkSum_append]
        linarith [hcyc p γ_cyc hc_pos hc_le hc]
      obtain ⟨γ', hlen', hwalk', hle'⟩ :=
        ih (γ₁ ++ γ₂).length hshort_len u v (γ₁ ++ γ₂) rfl (isFwdWalk_append h1 h2)
      exact ⟨γ', hlen', hwalk', le_trans hle' hsum_le⟩

theorem all_cycles_nonneg_of_bounded {n K : ℕ} {src dst : Fin K → Fin n} (w : Fin K → ℝ)
    (hcyc : ∀ (p : Fin n) (c : List (Fin K)),
      0 < c.length → c.length ≤ n → IsFwdWalk src dst p p c → 0 ≤ dirWalkSum w c) :
    ∀ (u : Fin n) (γ : List (Fin K)), IsFwdWalk src dst u u γ → 0 ≤ dirWalkSum w γ := by
  intro u γ; generalize hL : γ.length = L
  induction L using Nat.strong_induction_on generalizing u γ with
  | h L ih =>
    intro hwalk
    by_cases h0 : L = 0
    · cases γ with | nil => simp [dirWalkSum] | cons _ _ => simp at hL; omega
    · by_cases hle : L ≤ n
      · exact hcyc u γ (hL ▸ Nat.pos_of_ne_zero h0) (hL ▸ hle) hwalk
      · obtain ⟨p, γ₁, γ_cyc, γ₂, hEq, h1, hc, h2, hc_pos, hc_le⟩ :=
          extract_bounded_cycle_of_length_ge hwalk (by omega)
        have hshort_len : (γ₁ ++ γ₂).length < L := by
          have := congrArg List.length hEq; simp only [List.length_append] at this ⊢; omega
        have hsum : dirWalkSum w γ = dirWalkSum w (γ₁ ++ γ₂) + dirWalkSum w γ_cyc := by
          rw [hEq, dirWalkSum_append, dirWalkSum_append, dirWalkSum_append]; ring
        rw [hsum]
        exact add_nonneg
          (ih (γ₁ ++ γ₂).length hshort_len u (γ₁ ++ γ₂) rfl (isFwdWalk_append h1 h2))
          (hcyc p γ_cyc hc_pos hc_le hc)

noncomputable def bfStep {n K : ℕ} (src dst : Fin K → Fin n) (w : Fin K → ℝ)
    (d : Fin n → ℝ) (v : Fin n) : ℝ :=
  (Finset.univ : Finset (Option (Fin K))).inf' Finset.univ_nonempty (fun o =>
    match o with
    | none => d v
    | some e => if dst e = v then d (src e) + w e else d v)

noncomputable def bfIter {n K : ℕ} (src dst : Fin K → Fin n) (w : Fin K → ℝ) (k : ℕ) : Fin n → ℝ :=
  ((bfStep src dst w)^[k]) 0

theorem bfStep_le_self {n K : ℕ} (src dst : Fin K → Fin n) (w : Fin K → ℝ)
    (d : Fin n → ℝ) (v : Fin n) : bfStep src dst w d v ≤ d v :=
  Finset.inf'_le _ (Finset.mem_univ (none : Option (Fin K)))

theorem bfStep_le_edge {n K : ℕ} (src dst : Fin K → Fin n) (w : Fin K → ℝ)
    (d : Fin n → ℝ) (e : Fin K) : bfStep src dst w d (dst e) ≤ d (src e) + w e := by
  have h := Finset.inf'_le (s := (Finset.univ : Finset (Option (Fin K))))
    (f := fun o => match o with
      | none => d (dst e)
      | some e' => if dst e' = dst e then d (src e') + w e' else d (dst e))
    (Finset.mem_univ (some e))
  simpa [bfStep] using h

theorem bfStep_attained {n K : ℕ} (src dst : Fin K → Fin n) (w : Fin K → ℝ)
    (d : Fin n → ℝ) (v : Fin n) :
    bfStep src dst w d v = d v ∨ ∃ e : Fin K, dst e = v ∧ bfStep src dst w d v = d (src e) + w e := by
  obtain ⟨o, _, ho⟩ := Finset.exists_mem_eq_inf' (s := (Finset.univ : Finset (Option (Fin K))))
    Finset.univ_nonempty (fun o => match o with
      | none => d v
      | some e => if dst e = v then d (src e) + w e else d v)
  cases o with
  | none => left; exact ho
  | some e =>
      by_cases he : dst e = v
      · right; exact ⟨e, he, by simpa [bfStep, he] using ho⟩
      · left; simpa [bfStep, he] using ho

theorem bfIter_anti {n K : ℕ} (src dst : Fin K → Fin n) (w : Fin K → ℝ)
    {m k : ℕ} (hmk : m ≤ k) (v : Fin n) : bfIter src dst w k v ≤ bfIter src dst w m v := by
  obtain ⟨d, rfl⟩ := Nat.exists_eq_add_of_le hmk; clear hmk
  induction d with
  | zero => exact le_rfl
  | succ d ih =>
      exact le_trans (by
        rw [← Nat.add_assoc, bfIter, Function.iterate_succ_apply']
        exact bfStep_le_self src dst w _ v) ih

theorem bfIter_realized_by_walk {n K : ℕ} (src dst : Fin K → Fin n) (w : Fin K → ℝ) :
    ∀ (k : ℕ) (v : Fin n),
      ∃ (u : Fin n) (γ : List (Fin K)),
        γ.length ≤ k ∧ IsFwdWalk src dst u v γ ∧ dirWalkSum w γ = bfIter src dst w k v
  | 0, v => ⟨v, [], Nat.le_refl 0, rfl, rfl⟩
  | k + 1, v => by
      have hstep : bfIter src dst w (k + 1) v = bfStep src dst w (bfIter src dst w k) v := by
        rw [bfIter, Function.iterate_succ_apply']; rfl
      rcases bfStep_attained src dst w (bfIter src dst w k) v with hsame | ⟨e, he, hedge⟩
      · obtain ⟨u, γ, hlen, hwalk, hsum⟩ := bfIter_realized_by_walk src dst w k v
        exact ⟨u, γ, Nat.le_succ_of_le hlen, hwalk, by rw [hsum, hstep, hsame]⟩
      · obtain ⟨u, γ, hlen, hwalk, hsum⟩ := bfIter_realized_by_walk src dst w k (src e)
        refine ⟨u, γ ++ [e], by simp; omega, isFwdWalk_append hwalk ⟨rfl, he⟩, ?_⟩
        rw [dirWalkSum_append, hsum, hstep, hedge]; simp [dirWalkSum]

theorem bfIter_le_dirWalkSum {n K : ℕ} (src dst : Fin K → Fin n) (w : Fin K → ℝ) :
    ∀ (γ : List (Fin K)) (u v : Fin n) (k : ℕ),
      γ.length ≤ k → IsFwdWalk src dst u v γ → bfIter src dst w k v ≤ dirWalkSum w γ := by
  intro γ; induction γ using List.reverseRecOn with
  | nil => intro _ v k _ _; simpa [bfIter, dirWalkSum] using bfIter_anti src dst w (Nat.zero_le k) v
  | append_singleton γ e ih =>
      intro u v k hlen hwalk
      have hlen' : γ.length + 1 ≤ k := by simpa using hlen
      cases k with
      | zero => omega
      | succ k' =>
          have hs := isFwdWalk_take_drop (γ ++ [e]) hwalk γ.length (by simp)
          simp only [List.take_left, List.drop_left] at hs
          have hih := ih u (src e) k' (Nat.le_of_succ_le_succ hlen') (hs.2.1 ▸ hs.1)
          have hstep : bfIter src dst w (k' + 1) (dst e) ≤ bfIter src dst w k' (src e) + w e := by
            rw [bfIter, Function.iterate_succ_apply']; exact bfStep_le_edge src dst w _ e
          rw [← hs.2.2, dirWalkSum_append]
          simp only [dirWalkSum, List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, add_zero]
          exact le_trans hstep (add_le_add_left hih (w e))

theorem bellmanFord_potential {n K : ℕ} (src dst : Fin K → Fin n) (w : Fin K → ℝ)
    (hcyc : ∀ (p : Fin n) (c : List (Fin K)),
      0 < c.length → c.length ≤ n → IsFwdWalk src dst p p c → 0 ≤ dirWalkSum w c) :
    ∀ e : Fin K, bfIter src dst w n (dst e) - bfIter src dst w n (src e) ≤ w e := by
  intro e
  obtain ⟨u, γ, _, hwalk, hsum⟩ := bfIter_realized_by_walk src dst w n (src e)
  obtain ⟨γ', hlen', hwalk', hle'⟩ := exists_short_walk_le w hcyc (γ ++ [e]).length u (dst e)
    (γ ++ [e]) rfl (isFwdWalk_append hwalk ⟨rfl, rfl⟩)
  have hbf := bfIter_le_dirWalkSum src dst w γ' u (dst e) n hlen'.le hwalk'
  have hsum_ext : dirWalkSum w (γ ++ [e]) = bfIter src dst w n (src e) + w e := by
    rw [dirWalkSum_append, hsum]; simp [dirWalkSum]
  linarith

def diffIncidenceMatrix {K E : ℕ} (src dst : Fin K → Fin E) : Matrix (Fin K) (Fin E) ℝ :=
  Matrix.of fun k e => (if e = src k then (1 : ℝ) else 0) - (if e = dst k then (1 : ℝ) else 0)

theorem diffIncidenceMatrix_mulVec {K E : ℕ} (src dst : Fin K → Fin E) (b : Fin E → ℝ) (k : Fin K) :
    (diffIncidenceMatrix src dst).mulVec b k = b (src k) - b (dst k) := by
  simp [Matrix.mulVec, dotProduct, diffIncidenceMatrix, sub_mul, Finset.sum_sub_distrib]

theorem diffIncidenceMatrix_row_nonneg_iff {K E : ℕ} (src dst : Fin K → Fin E) (c : Fin K → ℝ)
    (b : Fin E → ℝ) (k : Fin K) :
    0 ≤ (diffIncidenceMatrix src dst).mulVec b k + c k ↔ b (dst k) - b (src k) ≤ c k := by
  rw [diffIncidenceMatrix_mulVec]; constructor <;> intro h <;> linarith

theorem farkas_rect (K n : ℕ) (G : Matrix (Fin K) (Fin n) ℝ) (b lam : Fin K → ℝ)
    (hpos : ∀ k, 0 ≤ lam k) (hker : Matrix.vecMul lam G = 0) (hneg : lam ⬝ᵥ b < 0) :
    ¬ ∃ z : Fin n → ℝ, ∀ k, 0 ≤ G.mulVec z k + b k := by
  rintro ⟨z, hz⟩
  have hnn : 0 ≤ ∑ k : Fin K, lam k * (G.mulVec z k + b k) :=
    Finset.sum_nonneg fun k _ => mul_nonneg (hpos k) (hz k)
  have hmul : lam ⬝ᵥ (G.mulVec z) = 0 := by rw [Matrix.dotProduct_mulVec, hker, zero_dotProduct]
  have hsplit : ∑ k : Fin K, lam k * (G.mulVec z k + b k) = lam ⬝ᵥ (G.mulVec z) + lam ⬝ᵥ b := by
    simp only [dotProduct, mul_add, Finset.sum_add_distrib]
  linarith

def walkMultiplicity {K : ℕ} (γ : List (Fin K)) : Fin K → ℝ := fun e => (γ.count e : ℝ)

theorem walkMultiplicity_nonneg {K : ℕ} (γ : List (Fin K)) (e : Fin K) :
    0 ≤ walkMultiplicity γ e := Nat.cast_nonneg _

private theorem walkMultiplicity_cons {K : ℕ} (e : Fin K) (tl : List (Fin K)) (k : Fin K) :
    walkMultiplicity (e :: tl) k = (if k = e then (1 : ℝ) else 0) + walkMultiplicity tl k := by
  simp only [walkMultiplicity, List.count_cons, beq_iff_eq]
  by_cases hk : e = k
  · subst hk; simp; ring
  · simp [hk, Ne.symm hk]

theorem walkMultiplicity_dot {K : ℕ} (w : Fin K → ℝ) :
    ∀ γ : List (Fin K), walkMultiplicity γ ⬝ᵥ w = dirWalkSum w γ
  | [] => by simp [walkMultiplicity, dotProduct, dirWalkSum]
  | e :: tl => by
      simp only [dotProduct, walkMultiplicity_cons, add_mul, Finset.sum_add_distrib,
        ite_mul, one_mul, zero_mul, Finset.sum_ite_eq', Finset.mem_univ, ↓reduceIte]
      exact congrArg (w e + ·) (walkMultiplicity_dot w tl)

theorem walkMultiplicity_vecMul_diffIncidence {n K : ℕ} (src dst : Fin K → Fin n) :
    ∀ (γ : List (Fin K)) {u v : Fin n}, IsFwdWalk src dst u v γ →
      ∀ a : Fin n,
        Matrix.vecMul (walkMultiplicity γ) (diffIncidenceMatrix src dst) a =
          (if a = u then (1 : ℝ) else 0) - (if a = v then (1 : ℝ) else 0)
  | [], _, _, h, _ => by cases h; simp [walkMultiplicity, Matrix.vecMul, dotProduct]
  | e :: tl, _, _, h, a => by
      have hih := walkMultiplicity_vecMul_diffIncidence src dst tl h.2 a
      have hcalc :
          Matrix.vecMul (walkMultiplicity (e :: tl)) (diffIncidenceMatrix src dst) a =
            diffIncidenceMatrix src dst e a +
            Matrix.vecMul (walkMultiplicity tl) (diffIncidenceMatrix src dst) a := by
        simp only [Matrix.vecMul, dotProduct, walkMultiplicity_cons, add_mul,
          Finset.sum_add_distrib, ite_mul, one_mul, zero_mul, Finset.sum_ite_eq',
          Finset.mem_univ, ↓reduceIte]
      rw [hcalc, hih, diffIncidenceMatrix, Matrix.of_apply, h.1]; ring

theorem walkMultiplicity_closed_left_null {n K : ℕ} (src dst : Fin K → Fin n)
    {u : Fin n} {γ : List (Fin K)} (h : IsFwdWalk src dst u u γ) :
    Matrix.vecMul (walkMultiplicity γ) (diffIncidenceMatrix src dst) = 0 := by
  ext a; rw [walkMultiplicity_vecMul_diffIncidence src dst γ h a]; simp

theorem diff_infeasible_iff_neg_cycle {n K : ℕ} (src dst : Fin K → Fin n) (w : Fin K → ℝ) :
    (¬ ∃ x : Fin n → ℝ, ∀ e : Fin K, x (dst e) - x (src e) ≤ w e) ↔
      ∃ (u : Fin n) (γ : List (Fin K)),
        IsWalk (diffGraph src dst) u u (fwdWalk γ) ∧ walkSum w (fwdWalk γ) < 0 := by
  constructor
  · intro hno; by_contra hnoneg
    exact hno ⟨bfIter src dst w n, bellmanFord_potential src dst w fun p c _ _ hc => by
      by_contra hlt
      exact hnoneg ⟨p, c, (isFwdWalk_iff_hodge_isWalk src dst p p c).mp hc,
        (dirWalkSum_eq_hodge_walkSum w c) ▸ not_le.mp hlt⟩⟩
  · rintro ⟨u, γ, hwalk, hneg⟩ ⟨x, hx⟩
    have hfwd := (isFwdWalk_iff_hodge_isWalk src dst u u γ).mpr hwalk
    have hdot : walkMultiplicity γ ⬝ᵥ w < 0 := by
      rw [walkMultiplicity_dot, dirWalkSum_eq_hodge_walkSum]; exact hneg
    exact farkas_rect K n (diffIncidenceMatrix src dst) w (walkMultiplicity γ)
      (walkMultiplicity_nonneg γ) (walkMultiplicity_closed_left_null src dst hfwd) hdot
      ⟨x, fun e => (diffIncidenceMatrix_row_nonneg_iff src dst w x e).mpr (hx e)⟩

theorem diff_infeasible_iff_farkas_ray {n K : ℕ} (src dst : Fin K → Fin n) (w : Fin K → ℝ) :
    (¬ ∃ x : Fin n → ℝ, ∀ e : Fin K, x (dst e) - x (src e) ≤ w e) ↔
      ∃ lam : Fin K → ℝ, (∀ e : Fin K, 0 ≤ lam e) ∧
        Matrix.vecMul lam (diffIncidenceMatrix src dst) = 0 ∧ lam ⬝ᵥ w < 0 := by
  constructor
  · intro hno
    obtain ⟨u, γ, hwalk, hneg⟩ := (diff_infeasible_iff_neg_cycle src dst w).mp hno
    have hfwd := (isFwdWalk_iff_hodge_isWalk src dst u u γ).mpr hwalk
    refine ⟨walkMultiplicity γ, walkMultiplicity_nonneg γ,
      walkMultiplicity_closed_left_null src dst hfwd, ?_⟩
    rw [walkMultiplicity_dot, dirWalkSum_eq_hodge_walkSum]; exact hneg
  · rintro ⟨lam, hpos, hker, hneg⟩ ⟨x, hx⟩
    exact farkas_rect K n (diffIncidenceMatrix src dst) w lam hpos hker hneg
      ⟨x, fun e => (diffIncidenceMatrix_row_nonneg_iff src dst w x e).mpr (hx e)⟩

/-- Cyclic successor `i ↦ (i + 1) mod n` on `Fin n` (`0 < n`). -/
def cycNext {n : ℕ} (hn : 0 < n) (i : Fin n) : Fin n :=
  ⟨(i.val + 1) % n, Nat.mod_lt _ hn⟩

/-- Directed `n`-cycle graph `C_n`. -/
def cycleGraph (n : ℕ) (hn : 0 < n) : DirGraph (Fin n) (Fin n) where
  src := id
  tgt := cycNext hn

def cyclePathTo (n : ℕ) (hn : 0 < n) : ∀ k : ℕ, k ≤ n → List (Fin n × Bool)
  | 0, _ => []
  | k + 1, hk => cyclePathTo n hn k (Nat.le_of_succ_le hk) ++ [(⟨k, by omega⟩, true)]

def cycleWalk (n : ℕ) (hn : 0 < n) : List (Fin n × Bool) := cyclePathTo n hn n le_rfl

theorem cyclePathTo_isWalk {n : ℕ} (hn : 0 < n) :
    ∀ (k : ℕ) (hk : k ≤ n),
      IsWalk (cycleGraph n hn) ⟨0, hn⟩ ⟨k % n, Nat.mod_lt _ hn⟩ (cyclePathTo n hn k hk) := by
  intro k; induction k with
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
  intro k; induction k with
  | zero => intro _; simp [cyclePathTo, walkSum]
  | succ k ih =>
    intro hk; unfold cyclePathTo
    rw [walkSum_append, ih (Nat.le_of_succ_le hk), Fin.sum_univ_castSucc]; simp [walkSum, stepEval]

theorem cycleWalk_isWalk {n : ℕ} (hn : 0 < n) :
    IsWalk (cycleGraph n hn) ⟨0, hn⟩ ⟨0, hn⟩ (cycleWalk n hn) := by
  have hmod : (⟨n % n, Nat.mod_lt _ hn⟩ : Fin n) = ⟨0, hn⟩ := Fin.ext (Nat.mod_self n)
  simpa only [cycleWalk, hmod] using cyclePathTo_isWalk hn n le_rfl

theorem cycleWalk_walkSum {n : ℕ} (hn : 0 < n) (ω : Fin n → ℝ) :
    walkSum ω (cycleWalk n hn) = ∑ e : Fin n, ω e := by
  simpa [cycleWalk] using cyclePathTo_walkSum hn ω n le_rfl

theorem cycle_d0_sum_zero {n : ℕ} (hn : 0 < n) (φ : Fin n → ℝ) :
    ∑ e : Fin n, d0 (cycleGraph n hn) φ e = 0 := by
  rw [← cycleWalk_walkSum hn]; exact d0_cycleSum_zero (cycleGraph n hn) φ (cycleWalk_isWalk hn)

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

end DirectedWalkAndCycleHelpers

/-! ## 5. Conservative–Dissipative Potential Theorem, Holonomy & Suppressed-Edge False Equilibrium -/

section ConservativeDissipativeHodge

noncomputable section

/-- Dissipative edge residual `D_diss(e) = C(e) + Φ(tgt e) - Φ(src e)` under potential `Φ`. -/
def dissipation {V E : Type*} (G : DirGraph V E) (C : E → ℝ) (Φ : V → ℝ) (e : E) : ℝ :=
  C e + d0 G Φ e

theorem cost_eq_dissipation_sub_d0 {V E : Type*} (G : DirGraph V E) (C : E → ℝ) (Φ : V → ℝ)
    (e : E) : C e = dissipation G C Φ e - d0 G Φ e := by unfold dissipation; ring

theorem dissipation_gauge_shift {V E : Type*} (G : DirGraph V E) (C : E → ℝ) (Φ ψ : V → ℝ) :
    dissipation G C (Φ + ψ) = dissipation G C Φ + d0 G ψ := by
  funext e; simp only [dissipation, Pi.add_apply, d0_add]; ring

theorem dirWalkSum_d0_eq_sub {n K : ℕ} (src dst : Fin K → Fin n) (Φ : Fin n → ℝ) :
    ∀ {u v : Fin n} (γ : List (Fin K)),
      IsFwdWalk src dst u v γ → dirWalkSum (d0 (diffGraph src dst) Φ) γ = Φ v - Φ u
  | _, _, [], h => by cases h; simp [dirWalkSum]
  | _, _, e :: tl, h => by
      have hih := dirWalkSum_d0_eq_sub src dst Φ tl h.2
      rw [dirWalkSum_cons, hih]; simp only [d0, diffGraph, h.1]; ring

theorem dirWalkSum_dissipation_eq {n K : ℕ} (src dst : Fin K → Fin n) (C : Fin K → ℝ)
    (Φ : Fin n → ℝ) {u v : Fin n} {γ : List (Fin K)} (h : IsFwdWalk src dst u v γ) :
    dirWalkSum (dissipation (diffGraph src dst) C Φ) γ = dirWalkSum C γ + (Φ v - Φ u) := by
  have hadd : ∀ (f g : Fin K → ℝ) (l : List (Fin K)),
      dirWalkSum (fun e => f e + g e) l = dirWalkSum f l + dirWalkSum g l := by
    intro f g l; induction l with
    | nil => simp [dirWalkSum]
    | cons e tl ih => simp only [dirWalkSum_cons, ih]; ring
  have hsplit : dirWalkSum (dissipation (diffGraph src dst) C Φ) γ =
      dirWalkSum C γ + dirWalkSum (d0 (diffGraph src dst) Φ) γ := hadd C _ γ
  rw [hsplit, dirWalkSum_d0_eq_sub src dst Φ γ h]

theorem dirWalkSum_nonneg {K : ℕ} {w : Fin K → ℝ} (hw : ∀ e : Fin K, 0 ≤ w e) :
    ∀ γ : List (Fin K), 0 ≤ dirWalkSum w γ
  | [] => by simp [dirWalkSum]
  | e :: tl => add_nonneg (hw e) (dirWalkSum_nonneg hw tl)

/-- Constructive Bellman–Ford conservative–dissipative potential `Φ_BF v = -bfIter src dst C n v`. -/
def bellmanFordConservativePotential {n K : ℕ} (src dst : Fin K → Fin n) (C : Fin K → ℝ) :
    Fin n → ℝ := fun v => -bfIter src dst C n v

theorem bellmanFordConservativePotential_nonneg {n K : ℕ} (src dst : Fin K → Fin n) (C : Fin K → ℝ)
    (hcyc : ∀ (p : Fin n) (c : List (Fin K)),
      0 < c.length → c.length ≤ n → IsFwdWalk src dst p p c → 0 ≤ dirWalkSum C c) :
    ∀ e : Fin K, 0 ≤ dissipation (diffGraph src dst) C (bellmanFordConservativePotential src dst C) e := by
  intro e; have hbf := bellmanFord_potential src dst C hcyc e
  unfold dissipation d0 diffGraph bellmanFordConservativePotential; dsimp only; linarith

/-- **Exact Conservative–Dissipative Potential Theorem (Johnson / Bellman–Ford):**
a gauge potential `Φ` with nonnegative dissipation exists iff every directed cycle has nonnegative cost. -/
theorem conservative_dissipative_potential_iff {n K : ℕ} (src dst : Fin K → Fin n) (C : Fin K → ℝ) :
    (∃ Φ : Fin n → ℝ, ∀ e : Fin K, 0 ≤ dissipation (diffGraph src dst) C Φ e) ↔
      (∀ (u : Fin n) (γ : List (Fin K)), IsFwdWalk src dst u u γ → 0 ≤ dirWalkSum C γ) := by
  constructor
  · rintro ⟨Φ, hΦ⟩ u γ hwalk
    have hhol := dirWalkSum_dissipation_eq src dst C Φ hwalk
    rw [sub_self, add_zero] at hhol; rw [← hhol]; exact dirWalkSum_nonneg hΦ γ
  · intro hcyc
    exact ⟨bellmanFordConservativePotential src dst C,
      bellmanFordConservativePotential_nonneg src dst C (fun p c _ _ hc => hcyc p c hc)⟩

theorem conservative_dissipative_potential_iff_bounded {n K : ℕ} (src dst : Fin K → Fin n)
    (C : Fin K → ℝ) :
    (∃ Φ : Fin n → ℝ, ∀ e : Fin K, 0 ≤ dissipation (diffGraph src dst) C Φ e) ↔
      (∀ (u : Fin n) (γ : List (Fin K)),
        0 < γ.length → γ.length ≤ n → IsFwdWalk src dst u u γ → 0 ≤ dirWalkSum C γ) := by
  rw [conservative_dissipative_potential_iff]
  exact ⟨fun hall u γ _ _ hwalk => hall u γ hwalk, fun hbdd => all_cycles_nonneg_of_bounded C hbdd⟩

theorem no_dissipative_potential_iff_farkas_circulation {n K : ℕ} (src dst : Fin K → Fin n)
    (C : Fin K → ℝ) :
    (¬ ∃ Φ : Fin n → ℝ, ∀ e : Fin K, 0 ≤ dissipation (diffGraph src dst) C Φ e) ↔
      ∃ lam : Fin K → ℝ, (∀ e : Fin K, 0 ≤ lam e) ∧
        Matrix.vecMul lam (diffIncidenceMatrix src dst) = 0 ∧ lam ⬝ᵥ C < 0 := by
  have hequiv :
      (∃ Φ : Fin n → ℝ, ∀ e : Fin K, 0 ≤ dissipation (diffGraph src dst) C Φ e) ↔
        (∃ x : Fin n → ℝ, ∀ e : Fin K, x (dst e) - x (src e) ≤ C e) := by
    constructor
    · rintro ⟨Φ, hΦ⟩; refine ⟨fun v => -Φ v, fun e => ?_⟩
      have h := hΦ e; unfold dissipation d0 diffGraph at h; dsimp only at h; linarith
    · rintro ⟨x, hx⟩; refine ⟨fun v => -x v, fun e => ?_⟩
      have h := hx e; unfold dissipation d0 diffGraph; dsimp only; linarith
  rw [not_congr hequiv]; exact diff_infeasible_iff_farkas_ray src dst C

theorem dissipation_cycle_holonomy_gauge_invariant {V E : Type*} (G : DirGraph V E) (C : E → ℝ)
    (Φ : V → ℝ) {u : V} {γ : List (E × Bool)} (hwalk : IsWalk G u u γ) :
    walkSum (dissipation G C Φ) γ = walkSum C γ := by
  have hfn : dissipation G C Φ = C + d0 G Φ := rfl
  rw [hfn, walkSum_add, d0_cycleSum_zero G Φ hwalk, add_zero]

theorem dissipation_dirCycle_holonomy_gauge_invariant {n K : ℕ} (src dst : Fin K → Fin n)
    (C : Fin K → ℝ) (Φ : Fin n → ℝ) {u : Fin n} {γ : List (Fin K)}
    (hwalk : IsFwdWalk src dst u u γ) :
    dirWalkSum (dissipation (diffGraph src dst) C Φ) γ = dirWalkSum C γ := by
  rw [dirWalkSum_dissipation_eq src dst C Φ hwalk, sub_self, add_zero]

/-- **4-Way Zero-Dissipation = Conservative = Exact Characterization.** -/
theorem zero_dissipation_iff_conservative_isExact {V E : Type*} (G : DirGraph V E) (C : E → ℝ) :
    ((∃ Φ : V → ℝ, ∀ e : E, dissipation G C Φ e = 0) ↔
        (∃ Φ : V → ℝ, ∀ e : E, C e = Φ (G.src e) - Φ (G.tgt e))) ∧
      ((∃ Φ : V → ℝ, ∀ e : E, dissipation G C Φ e = 0) ↔ IsExact G C) ∧
      ((∃ Φ : V → ℝ, ∀ e : E, dissipation G C Φ e = 0) ↔
        (∀ (u : V) (γ : List (E × Bool)), IsWalk G u u γ → walkSum C γ = 0)) := by
  have h1 : (∃ Φ : V → ℝ, ∀ e : E, dissipation G C Φ e = 0) ↔
      (∃ Φ : V → ℝ, ∀ e : E, C e = Φ (G.src e) - Φ (G.tgt e)) := by
    constructor <;> rintro ⟨Φ, hΦ⟩ <;> refine ⟨Φ, fun e => ?_⟩
    · have h := hΦ e; unfold dissipation d0 at h; linarith
    · unfold dissipation d0; linarith [hΦ e]
  have h2 : (∃ Φ : V → ℝ, ∀ e : E, dissipation G C Φ e = 0) ↔ IsExact G C := by
    constructor
    · rintro ⟨Φ, hΦ⟩; refine ⟨-Φ, funext fun e => ?_⟩
      have h := hΦ e; unfold dissipation d0 at h; simp only [d0, Pi.neg_apply]; linarith
    · rintro ⟨ψ, rfl⟩; refine ⟨-ψ, fun e => ?_⟩; unfold dissipation d0; simp only [Pi.neg_apply]; ring
  exact ⟨h1, h2, h2.trans (exact_iff_zero_cycle_residue G C)⟩

theorem pos_holonomy_dissipation_floor {n K : ℕ} (src dst : Fin K → Fin n) (C : Fin K → ℝ)
    {u : Fin n} {γ : List (Fin K)} (hwalk : IsFwdWalk src dst u u γ)
    (hpos : 0 < dirWalkSum C γ) (Φ : Fin n → ℝ) :
    dirWalkSum (dissipation (diffGraph src dst) C Φ) γ = dirWalkSum C γ ∧
      0 < dirWalkSum (dissipation (diffGraph src dst) C Φ) γ ∧
      0 < γ.length ∧
      ∃ e ∈ γ, dirWalkSum C γ / (γ.length : ℝ) ≤ dissipation (diffGraph src dst) C Φ e := by
  have hhol := dissipation_dirCycle_holonomy_gauge_invariant src dst C Φ hwalk
  have hlen_pos : 0 < γ.length := by cases γ with | nil => simp [dirWalkSum] at hpos | cons _ _ => simp
  have hlen_r : (0 : ℝ) < (γ.length : ℝ) := by exact_mod_cast hlen_pos
  refine ⟨hhol, by linarith, hlen_pos, ?_⟩
  by_contra hall
  have hlt : ∀ e ∈ γ, dissipation (diffGraph src dst) C Φ e < dirWalkSum C γ / (γ.length : ℝ) :=
    fun e he => lt_of_not_ge fun hge => hall ⟨e, he, hge⟩
  have hsum_lt : ∀ (l : List (Fin K)) (B : ℝ),
      l ≠ [] → (∀ e ∈ l, dissipation (diffGraph src dst) C Φ e < B) →
      dirWalkSum (dissipation (diffGraph src dst) C Φ) l < (l.length : ℝ) * B := by
    intro l B; induction l with
    | nil => intro hne; exact absurd rfl hne
    | cons a tl ih =>
      intro _ hall'; have ha := hall' a (List.mem_cons_self ..)
      cases tl with
      | nil => simpa [dirWalkSum] using ha
      | cons b tl' =>
        have htl := ih (List.cons_ne_nil b tl') (fun e he => hall' e (List.mem_cons_of_mem a he))
        rw [dirWalkSum_cons]
        have hlen_c : (((a :: b :: tl').length : ℝ)) * B = B + (((b :: tl').length : ℝ)) * B := by
          simp only [List.length_cons, Nat.cast_add, Nat.cast_one]; ring
        linarith
  have hstrict := hsum_lt γ (dirWalkSum C γ / (γ.length : ℝ)) (List.ne_nil_of_length_pos hlen_pos) hlt
  rw [hhol, mul_div_cancel₀ _ hlen_r.ne'] at hstrict; exact lt_irrefl _ hstrict

theorem cycle_dissipation_hodge_l2_floor {n : ℕ} (hn : 0 < n) (C : Fin n → ℝ) :
    (∀ Φ : Fin n → ℝ,
      ((∑ e : Fin n, C e) ^ 2) / (n : ℝ) ≤
        ∑ e : Fin n, (dissipation (cycleGraph n hn) C Φ e) ^ 2) ∧
      ∃ Φ : Fin n → ℝ,
        (∀ e : Fin n, dissipation (cycleGraph n hn) C Φ e = (∑ j : Fin n, C j) / (n : ℝ)) ∧
        ∑ e : Fin n, (dissipation (cycleGraph n hn) C Φ e) ^ 2 =
          ((∑ e : Fin n, C e) ^ 2) / (n : ℝ) := by
  constructor
  · intro Φ
    have h := cycle_h1_harmonic_energy_floor hn C (-Φ)
    have heq : ∀ e : Fin n, C e - d0 (cycleGraph n hn) (-Φ) e = dissipation (cycleGraph n hn) C Φ e := fun e => by
      unfold dissipation d0; simp only [Pi.neg_apply]; ring
    simpa only [heq] using h
  · obtain ⟨φ, hpt, henergy⟩ := cycle_h1_harmonic_projection hn C
    refine ⟨-φ, fun e => ?_, ?_⟩
    · have h := hpt e; unfold dissipation d0; simp only [Pi.neg_apply]; unfold d0 at h; linarith
    · have heq : ∀ e : Fin n, dissipation (cycleGraph n hn) C (-φ) e = C e - d0 (cycleGraph n hn) φ e := fun e => by
        unfold dissipation d0; simp only [Pi.neg_apply]; ring
      simpa only [heq] using henergy

def cycDist {n : ℕ} (eStar v : Fin n) : ℕ :=
  (v.val + n - (eStar.val + 1) % n) % n

theorem cycDist_lt {n : ℕ} (eStar v : Fin n) : cycDist eStar v < n :=
  Nat.mod_lt _ (Nat.zero_lt_of_lt eStar.isLt)

theorem cycDist_cycNext_of_ne {n : ℕ} (hn : 0 < n) (eStar e : Fin n) (hne : e ≠ eStar) :
    cycDist eStar (cycNext hn e) = cycDist eStar e + 1 := by
  have hne_val : e.val ≠ eStar.val := fun h => hne (Fin.ext h)
  have he := e.isLt; have hs := eStar.isLt
  unfold cycDist cycNext; dsimp only
  by_cases h1 : eStar.val + 1 < n <;> by_cases h2 : e.val + 1 < n
  · rw [Nat.mod_eq_of_lt h1, Nat.mod_eq_of_lt h2]
    by_cases hcmp : e.val < eStar.val
    · rw [Nat.mod_eq_of_lt (by omega), Nat.mod_eq_of_lt (by omega)]; omega
    · have ha : e.val + 1 + n - (eStar.val + 1) = (e.val - eStar.val) + n := by omega
      have hb : e.val + n - (eStar.val + 1) = (e.val - eStar.val - 1) + n := by omega
      rw [ha, hb, Nat.add_mod_right, Nat.add_mod_right,
        Nat.mod_eq_of_lt (by omega), Nat.mod_eq_of_lt (by omega)]; omega
  · have he_eq : e.val + 1 = n := by omega
    rw [Nat.mod_eq_of_lt h1, he_eq, Nat.mod_self]
    have hb : e.val + n - (eStar.val + 1) = (e.val - eStar.val - 1) + n := by omega
    rw [Nat.mod_eq_of_lt (by omega), hb, Nat.add_mod_right, Nat.mod_eq_of_lt (by omega)]; omega
  · have hs_eq : eStar.val + 1 = n := by omega
    rw [hs_eq, Nat.mod_self, Nat.mod_eq_of_lt h2, Nat.sub_zero, Nat.sub_zero,
      Nat.add_mod_right, Nat.add_mod_right, Nat.mod_eq_of_lt h2, Nat.mod_eq_of_lt he]
  · omega

def cycShift {n : ℕ} (hn : 0 < n) (eStar : Fin n) : Fin n ≃ Fin n where
  toFun j := ⟨((eStar.val + 1) + j.val) % n, Nat.mod_lt _ hn⟩
  invFun v := ⟨cycDist eStar v, cycDist_lt eStar v⟩
  left_inv j := by
    apply Fin.ext; dsimp only [cycDist]; have hj := j.isLt; have hs := eStar.isLt
    by_cases h1 : eStar.val + 1 < n
    · rw [Nat.mod_eq_of_lt h1]
      by_cases h2 : eStar.val + 1 + j.val < n
      · rw [Nat.mod_eq_of_lt h2]
        have hsub : eStar.val + 1 + j.val + n - (eStar.val + 1) = j.val + n := by omega
        rw [hsub, Nat.add_mod_right, Nat.mod_eq_of_lt hj]
      · have hmod : (eStar.val + 1 + j.val) % n = eStar.val + 1 + j.val - n := by
          have hsplit : eStar.val + 1 + j.val = (eStar.val + 1 + j.val - n) + n := by omega
          conv_lhs => rw [hsplit]
          rw [Nat.add_mod_right, Nat.mod_eq_of_lt (by omega)]
        rw [hmod]
        have hsub : eStar.val + 1 + j.val - n + n - (eStar.val + 1) = j.val := by omega
        rw [hsub, Nat.mod_eq_of_lt hj]
    · have hs_eq : eStar.val + 1 = n := by omega
      rw [hs_eq, Nat.mod_self, Nat.sub_zero, Nat.add_comm n j.val, Nat.add_mod_right,
        Nat.add_mod_right, Nat.mod_eq_of_lt hj, Nat.mod_eq_of_lt hj]
  right_inv v := by
    apply Fin.ext; dsimp only [cycDist]; have hv := v.isLt; have hs := eStar.isLt
    by_cases h1 : eStar.val + 1 < n
    · rw [Nat.mod_eq_of_lt h1]
      by_cases hcmp : v.val < eStar.val + 1
      · have hb : v.val + n - (eStar.val + 1) < n := by omega
        rw [Nat.mod_eq_of_lt hb]
        have hadd : eStar.val + 1 + (v.val + n - (eStar.val + 1)) = v.val + n := by omega
        rw [hadd, Nat.add_mod_right, Nat.mod_eq_of_lt hv]
      · have hb : v.val + n - (eStar.val + 1) = (v.val - (eStar.val + 1)) + n := by omega
        have hlt : v.val - (eStar.val + 1) < n := by omega
        rw [hb, Nat.add_mod_right, Nat.mod_eq_of_lt hlt]
        have hadd : eStar.val + 1 + (v.val - (eStar.val + 1)) = v.val := by omega
        rw [hadd, Nat.mod_eq_of_lt hv]
    · have hs_eq : eStar.val + 1 = n := by omega
      rw [hs_eq, Nat.mod_self, Nat.sub_zero, Nat.add_mod_right, Nat.mod_eq_of_lt hv,
        Nat.add_comm n v.val, Nat.add_mod_right, Nat.mod_eq_of_lt hv]

theorem deleted_edge_cycle_is_dag {n : ℕ} (hn : 0 < n) (eStar : Fin n) :
    (∀ {u v : Fin n} (γ : List (Fin n)),
      IsFwdWalk id (cycNext hn) u v γ → (∀ e ∈ γ, e ≠ eStar) →
      cycDist eStar v = cycDist eStar u + γ.length) ∧
    (∀ {u : Fin n} (γ : List (Fin n)),
      IsFwdWalk id (cycNext hn) u u γ → (∀ e ∈ γ, e ≠ eStar) → γ = []) := by
  have hadv : ∀ {u v : Fin n} (γ : List (Fin n)),
      IsFwdWalk id (cycNext hn) u v γ → (∀ e ∈ γ, e ≠ eStar) →
      cycDist eStar v = cycDist eStar u + γ.length := by
    intro u v γ; induction γ generalizing u with
    | nil => intro h _; cases h; simp
    | cons e tl ih =>
      intro h havoid
      have he_eq : u = e := h.1.symm
      have htl := ih h.2 (fun e' he' => havoid e' (List.mem_cons_of_mem e he'))
      rw [htl, cycDist_cycNext_of_ne hn eStar e (havoid e (List.mem_cons_self ..)),
        he_eq, List.length_cons]; omega
  refine ⟨hadv, fun {u} γ hwalk havoid => ?_⟩
  exact List.eq_nil_of_length_eq_zero (by have := hadv γ hwalk havoid; omega)

def suppressedEdgePotential {n : ℕ} (hn : 0 < n) (C : Fin n → ℝ) (eStar : Fin n) (v : Fin n) : ℝ :=
  - ∑ j : Fin (cycDist eStar v), C (cycShift hn eStar ⟨j.val, lt_trans j.isLt (cycDist_lt eStar v)⟩)

/-- **Suppressed-Edge False Equilibrium Theorem:** silencing any single edge `eStar` on `C_n`
admits a potential with `D_diss(e) = 0` on all `n - 1` observed edges while concentrating 100%
of the loop holonomy `∑ e, C e` onto `eStar`. -/
theorem suppressed_edge_false_equilibrium {n : ℕ} (hn : 0 < n) (C : Fin n → ℝ) (eStar : Fin n) :
    (∀ e : Fin n, e ≠ eStar →
      dissipation (cycleGraph n hn) C (suppressedEdgePotential hn C eStar) e = 0) ∧
    dissipation (cycleGraph n hn) C (suppressedEdgePotential hn C eStar) eStar =
      ∑ e : Fin n, C e := by
  have hsum_cast : ∀ (m₁ m₂ : ℕ) (hm : m₁ = m₂) (hm₁ : m₁ ≤ n) (hm₂ : m₂ ≤ n),
      (∑ j : Fin m₁, C (cycShift hn eStar ⟨j.val, lt_of_lt_of_le j.isLt hm₁⟩)) =
        ∑ j : Fin m₂, C (cycShift hn eStar ⟨j.val, lt_of_lt_of_le j.isLt hm₂⟩) := by
    intro m₁ m₂ hm _ _; subst hm; rfl
  have hobs : ∀ e : Fin n, e ≠ eStar →
      dissipation (cycleGraph n hn) C (suppressedEdgePotential hn C eStar) e = 0 := by
    intro e hne; unfold dissipation d0 cycleGraph suppressedEdgePotential; dsimp only [id]
    have hstep := cycDist_cycNext_of_ne hn eStar e hne
    have hle1 : cycDist eStar e + 1 ≤ n := by have := cycDist_lt eStar (cycNext hn e); omega
    rw [hsum_cast (cycDist eStar (cycNext hn e)) (cycDist eStar e + 1) hstep
      (cycDist_lt eStar (cycNext hn e)).le hle1, Fin.sum_univ_castSucc]
    have hlast : cycShift hn eStar ⟨cycDist eStar e, cycDist_lt eStar e⟩ = e :=
      (cycShift hn eStar).apply_symm_apply e
    simp only [Fin.val_castSucc, Fin.val_last, hlast]
    have hsum_same :
        (∑ x : Fin (cycDist eStar e),
            C (cycShift hn eStar ⟨x.val, lt_of_lt_of_le (Nat.lt_succ_of_lt x.isLt) hle1⟩)) =
          ∑ j : Fin (cycDist eStar e),
            C (cycShift hn eStar ⟨j.val, lt_trans j.isLt (cycDist_lt eStar e)⟩) := rfl
    rw [hsum_same]
    have hzero : ∀ a b : ℝ, a + (-(b + a) - -b) = 0 := fun a b => by ring
    exact hzero _ _
  refine ⟨hobs, ?_⟩
  have htot : ∑ e : Fin n, dissipation (cycleGraph n hn) C (suppressedEdgePotential hn C eStar) e =
      ∑ e : Fin n, C e := by
    have hfn : dissipation (cycleGraph n hn) C (suppressedEdgePotential hn C eStar) =
        C + d0 (cycleGraph n hn) (suppressedEdgePotential hn C eStar) := rfl
    rw [hfn]; simp only [Pi.add_apply, Finset.sum_add_distrib, cycle_d0_sum_zero hn, add_zero]
  have hsplit := Finset.add_sum_erase Finset.univ
    (fun e : Fin n => dissipation (cycleGraph n hn) C (suppressedEdgePotential hn C eStar) e)
    (Finset.mem_univ eStar)
  have herase : ∑ e ∈ Finset.univ.erase eStar,
      dissipation (cycleGraph n hn) C (suppressedEdgePotential hn C eStar) e = 0 :=
    Finset.sum_eq_zero fun e he => hobs e (Finset.ne_of_mem_erase he)
  linarith

theorem suppressed_edge_dissipation_uniquely_forced {n : ℕ} (hn : 0 < n) (C : Fin n → ℝ)
    (eStar : Fin n) {Φ : Fin n → ℝ}
    (hobs : ∀ e : Fin n, e ≠ eStar → dissipation (cycleGraph n hn) C Φ e = 0) :
    dissipation (cycleGraph n hn) C Φ eStar = ∑ e : Fin n, C e := by
  have htot : ∑ e : Fin n, dissipation (cycleGraph n hn) C Φ e = ∑ e : Fin n, C e := by
    have hfn : dissipation (cycleGraph n hn) C Φ = C + d0 (cycleGraph n hn) Φ := rfl
    rw [hfn]; simp only [Pi.add_apply, Finset.sum_add_distrib, cycle_d0_sum_zero hn, add_zero]
  have hsplit := Finset.add_sum_erase Finset.univ
    (fun e : Fin n => dissipation (cycleGraph n hn) C Φ e) (Finset.mem_univ eStar)
  have herase : ∑ e ∈ Finset.univ.erase eStar, dissipation (cycleGraph n hn) C Φ e = 0 :=
    Finset.sum_eq_zero fun e he => hobs e (Finset.ne_of_mem_erase he)
  linarith

theorem suppressed_edge_n_times_energy_concentration {n : ℕ} (hn : 0 < n) (C : Fin n → ℝ)
    (eStar : Fin n) {Φ : Fin n → ℝ}
    (hobs : ∀ e : Fin n, e ≠ eStar → dissipation (cycleGraph n hn) C Φ e = 0) :
    ∑ e : Fin n, (dissipation (cycleGraph n hn) C Φ e) ^ 2 = (∑ e : Fin n, C e) ^ 2 ∧
      ∑ e : Fin n, (dissipation (cycleGraph n hn) C Φ e) ^ 2 =
        (n : ℝ) * ((∑ e : Fin n, C e) ^ 2 / (n : ℝ)) ∧
      (2 ≤ n → ∑ e : Fin n, C e ≠ 0 →
        ((∑ e : Fin n, C e) ^ 2) / (n : ℝ) <
          ∑ e : Fin n, (dissipation (cycleGraph n hn) C Φ e) ^ 2) := by
  have heStar := suppressed_edge_dissipation_uniquely_forced hn C eStar hobs
  have hsq : ∑ e : Fin n, (dissipation (cycleGraph n hn) C Φ e) ^ 2 = (∑ e : Fin n, C e) ^ 2 := by
    have hsplit := Finset.add_sum_erase Finset.univ
      (fun e : Fin n => (dissipation (cycleGraph n hn) C Φ e) ^ 2) (Finset.mem_univ eStar)
    have herase : ∑ e ∈ Finset.univ.erase eStar, (dissipation (cycleGraph n hn) C Φ e) ^ 2 = 0 :=
      Finset.sum_eq_zero fun e he => by rw [hobs e (Finset.ne_of_mem_erase he), zero_pow two_ne_zero]
    rw [← hsplit, heStar, herase, add_zero]
  have hn_pos : (0 : ℝ) < (n : ℝ) := by exact_mod_cast hn
  have hntimes : (∑ e : Fin n, C e) ^ 2 = (n : ℝ) * ((∑ e : Fin n, C e) ^ 2 / (n : ℝ)) :=
    (mul_div_cancel₀ _ hn_pos.ne').symm
  refine ⟨hsq, hsq.trans hntimes, fun hn2 hH => ?_⟩
  rw [hsq]
  have hHsq : 0 < (∑ e : Fin n, C e) ^ 2 := sq_pos_of_ne_zero hH
  have hn_gt1 : (1 : ℝ) < (n : ℝ) := by exact_mod_cast (by omega : 1 < n)
  rw [div_lt_iff₀ hn_pos]; nlinarith

end

end ConservativeDissipativeHodge

/-! ## 6. Cost Holonomy, Hodge-vs-Johnson Gap, Graph FTAP & Schnakenberg Dissipation -/

section CostHolonomyAndArbitrage

/-- **Cyclic Budget Bound (No Negative Directed Cycles):** every closed forward walk has nonnegative cost. -/
def SatisfiesCBB {n K : ℕ} (src dst : Fin K → Fin n) (C : Fin K → ℝ) : Prop :=
  ∀ (u : Fin n) (γ : List (Fin K)),
    IsWalk (diffGraph src dst) u u (fwdWalk γ) → 0 ≤ walkSum C (fwdWalk γ)

/-- Conservative–Dissipative decomposition `C = D_diss + d₀ Φ_C` with `D_diss ≥ 0`. -/
def HasDissipativeDecomp {n K : ℕ} (src dst : Fin K → Fin n) (C : Fin K → ℝ) : Prop :=
  ∃ (Φ_C : Fin n → ℝ) (D_diss : Fin K → ℝ),
    C = D_diss + d0 (diffGraph src dst) Φ_C ∧ ∀ e : Fin K, 0 ≤ D_diss e

/-- Anchored Conservative–Dissipative decomposition (`Φ_C v₀ = 0`). -/
def HasAnchoredDissipativeDecomp {n K : ℕ} (src dst : Fin K → Fin n) (C : Fin K → ℝ)
    (v₀ : Fin n) : Prop :=
  ∃ (Φ_C : Fin n → ℝ) (D_diss : Fin K → ℝ),
    Φ_C v₀ = 0 ∧ C = D_diss + d0 (diffGraph src dst) Φ_C ∧ ∀ e : Fin K, 0 ≤ D_diss e

/-- Absence of a Farkas arbitrage circulation ray (`lam ≥ 0`, `lam * B = 0`, `lam · C < 0`). -/
def NoArbitrageFarkasRay {n K : ℕ} (src dst : Fin K → Fin n) (C : Fin K → ℝ) : Prop :=
  ¬ ∃ lam : Fin K → ℝ,
      (∀ e : Fin K, 0 ≤ lam e) ∧
      Matrix.vecMul lam (diffIncidenceMatrix src dst) = 0 ∧
      lam ⬝ᵥ C < 0

theorem hasDissipativeDecomp_iff_potential {n K : ℕ} (src dst : Fin K → Fin n) (C : Fin K → ℝ) :
    HasDissipativeDecomp src dst C ↔
      ∃ Φ_C : Fin n → ℝ, ∀ e : Fin K, Φ_C (dst e) - Φ_C (src e) ≤ C e := by
  constructor
  · rintro ⟨Φ_C, D_diss, hEq, hnn⟩; refine ⟨Φ_C, fun e => ?_⟩
    have he := congrFun hEq e; simp only [Pi.add_apply, d0, diffGraph] at he; linarith [hnn e]
  · rintro ⟨Φ_C, hle⟩
    refine ⟨Φ_C, fun e => C e - d0 (diffGraph src dst) Φ_C e, funext fun e => by simp,
      fun e => by simp only [d0, diffGraph]; linarith [hle e]⟩

/-- **Conservative–Dissipative Decomposition Trinity:** CBB, dissipative decomposition, anchored
decomposition, and absence of Farkas arbitrage circulations are pairwise equivalent. -/
theorem cbb_iff_dissipative_decomp {n K : ℕ} (src dst : Fin K → Fin n) (C : Fin K → ℝ) :
    (SatisfiesCBB src dst C ↔ HasDissipativeDecomp src dst C) ∧
      (HasDissipativeDecomp src dst C ↔ NoArbitrageFarkasRay src dst C) ∧
      (∀ v₀ : Fin n, HasDissipativeDecomp src dst C ↔ HasAnchoredDissipativeDecomp src dst C v₀) := by
  have h1 : SatisfiesCBB src dst C ↔ HasDissipativeDecomp src dst C := by
    rw [hasDissipativeDecomp_iff_potential]
    have htr := diff_infeasible_iff_neg_cycle src dst C
    constructor
    · intro hcbb; by_contra hno
      obtain ⟨u, γ, hwalk, hneg⟩ := htr.mp hno; linarith [hcbb u γ hwalk]
    · intro hpot u γ hwalk; by_contra hlt; push Not at hlt
      exact htr.mpr ⟨u, γ, hwalk, hlt⟩ hpot
  have h2 : HasDissipativeDecomp src dst C ↔ NoArbitrageFarkasRay src dst C := by
    rw [hasDissipativeDecomp_iff_potential]; unfold NoArbitrageFarkasRay
    rw [← diff_infeasible_iff_farkas_ray src dst C, not_not]
  have h3 : ∀ v₀ : Fin n,
      HasDissipativeDecomp src dst C ↔ HasAnchoredDissipativeDecomp src dst C v₀ := by
    intro v₀; constructor
    · rintro ⟨Φ_C, D_diss, hEq, hnn⟩
      refine ⟨fun v => Φ_C v - Φ_C v₀, D_diss, sub_self _, ?_, hnn⟩
      rw [hEq]; funext e; simp only [Pi.add_apply, d0, diffGraph]; ring
    · rintro ⟨Φ_C, D_diss, _, hEq, hnn⟩; exact ⟨Φ_C, D_diss, hEq, hnn⟩
  exact ⟨h1, h2, h3⟩

theorem loop_holonomy_eq_dissipative_sum {n K : ℕ} {src dst : Fin K → Fin n}
    {C D_diss : Fin K → ℝ} {Φ_C : Fin n → ℝ}
    (hdecomp : C = D_diss + d0 (diffGraph src dst) Φ_C)
    {u : Fin n} {γ : List (Fin K)} (hγ : IsWalk (diffGraph src dst) u u (fwdWalk γ)) :
    walkSum C (fwdWalk γ) = walkSum D_diss (fwdWalk γ) := by
  rw [hdecomp, walkSum_add, d0_cycleSum_zero (diffGraph src dst) Φ_C hγ, add_zero]

theorem open_path_cost_potential_split {n K : ℕ} {src dst : Fin K → Fin n}
    {C D_diss : Fin K → ℝ} {Φ_C : Fin n → ℝ}
    (hdecomp : C = D_diss + d0 (diffGraph src dst) Φ_C)
    {u v : Fin n} {w : List (Fin K)} (hw : IsFwdWalk src dst u v w) :
    dirWalkSum C w = dirWalkSum D_diss w + (Φ_C v - Φ_C u) := by
  have hwalk := (isFwdWalk_iff_hodge_isWalk src dst u v w).mp hw
  rw [dirWalkSum_eq_hodge_walkSum C w, dirWalkSum_eq_hodge_walkSum D_diss w,
    hdecomp, walkSum_add, walkSum_d0 (diffGraph src dst) Φ_C hwalk]

def FwdReachable {n K : ℕ} (src dst : Fin K → Fin n) (u v : Fin n) : Prop :=
  ∃ w : List (Fin K), IsFwdWalk src dst u v w

noncomputable def minFwdCost {n K : ℕ} (src dst : Fin K → Fin n) (w : Fin K → ℝ)
    (u v : Fin n) : ℝ :=
  sInf {r : ℝ | ∃ γ : List (Fin K), IsFwdWalk src dst u v γ ∧ r = dirWalkSum w γ}

theorem dirWalkSum_nonneg_of_edges_nonneg {K : ℕ} {D : Fin K → ℝ} (hD : ∀ e, 0 ≤ D e) :
    ∀ γ : List (Fin K), 0 ≤ dirWalkSum D γ
  | [] => le_rfl
  | e :: tl => add_nonneg (hD e) (dirWalkSum_nonneg_of_edges_nonneg hD tl)

theorem dissipativeDist_self_eq_zero {n K : ℕ} (src dst : Fin K → Fin n)
    {D : Fin K → ℝ} (hD : ∀ e, 0 ≤ D e) (u : Fin n) :
    minFwdCost src dst D u u = 0 := by
  unfold minFwdCost
  have hbdd : BddBelow {r : ℝ | ∃ γ : List (Fin K), IsFwdWalk src dst u u γ ∧ r = dirWalkSum D γ} :=
    ⟨0, by rintro r ⟨γ, _, rfl⟩; exact dirWalkSum_nonneg_of_edges_nonneg hD γ⟩
  have hne : {r : ℝ | ∃ γ : List (Fin K), IsFwdWalk src dst u u γ ∧ r = dirWalkSum D γ}.Nonempty :=
    ⟨0, [], rfl, rfl⟩
  exact le_antisymm (csInf_le hbdd ⟨[], rfl, rfl⟩)
    (le_csInf hne (by rintro r ⟨γ, _, rfl⟩; exact dirWalkSum_nonneg_of_edges_nonneg hD γ))

theorem dissipativeDist_nonneg {n K : ℕ} (src dst : Fin K → Fin n)
    {D : Fin K → ℝ} (hD : ∀ e, 0 ≤ D e) {u v : Fin n} (hreach : FwdReachable src dst u v) :
    0 ≤ minFwdCost src dst D u v := by
  rcases hreach with ⟨γ₀, hγ₀⟩; unfold minFwdCost
  exact le_csInf ⟨dirWalkSum D γ₀, γ₀, hγ₀, rfl⟩
    (by rintro r ⟨γ, _, rfl⟩; exact dirWalkSum_nonneg_of_edges_nonneg hD γ)

theorem dissipativeDist_triangle {n K : ℕ} (src dst : Fin K → Fin n)
    {D : Fin K → ℝ} (hD : ∀ e, 0 ≤ D e) {u v x : Fin n}
    (huv : FwdReachable src dst u v) (hvx : FwdReachable src dst v x) :
    minFwdCost src dst D u x ≤ minFwdCost src dst D u v + minFwdCost src dst D v x := by
  rcases huv with ⟨γ₁, hγ₁⟩; rcases hvx with ⟨γ₂, hγ₂⟩
  have hbdd_ux : BddBelow {r : ℝ | ∃ γ : List (Fin K), IsFwdWalk src dst u x γ ∧ r = dirWalkSum D γ} :=
    ⟨0, by rintro r ⟨γ, _, rfl⟩; exact dirWalkSum_nonneg_of_edges_nonneg hD γ⟩
  have hne_uv : {r : ℝ | ∃ γ : List (Fin K), IsFwdWalk src dst u v γ ∧ r = dirWalkSum D γ}.Nonempty :=
    ⟨dirWalkSum D γ₁, γ₁, hγ₁, rfl⟩
  have hne_vx : {r : ℝ | ∃ γ : List (Fin K), IsFwdWalk src dst v x γ ∧ r = dirWalkSum D γ}.Nonempty :=
    ⟨dirWalkSum D γ₂, γ₂, hγ₂, rfl⟩
  have h1 : ∀ r₁ ∈ {r : ℝ | ∃ γ : List (Fin K), IsFwdWalk src dst u v γ ∧ r = dirWalkSum D γ},
      minFwdCost src dst D u x - r₁ ≤ minFwdCost src dst D v x := by
    rintro r₁ ⟨w₁, hw₁, rfl⟩
    apply le_csInf hne_vx; rintro r₂ ⟨w₂, hw₂, rfl⟩
    have hle : minFwdCost src dst D u x ≤ dirWalkSum D (w₁ ++ w₂) :=
      csInf_le hbdd_ux ⟨w₁ ++ w₂, isFwdWalk_append hw₁ hw₂, rfl⟩
    rw [dirWalkSum_append] at hle; linarith
  have h2 : minFwdCost src dst D u x - minFwdCost src dst D v x ≤ minFwdCost src dst D u v :=
    le_csInf hne_uv fun r₁ hr₁ => by linarith [h1 r₁ hr₁]
  linarith

theorem signedMinCost_eq_dissipativeDist_add_potential {n K : ℕ} {src dst : Fin K → Fin n}
    {C D_diss : Fin K → ℝ} {Φ_C : Fin n → ℝ}
    (hdecomp : C = D_diss + d0 (diffGraph src dst) Φ_C)
    (hD : ∀ e, 0 ≤ D_diss e) {u v : Fin n} (hreach : FwdReachable src dst u v) :
    minFwdCost src dst C u v = minFwdCost src dst D_diss u v + (Φ_C v - Φ_C u) := by
  rcases hreach with ⟨γ₀, hγ₀⟩
  set SC : Set ℝ := {r : ℝ | ∃ γ : List (Fin K), IsFwdWalk src dst u v γ ∧ r = dirWalkSum C γ}
  set SD : Set ℝ := {r : ℝ | ∃ γ : List (Fin K), IsFwdWalk src dst u v γ ∧ r = dirWalkSum D_diss γ}
  have hne_C : SC.Nonempty := ⟨dirWalkSum C γ₀, γ₀, hγ₀, rfl⟩
  have hne_D : SD.Nonempty := ⟨dirWalkSum D_diss γ₀, γ₀, hγ₀, rfl⟩
  have hbdd_D : BddBelow SD := ⟨0, by rintro r ⟨γ, _, rfl⟩; exact dirWalkSum_nonneg_of_edges_nonneg hD γ⟩
  have hbdd_C : BddBelow SC := ⟨Φ_C v - Φ_C u, by
    rintro r ⟨γ, hγ, rfl⟩; rw [open_path_cost_potential_split hdecomp hγ]
    linarith [dirWalkSum_nonneg_of_edges_nonneg hD γ]⟩
  apply le_antisymm
  · have hstep : minFwdCost src dst C u v - (Φ_C v - Φ_C u) ≤ minFwdCost src dst D_diss u v := by
      apply le_csInf hne_D; rintro r ⟨γ, hγ, rfl⟩
      have hle : minFwdCost src dst C u v ≤ dirWalkSum C γ := csInf_le hbdd_C ⟨γ, hγ, rfl⟩
      rw [open_path_cost_potential_split hdecomp hγ] at hle; linarith
    linarith
  · apply le_csInf hne_C; rintro r ⟨γ, hγ, rfl⟩
    rw [open_path_cost_potential_split hdecomp hγ]
    have hle : minFwdCost src dst D_diss u v ≤ dirWalkSum D_diss γ := csInf_le hbdd_D ⟨γ, hγ, rfl⟩
    linarith

theorem hodge_harmonic_eq_dissipative_holonomy {n K : ℕ} {src dst : Fin K → Fin n}
    {C D_diss h : Fin K → ℝ} {Φ_C φ_H : Fin n → ℝ}
    (hC_diss : C = D_diss + d0 (diffGraph src dst) Φ_C)
    (hC_hodge : C = d0 (diffGraph src dst) φ_H + h)
    {u : Fin n} {γ : List (Fin K)} (hγ : IsWalk (diffGraph src dst) u u (fwdWalk γ)) :
    walkSum h (fwdWalk γ) = walkSum C (fwdWalk γ) ∧
      walkSum C (fwdWalk γ) = walkSum D_diss (fwdWalk γ) :=
  ⟨(walkSum_eq_walkSum_harmonic (diffGraph src dst) hC_hodge hγ).symm,
    loop_holonomy_eq_dissipative_sum hC_diss hγ⟩

/-- **Exact Hodge-vs-Johnson Pythagorean Energy Gap:**
`energy W D_diss = energy W h + energy W (d₀ (φ_H - Φ_C)) ≥ energy W h`, with equality iff `D_diss = h`. -/
theorem dissipative_energy_ge_hodge_floor {n K : ℕ} (src dst : Fin K → Fin n)
    (W : Fin K → ℝ) (hW : ∀ e, 0 < W e)
    {C D_diss h : Fin K → ℝ} {Φ_C φ_H : Fin n → ℝ}
    (hC_diss : C = D_diss + d0 (diffGraph src dst) Φ_C)
    (hC_hodge : C = d0 (diffGraph src dst) φ_H + h)
    (hh : IsHarmonic (diffGraph src dst) W h) :
    energy W D_diss = energy W h + energy W (d0 (diffGraph src dst) (φ_H - Φ_C)) ∧
      energy W h ≤ energy W D_diss ∧
      (energy W D_diss = energy W h ↔ D_diss = h) := by
  have hD_eq : D_diss = C - d0 (diffGraph src dst) Φ_C := by rw [hC_diss]; funext e; simp
  have hmin := hodge_min_l2 (diffGraph src dst) W hW hC_hodge hh Φ_C
  rw [← hD_eq] at hmin
  refine ⟨hmin.1, hmin.2.1, ?_⟩
  rw [hmin.2.2]
  constructor
  · intro hd0; rw [hD_eq, hC_hodge, hd0]; funext e; simp
  · intro hDh
    have h1 : d0 (diffGraph src dst) Φ_C + h = d0 (diffGraph src dst) φ_H + h := by
      calc d0 (diffGraph src dst) Φ_C + h
          = D_diss + d0 (diffGraph src dst) Φ_C := by rw [hDh]; funext e; simp [add_comm]
        _ = C := hC_diss.symm
        _ = d0 (diffGraph src dst) φ_H + h := hC_hodge
    exact add_right_cancel h1

/-- **Sharp Attainment Criterion:** a nonnegative dissipation achieves the Hodge `L²` floor iff
the unique Hodge harmonic cochain `h` is everywhere nonnegative. -/
theorem dissipative_hits_hodge_floor_iff_harmonic_nonneg {n K : ℕ} (src dst : Fin K → Fin n)
    (W : Fin K → ℝ) (hW : ∀ e, 0 < W e)
    {C h : Fin K → ℝ} {φ_H : Fin n → ℝ}
    (hC_hodge : C = d0 (diffGraph src dst) φ_H + h)
    (hh : IsHarmonic (diffGraph src dst) W h) :
    (∃ (Φ_C : Fin n → ℝ) (D_diss : Fin K → ℝ),
        C = D_diss + d0 (diffGraph src dst) Φ_C ∧
        (∀ e : Fin K, 0 ≤ D_diss e) ∧
        energy W D_diss = energy W h) ↔
      ∀ e : Fin K, 0 ≤ h e := by
  constructor
  · rintro ⟨Φ_C, D_diss, hC_diss, hnn, heq⟩
    have hDh : D_diss = h :=
      (dissipative_energy_ge_hodge_floor src dst W hW hC_diss hC_hodge hh).2.2.mp heq
    exact hDh ▸ hnn
  · intro hh_nn; exact ⟨φ_H, h, by rw [hC_hodge]; funext e; simp [add_comm], hh_nn, rfl⟩

theorem negative_harmonic_edge_forces_strict_dissipative_gap {n K : ℕ} (src dst : Fin K → Fin n)
    (W : Fin K → ℝ) (hW : ∀ e, 0 < W e)
    {C D_diss h : Fin K → ℝ} {Φ_C φ_H : Fin n → ℝ}
    (hC_diss : C = D_diss + d0 (diffGraph src dst) Φ_C)
    (hD_nn : ∀ e : Fin K, 0 ≤ D_diss e)
    (hC_hodge : C = d0 (diffGraph src dst) φ_H + h)
    (hh : IsHarmonic (diffGraph src dst) W h)
    {e₀ : Fin K} (hneg : h e₀ < 0) :
    energy W h < energy W D_diss := by
  have hgap := dissipative_energy_ge_hodge_floor src dst W hW hC_diss hC_hodge hh
  rcases lt_or_eq_of_le hgap.2.1 with hlt | heq
  · exact hlt
  · exfalso; have hDh := hgap.2.2.mp heq.symm; have := hD_nn e₀; rw [hDh] at this; linarith

theorem nonzero_holonomy_energy_lower_bound {n K : ℕ} (src dst : Fin K → Fin n)
    (W : Fin K → ℝ) (hW : ∀ e, 0 < W e)
    {C D_diss h : Fin K → ℝ} {Φ_C φ_H : Fin n → ℝ}
    (hC_diss : C = D_diss + d0 (diffGraph src dst) Φ_C)
    (hC_hodge : C = d0 (diffGraph src dst) φ_H + h)
    (hh : IsHarmonic (diffGraph src dst) W h)
    {u : Fin n} {γ : List (Fin K)} (hγ : IsWalk (diffGraph src dst) u u (fwdWalk γ)) :
    (walkSum C (fwdWalk γ)) ^ 2 ≤ cycleResistance W (fwdWalk γ) * energy W h ∧
      cycleResistance W (fwdWalk γ) * energy W h ≤
        cycleResistance W (fwdWalk γ) * energy W D_diss := by
  have hcs := cycle_residue_sq_le_resistance_mul_energy (diffGraph src dst) W hW hC_hodge hγ
  have hR_nn : 0 ≤ cycleResistance W (fwdWalk γ) :=
    Finset.sum_nonneg fun e _ => div_nonneg (sq_nonneg _) (hW e).le
  have hgap := (dissipative_energy_ge_hodge_floor src dst W hW hC_diss hC_hodge hh).2.1
  exact ⟨hcs, mul_le_mul_of_nonneg_left hgap hR_nn⟩

theorem cbb_zero_dissipation_iff_exact {n K : ℕ} {src dst : Fin K → Fin n}
    {C D_diss : Fin K → ℝ} {Φ_C : Fin n → ℝ}
    (hC_diss : C = D_diss + d0 (diffGraph src dst) Φ_C)
    (hD_nn : ∀ e : Fin K, 0 ≤ D_diss e)
    (hcyc_cover : ∀ e : Fin K, ∃ γ : List (Fin K),
      IsWalk (diffGraph src dst) (dst e) (src e) (fwdWalk γ)) :
    (D_diss = 0 ↔ IsExact (diffGraph src dst) C) ∧
      (IsExact (diffGraph src dst) C ↔
        ∀ (u : Fin n) (γ : List (Fin K × Bool)),
          IsWalk (diffGraph src dst) u u γ → walkSum C γ = 0) := by
  refine ⟨?_, exact_iff_zero_cycle_residue (diffGraph src dst) C⟩
  constructor
  · intro h0; exact ⟨Φ_C, by rw [hC_diss, h0, zero_add]⟩
  · intro hex; funext e; obtain ⟨γ, hγ⟩ := hcyc_cover e
    have hclosed : IsWalk (diffGraph src dst) (src e) (src e) (fwdWalk (e :: γ)) := by
      simp only [fwdWalk, List.map_cons]; exact ⟨rfl, hγ⟩
    have hzero : walkSum C (fwdWalk (e :: γ)) = 0 := exact_cycleSum_zero (diffGraph src dst) hex hclosed
    rw [loop_holonomy_eq_dissipative_sum hC_diss hclosed, ← dirWalkSum_eq_hodge_walkSum,
      dirWalkSum_cons] at hzero
    have htl_nn := dirWalkSum_nonneg_of_edges_nonneg hD_nn γ
    have he_nn := hD_nn e; simp only [Pi.zero_apply]; linarith

/-- **Bare-Cycle Gauge Degeneracy:** on a single directed `(k + 1)`-cycle with nonnegative mean
cost `c̄ ≥ 0`, a potential absorbs the entire zero-sum phase profile so `D_diss = const c̄` is
harmonic and hits the Hodge floor identically. -/
theorem bare_cycle_uniform_dissipation_gauge {k : ℕ} (c : Fin (k + 1) → ℝ)
    (hmean : 0 ≤ (∑ i : Fin (k + 1), c i) / ((k + 1 : ℕ) : ℝ)) :
    let src : Fin (k + 1) → Fin (k + 1) := id
    let dst : Fin (k + 1) → Fin (k + 1) := fun i => i + 1
    let cbar : ℝ := (∑ i : Fin (k + 1), c i) / ((k + 1 : ℕ) : ℝ)
    ∃ Φ_C : Fin (k + 1) → ℝ,
      c = (fun _ => cbar) + d0 (diffGraph src dst) Φ_C ∧
      (∀ _ : Fin (k + 1), 0 ≤ cbar) ∧
      IsHarmonic (diffGraph src dst) (fun _ => 1) (fun _ => cbar) := by
  dsimp only
  set src : Fin (k + 1) → Fin (k + 1) := id
  set dst : Fin (k + 1) → Fin (k + 1) := fun i => i + 1
  set cbar : ℝ := (∑ i : Fin (k + 1), c i) / ((k + 1 : ℕ) : ℝ)
  have hm_pos : (0 : ℝ) < ((k + 1 : ℕ) : ℝ) := Nat.cast_pos.mpr (Nat.succ_pos k)
  let Φ_C : Fin (k + 1) → ℝ := fun v =>
    ∑ i ∈ Finset.univ.filter (fun j : Fin (k + 1) => j.1 < v.1), (c i - cbar)
  have hsum_zero : ∑ i : Fin (k + 1), (c i - cbar) = 0 := by
    rw [Finset.sum_sub_distrib, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
    unfold cbar; field_simp [hm_pos.ne']; ring
  refine ⟨Φ_C, ?_, fun _ => hmean, ?_⟩
  · funext e; simp only [Pi.add_apply, d0, diffGraph, src, dst, id_eq]
    by_cases hlast : e.1 + 1 < k + 1
    · have hval : (e + 1).1 = e.1 + 1 := by
        rw [Fin.val_add_one]; split_ifs with hmax
        · have : e.1 = k := by rw [hmax]; exact Fin.val_last k
          omega
        · rfl
      have hset : Finset.univ.filter (fun j : Fin (k + 1) => j.1 < (e + 1).1) =
          insert e (Finset.univ.filter (fun j : Fin (k + 1) => j.1 < e.1)) := by
        ext j; simp only [Finset.mem_filter, Finset.mem_univ, true_and, Finset.mem_insert, hval]
        constructor
        · intro hlt; rcases Nat.lt_or_eq_of_le (Nat.le_of_lt_succ hlt) with h1 | h2
          · exact Or.inr h1
          · exact Or.inl (Fin.ext h2)
        · rintro (rfl | hlt) <;> omega
      have hnotmem : e ∉ Finset.univ.filter (fun j : Fin (k + 1) => j.1 < e.1) := by simp
      dsimp only [Φ_C]; rw [hset, Finset.sum_insert hnotmem]; ring
    · have he_eq : e.1 = k := by omega
      have hval : (e + 1).1 = 0 := by
        rw [Fin.val_add_one]; split_ifs with hmax
        · rfl
        · exfalso; apply hmax; ext; exact he_eq
      have h0 : Φ_C (e + 1) = 0 := by
        dsimp only [Φ_C]
        have hemp : Finset.univ.filter (fun j : Fin (k + 1) => j.1 < (e + 1).1) = ∅ := by
          ext j; simp [hval]
        rw [hemp, Finset.sum_empty]
      have hrest : Finset.univ = insert e (Finset.univ.filter (fun j : Fin (k + 1) => j.1 < e.1)) := by
        ext j; simp only [Finset.mem_univ, Finset.mem_insert, Finset.mem_filter, true_and, true_iff]
        rcases lt_or_eq_of_le (show j.1 ≤ e.1 by omega) with hlt | heq
        · exact Or.inr hlt
        · exact Or.inl (Fin.ext heq)
      have hnotmem : e ∉ Finset.univ.filter (fun j : Fin (k + 1) => j.1 < e.1) := by simp
      have htot : (c e - cbar) + Φ_C e = 0 := by
        dsimp only [Φ_C]
        have hins := Finset.sum_insert (f := fun i => c i - cbar) hnotmem
        rw [← hrest] at hins; linarith
      rw [h0]; linarith
  · unfold IsHarmonic; funext v
    simp only [wdiv, diffGraph, Pi.zero_apply, one_mul, src, dst, id_eq]
    have h1 : (∑ e : Fin (k + 1), if e + 1 = v then cbar else 0) = cbar := by
      rw [Finset.sum_eq_single (v - 1)]
      · simp
      · intro e _ hne; have : e + 1 ≠ v := fun heq => hne (eq_sub_of_add_eq heq); simp [this]
      · intro hnot; exact absurd (Finset.mem_univ _) hnot
    have h2 : (∑ e : Fin (k + 1), if e = v then cbar else 0) = cbar := by simp
    rw [h1, h2, sub_self]

lemma dirWalkSum_neg_log_eq_neg_log_prod {K : ℕ} {R : Fin K → ℝ} (hR : ∀ e, 0 < R e) :
    ∀ γ : List (Fin K), dirWalkSum (fun e => -Real.log (R e)) γ = -Real.log ((γ.map R).prod)
  | [] => by simp [dirWalkSum]
  | e :: tl => by
      have hprod_pos : 0 < (tl.map R).prod :=
        List.prod_pos (fun r hr => by rcases List.mem_map.mp hr with ⟨e', _, rfl⟩; exact hR e')
      rw [dirWalkSum_cons, dirWalkSum_neg_log_eq_neg_log_prod hR tl, List.map_cons, List.prod_cons,
        Real.log_mul (hR e).ne' hprod_pos.ne']; ring

/-- **Multiplicative No-Arbitrage `↔` Strictly Positive State-Price Potential (Graph FTAP).** -/
theorem multiplicative_no_arbitrage_iff_pricing_potential {n K : ℕ}
    (src dst : Fin K → Fin n) {R : Fin K → ℝ} (hR : ∀ e, 0 < R e) :
    (∀ (u : Fin n) (γ : List (Fin K)),
        IsFwdWalk src dst u u γ → (γ.map R).prod ≤ 1) ↔
      ∃ P : Fin n → ℝ, (∀ v : Fin n, 0 < P v) ∧
        ∀ e : Fin K, R e * P (dst e) ≤ P (src e) := by
  let C : Fin K → ℝ := fun e => -Real.log (R e)
  have hcbb_iff : (∀ (u : Fin n) (γ : List (Fin K)),
        IsFwdWalk src dst u u γ → (γ.map R).prod ≤ 1) ↔ SatisfiesCBB src dst C := by
    constructor
    · intro hno u γ hwalk
      have hfwd := (isFwdWalk_iff_hodge_isWalk src dst u u γ).mpr hwalk
      rw [← dirWalkSum_eq_hodge_walkSum, dirWalkSum_neg_log_eq_neg_log_prod hR]
      have hprod_pos : 0 < (γ.map R).prod :=
        List.prod_pos (fun r hr => by rcases List.mem_map.mp hr with ⟨e', _, rfl⟩; exact hR e')
      linarith [Real.log_nonpos hprod_pos.le (hno u γ hfwd)]
    · intro hcbb u γ hfwd
      have hnn := hcbb u γ ((isFwdWalk_iff_hodge_isWalk src dst u u γ).mp hfwd)
      rw [← dirWalkSum_eq_hodge_walkSum, dirWalkSum_neg_log_eq_neg_log_prod hR] at hnn
      have hprod_pos : 0 < (γ.map R).prod :=
        List.prod_pos (fun r hr => by rcases List.mem_map.mp hr with ⟨e', _, rfl⟩; exact hR e')
      exact (Real.log_nonpos_iff hprod_pos.le).mp (by linarith)
  rw [hcbb_iff, (cbb_iff_dissipative_decomp src dst C).1, hasDissipativeDecomp_iff_potential]
  constructor
  · rintro ⟨Φ_C, hle⟩; refine ⟨fun v => Real.exp (Φ_C v), fun _ => Real.exp_pos _, fun e => ?_⟩
    have hlog : Real.log (R e * Real.exp (Φ_C (dst e))) ≤ Real.log (Real.exp (Φ_C (src e))) := by
      rw [Real.log_mul (hR e).ne' (Real.exp_pos _).ne', Real.log_exp, Real.log_exp]
      have := hle e; dsimp only [C] at this; linarith
    exact (Real.log_le_log_iff (mul_pos (hR e) (Real.exp_pos _)) (Real.exp_pos _)).mp hlog
  · rintro ⟨P, hP, hle⟩; refine ⟨fun v => Real.log (P v), fun e => ?_⟩
    have hlog := Real.log_le_log (mul_pos (hR e) (hP (dst e))) (hle e)
    rw [Real.log_mul (hR e).ne' (hP (dst e)).ne'] at hlog; dsimp only [C]; linarith

/-- **Kolmogorov Cycle Reversibility `↔` Detailed Balance (Kolmogorov 1936 / Schnakenberg 1976).** -/
theorem kolmogorov_reversibility_iff_detailed_balance {n K : ℕ}
    (src dst : Fin K → Fin n) {w_fwd w_bwd : Fin K → ℝ}
    (hfwd : ∀ e, 0 < w_fwd e) (hbwd : ∀ e, 0 < w_bwd e) :
    (∀ (u : Fin n) (γ : List (Fin K × Bool)),
        IsWalk (diffGraph src dst) u u γ →
        walkSum (fun e => Real.log (w_fwd e / w_bwd e)) γ = 0) ↔
      ∃ π : Fin n → ℝ, (∀ v : Fin n, 0 < π v) ∧
        ∀ e : Fin K, π (src e) * w_fwd e = π (dst e) * w_bwd e := by
  let a : Fin K → ℝ := fun e => Real.log (w_fwd e / w_bwd e)
  rw [← exact_iff_zero_cycle_residue (diffGraph src dst) a]
  constructor
  · rintro ⟨φ, hφ⟩; refine ⟨fun v => Real.exp (φ v), fun _ => Real.exp_pos _, fun e => ?_⟩
    have he := congrFun hφ e; dsimp only [a, d0, diffGraph] at he
    have hexp := congrArg Real.exp he
    rw [Real.exp_log (div_pos (hfwd e) (hbwd e)), Real.exp_sub] at hexp
    have hpos_src : Real.exp (φ (src e)) ≠ 0 := (Real.exp_pos _).ne'
    have hpos_bwd : w_bwd e ≠ 0 := (hbwd e).ne'
    field_simp [hpos_src, hpos_bwd] at hexp; linarith
  · rintro ⟨π, hπ, hdb⟩; refine ⟨fun v => Real.log (π v), funext fun e => ?_⟩
    dsimp only [a, d0, diffGraph]
    have hdiv : w_fwd e / w_bwd e = π (dst e) / π (src e) := by
      rw [div_eq_div_iff (hbwd e).ne' (hπ (src e)).ne']; linarith [hdb e]
    rw [hdiv, Real.log_div (hπ (dst e)).ne' (hπ (src e)).ne']

/-- **Microscopic Second Law:** `(a - b) * log(a / b) ≥ 0` with equality iff `a = b`. -/
theorem edge_entropy_production_nonneg_and_eq_zero_iff {a b : ℝ} (ha : 0 < a) (hb : 0 < b) :
    0 ≤ (a - b) * Real.log (a / b) ∧ ((a - b) * Real.log (a / b) = 0 ↔ a = b) := by
  have hdiv_pos : 0 < a / b := div_pos ha hb
  have hnn : 0 ≤ (a - b) * Real.log (a / b) := by
    rcases le_total b a with hba | hab
    · exact mul_nonneg (sub_nonneg.mpr hba) (Real.log_nonneg ((one_le_div hb).mpr hba))
    · exact mul_nonneg_of_nonpos_of_nonpos (sub_nonpos.mpr hab)
        (Real.log_nonpos hdiv_pos.le ((div_le_one hb).mpr hab))
  refine ⟨hnn, ⟨fun hzero => ?_, fun heq => by subst heq; simp⟩⟩
  rcases mul_eq_zero.mp hzero with h1 | h2
  · linarith
  · have hdiv1 : a / b = 1 := ((Real.log_eq_zero.mp h2).resolve_left hdiv_pos.ne').resolve_right (by linarith)
    exact (div_eq_one_iff_eq hb.ne').mp hdiv1

/-- **Schnakenberg Steady-State Harmonic Entropy Production:** for any divergence-free current `J`,
the conservative gradient contributes identically zero to total entropy production. -/
theorem schnakenberg_steady_state_harmonic_entropy_production {n K : ℕ}
    (src dst : Fin K → Fin n) {a h J : Fin K → ℝ} {φ : Fin n → ℝ}
    (ha_hodge : a = d0 (diffGraph src dst) φ + h)
    (hJ_steady : IsHarmonic (diffGraph src dst) (fun _ => 1) J) :
    (∑ e : Fin K, J e * a e) = ∑ e : Fin K, J e * h e := by
  have hortho := inner_exact_harmonic_zero (diffGraph src dst) (fun _ => 1) φ hJ_steady
  have hsum : (∑ e : Fin K, J e * d0 (diffGraph src dst) φ e) = 0 := by
    have : inner1 (fun _ => 1) (d0 (diffGraph src dst) φ) J =
        ∑ e : Fin K, J e * d0 (diffGraph src dst) φ e :=
      Finset.sum_congr rfl fun e _ => by ring
    linarith
  calc ∑ e : Fin K, J e * a e
      = ∑ e : Fin K, (J e * d0 (diffGraph src dst) φ e + J e * h e) :=
          Finset.sum_congr rfl fun e _ => by rw [ha_hodge]; simp only [Pi.add_apply]; ring
    _ = (∑ e : Fin K, J e * d0 (diffGraph src dst) φ e) + ∑ e : Fin K, J e * h e :=
          Finset.sum_add_distrib
    _ = ∑ e : Fin K, J e * h e := by rw [hsum, zero_add]

theorem nonneg_cost_register_cbb_vacuous {n K : ℕ} (src dst : Fin K → Fin n)
    {C : Fin K → ℝ} (hC : ∀ e : Fin K, 0 ≤ C e) :
    SatisfiesCBB src dst C ∧ HasDissipativeDecomp src dst C := by
  have hdecomp : HasDissipativeDecomp src dst C := ⟨0, C, by rw [d0_zero, add_zero], hC⟩
  exact ⟨(cbb_iff_dissipative_decomp src dst C).1.mpr hdecomp, hdecomp⟩

theorem cost_potential_ne_viability_separation :
    ∃ (src dst : Fin 1 → Fin 2) (C D_diss : Fin 1 → ℝ) (Φ_C Φ_viab₁ Φ_viab₂ : Fin 2 → ℝ),
      C = D_diss + d0 (diffGraph src dst) Φ_C ∧
      (∀ e : Fin 1, 0 ≤ D_diss e) ∧
      0 < Φ_viab₁ (dst 0) - Φ_viab₁ (src 0) ∧
      Φ_viab₂ (dst 0) - Φ_viab₂ (src 0) < 0 := by
  refine ⟨fun _ => 0, fun _ => 1, fun _ => 1, fun _ => 1, 0, ![0, 1], ![1, 0], ?_, ?_, ?_, ?_⟩
  · funext e; simp [diffGraph]
  · intro e; norm_num
  · norm_num
  · norm_num

/-- **Orthogonal Windup-Pump vs. Kernel-Null Dissipation Split:** relative to any continuous
linear readout `H : E →L[ℝ] F` on a Hilbert space `E`, every residue `r` splits orthogonally as
`r = r_pump + r_diss` with `r_diss ∈ ker H` and `‖r‖² = ‖r_pump‖² + ‖r_diss‖²`. -/
theorem windup_pump_vs_dissipation_orthogonal_split
    {E F : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [CompleteSpace E]
    [NormedAddCommGroup F] [NormedSpace ℝ F]
    (H : E →L[ℝ] F) (r : E) :
    ∃ r_pump r_diss : E,
      r = r_pump + r_diss ∧
      H r_diss = 0 ∧
      H r = H r_pump ∧
      inner ℝ r_pump r_diss = 0 ∧
      ‖r‖ ^ 2 = ‖r_pump‖ ^ 2 + ‖r_diss‖ ^ 2 ∧
      (H r ≠ 0 → 0 < ‖r_pump‖ ^ 2) := by
  let K : Submodule ℝ E := LinearMap.ker H.toLinearMap
  have hK_closed : IsClosed (K : Set E) := isClosed_eq H.continuous continuous_const
  haveI : CompleteSpace K := hK_closed.completeSpace_coe
  haveI : K.HasOrthogonalProjection := Submodule.HasOrthogonalProjection.ofCompleteSpace K
  have hmem : r ∈ K ⊔ Kᗮ := by rw [K.sup_orthogonal_of_hasOrthogonalProjection]; trivial
  rcases Submodule.mem_sup.mp hmem with ⟨r_diss, hdiss, r_pump, hpump, hsum⟩
  have hH_diss : H r_diss = 0 := hdiss
  have hr_eq : r = r_pump + r_diss := by rw [← hsum, add_comm]
  have hH_eq : H r = H r_pump := by rw [hr_eq, map_add, hH_diss, add_zero]
  have hortho : inner ℝ r_pump r_diss = 0 := by
    simpa [real_inner_comm] using (Submodule.mem_orthogonal K r_pump).mp hpump r_diss hdiss
  have hpyth : ‖r‖ ^ 2 = ‖r_pump‖ ^ 2 + ‖r_diss‖ ^ 2 := by
    have hortho' : inner ℝ r_diss r_pump = 0 := by rw [real_inner_comm]; exact hortho
    rw [hr_eq, ← real_inner_self_eq_norm_sq, inner_add_left, inner_add_right, inner_add_right,
      real_inner_self_eq_norm_sq, real_inner_self_eq_norm_sq, hortho, hortho']; ring
  refine ⟨r_pump, r_diss, hr_eq, hH_diss, hH_eq, hortho, hpyth, fun hne => ?_⟩
  exact sq_pos_of_pos (norm_pos_iff.mpr fun h0 => hne (by rw [hH_eq, h0, map_zero]))

/-- **Witness A (Strict Hodge-vs-Johnson Energy Gap):** on a 2-vertex, 3-edge CBB multigraph with
signed costs `C = ![-1, 5, 1]`, the Hodge harmonic cochain `h = ![-2, 4, 2]` has energy `24`,
while every nonnegative dissipation `D_diss ≥ 0` satisfies `36 ≤ energy 1 D_diss`. -/
theorem hodge_negative_edge_strict_gap_witness :
    let src : Fin 3 → Fin 2 := ![0, 0, 1]
    let dst : Fin 3 → Fin 2 := ![1, 1, 0]
    let C : Fin 3 → ℝ := ![-1, 5, 1]
    let φ_H : Fin 2 → ℝ := ![0, 1]
    let h : Fin 3 → ℝ := ![-2, 4, 2]
    SatisfiesCBB src dst C ∧
      C = d0 (diffGraph src dst) φ_H + h ∧
      IsHarmonic (diffGraph src dst) (fun _ => 1) h ∧
      h 0 < 0 ∧
      energy (fun _ => 1) h = 24 ∧
      ∀ (Φ_C : Fin 2 → ℝ) (D_diss : Fin 3 → ℝ),
        C = D_diss + d0 (diffGraph src dst) Φ_C →
        (∀ e : Fin 3, 0 ≤ D_diss e) →
        36 ≤ energy (fun _ => 1) D_diss ∧ energy (fun _ => 1) h < energy (fun _ => 1) D_diss := by
  dsimp only
  let src : Fin 3 → Fin 2 := ![0, 0, 1]
  let dst : Fin 3 → Fin 2 := ![1, 1, 0]
  let C : Fin 3 → ℝ := ![-1, 5, 1]
  let φ_H : Fin 2 → ℝ := ![0, 1]
  let h : Fin 3 → ℝ := ![-2, 4, 2]
  have hC_cbb : SatisfiesCBB src dst C := by
    rw [(cbb_iff_dissipative_decomp src dst C).1]
    refine ⟨![0, -1], ![0, 6, 0], ?_, fun e => by fin_cases e <;> norm_num⟩
    funext e; fin_cases e <;> (simp [C, d0, diffGraph, src, dst]; try norm_num)
  have hC_hodge : C = d0 (diffGraph src dst) φ_H + h := by
    funext e; fin_cases e <;> (simp [C, φ_H, h, d0, diffGraph, src, dst]; try norm_num)
  have hh_harm : IsHarmonic (diffGraph src dst) (fun _ => 1) h := by
    unfold IsHarmonic; funext v; fin_cases v <;>
      (simp [wdiv, diffGraph, src, dst, h, Fin.sum_univ_three]; norm_num)
  have hE_h : energy (fun _ => 1) h = 24 := by
    rw [energy_eq_sum_sq]; simp [h, Fin.sum_univ_three]; norm_num
  refine ⟨hC_cbb, hC_hodge, hh_harm, by norm_num [h], hE_h, ?_⟩
  intro Φ_C D_diss hEq hnn
  have h0 := congrFun hEq 0; have h1 := congrFun hEq 1; have h2 := congrFun hEq 2
  simp only [Pi.add_apply, d0, diffGraph, Matrix.cons_val_zero, Matrix.cons_val_one,
    Matrix.cons_val] at h0 h1 h2
  have hd0 : 0 ≤ D_diss 0 := hnn 0; have hd2 : 0 ≤ D_diss 2 := hnn 2
  have hΦ_eq : Φ_C 1 - Φ_C 0 = -1 := by linarith
  have hD1 : D_diss 1 = 6 := by linarith
  have hE_ge : 36 ≤ energy (fun _ => 1) D_diss := by
    rw [energy_eq_sum_sq, Fin.sum_univ_three, hD1]
    linarith [sq_nonneg (D_diss 0), sq_nonneg (D_diss 2)]
  exact ⟨hE_ge, by linarith⟩

/-- **Witness B (Asymmetric Dissipative Quasi-Metric vs. Negative Signed Min Cost).** -/
theorem asymmetric_quasimetric_signed_negative_witness :
    let src : Fin 2 → Fin 2 := ![0, 1]
    let dst : Fin 2 → Fin 2 := ![1, 0]
    let C : Fin 2 → ℝ := ![-2, 5]
    let Φ_C : Fin 2 → ℝ := ![0, -2]
    let D_diss : Fin 2 → ℝ := ![0, 3]
    C = D_diss + d0 (diffGraph src dst) Φ_C ∧
      (∀ e : Fin 2, 0 ≤ D_diss e) ∧
      minFwdCost src dst D_diss 0 1 = 0 ∧
      minFwdCost src dst D_diss 1 0 = 3 ∧
      minFwdCost src dst D_diss 0 1 ≠ minFwdCost src dst D_diss 1 0 ∧
      minFwdCost src dst C 0 1 = -2 := by
  dsimp only
  let src : Fin 2 → Fin 2 := ![0, 1]
  let dst : Fin 2 → Fin 2 := ![1, 0]
  let C : Fin 2 → ℝ := ![-2, 5]
  let Φ_C : Fin 2 → ℝ := ![0, -2]
  let D_diss : Fin 2 → ℝ := ![0, 3]
  have hdecomp : C = D_diss + d0 (diffGraph src dst) Φ_C := by
    funext e; fin_cases e <;> (simp [C, D_diss, Φ_C, d0, diffGraph, src, dst]; try norm_num)
  have hD_nn : ∀ e : Fin 2, 0 ≤ D_diss e := fun e => by fin_cases e <;> norm_num [D_diss]
  have hreach01 : FwdReachable src dst 0 1 := ⟨[0], rfl, rfl⟩
  have hd01 : minFwdCost src dst D_diss 0 1 = 0 := by
    have hbdd : BddBelow {r : ℝ | ∃ γ : List (Fin 2), IsFwdWalk src dst 0 1 γ ∧ r = dirWalkSum D_diss γ} :=
      ⟨0, by rintro r ⟨γ, _, rfl⟩; exact dirWalkSum_nonneg_of_edges_nonneg hD_nn γ⟩
    exact le_antisymm (csInf_le hbdd ⟨[0], ⟨rfl, rfl⟩, by simp [dirWalkSum, D_diss]⟩)
      (dissipativeDist_nonneg src dst hD_nn hreach01)
  have hd10 : minFwdCost src dst D_diss 1 0 = 3 := by
    have hbdd : BddBelow {r : ℝ | ∃ γ : List (Fin 2), IsFwdWalk src dst 1 0 γ ∧ r = dirWalkSum D_diss γ} :=
      ⟨0, by rintro r ⟨γ, _, rfl⟩; exact dirWalkSum_nonneg_of_edges_nonneg hD_nn γ⟩
    have hne : {r : ℝ | ∃ γ : List (Fin 2), IsFwdWalk src dst 1 0 γ ∧ r = dirWalkSum D_diss γ}.Nonempty :=
      ⟨3, [1], ⟨rfl, rfl⟩, by simp [dirWalkSum, D_diss]⟩
    apply le_antisymm
    · exact csInf_le hbdd ⟨[1], ⟨rfl, rfl⟩, by simp [dirWalkSum, D_diss]⟩
    · apply le_csInf hne; rintro r ⟨γ, hγ, rfl⟩
      cases γ with
      | nil => cases hγ
      | cons e tl =>
          have he1 : e = 1 := by
            fin_cases e
            · exfalso; exact absurd hγ.1 (by decide)
            · rfl
          subst he1; rw [dirWalkSum_cons]
          have htl := dirWalkSum_nonneg_of_edges_nonneg hD_nn tl
          simp only [D_diss, Matrix.cons_val_one, Matrix.cons_val_zero]; linarith
  have hc01 : minFwdCost src dst C 0 1 = -2 := by
    rw [signedMinCost_eq_dissipativeDist_add_potential hdecomp hD_nn hreach01, hd01]; simp [Φ_C]
  exact ⟨hdecomp, hD_nn, hd01, hd10, by rw [hd01, hd10]; norm_num, hc01⟩

end CostHolonomyAndArbitrage

/-! ## 7. DPO Implicit-Reward 4-Cycle `L²`/`L∞` Hodge Floors & Oscillation Scaling -/

section DPOHodgeFloors

noncomputable section

def fourCorner {Q K : Type*} (L : Q → K → ℝ) (i₁ i₂ : Q) (j₁ j₂ : K) : ℝ :=
  L i₁ j₁ - L i₁ j₂ - L i₂ j₁ + L i₂ j₂

def subSquare {Q K : Type*} (L : Q → K → ℝ) (i₁ i₂ : Q) (j₁ j₂ : K) (a b : Fin 2) : ℝ :=
  L (if a = 0 then i₂ else i₁) (if b = 0 then j₂ else j₁)

theorem subSquare_residue_eq_fourCorner {Q K : Type*} (L : Q → K → ℝ)
    (i₁ i₂ : Q) (j₁ j₂ : K) :
    walkSum (squareCochain (subSquare L i₁ i₂ j₁ j₂)) squareCycle =
      fourCorner L i₁ i₂ j₁ j₂ := by
  rw [squareCycle_residue_eq_four_corner]; simp [subSquare, fourCorner]; ring

def tiltedPartition {K : Type*} [Fintype K] (q : K → ℝ) (β : ℝ) (r : K → ℝ) : ℝ :=
  ∑ y : K, q y * Real.exp (β * r y)

def tiltedSoftmax {K : Type*} [Fintype K] (q : K → ℝ) (β : ℝ) (r : K → ℝ) (y : K) : ℝ :=
  q y * Real.exp (β * r y) / tiltedPartition q β r

def rowTiltedSoftmax {Q K : Type*} [Fintype K] (q : Q → K → ℝ) (β : ℝ) (r : Q → K → ℝ)
    (x : Q) (y : K) : ℝ :=
  tiltedSoftmax (q x) β (r x) y

def dpoLogRatio {Q K : Type*} (π q : Q → K → ℝ) (x : Q) (y : K) : ℝ :=
  Real.log (π x y / q x y)

theorem tiltedPartition_pos {K : Type*} [Fintype K] [Nonempty K]
    {q : K → ℝ} (hq : ∀ y, 0 < q y) (β : ℝ) (r : K → ℝ) :
    0 < tiltedPartition q β r :=
  Finset.sum_pos (fun y _ => mul_pos (hq y) (Real.exp_pos _)) Finset.univ_nonempty

theorem dpo_log_ratio_eq {Q K : Type*} [Fintype K] [Nonempty K]
    (q r : Q → K → ℝ) (β : ℝ) (hq : ∀ x y, 0 < q x y) (x : Q) (y : K) :
    dpoLogRatio (rowTiltedSoftmax q β r) q x y =
      β * r x y - Real.log (tiltedPartition (q x) β (r x)) := by
  unfold dpoLogRatio rowTiltedSoftmax tiltedSoftmax
  have hZ := tiltedPartition_pos (hq x) β (r x)
  rw [show (q x y * Real.exp (β * r x y) / tiltedPartition (q x) β (r x)) / q x y =
      Real.exp (β * r x y) / tiltedPartition (q x) β (r x) by field_simp [(hq x y).ne', hZ.ne'],
    Real.log_div (Real.exp_pos _).ne' hZ.ne', Real.log_exp]

theorem dpo_partition_cancellation {Q K : Type*} [Fintype K] [Nonempty K]
    (q r : Q → K → ℝ) {β : ℝ} (hβ : β ≠ 0)
    (hq : ∀ x y, 0 < q x y) (x : Q) (y₁ y₂ : K) :
    β⁻¹ * (dpoLogRatio (rowTiltedSoftmax q β r) q x y₁ -
        dpoLogRatio (rowTiltedSoftmax q β r) q x y₂) =
      r x y₁ - r x y₂ := by
  rw [dpo_log_ratio_eq q r β hq x y₁, dpo_log_ratio_eq q r β hq x y₂]; field_simp [hβ]; ring

theorem dpo_fourCorner_eq {Q K : Type*} [Fintype K] [Nonempty K]
    (q r : Q → K → ℝ) (β : ℝ) (hq : ∀ x y, 0 < q x y)
    (x₁ x₂ : Q) (y₁ y₂ : K) :
    fourCorner (dpoLogRatio (rowTiltedSoftmax q β r) q) x₁ x₂ y₁ y₂ =
      β * fourCorner r x₁ x₂ y₁ y₂ := by
  unfold fourCorner
  rw [dpo_log_ratio_eq q r β hq x₁ y₁, dpo_log_ratio_eq q r β hq x₁ y₂,
    dpo_log_ratio_eq q r β hq x₂ y₁, dpo_log_ratio_eq q r β hq x₂ y₂]; ring

theorem dpo_squareCycle_eq {Q K : Type*} [Fintype K] [Nonempty K]
    (q r : Q → K → ℝ) (β : ℝ) (hq : ∀ x y, 0 < q x y)
    (x₁ x₂ : Q) (y₁ y₂ : K) :
    walkSum (squareCochain (subSquare (dpoLogRatio (rowTiltedSoftmax q β r) q) x₁ x₂ y₁ y₂))
        squareCycle =
      β * walkSum (squareCochain (subSquare r x₁ x₂ y₁ y₂)) squareCycle := by
  rw [subSquare_residue_eq_fourCorner, subSquare_residue_eq_fourCorner]
  exact dpo_fourCorner_eq q r β hq x₁ x₂ y₁ y₂

/-- **DPO 4-Cycle Exact `L²` Harmonic & `L∞` Coboundary Non-Additivity Floors.** -/
theorem dpo_logRatio_hodge_l2_and_linf_floors {Q K : Type*} [Fintype K] [Nonempty K]
    (q r : Q → K → ℝ) (β : ℝ) (hq : ∀ x y, 0 < q x y) (x₁ x₂ : Q) (y₁ y₂ : K) :
    let L := dpoLogRatio (rowTiltedSoftmax q β r) q
    let sq := subSquare L x₁ x₂ y₁ y₂
    let ω := squareCochain sq
    let R := β * fourCorner r x₁ x₂ y₁ y₂
    walkSum ω squareCycle = R ∧
      (∃ (φ : Fin 2 × Fin 2 → ℝ) (harm : Fin 4 → ℝ),
        ω = d0 squareGraph φ + harm ∧
        IsHarmonic squareGraph (fun _ => 1) harm ∧
        energy (fun _ => 1) harm = R ^ 2 / 4) ∧
      (∀ l c : Fin 2 → ℝ,
        R ^ 2 / 4 ≤
          (sq 0 0 - (l 0 + c 0)) ^ 2 + (sq 0 1 - (l 0 + c 1)) ^ 2 +
            (sq 1 0 - (l 1 + c 0)) ^ 2 + (sq 1 1 - (l 1 + c 1)) ^ 2) ∧
      (∀ φ : Fin 2 × Fin 2 → ℝ,
        ∃ s ∈ squareCycle, |R| / 4 ≤ |ω s.1 - d0 squareGraph φ s.1|) := by
  intro L sq ω R
  have hres : walkSum ω squareCycle = R := by
    have h1 := dpo_squareCycle_eq q r β hq x₁ x₂ y₁ y₂
    rw [subSquare_residue_eq_fourCorner r x₁ x₂ y₁ y₂] at h1; exact h1
  have hfour_sq : sq 1 1 - sq 0 1 - sq 1 0 + sq 0 0 = R := by
    rw [← squareCycle_residue_eq_four_corner sq]; exact hres
  refine ⟨hres, ?_, ?_, ?_⟩
  · obtain ⟨φ, harm, hdec, hharm, hene⟩ := squareCochain_exact_harmonic_energy sq
    rw [hfour_sq] at hene; exact ⟨φ, harm, hdec, hharm, hene⟩
  · intro l c; have hl2 := squareCochain_min_l2_lower sq l c; rw [hfour_sq] at hl2; exact hl2
  · intro φ
    have hne : squareCycle ≠ [] := by decide
    have hlen : (squareCycle.length : ℝ) = 4 := by simp [squareCycle]
    have hlinf := cycle_residue_linf_lower squareGraph ω φ squareCycle_isWalk hne
    rw [hres, hlen] at hlinf; exact hlinf

def hodgeOscillation {Q K : Type*} [Fintype Q] [Nonempty Q] [Fintype K] [Nonempty K]
    (L : Q → K → ℝ) : ℝ :=
  Finset.univ.sup' Finset.univ_nonempty
    (fun t : (Q × Q) × (K × K) => fourCorner L t.1.1 t.1.2 t.2.1 t.2.2)

theorem fourCorner_le_hodgeOscillation {Q K : Type*} [Fintype Q] [Nonempty Q]
    [Fintype K] [Nonempty K] (L : Q → K → ℝ) (i₁ i₂ : Q) (j₁ j₂ : K) :
    fourCorner L i₁ i₂ j₁ j₂ ≤ hodgeOscillation L :=
  Finset.le_sup' (fun t : (Q × Q) × (K × K) => fourCorner L t.1.1 t.1.2 t.2.1 t.2.2)
    (Finset.mem_univ ((i₁, i₂), (j₁, j₂)))

theorem hodgeOscillation_add_le {Q K : Type*} [Fintype Q] [Nonempty Q] [Fintype K] [Nonempty K]
    (A B : Q → K → ℝ) :
    hodgeOscillation (fun x y => A x y + B x y) ≤ hodgeOscillation A + hodgeOscillation B := by
  unfold hodgeOscillation; rw [Finset.sup'_le_iff]
  intro ⟨⟨x₁, x₂⟩, ⟨y₁, y₂⟩⟩ _
  have hfc : fourCorner (fun x y => A x y + B x y) x₁ x₂ y₁ y₂ =
      fourCorner A x₁ x₂ y₁ y₂ + fourCorner B x₁ x₂ y₁ y₂ := by unfold fourCorner; ring
  rw [hfc]
  exact add_le_add (fourCorner_le_hodgeOscillation A x₁ x₂ y₁ y₂)
    (fourCorner_le_hodgeOscillation B x₁ x₂ y₁ y₂)

theorem hodgeOscillation_smul_eq {Q K : Type*} [Fintype Q] [Nonempty Q] [Fintype K] [Nonempty K]
    {β : ℝ} (hβ : 0 ≤ β) (A : Q → K → ℝ) :
    hodgeOscillation (fun x y => β * A x y) = β * hodgeOscillation A := by
  refine le_antisymm ?_ ?_
  · unfold hodgeOscillation; rw [Finset.sup'_le_iff]
    intro ⟨⟨x₁, x₂⟩, ⟨y₁, y₂⟩⟩ _
    have hfc : fourCorner (fun x y => β * A x y) x₁ x₂ y₁ y₂ = β * fourCorner A x₁ x₂ y₁ y₂ := by
      unfold fourCorner; ring
    rw [hfc]; exact mul_le_mul_of_nonneg_left (fourCorner_le_hodgeOscillation A x₁ x₂ y₁ y₂) hβ
  · obtain ⟨⟨⟨x₁, x₂⟩, ⟨y₁, y₂⟩⟩, _, hmax⟩ := Finset.exists_mem_eq_sup' Finset.univ_nonempty
      (fun t : (Q × Q) × (K × K) => fourCorner A t.1.1 t.1.2 t.2.1 t.2.2)
    have hA_eq : hodgeOscillation A = fourCorner A x₁ x₂ y₁ y₂ := hmax
    rw [hA_eq]
    have hfc : β * fourCorner A x₁ x₂ y₁ y₂ = fourCorner (fun x y => β * A x y) x₁ x₂ y₁ y₂ := by
      unfold fourCorner; ring
    rw [hfc]; exact fourCorner_le_hodgeOscillation (fun x y => β * A x y) x₁ x₂ y₁ y₂

/-- **Exact Linear Scaling of DPO Implicit-Reward Hodge Oscillation (`Ω(log(π*/q)) = β Ω(r)`).** -/
theorem dpo_hodgeOscillation_eq {Q K : Type*} [Fintype Q] [Nonempty Q] [Fintype K] [Nonempty K]
    (q r : Q → K → ℝ) {β : ℝ} (hβ : 0 ≤ β) (hq : ∀ x y, 0 < q x y) :
    hodgeOscillation (dpoLogRatio (rowTiltedSoftmax q β r) q) = β * hodgeOscillation r := by
  have heq :
      (fun t : (Q × Q) × (K × K) =>
        fourCorner (dpoLogRatio (rowTiltedSoftmax q β r) q) t.1.1 t.1.2 t.2.1 t.2.2) =
      (fun t : (Q × Q) × (K × K) =>
        fourCorner (fun x y => β * r x y) t.1.1 t.1.2 t.2.1 t.2.2) := by
    funext ⟨⟨x₁, x₂⟩, ⟨y₁, y₂⟩⟩; rw [dpo_fourCorner_eq q r β hq x₁ x₂ y₁ y₂]; unfold fourCorner; ring
  have hosc : hodgeOscillation (dpoLogRatio (rowTiltedSoftmax q β r) q) =
      hodgeOscillation (fun x y => β * r x y) := by unfold hodgeOscillation; rw [heq]
  rw [hosc, hodgeOscillation_smul_eq hβ r]

end

end DPOHodgeFloors

end StandaloneProofs.DiscreteHodgeAndTransport.WeightedDiscreteHodgeAndCycleArbitrageObstructions
