import Mathlib

/-!
# Discrete Graph Cheeger Expansion, Spectral Cellular Sheaf Diffusion & Oversmoothing Dichotomy

A self-contained Lean 4 formalization combining spectral cellular sheaf diffusion with the
full two-sided discrete graph Cheeger inequality and the expander-oversmoothing vs.
bottleneck-slow-mode dichotomy:

1. **Weighted Graph Core & Easy Half of Discrete Cheeger (`λ₂ ≤ 2 h_G`):**
   - Weighted vertex degree `deg`, subset volume `vol`, cut weight `cut`, conductance `conductance`,
     discrete Cheeger constant `cheegerConst`, Dirichlet energy `dirichletEnergy`, degree-weighted
     inner product/norm, and Rayleigh quotient `rayleigh` on arbitrary finite weighted `DirGraph V E`.
   - Weighted handshaking identity (`handshaking`), universal normalized-Laplacian upper bound
     `E(f) ≤ 2 ‖f‖²_deg` (`dirichletEnergy_le_two_degNormSq`), and the easy half of discrete
     Cheeger (`cutTestFn_rayleigh_le_two_conductance`, `cheeger_upper_bound`).
2. **Hard Half of Discrete Cheeger (`h_G² / 2 ≤ λ₂`) & Two-Sided Inequality:**
   - Volume-weighted median existence (`exists_vol_median`), positive/negative Dirichlet energy
     splitting (`dirichletEnergy_split_pos_neg`), Cauchy–Schwarz coarea step
     (`coarea_cauchy_schwarz`), measure-free finite threshold-sweep discrete coarea identities,
     hard half (`cheeger_lower_bound`, `cheeger_lower_bound_rayleigh`), and the full two-sided
     discrete Cheeger inequality `h_G² / 2 ≤ λ₂ ≤ 2 h_G` (`discrete_cheeger_two_sided`).
3. **Spectral Cellular Sheaf Diffusion, Optimal Chebyshev Acceleration & `H¹` Obstruction Floor:**
   - Self-adjointness, positive semi-definiteness, eigenbasis expansion, and unconditional
     spectral gap existence (`exists_sheaf_spectral_gap`) for linear-restriction cellular sheaf
     Laplacians `L_F = δ₀ᵀ ∘ δ₀`.
   - Discrete consensus iteration `φ_{t+1} = (I - η L_F) φ_t` (`sheafConsensus_exp_convergence`,
     `sheafConsensus_tendsto_projH0`, `sheafConsensus_dirichlet_energy_decay`) and unique optimality
     of the Chebyshev step size `η* = 2 / (λ₁ + λ_max)` (`chebyshevRate_unique_min`,
     `optimalChebyshevRate_eq_condition_ratio`).
   - Forced sheaf-disagreement gradient flow converging monotonically to the irreducible `H¹`
     harmonic energy floor `‖h‖²` (`forcedSheafFlow_monotone_energy`,
     `forcedSheafFlow_tendsto_harmonic_energy`, `forcedSheafFlow_converges_to_zero_iff_H1_zero`),
     plus exact `C₄` spectral and forced-flow witnesses (`squareConstantSheaf_spectral_gap`,
     `squareConstantSheaf_forced_flow_floor`).
4. **Expander Oversmoothing vs. Bottleneck Slow-Mode Dichotomy & Barbell Witnesses:**
   - Spectral-gap bracket on `constantSheaf G` (`constantSheaf_cheeger_spectral_gap`), exponential
     expander oversmoothing `(1 - η d h_G² / 2)^t` (`cheeger_expander_oversmoothing`), and bottleneck
     slow-mode lower bound `(1 - 2 η d ε)^t` via eigenvalue Jensen (`cheeger_bottleneck_slow_mode`).
   - Concrete witnesses on the 3-regular 8-vertex 2-community barbell graph (`barbell8`,
     `barbell8_bottleneck_slow_decay`) and parametric weighted 4-vertex barbell
     (`weightedBarbell4_conductance_eq`).

## Prior Art & Attribution

- **Provenance Badge:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`
  + `Conditional Reduction / Cross-Domain Bridge`.
- **Verified Literature Citations:**
  - **Jeff Cheeger (1970)**, *"A lower bound for the smallest eigenvalue of the Laplacian"*, in
    *Problems in Analysis* (R. C. Gunning, ed., Princeton Univ. Press) — continuous Riemannian
    isoperimetric lower bound.
  - **Noga Alon and Vitali D. Milman (1985)**, *"λ₁, isoperimetric inequalities for graphs, and
    superconcentrators"*, *Journal of Combinatorial Theory, Series B* 38(1), pp. 73–88 — discrete
    graph Cheeger inequality.
  - **Fan R. K. Chung (1997)**, *Spectral Graph Theory*, CBMS Regional Conference Series in
    Mathematics No. 92, AMS — normalized graph Laplacian, conductance `h_G`, and the two-sided
    inequality `h_G² / 2 ≤ λ₂ ≤ 2 h_G`.
  - **Jake Topping, Francesco Di Giovanni, Benjamin Paul Chamberlain, Xiaowen Dong, and Michael M.
    Bronstein (ICLR 2022)**, *"Understanding Over-Squashing and Bottlenecks on Graphs via
    Curvature"* — connects graph bottlenecks/low conductance to GNN over-squashing vs. expander
    oversmoothing.
  - **Jakob Hansen and Robert Ghrist (2019)**, *"Toward a Spectral Theory of Cellular Sheaves"*,
    *Journal of Applied and Computational Topology* 3, pp. 315–358 — cellular sheaf coboundary `δ₀`,
    sheaf Laplacian `L_F = δ₀^* δ₀`, harmonic 0-cochains `H⁰ = ker L_F`, and heat-equation sheaf
    diffusion.
  - **Cristian Bodnar, Francesco Di Giovanni, Benjamin Paul Chamberlain, Pietro Liò, and Michael M.
    Bronstein (NeurIPS 2022)**, *"Neural Sheaf Diffusion: A Topological Perspective on Heterophily
    and Oversmoothing in GNNs"* — discrete sheaf diffusion dynamics and convergence to `H⁰`.

## Scope & Non-Claims

- The discrete Cheeger and oversmoothing results apply to finite connected undirected/bidirected
  weighted graphs with nonnegative edge weights and strictly positive vertex degrees. They prove
  the algebraic two-sided Cheeger bracket `h_G² / 2 ≤ λ₂ ≤ 2 h_G` and linear heat/sheaf-diffusion
  decay rates; they do not analyze nonlinear message-passing GNN layers with learned activations or
  time-varying attention weights.
- The cellular sheaf spectral theory applies to finite graphs with finite-dimensional real
  Euclidean stalks and fixed linear restriction maps (`δ₀`). Optimal step-size and contraction
  rates hold for constant-step linear gradient/diffusion iterations; they do not model nonlinear
  activations, time-varying learned restriction maps during training, or infinite graphs.
-/

set_option autoImplicit false

namespace StandaloneProofs.DiscreteHodgeAndTransport.GraphCheegerExpansionAndSpectralOversmoothing

open scoped BigOperators
open Finset Filter

/-! ## Section 1: Inlined Graph, Square 4-Cycle & Linear-Restriction Cellular Sheaf Primitives -/

section GraphAndSheafPrimitives

/-- A directed multigraph with vertex type `V`, edge type `E`, and incidence maps `src`, `tgt`. -/
structure DirGraph (V E : Type*) where
  src : E → V
  tgt : E → V

/-- Discrete 0-to-1 coboundary (graph gradient): `(d₀ φ)(e) = φ(tgt e) - φ(src e)`. -/
def d0 {V E : Type*} (G : DirGraph V E) (φ : V → ℝ) (e : E) : ℝ :=
  φ (G.tgt e) - φ (G.src e)

/-- Weighted inner product on 1-cochains: `⟨ω, η⟩_W = ∑ e, W e * ω e * η e`. -/
def inner1 {E : Type*} [Fintype E] (W : E → ℝ) (ω η : E → ℝ) : ℝ :=
  ∑ e : E, W e * ω e * η e

/-- Weighted `L²` Dirichlet energy of a 1-cochain: `‖ω‖_W² = ⟨ω, ω⟩_W`. -/
def energy {E : Type*} [Fintype E] (W : E → ℝ) (ω : E → ℝ) : ℝ :=
  inner1 W ω ω

/-- Weighted divergence (adjoint `d₀*` of coboundary `d₀`) at vertex `v`. -/
def wdiv {V E : Type*} [DecidableEq V] [Fintype E]
    (G : DirGraph V E) (W : E → ℝ) (η : E → ℝ) (v : V) : ℝ :=
  (∑ e : E, if G.tgt e = v then W e * η e else 0) -
    (∑ e : E, if G.src e = v then W e * η e else 0)

/-- A 1-cochain `h` is weighted harmonic (co-closed / divergence-free) when `wdiv G W h = 0`. -/
def IsHarmonic {V E : Type*} [DecidableEq V] [Fintype E]
    (G : DirGraph V E) (W : E → ℝ) (h : E → ℝ) : Prop :=
  wdiv G W h = 0

theorem energy_eq_sum_sq {E : Type*} [Fintype E] (W ω : E → ℝ) :
    energy W ω = ∑ e : E, W e * (ω e) ^ 2 :=
  Finset.sum_congr rfl fun _ _ => by ring

theorem inner1_d0_eq_sum_wdiv {V E : Type*} [DecidableEq V] [Fintype V] [Fintype E]
    (G : DirGraph V E) (W : E → ℝ) (φ : V → ℝ) (η : E → ℝ) :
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

theorem inner_exact_harmonic_zero {V E : Type*} [DecidableEq V] [Fintype V] [Fintype E]
    (G : DirGraph V E) (W : E → ℝ) (φ : V → ℝ) {h : E → ℝ} (hh : IsHarmonic G W h) :
    inner1 W (d0 G φ) h = 0 := by
  rw [inner1_d0_eq_sum_wdiv, hh]; simp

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

/-- Alternating 1-cochain on the `2 × 2` square 4-cycle induced by a four-corner field `h`. -/
def squareCochain (h : Fin 2 → Fin 2 → ℝ) : Fin 4 → ℝ
  | ⟨0, _⟩ => h 0 0
  | ⟨1, _⟩ => -h 0 1
  | ⟨2, _⟩ => h 1 1
  | ⟨3, _⟩ => -h 1 0

/-- Explicit constant-per-edge harmonic part of `squareCochain h` on the 4-cycle. -/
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
  · funext e
    fin_cases e <;> simp only [squareCochain, d0, squareGraph, φ, harm, Pi.add_apply, ρ] <;> ring
  · funext v
    rcases v with ⟨i, j⟩
    fin_cases i <;> fin_cases j <;> simp [wdiv, squareGraph, harm, Fin.sum_univ_four]
  · rw [energy_eq_sum_sq, Fin.sum_univ_four]
    simp only [harm, ρ, one_mul]; ring

/-- A finite-dimensional real linear-restriction cellular sheaf on a directed graph `G`. -/
structure CellularSheaf {V E : Type*} (G : DirGraph V E) where
  vDim : V → ℕ
  eDim : E → ℕ
  resSrc : ∀ e : E, (Fin (vDim (G.src e)) → ℝ) →ₗ[ℝ] (Fin (eDim e) → ℝ)
  resTgt : ∀ e : E, (Fin (vDim (G.tgt e)) → ℝ) →ₗ[ℝ] (Fin (eDim e) → ℝ)

section CellularSheafCore

variable {V E : Type*} {G : DirGraph V E}

/-- Total vertex-stalk 0-cochain Hilbert space `C⁰(G; F) = ⨁_v ℝ^{vDim v}`. -/
abbrev C0 (F : CellularSheaf G) := EuclideanSpace ℝ (Σ v : V, Fin (F.vDim v))

/-- Total edge-stalk 1-cochain Hilbert space `C¹(G; F) = ⨁_e ℝ^{eDim e}`. -/
abbrev C1 (F : CellularSheaf G) := EuclideanSpace ℝ (Σ e : E, Fin (F.eDim e))

/-- Extract the local vertex stalk vector of a 0-cochain `φ` at vertex `v`. -/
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
    rw [hadd_t, hadd_s, map_add, map_add]; simp only [Pi.add_apply]; ring
  map_smul' c φ := by
    ext ⟨e, i⟩
    have hsmul_t : stalkAt F (c • φ) (G.tgt e) = c • stalkAt F φ (G.tgt e) := rfl
    have hsmul_s : stalkAt F (c • φ) (G.src e) = c • stalkAt F φ (G.src e) := rfl
    change F.resTgt e (stalkAt F (c • φ) (G.tgt e)) i -
        F.resSrc e (stalkAt F (c • φ) (G.src e)) i =
      c * (F.resTgt e (stalkAt F φ (G.tgt e)) i - F.resSrc e (stalkAt F φ (G.src e)) i)
    rw [hsmul_t, hsmul_s, map_smul, map_smul]; simp only [Pi.smul_apply, smul_eq_mul]; ring

/-- Global sections `H⁰(G; F) = ker δ₀`. -/
noncomputable def H0 (F : CellularSheaf G) : Submodule ℝ (C0 F) :=
  LinearMap.ker (δ0 F)

/-- First cohomology / gluing obstruction space `H¹(G; F) = C¹(G; F) ⧸ im δ₀`. -/
abbrev H1 (F : CellularSheaf G) := C1 F ⧸ LinearMap.range (δ0 F)

theorem mem_H0_iff_agree (F : CellularSheaf G) (φ : C0 F) :
    φ ∈ H0 F ↔ ∀ e : E, F.resTgt e (stalkAt F φ (G.tgt e)) = F.resSrc e (stalkAt F φ (G.src e)) := by
  rw [H0, LinearMap.mem_ker]
  constructor
  · intro h e; funext i
    have hi := congrArg (fun z : C1 F => z ⟨e, i⟩) h
    change F.resTgt e (stalkAt F φ (G.tgt e)) i - F.resSrc e (stalkAt F φ (G.src e)) i = 0 at hi
    linarith
  · intro h; ext ⟨e, i⟩
    change F.resTgt e (stalkAt F φ (G.tgt e)) i - F.resSrc e (stalkAt F φ (G.src e)) i = 0
    rw [h e, sub_self]

/-- Constant-stalk specialization (`ℝ` on every vertex & edge, identity restrictions). -/
abbrev constantSheaf (G : DirGraph V E) : CellularSheaf G where
  vDim _ := 1
  eDim _ := 1
  resSrc _ := LinearMap.id
  resTgt _ := LinearMap.id

theorem constantSheaf_δ0_eq_d0 (G : DirGraph V E) (φ : C0 (constantSheaf G)) (e : E) :
    δ0 (constantSheaf G) φ ⟨e, 0⟩ = d0 G (fun v => φ ⟨v, 0⟩) e :=
  rfl

variable [Fintype V] [Fintype E]

/-- Adjoint codifferential `δ₀ᵀ : C¹(G; F) →ₗ[ℝ] C⁰(G; F)`. -/
noncomputable def δ0Adjoint (F : CellularSheaf G) : C1 F →ₗ[ℝ] C0 F :=
  LinearMap.adjoint (δ0 F)

/-- Sheaf Laplacian `L_F = δ₀ᵀ ∘ δ₀ : C⁰(G; F) →ₗ[ℝ] C⁰(G; F)`. -/
noncomputable def sheafLaplacian (F : CellularSheaf G) : C0 F →ₗ[ℝ] C0 F :=
  (δ0Adjoint F).comp (δ0 F)

/-- Harmonic 1-cochains `Harmonic1 F = ker δ₀ᵀ` (orthogonal to all coboundaries). -/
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
    intro φ; unfold δ0Adjoint
    rw [inner_zero_right, LinearMap.adjoint_inner_right]
    exact hortho (δ0 F φ) ⟨φ, rfl⟩

theorem inner_sheafLaplacian (F : CellularSheaf G) (φ ψ : C0 F) :
    inner ℝ φ (sheafLaplacian F ψ) = inner ℝ (δ0 F φ) (δ0 F ψ) := by
  change inner ℝ φ (LinearMap.adjoint (δ0 F) (δ0 F ψ)) = inner ℝ (δ0 F φ) (δ0 F ψ)
  exact LinearMap.adjoint_inner_right (δ0 F) φ (δ0 F ψ)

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
      rw [hL, inner_zero_right] at hpsd; exact hpsd.symm
    exact norm_eq_zero.mp (sq_eq_zero_iff.mp h0)
  · intro hδ; simp [sheafLaplacian, hδ]

theorem sheaf_hodge_decomposition (F : CellularSheaf G) (ω : C1 F) :
    ∃ (φ : C0 F) (h : C1 F),
      ω = δ0 F φ + h ∧
      h ∈ Harmonic1 F ∧
      inner ℝ (δ0 F φ) h = 0 ∧
      ‖ω‖ ^ 2 = ‖δ0 F φ‖ ^ 2 + ‖h‖ ^ 2 := by
  let K : Submodule ℝ (C1 F) := LinearMap.range (δ0 F)
  have hmem : ω ∈ K ⊔ Kᗮ := by rw [K.sup_orthogonal_of_hasOrthogonalProjection]; trivial
  rcases Submodule.mem_sup.mp hmem with ⟨p, hp, h, hh, hadd⟩
  rcases hp with ⟨φ, rfl⟩
  have hharm : h ∈ Harmonic1 F := by rw [harmonic1_eq_range_ortho]; exact hh
  have hortho : inner ℝ (δ0 F φ) h = 0 :=
    (Submodule.mem_orthogonal K h).mp hh (δ0 F φ) ⟨φ, rfl⟩
  refine ⟨φ, h, hadd.symm, hharm, hortho, ?_⟩
  rw [← hadd, norm_add_sq_real, hortho]; ring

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

end CellularSheafCore

end GraphAndSheafPrimitives

/-! ## Section 2: Weighted Graph Core & Easy Half of Discrete Cheeger (`λ₂ ≤ 2 h_G`) -/

section WeightedGraphCore

variable {V E : Type*} [Fintype V] [DecidableEq V] [Fintype E]

/-- Weighted vertex degree on a `DirGraph V E`: each edge `e` contributes `W e` to both `src e`
and `tgt e`. -/
def deg (G : DirGraph V E) (W : E → ℝ) (v : V) : ℝ :=
  ∑ e : E, ((if G.src e = v then W e else 0) + (if G.tgt e = v then W e else 0))

/-- Weighted volume of a vertex subset `S`: `vol(S) = ∑_{v ∈ S} deg(v)`. -/
def vol (G : DirGraph V E) (W : E → ℝ) (S : Finset V) : ℝ :=
  ∑ v ∈ S, deg G W v

/-- Total weighted cut crossing between `S` and `Sᶜ`. -/
def cut (G : DirGraph V E) (W : E → ℝ) (S : Finset V) : ℝ :=
  ∑ e : E, if (G.src e ∈ S ∧ G.tgt e ∉ S) ∨ (G.tgt e ∈ S ∧ G.src e ∉ S) then W e else 0

/-- Conductance (Cheeger ratio) `φ(S) = cut(S) / min(vol(S), vol(Sᶜ))`. -/
noncomputable def conductance (G : DirGraph V E) (W : E → ℝ) (S : Finset V) : ℝ :=
  cut G W S / min (vol G W S) (vol G W Sᶜ)

/-- Finite set of nontrivial cuts `0 < vol(S) < vol(V)`. -/
noncomputable def nontrivialCuts (G : DirGraph V E) (W : E → ℝ) : Finset (Finset V) :=
  by
    classical
    exact Finset.univ.filter (fun S : Finset V => 0 < vol G W S ∧ vol G W S < vol G W Finset.univ)

/-- Discrete Cheeger constant (graph conductance) `h_G = min_{0 < vol(S) < vol(V)} φ(S)`. -/
noncomputable def cheegerConst (G : DirGraph V E) (W : E → ℝ)
    (hne : (nontrivialCuts G W).Nonempty) : ℝ :=
  (nontrivialCuts G W).inf' hne (conductance G W)

/-- Weighted graph Dirichlet energy `E(f) = ∑_e W_e (f(tgt e) - f(src e))²`. -/
def dirichletEnergy (G : DirGraph V E) (W : E → ℝ) (f : V → ℝ) : ℝ :=
  ∑ e : E, W e * (f (G.tgt e) - f (G.src e)) ^ 2

/-- Degree-weighted `L²` norm squared `‖f‖²_deg = ∑_v deg(v) f(v)²`. -/
def degNormSq (G : DirGraph V E) (W : E → ℝ) (f : V → ℝ) : ℝ :=
  ∑ v : V, deg G W v * (f v) ^ 2

/-- Degree-weighted inner product `⟨f, g⟩_deg = ∑_v deg(v) f(v) g(v)`. -/
def degInner (G : DirGraph V E) (W : E → ℝ) (f g : V → ℝ) : ℝ :=
  ∑ v : V, deg G W v * f v * g v

/-- Normalized graph Laplacian Rayleigh quotient `R(f) = E(f) / ‖f‖²_deg`. -/
noncomputable def rayleigh (G : DirGraph V E) (W : E → ℝ) (f : V → ℝ) : ℝ :=
  dirichletEnergy G W f / degNormSq G W f

omit [Fintype V] in
theorem deg_nonneg (G : DirGraph V E) {W : E → ℝ} (hW : ∀ e, 0 ≤ W e) (v : V) :
    0 ≤ deg G W v :=
  Finset.sum_nonneg fun e _ => add_nonneg (by split_ifs <;> [exact hW e; exact le_rfl])
    (by split_ifs <;> [exact hW e; exact le_rfl])

omit [Fintype V] in
theorem vol_nonneg (G : DirGraph V E) {W : E → ℝ} (hW : ∀ e, 0 ≤ W e) (S : Finset V) :
    0 ≤ vol G W S :=
  Finset.sum_nonneg fun v _ => deg_nonneg G hW v

omit [Fintype V] in
theorem vol_mono (G : DirGraph V E) {W : E → ℝ} (hW : ∀ e, 0 ≤ W e) {S T : Finset V}
    (hsub : S ⊆ T) : vol G W S ≤ vol G W T :=
  Finset.sum_le_sum_of_subset_of_nonneg hsub fun v _ _ => deg_nonneg G hW v

omit [Fintype V] in
theorem cut_nonneg (G : DirGraph V E) {W : E → ℝ} (hW : ∀ e, 0 ≤ W e) (S : Finset V) :
    0 ≤ cut G W S :=
  Finset.sum_nonneg fun e _ => by split_ifs <;> [exact hW e; exact le_rfl]

omit [Fintype V] [DecidableEq V] in
theorem dirichletEnergy_nonneg (G : DirGraph V E) {W : E → ℝ} (hW : ∀ e, 0 ≤ W e) (f : V → ℝ) :
    0 ≤ dirichletEnergy G W f :=
  Finset.sum_nonneg fun e _ => mul_nonneg (hW e) (sq_nonneg _)

theorem degNormSq_nonneg (G : DirGraph V E) {W : E → ℝ} (hW : ∀ e, 0 ≤ W e) (f : V → ℝ) :
    0 ≤ degNormSq G W f :=
  Finset.sum_nonneg fun v _ => mul_nonneg (deg_nonneg G hW v) (sq_nonneg _)

/-- **Degree–Edge Incidence Summation Identity:**
`∑_v deg(v) h(v) = ∑_e W_e (h(src e) + h(tgt e))`. -/
theorem sum_deg_mul_eq_sum_edges (G : DirGraph V E) (W : E → ℝ) (h : V → ℝ) :
    (∑ v : V, deg G W v * h v) = ∑ e : E, W e * (h (G.src e) + h (G.tgt e)) := by
  unfold deg; simp_rw [Finset.sum_mul]; rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun e _ => ?_
  simp only [add_mul, Finset.sum_add_distrib, ite_mul, zero_mul, Finset.sum_ite_eq,
    Finset.mem_univ, ↓reduceIte]; ring

/-- Weighted handshaking identity: `vol(V) = 2 ∑_e W_e`. -/
theorem handshaking (G : DirGraph V E) (W : E → ℝ) :
    vol G W Finset.univ = 2 * ∑ e : E, W e := by
  have h := sum_deg_mul_eq_sum_edges G W (fun _ => 1)
  unfold vol; simp only [mul_one] at h
  rw [h, Finset.mul_sum]; exact Finset.sum_congr rfl fun e _ => by ring

/-- Partition of total volume: `vol(S) + vol(Sᶜ) = vol(V)`. -/
theorem vol_add_vol_compl (G : DirGraph V E) (W : E → ℝ) (S : Finset V) :
    vol G W S + vol G W Sᶜ = vol G W Finset.univ :=
  Finset.sum_add_sum_compl S (deg G W)

/-- Cut symmetry: `cut(Sᶜ) = cut(S)`. -/
theorem cut_compl (G : DirGraph V E) (W : E → ℝ) (S : Finset V) :
    cut G W Sᶜ = cut G W S :=
  Finset.sum_congr rfl fun e _ => by
    have hiff : ((G.src e ∈ Sᶜ ∧ G.tgt e ∉ Sᶜ) ∨ (G.tgt e ∈ Sᶜ ∧ G.src e ∉ Sᶜ)) ↔
        ((G.src e ∈ S ∧ G.tgt e ∉ S) ∨ (G.tgt e ∈ S ∧ G.src e ∉ S)) := by
      simp only [Finset.mem_compl, not_not]; tauto
    simp only [hiff]

/-- Conductance symmetry: `φ(Sᶜ) = φ(S)`. -/
theorem conductance_compl (G : DirGraph V E) (W : E → ℝ) (S : Finset V) :
    conductance G W Sᶜ = conductance G W S := by
  unfold conductance; rw [cut_compl, compl_compl, min_comm]

omit [Fintype V] in
/-- Every edge crossing `S` contributes its weight to `vol(S)`, hence `cut(S) ≤ vol(S)`. -/
theorem cut_le_vol (G : DirGraph V E) {W : E → ℝ} (hW : ∀ e, 0 ≤ W e) (S : Finset V) :
    cut G W S ≤ vol G W S := by
  have hvol : vol G W S =
      ∑ e : E, ((if G.src e ∈ S then W e else 0) + (if G.tgt e ∈ S then W e else 0)) := by
    unfold vol deg; rw [Finset.sum_comm]
    exact Finset.sum_congr rfl fun e _ => by rw [Finset.sum_add_distrib, Finset.sum_ite_eq, Finset.sum_ite_eq]
  rw [hvol]
  exact Finset.sum_le_sum fun e _ => by
    by_cases hs : G.src e ∈ S <;> by_cases ht : G.tgt e ∈ S <;> simp [hs, ht, hW e]

theorem conductance_nonneg (G : DirGraph V E) {W : E → ℝ} (hW : ∀ e, 0 ≤ W e) (S : Finset V) :
    0 ≤ conductance G W S :=
  div_nonneg (cut_nonneg G hW S) (le_min (vol_nonneg G hW S) (vol_nonneg G hW Sᶜ))

theorem conductance_le_one (G : DirGraph V E) {W : E → ℝ} (hW : ∀ e, 0 ≤ W e) (S : Finset V)
    (hmin : 0 < min (vol G W S) (vol G W Sᶜ)) :
    conductance G W S ≤ 1 := by
  unfold conductance; rw [div_le_one hmin]
  exact le_min (cut_le_vol G hW S) (cut_compl G W S ▸ cut_le_vol G hW Sᶜ)

theorem cheegerConst_nonneg (G : DirGraph V E) {W : E → ℝ} (hW : ∀ e, 0 ≤ W e)
    (hne : (nontrivialCuts G W).Nonempty) :
    0 ≤ cheegerConst G W hne :=
  Finset.le_inf'_iff _ _ |>.mpr fun S _ => conductance_nonneg G hW S

theorem cheegerConst_le_conductance (G : DirGraph V E) (W : E → ℝ)
    (hne : (nontrivialCuts G W).Nonempty) {S : Finset V}
    (hS1 : 0 < vol G W S) (hS2 : vol G W S < vol G W Finset.univ) :
    cheegerConst G W hne ≤ conductance G W S :=
  Finset.inf'_le (conductance G W) (Finset.mem_filter.mpr ⟨Finset.mem_univ S, hS1, hS2⟩)

theorem cheegerConst_le_one (G : DirGraph V E) {W : E → ℝ} (hW : ∀ e, 0 ≤ W e)
    (hne : (nontrivialCuts G W).Nonempty) :
    cheegerConst G W hne ≤ 1 := by
  obtain ⟨S, hS⟩ := hne
  have hSmem : 0 < vol G W S ∧ vol G W S < vol G W Finset.univ := (Finset.mem_filter.mp hS).2
  have hcompl : 0 < vol G W Sᶜ := by linarith [vol_add_vol_compl G W S]
  exact le_trans (Finset.inf'_le (conductance G W) hS)
    (conductance_le_one G hW S (lt_min hSmem.1 hcompl))

/-- Universal normalized-Laplacian upper bound `E(f) ≤ 2 ‖f‖²_deg` (so `λ_max ≤ 2`). -/
theorem dirichletEnergy_le_two_degNormSq (G : DirGraph V E) {W : E → ℝ} (hW : ∀ e, 0 ≤ W e)
    (f : V → ℝ) :
    dirichletEnergy G W f ≤ 2 * degNormSq G W f := by
  unfold dirichletEnergy degNormSq
  rw [sum_deg_mul_eq_sum_edges, Finset.mul_sum]
  exact Finset.sum_le_sum fun e _ => by
    have hsq : (f (G.tgt e) - f (G.src e)) ^ 2 ≤ 2 * ((f (G.src e)) ^ 2 + (f (G.tgt e)) ^ 2) := by
      nlinarith [sq_nonneg (f (G.tgt e) + f (G.src e))]
    have := mul_le_mul_of_nonneg_left hsq (hW e); linarith

end WeightedGraphCore

section CheegerEasyHalf

variable {V E : Type*} [Fintype V] [DecidableEq V] [Fintype E]

/-- Degree-orthogonalized two-value indicator function on a cut `S`:
`f_S(v) = vol(Sᶜ)` for `v ∈ S`, `f_S(v) = -vol(S)` for `v ∉ S`. -/
def cutTestFn (G : DirGraph V E) (W : E → ℝ) (S : Finset V) (v : V) : ℝ :=
  if v ∈ S then vol G W Sᶜ else -vol G W S

/-- Exact degree-orthogonality of `cutTestFn` to the constant vector `1`. -/
theorem cutTestFn_deg_ortho (G : DirGraph V E) (W : E → ℝ) (S : Finset V) :
    degInner G W (cutTestFn G W S) (fun _ => 1) = 0 := by
  unfold degInner cutTestFn
  rw [← Finset.sum_add_sum_compl S]
  have h1 : ∑ v ∈ S, deg G W v * (if v ∈ S then vol G W Sᶜ else -vol G W S) * 1 =
      vol G W S * vol G W Sᶜ := by
    unfold vol; rw [Finset.sum_mul]; exact Finset.sum_congr rfl fun v hv => by simp [hv]
  have h2 : ∑ v ∈ Sᶜ, deg G W v * (if v ∈ S then vol G W Sᶜ else -vol G W S) * 1 =
      -(vol G W Sᶜ * vol G W S) := by
    calc ∑ v ∈ Sᶜ, deg G W v * (if v ∈ S then vol G W Sᶜ else -vol G W S) * 1
        = ∑ v ∈ Sᶜ, -(deg G W v * vol G W S) :=
          Finset.sum_congr rfl fun v hv => by simp [Finset.mem_compl.mp hv]
      _ = -(vol G W Sᶜ * vol G W S) := by unfold vol; rw [Finset.sum_neg_distrib, Finset.sum_mul]
  rw [h1, h2]; ring

/-- Exact degree-weighted norm squared of `cutTestFn`:
`‖f_S‖²_deg = vol(S) * vol(Sᶜ) * vol(V)`. -/
theorem cutTestFn_degNormSq (G : DirGraph V E) (W : E → ℝ) (S : Finset V) :
    degNormSq G W (cutTestFn G W S) = vol G W S * vol G W Sᶜ * vol G W Finset.univ := by
  unfold degNormSq cutTestFn
  rw [← Finset.sum_add_sum_compl S]
  have h1 : ∑ v ∈ S, deg G W v * (if v ∈ S then vol G W Sᶜ else -vol G W S) ^ 2 =
      vol G W S * (vol G W Sᶜ) ^ 2 := by
    unfold vol; rw [Finset.sum_mul]; exact Finset.sum_congr rfl fun v hv => by simp [hv]
  have h2 : ∑ v ∈ Sᶜ, deg G W v * (if v ∈ S then vol G W Sᶜ else -vol G W S) ^ 2 =
      vol G W Sᶜ * (vol G W S) ^ 2 := by
    unfold vol; rw [Finset.sum_mul]
    exact Finset.sum_congr rfl fun v hv => by simp [Finset.mem_compl.mp hv]
  rw [h1, h2, ← vol_add_vol_compl G W S]; ring

/-- Exact Dirichlet energy of `cutTestFn`: `E(f_S) = cut(S) * vol(V)²`. -/
theorem cutTestFn_dirichletEnergy (G : DirGraph V E) (W : E → ℝ) (S : Finset V) :
    dirichletEnergy G W (cutTestFn G W S) = cut G W S * (vol G W Finset.univ) ^ 2 := by
  unfold dirichletEnergy cut cutTestFn
  rw [Finset.sum_mul]
  refine Finset.sum_congr rfl fun e _ => ?_
  have hsum := vol_add_vol_compl G W S
  by_cases hs : G.src e ∈ S <;> by_cases ht : G.tgt e ∈ S
  · simp [hs, ht]
  · simp only [hs, ht, not_false_eq_true, and_self, true_or, ↓reduceIte]; rw [← hsum]; ring
  · simp only [hs, ht, not_false_eq_true, and_self, or_true, ↓reduceIte]; rw [← hsum]; ring
  · simp [hs, ht]

/-- Exact Rayleigh quotient of `cutTestFn`:
`R(f_S) = cut(S) * (1 / vol(S) + 1 / vol(Sᶜ))`. -/
theorem cutTestFn_rayleigh_eq (G : DirGraph V E) (W : E → ℝ) (S : Finset V)
    (hS1 : 0 < vol G W S) (hS2 : 0 < vol G W Sᶜ) :
    rayleigh G W (cutTestFn G W S) = cut G W S * (1 / vol G W S + 1 / vol G W Sᶜ) := by
  unfold rayleigh
  rw [cutTestFn_dirichletEnergy, cutTestFn_degNormSq, ← vol_add_vol_compl G W S]
  field_simp [hS1.ne', hS2.ne', (by linarith : vol G W S + vol G W Sᶜ ≠ 0)]; ring

/-- **Easy Half of Discrete Cheeger (Cut Level):**
For every nontrivial cut `S`, `R(f_S) ≤ 2 * φ(S)`. -/
theorem cutTestFn_rayleigh_le_two_conductance (G : DirGraph V E) {W : E → ℝ} (hW : ∀ e, 0 ≤ W e)
    (S : Finset V) (hS1 : 0 < vol G W S) (hS2 : 0 < vol G W Sᶜ) :
    rayleigh G W (cutTestFn G W S) ≤ 2 * conductance G W S := by
  rw [cutTestFn_rayleigh_eq G W S hS1 hS2]; unfold conductance
  have hmin : 0 < min (vol G W S) (vol G W Sᶜ) := lt_min hS1 hS2
  have hsum : 1 / vol G W S + 1 / vol G W Sᶜ ≤ 2 / min (vol G W S) (vol G W Sᶜ) :=
    calc 1 / vol G W S + 1 / vol G W Sᶜ
        ≤ 1 / min (vol G W S) (vol G W Sᶜ) + 1 / min (vol G W S) (vol G W Sᶜ) :=
          add_le_add (one_div_le_one_div_of_le hmin (min_le_left _ _))
            (one_div_le_one_div_of_le hmin (min_le_right _ _))
      _ = 2 / min (vol G W S) (vol G W Sᶜ) := by ring
  calc cut G W S * (1 / vol G W S + 1 / vol G W Sᶜ)
      ≤ cut G W S * (2 / min (vol G W S) (vol G W Sᶜ)) := mul_le_mul_of_nonneg_left hsum (cut_nonneg G hW S)
    _ = 2 * (cut G W S / min (vol G W S) (vol G W Sᶜ)) := by ring

/-- **Easy Half of Discrete Cheeger (`λ₂ ≤ 2 h_G`):**
Any lower bound `lam2` on the normalized Rayleigh quotient over `f ⊥_deg 1` satisfies
`lam2 ≤ 2 * cheegerConst G W hne`. -/
theorem cheeger_upper_bound (G : DirGraph V E) {W : E → ℝ} (hW : ∀ e, 0 ≤ W e)
    (hne : (nontrivialCuts G W).Nonempty) {lam2 : ℝ}
    (hspec : ∀ f : V → ℝ, degInner G W f (fun _ => 1) = 0 →
      lam2 * degNormSq G W f ≤ dirichletEnergy G W f) :
    lam2 ≤ 2 * cheegerConst G W hne := by
  obtain ⟨S, hS_mem, hS_eq⟩ := Finset.exists_mem_eq_inf' hne (conductance G W)
  have hS_vol : 0 < vol G W S ∧ vol G W S < vol G W Finset.univ := (Finset.mem_filter.mp hS_mem).2
  have hS_compl : 0 < vol G W Sᶜ := by linarith [vol_add_vol_compl G W S]
  have hnorm_pos : 0 < degNormSq G W (cutTestFn G W S) := by
    rw [cutTestFn_degNormSq]; exact mul_pos (mul_pos hS_vol.1 hS_compl) (lt_trans hS_vol.1 hS_vol.2)
  have hle_ray : lam2 ≤ rayleigh G W (cutTestFn G W S) :=
    (le_div_iff₀ hnorm_pos).mpr (hspec _ (cutTestFn_deg_ortho G W S))
  rw [show cheegerConst G W hne = conductance G W S from hS_eq]
  exact le_trans hle_ray (cutTestFn_rayleigh_le_two_conductance G hW S hS_vol.1 hS_compl)

end CheegerEasyHalf

/-! ## Section 3: Hard Half of Discrete Cheeger (`h_G² / 2 ≤ λ₂`) & Two-Sided Theorem -/

section CheegerHardHalf

variable {V E : Type*} [Fintype V] [DecidableEq V] [Fintype E]

/-- **Existence of a Volume-Weighted Median:**
Whenever `vol(V) > 0`, for any `f : V → ℝ` there exists `m : ℝ` such that both
`vol {v | m < f v} ≤ vol(V) / 2` and `vol {v | f v < m} ≤ vol(V) / 2`. -/
theorem exists_vol_median (G : DirGraph V E) {W : E → ℝ} (hW : ∀ e, 0 ≤ W e)
    (htot : 0 < vol G W Finset.univ) (f : V → ℝ) :
    ∃ m : ℝ,
      vol G W (Finset.univ.filter fun v => m < f v) ≤ vol G W Finset.univ / 2 ∧
      vol G W (Finset.univ.filter fun v => f v < m) ≤ vol G W Finset.univ / 2 := by
  classical
  have hneV : (Finset.univ : Finset V).Nonempty := by
    by_contra hempty
    rw [Finset.not_nonempty_iff_eq_empty] at hempty
    unfold vol at htot; rw [hempty, Finset.sum_empty] at htot; exact lt_irrefl 0 htot
  let vals : Finset ℝ := Finset.univ.image f
  let C : Finset ℝ := vals.filter fun c =>
    vol G W Finset.univ / 2 ≤ vol G W (Finset.univ.filter fun v => f v ≤ c)
  have hC_ne : C.Nonempty := by
    obtain ⟨v0, _, hv0⟩ := Finset.exists_mem_eq_sup' hneV f
    refine ⟨Finset.univ.sup' hneV f, Finset.mem_filter.mpr
      ⟨Finset.mem_image.mpr ⟨v0, Finset.mem_univ v0, hv0.symm⟩, ?_⟩⟩
    rw [show Finset.univ.filter (fun v => f v ≤ Finset.univ.sup' hneV f) = Finset.univ by
      ext v; simp only [Finset.mem_filter, Finset.mem_univ, true_and, iff_true]
      exact Finset.le_sup' f (Finset.mem_univ v)]
    linarith
  let m : ℝ := C.min' hC_ne
  have hm_ge : vol G W Finset.univ / 2 ≤ vol G W (Finset.univ.filter fun v => f v ≤ m) :=
    (Finset.mem_filter.mp (Finset.min'_mem C hC_ne)).2
  refine ⟨m, ?_, ?_⟩
  · rw [show (Finset.univ.filter fun v => m < f v) = (Finset.univ.filter fun v => f v ≤ m)ᶜ by
      ext v; simp [not_le]]
    linarith [vol_add_vol_compl G W (Finset.univ.filter fun v => f v ≤ m)]
  · set L : Finset V := Finset.univ.filter fun v => f v < m
    by_cases hL : L.Nonempty
    · set cprev : ℝ := L.sup' hL f
      obtain ⟨v1, hv1_mem, hv1_eq⟩ := Finset.exists_mem_eq_sup' hL f
      have hcprev_lt : cprev < m := by
        dsimp only [cprev]; rw [hv1_eq]; exact (Finset.mem_filter.mp hv1_mem).2
      have hvol_lt : vol G W (Finset.univ.filter fun v => f v ≤ cprev) < vol G W Finset.univ / 2 := by
        by_contra hge
        exact not_le_of_gt hcprev_lt <| Finset.min'_le C cprev <|
          Finset.mem_filter.mpr ⟨Finset.mem_image.mpr ⟨v1, Finset.mem_univ v1, hv1_eq.symm⟩, not_lt.mp hge⟩
      exact le_trans (vol_mono G hW fun v hv => Finset.mem_filter.mpr ⟨Finset.mem_univ v, Finset.le_sup' f hv⟩)
        hvol_lt.le
    · have hvol0 : vol G W L = 0 := by rw [Finset.not_nonempty_iff_eq_empty.mp hL]; simp [vol]
      linarith

/-- Splitting `h` into `g_+ = max(h, 0)` and `g_- = max(-h, 0)` preserves `‖h‖²_deg` and
super-additively splits Dirichlet energy: `E(g_+) + E(g_-) ≤ E(h)`. -/
theorem dirichletEnergy_split_pos_neg (G : DirGraph V E) {W : E → ℝ} (hW : ∀ e, 0 ≤ W e)
    (h : V → ℝ) :
    let gp : V → ℝ := fun v => max (h v) 0
    let gm : V → ℝ := fun v => max (-h v) 0
    degNormSq G W h = degNormSq G W gp + degNormSq G W gm ∧
    dirichletEnergy G W gp + dirichletEnergy G W gm ≤ dirichletEnergy G W h := by
  intro gp gm
  constructor
  · unfold degNormSq; rw [← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun v _ => ?_
    dsimp only [gp, gm]
    rcases le_total 0 (h v) with hv | hv
    · rw [max_eq_left hv, max_eq_right (by linarith)]; ring
    · rw [max_eq_right hv, max_eq_left (by linarith)]; ring
  · unfold dirichletEnergy; rw [← Finset.sum_add_distrib]
    refine Finset.sum_le_sum fun e _ => ?_
    have hpt : ∀ a b : ℝ, (max a 0 - max b 0) ^ 2 + (max (-a) 0 - max (-b) 0) ^ 2 ≤ (a - b) ^ 2 := by
      intro a b
      rcases le_total 0 a with ha | ha <;> rcases le_total 0 b with hb | hb
      · rw [max_eq_left ha, max_eq_left hb, max_eq_right (by linarith), max_eq_right (by linarith)]; ring_nf; exact le_rfl
      · rw [max_eq_left ha, max_eq_right hb, max_eq_right (by linarith), max_eq_left (by linarith)]; nlinarith
      · rw [max_eq_right ha, max_eq_left hb, max_eq_left (by linarith), max_eq_right (by linarith)]; nlinarith
      · rw [max_eq_right ha, max_eq_right hb, max_eq_left (by linarith), max_eq_left (by linarith)]; ring_nf; exact le_rfl
    have := mul_le_mul_of_nonneg_left (hpt (h (G.tgt e)) (h (G.src e))) (hW e)
    dsimp only [gp, gm]; linarith

/-- **Key Cauchy–Schwarz Step for Cheeger's Inequality:**
For any nonnegative `g : V → ℝ`,
`(∑_e W_e |g(tgt e)² - g(src e)²|)² ≤ 2 * degNormSq(g) * dirichletEnergy(g)`. -/
theorem coarea_cauchy_schwarz (G : DirGraph V E) {W : E → ℝ} (hW : ∀ e, 0 ≤ W e)
    {g : V → ℝ} (hg : ∀ v, 0 ≤ g v) :
    (∑ e : E, W e * |(g (G.tgt e)) ^ 2 - (g (G.src e)) ^ 2|) ^ 2 ≤
      2 * degNormSq G W g * dirichletEnergy G W g := by
  let a : E → ℝ := fun e => Real.sqrt (W e) * |g (G.tgt e) - g (G.src e)|
  let b : E → ℝ := fun e => Real.sqrt (W e) * (g (G.tgt e) + g (G.src e))
  have hprod : ∀ e : E, W e * |(g (G.tgt e)) ^ 2 - (g (G.src e)) ^ 2| = a e * b e := fun e => by
    dsimp only [a, b]
    rw [show (g (G.tgt e)) ^ 2 - (g (G.src e)) ^ 2 = (g (G.tgt e) - g (G.src e)) * (g (G.tgt e) + g (G.src e)) by ring,
      abs_mul, abs_of_nonneg (add_nonneg (hg _) (hg _))]
    conv_lhs => rw [← Real.mul_self_sqrt (hW e)]
    ring
  have ha_sq : (∑ e : E, (a e) ^ 2) = dirichletEnergy G W g :=
    Finset.sum_congr rfl fun e _ => by dsimp only [a]; rw [mul_pow, Real.sq_sqrt (hW e), sq_abs]
  have hb_sq : (∑ e : E, (b e) ^ 2) ≤ 2 * degNormSq G W g := by
    unfold degNormSq; rw [sum_deg_mul_eq_sum_edges, Finset.mul_sum]
    refine Finset.sum_le_sum fun e _ => ?_
    dsimp only [b]; rw [mul_pow, Real.sq_sqrt (hW e)]
    have := mul_le_mul_of_nonneg_left
      (show (g (G.tgt e) + g (G.src e)) ^ 2 ≤ 2 * ((g (G.src e)) ^ 2 + (g (G.tgt e)) ^ 2) by
        nlinarith [sq_nonneg (g (G.tgt e) - g (G.src e))]) (hW e)
    linarith
  simp_rw [hprod]
  calc (∑ e : E, a e * b e) ^ 2
      ≤ (∑ e : E, (a e) ^ 2) * (∑ e : E, (b e) ^ 2) := Finset.sum_mul_sq_le_sq_mul_sq _ a b
    _ = dirichletEnergy G W g * (∑ e : E, (b e) ^ 2) := by rw [ha_sq]
    _ ≤ dirichletEnergy G W g * (2 * degNormSq G W g) :=
        mul_le_mul_of_nonneg_left hb_sq (dirichletEnergy_nonneg G hW g)
    _ = 2 * degNormSq G W g * dirichletEnergy G W g := by ring

/-- Threshold-sweep sum of any set functional `F : Finset V → ℝ` over superlevel sets. -/
noncomputable def thresholdSum (F : Finset V → ℝ) (q : V → ℝ) : List ℝ → ℝ
  | [] => 0
  | [_] => 0
  | t₀ :: t₁ :: rest =>
      by
        classical
        exact (t₁ - t₀) * F (Finset.univ.filter fun v => t₁ ≤ q v) + thresholdSum F q (t₁ :: rest)

/-- Pointwise vertex indicator threshold-sweep sum. -/
noncomputable def thresholdSumPt (x : ℝ) : List ℝ → ℝ
  | [] => 0
  | [_] => 0
  | t₀ :: t₁ :: rest =>
      (t₁ - t₀) * (if t₁ ≤ x then (1 : ℝ) else 0) + thresholdSumPt x (t₁ :: rest)

/-- Pointwise edge-crossing indicator threshold-sweep sum. -/
noncomputable def thresholdSumCross (a b : ℝ) : List ℝ → ℝ
  | [] => 0
  | [_] => 0
  | t₀ :: t₁ :: rest =>
      (t₁ - t₀) * (if (t₁ ≤ a ∧ ¬ t₁ ≤ b) ∨ (t₁ ≤ b ∧ ¬ t₁ ≤ a) then (1 : ℝ) else 0) +
        thresholdSumCross a b (t₁ :: rest)

private theorem thresholdSumPt_eq_zero_of_le (x : ℝ) :
    ∀ (t₀ : ℝ) (ts : List ℝ), (t₀ :: ts).Pairwise (· < ·) → x ≤ t₀ →
      thresholdSumPt x (t₀ :: ts) = 0 := by
  intro t₀ ts
  induction ts generalizing t₀ with
  | nil => intro _ _; rfl
  | cons t₁ rest ih =>
    intro hpair hle
    have ht01 : t₀ < t₁ := (List.pairwise_cons.mp hpair).1 t₁ (by simp)
    unfold thresholdSumPt
    rw [if_neg (not_le.mpr (lt_of_le_of_lt hle ht01)), mul_zero, zero_add]
    exact ih t₁ (List.pairwise_cons.mp hpair).2 (le_trans hle ht01.le)

private theorem thresholdSumPt_eq_sub_of_mem (x : ℝ) :
    ∀ (t₀ : ℝ) (ts : List ℝ), (t₀ :: ts).Pairwise (· < ·) → x ∈ t₀ :: ts →
      thresholdSumPt x (t₀ :: ts) = x - t₀ := by
  intro t₀ ts
  induction ts generalizing t₀ with
  | nil => intro _ hmem; rw [List.mem_singleton.mp hmem]; simp [thresholdSumPt]
  | cons t₁ rest ih =>
    intro hpair hmem
    have ht01 : t₀ < t₁ := (List.pairwise_cons.mp hpair).1 t₁ (by simp)
    have hrest := (List.pairwise_cons.mp hpair).2
    rcases List.mem_cons.mp hmem with rfl | hmem_tail
    · unfold thresholdSumPt
      rw [if_neg (not_le.mpr ht01), mul_zero, zero_add, thresholdSumPt_eq_zero_of_le x t₁ rest hrest ht01.le]; ring
    · have ht1_le : t₁ ≤ x := by
        rcases List.mem_cons.mp hmem_tail with rfl | hrest_mem
        · exact le_rfl
        · exact ((List.pairwise_cons.mp hrest).1 x hrest_mem).le
      unfold thresholdSumPt; rw [if_pos ht1_le, mul_one, ih t₁ hrest hmem_tail]; ring

private theorem thresholdSumCross_eq_sub_of_le {a b : ℝ} (hab : a ≤ b) :
    ∀ ts : List ℝ, thresholdSumCross a b ts = thresholdSumPt b ts - thresholdSumPt a ts
  | [] => by simp [thresholdSumCross, thresholdSumPt]
  | [_] => by simp [thresholdSumCross, thresholdSumPt]
  | t₀ :: t₁ :: rest => by
    unfold thresholdSumCross thresholdSumPt
    rw [thresholdSumCross_eq_sub_of_le hab (t₁ :: rest)]
    by_cases ha : t₁ ≤ a
    · simp [ha, le_trans ha hab]
    · by_cases hb : t₁ ≤ b
      · simp [ha, hb]; ring
      · simp [ha, hb]

private theorem thresholdSumCross_comm (a b : ℝ) :
    ∀ ts : List ℝ, thresholdSumCross a b ts = thresholdSumCross b a ts
  | [] => rfl
  | [_] => rfl
  | t₀ :: t₁ :: rest => by
    unfold thresholdSumCross; rw [thresholdSumCross_comm a b (t₁ :: rest)]
    have hiff : ((t₁ ≤ a ∧ ¬ t₁ ≤ b) ∨ (t₁ ≤ b ∧ ¬ t₁ ≤ a)) ↔
        ((t₁ ≤ b ∧ ¬ t₁ ≤ a) ∨ (t₁ ≤ a ∧ ¬ t₁ ≤ b)) := by tauto
    simp only [hiff]

private theorem thresholdSumCross_eq_abs_sub {a b : ℝ} {t₀ : ℝ} {ts : List ℝ}
    (hpair : (t₀ :: ts).Pairwise (· < ·)) (ha : a ∈ t₀ :: ts) (hb : b ∈ t₀ :: ts) :
    thresholdSumCross a b (t₀ :: ts) = |b - a| := by
  rcases le_total a b with hab | hba
  · rw [thresholdSumCross_eq_sub_of_le hab, thresholdSumPt_eq_sub_of_mem b t₀ ts hpair hb,
      thresholdSumPt_eq_sub_of_mem a t₀ ts hpair ha, abs_of_nonneg (sub_nonneg.mpr hab)]; ring
  · rw [thresholdSumCross_comm, thresholdSumCross_eq_sub_of_le hba,
      thresholdSumPt_eq_sub_of_mem a t₀ ts hpair ha, thresholdSumPt_eq_sub_of_mem b t₀ ts hpair hb,
      abs_of_nonpos (sub_nonpos.mpr hba)]; ring

private theorem thresholdSum_vol_eq (G : DirGraph V E) (W : E → ℝ) (q : V → ℝ) :
    ∀ ts : List ℝ, thresholdSum (vol G W) q ts = ∑ v : V, deg G W v * thresholdSumPt (q v) ts
  | [] => by simp [thresholdSum, thresholdSumPt]
  | [_] => by simp [thresholdSum, thresholdSumPt]
  | t₀ :: t₁ :: rest => by
    unfold thresholdSum; rw [thresholdSum_vol_eq G W q (t₁ :: rest)]
    simp only [thresholdSumPt, mul_add, Finset.sum_add_distrib]
    congr 1; unfold vol; rw [Finset.mul_sum, Finset.sum_filter]
    exact Finset.sum_congr rfl fun v _ => by
      by_cases hv : t₁ ≤ q v
      · simp [hv]; ring
      · simp [hv]

private theorem thresholdSum_cut_eq (G : DirGraph V E) (W : E → ℝ) (q : V → ℝ) :
    ∀ ts : List ℝ, thresholdSum (cut G W) q ts =
      ∑ e : E, W e * thresholdSumCross (q (G.src e)) (q (G.tgt e)) ts
  | [] => by simp [thresholdSum, thresholdSumCross]
  | [_] => by simp [thresholdSum, thresholdSumCross]
  | t₀ :: t₁ :: rest => by
    unfold thresholdSum; rw [thresholdSum_cut_eq G W q (t₁ :: rest)]
    simp only [thresholdSumCross, mul_add, Finset.sum_add_distrib]
    congr 1; unfold cut; rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun e _ => ?_
    have hiff : ((G.src e ∈ Finset.univ.filter (fun v => t₁ ≤ q v) ∧ G.tgt e ∉ Finset.univ.filter (fun v => t₁ ≤ q v)) ∨
        (G.tgt e ∈ Finset.univ.filter (fun v => t₁ ≤ q v) ∧ G.src e ∉ Finset.univ.filter (fun v => t₁ ≤ q v))) ↔
      ((t₁ ≤ q (G.src e) ∧ ¬ t₁ ≤ q (G.tgt e)) ∨ (t₁ ≤ q (G.tgt e) ∧ ¬ t₁ ≤ q (G.src e))) := by simp
    simp only [hiff]; split_ifs <;> ring

private theorem thresholdSum_le_of_pointwise (G : DirGraph V E) (W : E → ℝ) (q : V → ℝ) (hG : ℝ) :
    ∀ ts : List ℝ, ts.Pairwise (· < ·) →
      (∀ t ∈ ts.tail, hG * vol G W (Finset.univ.filter fun v => t ≤ q v) ≤
        cut G W (Finset.univ.filter fun v => t ≤ q v)) →
      hG * thresholdSum (vol G W) q ts ≤ thresholdSum (cut G W) q ts
  | [], _, _ => by simp [thresholdSum]
  | [_], _, _ => by simp [thresholdSum]
  | t₀ :: t₁ :: rest, hpair, hstep => by
    have ht01 : t₀ < t₁ := (List.pairwise_cons.mp hpair).1 t₁ (by simp)
    have ih := thresholdSum_le_of_pointwise G W q hG (t₁ :: rest) (List.pairwise_cons.mp hpair).2
      (fun t ht => hstep t (List.mem_cons_of_mem t₁ ht))
    have hmul := mul_le_mul_of_nonneg_left (hstep t₁ (by simp)) (sub_pos.mpr ht01).le
    unfold thresholdSum; rw [mul_add]; linarith

private theorem pairwise_lt_of_le_and_nodup :
    ∀ l : List ℝ, l.Pairwise (· ≤ ·) → l.Nodup → l.Pairwise (· < ·)
  | [], _, _ => List.Pairwise.nil
  | a :: rest, hle, hnd => by
    rw [List.pairwise_cons] at hle ⊢; rw [List.nodup_cons] at hnd
    exact ⟨fun b hb => lt_of_le_of_ne (hle.1 b hb) (fun heq => hnd.1 (heq ▸ hb)),
      pairwise_lt_of_le_and_nodup rest hle.2 hnd.2⟩

/-- **Exact Discrete Coarea Inequality on Half-Volume Nonnegative Functions:**
For any `g ≥ 0` supported on `vol {v | 0 < g v} ≤ vol(V) / 2`,
`hG * degNormSq(g) ≤ ∑_e W_e |g(tgt e)² - g(src e)²|` and
`(hG² / 2) * degNormSq(g) ≤ dirichletEnergy(g)`. -/
theorem cheeger_lower_bound_nonneg_half_vol (G : DirGraph V E) {W : E → ℝ} (hW : ∀ e, 0 ≤ W e)
    {hG : ℝ} (hh : 0 ≤ hG)
    (hcond : ∀ S : Finset V, 0 < vol G W S → vol G W S ≤ vol G W Finset.univ / 2 →
      hG * vol G W S ≤ cut G W S)
    {g : V → ℝ} (hg : ∀ v, 0 ≤ g v)
    (hhalf : vol G W (Finset.univ.filter fun v => 0 < g v) ≤ vol G W Finset.univ / 2) :
    hG * degNormSq G W g ≤ ∑ e : E, W e * |(g (G.tgt e)) ^ 2 - (g (G.src e)) ^ 2| ∧
    (hG ^ 2 / 2) * degNormSq G W g ≤ dirichletEnergy G W g := by
  classical
  let q : V → ℝ := fun v => (g v) ^ 2
  let vals : Finset ℝ := insert 0 (Finset.univ.image q)
  let ts : List ℝ := vals.sort (· ≤ ·)
  have hts_lt : ts.Pairwise (· < ·) :=
    pairwise_lt_of_le_and_nodup ts (Finset.pairwise_sort vals (· ≤ ·)) (Finset.sort_nodup vals (· ≤ ·))
  have h0_mem : (0 : ℝ) ∈ ts := by rw [Finset.mem_sort]; exact Finset.mem_insert_self 0 _
  cases hts_eq : ts with
  | nil => rw [hts_eq] at h0_mem; exact False.elim (List.not_mem_nil h0_mem)
  | cons t₀ rest =>
    rw [hts_eq] at hts_lt h0_mem
    have ht0_zero : t₀ = 0 := by
      have ht0_mem : t₀ ∈ vals := by
        rw [← Finset.mem_sort (r := (· ≤ ·))]; change t₀ ∈ ts; rw [hts_eq]; exact List.mem_cons_self
      have ht0_nn : 0 ≤ t₀ := by
        rcases Finset.mem_insert.mp ht0_mem with rfl | himg
        · exact le_rfl
        · obtain ⟨v, _, rfl⟩ := Finset.mem_image.mp himg; exact sq_nonneg (g v)
      rcases List.mem_cons.mp h0_mem with h0 | h0_rest
      · exact h0.symm
      · linarith [(List.pairwise_cons.mp hts_lt).1 0 h0_rest]
    subst ht0_zero
    have hq_mem : ∀ v : V, q v ∈ (0 : ℝ) :: rest := fun v => by
      rw [← hts_eq, Finset.mem_sort]
      exact Finset.mem_insert_of_mem (Finset.mem_image_of_mem q (Finset.mem_univ v))
    have hvol_id : thresholdSum (vol G W) q ((0 : ℝ) :: rest) = degNormSq G W g := by
      rw [thresholdSum_vol_eq]; unfold degNormSq
      exact Finset.sum_congr rfl fun v _ => by rw [thresholdSumPt_eq_sub_of_mem (q v) 0 rest hts_lt (hq_mem v), sub_zero]
    have hcut_id : thresholdSum (cut G W) q ((0 : ℝ) :: rest) =
        ∑ e : E, W e * |(g (G.tgt e)) ^ 2 - (g (G.src e)) ^ 2| := by
      rw [thresholdSum_cut_eq]
      exact Finset.sum_congr rfl fun e _ => by rw [thresholdSumCross_eq_abs_sub hts_lt (hq_mem (G.src e)) (hq_mem (G.tgt e))]
    have hstep : ∀ t ∈ ((0 : ℝ) :: rest).tail,
        hG * vol G W (Finset.univ.filter fun v => t ≤ q v) ≤ cut G W (Finset.univ.filter fun v => t ≤ q v) := by
      intro t ht
      have ht_pos : 0 < t := (List.pairwise_cons.mp hts_lt).1 t ht
      let St : Finset V := Finset.univ.filter fun v => t ≤ q v
      have hSt_half : vol G W St ≤ vol G W Finset.univ / 2 := le_trans (vol_mono G hW fun v hv => by
        have hqv : t ≤ (g v) ^ 2 := (Finset.mem_filter.mp hv).2
        refine Finset.mem_filter.mpr ⟨Finset.mem_univ v, ?_⟩
        rcases eq_or_lt_of_le (hg v) with h0 | hpos
        · rw [← h0, zero_pow two_ne_zero] at hqv; linarith
        · exact hpos) hhalf
      rcases eq_or_lt_of_le (vol_nonneg G hW St) with hvol0 | hvol_pos
      · rw [← hvol0, mul_zero]; exact cut_nonneg G hW St
      · exact hcond St hvol_pos hSt_half
    have hcoarea : hG * degNormSq G W g ≤ ∑ e : E, W e * |(g (G.tgt e)) ^ 2 - (g (G.src e)) ^ 2| := by
      rw [← hvol_id, ← hcut_id]
      exact thresholdSum_le_of_pointwise G W q hG ((0 : ℝ) :: rest) hts_lt hstep
    refine ⟨hcoarea, ?_⟩
    have hnorm_nn := degNormSq_nonneg G hW g
    have hsq_le : (hG * degNormSq G W g) ^ 2 ≤ 2 * degNormSq G W g * dirichletEnergy G W g :=
      le_trans (pow_le_pow_left₀ (mul_nonneg hh hnorm_nn) hcoarea 2) (coarea_cauchy_schwarz G hW hg)
    rcases eq_or_lt_of_le hnorm_nn with h0 | hpos
    · rw [← h0, mul_zero]; exact dirichletEnergy_nonneg G hW g
    · exact le_of_mul_le_mul_right (by nlinarith) (by linarith : 0 < 2 * degNormSq G W g)

/-- **Hard Half of Discrete Cheeger (`(h_G² / 2) * ‖f‖²_deg ≤ E(f)`):**
For any finite weighted graph with conductance lower bound `hG ≥ 0`, every function `f ⊥_deg 1`
satisfies `(hG² / 2) * degNormSq(f) ≤ dirichletEnergy(f)`. -/
theorem cheeger_lower_bound (G : DirGraph V E) {W : E → ℝ} (hW : ∀ e, 0 ≤ W e)
    {hG : ℝ} (hh : 0 ≤ hG)
    (hcond : ∀ S : Finset V, 0 < vol G W S → vol G W S ≤ vol G W Finset.univ / 2 →
      hG * vol G W S ≤ cut G W S)
    (f : V → ℝ) (hortho : degInner G W f (fun _ => 1) = 0) :
    (hG ^ 2 / 2) * degNormSq G W f ≤ dirichletEnergy G W f := by
  rcases eq_or_lt_of_le (vol_nonneg G hW Finset.univ) with hvol0 | hvol_pos
  · have hdeg0 := (Finset.sum_eq_zero_iff_of_nonneg (fun v _ => deg_nonneg G hW v)).mp hvol0.symm
    rw [show degNormSq G W f = 0 from Finset.sum_eq_zero fun v hv => by rw [hdeg0 v hv, zero_mul], mul_zero]
    exact dirichletEnergy_nonneg G hW f
  · obtain ⟨m, hpos_half, hneg_half⟩ := exists_vol_median G hW hvol_pos f
    let h : V → ℝ := fun v => f v - m
    let gp : V → ℝ := fun v => max (h v) 0
    let gm : V → ℝ := fun v => max (-h v) 0
    have hdir_shift : dirichletEnergy G W h = dirichletEnergy G W f :=
      Finset.sum_congr rfl fun e _ => by dsimp only [h]; ring
    have hnorm_shift : degNormSq G W f ≤ degNormSq G W h := by
      have hexp : degNormSq G W h =
          degNormSq G W f - 2 * m * degInner G W f (fun _ => 1) + m ^ 2 * vol G W Finset.univ := by
        unfold degNormSq degInner vol
        rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_sub_distrib, ← Finset.sum_add_distrib]
        exact Finset.sum_congr rfl fun v _ => by dsimp only [h]; ring
      rw [hexp, hortho, mul_zero, sub_zero]; nlinarith [sq_nonneg m]
    have hsplit := dirichletEnergy_split_pos_neg G hW h
    have hgp_supp : (Finset.univ.filter fun v => 0 < gp v) = Finset.univ.filter fun v => m < f v := by
      ext v; simp [gp, h]
    have hgm_supp : (Finset.univ.filter fun v => 0 < gm v) = Finset.univ.filter fun v => f v < m := by
      ext v; simp [gm, h]
    have hgp_b := (cheeger_lower_bound_nonneg_half_vol G hW hh hcond (fun v => le_max_right _ 0) (by rwa [hgp_supp])).2
    have hgm_b := (cheeger_lower_bound_nonneg_half_vol G hW hh hcond (fun v => le_max_right _ 0) (by rwa [hgm_supp])).2
    calc (hG ^ 2 / 2) * degNormSq G W f
        ≤ (hG ^ 2 / 2) * degNormSq G W h := mul_le_mul_of_nonneg_left hnorm_shift (by positivity)
      _ = (hG ^ 2 / 2) * degNormSq G W gp + (hG ^ 2 / 2) * degNormSq G W gm := by rw [hsplit.1]; ring
      _ ≤ dirichletEnergy G W gp + dirichletEnergy G W gm := add_le_add hgp_b hgm_b
      _ ≤ dirichletEnergy G W h := hsplit.2
      _ = dirichletEnergy G W f := hdir_shift

/-- Rayleigh-quotient form of the hard half of Discrete Cheeger. -/
theorem cheeger_lower_bound_rayleigh (G : DirGraph V E) {W : E → ℝ} (hW : ∀ e, 0 ≤ W e)
    (hne : (nontrivialCuts G W).Nonempty)
    {f : V → ℝ} (hortho : degInner G W f (fun _ => 1) = 0)
    (hpos : 0 < degNormSq G W f) :
    (cheegerConst G W hne) ^ 2 / 2 ≤ rayleigh G W f := by
  unfold rayleigh; rw [le_div_iff₀ hpos]
  refine cheeger_lower_bound G hW (cheegerConst_nonneg G hW hne) (fun S hS1 hS2 => ?_) f hortho
  have hcheeg := cheegerConst_le_conductance G W hne hS1 (by linarith)
  unfold conductance at hcheeg
  rwa [min_eq_left (by linarith [vol_add_vol_compl G W S]), le_div_iff₀ hS1] at hcheeg

/-- **Full Two-Sided Discrete Cheeger Inequality (`h_G² / 2 ≤ λ₂ ≤ 2 h_G`):**
If `lam2` is the exact normalized spectral gap on `f ⊥_deg 1`, then
`(cheegerConst G W hne)² / 2 ≤ lam2 ∧ lam2 ≤ 2 * cheegerConst G W hne`. -/
theorem discrete_cheeger_two_sided (G : DirGraph V E) {W : E → ℝ} (hW : ∀ e, 0 ≤ W e)
    (hne : (nontrivialCuts G W).Nonempty) {lam2 : ℝ}
    (hmin : ∀ f : V → ℝ, degInner G W f (fun _ => 1) = 0 →
      lam2 * degNormSq G W f ≤ dirichletEnergy G W f)
    (hatt : ∃ f : V → ℝ, degInner G W f (fun _ => 1) = 0 ∧
      0 < degNormSq G W f ∧ dirichletEnergy G W f = lam2 * degNormSq G W f) :
    (cheegerConst G W hne) ^ 2 / 2 ≤ lam2 ∧ lam2 ≤ 2 * cheegerConst G W hne := by
  refine ⟨?_, cheeger_upper_bound G hW hne hmin⟩
  obtain ⟨f, hortho, hpos, heq⟩ := hatt
  have hlow := cheeger_lower_bound_rayleigh G hW hne hortho hpos
  unfold rayleigh at hlow; rwa [heq, mul_div_cancel_right₀ _ hpos.ne'] at hlow

end CheegerHardHalf

/-! ## Section 4: Spectral Cellular Sheaf Diffusion, Optimal Chebyshev Rate & `H¹` Floor -/

section SpectralCore

variable {V E : Type*} [Fintype V] [Fintype E] {G : DirGraph V E}

/-- The cellular sheaf Laplacian `L_F = δ₀ᵀ ∘ δ₀` is symmetric (self-adjoint) on `C⁰(G; F)`. -/
theorem sheafLaplacian_isSymmetric (F : CellularSheaf G) :
    (sheafLaplacian F).IsSymmetric := by
  intro φ ψ
  rw [real_inner_comm ψ (sheafLaplacian F φ), inner_sheafLaplacian, inner_sheafLaplacian,
    real_inner_comm]

theorem sheafLaplacian_eq_zero_of_mem_H0 (F : CellularSheaf G) {φ : C0 F} (hφ : φ ∈ H0 F) :
    sheafLaplacian F φ = 0 := by
  rw [← ker_sheafLaplacian_eq_H0 F] at hφ; exact LinearMap.mem_ker.mp hφ

theorem sheafLaplacian_mem_H0_ortho (F : CellularSheaf G) (φ : C0 F) :
    sheafLaplacian F φ ∈ (H0 F)ᗮ := by
  rw [Submodule.mem_orthogonal]; intro ψ hψ
  rw [← sheafLaplacian_isSymmetric F ψ φ, sheafLaplacian_eq_zero_of_mem_H0 F hψ, inner_zero_left]

theorem sheafLaplacian_pos_of_mem_H0_ortho_ne_zero (F : CellularSheaf G) {φ : C0 F}
    (hortho : φ ∈ (H0 F)ᗮ) (hne : φ ≠ 0) :
    0 < inner ℝ φ (sheafLaplacian F φ) := by
  have hpsd := sheafLaplacian_psd F φ
  refine lt_of_le_of_ne hpsd.2 ?_
  intro hzero
  have hnorm0 : ‖δ0 F φ‖ = 0 := sq_eq_zero_iff.mp (hpsd.1.symm.trans hzero.symm)
  have hmemH0 : φ ∈ H0 F := by rw [H0, LinearMap.mem_ker]; exact norm_eq_zero.mp hnorm0
  have hself : inner ℝ φ φ = 0 := (Submodule.mem_orthogonal (H0 F) φ).mp hortho φ hmemH0
  exact hne (inner_self_eq_zero.mp hself)

/-- Orthonormal eigenbasis of the symmetric cellular sheaf Laplacian `L_F`. -/
noncomputable def sheafEigenbasis (F : CellularSheaf G) :
    OrthonormalBasis (Fin (Module.finrank ℝ (C0 F))) ℝ (C0 F) :=
  (sheafLaplacian_isSymmetric F).eigenvectorBasis rfl

/-- Real eigenvalues `μ_i` of the cellular sheaf Laplacian `L_F`. -/
noncomputable def sheafEigenvalues (F : CellularSheaf G) :
    Fin (Module.finrank ℝ (C0 F)) → ℝ :=
  (sheafLaplacian_isSymmetric F).eigenvalues rfl

theorem sheafLaplacian_apply_eigenbasis (F : CellularSheaf G)
    (i : Fin (Module.finrank ℝ (C0 F))) :
    sheafLaplacian F (sheafEigenbasis F i) = sheafEigenvalues F i • sheafEigenbasis F i :=
  (sheafLaplacian_isSymmetric F).apply_eigenvectorBasis rfl i

theorem sheafEigenvalues_nonneg (F : CellularSheaf G)
    (i : Fin (Module.finrank ℝ (C0 F))) :
    0 ≤ sheafEigenvalues F i := by
  have hnorm : ‖sheafEigenbasis F i‖ = 1 := (sheafEigenbasis F).orthonormal.1 i
  have hinner : inner ℝ (sheafEigenbasis F i) (sheafLaplacian F (sheafEigenbasis F i)) =
      sheafEigenvalues F i := by
    rw [sheafLaplacian_apply_eigenbasis, real_inner_smul_right, real_inner_self_eq_norm_sq, hnorm]; ring
  rw [← hinner]; exact (sheafLaplacian_psd F (sheafEigenbasis F i)).2

theorem sheafEigenbasis_mem_H0_iff (F : CellularSheaf G)
    (i : Fin (Module.finrank ℝ (C0 F))) :
    sheafEigenbasis F i ∈ H0 F ↔ sheafEigenvalues F i = 0 := by
  rw [← ker_sheafLaplacian_eq_H0 F, LinearMap.mem_ker, sheafLaplacian_apply_eigenbasis]
  have hne : sheafEigenbasis F i ≠ 0 := by
    intro h0; have hnorm := (sheafEigenbasis F).orthonormal.1 i; rw [h0, norm_zero] at hnorm; norm_num at hnorm
  exact smul_eq_zero.trans (or_iff_left hne)

theorem sheafEigenbasis_mem_H0_ortho_of_ne_zero (F : CellularSheaf G)
    {i : Fin (Module.finrank ℝ (C0 F))} (hμ : sheafEigenvalues F i ≠ 0) :
    sheafEigenbasis F i ∈ (H0 F)ᗮ := by
  have heq : sheafEigenbasis F i =
      (sheafEigenvalues F i)⁻¹ • sheafLaplacian F (sheafEigenbasis F i) := by
    rw [sheafLaplacian_apply_eigenbasis, smul_smul, inv_mul_cancel₀ hμ, one_smul]
  rw [heq]; exact Submodule.smul_mem _ _ (sheafLaplacian_mem_H0_ortho F (sheafEigenbasis F i))

theorem sheafLaplacian_repr_eigenbasis (F : CellularSheaf G) (φ : C0 F)
    (i : Fin (Module.finrank ℝ (C0 F))) :
    (sheafEigenbasis F).repr (sheafLaplacian F φ) i =
      sheafEigenvalues F i * (sheafEigenbasis F).repr φ i := by
  rw [OrthonormalBasis.repr_apply_apply, OrthonormalBasis.repr_apply_apply,
    ← sheafLaplacian_isSymmetric F (sheafEigenbasis F i) φ,
    sheafLaplacian_apply_eigenbasis, real_inner_smul_left]

theorem repr_eigenbasis_eq_zero_of_mem_H0_ortho (F : CellularSheaf G) {φ : C0 F}
    (hortho : φ ∈ (H0 F)ᗮ) {i : Fin (Module.finrank ℝ (C0 F))}
    (hμ : sheafEigenvalues F i = 0) :
    (sheafEigenbasis F).repr φ i = 0 := by
  rw [OrthonormalBasis.repr_apply_apply]
  exact (Submodule.mem_orthogonal (H0 F) φ).mp hortho (sheafEigenbasis F i)
    ((sheafEigenbasis_mem_H0_iff F i).mpr hμ)

theorem norm_sq_eq_sum_eigenbasis (F : CellularSheaf G) (φ : C0 F) :
    ‖φ‖ ^ 2 = ∑ i : Fin (Module.finrank ℝ (C0 F)), ((sheafEigenbasis F).repr φ i) ^ 2 := by
  rw [← (sheafEigenbasis F).repr.norm_map φ, EuclideanSpace.norm_sq_eq]
  refine Finset.sum_congr rfl fun i _ => ?_; rw [Real.norm_eq_abs, sq_abs]

theorem inner_sheafLaplacian_eq_sum_eigenbasis (F : CellularSheaf G) (φ : C0 F) :
    inner ℝ φ (sheafLaplacian F φ) =
      ∑ i : Fin (Module.finrank ℝ (C0 F)),
        sheafEigenvalues F i * ((sheafEigenbasis F).repr φ i) ^ 2 := by
  rw [← (sheafEigenbasis F).repr.inner_map_map φ (sheafLaplacian F φ),
    EuclideanSpace.inner_eq_star_dotProduct]
  simp only [dotProduct, star_trivial]
  refine Finset.sum_congr rfl fun i _ => ?_; rw [sheafLaplacian_repr_eigenbasis]; ring

theorem sheafEigenvalues_bounds_of_spectral_gap (F : CellularSheaf G) {lmin lmax : ℝ}
    (hgap : ∀ φ ∈ (H0 F)ᗮ,
      lmin * ‖φ‖ ^ 2 ≤ inner ℝ φ (sheafLaplacian F φ) ∧
      inner ℝ φ (sheafLaplacian F φ) ≤ lmax * ‖φ‖ ^ 2)
    {i : Fin (Module.finrank ℝ (C0 F))} (hμ : sheafEigenvalues F i ≠ 0) :
    lmin ≤ sheafEigenvalues F i ∧ sheafEigenvalues F i ≤ lmax := by
  have hmem := sheafEigenbasis_mem_H0_ortho_of_ne_zero F hμ
  have hnorm : ‖sheafEigenbasis F i‖ = 1 := (sheafEigenbasis F).orthonormal.1 i
  have hinner : inner ℝ (sheafEigenbasis F i) (sheafLaplacian F (sheafEigenbasis F i)) =
      sheafEigenvalues F i := by
    rw [sheafLaplacian_apply_eigenbasis, real_inner_smul_right, real_inner_self_eq_norm_sq, hnorm]; ring
  have hb := hgap (sheafEigenbasis F i) hmem
  simp only [hnorm, one_pow, mul_one, hinner] at hb; exact hb

/-- **Unconditional Finite-Dimensional Spectral Gap Existence (`δ₀ ≠ 0`):**
On any nontrivial finite-dimensional cellular sheaf, there exist exact spectral bounds
`0 < λ₁ ≤ λ_max` bracketing `⟨φ, L_F φ⟩ / ‖φ‖²` on `(H⁰)ᗮ`. -/
theorem exists_sheaf_spectral_gap (F : CellularSheaf G) (hne : δ0 F ≠ 0) :
    ∃ lmin lmax : ℝ,
      0 < lmin ∧ lmin ≤ lmax ∧
      ∀ φ ∈ (H0 F)ᗮ,
        lmin * ‖φ‖ ^ 2 ≤ inner ℝ φ (sheafLaplacian F φ) ∧
        inner ℝ φ (sheafLaplacian F φ) ≤ lmax * ‖φ‖ ^ 2 := by
  classical
  let posIdx : Finset (Fin (Module.finrank ℝ (C0 F))) :=
    Finset.univ.filter fun i => 0 < sheafEigenvalues F i
  have hne_pos : posIdx.Nonempty := by
    by_contra hempty
    rw [Finset.not_nonempty_iff_eq_empty] at hempty
    apply hne; ext φ
    have hquad : inner ℝ φ (sheafLaplacian F φ) = 0 := by
      rw [inner_sheafLaplacian_eq_sum_eigenbasis]
      apply Finset.sum_eq_zero; intro i _
      have hnot : ¬ (0 < sheafEigenvalues F i) := fun hpos => by
        have hmem : i ∈ posIdx := Finset.mem_filter.mpr ⟨Finset.mem_univ i, hpos⟩
        rw [hempty] at hmem; exact Finset.notMem_empty i hmem
      rw [le_antisymm (not_lt.mp hnot) (sheafEigenvalues_nonneg F i), zero_mul]
    have hδ0 : δ0 F φ = 0 := norm_eq_zero.mp (sq_eq_zero_iff.mp (by rw [← (sheafLaplacian_psd F φ).1, hquad]))
    simp [hδ0]
  let lmin : ℝ := posIdx.inf' hne_pos (sheafEigenvalues F)
  let lmax : ℝ := posIdx.sup' hne_pos (sheafEigenvalues F)
  have hlmin_pos : 0 < lmin := by
    dsimp only [lmin]; rw [Finset.lt_inf'_iff]; intro i hi; exact (Finset.mem_filter.mp hi).2
  have hlmin_le_lmax : lmin ≤ lmax := by
    rcases hne_pos with ⟨i₀, hi₀⟩
    exact le_trans (Finset.inf'_le (sheafEigenvalues F) hi₀) (Finset.le_sup' (sheafEigenvalues F) hi₀)
  refine ⟨lmin, lmax, hlmin_pos, hlmin_le_lmax, fun φ hortho => ?_⟩
  rw [inner_sheafLaplacian_eq_sum_eigenbasis, norm_sq_eq_sum_eigenbasis, Finset.mul_sum, Finset.mul_sum]
  constructor
  · refine Finset.sum_le_sum fun i _ => ?_
    by_cases hμ : sheafEigenvalues F i = 0
    · rw [repr_eigenbasis_eq_zero_of_mem_H0_ortho F hortho hμ]; simp
    · have hi : i ∈ posIdx := Finset.mem_filter.mpr ⟨Finset.mem_univ i,
        lt_of_le_of_ne (sheafEigenvalues_nonneg F i) (Ne.symm hμ)⟩
      exact mul_le_mul_of_nonneg_right (Finset.inf'_le (sheafEigenvalues F) hi) (sq_nonneg _)
  · refine Finset.sum_le_sum fun i _ => ?_
    by_cases hμ : sheafEigenvalues F i = 0
    · rw [repr_eigenbasis_eq_zero_of_mem_H0_ortho F hortho hμ]; simp
    · have hi : i ∈ posIdx := Finset.mem_filter.mpr ⟨Finset.mem_univ i,
        lt_of_le_of_ne (sheafEigenvalues_nonneg F i) (Ne.symm hμ)⟩
      exact mul_le_mul_of_nonneg_right (Finset.le_sup' (sheafEigenvalues F) hi) (sq_nonneg _)

end SpectralCore

section ConsensusAndChebyshev

variable {V E : Type*} [Fintype V] [Fintype E] {G : DirGraph V E}

/-- Orthogonal projection `P_{H⁰} : C⁰(G; F) →ₗ[ℝ] C⁰(G; F)` onto global sections `H⁰(G; F)`. -/
noncomputable def projH0 (F : CellularSheaf G) : C0 F →ₗ[ℝ] C0 F :=
  (H0 F).starProjection.toLinearMap

/-- One discrete sheaf-diffusion consensus step `φ ↦ (I - η L_F) φ`. -/
noncomputable def sheafStep (F : CellularSheaf G) (η : ℝ) : C0 F →ₗ[ℝ] C0 F :=
  LinearMap.id - η • sheafLaplacian F

/-- Spectral contraction factor `ρ(η) = max(|1 - η λ₁|, |1 - η λ_max|)` on `[λ₁, λ_max]`. -/
def chebyshevRate (lmin lmax η : ℝ) : ℝ :=
  max |1 - η * lmin| |1 - η * lmax|

/-- Optimal Chebyshev step size `η* = 2 / (λ₁ + λ_max)`. -/
noncomputable def optimalChebyshevStep (lmin lmax : ℝ) : ℝ :=
  2 / (lmin + lmax)

/-- Optimal Chebyshev contraction rate `(λ_max - λ₁) / (λ_max + λ₁)`. -/
noncomputable def optimalChebyshevRate (lmin lmax : ℝ) : ℝ :=
  (lmax - lmin) / (lmax + lmin)

omit [Fintype E] in
theorem projH0_mem (F : CellularSheaf G) (φ : C0 F) : projH0 F φ ∈ H0 F :=
  (H0 F).starProjection_apply_mem φ

omit [Fintype E] in
theorem sub_projH0_mem_H0_ortho (F : CellularSheaf G) (φ : C0 F) :
    φ - projH0 F φ ∈ (H0 F)ᗮ :=
  (H0 F).sub_starProjection_mem_orthogonal φ

omit [Fintype E] in
theorem projH0_eq_self_of_mem (F : CellularSheaf G) {φ : C0 F} (hφ : φ ∈ H0 F) :
    projH0 F φ = φ :=
  (H0 F).starProjection_eq_self_iff.mpr hφ

omit [Fintype E] in
theorem projH0_eq_zero_of_mem_ortho (F : CellularSheaf G) {φ : C0 F} (hφ : φ ∈ (H0 F)ᗮ) :
    projH0 F φ = 0 :=
  (H0 F).starProjection_apply_eq_zero_iff.mpr hφ

theorem sheafStep_fix_H0 (F : CellularSheaf G) (η : ℝ) {φ : C0 F} (hφ : φ ∈ H0 F) :
    sheafStep F η φ = φ := by
  simp [sheafStep, sheafLaplacian_eq_zero_of_mem_H0 F hφ]

theorem sheafStep_preserves_H0_ortho (F : CellularSheaf G) (η : ℝ) {φ : C0 F}
    (hφ : φ ∈ (H0 F)ᗮ) :
    sheafStep F η φ ∈ (H0 F)ᗮ := by
  change φ - η • sheafLaplacian F φ ∈ (H0 F)ᗮ
  exact Submodule.sub_mem _ hφ (Submodule.smul_mem _ _ (sheafLaplacian_mem_H0_ortho F φ))

theorem sheafStep_comm_projH0 (F : CellularSheaf G) (η : ℝ) (φ : C0 F) :
    projH0 F (sheafStep F η φ) = projH0 F φ := by
  change projH0 F (φ - η • sheafLaplacian F φ) = projH0 F φ
  rw [map_sub, map_smul, projH0_eq_zero_of_mem_ortho F (sheafLaplacian_mem_H0_ortho F φ),
    smul_zero, sub_zero]

theorem sheafStep_iter_sub_projH0 (F : CellularSheaf G) (η : ℝ) (φ : C0 F) (t : ℕ) :
    (sheafStep F η)^[t] φ - projH0 F φ = (sheafStep F η)^[t] (φ - projH0 F φ) := by
  induction t with
  | zero => rfl
  | succ t ih =>
      rw [Function.iterate_succ_apply', Function.iterate_succ_apply', ← ih, map_sub,
        sheafStep_fix_H0 F η (projH0_mem F φ)]

theorem sheafStep_iter_repr_eigenbasis (F : CellularSheaf G) (η : ℝ) (φ : C0 F) (t : ℕ)
    (i : Fin (Module.finrank ℝ (C0 F))) :
    (sheafEigenbasis F).repr ((sheafStep F η)^[t] φ) i =
      (1 - η * sheafEigenvalues F i) ^ t * (sheafEigenbasis F).repr φ i := by
  induction t with
  | zero => simp
  | succ t ih =>
      rw [Function.iterate_succ_apply']
      change (sheafEigenbasis F).repr
          ((sheafStep F η)^[t] φ - η • sheafLaplacian F ((sheafStep F η)^[t] φ)) i = _
      rw [map_sub, map_smul]
      change (sheafEigenbasis F).repr ((sheafStep F η)^[t] φ) i -
          η * (sheafEigenbasis F).repr (sheafLaplacian F ((sheafStep F η)^[t] φ)) i = _
      rw [sheafLaplacian_repr_eigenbasis, ih]; ring

theorem abs_one_sub_mul_le_chebyshevRate {lmin lmax η μ : ℝ}
    (hη : 0 ≤ η) (hlo : lmin ≤ μ) (hhi : μ ≤ lmax) :
    |1 - η * μ| ≤ chebyshevRate lmin lmax η := by
  unfold chebyshevRate
  have h1 : 1 - η * lmax ≤ 1 - η * μ := by nlinarith
  have h2 : 1 - η * μ ≤ 1 - η * lmin := by nlinarith
  rw [abs_le]
  constructor
  · have hm : -(1 - η * lmax) ≤ |1 - η * lmax| := neg_le_abs _
    have hmax : |1 - η * lmax| ≤ max |1 - η * lmin| |1 - η * lmax| := le_max_right _ _
    linarith
  · have hm : 1 - η * lmin ≤ |1 - η * lmin| := le_abs_self _
    have hmax : |1 - η * lmin| ≤ max |1 - η * lmin| |1 - η * lmax| := le_max_left _ _
    linarith

theorem chebyshevRate_nonneg (lmin lmax η : ℝ) : 0 ≤ chebyshevRate lmin lmax η :=
  le_trans (abs_nonneg _) (le_max_left _ _)

theorem chebyshevRate_lt_one {lmin lmax η : ℝ} (hl1 : 0 < lmin) (hle : lmin ≤ lmax)
    (hη0 : 0 < η) (hηmax : η < 2 / lmax) :
    chebyshevRate lmin lmax η < 1 := by
  have hlmax_pos : 0 < lmax := lt_of_lt_of_le hl1 hle
  have hprod_max : η * lmax < 2 := (lt_div_iff₀ hlmax_pos).mp hηmax
  have hprod_min : η * lmin < 2 := lt_of_le_of_lt (mul_le_mul_of_nonneg_left hle hη0.le) hprod_max
  unfold chebyshevRate; rw [max_lt_iff, abs_lt, abs_lt]
  constructor <;> constructor <;> nlinarith

/-- **One-Step Spectral Contraction on `(H⁰(G; F))ᗮ`.** -/
theorem sheafStep_contraction_on_H0_ortho (F : CellularSheaf G) {lmin lmax η : ℝ}
    (hη : 0 ≤ η)
    (hgap : ∀ ψ ∈ (H0 F)ᗮ,
      lmin * ‖ψ‖ ^ 2 ≤ inner ℝ ψ (sheafLaplacian F ψ) ∧
      inner ℝ ψ (sheafLaplacian F ψ) ≤ lmax * ‖ψ‖ ^ 2)
    {ψ : C0 F} (hψ : ψ ∈ (H0 F)ᗮ) :
    ‖sheafStep F η ψ‖ ≤ chebyshevRate lmin lmax η * ‖ψ‖ := by
  have hsq : ‖sheafStep F η ψ‖ ^ 2 ≤ (chebyshevRate lmin lmax η * ‖ψ‖) ^ 2 := by
    rw [mul_pow, norm_sq_eq_sum_eigenbasis, norm_sq_eq_sum_eigenbasis, Finset.mul_sum]
    refine Finset.sum_le_sum fun i _ => ?_
    have hrep : (sheafEigenbasis F).repr (sheafStep F η ψ) i =
        (1 - η * sheafEigenvalues F i) * (sheafEigenbasis F).repr ψ i := by
      simpa using sheafStep_iter_repr_eigenbasis F η ψ 1 i
    rw [hrep, mul_pow]
    by_cases hμ : sheafEigenvalues F i = 0
    · rw [repr_eigenbasis_eq_zero_of_mem_H0_ortho F hψ hμ]; simp
    · have hb := sheafEigenvalues_bounds_of_spectral_gap F hgap hμ
      have habs := abs_one_sub_mul_le_chebyshevRate hη hb.1 hb.2
      have hsq_le : (1 - η * sheafEigenvalues F i) ^ 2 ≤ (chebyshevRate lmin lmax η) ^ 2 := by
        rw [← sq_abs (1 - η * sheafEigenvalues F i)]
        exact pow_le_pow_left₀ (abs_nonneg _) habs 2
      exact mul_le_mul_of_nonneg_right hsq_le (sq_nonneg _)
  have hnn : 0 ≤ chebyshevRate lmin lmax η * ‖ψ‖ :=
    mul_nonneg (chebyshevRate_nonneg lmin lmax η) (norm_nonneg ψ)
  nlinarith [norm_nonneg (sheafStep F η ψ)]

/-- **Exponential Convergence of Discrete Sheaf Consensus (`φ_{t+1} = (I - η L_F) φ_t`).** -/
theorem sheafConsensus_exp_convergence (F : CellularSheaf G) {lmin lmax η : ℝ}
    (hη : 0 ≤ η)
    (hgap : ∀ ψ ∈ (H0 F)ᗮ,
      lmin * ‖ψ‖ ^ 2 ≤ inner ℝ ψ (sheafLaplacian F ψ) ∧
      inner ℝ ψ (sheafLaplacian F ψ) ≤ lmax * ‖ψ‖ ^ 2)
    (φ : C0 F) (t : ℕ) :
    ‖(sheafStep F η)^[t] φ - projH0 F φ‖ ≤
      (chebyshevRate lmin lmax η) ^ t * ‖φ - projH0 F φ‖ := by
  rw [sheafStep_iter_sub_projH0]
  have hmem : ∀ k : ℕ, (sheafStep F η)^[k] (φ - projH0 F φ) ∈ (H0 F)ᗮ := by
    intro k; induction k with
    | zero => exact sub_projH0_mem_H0_ortho F φ
    | succ k ih => rw [Function.iterate_succ_apply']; exact sheafStep_preserves_H0_ortho F η ih
  induction t with
  | zero => simp
  | succ t ih =>
      rw [Function.iterate_succ_apply', pow_succ']
      calc
        ‖sheafStep F η ((sheafStep F η)^[t] (φ - projH0 F φ))‖
          ≤ chebyshevRate lmin lmax η * ‖(sheafStep F η)^[t] (φ - projH0 F φ)‖ :=
            sheafStep_contraction_on_H0_ortho F hη hgap (hmem t)
        _ ≤ chebyshevRate lmin lmax η *
              ((chebyshevRate lmin lmax η) ^ t * ‖φ - projH0 F φ‖) :=
            mul_le_mul_of_nonneg_left ih (chebyshevRate_nonneg lmin lmax η)
        _ = chebyshevRate lmin lmax η * (chebyshevRate lmin lmax η) ^ t * ‖φ - projH0 F φ‖ := by ring

theorem sheafConsensus_tendsto_projH0 (F : CellularSheaf G) {lmin lmax η : ℝ}
    (hl1 : 0 < lmin) (hle : lmin ≤ lmax) (hη0 : 0 < η) (hηmax : η < 2 / lmax)
    (hgap : ∀ ψ ∈ (H0 F)ᗮ,
      lmin * ‖ψ‖ ^ 2 ≤ inner ℝ ψ (sheafLaplacian F ψ) ∧
      inner ℝ ψ (sheafLaplacian F ψ) ≤ lmax * ‖ψ‖ ^ 2)
    (φ : C0 F) :
    Tendsto (fun t => (sheafStep F η)^[t] φ) atTop (nhds (projH0 F φ)) := by
  rw [tendsto_iff_norm_sub_tendsto_zero]
  have hlt1 : chebyshevRate lmin lmax η < 1 := chebyshevRate_lt_one hl1 hle hη0 hηmax
  have hnn : 0 ≤ chebyshevRate lmin lmax η := chebyshevRate_nonneg lmin lmax η
  have hpow : Tendsto (fun t : ℕ => (chebyshevRate lmin lmax η) ^ t * ‖φ - projH0 F φ‖)
      atTop (nhds (0 * ‖φ - projH0 F φ‖)) :=
    (tendsto_pow_atTop_nhds_zero_of_lt_one hnn hlt1).mul_const _
  rw [zero_mul] at hpow
  exact squeeze_zero (fun _ => norm_nonneg _)
    (fun t => sheafConsensus_exp_convergence F hη0.le hgap φ t) hpow

theorem sheafStep_dirichlet_energy_step (F : CellularSheaf G) {lmin lmax η : ℝ}
    (hη : 0 ≤ η)
    (hgap : ∀ ψ ∈ (H0 F)ᗮ,
      lmin * ‖ψ‖ ^ 2 ≤ inner ℝ ψ (sheafLaplacian F ψ) ∧
      inner ℝ ψ (sheafLaplacian F ψ) ≤ lmax * ‖ψ‖ ^ 2)
    (φ : C0 F) :
    ‖δ0 F (sheafStep F η φ)‖ ^ 2 ≤ (chebyshevRate lmin lmax η) ^ 2 * ‖δ0 F φ‖ ^ 2 := by
  rw [← (sheafLaplacian_psd F (sheafStep F η φ)).1, ← (sheafLaplacian_psd F φ).1,
    inner_sheafLaplacian_eq_sum_eigenbasis, inner_sheafLaplacian_eq_sum_eigenbasis, Finset.mul_sum]
  refine Finset.sum_le_sum fun i _ => ?_
  have hrep : (sheafEigenbasis F).repr (sheafStep F η φ) i =
      (1 - η * sheafEigenvalues F i) * (sheafEigenbasis F).repr φ i := by
    simpa using sheafStep_iter_repr_eigenbasis F η φ 1 i
  rw [hrep, mul_pow]
  by_cases hμ : sheafEigenvalues F i = 0
  · simp [hμ]
  · have hb := sheafEigenvalues_bounds_of_spectral_gap F hgap hμ
    have habs := abs_one_sub_mul_le_chebyshevRate hη hb.1 hb.2
    have hsq_le : (1 - η * sheafEigenvalues F i) ^ 2 ≤ (chebyshevRate lmin lmax η) ^ 2 := by
      rw [← sq_abs (1 - η * sheafEigenvalues F i)]; exact pow_le_pow_left₀ (abs_nonneg _) habs 2
    have hprod := mul_le_mul_of_nonneg_left
      (mul_le_mul_of_nonneg_right hsq_le (sq_nonneg ((sheafEigenbasis F).repr φ i)))
      (sheafEigenvalues_nonneg F i)
    linarith

theorem sheafConsensus_dirichlet_energy_decay (F : CellularSheaf G) {lmin lmax η : ℝ}
    (hη : 0 ≤ η)
    (hgap : ∀ ψ ∈ (H0 F)ᗮ,
      lmin * ‖ψ‖ ^ 2 ≤ inner ℝ ψ (sheafLaplacian F ψ) ∧
      inner ℝ ψ (sheafLaplacian F ψ) ≤ lmax * ‖ψ‖ ^ 2)
    (φ : C0 F) (t : ℕ) :
    ‖δ0 F ((sheafStep F η)^[t] φ)‖ ^ 2 ≤ (chebyshevRate lmin lmax η) ^ (2 * t) * ‖δ0 F φ‖ ^ 2 := by
  induction t with
  | zero => simp
  | succ t ih =>
      rw [Function.iterate_succ_apply']
      calc
        ‖δ0 F (sheafStep F η ((sheafStep F η)^[t] φ))‖ ^ 2
          ≤ (chebyshevRate lmin lmax η) ^ 2 * ‖δ0 F ((sheafStep F η)^[t] φ)‖ ^ 2 :=
            sheafStep_dirichlet_energy_step F hη hgap _
        _ ≤ (chebyshevRate lmin lmax η) ^ 2 *
              ((chebyshevRate lmin lmax η) ^ (2 * t) * ‖δ0 F φ‖ ^ 2) :=
            mul_le_mul_of_nonneg_left ih (sq_nonneg _)
        _ = (chebyshevRate lmin lmax η) ^ (2 * (t + 1)) * ‖δ0 F φ‖ ^ 2 := by
            rw [show 2 * (t + 1) = 2 + 2 * t by omega, pow_add]; ring

/-- **Unique Optimal Chebyshev Step Theorem:**
For `0 < λ₁ ≤ λ_max`, `η* = 2 / (λ₁ + λ_max)` uniquely minimizes `ρ(η)` over `η ∈ ℝ`,
attaining `(λ_max - λ₁) / (λ_max + λ₁)`. -/
theorem chebyshevRate_unique_min {lmin lmax : ℝ} (hl1 : 0 < lmin) (hle : lmin ≤ lmax) :
    0 < optimalChebyshevStep lmin lmax ∧
    optimalChebyshevStep lmin lmax < 2 / lmax ∧
    chebyshevRate lmin lmax (optimalChebyshevStep lmin lmax) = optimalChebyshevRate lmin lmax ∧
    (∀ η : ℝ, optimalChebyshevRate lmin lmax ≤ chebyshevRate lmin lmax η) ∧
    (∀ η : ℝ, chebyshevRate lmin lmax η = optimalChebyshevRate lmin lmax ↔
      η = optimalChebyshevStep lmin lmax) := by
  have hlmax_pos : 0 < lmax := lt_of_lt_of_le hl1 hle
  have hsum_pos : 0 < lmin + lmax := by linarith
  have hopt_pos : 0 < optimalChebyshevStep lmin lmax := div_pos (by norm_num) hsum_pos
  have hopt_lt : optimalChebyshevStep lmin lmax < 2 / lmax := by
    unfold optimalChebyshevStep; exact div_lt_div_of_pos_left (by norm_num) hlmax_pos (by linarith)
  have hatt : chebyshevRate lmin lmax (optimalChebyshevStep lmin lmax) =
      optimalChebyshevRate lmin lmax := by
    unfold chebyshevRate optimalChebyshevStep optimalChebyshevRate
    have h1 : 1 - 2 / (lmin + lmax) * lmin = (lmax - lmin) / (lmax + lmin) := by
      field_simp [ne_of_gt hsum_pos]; ring
    have h2 : 1 - 2 / (lmin + lmax) * lmax = -((lmax - lmin) / (lmax + lmin)) := by
      field_simp [ne_of_gt hsum_pos]; ring
    have hnn : 0 ≤ (lmax - lmin) / (lmax + lmin) := div_nonneg (by linarith) (by linarith)
    rw [h1, h2, abs_neg, abs_of_nonneg hnn, max_self]
  have hlb : ∀ η : ℝ, optimalChebyshevRate lmin lmax ≤ chebyshevRate lmin lmax η := by
    intro η; unfold optimalChebyshevRate chebyshevRate
    have hcomb : lmax - lmin = lmax * (1 - η * lmin) + lmin * (η * lmax - 1) := by ring
    have h1 : 1 - η * lmin ≤ max |1 - η * lmin| |1 - η * lmax| :=
      le_trans (le_abs_self _) (le_max_left _ _)
    have h2 : η * lmax - 1 ≤ max |1 - η * lmin| |1 - η * lmax| := by
      have : -(1 - η * lmax) ≤ |1 - η * lmax| := neg_le_abs _
      have hm : |1 - η * lmax| ≤ max |1 - η * lmin| |1 - η * lmax| := le_max_right _ _
      linarith
    have hmul : lmax - lmin ≤ (lmax + lmin) * max |1 - η * lmin| |1 - η * lmax| := by nlinarith
    exact (div_le_iff₀ (by linarith : 0 < lmax + lmin)).mpr (by linarith)
  refine ⟨hopt_pos, hopt_lt, hatt, hlb, fun η => ⟨?_, fun h => h ▸ hatt⟩⟩
  intro heq
  unfold optimalChebyshevRate chebyshevRate at heq
  set ρ := (lmax - lmin) / (lmax + lmin)
  have hle1 : 1 - η * lmin ≤ ρ := by
    have : 1 - η * lmin ≤ max |1 - η * lmin| |1 - η * lmax| :=
      le_trans (le_abs_self _) (le_max_left _ _)
    linarith
  have hle2 : η * lmax - 1 ≤ ρ := by
    have : -(1 - η * lmax) ≤ |1 - η * lmax| := neg_le_abs _
    have hm : |1 - η * lmax| ≤ max |1 - η * lmin| |1 - η * lmax| := le_max_right _ _
    linarith
  have hsum_eq : lmax * (1 - η * lmin) + lmin * (η * lmax - 1) = (lmax + lmin) * ρ := by
    dsimp only [ρ]; field_simp [show lmax + lmin ≠ 0 by linarith]; ring
  have h1eq : 1 - η * lmin = ρ := by nlinarith
  have h2eq : η * lmax - 1 = ρ := by nlinarith
  unfold optimalChebyshevStep
  have hlin : η * (lmin + lmax) = 2 := by linarith
  exact eq_div_of_mul_eq (ne_of_gt hsum_pos) hlin

theorem optimalChebyshevRate_eq_condition_ratio {lmin lmax : ℝ} (hl1 : 0 < lmin) (hle : lmin ≤ lmax) :
    optimalChebyshevRate lmin lmax = ((lmax / lmin) - 1) / ((lmax / lmin) + 1) := by
  unfold optimalChebyshevRate
  have hl1_ne : lmin ≠ 0 := ne_of_gt hl1
  have hden1 : lmax + lmin ≠ 0 := by linarith
  have hden2 : lmax / lmin + 1 ≠ 0 := by
    have : 0 < lmax / lmin := div_pos (lt_of_lt_of_le hl1 hle) hl1; linarith
  field_simp [hl1_ne, hden1, hden2]

end ConsensusAndChebyshev

section ForcedSheafFlow

variable {V E : Type*} [Fintype V] [Fintype E] {G : DirGraph V E}

/-- One step of inhomogeneous gradient descent on `(1/2) ‖δ₀ φ - ω‖²`. -/
noncomputable def forcedSheafStep (F : CellularSheaf G) (ω : C1 F) (η : ℝ) (φ : C0 F) : C0 F :=
  φ - η • (sheafLaplacian F φ - δ0Adjoint F ω)

theorem forcedSheafStep_sub_pot (F : CellularSheaf G) {ω : C1 F} {φstar : C0 F} {h : C1 F}
    (hdecomp : ω = δ0 F φstar + h) (hh : h ∈ Harmonic1 F) (η : ℝ) (φ : C0 F) :
    forcedSheafStep F ω η φ - φstar = sheafStep F η (φ - φstar) := by
  have hharm0 : δ0Adjoint F h = 0 := LinearMap.mem_ker.mp hh
  have hadj : δ0Adjoint F ω = sheafLaplacian F φstar := by
    rw [hdecomp, map_add, hharm0, add_zero]; rfl
  unfold forcedSheafStep sheafStep; rw [hadj]
  simp only [LinearMap.sub_apply, LinearMap.id_apply, LinearMap.smul_apply, map_sub, smul_sub]
  module

theorem forcedSheafFlow_sub_pot (F : CellularSheaf G) {ω : C1 F} {φstar : C0 F} {h : C1 F}
    (hdecomp : ω = δ0 F φstar + h) (hh : h ∈ Harmonic1 F) (η : ℝ) (φ₀ : C0 F) (t : ℕ) :
    (forcedSheafStep F ω η)^[t] φ₀ - φstar = (sheafStep F η)^[t] (φ₀ - φstar) := by
  induction t with
  | zero => rfl
  | succ t ih =>
      rw [Function.iterate_succ_apply', Function.iterate_succ_apply',
        forcedSheafStep_sub_pot F hdecomp hh η _, ih]

theorem forcedSheafFlow_energy_split (F : CellularSheaf G) {ω : C1 F} {φstar : C0 F} {h : C1 F}
    (hdecomp : ω = δ0 F φstar + h) (hh : h ∈ Harmonic1 F) (η : ℝ) (φ₀ : C0 F) (t : ℕ) :
    ‖δ0 F ((forcedSheafStep F ω η)^[t] φ₀) - ω‖ ^ 2 =
      ‖h‖ ^ 2 + ‖δ0 F ((sheafStep F η)^[t] (φ₀ - φstar))‖ ^ 2 := by
  have hsymm : ‖δ0 F ((forcedSheafStep F ω η)^[t] φ₀) - ω‖ =
      ‖ω - δ0 F ((forcedSheafStep F ω η)^[t] φ₀)‖ := norm_sub_rev _ _
  rw [hsymm, (sheaf_hodge_min_l2 F hdecomp hh ((forcedSheafStep F ω η)^[t] φ₀)).1]
  have hneg : φstar - (forcedSheafStep F ω η)^[t] φ₀ =
      -((forcedSheafStep F ω η)^[t] φ₀ - φstar) := by abel
  rw [hneg, map_neg, norm_neg, forcedSheafFlow_sub_pot F hdecomp hh η φ₀ t]

theorem forcedSheafFlow_monotone_energy (F : CellularSheaf G) {lmin lmax η : ℝ}
    (hl1 : 0 < lmin) (hle : lmin ≤ lmax) (hη0 : 0 < η) (hηmax : η < 2 / lmax)
    (hgap : ∀ ψ ∈ (H0 F)ᗮ,
      lmin * ‖ψ‖ ^ 2 ≤ inner ℝ ψ (sheafLaplacian F ψ) ∧
      inner ℝ ψ (sheafLaplacian F ψ) ≤ lmax * ‖ψ‖ ^ 2)
    (ω : C1 F) (φ₀ : C0 F) (t : ℕ) :
    ‖δ0 F ((forcedSheafStep F ω η)^[t + 1] φ₀) - ω‖ ^ 2 ≤
      ‖δ0 F ((forcedSheafStep F ω η)^[t] φ₀) - ω‖ ^ 2 := by
  rcases sheaf_hodge_decomposition F ω with ⟨φstar, h, hdecomp, hh, _, _⟩
  rw [forcedSheafFlow_energy_split F hdecomp hh η φ₀ (t + 1),
    forcedSheafFlow_energy_split F hdecomp hh η φ₀ t,
    Function.iterate_succ_apply']
  have hlt1 : chebyshevRate lmin lmax η < 1 := chebyshevRate_lt_one hl1 hle hη0 hηmax
  have hnn : 0 ≤ chebyshevRate lmin lmax η := chebyshevRate_nonneg lmin lmax η
  have hsq1 : (chebyshevRate lmin lmax η) ^ 2 ≤ 1 := by nlinarith
  have hstep := sheafStep_dirichlet_energy_step F hη0.le hgap
    ((sheafStep F η)^[t] (φ₀ - φstar))
  have hle_prev : (chebyshevRate lmin lmax η) ^ 2 *
      ‖δ0 F ((sheafStep F η)^[t] (φ₀ - φstar))‖ ^ 2 ≤
      ‖δ0 F ((sheafStep F η)^[t] (φ₀ - φstar))‖ ^ 2 := by
    nlinarith [sq_nonneg ‖δ0 F ((sheafStep F η)^[t] (φ₀ - φstar))‖]
  linarith

theorem forcedSheafFlow_exp_decay_to_harmonic (F : CellularSheaf G) {lmin lmax η : ℝ}
    (hη : 0 ≤ η)
    (hgap : ∀ ψ ∈ (H0 F)ᗮ,
      lmin * ‖ψ‖ ^ 2 ≤ inner ℝ ψ (sheafLaplacian F ψ) ∧
      inner ℝ ψ (sheafLaplacian F ψ) ≤ lmax * ‖ψ‖ ^ 2)
    {ω : C1 F} {φstar : C0 F} {h : C1 F}
    (hdecomp : ω = δ0 F φstar + h) (hh : h ∈ Harmonic1 F)
    (φ₀ : C0 F) (t : ℕ) :
    ‖h‖ ^ 2 ≤ ‖δ0 F ((forcedSheafStep F ω η)^[t] φ₀) - ω‖ ^ 2 ∧
    ‖δ0 F ((forcedSheafStep F ω η)^[t] φ₀) - ω‖ ^ 2 ≤
      ‖h‖ ^ 2 + (chebyshevRate lmin lmax η) ^ (2 * t) * ‖δ0 F (φ₀ - φstar)‖ ^ 2 := by
  rw [forcedSheafFlow_energy_split F hdecomp hh η φ₀ t]
  constructor
  · linarith [sq_nonneg ‖δ0 F ((sheafStep F η)^[t] (φ₀ - φstar))‖]
  · linarith [sheafConsensus_dirichlet_energy_decay F hη hgap (φ₀ - φstar) t]

theorem forcedSheafFlow_tendsto_harmonic_energy (F : CellularSheaf G) {lmin lmax η : ℝ}
    (hl1 : 0 < lmin) (hle : lmin ≤ lmax) (hη0 : 0 < η) (hηmax : η < 2 / lmax)
    (hgap : ∀ ψ ∈ (H0 F)ᗮ,
      lmin * ‖ψ‖ ^ 2 ≤ inner ℝ ψ (sheafLaplacian F ψ) ∧
      inner ℝ ψ (sheafLaplacian F ψ) ≤ lmax * ‖ψ‖ ^ 2)
    {ω : C1 F} {φstar : C0 F} {h : C1 F}
    (hdecomp : ω = δ0 F φstar + h) (hh : h ∈ Harmonic1 F) (φ₀ : C0 F) :
    Tendsto (fun t => ‖δ0 F ((forcedSheafStep F ω η)^[t] φ₀) - ω‖ ^ 2) atTop (nhds (‖h‖ ^ 2)) := by
  have hlt1 : chebyshevRate lmin lmax η < 1 := chebyshevRate_lt_one hl1 hle hη0 hηmax
  have hnn : 0 ≤ chebyshevRate lmin lmax η := chebyshevRate_nonneg lmin lmax η
  have hsq_lt1 : (chebyshevRate lmin lmax η) ^ 2 < 1 := by nlinarith
  have hpow : Tendsto
      (fun t : ℕ => ‖h‖ ^ 2 + ((chebyshevRate lmin lmax η) ^ 2) ^ t * ‖δ0 F (φ₀ - φstar)‖ ^ 2)
      atTop (nhds (‖h‖ ^ 2 + 0 * ‖δ0 F (φ₀ - φstar)‖ ^ 2)) :=
    tendsto_const_nhds.add ((tendsto_pow_atTop_nhds_zero_of_lt_one (sq_nonneg _) hsq_lt1).mul_const _)
  rw [zero_mul, add_zero] at hpow
  refine tendsto_of_tendsto_of_tendsto_of_le_of_le tendsto_const_nhds hpow
    (fun t => (forcedSheafFlow_exp_decay_to_harmonic F hη0.le hgap hdecomp hh φ₀ t).1)
    (fun t => ?_)
  have h2 := (forcedSheafFlow_exp_decay_to_harmonic F hη0.le hgap hdecomp hh φ₀ t).2
  simpa only [pow_mul] using h2

/-- **Exact Cohomological Dichotomy (`H¹` Obstruction Theorem for Forced Sheaf Diffusion):**
Forced sheaf diffusion drives coboundary disagreement energy to `0` iff `[ω] = 0 ∈ H¹(G; F)`. -/
theorem forcedSheafFlow_converges_to_zero_iff_H1_zero (F : CellularSheaf G) {lmin lmax η : ℝ}
    (hl1 : 0 < lmin) (hle : lmin ≤ lmax) (hη0 : 0 < η) (hηmax : η < 2 / lmax)
    (hgap : ∀ ψ ∈ (H0 F)ᗮ,
      lmin * ‖ψ‖ ^ 2 ≤ inner ℝ ψ (sheafLaplacian F ψ) ∧
      inner ℝ ψ (sheafLaplacian F ψ) ≤ lmax * ‖ψ‖ ^ 2)
    (ω : C1 F) (φ₀ : C0 F) :
    Tendsto (fun t => ‖δ0 F ((forcedSheafStep F ω η)^[t] φ₀) - ω‖ ^ 2) atTop (nhds 0) ↔
      (Submodule.Quotient.mk ω : H1 F) = 0 := by
  rcases sheaf_hodge_decomposition F ω with ⟨φstar, h, hdecomp, hh, _, _⟩
  have htend := forcedSheafFlow_tendsto_harmonic_energy F hl1 hle hη0 hηmax hgap hdecomp hh φ₀
  constructor
  · intro ht0
    have hsq0 : ‖h‖ ^ 2 = 0 := tendsto_nhds_unique htend ht0
    have hh0 : h = 0 := norm_eq_zero.mp (sq_eq_zero_iff.mp hsq0)
    rw [Submodule.Quotient.mk_eq_zero]
    exact ⟨φstar, by rw [hdecomp, hh0, add_zero]⟩
  · intro hmk0
    rw [Submodule.Quotient.mk_eq_zero] at hmk0
    rcases hmk0 with ⟨ψ, hψ⟩
    have hmin := (sheaf_hodge_min_l2 F hdecomp hh ψ).2.1
    rw [hψ, sub_self, norm_zero, zero_pow two_ne_zero] at hmin
    have hsq0 : ‖h‖ ^ 2 = 0 := le_antisymm hmin (sq_nonneg _)
    rwa [hsq0] at htend

end ForcedSheafFlow

section SquareCycleWitness

/-- Lift a scalar 1-cochain `ω : Fin 4 → ℝ` on `squareGraph` to `C1 (constantSheaf squareGraph)`. -/
noncomputable def liftSquareCochain (ω : Fin 4 → ℝ) : C1 (constantSheaf squareGraph) :=
  (EuclideanSpace.equiv (Σ _ : Fin 4, Fin 1) ℝ).symm (fun p => ω p.1)

/-- **Exact `C₄` Constant-Sheaf Spectral Gap (`λ₁ = 2, λ_max = 4`, `η* = 1/3`, rate `1/3`).** -/
theorem squareConstantSheaf_spectral_gap :
    let F := constantSheaf squareGraph
    (∀ φ ∈ (H0 F)ᗮ,
      2 * ‖φ‖ ^ 2 ≤ inner ℝ φ (sheafLaplacian F φ) ∧
      inner ℝ φ (sheafLaplacian F φ) ≤ 4 * ‖φ‖ ^ 2) ∧
    optimalChebyshevStep 2 4 = (1 : ℝ) / 3 ∧
    optimalChebyshevRate 2 4 = (1 : ℝ) / 3 := by
  intro F
  refine ⟨fun φ hortho => ?_, by norm_num [optimalChebyshevStep], by norm_num [optimalChebyshevRate]⟩
  let oneVec : C0 F := (EuclideanSpace.equiv (Σ _ : Fin 2 × Fin 2, Fin 1) ℝ).symm (fun _ => 1)
  have hone_H0 : oneVec ∈ H0 F := by rw [mem_H0_iff_agree]; intro e; funext i; rfl
  have hsum0 :
      φ ⟨(0, 0), 0⟩ + φ ⟨(0, 1), 0⟩ + φ ⟨(1, 1), 0⟩ + φ ⟨(1, 0), 0⟩ = 0 := by
    have h0 : inner ℝ oneVec φ = 0 := (Submodule.mem_orthogonal (H0 F) φ).mp hortho oneVec hone_H0
    rw [EuclideanSpace.inner_eq_star_dotProduct] at h0
    simp only [dotProduct, star_trivial, Fintype.sum_sigma, Fintype.sum_prod_type,
      Fin.sum_univ_two, F, constantSheaf, Fin.sum_univ_one, oneVec] at h0
    change (φ ⟨(0, 0), 0⟩ * 1 + φ ⟨(0, 1), 0⟩ * 1) +
        (φ ⟨(1, 0), 0⟩ * 1 + φ ⟨(1, 1), 0⟩ * 1) = 0 at h0
    linarith
  have hnorm_sq :
      ‖φ‖ ^ 2 = (φ ⟨(0, 0), 0⟩) ^ 2 + (φ ⟨(0, 1), 0⟩) ^ 2 +
        (φ ⟨(1, 1), 0⟩) ^ 2 + (φ ⟨(1, 0), 0⟩) ^ 2 := by
    rw [EuclideanSpace.norm_sq_eq]
    simp only [Fintype.sum_sigma, Fintype.sum_prod_type, Fin.sum_univ_two,
      F, constantSheaf, Fin.sum_univ_one, Real.norm_eq_abs, sq_abs]
    ring
  have hdir_sq :
      inner ℝ φ (sheafLaplacian F φ) =
        (φ ⟨(0, 1), 0⟩ - φ ⟨(0, 0), 0⟩) ^ 2 +
        (φ ⟨(1, 1), 0⟩ - φ ⟨(0, 1), 0⟩) ^ 2 +
        (φ ⟨(1, 0), 0⟩ - φ ⟨(1, 1), 0⟩) ^ 2 +
        (φ ⟨(0, 0), 0⟩ - φ ⟨(1, 0), 0⟩) ^ 2 := by
    rw [(sheafLaplacian_psd F φ).1, EuclideanSpace.norm_sq_eq]
    simp only [Fintype.sum_sigma, Fin.sum_univ_four, F, constantSheaf, Fin.sum_univ_one,
      Real.norm_eq_abs, sq_abs]
    change (δ0 F φ ⟨0, 0⟩) ^ 2 + (δ0 F φ ⟨1, 0⟩) ^ 2 + (δ0 F φ ⟨2, 0⟩) ^ 2 + (δ0 F φ ⟨3, 0⟩) ^ 2 = _
    rfl
  rw [hnorm_sq, hdir_sq]
  set a := φ ⟨(0, 0), 0⟩
  set b := φ ⟨(0, 1), 0⟩
  set c := φ ⟨(1, 1), 0⟩
  set d := φ ⟨(1, 0), 0⟩
  have hbd : b + d = -(a + c) := by linarith
  have hid : (b - a) ^ 2 + (c - b) ^ 2 + (d - c) ^ 2 + (a - d) ^ 2 =
      2 * (a ^ 2 + b ^ 2 + c ^ 2 + d ^ 2) + 2 * (a + c) ^ 2 := by
    linear_combination -2 * (a + c) * hbd
  have hup : 2 * (a + c) ^ 2 ≤ 2 * (a ^ 2 + b ^ 2 + c ^ 2 + d ^ 2) := by
    have h1 : (a + c) ^ 2 + (b + d) ^ 2 = 2 * (a + c) ^ 2 := by rw [hbd, neg_sq]; ring
    nlinarith [sq_nonneg (a - c), sq_nonneg (b - d)]
  constructor <;> nlinarith [sq_nonneg (a + c)]

/-- **Forced-Flow `H¹` Obstruction Floor on `C₄`:**
Optimal-Chebyshev forced sheaf diffusion (`η* = 1/3`) drives coboundary fitting energy to the
exact 4-cycle Hodge obstruction floor `(T 1 1 - T 0 1 - T 1 0 + T 0 0)² / 4`. -/
theorem squareConstantSheaf_forced_flow_floor (T : Fin 2 → Fin 2 → ℝ)
    (φ₀ : C0 (constantSheaf squareGraph)) :
    let F := constantSheaf squareGraph
    let ω := liftSquareCochain (squareCochain T)
    let curlSq := (T 1 1 - T 0 1 - T 1 0 + T 0 0) ^ 2 / 4
    Tendsto (fun t => ‖δ0 F ((forcedSheafStep F ω ((1 : ℝ) / 3))^[t] φ₀) - ω‖ ^ 2)
      atTop (nhds curlSq) ∧
    (∀ t : ℕ, curlSq ≤ ‖δ0 F ((forcedSheafStep F ω ((1 : ℝ) / 3))^[t] φ₀) - ω‖ ^ 2) := by
  intro F ω curlSq
  rcases squareCochain_exact_harmonic_energy T with ⟨φpot, harm, hdec, hharm, henergy⟩
  let φstar : C0 F :=
    (EuclideanSpace.equiv (Σ _ : Fin 2 × Fin 2, Fin 1) ℝ).symm (fun p => φpot p.1)
  let hVec : C1 F := liftSquareCochain harm
  have hdecomp : ω = δ0 F φstar + hVec := by
    ext ⟨e, i⟩; fin_cases i
    change squareCochain T e = δ0 F φstar ⟨e, 0⟩ + harm e
    rw [constantSheaf_δ0_eq_d0]; exact congrFun hdec e
  have hh_mem : hVec ∈ Harmonic1 F := by
    rw [harmonic1_eq_range_ortho, Submodule.mem_orthogonal]
    rintro _ ⟨ψ, rfl⟩
    rw [EuclideanSpace.inner_eq_star_dotProduct]
    simp only [dotProduct, star_trivial, Fintype.sum_sigma, F, constantSheaf, Fin.sum_univ_one]
    have hinner : (∑ e : Fin 4, hVec ⟨e, 0⟩ * δ0 F ψ ⟨e, 0⟩) =
        inner1 (fun _ : Fin 4 => (1 : ℝ)) (d0 squareGraph (fun v => ψ ⟨v, 0⟩)) harm := by
      unfold inner1
      refine Finset.sum_congr rfl fun e _ => ?_
      change harm e * δ0 F ψ ⟨e, 0⟩ = 1 * d0 squareGraph (fun v => ψ ⟨v, 0⟩) e * harm e
      rw [constantSheaf_δ0_eq_d0]; ring
    rw [hinner]
    exact inner_exact_harmonic_zero squareGraph (fun _ => 1) (fun v => ψ ⟨v, 0⟩) hharm
  have hh_norm : ‖hVec‖ ^ 2 = curlSq := by
    rw [EuclideanSpace.norm_sq_eq]
    simp only [Fintype.sum_sigma, F, constantSheaf, Fin.sum_univ_one, Real.norm_eq_abs, sq_abs]
    have heq : (∑ e : Fin 4, (hVec ⟨e, 0⟩) ^ 2) = energy (fun _ : Fin 4 => (1 : ℝ)) harm := by
      rw [energy_eq_sum_sq]
      refine Finset.sum_congr rfl fun e _ => ?_
      change (harm e) ^ 2 = 1 * (harm e) ^ 2; ring
    rw [heq, henergy]
  have hgap := squareConstantSheaf_spectral_gap.1
  have htend := forcedSheafFlow_tendsto_harmonic_energy F (lmin := 2) (lmax := 4)
    (η := (1 : ℝ) / 3) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    hgap hdecomp hh_mem φ₀
  rw [hh_norm] at htend
  refine ⟨htend, fun t => ?_⟩
  have hlb := (forcedSheafFlow_exp_decay_to_harmonic F (lmin := 2) (lmax := 4)
    (η := (1 : ℝ) / 3) (by norm_num) hgap hdecomp hh_mem φ₀ t).1
  rwa [hh_norm] at hlb

end SquareCycleWitness

/-! ## Section 5: Oversmoothing-vs-Bottleneck Dichotomy & Barbell Graph Witnesses -/

section SheafOversmoothingDichotomy

variable {V E : Type*} [Fintype V] [DecidableEq V] [Fintype E]

/-- Lift a scalar vertex function `f : V → ℝ` to a 0-cochain in `C0 (constantSheaf G)`. -/
noncomputable def lift0 (G : DirGraph V E) (f : V → ℝ) : C0 (constantSheaf G) :=
  (EuclideanSpace.equiv (Σ _ : V, Fin 1) ℝ).symm (fun p => f p.1)

/-- Extract the underlying scalar vertex function from `φ : C0 (constantSheaf G)`. -/
noncomputable def unlift0 {G : DirGraph V E} (φ : C0 (constantSheaf G)) (v : V) : ℝ :=
  (EuclideanSpace.equiv (Σ _ : V, Fin 1) ℝ φ) ⟨v, 0⟩

omit [Fintype V] [DecidableEq V] [Fintype E] in
@[simp] theorem unlift0_lift0 (G : DirGraph V E) (f : V → ℝ) (v : V) :
    unlift0 (lift0 G f) v = f v := by
  simp [unlift0, lift0]

omit [DecidableEq V] [Fintype E] in
theorem norm_sq_eq_sum_unlift0 {G : DirGraph V E} (φ : C0 (constantSheaf G)) :
    ‖φ‖ ^ 2 = ∑ v : V, (unlift0 φ v) ^ 2 := by
  rw [EuclideanSpace.norm_sq_eq]
  change (∑ p : (Σ _ : V, Fin 1), ‖(EuclideanSpace.equiv (Σ _ : V, Fin 1) ℝ φ) p‖ ^ 2) = _
  rw [Fintype.sum_sigma]
  exact Finset.sum_congr rfl fun v _ => by rw [Fin.sum_univ_one, Real.norm_eq_abs, sq_abs]; rfl

omit [DecidableEq V] in
theorem inner_sheafLaplacian_constantSheaf (G : DirGraph V E) (φ : C0 (constantSheaf G)) :
    inner ℝ φ (sheafLaplacian (constantSheaf G) φ) =
      dirichletEnergy G (fun _ => 1) (unlift0 φ) := by
  rw [(sheafLaplacian_psd (constantSheaf G) φ).1, EuclideanSpace.norm_sq_eq]
  change (∑ p : (Σ _ : E, Fin 1), ‖(EuclideanSpace.equiv (Σ _ : E, Fin 1) ℝ (δ0 (constantSheaf G) φ)) p‖ ^ 2) = _
  rw [Fintype.sum_sigma]; unfold dirichletEnergy
  exact Finset.sum_congr rfl fun e _ => by rw [Fin.sum_univ_one, Real.norm_eq_abs, sq_abs, one_mul]; rfl

omit [DecidableEq V] [Fintype E] in
theorem sum_unlift0_eq_zero_of_mem_H0_ortho (G : DirGraph V E) {φ : C0 (constantSheaf G)}
    (hortho : φ ∈ (H0 (constantSheaf G))ᗮ) :
    (∑ v : V, unlift0 φ v) = 0 := by
  let oneVec : C0 (constantSheaf G) := lift0 G (fun _ => 1)
  have hone : oneVec ∈ H0 (constantSheaf G) := (mem_H0_iff_agree _ _).mpr fun e => by
    ext i; simp [oneVec, lift0, constantSheaf, stalkAt]
  have hinner : inner ℝ oneVec φ = 0 :=
    (Submodule.mem_orthogonal (H0 (constantSheaf G)) φ).mp hortho oneVec hone
  rw [EuclideanSpace.inner_eq_star_dotProduct] at hinner
  change (∑ p : (Σ _ : V, Fin 1), (EuclideanSpace.equiv (Σ _ : V, Fin 1) ℝ φ) p *
      (EuclideanSpace.equiv (Σ _ : V, Fin 1) ℝ oneVec) p) = 0 at hinner
  rw [Fintype.sum_sigma] at hinner
  rw [show (∑ v : V, unlift0 φ v) = ∑ v : V, ∑ i : Fin 1,
      (EuclideanSpace.equiv (Σ _ : V, Fin 1) ℝ φ) ⟨v, i⟩ *
        (EuclideanSpace.equiv (Σ _ : V, Fin 1) ℝ oneVec) ⟨v, i⟩ from
    Finset.sum_congr rfl fun v _ => by rw [Fin.sum_univ_one]; simp [oneVec, lift0, unlift0], hinner]

private lemma degNormSq_unlift0_of_reg (G : DirGraph V E) {d : ℝ}
    (hreg : ∀ v : V, deg G (fun _ => 1) v = d) (φ : C0 (constantSheaf G)) :
    degNormSq G (fun _ => 1) (unlift0 φ) = d * ‖φ‖ ^ 2 := by
  rw [norm_sq_eq_sum_unlift0, Finset.mul_sum]
  exact Finset.sum_congr rfl fun v _ => by rw [hreg v]

/-- **Cheeger Spectral-Gap Bracket on `constantSheaf G` for Any `d`-Regular Graph.** -/
theorem constantSheaf_cheeger_spectral_gap (G : DirGraph V E) {d hG : ℝ}
    (hh : 0 ≤ hG)
    (hreg : ∀ v : V, deg G (fun _ => 1) v = d)
    (hcond : ∀ S : Finset V, 0 < vol G (fun _ => 1) S →
      vol G (fun _ => 1) S ≤ vol G (fun _ => 1) Finset.univ / 2 →
      hG * vol G (fun _ => 1) S ≤ cut G (fun _ => 1) S)
    {φ : C0 (constantSheaf G)} (hortho : φ ∈ (H0 (constantSheaf G))ᗮ) :
    (d * hG ^ 2 / 2) * ‖φ‖ ^ 2 ≤ inner ℝ φ (sheafLaplacian (constantSheaf G) φ) ∧
    inner ℝ φ (sheafLaplacian (constantSheaf G) φ) ≤ (2 * d) * ‖φ‖ ^ 2 := by
  have hW : ∀ _e : E, (0 : ℝ) ≤ 1 := fun _ => zero_le_one
  have hdn := degNormSq_unlift0_of_reg G hreg φ
  have hdeg_ortho : degInner G (fun _ => 1) (unlift0 φ) (fun _ => 1) = 0 := by
    unfold degInner
    calc ∑ v : V, deg G (fun _ => 1) v * unlift0 φ v * 1
        = d * ∑ v : V, unlift0 φ v := by rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun v _ => by rw [hreg v]; ring
      _ = 0 := by rw [sum_unlift0_eq_zero_of_mem_H0_ortho G hortho, mul_zero]
  rw [inner_sheafLaplacian_constantSheaf]
  constructor
  · have hlow := cheeger_lower_bound G hW hh hcond (unlift0 φ) hdeg_ortho
    rw [hdn] at hlow; linarith
  · have hhi := dirichletEnergy_le_two_degNormSq G hW (unlift0 φ)
    rw [hdn] at hhi; linarith

/-- **Oversmoothing Ceiling for High-Conductance Expanders:**
On any `d`-regular graph with Cheeger constant `h_G ∈ [0, 1]` and `0 ≤ η ≤ 1 / (2 d)`, discrete
constant-sheaf diffusion oversmooths every signal exponentially at rate at most
`(1 - η d h_G² / 2)^t`. -/
theorem cheeger_expander_oversmoothing (G : DirGraph V E) {d hG η : ℝ}
    (hd : 0 < d) (hh0 : 0 ≤ hG) (hh1 : hG ≤ 1) (hη0 : 0 ≤ η) (hη1 : η ≤ 1 / (2 * d))
    (hreg : ∀ v : V, deg G (fun _ => 1) v = d)
    (hcond : ∀ S : Finset V, 0 < vol G (fun _ => 1) S →
      vol G (fun _ => 1) S ≤ vol G (fun _ => 1) Finset.univ / 2 →
      hG * vol G (fun _ => 1) S ≤ cut G (fun _ => 1) S)
    (φ : C0 (constantSheaf G)) (t : ℕ) :
    ‖(sheafStep (constantSheaf G) η)^[t] φ - projH0 (constantSheaf G) φ‖ ≤
      (1 - η * d * hG ^ 2 / 2) ^ t * ‖φ - projH0 (constantSheaf G) φ‖ := by
  have hconv := sheafConsensus_exp_convergence (constantSheaf G) hη0
    (fun ψ hψ => constantSheaf_cheeger_spectral_gap G hh0 hreg hcond hψ) φ t
  have hrate : chebyshevRate (d * hG ^ 2 / 2) (2 * d) η = 1 - η * d * hG ^ 2 / 2 := by
    unfold chebyshevRate
    have hprod : η * (2 * d) ≤ 1 := by linarith [(le_div_iff₀ (by linarith : 0 < 2 * d)).mp hη1]
    have h1 : 0 ≤ 1 - η * (2 * d) := by linarith
    have h2 : 1 - η * (2 * d) ≤ 1 - η * (d * hG ^ 2 / 2) := by
      have hhsq : hG ^ 2 ≤ 1 := by nlinarith
      have := mul_le_mul_of_nonneg_left (show d * hG ^ 2 / 2 ≤ 2 * d by nlinarith) hη0; linarith
    rw [abs_of_nonneg (le_trans h1 h2), abs_of_nonneg h1, max_eq_left h2]; ring
  rwa [hrate] at hconv

/-- **Bottleneck Slow-Decay Floor (via Eigenvalue Jensen):**
On any `d`-regular graph admitting a nontrivial cut `S` of conductance `φ(S) ≤ ε`, the
cut-indicator mode decays no faster than `(1 - 2 η d ε)^t` for every `t : ℕ`. -/
theorem cheeger_bottleneck_slow_mode (G : DirGraph V E) {d ε η : ℝ} {S : Finset V}
    (hd : 0 < d) (hη0 : 0 ≤ η) (hη1 : η ≤ 1 / (2 * d)) (hstep : 2 * η * d * ε ≤ 1)
    (hreg : ∀ v : V, deg G (fun _ => 1) v = d)
    (hS1 : 0 < S.card) (hS2 : S.card < Fintype.card V)
    (hcut : conductance G (fun _ => 1) S ≤ ε) :
    let F := constantSheaf G
    let ψ : C0 F := lift0 G (cutTestFn G (fun _ => 1) S)
    0 < ‖ψ‖ ∧
    (∑ v : V, unlift0 ψ v) = 0 ∧
    inner ℝ ψ (sheafLaplacian F ψ) ≤ 2 * d * ε * ‖ψ‖ ^ 2 ∧
    ∀ t : ℕ, (1 - 2 * η * d * ε) ^ t * ‖ψ‖ ≤ ‖(sheafStep F η)^[t] ψ‖ := by
  intro F ψ
  have hW : ∀ _e : E, (0 : ℝ) ≤ 1 := fun _ => zero_le_one
  have hvol_eq : ∀ T : Finset V, vol G (fun _ => 1) T = (T.card : ℝ) * d := fun T => by
    unfold vol; rw [Finset.sum_congr rfl fun v _ => hreg v]; simp
  have hvolS : 0 < vol G (fun _ => 1) S := by rw [hvol_eq]; exact mul_pos (Nat.cast_pos.mpr hS1) hd
  have hvolSc : 0 < vol G (fun _ => 1) Sᶜ := by
    rw [hvol_eq]
    have hcard_c : 0 < Sᶜ.card := by have := Finset.card_add_card_compl S; omega
    exact mul_pos (Nat.cast_pos.mpr hcard_c) hd
  have hdeg_norm : degNormSq G (fun _ => 1) (cutTestFn G (fun _ => 1) S) = d * ‖ψ‖ ^ 2 := by
    simpa only [show unlift0 ψ = cutTestFn G (fun _ => 1) S from funext fun v => unlift0_lift0 G _ v] using
      degNormSq_unlift0_of_reg G hreg ψ
  have hdn_pos : 0 < degNormSq G (fun _ => 1) (cutTestFn G (fun _ => 1) S) := by
    rw [cutTestFn_degNormSq]; exact mul_pos (mul_pos hvolS hvolSc) (by linarith [vol_add_vol_compl G (fun _ => 1) S])
  have hnorm_sq_pos : 0 < ‖ψ‖ ^ 2 := pos_of_mul_pos_right (hdeg_norm ▸ hdn_pos) hd.le
  have hnorm_pos : 0 < ‖ψ‖ := by nlinarith [norm_nonneg ψ]
  have hsum_zero : (∑ v : V, unlift0 ψ v) = 0 := by
    have hmul : d * (∑ v : V, unlift0 ψ v) = 0 := by
      rw [Finset.mul_sum, show (∑ v : V, d * unlift0 ψ v) = degInner G (fun _ => 1) (cutTestFn G (fun _ => 1) S) (fun _ => 1) from
        Finset.sum_congr rfl fun v _ => by rw [hreg v, unlift0_lift0]; ring]
      exact cutTestFn_deg_ortho G (fun _ => 1) S
    exact (mul_eq_zero.mp hmul).resolve_left hd.ne'
  have hquad_le : inner ℝ ψ (sheafLaplacian F ψ) ≤ 2 * d * ε * ‖ψ‖ ^ 2 := by
    have hray : dirichletEnergy G (fun _ => 1) (cutTestFn G (fun _ => 1) S) /
        degNormSq G (fun _ => 1) (cutTestFn G (fun _ => 1) S) ≤ 2 * ε :=
      le_trans (cutTestFn_rayleigh_le_two_conductance G hW S hvolS hvolSc) (by linarith)
    have hdir := (div_le_iff₀ hdn_pos).mp hray
    rw [inner_sheafLaplacian_constantSheaf, show unlift0 ψ = cutTestFn G (fun _ => 1) S from funext fun v => unlift0_lift0 G _ v]
    rw [hdeg_norm] at hdir; linarith
  refine ⟨hnorm_pos, hsum_zero, hquad_le, fun t => ?_⟩
  have hμ_le : ∀ i : Fin (Module.finrank ℝ (C0 F)), sheafEigenvalues F i ≤ 2 * d := fun i => by
    have hnorm1 : ‖sheafEigenbasis F i‖ = 1 := (sheafEigenbasis F).orthonormal.1 i
    have hinner : inner ℝ (sheafEigenbasis F i) (sheafLaplacian F (sheafEigenbasis F i)) = sheafEigenvalues F i := by
      rw [sheafLaplacian_apply_eigenbasis, real_inner_smul_right, real_inner_self_eq_norm_sq, hnorm1]; ring
    have hdn := degNormSq_unlift0_of_reg G hreg (sheafEigenbasis F i)
    rw [hnorm1] at hdn
    have hup := dirichletEnergy_le_two_degNormSq G hW (unlift0 (sheafEigenbasis F i))
    rw [← hinner, inner_sheafLaplacian_constantSheaf]; linarith
  have hx_nn : ∀ i, 0 ≤ 1 - η * sheafEigenvalues F i := fun i => by
    have hprod : η * (2 * d) ≤ 1 := by linarith [(le_div_iff₀ (by linarith : 0 < 2 * d)).mp hη1]
    have := mul_le_mul_of_nonneg_left (hμ_le i) hη0; linarith
  let p : Fin (Module.finrank ℝ (C0 F)) → ℝ := fun i => ((sheafEigenbasis F).repr ψ i) ^ 2 / ‖ψ‖ ^ 2
  have hp_sum : ∑ i, p i = 1 := by
    dsimp only [p]; rw [← Finset.sum_div, ← norm_sq_eq_sum_eigenbasis, div_self hnorm_sq_pos.ne']
  have hjensen := (convexOn_pow t).map_sum_le (fun i _ => div_nonneg (sq_nonneg _) hnorm_sq_pos.le)
    hp_sum (fun i _ => Set.mem_Ici.mpr (hx_nn i))
  have hlhs_eq : (∑ i, p i • (1 - η * sheafEigenvalues F i)) = 1 - η * (inner ℝ ψ (sheafLaplacian F ψ) / ‖ψ‖ ^ 2) := by
    simp only [smul_eq_mul, p]; rw [inner_sheafLaplacian_eq_sum_eigenbasis]
    have hsplit : ∑ i, ((sheafEigenbasis F).repr ψ i) ^ 2 / ‖ψ‖ ^ 2 * (1 - η * sheafEigenvalues F i) =
        (∑ i, ((sheafEigenbasis F).repr ψ i) ^ 2) / ‖ψ‖ ^ 2 -
        η * ((∑ i, sheafEigenvalues F i * ((sheafEigenbasis F).repr ψ i) ^ 2) / ‖ψ‖ ^ 2) := by
      rw [Finset.sum_div, Finset.sum_div, Finset.mul_sum, ← Finset.sum_sub_distrib]
      exact Finset.sum_congr rfl fun i _ => by ring
    rw [hsplit, ← norm_sq_eq_sum_eigenbasis, div_self hnorm_sq_pos.ne']
  have hrhs_eq : (∑ i, p i • (1 - η * sheafEigenvalues F i) ^ t) = inner ℝ ψ ((sheafStep F η)^[t] ψ) / ‖ψ‖ ^ 2 := by
    simp only [smul_eq_mul, p]
    rw [← (sheafEigenbasis F).repr.inner_map_map ψ ((sheafStep F η)^[t] ψ), EuclideanSpace.inner_eq_star_dotProduct]
    simp only [dotProduct, star_trivial]; rw [Finset.sum_div]
    exact Finset.sum_congr rfl fun i _ => by rw [sheafStep_iter_repr_eigenbasis]; ring
  rw [hlhs_eq, hrhs_eq] at hjensen
  have hbase_le : 1 - 2 * η * d * ε ≤ 1 - η * (inner ℝ ψ (sheafLaplacian F ψ) / ‖ψ‖ ^ 2) := by
    have := mul_le_mul_of_nonneg_left ((div_le_iff₀ hnorm_sq_pos).mpr hquad_le) hη0; linarith
  have hinner_ge : (1 - 2 * η * d * ε) ^ t * ‖ψ‖ ^ 2 ≤ inner ℝ ψ ((sheafStep F η)^[t] ψ) :=
    (le_div_iff₀ hnorm_sq_pos).mp (le_trans (pow_le_pow_left₀ (by linarith) hbase_le t) hjensen)
  have hcs := le_trans (le_abs_self _) (abs_real_inner_le_norm ψ ((sheafStep F η)^[t] ψ))
  exact le_of_mul_le_mul_right (by nlinarith : ((1 - 2 * η * d * ε) ^ t * ‖ψ‖) * ‖ψ‖ ≤ ‖(sheafStep F η)^[t] ψ‖ * ‖ψ‖) hnorm_pos

/-- Unweighted 3-regular 8-vertex 2-community barbell graph (`12` edges). -/
def barbell8 : DirGraph (Fin 8) (Fin 12) where
  src
    | ⟨0, _⟩ => 0 | ⟨1, _⟩ => 0 | ⟨2, _⟩ => 1 | ⟨3, _⟩ => 1 | ⟨4, _⟩ => 2
    | ⟨5, _⟩ => 4 | ⟨6, _⟩ => 4 | ⟨7, _⟩ => 5 | ⟨8, _⟩ => 5 | ⟨9, _⟩ => 6
    | ⟨10, _⟩ => 0 | ⟨11, _⟩ => 1
  tgt
    | ⟨0, _⟩ => 2 | ⟨1, _⟩ => 3 | ⟨2, _⟩ => 2 | ⟨3, _⟩ => 3 | ⟨4, _⟩ => 3
    | ⟨5, _⟩ => 6 | ⟨6, _⟩ => 7 | ⟨7, _⟩ => 6 | ⟨8, _⟩ => 7 | ⟨9, _⟩ => 7
    | ⟨10, _⟩ => 4 | ⟨11, _⟩ => 5

theorem barbell8_three_regular (v : Fin 8) : deg barbell8 (fun _ => 1) v = 3 := by
  fin_cases v <;> simp [deg, barbell8, Fin.sum_univ_succ] <;> norm_num

/-- Left community `S = {0, 1, 2, 3}` of `barbell8`. -/
def barbell8Left : Finset (Fin 8) := {0, 1, 2, 3}

theorem barbell8_cut_conductance :
    vol barbell8 (fun _ => 1) barbell8Left = 12 ∧
    vol barbell8 (fun _ => 1) barbell8Leftᶜ = 12 ∧
    cut barbell8 (fun _ => 1) barbell8Left = 2 ∧
    conductance barbell8 (fun _ => 1) barbell8Left = (1 : ℝ) / 6 := by
  have hv1 : vol barbell8 (fun _ => 1) barbell8Left = 12 := by
    unfold vol; rw [Finset.sum_congr rfl fun v _ => barbell8_three_regular v, Finset.sum_const,
      show barbell8Left.card = 4 by decide]; norm_num
  have hv_tot : vol barbell8 (fun _ => 1) Finset.univ = 24 := by
    unfold vol; rw [Finset.sum_congr rfl fun v _ => barbell8_three_regular v, Finset.sum_const,
      Finset.card_univ, Fintype.card_fin]; norm_num
  have hv2 : vol barbell8 (fun _ => 1) barbell8Leftᶜ = 12 := by linarith [vol_add_vol_compl barbell8 (fun _ => 1) barbell8Left]
  have hcut : cut barbell8 (fun _ => 1) barbell8Left = 2 := by
    unfold cut
    rw [Finset.sum_congr rfl fun e _ => show
        (if (barbell8.src e ∈ barbell8Left ∧ barbell8.tgt e ∉ barbell8Left) ∨
            (barbell8.tgt e ∈ barbell8Left ∧ barbell8.src e ∉ barbell8Left)
          then (1 : ℝ) else 0) = if e = 10 ∨ e = 11 then 1 else 0 by fin_cases e <;> simp [barbell8, barbell8Left]]
    simp only [Finset.sum_boole, show (Finset.univ.filter fun e : Fin 12 => e = 10 ∨ e = 11).card = 2 by decide]
    norm_num
  exact ⟨hv1, hv2, hcut, by unfold conductance; rw [hv1, hv2, hcut, min_self]; norm_num⟩

theorem barbell8_cheeger_le_one_sixth :
    ∃ hne : (nontrivialCuts barbell8 (fun _ => 1)).Nonempty,
      cheegerConst barbell8 (fun _ => 1) hne ≤ (1 : ℝ) / 6 := by
  have hbc := barbell8_cut_conductance
  have hv_tot : vol barbell8 (fun _ => 1) Finset.univ = 24 := by
    linarith [vol_add_vol_compl barbell8 (fun _ => 1) barbell8Left, hbc.1, hbc.2.1]
  have hmem : barbell8Left ∈ nontrivialCuts barbell8 (fun _ => 1) :=
    Finset.mem_filter.mpr ⟨Finset.mem_univ _, by linarith [hbc.1], by linarith [hbc.1]⟩
  exact ⟨⟨barbell8Left, hmem⟩, hbc.2.2.2 ▸ cheegerConst_le_conductance barbell8 (fun _ => 1)
    ⟨barbell8Left, hmem⟩ (by linarith [hbc.1]) (by linarith [hbc.1])⟩

/-- **Non-Vacuous 2-Community Barbell Bottleneck Slow-Decay Certificate (`barbell8`).** -/
theorem barbell8_bottleneck_slow_decay :
    let F := constantSheaf barbell8
    let ψ : C0 F := lift0 barbell8 (cutTestFn barbell8 (fun _ => 1) barbell8Left)
    0 < ‖ψ‖ ∧
    ψ ∈ (H0 F)ᗮ ∧
    ∀ t : ℕ, ((5 : ℝ) / 6) ^ t * ‖ψ‖ ≤ ‖(sheafStep F ((1 : ℝ) / 6))^[t] ψ - projH0 F ψ‖ := by
  intro F ψ
  have hbc := barbell8_cut_conductance
  have hcard : barbell8Left.card = 4 := by decide
  have hbot := cheeger_bottleneck_slow_mode barbell8 (d := 3) (ε := (1 : ℝ) / 6) (η := (1 : ℝ) / 6)
    (S := barbell8Left) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    barbell8_three_regular (by omega) (by rw [hcard, Fintype.card_fin]; omega) hbc.2.2.2.le
  have hψ_ortho : ψ ∈ (H0 F)ᗮ := by
    rw [Submodule.mem_orthogonal]
    intro φ hφ
    have hedge : ∀ e : Fin 12, unlift0 φ (barbell8.src e) = unlift0 φ (barbell8.tgt e) := fun e =>
      (congrFun ((mem_H0_iff_agree _ _).mp hφ e) ⟨0, Nat.zero_lt_one⟩).symm
    have h02 := hedge 0; have h03 := hedge 1; have h12 := hedge 2
    have h04 := hedge 10; have h15 := hedge 11; have h46 := hedge 5; have h47 := hedge 6
    dsimp only [barbell8] at h02 h03 h12 h04 h15 h46 h47
    have hconst : ∀ v : Fin 8, unlift0 φ v = unlift0 φ 0 := fun v => by
      fin_cases v
      · rfl
      · exact h12.trans h02.symm
      · exact h02.symm
      · exact h03.symm
      · exact h04.symm
      · exact h15.symm.trans (h12.trans h02.symm)
      · exact h46.symm.trans h04.symm
      · exact h47.symm.trans h04.symm
    rw [EuclideanSpace.inner_eq_star_dotProduct]
    change (∑ p : (Σ _ : Fin 8, Fin 1), (EuclideanSpace.equiv (Σ _ : Fin 8, Fin 1) ℝ ψ) p *
        (EuclideanSpace.equiv (Σ _ : Fin 8, Fin 1) ℝ φ) p) = 0
    rw [Fintype.sum_sigma, show (∑ v : Fin 8, ∑ i : Fin 1,
        (EuclideanSpace.equiv (Σ _ : Fin 8, Fin 1) ℝ ψ) ⟨v, i⟩ *
          (EuclideanSpace.equiv (Σ _ : Fin 8, Fin 1) ℝ φ) ⟨v, i⟩) =
        unlift0 φ 0 * ∑ v : Fin 8, unlift0 ψ v by
      rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun v _ => by
        rw [Fin.sum_univ_one]; change unlift0 ψ v * unlift0 φ v = _; rw [hconst v]; ring,
      hbot.2.1, mul_zero]
  refine ⟨hbot.1, hψ_ortho, fun t => ?_⟩
  rw [projH0_eq_zero_of_mem_ortho F hψ_ortho, sub_zero]
  have ht := hbot.2.2.2 t
  rwa [show (1 : ℝ) - 2 * ((1 : ℝ) / 6) * 3 * ((1 : ℝ) / 6) = (5 : ℝ) / 6 by norm_num] at ht

/-- Parametric weighted 2-community barbell edge weights on `squareGraph`. -/
def weightedBarbell4Weights (δ : ℝ) : Fin 4 → ℝ
  | ⟨0, _⟩ => 1
  | ⟨1, _⟩ => δ
  | ⟨2, _⟩ => 1
  | ⟨3, _⟩ => δ

/-- Left community `{(0,0), (0,1)}` on `squareGraph`. -/
def squareLeft : Finset (Fin 2 × Fin 2) := {(0, 0), (0, 1)}

/-- Exact degree, conductance `δ / (1 + δ)`, and Rayleigh quotient `2 δ / (1 + δ)` on the
parametric weighted 4-vertex barbell. -/
theorem weightedBarbell4_conductance_eq {δ : ℝ} (hδ : 0 < δ) :
    (∀ v : Fin 2 × Fin 2, deg squareGraph (weightedBarbell4Weights δ) v = 1 + δ) ∧
    conductance squareGraph (weightedBarbell4Weights δ) squareLeft = δ / (1 + δ) ∧
    rayleigh squareGraph (weightedBarbell4Weights δ)
      (cutTestFn squareGraph (weightedBarbell4Weights δ) squareLeft) = 2 * δ / (1 + δ) := by
  have hdeg : ∀ v : Fin 2 × Fin 2, deg squareGraph (weightedBarbell4Weights δ) v = 1 + δ := fun ⟨i, j⟩ => by
    fin_cases i <;> fin_cases j <;> (simp [deg, squareGraph, weightedBarbell4Weights, Fin.sum_univ_four]; try ring)
  have hv1 : vol squareGraph (weightedBarbell4Weights δ) squareLeft = 2 * (1 + δ) := by
    unfold vol; rw [Finset.sum_congr rfl fun v _ => hdeg v, Finset.sum_const,
      show squareLeft.card = 2 by decide, nsmul_eq_mul]; norm_num
  have hv_tot : vol squareGraph (weightedBarbell4Weights δ) Finset.univ = 4 * (1 + δ) := by
    unfold vol; rw [Finset.sum_congr rfl fun v _ => hdeg v, Finset.sum_const, Finset.card_univ,
      Fintype.card_prod, Fintype.card_fin, nsmul_eq_mul]; norm_num
  have hv2 : vol squareGraph (weightedBarbell4Weights δ) squareLeftᶜ = 2 * (1 + δ) := by
    linarith [vol_add_vol_compl squareGraph (weightedBarbell4Weights δ) squareLeft]
  have hcut : cut squareGraph (weightedBarbell4Weights δ) squareLeft = 2 * δ := by
    simp [cut, squareGraph, weightedBarbell4Weights, squareLeft, Fin.sum_univ_four]; ring
  have h1δ : (0 : ℝ) < 1 + δ := by linarith
  exact ⟨hdeg, by unfold conductance; rw [hv1, hv2, hcut, min_self]; field_simp [h1δ.ne'],
    by rw [cutTestFn_rayleigh_eq _ _ _ (by linarith) (by linarith), hv1, hv2, hcut]; field_simp [h1δ.ne']; ring⟩

end SheafOversmoothingDichotomy

end StandaloneProofs.DiscreteHodgeAndTransport.GraphCheegerExpansionAndSpectralOversmoothing
