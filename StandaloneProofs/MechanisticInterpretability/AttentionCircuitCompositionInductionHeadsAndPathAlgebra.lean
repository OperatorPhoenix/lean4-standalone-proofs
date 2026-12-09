import Mathlib

/-!
# Attention Circuit Composition, Induction Heads, Multi-Layer Path Algebra & Cross-Sublayer Routing

Standalone (`import Mathlib` only, `0 sorry`, standard axioms `{Classical.choice, Quot.sound, propext}`)
Lean 4 formalization of the algebra and geometry of multi-layer transformer attention circuits,
in-context bigram induction heads, arbitrary-depth residual path expansions, head-conditioned
cross-sublayer routing, and single- and multi-layer Attention-to-Bilinear-MLP composition with an
`O(L)` residual Kraus virtual-path firewall.

## Summary of Main Results
1. **2-Layer Attention Circuit Composition Algebra:**
   - Exact zero-residual 4-term 2-layer path expansion (`twoLayer_path_expansion_exact`) with
     independent per-head `GL(d_v)` OV gauge invariance (`twoLayer_path_ov_gl_gauge_invariant`).
   - Virtual-head Birkhoff–Dobrushin–Hodge double contraction
     `τ(A₂ A₁) ≤ tanh(β₂ Ω(L₂) / 4) · tanh(β₁ Ω(L₁) / 4)` (`virtualHead_dobrushin_hodge_contraction`)
     and token value-diameter contraction (`virtualHead_diam_hodge_contraction`).
   - Exact 4-term Q/K/V-composition bilinear decomposition (`qk_composition_four_term_exact`,
     `qk_composition_head_expansion`), term-wise `GL(d_k)` and `GL(d_v)` gauge invariance, and
     orthogonal-subspace pure K-composition reduction (`qk_composition_pure_k_comp_of_annihilated_q`).
   - Hard-shift 2-layer induction-head copying certificate (`induction_head_output_error_le`,
     `induction_head_log_scaling_exact_copy`, `induction_head_unit_margin_certificate`).
2. **Arbitrary-Depth `2^L`-Path Residual Expansion & Skip-Connection Anti-Collapse:**
   - Exact `2^L`-path expansion for depth `L` (`transformer_L_layer_path_expansion`), `L = 2`
     recovery (`stackOut_two_eq_four_term`), and per-layer `GL(d_v)` invariance.
   - Per-path Dobrushin–Hodge contraction (`virtualPath_dobrushin_hodge_bound`), exponential decay
     in path length `|S|` (`virtualPath_dobrushin_exp_decay_in_length`), and rank-1 collapse under
     any Hodge-flat layer (`virtualPath_rankOne_of_any_flat_layer`).
   - Exact reverse-triangle skip-connection anti-collapse floor (`skip_path_prevents_rank_collapse`,
     `skip_hodge_gain_anti_collapse_floor`, `skip_anti_collapse_pos_of_prod_lt_two`) and depth-uniform
     `(2 - exp c) · diam(X₀)` retention under `c / L` residual scaling (`c < log 2`) contrasted
     against skip-free exponential collapse (`skip_residual_scaling_uniform_anti_collapse`).
3. **In-Context Induction-Head Depth-1 Impossibility vs. Depth-2 `O(log T)` Separation & Exact Margins:**
   - 1-layer content-only multi-head permutation invariance and impossibility
     (`one_layer_content_multihead_induction_impossible`), arbitrary-position single-head
     impossibility (`one_layer_positional_attention_induction_impossible`), and general-length
     (`T ≥ 5`) impossibility (`one_layer_induction_impossible_general_len`).
   - Constructive finite-temperature `(β₁, β₂)` 2-layer K-composition induction head with coupled
     effective margin `Δ_eff = Δ_tok (1 - 2 ε₁)` (`kCompLogit_effective_margin`), `O(log T)` exact
     `argmax` and `ε`-copying certificates (`two_layer_induction_log_T_argmax_cert`,
     `two_layer_induction_eps_copy_cert`), and end-to-end Depth-1 vs. Depth-2 separation
     (`depth1_vs_depth2_induction_separation`).
   - Exact closed-form K-composition logits, full Layer-2 softmax row, and exact effective-margin
     shortfall (`softmax_entry_ratio`, `two_layer_induction_exact_kcomp_closed_form`,
     `two_layer_induction_exact_margins_and_full_row`).
4. **Head-Conditioned Cross-Sublayer Routing & Zero-Ghost Slot Transplant:**
   - Parseval isotropic head-sum erasure (`isotropic_head_sum_erases_block_routing`,
     `disjoint_two_head_block_erasure_witness`).
   - Value-basis `O(d_h)` and Softmax-quotient shift gauge invariance
     (`head_conditioned_routing_value_orth_and_softmax_quotient_invariant`).
   - Zero-ghost subcircuit slot transplant (`transplanted_subcircuit_zero_ghost_and_margin_shift`).
5. **Single-Layer & Multi-Layer Attention-to-Bilinear-MLP Composition & `O(L)` Residual Kraus Firewall:**
   - Exact 3-term single-layer and `2^L × 2^L` (`4^L`) multi-layer cross-token bilinear expansions
     (`attnBilinear_three_term_expansion`, `multiHead_attnBilinear_expansion`,
     `attn_glu_even_three_term_expansion`, `stackBilinear_two_pow_L_expansion`,
     `stackBilinear_glu_even_expansion`), `GL(d_v)` and GLU hidden-neuron gauge invariance,
     operator/Frobenius bounds, and exact head-routing firewalls.
   - Exact 2-position Möbius synergy (`attnBilinear_mobiusSynergy2_exact`,
     `attnBilinear_mobiusSynergy2_with_query`) separating Attention→Bilinear-MLP from pure linear
     attention (`linear_attention_mobiusSynergy2_zero`) and positionwise MLPs
     (`single_token_mlp_mobiusSynergy2_zero`).
   - Exponential Dobrushin–Hodge decay of deep cross-path variation in total active depth
     `|S₁| + |S₂|` (`pathPair_cross_variation_exp_decay_in_total_depth`) contrasted against the
     positive-definite skip-connection anti-collapse floor (`skip_residual_scaling_uniform_bilinear_floor`).
   - Exact exponential-to-linear residual Kraus pullback/pushforward identities
     (`resKraus_pullbackChain_eq_sum_diag_pathBilinear`, `resKraus_pushforwardChain_eq_sum_pathOV_conj`),
     single-scalar `O(L)` `↔` certificate for all `4^L` coherent cross-path terms and zero readout
     drift, quantitative `2^L * ε` Cauchy–Schwarz leakage bounds, arbitrary-depth tightness
     witnesses saturating `2^L * ε` with zero slack, and a non-commuting order-sensitivity witness.

## Prior Art & Attribution
- **Transformer Circuits, Virtual Heads, Q/K/V Composition & Induction Heads:**
  Nelson Elhage, Neel Nanda, Catherine Olsson, Tom Henighan, Nicholas Joseph, Ben Mann,
  Amanda Askell, Yuntao Bai, Anna Chen, Tom Conerly, Nova DasSarma, Dawn Drain, Deep Ganguli,
  Zac Hatfield-Dodds, Danny Hernandez, Andy Jones, Jackson Kernion, Liane Lovitt, Kamal Ndousse,
  Dario Amodei, Tom Brown, Jack Clark, Jared Kaplan, Sam McCandlish & Chris Olah,
  *"A Mathematical Framework for Transformer Circuits,"* Transformer Circuits Thread, 2021;
  Catherine Olsson et al., *"In-context Learning and Induction Heads,"* Transformer Circuits Thread
  (arXiv:2209.11895), 2022.
- **MLP Key–Value Circuits & Bilinear MLPs:**
  Mor Geva, Roei Schuster, Jonathan Berant & Omer Levy, *"Transformer Feed-Forward Layers Are
  Key-Value Memories,"* EMNLP 2021; Noam Shazeer, *"GLU Variants Improve Transformer,"*
  arXiv:2002.05202, 2020; Michael T. Pearce, Thomas Dooms, Alice Rigg, Jose M. Oramas &
  Lee Sharkey, *"Bilinear MLPs enable weight-based mechanistic interpretability,"* ICLR 2025.
- **Attention Rank Collapse, Skip Connections & Dobrushin / Birkhoff Contraction:**
  Yihe Dong, Jean-Baptiste Cordonnier & Andreas Loukas, *"Attention is Not All You Need: Pure
  Attention Loses Rank Doubly Exponentially with Depth,"* ICML 2021; Xinyi Wu, Amir Ajorlou,
  Zihan Wu & Ali Jadbabaie, *"On the Role of Attention Masks and LayerNorm in Transformers,"*
  NeurIPS 2024; Garrett Birkhoff (1957), Eberhard Hopf (1963), and Roland L. Dobrushin (1956)
  for projective/total-variation ergodicity contraction.
- **Rotary Position Embedding & Context Scaling (Cross-Sublayer Routing Context):**
  Jianlin Su, Murtadha Ahmed, Yu Lu, Shengfeng Pan, Wen Bo & Yunfeng Liu, *"RoFormer: Enhanced
  Transformer with Rotary Position Embedding,"* Neurocomputing 568:127063, 2024 (arXiv:2104.09864);
  Shouyuan Chen et al. (Position Interpolation, 2023); Bowen Peng et al. (*YaRN*, ICLR 2024);
  Hao Yu et al. (*ComRoPE*, CVPR 2025).
- **Kraus Completely-Positive Channel Duality:**
  Karl Kraus, *"General state changes in quantum theory,"* Annals of Physics 64(2):311–335, 1971;
  and *States, Effects, and Operations: Fundamental Notions of Quantum Theory*, Lecture Notes in
  Physics 190, Springer, 1983.

## Scope & Non-Claims
- **1-Layer Positional Impossibility Scope:** `one_layer_positional_attention_induction_impossible`
  and `one_layer_induction_impossible_general_len` establish impossibility for arbitrary-position
  *single-head* softmax attention (with orthonormal vocabulary readout) and for arbitrary-head-count
  *content-only* multi-head softmax attention. Multi-head positional attention whose width scales
  with context length `T` can memorize position-specific templates for bounded `T`, though it does
  not implement content-general induction.
- **Static Attention-Pattern Scope in Path & Bilinear Composition:** The path-expansion,
  Attention-to-Bilinear-MLP routing, Möbius synergy, Dobrushin–Hodge decay, and `O(L)` residual
  Kraus firewall theorems analyze the linear-OV and symmetric quadratic (even-part unit-sum GLU)
  composition for fixed or externally supplied attention pattern sequences `A`. Dynamic
  attention-pattern reweighting induced by upstream perturbations `A(X₀ + Z P) ≠ A(X₀)` or by
  intermediate MLPs is not folded into the static-`A` path algebra; end-to-end perturbation
  invariance additionally requires QK key/query firewalling.
- **Bias-Free Unit-Sum Gate Scope:** Exact antipodal even-part collapse of gated MLPs
  (`attn_glu_even_three_term_expansion`, `stackBilinear_glu_even_expansion`) requires bias-free
  projections and a gate satisfying `ψ(z) + ψ(-z) = 1` (e.g., SwiGLU, GeGLU, ReGLU).
- **Parseval Head-Sum Erasure & Slot Transplant Scope:** `isotropic_head_sum_erases_block_routing`
  assumes exact Parseval resolution `∑_h O_h O_hᵀ = c I`; `transplanted_subcircuit_zero_ghost_and_margin_shift`
  requires disjoint vacated slot indices `P` and exact weight agreement outside `P`.
- **Pure Mathematical Law Extent:** All theorems are proved unconditionally within their stated
  algebraic and geometric hypotheses over arbitrary finite index types and real normed /
  inner-product spaces, with no empirical training claims or stored checkpoint weights.
-/

set_option autoImplicit false

namespace StandaloneProofs.MechanisticInterpretability.AttentionCircuitCompositionInductionHeadsAndPathAlgebra

open scoped BigOperators Matrix
open Finset Matrix Filter Topology

/-! ## Section 0: Self-Contained Foundational Primitives -/

section FoundationalPrimitives

/-! ### 0.1 Softmax, Row-Stochastic Matrices & Needle Dilution -/

section SoftmaxAndNeedlePrimitives

variable {ι Q K : Type*} [Fintype ι] [Fintype K]

/-- Inverse-temperature-`β` softmax distribution on a finite index set `ι`. -/
noncomputable def softmax (β : ℝ) (z : ι → ℝ) (i : ι) : ℝ :=
  Real.exp (β * z i) / ∑ j : ι, Real.exp (β * z j)

/-- Temperature-`β` row-wise softmax `A_β(L)_{ij} = exp(β L_{ij}) / ∑_k exp(β L_{ik})`. -/
noncomputable def rowSoftmaxTemp (β : ℝ) (L : Q → K → ℝ) (i : Q) (j : K) : ℝ :=
  softmax β (L i) j

/-- Probability-vector predicate: nonnegative entries summing to `1`. -/
def IsProbVec (p : ι → ℝ) : Prop :=
  (∀ j : ι, 0 ≤ p j) ∧ ∑ j : ι, p j = 1

/-- Row-stochastic matrix predicate: nonnegative entries with every row summing to `1`. -/
def IsRowStochastic (A : Matrix ι ι ℝ) : Prop :=
  (∀ i j, 0 ≤ A i j) ∧ (∀ i, ∑ j, A i j = 1)

theorem softmax_denom_pos [Nonempty ι] (β : ℝ) (z : ι → ℝ) :
    0 < ∑ j : ι, Real.exp (β * z j) :=
  Finset.sum_pos (fun j _ => Real.exp_pos (β * z j)) Finset.univ_nonempty

theorem softmax_pos [Nonempty ι] (β : ℝ) (z : ι → ℝ) (i : ι) :
    0 < softmax β z i :=
  div_pos (Real.exp_pos (β * z i)) (softmax_denom_pos β z)

theorem softmax_sum_one [Nonempty ι] (β : ℝ) (z : ι → ℝ) :
    ∑ i : ι, softmax β z i = 1 := by
  unfold softmax; rw [← Finset.sum_div]; exact div_self (softmax_denom_pos β z).ne'

theorem log_softmax [Nonempty ι] (β : ℝ) (z : ι → ℝ) (i : ι) :
    Real.log (softmax β z i) = β * z i - Real.log (∑ j : ι, Real.exp (β * z j)) := by
  unfold softmax
  rw [Real.log_div (Real.exp_pos _).ne' (softmax_denom_pos β z).ne', Real.log_exp]

theorem isRowStochastic_one [DecidableEq ι] : IsRowStochastic (1 : Matrix ι ι ℝ) := by
  refine ⟨fun i j => ?_, fun i => ?_⟩
  · by_cases h : i = j <;> simp [Matrix.one_apply, h]
  · simp [Matrix.one_apply]

theorem isRowStochastic_mul {A B : Matrix ι ι ℝ}
    (hA : IsRowStochastic A) (hB : IsRowStochastic B) :
    IsRowStochastic (A * B) := by
  refine ⟨fun i l => ?_, fun i => ?_⟩
  · rw [Matrix.mul_apply]
    exact Finset.sum_nonneg fun j _ => mul_nonneg (hA.1 i j) (hB.1 j l)
  · simp_rw [Matrix.mul_apply]
    rw [Finset.sum_comm]
    calc
      ∑ j, ∑ l, A i j * B j l = ∑ j, A i j * ∑ l, B j l :=
        Finset.sum_congr rfl fun j _ => (Finset.mul_sum _ _ _).symm
      _ = ∑ j, A i j * 1 := Finset.sum_congr rfl fun j _ => by rw [hB.2 j]
      _ = 1 := by simp [hA.2 i]

/-- Every temperature-scaled softmax matrix `rowSoftmaxTemp β L` is row-stochastic. -/
theorem rowSoftmaxTemp_isRowStochastic [Nonempty ι] (β : ℝ) (L : Matrix ι ι ℝ) :
    IsRowStochastic (rowSoftmaxTemp β L) :=
  ⟨fun i j => le_of_lt (softmax_pos β (L i) j), fun i => softmax_sum_one β (L i)⟩

/-- Multiplicity-tight Top-1 softmax probability lower bound. -/
theorem softmax_top1_ge [DecidableEq ι] [Nonempty ι] {β Δ : ℝ} (hβ : 0 ≤ β)
    (z : ι → ℝ) (i₀ : ι) (hgap : ∀ j : ι, j ≠ i₀ → Δ ≤ z i₀ - z j) :
    Real.exp (β * Δ) / (((Fintype.card ι : ℝ) - 1) + Real.exp (β * Δ)) ≤ softmax β z i₀ := by
  have hN1_nonneg : (0 : ℝ) ≤ (Fintype.card ι : ℝ) - 1 := by
    have : (1 : ℝ) ≤ (Fintype.card ι : ℝ) := Nat.one_le_cast.mpr Fintype.card_pos; linarith
  have hcard_erase : ((Finset.univ.erase i₀).card : ℝ) = (Fintype.card ι : ℝ) - 1 := by
    rw [Finset.card_erase_of_mem (Finset.mem_univ i₀), Finset.card_univ,
      Nat.cast_sub Fintype.card_pos, Nat.cast_one]
  have hrest_le : ∑ j ∈ Finset.univ.erase i₀, Real.exp (β * z j) ≤
      ((Fintype.card ι : ℝ) - 1) * Real.exp (β * (z i₀ - Δ)) := by
    calc ∑ j ∈ Finset.univ.erase i₀, Real.exp (β * z j)
        ≤ ∑ _j ∈ Finset.univ.erase i₀, Real.exp (β * (z i₀ - Δ)) :=
          Finset.sum_le_sum fun j hj => Real.exp_le_exp.mpr
            (mul_le_mul_of_nonneg_left (by linarith [hgap j (Finset.mem_erase.mp hj).1]) hβ)
      _ = ((Fintype.card ι : ℝ) - 1) * Real.exp (β * (z i₀ - Δ)) := by
          rw [Finset.sum_const, nsmul_eq_mul, hcard_erase]
  have hden_le : ∑ j : ι, Real.exp (β * z j) ≤
      Real.exp (β * z i₀) + ((Fintype.card ι : ℝ) - 1) * Real.exp (β * (z i₀ - Δ)) := by
    rw [← Finset.add_sum_erase _ _ (Finset.mem_univ i₀)]; linarith
  have hrhs_pos : 0 < ((Fintype.card ι : ℝ) - 1) + Real.exp (β * Δ) := by
    linarith [Real.exp_pos (β * Δ)]
  have hexp_split : Real.exp (β * (z i₀ - Δ)) * Real.exp (β * Δ) = Real.exp (β * z i₀) := by
    rw [← Real.exp_add]; congr 1; ring
  unfold softmax
  rw [div_le_div_iff₀ hrhs_pos (softmax_denom_pos β z)]
  have hmul := mul_le_mul_of_nonneg_left hden_le (Real.exp_pos (β * Δ)).le
  calc Real.exp (β * Δ) * ∑ j : ι, Real.exp (β * z j)
      ≤ Real.exp (β * Δ) * Real.exp (β * z i₀) +
          ((Fintype.card ι : ℝ) - 1) * (Real.exp (β * (z i₀ - Δ)) * Real.exp (β * Δ)) := by linarith
    _ = Real.exp (β * z i₀) * (((Fintype.card ι : ℝ) - 1) + Real.exp (β * Δ)) := by
        rw [hexp_split]; ring

/-- Worst-case needle attention mass at context length `N`, inverse temperature `β`, and minimum
needle-over-distractor logit gap `Δ`: `1 / (1 + (N - 1) exp(-β Δ))`. -/
noncomputable def needleMassBound (N : ℕ) (β Δ : ℝ) : ℝ :=
  1 / (1 + ((N : ℝ) - 1) * Real.exp (-(β * Δ)))

theorem needleMassBound_eq_exp_form (N : ℕ) (β Δ : ℝ) :
    needleMassBound N β Δ = Real.exp (β * Δ) / (((N : ℝ) - 1) + Real.exp (β * Δ)) := by
  unfold needleMassBound
  have he : Real.exp (β * Δ) ≠ 0 := Real.exp_ne_zero _
  rw [Real.exp_neg]
  field_simp [he]
  ring

theorem needleMassBound_le_one {N : ℕ} (hN : 1 ≤ N) (β Δ : ℝ) : needleMassBound N β Δ ≤ 1 := by
  unfold needleMassBound
  have h1 : (0 : ℝ) ≤ (N : ℝ) - 1 := by
    have : (1 : ℝ) ≤ (N : ℝ) := Nat.one_le_cast.mpr hN
    linarith
  have hnn : 0 ≤ ((N : ℝ) - 1) * Real.exp (-(β * Δ)) := mul_nonneg h1 (Real.exp_pos _).le
  rw [div_le_one (by linarith)]
  linarith

theorem needle_mass_ge [DecidableEq ι] [Nonempty ι] {β Δ : ℝ} (hβ : 0 ≤ β)
    (z : ι → ℝ) (i₀ : ι) (hgap : ∀ j : ι, j ≠ i₀ → Δ ≤ z i₀ - z j) :
    needleMassBound (Fintype.card ι) β Δ ≤ softmax β z i₀ := by
  rw [needleMassBound_eq_exp_form]
  exact softmax_top1_ge hβ z i₀ hgap

/-- Needle attention mass under logarithmic temperature scaling `β(N) = c * log N`. -/
noncomputable def logScaledNeedleMass (c Δ : ℝ) (N : ℕ) : ℝ :=
  needleMassBound N (c * Real.log (N : ℝ)) Δ

theorem logScaledNeedleMass_eq (c Δ : ℝ) {N : ℕ} (hN : 1 ≤ N) :
    logScaledNeedleMass c Δ N =
      1 / (1 + (1 - (N : ℝ)⁻¹) * (N : ℝ) ^ (1 - c * Δ)) := by
  have hNpos : (0 : ℝ) < (N : ℝ) := Nat.cast_pos.mpr (by omega)
  unfold logScaledNeedleMass needleMassBound
  have hexp : Real.exp (-(c * Real.log (N : ℝ) * Δ)) = (N : ℝ) ^ (-(c * Δ)) := by
    rw [Real.rpow_def_of_pos hNpos]
    congr 1; ring
  have hpow : (N : ℝ) * (N : ℝ) ^ (-(c * Δ)) = (N : ℝ) ^ (1 - c * Δ) := by
    calc (N : ℝ) * (N : ℝ) ^ (-(c * Δ))
        = (N : ℝ) ^ (1 : ℝ) * (N : ℝ) ^ (-(c * Δ)) := by rw [Real.rpow_one]
      _ = (N : ℝ) ^ ((1 : ℝ) + -(c * Δ)) := (Real.rpow_add hNpos _ _).symm
      _ = (N : ℝ) ^ (1 - c * Δ) := by congr 1
  have hfac : ((N : ℝ) - 1) * (N : ℝ) ^ (-(c * Δ)) = (1 - (N : ℝ)⁻¹) * (N : ℝ) ^ (1 - c * Δ) := by
    rw [← hpow]
    have hNne : (N : ℝ) ≠ 0 := hNpos.ne'
    calc ((N : ℝ) - 1) * (N : ℝ) ^ (-(c * Δ))
        = (1 - (N : ℝ)⁻¹) * (N : ℝ) * (N : ℝ) ^ (-(c * Δ)) := by field_simp [hNne]
      _ = (1 - (N : ℝ)⁻¹) * ((N : ℝ) * (N : ℝ) ^ (-(c * Δ))) := by ring
  rw [hexp, hfac]

theorem needle_phase_supercritical {c Δ : ℝ} (hsup : 1 < c * Δ) :
    Tendsto (logScaledNeedleMass c Δ) atTop (nhds 1) := by
  have hpos_exp : 0 < c * Δ - 1 := sub_pos.mpr hsup
  have hcast : Tendsto (fun N : ℕ => (N : ℝ)) atTop atTop := tendsto_natCast_atTop_atTop
  have hinv : Tendsto (fun N : ℕ => (N : ℝ)⁻¹) atTop (nhds 0) :=
    tendsto_inv_atTop_zero.comp hcast
  have hcoef : Tendsto (fun N : ℕ => 1 - (N : ℝ)⁻¹) atTop (nhds 1) := by
    have h0 : Tendsto (fun N : ℕ => (1 : ℝ) - (N : ℝ)⁻¹) atTop (nhds ((1 : ℝ) - 0)) :=
      tendsto_const_nhds.sub hinv
    rw [sub_zero] at h0; exact h0
  have hpow : Tendsto (fun N : ℕ => (N : ℝ) ^ (1 - c * Δ)) atTop (nhds 0) := by
    have h0 : Tendsto (fun N : ℕ => (N : ℝ) ^ (-(c * Δ - 1))) atTop (nhds 0) :=
      (tendsto_rpow_neg_atTop hpos_exp).comp hcast
    have hneg_eq : -(c * Δ - 1) = 1 - c * Δ := by ring
    rw [hneg_eq] at h0; exact h0
  have hprod : Tendsto (fun N : ℕ => (1 - (N : ℝ)⁻¹) * (N : ℝ) ^ (1 - c * Δ)) atTop (nhds 0) := by
    have h0 : Tendsto (fun N : ℕ => (1 - (N : ℝ)⁻¹) * (N : ℝ) ^ (1 - c * Δ)) atTop (nhds (1 * 0)) :=
      hcoef.mul hpow
    rw [mul_zero] at h0; exact h0
  have hden : Tendsto (fun N : ℕ => 1 + (1 - (N : ℝ)⁻¹) * (N : ℝ) ^ (1 - c * Δ))
      atTop (nhds 1) := by
    have h0 : Tendsto (fun N : ℕ => (1 : ℝ) + (1 - (N : ℝ)⁻¹) * (N : ℝ) ^ (1 - c * Δ))
        atTop (nhds ((1 : ℝ) + 0)) :=
      tendsto_const_nhds.add hprod
    rw [add_zero] at h0; exact h0
  have hlim : Tendsto (fun N : ℕ => 1 / (1 + (1 - (N : ℝ)⁻¹) * (N : ℝ) ^ (1 - c * Δ)))
      atTop (nhds 1) := by
    have h0 : Tendsto (fun N : ℕ => (1 : ℝ) / (1 + (1 - (N : ℝ)⁻¹) * (N : ℝ) ^ (1 - c * Δ)))
        atTop (nhds ((1 : ℝ) / 1)) :=
      tendsto_const_nhds.div hden one_ne_zero
    rw [div_one] at h0; exact h0
  refine hlim.congr' ?_
  filter_upwards [eventually_ge_atTop (1 : ℕ)] with N hN
  exact (logScaledNeedleMass_eq c Δ hN).symm

end SoftmaxAndNeedlePrimitives

/-! ### 0.2 Total Variation, Dobrushin Ergodicity & Birkhoff–Hodge Contraction -/

section DobrushinAndHodgePrimitives

variable {ι Q K : Type*} [Fintype ι] [Fintype K]

/-- Total variation distance `d_TV(p, q) = (1/2) ∑_j |p_j - q_j|`. -/
noncomputable def tvDist (p q : K → ℝ) : ℝ :=
  (1 / 2 : ℝ) * ∑ j : K, |p j - q j|

theorem tvDist_nonneg (p q : K → ℝ) : 0 ≤ tvDist p q :=
  mul_nonneg (by norm_num) (Finset.sum_nonneg fun _ _ => abs_nonneg _)

theorem tvDist_self (p : K → ℝ) : tvDist p p = 0 := by
  simp [tvDist]

theorem tvDist_eq_sum_posPart (p q : K → ℝ) (heq : ∑ j : K, p j = ∑ j : K, q j) :
    tvDist p q = ∑ j : K, max (p j - q j) 0 ∧ tvDist p q = ∑ j : K, max (q j - p j) 0 := by
  have hdiff_zero : ∑ j : K, (p j - q j) = 0 := by
    rw [Finset.sum_sub_distrib, heq, sub_self]
  have hpos_id : ∀ x : ℝ, x + |x| = 2 * max x 0 := fun x => by
    rcases le_total 0 x with hx | hx
    · rw [abs_of_nonneg hx, max_eq_left hx]; ring
    · rw [abs_of_nonpos hx, max_eq_right hx]; ring
  have hneg_id : ∀ x : ℝ, |x| - x = 2 * max (-x) 0 := fun x => by
    rcases le_total 0 x with hx | hx
    · rw [abs_of_nonneg hx, max_eq_right (neg_nonpos.mpr hx)]; ring
    · rw [abs_of_nonpos hx, max_eq_left (neg_nonneg.mpr hx)]; ring
  have h1 : 2 * ∑ j : K, max (p j - q j) 0 = ∑ j : K, |p j - q j| := by
    rw [Finset.mul_sum]
    have hs : ∑ j : K, 2 * max (p j - q j) 0 = ∑ j : K, ((p j - q j) + |p j - q j|) :=
      Finset.sum_congr rfl fun j _ => (hpos_id (p j - q j)).symm
    rw [hs, Finset.sum_add_distrib, hdiff_zero, zero_add]
  have h2 : 2 * ∑ j : K, max (q j - p j) 0 = ∑ j : K, |p j - q j| := by
    rw [Finset.mul_sum]
    have hs : ∑ j : K, 2 * max (q j - p j) 0 = ∑ j : K, (|p j - q j| - (p j - q j)) :=
      Finset.sum_congr rfl fun j _ => by
        have : q j - p j = -(p j - q j) := by ring
        rw [this, ← hneg_id (p j - q j)]
    rw [hs, Finset.sum_sub_distrib, hdiff_zero, sub_zero]
  unfold tvDist
  exact ⟨by linarith, by linarith⟩

/-- Overlap (minimum-mass) coefficient `∑_j min(p_j, q_j)`. -/
def overlap (p q : ι → ℝ) : ℝ :=
  ∑ j, min (p j) (q j)

theorem tvDist_eq_one_sub_overlap {p q : ι → ℝ} (hp : ∑ j, p j = 1) (hq : ∑ j, q j = 1) :
    tvDist p q = 1 - overlap p q := by
  unfold tvDist overlap
  have hpt : ∀ j, |p j - q j| = p j + q j - 2 * min (p j) (q j) := fun j => by
    rcases le_total (p j) (q j) with h | h
    · rw [abs_of_nonpos (sub_nonpos.mpr h), min_eq_left h]; ring
    · rw [abs_of_nonneg (sub_nonneg.mpr h), min_eq_right h]; ring
  simp_rw [hpt]
  rw [Finset.sum_sub_distrib, Finset.sum_add_distrib, ← Finset.mul_sum, hp, hq]
  ring

/-- Dobrushin ergodicity coefficient `τ(A) = (1/2) max_{i, i'} ∑_j |A_{ij} - A_{i'j}|`. -/
noncomputable def dobrushin [Nonempty ι] (A : Matrix ι ι ℝ) : ℝ :=
  (1 / 2 : ℝ) * Finset.univ.sup' Finset.univ_nonempty (fun pq : ι × ι => ∑ j, |A pq.1 j - A pq.2 j|)

/-- Equivalent query-key Dobrushin ergodicity coefficient `max_{i₁, i₂} d_TV(A_{i₁}, A_{i₂})`. -/
noncomputable def dobrushinCoeff [Fintype Q] [Nonempty Q] (A : Q → K → ℝ) : ℝ :=
  Finset.univ.sup' Finset.univ_nonempty (fun p : Q × Q => tvDist (A p.1) (A p.2))

theorem tvDist_le_dobrushin [Nonempty ι] (A : Matrix ι ι ℝ) (i i' : ι) :
    tvDist (A i) (A i') ≤ dobrushin A := by
  unfold tvDist dobrushin
  have hle :
      (∑ j, |A i j - A i' j|) ≤
        Finset.univ.sup' Finset.univ_nonempty (fun pq : ι × ι => ∑ j, |A pq.1 j - A pq.2 j|) :=
    Finset.le_sup' (fun pq : ι × ι => ∑ j, |A pq.1 j - A pq.2 j|) (Finset.mem_univ (i, i'))
  linarith

theorem dobrushin_le_iff [Nonempty ι] (A : Matrix ι ι ℝ) (c : ℝ) :
    dobrushin A ≤ c ↔ ∀ i i' : ι, tvDist (A i) (A i') ≤ c := by
  constructor
  · intro h i i'; exact (tvDist_le_dobrushin A i i').trans h
  · intro h
    unfold dobrushin
    have hsup :
        Finset.univ.sup' Finset.univ_nonempty (fun pq : ι × ι => ∑ j, |A pq.1 j - A pq.2 j|) ≤ 2 * c := by
      refine Finset.sup'_le _ _ fun pq _ => ?_
      have hpq := h pq.1 pq.2
      unfold tvDist at hpq; linarith
    linarith

theorem dobrushin_nonneg [Nonempty ι] (A : Matrix ι ι ℝ) : 0 ≤ dobrushin A := by
  obtain ⟨i₀⟩ := ‹Nonempty ι›
  exact (tvDist_nonneg (A i₀) (A i₀)).trans (tvDist_le_dobrushin A i₀ i₀)

theorem dobrushin_le_one [Nonempty ι] {A : Matrix ι ι ℝ} (hA : IsRowStochastic A) :
    dobrushin A ≤ 1 := by
  rw [dobrushin_le_iff]
  intro i i'
  rw [tvDist_eq_one_sub_overlap (hA.2 i) (hA.2 i')]
  have hnn : 0 ≤ overlap (A i) (A i') :=
    Finset.sum_nonneg fun j _ => le_min (hA.1 i j) (hA.1 i' j)
  linarith

theorem dobrushin_eq_zero_iff [Nonempty ι] (A : Matrix ι ι ℝ) :
    dobrushin A = 0 ↔ ∀ i i' j, A i j = A i' j := by
  constructor
  · intro h0 i i' j
    have htv : tvDist (A i) (A i') ≤ 0 := h0 ▸ tvDist_le_dobrushin A i i'
    unfold tvDist at htv
    have hsum : ∑ k, |A i k - A i' k| = 0 :=
      le_antisymm (by linarith) (Finset.sum_nonneg fun k _ => abs_nonneg _)
    have hj : |A i j - A i' j| = 0 :=
      (Finset.sum_eq_zero_iff_of_nonneg fun k _ => abs_nonneg _).mp hsum j (Finset.mem_univ j)
    exact sub_eq_zero.mp (abs_eq_zero.mp hj)
  · intro heq
    apply le_antisymm _ (dobrushin_nonneg A)
    rw [dobrushin_le_iff]
    intro i i'; unfold tvDist; simp [heq i i']

theorem tvDist_le_dobrushinCoeff [Fintype Q] [Nonempty Q] (A : Q → K → ℝ) (i₁ i₂ : Q) :
    tvDist (A i₁) (A i₂) ≤ dobrushinCoeff A :=
  Finset.le_sup' (fun p : Q × Q => tvDist (A p.1) (A p.2)) (Finset.mem_univ (i₁, i₂))

theorem dobrushinCoeff_le_iff [Fintype Q] [Nonempty Q] (A : Q → K → ℝ) (c : ℝ) :
    dobrushinCoeff A ≤ c ↔ ∀ i₁ i₂ : Q, tvDist (A i₁) (A i₂) ≤ c := by
  unfold dobrushinCoeff
  rw [Finset.sup'_le_iff]
  constructor
  · intro h i₁ i₂; exact h (i₁, i₂) (Finset.mem_univ _)
  · intro h ⟨i₁, i₂⟩ _; exact h i₁ i₂

theorem dobrushinCoeff_nonneg [Fintype Q] [Nonempty Q] (A : Q → K → ℝ) : 0 ≤ dobrushinCoeff A := by
  obtain ⟨i₀⟩ := ‹Nonempty Q›
  exact le_trans (tvDist_nonneg (A i₀) (A i₀)) (tvDist_le_dobrushinCoeff A i₀ i₀)

/-- Exact definitional bridge unifying `dobrushin` and `dobrushinCoeff`. -/
theorem dobrushin_eq_dobrushinCoeff [Nonempty ι] (A : Matrix ι ι ℝ) :
    dobrushin A = dobrushinCoeff A := by
  apply le_antisymm
  · rw [dobrushin_le_iff]; intro i₁ i₂; exact tvDist_le_dobrushinCoeff A i₁ i₂
  · rw [dobrushinCoeff_le_iff]; intro i₁ i₂; exact tvDist_le_dobrushin A i₁ i₂

/-- Universal coupling inequality in any real normed space `E`:
`‖∑_j p_j • V_j - ∑_j q_j • V_j‖ ≤ d_TV(p, q) * D`. -/
theorem prob_diff_norm_le_tvDist_mul_diam {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    {p q : ι → ℝ} (hp : ∑ j, p j = 1) (hq : ∑ j, q j = 1)
    (V : ι → E) {D : ℝ} (hD : ∀ j k : ι, ‖V j - V k‖ ≤ D) :
    ‖∑ j, p j • V j - ∑ j, q j • V j‖ ≤ tvDist p q * D := by
  let d : ι → ℝ := fun j => p j - q j
  let dp : ι → ℝ := fun j => max (d j) 0
  let dm : ι → ℝ := fun j => max (-d j) 0
  have hd_sub : ∀ j, dp j - dm j = d j := fun j => by
    dsimp [dp, dm]; rcases le_total 0 (d j) with h | h <;>
      simp [h, neg_nonpos.mpr, neg_nonneg.mpr]
  have hd_add : ∀ j, dp j + dm j = |d j| := fun j => by
    dsimp [dp, dm]; rcases le_total 0 (d j) with h | h
    · rw [max_eq_left h, max_eq_right (neg_nonpos.mpr h), add_zero, abs_of_nonneg h]
    · rw [max_eq_right h, max_eq_left (neg_nonneg.mpr h), zero_add, abs_of_nonpos h]
  have hsum_d : ∑ j, d j = 0 := by simp [d, Finset.sum_sub_distrib, hp, hq]
  have hsum_eq : ∑ j, dp j = ∑ j, dm j := by
    have : (∑ j, dp j) - ∑ j, dm j = 0 := by
      rw [← Finset.sum_sub_distrib]; simpa [hd_sub] using hsum_d
    linarith
  have hsum_add : (∑ j, dp j) + ∑ j, dm j = ∑ j, |d j| := by
    rw [← Finset.sum_add_distrib]; exact Finset.sum_congr rfl fun j _ => hd_add j
  have hsum_tv : ∑ j, dp j = tvDist p q := by unfold tvDist; linarith
  have hsum_dm_tv : ∑ j, dm j = tvDist p q := by linarith
  have htv_nn : 0 ≤ tvDist p q := hsum_tv ▸ Finset.sum_nonneg fun j _ => le_max_right _ _
  rcases eq_or_lt_of_le htv_nn with htv0 | htv_pos
  · have htv0' : tvDist p q = 0 := htv0.symm
    have hsum_abs0 : ∑ j, |d j| = 0 := by unfold tvDist at htv0'; linarith
    have hd0 : ∀ j, d j = 0 := fun j => abs_eq_zero.mp
      ((Finset.sum_eq_zero_iff_of_nonneg fun k _ => abs_nonneg _).mp hsum_abs0 j (Finset.mem_univ j))
    have hdiff0 : (∑ j, p j • V j) - ∑ j, q j • V j = 0 := by
      rw [← Finset.sum_sub_distrib]
      exact Finset.sum_eq_zero fun j _ => by rw [← sub_smul]; change d j • V j = 0; simp [hd0 j]
    rw [hdiff0, norm_zero, htv0', zero_mul]
  · have hdouble :
        tvDist p q • ((∑ j, p j • V j) - ∑ j, q j • V j) =
          ∑ j, ∑ k, (dp j * dm k) • (V j - V k) := by
      have hdiff_split : (∑ j, p j • V j) - ∑ j, q j • V j = (∑ j, dp j • V j) - ∑ k, dm k • V k := by
        rw [← Finset.sum_sub_distrib, ← Finset.sum_sub_distrib]
        exact Finset.sum_congr rfl fun j _ => by rw [← sub_smul, ← sub_smul, hd_sub j]
      have hL : tvDist p q • ∑ j, dp j • V j = ∑ j, ∑ k, (dp j * dm k) • V j := by
        rw [← hsum_dm_tv, Finset.smul_sum]
        refine Finset.sum_congr rfl fun j _ => ?_
        rw [smul_smul, Finset.sum_mul, Finset.sum_smul]
        exact Finset.sum_congr rfl fun k _ => by rw [mul_comm]
      have hR : tvDist p q • ∑ k, dm k • V k = ∑ j, ∑ k, (dp j * dm k) • V k := by
        rw [← hsum_tv, Finset.sum_smul]
        exact Finset.sum_congr rfl fun j _ => by rw [Finset.smul_sum]; simp_rw [smul_smul]
      rw [hdiff_split, smul_sub, hL, hR, ← Finset.sum_sub_distrib]
      exact Finset.sum_congr rfl fun j _ => by rw [← Finset.sum_sub_distrib]; simp_rw [smul_sub]
    have hnorm_le : tvDist p q * ‖∑ j, p j • V j - ∑ j, q j • V j‖ ≤ tvDist p q * (tvDist p q * D) := by
      have hlhs : tvDist p q * ‖∑ j, p j • V j - ∑ j, q j • V j‖ =
          ‖tvDist p q • (∑ j, p j • V j - ∑ j, q j • V j)‖ := by
        rw [norm_smul, Real.norm_of_nonneg htv_nn]
      rw [hlhs, hdouble]
      refine (norm_sum_le _ _).trans ((Finset.sum_le_sum fun j _ => norm_sum_le _ _).trans ?_)
      have hterm : ∑ j, ∑ k, ‖(dp j * dm k) • (V j - V k)‖ ≤ ∑ j, ∑ k, (dp j * dm k) * D :=
        Finset.sum_le_sum fun j _ => Finset.sum_le_sum fun k _ => by
          have hnn : 0 ≤ dp j * dm k := mul_nonneg (le_max_right _ _) (le_max_right _ _)
          rw [norm_smul, Real.norm_of_nonneg hnn]
          exact mul_le_mul_of_nonneg_left (hD j k) hnn
      refine hterm.trans_eq ?_
      rw [← hsum_tv, Finset.sum_mul]
      refine Finset.sum_congr rfl fun j _ => ?_
      rw [hsum_eq, Finset.sum_mul, Finset.mul_sum]
      exact Finset.sum_congr rfl fun k _ => by ring
    exact le_of_mul_le_mul_left hnorm_le htv_pos

/-- Submultiplicativity of the Dobrushin ergodicity coefficient: `τ(A B) ≤ τ(A) τ(B)`. -/
theorem dobrushin_mul_le [Nonempty ι] {A : Matrix ι ι ℝ} (hA : IsRowStochastic A)
    (B : Matrix ι ι ℝ) :
    dobrushin (A * B) ≤ dobrushin A * dobrushin B := by
  rw [dobrushin_le_iff]
  intro i i'
  let V : ι → PiLp 1 (fun _ : ι => ℝ) := fun j => WithLp.toLp 1 (B j)
  have hdiam : ∀ j k : ι, ‖V j - V k‖ ≤ 2 * dobrushin B := fun j k => by
    have hnorm : ‖V j - V k‖ = ∑ l, |B j l - B k l| := by
      rw [PiLp.norm_eq_sum (p := (1 : ENNReal)) (by simp)]
      simp [V]
    rw [hnorm]
    have htv := tvDist_le_dobrushin B j k
    unfold tvDist at htv; linarith
  have hcp := prob_diff_norm_le_tvDist_mul_diam (hA.2 i) (hA.2 i') V hdiam
  have hlhs :
      ‖∑ j, A i j • V j - ∑ j, A i' j • V j‖ = ∑ l, |(A * B) i l - (A * B) i' l| := by
    rw [PiLp.norm_eq_sum (p := (1 : ENNReal)) (by simp)]
    simp only [ENNReal.toReal_one, Real.rpow_one, one_div, inv_one, Real.norm_eq_abs]
    refine Finset.sum_congr rfl fun l _ => ?_
    simp [V, Matrix.mul_apply]
  rw [hlhs] at hcp
  have htvA : tvDist (A i) (A i') ≤ dobrushin A := tvDist_le_dobrushin A i i'
  have hBnn : 0 ≤ dobrushin B := dobrushin_nonneg B
  have h1 : tvDist ((A * B) i) ((A * B) i') ≤ tvDist (A i) (A i') * dobrushin B := by
    unfold tvDist at hcp ⊢; linarith
  exact h1.trans (mul_le_mul_of_nonneg_right htvA hBnn)

/-- Value-tensor convex-hull diameter `diam(V) = max_{j, k} ‖V_j - V_k‖` in any normed space `E`. -/
noncomputable def vecDiam [Nonempty ι] {E : Type*} [NormedAddCommGroup E] (V : ι → E) : ℝ :=
  Finset.univ.sup' Finset.univ_nonempty (fun pq : ι × ι => ‖V pq.1 - V pq.2‖)

theorem vecDiam_nonneg [Nonempty ι] {E : Type*} [NormedAddCommGroup E] (V : ι → E) :
    0 ≤ vecDiam V := by
  obtain ⟨i₀⟩ := ‹Nonempty ι›
  exact (norm_nonneg _).trans
    (Finset.le_sup' (fun pq : ι × ι => ‖V pq.1 - V pq.2‖) (Finset.mem_univ (i₀, i₀)))

/-- Linear application of an attention matrix `A` to token value vectors `V : ι → E`. -/
def matApply {E : Type*} [AddCommMonoid E] [Module ℝ E]
    (A : Matrix ι ι ℝ) (V : ι → E) (i : ι) : E :=
  ∑ j, A i j • V j

theorem dobrushin_diam_contraction [Nonempty ι] {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    {A : Matrix ι ι ℝ} (hA : IsRowStochastic A) (V : ι → E) :
    vecDiam (matApply A V) ≤ dobrushin A * vecDiam V := by
  refine Finset.sup'_le _ _ fun pq _ => ?_
  have hD : ∀ j k : ι, ‖V j - V k‖ ≤ vecDiam V := fun j k =>
    Finset.le_sup' (fun ab : ι × ι => ‖V ab.1 - V ab.2‖) (Finset.mem_univ (j, k))
  have hcp := prob_diff_norm_le_tvDist_mul_diam (hA.2 pq.1) (hA.2 pq.2) V hD
  exact hcp.trans (mul_le_mul_of_nonneg_right (tvDist_le_dobrushin A pq.1 pq.2) (vecDiam_nonneg V))

/-- Alternating 2×2 four-corner interaction (discrete 4-cycle) of a matrix `M`. -/
def fourCorner (M : Q → K → ℝ) (i₁ i₂ : Q) (j₁ j₂ : K) : ℝ :=
  M i₁ j₁ - M i₁ j₂ - M i₂ j₁ + M i₂ j₂

theorem fourCorner_log_rowSoftmaxTemp_eq [Nonempty K] (β : ℝ) (L : Q → K → ℝ)
    (i₁ i₂ : Q) (j₁ j₂ : K) :
    fourCorner (fun q k => Real.log (rowSoftmaxTemp β L q k)) i₁ i₂ j₁ j₂ =
      β * fourCorner L i₁ i₂ j₁ j₂ := by
  unfold fourCorner rowSoftmaxTemp; simp_rw [log_softmax]; ring

/-- Max 4-cycle Hodge oscillation `Ω(L) = max_{i₁, i₂, j₁, j₂} fourCorner L i₁ i₂ j₁ j₂`. -/
def hodgeOscillation [Fintype Q] [Nonempty Q] [Nonempty K] (L : Q → K → ℝ) : ℝ :=
  Finset.univ.sup' Finset.univ_nonempty
    (fun t : (Q × Q) × (K × K) => fourCorner L t.1.1 t.1.2 t.2.1 t.2.2)

theorem fourCorner_le_hodgeOscillation [Fintype Q] [Nonempty Q] [Nonempty K]
    (L : Q → K → ℝ) (i₁ i₂ : Q) (j₁ j₂ : K) :
    fourCorner L i₁ i₂ j₁ j₂ ≤ hodgeOscillation L :=
  Finset.le_sup'
    (fun t : (Q × Q) × (K × K) => fourCorner L t.1.1 t.1.2 t.2.1 t.2.2)
    (Finset.mem_univ ((i₁, i₂), (j₁, j₂)))

private theorem birkhoff_tv_ratio_bound (p q : K → ℝ) {m M : ℝ} (hmM : m < M)
    (hp : ∑ j : K, p j = 1) (hq : ∑ j : K, q j = 1)
    (hlo : ∀ j : K, m * q j ≤ p j) (hhi : ∀ j : K, p j ≤ M * q j) :
    tvDist p q ≤ (M - 1) * (1 - m) / (M - m) := by
  classical
  have hm1 : m ≤ 1 := by
    have hs : ∑ j : K, m * q j ≤ ∑ j : K, p j := Finset.sum_le_sum fun j _ => hlo j
    rw [← Finset.mul_sum, hq, hp, mul_one] at hs; exact hs
  have h1M : 1 ≤ M := by
    have hs : ∑ j : K, p j ≤ ∑ j : K, M * q j := Finset.sum_le_sum fun j _ => hhi j
    rw [← Finset.mul_sum, hq, hp, mul_one] at hs; exact hs
  let S : Finset K := Finset.univ.filter (fun j => q j ≤ p j)
  let a : ℝ := ∑ j ∈ S, q j
  have hcompl : ∑ j ∈ Sᶜ, q j = 1 - a := by
    have hadd := Finset.sum_add_sum_compl S q; rw [hq] at hadd; dsimp [a]; linarith
  have htv_S : tvDist p q ≤ (M - 1) * a := by
    rw [(tvDist_eq_sum_posPart p q (hp.trans hq.symm)).1]
    have hsplit : ∑ j : K, max (p j - q j) 0 = ∑ j ∈ S, (p j - q j) := by
      rw [← Finset.sum_add_sum_compl S]
      have hS : ∑ j ∈ S, max (p j - q j) 0 = ∑ j ∈ S, (p j - q j) :=
        Finset.sum_congr rfl fun j hj => max_eq_left (sub_nonneg.mpr (Finset.mem_filter.mp hj).2)
      have hSc : ∑ j ∈ Sᶜ, max (p j - q j) 0 = 0 :=
        Finset.sum_eq_zero fun j hj => by
          have hlt : p j < q j := by
            have := Finset.mem_compl.mp hj
            simp only [S, Finset.mem_filter, Finset.mem_univ, true_and, not_le] at this
            exact this
          exact max_eq_right (sub_nonpos.mpr hlt.le)
      rw [hS, hSc, add_zero]
    rw [hsplit]; dsimp [a]; rw [Finset.mul_sum]
    exact Finset.sum_le_sum fun j _ => by linarith [hhi j]
  have htv_Sc : tvDist p q ≤ (1 - m) * (1 - a) := by
    rw [(tvDist_eq_sum_posPart p q (hp.trans hq.symm)).2]
    have hsplit : ∑ j : K, max (q j - p j) 0 = ∑ j ∈ Sᶜ, (q j - p j) := by
      rw [← Finset.sum_add_sum_compl S]
      have hS : ∑ j ∈ S, max (q j - p j) 0 = 0 :=
        Finset.sum_eq_zero fun j hj => max_eq_right (sub_nonpos.mpr (Finset.mem_filter.mp hj).2)
      have hSc : ∑ j ∈ Sᶜ, max (q j - p j) 0 = ∑ j ∈ Sᶜ, (q j - p j) :=
        Finset.sum_congr rfl fun j hj => by
          have hlt : p j < q j := by
            have := Finset.mem_compl.mp hj
            simp only [S, Finset.mem_filter, Finset.mem_univ, true_and, not_le] at this
            exact this
          exact max_eq_left (sub_nonneg.mpr hlt.le)
      rw [hS, hSc, zero_add]
    rw [hsplit, ← hcompl, Finset.mul_sum]
    exact Finset.sum_le_sum fun j _ => by linarith [hlo j]
  have hcomb : (M - m) * tvDist p q ≤ (M - 1) * (1 - m) := by
    have h1 := mul_le_mul_of_nonneg_left htv_S (sub_nonneg.mpr hm1)
    have h2 := mul_le_mul_of_nonneg_left htv_Sc (sub_nonneg.mpr h1M)
    linarith
  exact (le_div_iff₀ (sub_pos.mpr hmM)).mpr (by linarith)

private theorem birkhoff_amgm_ratio {m M : ℝ} (hm : 0 < m) (hmM : m < M) :
    (M - 1) * (1 - m) / (M - m) ≤ (Real.sqrt (M / m) - 1) / (Real.sqrt (M / m) + 1) := by
  have hM : 0 < M := lt_trans hm hmM
  have hsm : 0 < Real.sqrt m := Real.sqrt_pos.mpr hm
  have hsM : 0 < Real.sqrt M := Real.sqrt_pos.mpr hM
  have hsqrt_div : Real.sqrt (M / m) = Real.sqrt M / Real.sqrt m := Real.sqrt_div hM.le m
  have hrhs_eq : (Real.sqrt (M / m) - 1) / (Real.sqrt (M / m) + 1) =
      (Real.sqrt M - Real.sqrt m) ^ 2 / (M - m) := by
    rw [hsqrt_div]
    have hsum_pos : 0 < Real.sqrt M + Real.sqrt m := add_pos hsM hsm
    have hdiff_sq : (Real.sqrt M - Real.sqrt m) * (Real.sqrt M + Real.sqrt m) = M - m := by
      have : (Real.sqrt M) ^ 2 - (Real.sqrt m) ^ 2 = M - m := by
        rw [Real.sq_sqrt hM.le, Real.sq_sqrt hm.le]
      linarith
    have h1 : (Real.sqrt M / Real.sqrt m - 1) / (Real.sqrt M / Real.sqrt m + 1) =
        (Real.sqrt M - Real.sqrt m) / (Real.sqrt M + Real.sqrt m) := by
      field_simp [hsm.ne', hsum_pos.ne']
    rw [h1, div_eq_div_iff hsum_pos.ne' (sub_pos.mpr hmM).ne']
    nlinarith
  rw [hrhs_eq]
  apply div_le_div_of_nonneg_right _ (sub_pos.mpr hmM).le
  have hexcess : (Real.sqrt M - Real.sqrt m) ^ 2 - (M - 1) * (1 - m) =
      (Real.sqrt M * Real.sqrt m - 1) ^ 2 := by
    have hsqM : Real.sqrt M ^ 2 = M := Real.sq_sqrt hM.le
    have hsqm : Real.sqrt m ^ 2 = m := Real.sq_sqrt hm.le
    nlinarith
  nlinarith [sq_nonneg (Real.sqrt M * Real.sqrt m - 1)]

private theorem sqrt_ratio_eq_tanh_log {R : ℝ} (hR : 0 < R) :
    (Real.sqrt R - 1) / (Real.sqrt R + 1) = Real.tanh (Real.log R / 4) := by
  set t := Real.log R / 4
  have het_pos : 0 < Real.exp t := Real.exp_pos t
  have hsqrt_eq : Real.sqrt R = Real.exp (2 * t) := by
    have h2t : 2 * t = Real.log R / 2 := by dsimp [t]; ring
    rw [h2t]
    have hsq : Real.exp (Real.log R / 2) ^ 2 = R := by
      rw [← Real.exp_nat_mul]
      have : (2 : ℕ) * (Real.log R / 2) = Real.log R := by push_cast; ring
      rw [this, Real.exp_log hR]
    exact (Real.sqrt_eq_iff_eq_sq hR.le (Real.exp_pos _).le).mpr hsq.symm
  rw [hsqrt_eq, Real.tanh_eq_sinh_div_cosh, Real.sinh_eq, Real.cosh_eq]
  have hexp2 : Real.exp (2 * t) = Real.exp t * Real.exp t := by
    rw [← Real.exp_add]; congr 1; ring
  rw [hexp2, Real.exp_neg]
  field_simp [het_pos.ne']

private theorem tanh_mono {x y : ℝ} (hxy : x ≤ y) : Real.tanh x ≤ Real.tanh y := by
  rw [Real.tanh_eq_sinh_div_cosh, Real.tanh_eq_sinh_div_cosh, Real.sinh_eq, Real.cosh_eq,
    Real.sinh_eq, Real.cosh_eq]
  have hcx : 0 < (Real.exp x + Real.exp (-x)) / 2 := by positivity
  have hcy : 0 < (Real.exp y + Real.exp (-y)) / 2 := by positivity
  rw [div_le_div_iff₀ hcx hcy]
  have h1 : Real.exp x ≤ Real.exp y := Real.exp_le_exp.mpr hxy
  have h2 : Real.exp (-y) ≤ Real.exp (-x) := Real.exp_le_exp.mpr (by linarith)
  have hprod : Real.exp x * Real.exp (-y) ≤ Real.exp y * Real.exp (-x) :=
    mul_le_mul h1 h2 (Real.exp_pos _).le (Real.exp_pos _).le
  linarith

private theorem tanh_lt_one (x : ℝ) : Real.tanh x < 1 := by
  rw [Real.tanh_eq_sinh_div_cosh, Real.sinh_eq, Real.cosh_eq]
  have hc : 0 < (Real.exp x + Real.exp (-x)) / 2 := by positivity
  rw [div_lt_one hc]
  linarith [Real.exp_pos (-x)]

private theorem birkhoff_hopf_tv_le_tanh [Nonempty K] (p q : K → ℝ) {Ω : ℝ}
    (hp0 : ∀ j : K, 0 < p j) (hq0 : ∀ j : K, 0 < q j)
    (hp : ∑ j : K, p j = 1) (hq : ∑ j : K, q j = 1)
    (hosc : ∀ j k : K, Real.log (p j / q j) - Real.log (p k / q k) ≤ Ω) :
    tvDist p q ≤ Real.tanh (Ω / 4) := by
  obtain ⟨j_min, _, hj_min⟩ := Finset.exists_min_image Finset.univ (fun j => p j / q j)
    Finset.univ_nonempty
  obtain ⟨j_max, _, hj_max⟩ := Finset.exists_max_image Finset.univ (fun j => p j / q j)
    Finset.univ_nonempty
  set m := p j_min / q j_min
  set M := p j_max / q j_max
  have hm : 0 < m := div_pos (hp0 j_min) (hq0 j_min)
  have hM : 0 < M := div_pos (hp0 j_max) (hq0 j_max)
  have hlo : ∀ j : K, m * q j ≤ p j := fun j =>
    (le_div_iff₀ (hq0 j)).mp (hj_min j (Finset.mem_univ j))
  have hhi : ∀ j : K, p j ≤ M * q j := fun j =>
    (div_le_iff₀ (hq0 j)).mp (hj_max j (Finset.mem_univ j))
  have hmM_le : m ≤ M := hj_min j_max (Finset.mem_univ j_max)
  have hlogR : Real.log (M / m) ≤ Ω := by
    rw [Real.log_div hM.ne' hm.ne']; exact hosc j_max j_min
  rcases eq_or_lt_of_le hmM_le with heq | hmM
  · have hΩ0 : 0 ≤ Ω := by have := hosc j_min j_min; linarith
    have hm1 : m = 1 := by
      have hs1 : ∑ j : K, m * q j ≤ ∑ j : K, p j := Finset.sum_le_sum fun j _ => hlo j
      have hs2 : ∑ j : K, p j ≤ ∑ j : K, M * q j := Finset.sum_le_sum fun j _ => hhi j
      rw [← Finset.mul_sum, hq, hp, mul_one] at hs1 hs2; linarith
    have hpq : p = q := by
      funext j; have h1 := hlo j; have h2 := hhi j; rw [← heq] at h2; rw [hm1, one_mul] at h1 h2
      linarith
    rw [hpq, tvDist_self, ← Real.tanh_zero]
    exact tanh_mono (by linarith)
  · have h1 := birkhoff_tv_ratio_bound p q hmM hp hq hlo hhi
    have h2 := birkhoff_amgm_ratio hm hmM
    have h3 := sqrt_ratio_eq_tanh_log (div_pos hM hm)
    have h4 := tanh_mono (div_le_div_of_nonneg_right hlogR (by norm_num : (0 : ℝ) ≤ 4))
    linarith

/-- Birkhoff–Dobrushin–Hodge softmax contraction:
`τ(rowSoftmaxTemp β L) ≤ tanh(β Ω(L) / 4) < 1`. -/
theorem dobrushin_rowSoftmaxTemp_le_tanh_hodge [Fintype Q] [Nonempty Q] [Nonempty K]
    (β : ℝ) (hβ : 0 ≤ β) (L : Q → K → ℝ) :
    dobrushinCoeff (rowSoftmaxTemp β L) ≤ Real.tanh (β * hodgeOscillation L / 4) ∧
      dobrushinCoeff (rowSoftmaxTemp β L) < 1 := by
  have hbound : dobrushinCoeff (rowSoftmaxTemp β L) ≤ Real.tanh (β * hodgeOscillation L / 4) := by
    rw [dobrushinCoeff_le_iff]
    intro i₁ i₂
    have hp0 : ∀ j : K, 0 < rowSoftmaxTemp β L i₁ j := fun j => softmax_pos β (L i₁) j
    have hq0 : ∀ j : K, 0 < rowSoftmaxTemp β L i₂ j := fun j => softmax_pos β (L i₂) j
    refine birkhoff_hopf_tv_le_tanh (rowSoftmaxTemp β L i₁) (rowSoftmaxTemp β L i₂)
      hp0 hq0 (softmax_sum_one β (L i₁)) (softmax_sum_one β (L i₂)) ?_
    intro j₁ j₂
    rw [Real.log_div (hp0 j₁).ne' (hq0 j₁).ne', Real.log_div (hp0 j₂).ne' (hq0 j₂).ne']
    have hfc := fourCorner_log_rowSoftmaxTemp_eq β L i₁ i₂ j₁ j₂
    have hlog_eq : Real.log (rowSoftmaxTemp β L i₁ j₁) - Real.log (rowSoftmaxTemp β L i₂ j₁) -
        (Real.log (rowSoftmaxTemp β L i₁ j₂) - Real.log (rowSoftmaxTemp β L i₂ j₂)) =
        β * fourCorner L i₁ i₂ j₁ j₂ := by
      unfold fourCorner at hfc ⊢; linarith
    rw [hlog_eq]
    exact mul_le_mul_of_nonneg_left (fourCorner_le_hodgeOscillation L i₁ i₂ j₁ j₂) hβ
  exact ⟨hbound, lt_of_le_of_lt hbound (tanh_lt_one _)⟩

end DobrushinAndHodgePrimitives

/-! ### 0.3 `GL(d_k)` Gauge, Gated-MLP Bilinear Matrix & Kraus Channel Primitives -/

section GaugeBilinearAndKrausPrimitives

/-- `GL(d_k)` QK gauge invariance: `(M_Q G)(M_K (G⁻¹)ᵀ)ᵀ = M_Q M_Kᵀ`. -/
theorem qkLogits_gl_gauge_invariant {Q K D : Type*} [Fintype D] [DecidableEq D]
    (M_Q : Matrix Q D ℝ) (M_K : Matrix K D ℝ)
    (G Ginv : Matrix D D ℝ) (hG : G * Ginv = 1) :
    (M_Q * G) * (M_K * Ginvᵀ)ᵀ = M_Q * M_Kᵀ := by
  rw [Matrix.transpose_mul, Matrix.transpose_transpose, Matrix.mul_assoc,
    ← Matrix.mul_assoc G Ginv M_Kᵀ, hG, Matrix.one_mul]

/-- Exact real `silu` activation `z / (1 + exp(-z))`. -/
noncomputable def siluReal (z : ℝ) : ℝ :=
  z / (1 + Real.exp (-z))

/-- Standard dot product `∑_j u_j v_j` on `Fin n → ℝ`. -/
def vecDot {n : ℕ} (u v : Fin n → ℝ) : ℝ :=
  ∑ j : Fin n, u j * v j

/-- A gate function `ψ : ℝ → ℝ` satisfies the unit-sum parity law `ψ z + ψ (-z) = 1`. -/
def UnitSumGate (ψ : ℝ → ℝ) : Prop :=
  ∀ z : ℝ, ψ z + ψ (-z) = 1

/-- The gated activation `z ↦ z * ψ z` induced by a gate `ψ : ℝ → ℝ`. -/
def gatedAct (ψ : ℝ → ℝ) (z : ℝ) : ℝ :=
  z * ψ z

/-- Bias-free matrix GLU block `x ↦ W_d ((W_g x) ⊙ ψ(W_g x) ⊙ (W_u x))`. -/
def gluMatrix {m n p : ℕ} (ψ : ℝ → ℝ) (Wg Wu : Matrix (Fin m) (Fin n) ℝ)
    (Wd : Matrix (Fin p) (Fin m) ℝ) (x : Fin n → ℝ) : Fin p → ℝ :=
  Wd.mulVec fun i => gatedAct ψ (Wg.mulVec x i) * Wu.mulVec x i

/-- Bias-free matrix bilinear MLP output `x ↦ W_d ((W_g x) ⊙ (W_u x))`. -/
def bilinearMLPOut {m n p : ℕ} (Wg Wu : Matrix (Fin m) (Fin n) ℝ)
    (Wd : Matrix (Fin p) (Fin m) ℝ) (x : Fin n → ℝ) : Fin p → ℝ :=
  Wd.mulVec (Wg.mulVec x * Wu.mulVec x)

theorem gluMatrix_even_eq_bilinearMLPOut {m n p : ℕ} {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (Wg Wu : Matrix (Fin m) (Fin n) ℝ) (Wd : Matrix (Fin p) (Fin m) ℝ) (x : Fin n → ℝ) :
    gluMatrix ψ Wg Wu Wd x + gluMatrix ψ Wg Wu Wd (-x) = bilinearMLPOut Wg Wu Wd x := by
  unfold gluMatrix bilinearMLPOut
  rw [← Matrix.mulVec_add]
  congr 1; funext i
  simp only [Pi.add_apply, Pi.mul_apply, Matrix.mulVec_neg, Pi.neg_apply, gatedAct]
  linear_combination (Wg.mulVec x i * Wu.mulVec x i) * hψ (Wg.mulVec x i)

/-- Explicit coordinate symmetric bilinear interaction matrix `H_v ∈ ℝ^{n × n}` for weight matrices
`W_g, W_u ∈ ℝ^{m × n}`, `W_d ∈ ℝ^{p × m}`, and readout vector `v ∈ ℝ^p`:
`(H_v)_{ab} = (1/2) ∑_i (vᵀ W_d)_i ((W_g)_{ia} (W_u)_{ib} + (W_u)_{ia} (W_g)_{ib})`. -/
noncomputable def bilinearMatrix {m n p : ℕ} (Wg Wu : Matrix (Fin m) (Fin n) ℝ)
    (Wd : Matrix (Fin p) (Fin m) ℝ) (v : Fin p → ℝ) : Matrix (Fin n) (Fin n) ℝ :=
  Matrix.of fun a b =>
    (1 / 2 : ℝ) * ∑ i : Fin m,
      (∑ r : Fin p, v r * Wd r i) * (Wg i a * Wu i b + Wu i a * Wg i b)

theorem bilinearMatrix_isSymm {m n p : ℕ} (Wg Wu : Matrix (Fin m) (Fin n) ℝ)
    (Wd : Matrix (Fin p) (Fin m) ℝ) (v : Fin p → ℝ) :
    (bilinearMatrix Wg Wu Wd v).IsSymm := by
  ext a b
  simp only [Matrix.transpose_apply, bilinearMatrix, Matrix.of_apply]
  exact congrArg _ (Finset.sum_congr rfl fun _ _ => by ring)

theorem dotProduct_bilinearMLPOut_eq_bilinearMatrix {m n p : ℕ}
    (Wg Wu : Matrix (Fin m) (Fin n) ℝ) (Wd : Matrix (Fin p) (Fin m) ℝ)
    (v : Fin p → ℝ) (x : Fin n → ℝ) :
    dotProduct v (bilinearMLPOut Wg Wu Wd x) =
      dotProduct x ((bilinearMatrix Wg Wu Wd v).mulVec x) := by
  simp only [bilinearMLPOut, bilinearMatrix, dotProduct, Matrix.mulVec, Pi.mul_apply, Matrix.of_apply]
  have hlhs :
      ∑ r : Fin p, v r * ∑ i : Fin m, Wd r i *
          ((∑ a : Fin n, Wg i a * x a) * (∑ b : Fin n, Wu i b * x b)) =
        ∑ i : Fin m, (∑ r : Fin p, v r * Wd r i) *
          ((∑ a : Fin n, Wg i a * x a) * (∑ b : Fin n, Wu i b * x b)) := by
    have hpush : ∀ r : Fin p,
        v r * ∑ i : Fin m, Wd r i * ((∑ a : Fin n, Wg i a * x a) * (∑ b : Fin n, Wu i b * x b)) =
          ∑ i : Fin m, v r * (Wd r i * ((∑ a : Fin n, Wg i a * x a) * (∑ b : Fin n, Wu i b * x b))) :=
      fun _ => Finset.mul_sum ..
    rw [Finset.sum_congr rfl fun r _ => hpush r, Finset.sum_comm]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [Finset.sum_congr rfl fun r _ => (mul_assoc (v r) (Wd r i) _).symm, ← Finset.sum_mul]
  have hrhs :
      ∑ a : Fin n, x a * ∑ b : Fin n,
          ((1 / 2 : ℝ) * ∑ i : Fin m,
            (∑ r : Fin p, v r * Wd r i) * (Wg i a * Wu i b + Wu i a * Wg i b)) * x b =
        ∑ i : Fin m, (∑ r : Fin p, v r * Wd r i) *
          ((∑ a : Fin n, Wg i a * x a) * (∑ b : Fin n, Wu i b * x b)) := by
    have hpull :
        ∑ a : Fin n, x a * ∑ b : Fin n,
            ((1 / 2 : ℝ) * ∑ i : Fin m,
              (∑ r : Fin p, v r * Wd r i) * (Wg i a * Wu i b + Wu i a * Wg i b)) * x b =
          ∑ a : Fin n, ∑ b : Fin n, ∑ i : Fin m,
            (1 / 2 : ℝ) * (∑ r : Fin p, v r * Wd r i) *
              ((Wg i a * x a) * (Wu i b * x b) + (Wu i a * x a) * (Wg i b * x b)) := by
      refine Finset.sum_congr rfl fun a _ => ?_
      rw [Finset.mul_sum]
      refine Finset.sum_congr rfl fun b _ => ?_
      rw [Finset.mul_sum, Finset.sum_mul, Finset.mul_sum]
      exact Finset.sum_congr rfl fun _ _ => by ring
    rw [hpull, Finset.sum_congr rfl fun _ _ => Finset.sum_comm, Finset.sum_comm]
    refine Finset.sum_congr rfl fun i _ => ?_
    set c := ∑ r : Fin p, v r * Wd r i
    have hprod : ∀ (f g : Fin n → ℝ),
        (∑ a : Fin n, f a) * (∑ b : Fin n, g b) = ∑ a : Fin n, ∑ b : Fin n, f a * g b :=
      fun f g => by rw [Finset.sum_mul]; exact Finset.sum_congr rfl fun _ _ => Finset.mul_sum _ _ _
    have hfac :
        ∑ a : Fin n, ∑ b : Fin n, (1 / 2 : ℝ) * c *
            ((Wg i a * x a) * (Wu i b * x b) + (Wu i a * x a) * (Wg i b * x b)) =
          (1 / 2 : ℝ) * c *
            ((∑ a : Fin n, Wg i a * x a) * (∑ b : Fin n, Wu i b * x b) +
              (∑ a : Fin n, Wu i a * x a) * (∑ b : Fin n, Wg i b * x b)) := by
      rw [hprod, hprod, ← Finset.sum_add_distrib]
      simp_rw [← Finset.sum_add_distrib, Finset.mul_sum]
    rw [hfac]; ring
  rw [hlhs, hrhs]

theorem dotProduct_gluMatrix_even_eq_bilinearMatrix {m n p : ℕ} {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (Wg Wu : Matrix (Fin m) (Fin n) ℝ) (Wd : Matrix (Fin p) (Fin m) ℝ)
    (v : Fin p → ℝ) (x : Fin n → ℝ) :
    dotProduct v (gluMatrix ψ Wg Wu Wd x + gluMatrix ψ Wg Wu Wd (-x)) =
      dotProduct x ((bilinearMatrix Wg Wu Wd v).mulVec x) := by
  rw [gluMatrix_even_eq_bilinearMLPOut hψ, dotProduct_bilinearMLPOut_eq_bilinearMatrix]

/-- Squared Frobenius norm `‖M‖_F² = ∑_{r,c} M_{rc}²`. -/
def frobNormSq {r c : Type*} [Fintype r] [Fintype c] (M : Matrix r c ℝ) : ℝ :=
  ∑ a : r, ∑ b : c, (M a b) ^ 2

/-- Frobenius norm `‖M‖_F = √(∑_{r,c} M_{rc}²)`. -/
noncomputable def frobNorm {r c : Type*} [Fintype r] [Fintype c] (M : Matrix r c ℝ) : ℝ :=
  Real.sqrt (frobNormSq M)

theorem frobNormSq_nonneg {r c : Type*} [Fintype r] [Fintype c] (M : Matrix r c ℝ) :
    0 ≤ frobNormSq M :=
  Finset.sum_nonneg fun _ _ => Finset.sum_nonneg fun _ _ => sq_nonneg _

theorem frobNormSq_transpose {r c : Type*} [Fintype r] [Fintype c] (M : Matrix r c ℝ) :
    frobNormSq Mᵀ = frobNormSq M := by
  unfold frobNormSq; rw [Finset.sum_comm]; rfl

theorem frobNormSq_mul_le {r k c : Type*} [Fintype r] [Fintype k] [Fintype c]
    (A : Matrix r k ℝ) (B : Matrix k c ℝ) :
    frobNormSq (A * B) ≤ frobNormSq A * frobNormSq B := by
  unfold frobNormSq
  calc ∑ a : r, ∑ b : c, ((A * B) a b) ^ 2
      ≤ ∑ a : r, ∑ b : c, (∑ j : k, (A a j) ^ 2) * (∑ j : k, (B j b) ^ 2) :=
        Finset.sum_le_sum fun a _ => Finset.sum_le_sum fun b _ => by
          simpa only [Matrix.mul_apply] using
            Finset.sum_mul_sq_le_sq_mul_sq Finset.univ (fun j => A a j) (fun j => B j b)
    _ = (∑ a : r, ∑ j : k, (A a j) ^ 2) * (∑ b : c, ∑ j : k, (B j b) ^ 2) := by
        simp_rw [← Finset.mul_sum, ← Finset.sum_mul]
    _ = (∑ a : r, ∑ j : k, (A a j) ^ 2) * (∑ j : k, ∑ b : c, (B j b) ^ 2) := by
        congr 1; exact Finset.sum_comm

theorem frobNorm_mul_le {r k c : Type*} [Fintype r] [Fintype k] [Fintype c]
    (A : Matrix r k ℝ) (B : Matrix k c ℝ) :
    frobNorm (A * B) ≤ frobNorm A * frobNorm B := by
  unfold frobNorm
  rw [← Real.sqrt_mul (frobNormSq_nonneg A)]
  exact Real.sqrt_le_sqrt (frobNormSq_mul_le A B)

theorem frobNorm_transpose {r c : Type*} [Fintype r] [Fintype c] (M : Matrix r c ℝ) :
    frobNorm Mᵀ = frobNorm M := by
  unfold frobNorm; rw [frobNormSq_transpose]

theorem circuit_key_trace_eq_frobSq {r n : Type*} [Fintype r] [Fintype n] [DecidableEq n]
    (M : Matrix r n ℝ) (P : Matrix n n ℝ) (hPsym : P.IsSymm) (hPidem : P * P = P) :
    (Mᵀ * M * P).trace = frobNormSq (M * P) := by
  have hcyc : (Mᵀ * M * P).trace = ((M * P)ᵀ * (M * P)).trace := by
    calc (Mᵀ * M * P).trace
        = (Mᵀ * M * (P * P)).trace := by rw [hPidem]
      _ = ((Mᵀ * M * P) * P).trace := by simp only [Matrix.mul_assoc]
      _ = (P * (Mᵀ * M * P)).trace := Matrix.trace_mul_comm _ _
      _ = (Pᵀ * Mᵀ * (M * P)).trace := by rw [hPsym.eq]; simp only [Matrix.mul_assoc]
      _ = ((M * P)ᵀ * (M * P)).trace := by rw [Matrix.transpose_mul]
  rw [hcyc]
  simp only [frobNormSq, Matrix.trace, Matrix.diag, Matrix.mul_apply, Matrix.transpose_apply]
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun a _ => Finset.sum_congr rfl fun j _ => by ring

/-- Completely positive (Kraus) Heisenberg pullback channel `Φ_M(E) = ∑ k, (M k)ᵀ * E * (M k)`. -/
def krausPullback {ι m n : Type*} [Fintype ι] [Fintype m]
    (M : ι → Matrix m n ℝ) (E : Matrix m m ℝ) : Matrix n n ℝ :=
  ∑ k : ι, (M k)ᵀ * E * M k

/-- Completely positive (Kraus) Schrödinger pushforward channel `Φ_M†(Sig) = ∑ k, M_k Sig M_kᵀ`. -/
def krausPushforward {ι m n : Type*} [Fintype ι] [Fintype n]
    (M : ι → Matrix m n ℝ) (Sig : Matrix n n ℝ) : Matrix m m ℝ :=
  ∑ k : ι, M k * Sig * (M k)ᵀ

/-- 1-hop Schrödinger–Heisenberg Hilbert–Schmidt duality: `tr(Sig Φ_M(E)) = tr(Φ_M†(Sig) E)`. -/
theorem kraus_hilbert_schmidt_duality {ι m n : Type*}
    [Fintype ι] [Fintype m] [Fintype n] [DecidableEq m] [DecidableEq n]
    (M : ι → Matrix m n ℝ) (Sig : Matrix n n ℝ) (E : Matrix m m ℝ) :
    (Sig * krausPullback M E).trace = (krausPushforward M Sig * E).trace := by
  unfold krausPullback krausPushforward
  rw [Matrix.mul_sum, Matrix.sum_mul, Matrix.trace_sum, Matrix.trace_sum]
  refine Finset.sum_congr rfl fun k _ => ?_
  calc (Sig * ((M k)ᵀ * E * M k)).trace
      = ((Sig * (M k)ᵀ) * (E * M k)).trace := by simp only [Matrix.mul_assoc]
    _ = ((E * M k) * (Sig * (M k)ᵀ)).trace := Matrix.trace_mul_comm _ _
    _ = (E * (M k * Sig * (M k)ᵀ)).trace := by simp only [Matrix.mul_assoc]
    _ = (M k * Sig * (M k)ᵀ * E).trace := Matrix.trace_mul_comm _ _

/-- `L`-hop backward Heisenberg Kraus pullback chain. -/
def krausPullbackChain {ι n : Type*} [Fintype ι] [Fintype n] :
    List (ι → Matrix n n ℝ) → Matrix n n ℝ → Matrix n n ℝ
  | [], E => E
  | M :: rest, E => krausPullback M (krausPullbackChain rest E)

/-- `L`-hop forward Schrödinger Kraus pushforward chain. -/
def krausPushforwardChain {ι n : Type*} [Fintype ι] [Fintype n] :
    List (ι → Matrix n n ℝ) → Matrix n n ℝ → Matrix n n ℝ
  | [], Sig => Sig
  | M :: rest, Sig => krausPushforwardChain rest (krausPushforward M Sig)

/-- Exact `L`-hop iterated Schrödinger–Heisenberg duality:
`tr(Sig * Φ^[L](E)) = tr((Φ†)^[L](Sig) * E)`. -/
theorem kraus_lhop_duality {ι n : Type*} [Fintype ι] [Fintype n] [DecidableEq n] :
    ∀ (Ms : List (ι → Matrix n n ℝ)) (Sig E : Matrix n n ℝ),
      (Sig * krausPullbackChain Ms E).trace = (krausPushforwardChain Ms Sig * E).trace
  | [], _, _ => rfl
  | M :: rest, Sig, E => by
    simp only [krausPullbackChain, krausPushforwardChain]
    rw [kraus_hilbert_schmidt_duality M Sig (krausPullbackChain rest E)]
    exact kraus_lhop_duality rest (krausPushforward M Sig) E

end GaugeBilinearAndKrausPrimitives

end FoundationalPrimitives

/-! ## Section 1: 2-Layer Attention Circuit Composition Algebra -/

section AttentionCircuitCompositionAlgebra

section PathExpansion

variable {N d H₁ H₂ : Type*} [Fintype N] [Fintype d] [Fintype H₁] [Fintype H₂]

/-- Residual multi-head attention layer output:
`X' = X + ∑_h A_h X OV_h` (with token rows `N` and model dimension `d`). -/
def attnLayerOut (A : H₁ → Matrix N N ℝ) (OV : H₁ → Matrix d d ℝ)
    (X : Matrix N d ℝ) : Matrix N d ℝ :=
  X + ∑ h : H₁, A h * X * OV h

/-- Virtual attention pattern formed by composing Layer-2 head `A₂` after Layer-1 head `A₁`. -/
def virtualHeadPattern (A₂ A₁ : Matrix N N ℝ) : Matrix N N ℝ :=
  A₂ * A₁

/-- Virtual OV circuit formed by composing Layer-1 `OV₁` then Layer-2 `OV₂` (acting on row vectors). -/
def virtualHeadOV (OV₁ OV₂ : Matrix d d ℝ) : Matrix d d ℝ :=
  OV₁ * OV₂

/-- Factored head OV circuit `W_V * W_O` through value-head dimension `dv`. -/
def ovCircuit {dv : Type*} [Fintype dv] (W_V : Matrix d dv ℝ) (W_O : Matrix dv d ℝ) :
    Matrix d d ℝ :=
  W_V * W_O

/-- **Exact Zero-Residual 2-Layer Path-Expansion Identity (Elhage et al. 2021):**
Composing two multi-head residual attention layers decomposes identically into:
Direct path + Layer-1 direct heads + Layer-2 direct heads + Virtual Attention Heads
`(A₂ k * A₁ h) * X₀ * (OV₁ h * OV₂ k)`. -/
theorem twoLayer_path_expansion_exact
    (A₁ : H₁ → Matrix N N ℝ) (OV₁ : H₁ → Matrix d d ℝ)
    (A₂ : H₂ → Matrix N N ℝ) (OV₂ : H₂ → Matrix d d ℝ)
    (X₀ : Matrix N d ℝ) :
    attnLayerOut A₂ OV₂ (attnLayerOut A₁ OV₁ X₀) =
      X₀ +
        (∑ h : H₁, A₁ h * X₀ * OV₁ h) +
        (∑ k : H₂, A₂ k * X₀ * OV₂ k) +
        ∑ k : H₂, ∑ h : H₁,
          virtualHeadPattern (A₂ k) (A₁ h) * X₀ * virtualHeadOV (OV₁ h) (OV₂ k) := by
  unfold attnLayerOut virtualHeadPattern virtualHeadOV
  have hterm : ∀ k : H₂,
      A₂ k * (X₀ + ∑ h : H₁, A₁ h * X₀ * OV₁ h) * OV₂ k =
        A₂ k * X₀ * OV₂ k + ∑ h : H₁, (A₂ k * A₁ h) * X₀ * (OV₁ h * OV₂ k) := by
    intro k
    rw [Matrix.mul_add, Matrix.add_mul, Matrix.mul_sum, Matrix.sum_mul]
    congr 1
    refine Finset.sum_congr rfl fun h _ => ?_
    simp only [Matrix.mul_assoc]
  simp_rw [hterm, Finset.sum_add_distrib, add_assoc]

/-- Zero-residual formulation of the 2-layer path expansion (`residual = 0` identically). -/
theorem twoLayer_path_residual_zero
    (A₁ : H₁ → Matrix N N ℝ) (OV₁ : H₁ → Matrix d d ℝ)
    (A₂ : H₂ → Matrix N N ℝ) (OV₂ : H₂ → Matrix d d ℝ)
    (X₀ : Matrix N d ℝ) :
    attnLayerOut A₂ OV₂ (attnLayerOut A₁ OV₁ X₀) -
      (X₀ +
        (∑ h : H₁, A₁ h * X₀ * OV₁ h) +
        (∑ k : H₂, A₂ k * X₀ * OV₂ k) +
        ∑ k : H₂, ∑ h : H₁,
          virtualHeadPattern (A₂ k) (A₁ h) * X₀ * virtualHeadOV (OV₁ h) (OV₂ k)) = 0 := by
  rw [twoLayer_path_expansion_exact, sub_self]

/-- Every virtual attention pattern composed from row-stochastic heads is row-stochastic. -/
theorem virtualHead_isRowStochastic {A₂ A₁ : Matrix N N ℝ}
    (hA₂ : IsRowStochastic A₂) (hA₁ : IsRowStochastic A₁) :
    IsRowStochastic (virtualHeadPattern A₂ A₁) :=
  isRowStochastic_mul hA₂ hA₁

omit [Fintype d] in
/-- **Exact `GL(d_v)` `OV` Gauge Invariance:** replacing `(W_V, W_O)` by `(W_V G, G⁻¹ W_O)` for any
`G * Ginv = 1` leaves `OV = W_V W_O` identically unchanged. -/
theorem ov_gl_gauge_invariant {dv : Type*} [Fintype dv] [DecidableEq dv]
    (W_V : Matrix d dv ℝ) (W_O : Matrix dv d ℝ)
    (G Ginv : Matrix dv dv ℝ) (hG : G * Ginv = 1) :
    ovCircuit (W_V * G) (Ginv * W_O) = ovCircuit W_V W_O := by
  unfold ovCircuit
  rw [Matrix.mul_assoc, ← Matrix.mul_assoc G Ginv W_O, hG, Matrix.one_mul]

/-- Every term of the 2-layer path expansion (Layer-1 heads, Layer-2 heads, and every Virtual Head
`OV₁ h * OV₂ k`) is strictly invariant under independent per-head `GL(d_v)` gauge transformations. -/
theorem twoLayer_path_ov_gl_gauge_invariant {dv₁ dv₂ : Type*}
    [Fintype dv₁] [DecidableEq dv₁] [Fintype dv₂] [DecidableEq dv₂]
    (A₁ : H₁ → Matrix N N ℝ) (W_V₁ : H₁ → Matrix d dv₁ ℝ) (W_O₁ : H₁ → Matrix dv₁ d ℝ)
    (G₁ Ginv₁ : H₁ → Matrix dv₁ dv₁ ℝ) (hG₁ : ∀ h, G₁ h * Ginv₁ h = 1)
    (A₂ : H₂ → Matrix N N ℝ) (W_V₂ : H₂ → Matrix d dv₂ ℝ) (W_O₂ : H₂ → Matrix dv₂ d ℝ)
    (G₂ Ginv₂ : H₂ → Matrix dv₂ dv₂ ℝ) (hG₂ : ∀ k, G₂ k * Ginv₂ k = 1)
    (X₀ : Matrix N d ℝ) :
    attnLayerOut A₂ (fun k => ovCircuit (W_V₂ k * G₂ k) (Ginv₂ k * W_O₂ k))
      (attnLayerOut A₁ (fun h => ovCircuit (W_V₁ h * G₁ h) (Ginv₁ h * W_O₁ h)) X₀) =
      attnLayerOut A₂ (fun k => ovCircuit (W_V₂ k) (W_O₂ k))
        (attnLayerOut A₁ (fun h => ovCircuit (W_V₁ h) (W_O₁ h)) X₀) := by
  have h1 : (fun h => ovCircuit (W_V₁ h * G₁ h) (Ginv₁ h * W_O₁ h)) =
      (fun h => ovCircuit (W_V₁ h) (W_O₁ h)) := by
    funext h; exact ov_gl_gauge_invariant (W_V₁ h) (W_O₁ h) (G₁ h) (Ginv₁ h) (hG₁ h)
  have h2 : (fun k => ovCircuit (W_V₂ k * G₂ k) (Ginv₂ k * W_O₂ k)) =
      (fun k => ovCircuit (W_V₂ k) (W_O₂ k)) := by
    funext k; exact ov_gl_gauge_invariant (W_V₂ k) (W_O₂ k) (G₂ k) (Ginv₂ k) (hG₂ k)
  rw [h1, h2]

end PathExpansion

section VirtualHeadContraction

variable {N : Type*} [Fintype N] [Nonempty N]

/-- Submultiplicativity of the Dobrushin ergodicity coefficient on any virtual attention head
formed by two softmax attention layers. -/
theorem virtualHead_dobrushin_le_mul (β₁ β₂ : ℝ) (L₁ L₂ : Matrix N N ℝ) :
    dobrushin (virtualHeadPattern (rowSoftmaxTemp β₂ L₂) (rowSoftmaxTemp β₁ L₁)) ≤
      dobrushin (rowSoftmaxTemp β₂ L₂) * dobrushin (rowSoftmaxTemp β₁ L₁) :=
  dobrushin_mul_le (rowSoftmaxTemp_isRowStochastic β₂ L₂) (rowSoftmaxTemp β₁ L₁)

/-- **Virtual-Head Dobrushin–Hodge Double Contraction:**
`τ(A₂ * A₁) ≤ tanh(β₂ Ω(L₂) / 4) * tanh(β₁ Ω(L₁) / 4)`. -/
theorem virtualHead_dobrushin_hodge_contraction {β₁ β₂ : ℝ} (hβ₁ : 0 ≤ β₁) (hβ₂ : 0 ≤ β₂)
    (L₁ L₂ : Matrix N N ℝ) :
    dobrushin (virtualHeadPattern (rowSoftmaxTemp β₂ L₂) (rowSoftmaxTemp β₁ L₁)) ≤
      Real.tanh (β₂ * hodgeOscillation L₂ / 4) * Real.tanh (β₁ * hodgeOscillation L₁ / 4) := by
  have hmul := virtualHead_dobrushin_le_mul β₁ β₂ L₁ L₂
  have h1 : dobrushin (rowSoftmaxTemp β₁ L₁) ≤ Real.tanh (β₁ * hodgeOscillation L₁ / 4) := by
    rw [dobrushin_eq_dobrushinCoeff]
    exact (dobrushin_rowSoftmaxTemp_le_tanh_hodge β₁ hβ₁ L₁).1
  have h2 : dobrushin (rowSoftmaxTemp β₂ L₂) ≤ Real.tanh (β₂ * hodgeOscillation L₂ / 4) := by
    rw [dobrushin_eq_dobrushinCoeff]
    exact (dobrushin_rowSoftmaxTemp_le_tanh_hodge β₂ hβ₂ L₂).1
  have h1_nn : 0 ≤ dobrushin (rowSoftmaxTemp β₁ L₁) := dobrushin_nonneg _
  have h2_nn : 0 ≤ Real.tanh (β₂ * hodgeOscillation L₂ / 4) := le_trans (dobrushin_nonneg _) h2
  exact le_trans hmul (mul_le_mul h2 h1 h1_nn h2_nn)

/-- Equivalent `dobrushinCoeff` phrasing of the virtual-head double contraction. -/
theorem virtualHead_dobrushinCoeff_hodge_contraction {β₁ β₂ : ℝ} (hβ₁ : 0 ≤ β₁) (hβ₂ : 0 ≤ β₂)
    (L₁ L₂ : Matrix N N ℝ) :
    dobrushinCoeff (virtualHeadPattern (rowSoftmaxTemp β₂ L₂) (rowSoftmaxTemp β₁ L₁)) ≤
      Real.tanh (β₂ * hodgeOscillation L₂ / 4) * Real.tanh (β₁ * hodgeOscillation L₁ / 4) := by
  rw [← dobrushin_eq_dobrushinCoeff]
  exact virtualHead_dobrushin_hodge_contraction hβ₁ hβ₂ L₁ L₂

/-- **Virtual-Head Value-Diameter Hodge Contraction:** in any real normed space `E`, a virtual
head `A₂ * A₁` contracts token value diameter by `tanh(β₂ Ω(L₂) / 4) * tanh(β₁ Ω(L₁) / 4)`. -/
theorem virtualHead_diam_hodge_contraction {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    {β₁ β₂ : ℝ} (hβ₁ : 0 ≤ β₁) (hβ₂ : 0 ≤ β₂) (L₁ L₂ : Matrix N N ℝ) (V : N → E) :
    vecDiam (matApply (virtualHeadPattern (rowSoftmaxTemp β₂ L₂) (rowSoftmaxTemp β₁ L₁)) V) ≤
      Real.tanh (β₂ * hodgeOscillation L₂ / 4) * Real.tanh (β₁ * hodgeOscillation L₁ / 4) *
        vecDiam V := by
  have hstoch : IsRowStochastic (virtualHeadPattern (rowSoftmaxTemp β₂ L₂) (rowSoftmaxTemp β₁ L₁)) :=
    virtualHead_isRowStochastic (rowSoftmaxTemp_isRowStochastic β₂ L₂)
      (rowSoftmaxTemp_isRowStochastic β₁ L₁)
  exact le_trans (dobrushin_diam_contraction hstoch V)
    (mul_le_mul_of_nonneg_right (virtualHead_dobrushin_hodge_contraction hβ₁ hβ₂ L₁ L₂)
      (vecDiam_nonneg V))

/-- If Layer-1 has zero 4-cycle Hodge oscillation (`Ω(L₁) = 0`), then every virtual head `A₂ * A₁`
collapses identically to rank 1. -/
theorem virtualHead_rankOne_of_layer1_flat {β₁ β₂ : ℝ} (hβ₁ : 0 ≤ β₁) (hβ₂ : 0 ≤ β₂)
    {L₁ : Matrix N N ℝ} (L₂ : Matrix N N ℝ) (hflat : hodgeOscillation L₁ = 0) :
    ∀ i i' j : N,
      virtualHeadPattern (rowSoftmaxTemp β₂ L₂) (rowSoftmaxTemp β₁ L₁) i j =
        virtualHeadPattern (rowSoftmaxTemp β₂ L₂) (rowSoftmaxTemp β₁ L₁) i' j := by
  rw [← dobrushin_eq_zero_iff]
  apply le_antisymm _ (dobrushin_nonneg _)
  have h := virtualHead_dobrushin_hodge_contraction hβ₁ hβ₂ L₁ L₂
  rw [hflat, mul_zero, zero_div, Real.tanh_zero, mul_zero] at h
  exact h

/-- If Layer-2 has zero 4-cycle Hodge oscillation (`Ω(L₂) = 0`), then every virtual head `A₂ * A₁`
collapses identically to rank 1. -/
theorem virtualHead_rankOne_of_layer2_flat {β₁ β₂ : ℝ} (hβ₁ : 0 ≤ β₁) (hβ₂ : 0 ≤ β₂)
    (L₁ : Matrix N N ℝ) {L₂ : Matrix N N ℝ} (hflat : hodgeOscillation L₂ = 0) :
    ∀ i i' j : N,
      virtualHeadPattern (rowSoftmaxTemp β₂ L₂) (rowSoftmaxTemp β₁ L₁) i j =
        virtualHeadPattern (rowSoftmaxTemp β₂ L₂) (rowSoftmaxTemp β₁ L₁) i' j := by
  rw [← dobrushin_eq_zero_iff]
  apply le_antisymm _ (dobrushin_nonneg _)
  have h := virtualHead_dobrushin_hodge_contraction hβ₁ hβ₂ L₁ L₂
  rw [hflat, mul_zero, zero_div, Real.tanh_zero, zero_mul] at h
  exact h

end VirtualHeadContraction

section QKComposition

variable {N d dk H₁ : Type*} [Fintype N] [Fintype d] [Fintype dk] [Fintype H₁]

/-- Attention pre-softmax QK logit matrix `(X W_Q) (X W_K)ᵀ`. -/
def qkLogits (X : Matrix N d ℝ) (W_Q W_K : Matrix d dk ℝ) : Matrix N N ℝ :=
  (X * W_Q) * (X * W_K)ᵀ

omit [Fintype N] in
/-- Bilinear form identity `qkLogits X W_Q W_K = X * (W_Q * W_Kᵀ) * Xᵀ`. -/
theorem qkLogits_eq_bilinear (X : Matrix N d ℝ) (W_Q W_K : Matrix d dk ℝ) :
    qkLogits X W_Q W_K = X * (W_Q * W_Kᵀ) * Xᵀ := by
  unfold qkLogits; rw [Matrix.transpose_mul]; simp only [Matrix.mul_assoc]

/-- Direct (residual-skip) QK logit contribution. -/
def qkDirect (X₀ : Matrix N d ℝ) (W_Q W_K : Matrix d dk ℝ) : Matrix N N ℝ :=
  (X₀ * W_Q) * (X₀ * W_K)ᵀ

/-- Q-Composition logit contribution `(ΔX W_Q)(X₀ W_K)ᵀ`. -/
def qkQComp (X₀ ΔX : Matrix N d ℝ) (W_Q W_K : Matrix d dk ℝ) : Matrix N N ℝ :=
  (ΔX * W_Q) * (X₀ * W_K)ᵀ

/-- K-Composition logit contribution `(X₀ W_Q)(ΔX W_K)ᵀ`. -/
def qkKComp (X₀ ΔX : Matrix N d ℝ) (W_Q W_K : Matrix d dk ℝ) : Matrix N N ℝ :=
  (X₀ * W_Q) * (ΔX * W_K)ᵀ

/-- Joint QK-Composition logit contribution `(ΔX W_Q)(ΔX W_K)ᵀ`. -/
def qkQKComp (ΔX : Matrix N d ℝ) (W_Q W_K : Matrix d dk ℝ) : Matrix N N ℝ :=
  (ΔX * W_Q) * (ΔX * W_K)ᵀ

omit [Fintype N] in
/-- **Exact 4-Term Q/K-Composition Decomposition:**
For any residual update `X₁ = X₀ + ΔX`, Layer-2 attention logits decompose with zero residual into
`Direct + Q-Composition + K-Composition + QK-Composition`. -/
theorem qk_composition_four_term_exact (X₀ ΔX : Matrix N d ℝ) (W_Q W_K : Matrix d dk ℝ) :
    qkLogits (X₀ + ΔX) W_Q W_K =
      qkDirect X₀ W_Q W_K + qkQComp X₀ ΔX W_Q W_K +
        qkKComp X₀ ΔX W_Q W_K + qkQKComp ΔX W_Q W_K := by
  unfold qkLogits qkDirect qkQComp qkKComp qkQKComp
  simp only [Matrix.add_mul, Matrix.mul_add, Matrix.transpose_add]
  abel

/-- **Exact Multi-Head Bilinear Q/K-Composition Expansion:**
When `ΔX = ∑_h A₁ h X₀ OV₁ h`, Q-Comp, K-Comp, and QK-Comp expand explicitly into per-head
bilinear circuits. -/
theorem qk_composition_head_expansion
    (A₁ : H₁ → Matrix N N ℝ) (OV₁ : H₁ → Matrix d d ℝ)
    (X₀ : Matrix N d ℝ) (W_Q W_K : Matrix d dk ℝ) :
    let ΔX : Matrix N d ℝ := ∑ h : H₁, A₁ h * X₀ * OV₁ h
    qkQComp X₀ ΔX W_Q W_K =
        ∑ h : H₁, A₁ h * X₀ * (OV₁ h * W_Q * W_Kᵀ) * X₀ᵀ ∧
      qkKComp X₀ ΔX W_Q W_K =
        ∑ h : H₁, X₀ * (W_Q * W_Kᵀ * (OV₁ h)ᵀ) * X₀ᵀ * (A₁ h)ᵀ ∧
      qkQKComp ΔX W_Q W_K =
        ∑ h₁ : H₁, ∑ h₂ : H₁,
          A₁ h₁ * X₀ * (OV₁ h₁ * W_Q * W_Kᵀ * (OV₁ h₂)ᵀ) * X₀ᵀ * (A₁ h₂)ᵀ := by
  dsimp only
  refine ⟨?_, ?_, ?_⟩
  · unfold qkQComp
    rw [Matrix.sum_mul, Matrix.sum_mul, Matrix.transpose_mul]
    refine Finset.sum_congr rfl fun h _ => ?_
    simp only [Matrix.mul_assoc]
  · unfold qkKComp
    rw [Matrix.sum_mul, Matrix.transpose_sum, Matrix.mul_sum]
    refine Finset.sum_congr rfl fun h _ => ?_
    rw [Matrix.transpose_mul, Matrix.transpose_mul, Matrix.transpose_mul]
    simp only [Matrix.mul_assoc]
  · unfold qkQKComp
    have hK : (∑ h : H₁, A₁ h * X₀ * OV₁ h) * W_K = ∑ h : H₁, A₁ h * X₀ * OV₁ h * W_K :=
      Matrix.sum_mul _ _ _
    rw [Matrix.sum_mul, hK, Matrix.transpose_sum, Matrix.sum_mul]
    refine Finset.sum_congr rfl fun h₁ _ => ?_
    rw [Matrix.mul_sum]
    refine Finset.sum_congr rfl fun h₂ _ => ?_
    rw [Matrix.transpose_mul, Matrix.transpose_mul, Matrix.transpose_mul]
    simp only [Matrix.mul_assoc]

omit [Fintype N] in
/-- **Term-Wise `GL(d_k)` Gauge Invariance of Q/K-Composition:**
Under `(W_Q, W_K) ↦ (W_Q G, W_K (G⁻¹)ᵀ)` with `G * Ginv = 1`, all four terms and total Layer-2
logits are individually identically invariant. -/
theorem qk_composition_gl_dk_gauge_invariant [DecidableEq dk]
    (X₀ ΔX : Matrix N d ℝ) (W_Q W_K : Matrix d dk ℝ)
    (G Ginv : Matrix dk dk ℝ) (hG : G * Ginv = 1) :
    qkDirect X₀ (W_Q * G) (W_K * Ginvᵀ) = qkDirect X₀ W_Q W_K ∧
      qkQComp X₀ ΔX (W_Q * G) (W_K * Ginvᵀ) = qkQComp X₀ ΔX W_Q W_K ∧
      qkKComp X₀ ΔX (W_Q * G) (W_K * Ginvᵀ) = qkKComp X₀ ΔX W_Q W_K ∧
      qkQKComp ΔX (W_Q * G) (W_K * Ginvᵀ) = qkQKComp ΔX W_Q W_K ∧
      qkLogits (X₀ + ΔX) (W_Q * G) (W_K * Ginvᵀ) = qkLogits (X₀ + ΔX) W_Q W_K := by
  have hpair : ∀ U V : Matrix N d ℝ,
      (U * (W_Q * G)) * (V * (W_K * Ginvᵀ))ᵀ = (U * W_Q) * (V * W_K)ᵀ := fun U V => by
    rw [← Matrix.mul_assoc U W_Q G, ← Matrix.mul_assoc V W_K Ginvᵀ]
    exact qkLogits_gl_gauge_invariant (U * W_Q) (V * W_K) G Ginv hG
  exact ⟨hpair X₀ X₀, hpair ΔX X₀, hpair X₀ ΔX, hpair ΔX ΔX, hpair (X₀ + ΔX) (X₀ + ΔX)⟩

/-- **Term-Wise `GL(d_v)` Gauge Invariance of Q/K-Composition.** -/
theorem qk_composition_gl_dv_gauge_invariant {dv : Type*} [Fintype dv] [DecidableEq dv]
    (A₁ : H₁ → Matrix N N ℝ) (W_V : H₁ → Matrix d dv ℝ) (W_O : H₁ → Matrix dv d ℝ)
    (G Ginv : H₁ → Matrix dv dv ℝ) (hG : ∀ h, G h * Ginv h = 1)
    (X₀ : Matrix N d ℝ) (W_Q W_K : Matrix d dk ℝ) :
    let ΔX := ∑ h : H₁, A₁ h * X₀ * ovCircuit (W_V h) (W_O h)
    let ΔX' := ∑ h : H₁, A₁ h * X₀ * ovCircuit (W_V h * G h) (Ginv h * W_O h)
    qkQComp X₀ ΔX' W_Q W_K = qkQComp X₀ ΔX W_Q W_K ∧
      qkKComp X₀ ΔX' W_Q W_K = qkKComp X₀ ΔX W_Q W_K ∧
      qkQKComp ΔX' W_Q W_K = qkQKComp ΔX W_Q W_K ∧
      qkLogits (X₀ + ΔX') W_Q W_K = qkLogits (X₀ + ΔX) W_Q W_K := by
  have hΔ : (∑ h : H₁, A₁ h * X₀ * ovCircuit (W_V h * G h) (Ginv h * W_O h)) =
      ∑ h : H₁, A₁ h * X₀ * ovCircuit (W_V h) (W_O h) := by
    refine Finset.sum_congr rfl fun h _ => ?_
    rw [ov_gl_gauge_invariant (W_V h) (W_O h) (G h) (Ginv h) (hG h)]
  dsimp only; rw [hΔ]; exact ⟨rfl, rfl, rfl, rfl⟩

/-- **Orthogonal-Subspace Pure K-Composition Reduction:**
If every Layer-1 head writes into a subspace annihilated by `W_Q` (`∀ h, OV₁ h * W_Q = 0`), then
Q-Comp and QK-Comp vanish identically, leaving `Direct + K-Comp`. -/
theorem qk_composition_pure_k_comp_of_annihilated_q
    (A₁ : H₁ → Matrix N N ℝ) (OV₁ : H₁ → Matrix d d ℝ)
    (X₀ : Matrix N d ℝ) (W_Q W_K : Matrix d dk ℝ)
    (hann : ∀ h : H₁, OV₁ h * W_Q = 0) :
    let ΔX : Matrix N d ℝ := ∑ h : H₁, A₁ h * X₀ * OV₁ h
    qkQComp X₀ ΔX W_Q W_K = 0 ∧
      qkQKComp ΔX W_Q W_K = 0 ∧
      qkLogits (X₀ + ΔX) W_Q W_K = qkDirect X₀ W_Q W_K + qkKComp X₀ ΔX W_Q W_K := by
  have hΔQ : (∑ h : H₁, A₁ h * X₀ * OV₁ h) * W_Q = 0 := by
    rw [Matrix.sum_mul]
    refine Finset.sum_eq_zero fun h _ => ?_
    rw [Matrix.mul_assoc, Matrix.mul_assoc, hann h, Matrix.mul_zero, Matrix.mul_zero]
  have hQ0 : qkQComp X₀ (∑ h : H₁, A₁ h * X₀ * OV₁ h) W_Q W_K = 0 := by
    unfold qkQComp; rw [hΔQ, Matrix.zero_mul]
  have hQK0 : qkQKComp (∑ h : H₁, A₁ h * X₀ * OV₁ h) W_Q W_K = 0 := by
    unfold qkQKComp; rw [hΔQ, Matrix.zero_mul]
  refine ⟨hQ0, hQK0, ?_⟩
  rw [qk_composition_four_term_exact, hQ0, hQK0, add_zero, add_zero]

end QKComposition

section HardShiftInductionHead

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Causal previous-token shift operator: position `0` receives `0`, and `t > 0` receives `tok (t - 1)`. -/
def prevShift {N : ℕ} (tok : Fin N → E) (t : Fin N) : E :=
  if h : 0 < t.val then tok ⟨t.val - 1, by omega⟩ else 0

/-- Explicit `N × N` subdiagonal shift matrix realizing `prevShift`. -/
def prevShiftMatrix (N : ℕ) : Matrix (Fin N) (Fin N) ℝ :=
  fun t s => if t.val = s.val + 1 then 1 else 0

omit [InnerProductSpace ℝ E] in
theorem prevShift_zero {N : ℕ} (hN : 0 < N) (tok : Fin N → E) :
    prevShift tok ⟨0, hN⟩ = 0 := by simp [prevShift]

omit [InnerProductSpace ℝ E] in
theorem prevShift_succ {N : ℕ} (tok : Fin N → E) {p : Fin N} (hp : p.val + 1 < N) :
    prevShift tok ⟨p.val + 1, hp⟩ = tok p := by
  have hpos : 0 < p.val + 1 := Nat.succ_pos p.val
  simp [prevShift, hpos]

/-- Matrix-action realization: `prevShift tok = matApply (prevShiftMatrix N) tok` identically. -/
theorem prevShift_eq_matApply {N : ℕ} (tok : Fin N → E) (t : Fin N) :
    prevShift tok t = matApply (prevShiftMatrix N) tok t := by
  unfold prevShift matApply prevShiftMatrix
  split_ifs with hpos
  · let s₀ : Fin N := ⟨t.val - 1, by omega⟩
    have huniq : ∀ s : Fin N, (if t.val = s.val + 1 then (1 : ℝ) else 0) • tok s =
        if s = s₀ then tok s₀ else 0 := fun s => by
      by_cases hs : s = s₀
      · subst hs; have heq : t.val = s₀.val + 1 := by simp [s₀]; omega
        simp [heq]
      · have hne : t.val ≠ s.val + 1 := fun h => by
          apply hs; ext; simp [s₀]; omega
        simp [hs, hne]
    simp_rw [huniq]; simp [s₀]
  · symm
    refine Finset.sum_eq_zero fun s _ => ?_
    have hne : t.val ≠ s.val + 1 := by omega
    simp [hne]

/-- Layer-2 K-composition induction-head logit matching `tok t` against `prevShift tok s`. -/
noncomputable def inductionLogit {N : ℕ} (tok : Fin N → E) (t s : Fin N) : ℝ :=
  inner ℝ (tok t) (prevShift tok s)

theorem inductionLogit_succ_eq_inner {N : ℕ} (tok : Fin N → E) (T : Fin N)
    {p : Fin N} (hp : p.val + 1 < N) :
    inductionLogit tok T ⟨p.val + 1, hp⟩ = inner ℝ (tok T) (tok p) := by
  unfold inductionLogit; rw [prevShift_succ tok hp]

theorem inductionLogit_succ_self_eq_norm_sq {N : ℕ} (tok : Fin N → E) (T : Fin N)
    {p : Fin N} (hp : p.val + 1 < N) (hmatch : tok p = tok T) :
    inductionLogit tok T ⟨p.val + 1, hp⟩ = ‖tok T‖ ^ 2 := by
  rw [inductionLogit_succ_eq_inner tok T hp, hmatch, real_inner_self_eq_norm_sq]

/-- Exact 1-shot bigram induction-head attention mass lower bound. -/
theorem induction_head_mass_ge {N : ℕ} (hN : 1 ≤ N) {β Δ : ℝ} (hβ : 0 ≤ β)
    (tok : Fin N → E) (T s : Fin N)
    (hgap : ∀ j : Fin N, j ≠ s → Δ ≤ inductionLogit tok T s - inductionLogit tok T j) :
    needleMassBound N β Δ ≤ softmax β (inductionLogit tok T) s := by
  haveI : Nonempty (Fin N) := Fin.pos_iff_nonempty.mp (by omega)
  simpa [Fintype.card_fin] using needle_mass_ge hβ (inductionLogit tok T) s hgap

/-- Exact total-variation distance between a probability vector `p` and the point mass `δ_s`. -/
theorem tvDist_probVec_single {ι : Type*} [Fintype ι] [DecidableEq ι]
    {p : ι → ℝ} (hp : IsProbVec p) (s : ι) :
    tvDist p (Pi.single s (1 : ℝ) : ι → ℝ) = 1 - p s := by
  unfold tvDist
  have hsplit : ∑ j : ι, |p j - (Pi.single s (1 : ℝ) : ι → ℝ) j| =
      |p s - 1| + ∑ j ∈ Finset.univ.erase s, |p j - 0| := by
    rw [← Finset.add_sum_erase Finset.univ (fun j => |p j - (Pi.single s (1 : ℝ) : ι → ℝ) j|)
      (Finset.mem_univ s)]
    congr 1
    · simp [Pi.single_eq_same]
    · refine Finset.sum_congr rfl fun j hj => ?_
      rw [Pi.single_eq_of_ne (Finset.mem_erase.mp hj).1]
  have hps_le : p s ≤ 1 := by
    rw [← hp.2]; exact Finset.single_le_sum (fun j _ => hp.1 j) (Finset.mem_univ s)
  have hrest : ∑ j ∈ Finset.univ.erase s, |p j - 0| = 1 - p s := by
    have h1 : ∑ j ∈ Finset.univ.erase s, |p j - 0| = ∑ j ∈ Finset.univ.erase s, p j :=
      Finset.sum_congr rfl fun j _ => by rw [sub_zero, abs_of_nonneg (hp.1 j)]
    have h2 : p s + ∑ j ∈ Finset.univ.erase s, p j = 1 := by
      rw [Finset.add_sum_erase Finset.univ p (Finset.mem_univ s), hp.2]
    linarith
  rw [hsplit, hrest, abs_of_nonpos (by linarith)]; ring

/-- Exact copied-value error ceiling: `‖(∑_j p_j • V_j) - V_s‖ ≤ (1 - p_s) * D`. -/
theorem probVec_sub_target_norm_le {ι : Type*} [Fintype ι] [DecidableEq ι]
    {F : Type*} [NormedAddCommGroup F] [NormedSpace ℝ F]
    {p : ι → ℝ} (hp : IsProbVec p) (V : ι → F) {D : ℝ} (hD : ∀ j k : ι, ‖V j - V k‖ ≤ D) (s : ι) :
    ‖(∑ j : ι, p j • V j) - V s‖ ≤ (1 - p s) * D := by
  let q : ι → ℝ := Pi.single s (1 : ℝ)
  have hq_sum : ∑ j : ι, q j = 1 := by simp [q]
  have hq_val : ∑ j : ι, q j • V j = V s := by simp [q]
  rw [← hq_val, ← tvDist_probVec_single hp s]
  exact prob_diff_norm_le_tvDist_mul_diam hp.2 hq_sum V hD

/-- Exact 2-layer induction-head copying output error bound. -/
theorem induction_head_output_error_le {N : ℕ} (hN : 1 ≤ N)
    {F : Type*} [NormedAddCommGroup F] [NormedSpace ℝ F]
    {β Δ : ℝ} (hβ : 0 ≤ β) (tok : Fin N → E) (T s : Fin N)
    (hgap : ∀ j : Fin N, j ≠ s → Δ ≤ inductionLogit tok T s - inductionLogit tok T j)
    (V : Fin N → F) {D : ℝ} (hD : ∀ j k : Fin N, ‖V j - V k‖ ≤ D) :
    let p := softmax β (inductionLogit tok T)
    ‖(∑ j : Fin N, p j • V j) - V s‖ ≤ (1 - p s) * D ∧
      (1 - p s) * D ≤ (1 - needleMassBound N β Δ) * D := by
  haveI : Nonempty (Fin N) := Fin.pos_iff_nonempty.mp (by omega)
  have hp : IsProbVec (softmax β (inductionLogit tok T)) :=
    ⟨fun j => (softmax_pos β (inductionLogit tok T) j).le, softmax_sum_one β (inductionLogit tok T)⟩
  have hD_nn : 0 ≤ D := le_trans (norm_nonneg (V s - V s)) (hD s s)
  have hmass := induction_head_mass_ge hN hβ tok T s hgap
  exact ⟨probVec_sub_target_norm_le hp V hD s, mul_le_mul_of_nonneg_right (by linarith) hD_nn⟩

/-- **Supercritical Long-Context Exact Copying:** under `β(N) = c log N` with `1 < c * Δ`,
worst-case induction mass `→ 1` and worst-case copying error `→ 0` as `N → ∞`. -/
theorem induction_head_log_scaling_exact_copy {c Δ : ℝ} (hsup : 1 < c * Δ) (D : ℝ) :
    Tendsto (logScaledNeedleMass c Δ) atTop (nhds 1) ∧
      Tendsto (fun N : ℕ => (1 - logScaledNeedleMass c Δ N) * D) atTop (nhds 0) := by
  have hlim : Tendsto (logScaledNeedleMass c Δ) atTop (nhds 1) := needle_phase_supercritical hsup
  refine ⟨hlim, ?_⟩
  have h0 : (1 - (1 : ℝ)) * D = 0 := by ring
  rw [← h0]
  exact ((tendsto_const_nhds.sub hlim).mul tendsto_const_nhds)

/-- **Concrete Non-Vacuous Unit-Embedding Induction-Head Certificate.** -/
theorem induction_head_unit_margin_certificate {N : ℕ}
    {F : Type*} [NormedAddCommGroup F] [NormedSpace ℝ F]
    {β Δ : ℝ} (hβ : 0 ≤ β) (tok : Fin N → E) (T p : Fin N) (hp : p.val + 1 < N)
    (hunit : ‖tok T‖ = 1) (hmatch : tok p = tok T)
    (hsep : ∀ j : Fin N, j ≠ ⟨p.val + 1, hp⟩ → inner ℝ (tok T) (prevShift tok j) ≤ 1 - Δ)
    (V : Fin N → F) {D : ℝ} (hD : ∀ j k : Fin N, ‖V j - V k‖ ≤ D) :
    let s : Fin N := ⟨p.val + 1, hp⟩
    let attn := softmax β (inductionLogit tok T)
    needleMassBound N β Δ ≤ attn s ∧
      ‖(∑ j : Fin N, attn j • V j) - V s‖ ≤ (1 - needleMassBound N β Δ) * D := by
  have hN : 1 ≤ N := by omega
  have hgap : ∀ j : Fin N, j ≠ ⟨p.val + 1, hp⟩ →
      Δ ≤ inductionLogit tok T ⟨p.val + 1, hp⟩ - inductionLogit tok T j := fun j hj => by
    rw [inductionLogit_succ_self_eq_norm_sq tok T hp hmatch, hunit, one_pow]
    have hle := hsep j hj; unfold inductionLogit; linarith
  have hmass := induction_head_mass_ge hN hβ tok T ⟨p.val + 1, hp⟩ hgap
  have herr := induction_head_output_error_le hN hβ tok T ⟨p.val + 1, hp⟩ hgap V hD
  exact ⟨hmass, le_trans herr.1 herr.2⟩

end HardShiftInductionHead

end AttentionCircuitCompositionAlgebra

/-! ## Section 2: Arbitrary-Depth Multi-Layer Transformer Path Algebra & Skip Anti-Collapse -/

section MultiLayerTransformerPathAlgebra

section SubsetHelpers

/-- Restrict a subset `S ⊆ Fin (L + 1)` to its initial indices `Fin L`. -/
def restrictInit {L : ℕ} (S : Finset (Fin (L + 1))) : Finset (Fin L) :=
  Finset.univ.filter (fun i : Fin L => i.castSucc ∈ S)

/-- Embed a subset `S' ⊆ Fin L` into `Fin (L + 1)` without `Fin.last L`. -/
def liftInit {L : ℕ} (S' : Finset (Fin L)) : Finset (Fin (L + 1)) :=
  S'.map Fin.castSuccEmb

/-- Embed a subset `S' ⊆ Fin L` into `Fin (L + 1)` together with `Fin.last L`. -/
def liftInitWithLast {L : ℕ} (S' : Finset (Fin L)) : Finset (Fin (L + 1)) :=
  insert (Fin.last L) (liftInit S')

theorem mem_restrictInit_iff {L : ℕ} (S : Finset (Fin (L + 1))) (i : Fin L) :
    i ∈ restrictInit S ↔ i.castSucc ∈ S := by simp [restrictInit]

theorem last_notMem_liftInit {L : ℕ} (S' : Finset (Fin L)) :
    Fin.last L ∉ liftInit S' := by
  simp only [liftInit, Finset.mem_map, Fin.castSuccEmb_apply, not_exists, not_and]
  intro i _; exact Fin.castSucc_ne_last i

theorem last_mem_liftInitWithLast {L : ℕ} (S' : Finset (Fin L)) :
    Fin.last L ∈ liftInitWithLast S' := Finset.mem_insert_self _ _

theorem restrictInit_liftInit {L : ℕ} (S' : Finset (Fin L)) :
    restrictInit (liftInit S') = S' := by ext i; simp [restrictInit, liftInit]

theorem restrictInit_liftInitWithLast {L : ℕ} (S' : Finset (Fin L)) :
    restrictInit (liftInitWithLast S') = S' := by
  ext i; simp [restrictInit, liftInitWithLast, liftInit, Fin.castSucc_ne_last]

theorem liftInit_restrictInit_of_notMem {L : ℕ} {S : Finset (Fin (L + 1))}
    (hnot : Fin.last L ∉ S) : liftInit (restrictInit S) = S := by
  ext j; refine Fin.lastCases ?_ (fun i => ?_) j
  · simp [last_notMem_liftInit, hnot]
  · simp [liftInit, restrictInit]

theorem liftInitWithLast_restrictInit_of_mem {L : ℕ} {S : Finset (Fin (L + 1))}
    (hmem : Fin.last L ∈ S) : liftInitWithLast (restrictInit S) = S := by
  ext j; refine Fin.lastCases ?_ (fun i => ?_) j
  · simp [liftInitWithLast, hmem]
  · simp [liftInitWithLast, liftInit, restrictInit, Fin.castSucc_ne_last]

/-- Exact splitting of a sum over all `2^(L + 1)` subsets of `Fin (L + 1)` into those omitting
`Fin.last L` and those containing `Fin.last L`. -/
theorem sum_finset_fin_succ {M : Type*} [AddCommMonoid M] {L : ℕ}
    (f : Finset (Fin (L + 1)) → M) :
    ∑ S : Finset (Fin (L + 1)), f S =
      (∑ S' : Finset (Fin L), f (liftInit S')) +
        ∑ S' : Finset (Fin L), f (liftInitWithLast S') := by
  rw [← Finset.sum_filter_add_sum_filter_not (Finset.univ : Finset (Finset (Fin (L + 1))))
    (fun S => Fin.last L ∈ S), add_comm]
  congr 1
  · symm
    refine Finset.sum_bij (fun S' _ => liftInit S') ?_ ?_ ?_ (fun _ _ => rfl)
    · intro S' _; exact Finset.mem_filter.mpr ⟨Finset.mem_univ _, last_notMem_liftInit S'⟩
    · intro S₁ _ S₂ _ hEq
      have := congrArg restrictInit hEq; simpa [restrictInit_liftInit] using this
    · intro S hS
      exact ⟨restrictInit S, Finset.mem_univ _,
        liftInit_restrictInit_of_notMem (Finset.mem_filter.mp hS).2⟩
  · symm
    refine Finset.sum_bij (fun S' _ => liftInitWithLast S') ?_ ?_ ?_ (fun _ _ => rfl)
    · intro S' _; exact Finset.mem_filter.mpr ⟨Finset.mem_univ _, last_mem_liftInitWithLast S'⟩
    · intro S₁ _ S₂ _ hEq
      have := congrArg restrictInit hEq; simpa [restrictInit_liftInitWithLast] using this
    · intro S hS
      exact ⟨restrictInit S, Finset.mem_univ _,
        liftInitWithLast_restrictInit_of_mem (Finset.mem_filter.mp hS).2⟩

theorem prod_fin_succ_of_notMem {L : ℕ} (f : Fin (L + 1) → ℝ) {S : Finset (Fin (L + 1))}
    (hnot : Fin.last L ∉ S) :
    ∏ ℓ ∈ S, f ℓ = ∏ i ∈ restrictInit S, f i.castSucc := by
  conv_lhs => rw [← liftInit_restrictInit_of_notMem hnot]
  unfold liftInit; rw [Finset.prod_map]; rfl

theorem prod_fin_succ_of_mem {L : ℕ} (f : Fin (L + 1) → ℝ) {S : Finset (Fin (L + 1))}
    (hmem : Fin.last L ∈ S) :
    ∏ ℓ ∈ S, f ℓ = f (Fin.last L) * ∏ i ∈ restrictInit S, f i.castSucc := by
  conv_lhs => rw [← liftInitWithLast_restrictInit_of_mem hmem]
  unfold liftInitWithLast; rw [Finset.prod_insert (last_notMem_liftInit _)]
  unfold liftInit; rw [Finset.prod_map]; rfl

end SubsetHelpers

section ArbitraryDepthPathExpansion

variable {N d : Type*} [Fintype N] [DecidableEq N] [Fintype d] [DecidableEq d]

/-- Depth-`L` residual attention stack:
`X_0 = X₀`, `X_{ℓ+1} = X_ℓ + A_ℓ * X_ℓ * OV_ℓ` (`ℓ = 0, ..., L - 1`). -/
def stackOut :
    ∀ {L : ℕ}, (Fin L → Matrix N N ℝ) → (Fin L → Matrix d d ℝ) → Matrix N d ℝ → Matrix N d ℝ
  | 0, _, _, X₀ => X₀
  | L + 1, A, OV, X₀ =>
      let Xprev := stackOut (fun i : Fin L => A i.castSucc) (fun i : Fin L => OV i.castSucc) X₀
      Xprev + A (Fin.last L) * Xprev * OV (Fin.last L)

/-- Virtual attention pattern along active layer subset `S : Finset (Fin L)`:
multiplies `A_ℓ` in descending layer order, and `1` for `S = ∅`. -/
def pathAttn :
    ∀ {L : ℕ}, (Fin L → Matrix N N ℝ) → Finset (Fin L) → Matrix N N ℝ
  | 0, _, _ => 1
  | L + 1, A, S =>
      let prev := pathAttn (fun i : Fin L => A i.castSucc) (restrictInit S)
      if Fin.last L ∈ S then A (Fin.last L) * prev else prev

/-- Virtual OV circuit along active layer subset `S : Finset (Fin L)`:
multiplies `OV_ℓ` in ascending layer order, and `1` for `S = ∅`. -/
def pathOV :
    ∀ {L : ℕ}, (Fin L → Matrix d d ℝ) → Finset (Fin L) → Matrix d d ℝ
  | 0, _, _ => 1
  | L + 1, OV, S =>
      let prev := pathOV (fun i : Fin L => OV i.castSucc) (restrictInit S)
      if Fin.last L ∈ S then prev * OV (Fin.last L) else prev

theorem pathAttn_empty : ∀ {L : ℕ} (A : Fin L → Matrix N N ℝ), pathAttn A ∅ = 1
  | 0, _ => rfl
  | L + 1, A => by
    simp only [pathAttn, Finset.notMem_empty, ↓reduceIte]
    have hrem : restrictInit (∅ : Finset (Fin (L + 1))) = ∅ := by ext i; simp [restrictInit]
    rw [hrem]; exact pathAttn_empty (fun i : Fin L => A i.castSucc)

theorem pathOV_empty : ∀ {L : ℕ} (OV : Fin L → Matrix d d ℝ), pathOV OV ∅ = 1
  | 0, _ => rfl
  | L + 1, OV => by
    simp only [pathOV, Finset.notMem_empty, ↓reduceIte]
    have hrem : restrictInit (∅ : Finset (Fin (L + 1))) = ∅ := by ext i; simp [restrictInit]
    rw [hrem]; exact pathOV_empty (fun i : Fin L => OV i.castSucc)

theorem pathAttn_isRowStochastic :
    ∀ {L : ℕ} {A : Fin L → Matrix N N ℝ}, (∀ ℓ, IsRowStochastic (A ℓ)) →
      ∀ S : Finset (Fin L), IsRowStochastic (pathAttn A S)
  | 0, _, _, _ => isRowStochastic_one
  | L + 1, A, hA, S => by
    unfold pathAttn
    have ih := pathAttn_isRowStochastic (fun i : Fin L => hA i.castSucc) (restrictInit S)
    split_ifs
    · exact isRowStochastic_mul (hA (Fin.last L)) ih
    · exact ih

/-- Number of residual attention paths in a depth-`L` stack is identically `2^L`. -/
theorem path_count_eq_two_pow (L : ℕ) :
    (Finset.univ : Finset (Finset (Fin L))).card = 2 ^ L := by simp

/-- **Exact Arbitrary-Depth `2^L`-Path Residual Expansion:**
`stackOut A OV X₀ = ∑ S : Finset (Fin L), pathAttn A S * X₀ * pathOV OV S`. -/
theorem transformer_L_layer_path_expansion :
    ∀ {L : ℕ} (A : Fin L → Matrix N N ℝ) (OV : Fin L → Matrix d d ℝ) (X₀ : Matrix N d ℝ),
      stackOut A OV X₀ = ∑ S : Finset (Fin L), pathAttn A S * X₀ * pathOV OV S
  | 0, A, OV, X₀ => by
    have huniv : (Finset.univ : Finset (Finset (Fin 0))) = {∅} := by
      ext S; simp [Finset.eq_empty_of_isEmpty]
    rw [huniv, Finset.sum_singleton]; simp [stackOut, pathAttn, pathOV]
  | L + 1, A, OV, X₀ => by
    let A' : Fin L → Matrix N N ℝ := fun i => A i.castSucc
    let OV' : Fin L → Matrix d d ℝ := fun i => OV i.castSucc
    have ih := transformer_L_layer_path_expansion A' OV' X₀
    change stackOut A' OV' X₀ + A (Fin.last L) * stackOut A' OV' X₀ * OV (Fin.last L) = _
    rw [sum_finset_fin_succ]
    have h1 :
        ∑ S' : Finset (Fin L), pathAttn A (liftInit S') * X₀ * pathOV OV (liftInit S') =
          stackOut A' OV' X₀ := by
      rw [ih]
      refine Finset.sum_congr rfl fun S' _ => ?_
      simp only [pathAttn, pathOV, last_notMem_liftInit, ↓reduceIte, restrictInit_liftInit, A', OV']
    have h2 :
        ∑ S' : Finset (Fin L),
            pathAttn A (liftInitWithLast S') * X₀ * pathOV OV (liftInitWithLast S') =
          A (Fin.last L) * stackOut A' OV' X₀ * OV (Fin.last L) := by
      rw [ih, Matrix.mul_sum, Matrix.sum_mul]
      refine Finset.sum_congr rfl fun S' _ => ?_
      simp only [pathAttn, pathOV, last_mem_liftInitWithLast, ↓reduceIte,
        restrictInit_liftInitWithLast, A', OV', Matrix.mul_assoc]
    rw [h1, h2]

theorem transformer_L_layer_residual_zero {L : ℕ}
    (A : Fin L → Matrix N N ℝ) (OV : Fin L → Matrix d d ℝ) (X₀ : Matrix N d ℝ) :
    stackOut A OV X₀ - ∑ S : Finset (Fin L), pathAttn A S * X₀ * pathOV OV S = 0 := by
  rw [transformer_L_layer_path_expansion, sub_self]

/-- **Exact Skip-vs-Active Split:** separates the `S = ∅` identity skip path `X₀` from all
`2^L - 1` active attention paths (`S ≠ ∅`). -/
theorem transformer_L_layer_skip_split {L : ℕ}
    (A : Fin L → Matrix N N ℝ) (OV : Fin L → Matrix d d ℝ) (X₀ : Matrix N d ℝ) :
    stackOut A OV X₀ =
      X₀ + ∑ S ∈ (Finset.univ : Finset (Finset (Fin L))).erase ∅,
        pathAttn A S * X₀ * pathOV OV S := by
  rw [transformer_L_layer_path_expansion,
    ← Finset.add_sum_erase Finset.univ (fun S => pathAttn A S * X₀ * pathOV OV S)
      (Finset.mem_univ ∅),
    pathAttn_empty, pathOV_empty, Matrix.one_mul, Matrix.mul_one]

theorem pathAttn_two_univ_eq_virtualHead (A : Fin 2 → Matrix N N ℝ) :
    pathAttn A Finset.univ = virtualHeadPattern (A 1) (A 0) := by
  have h1 : restrictInit (Finset.univ : Finset (Fin 2)) = Finset.univ := by
    ext i; simp [restrictInit]
  simp only [pathAttn, Finset.mem_univ, ↓reduceIte, h1, Matrix.mul_one]; rfl

theorem pathOV_two_univ_eq_virtualHeadOV (OV : Fin 2 → Matrix d d ℝ) :
    pathOV OV Finset.univ = virtualHeadOV (OV 0) (OV 1) := by
  have h1 : restrictInit (Finset.univ : Finset (Fin 2)) = Finset.univ := by
    ext i; simp [restrictInit]
  simp only [pathOV, Finset.mem_univ, ↓reduceIte, h1, Matrix.one_mul]; rfl

omit [DecidableEq N] [DecidableEq d] in
/-- At `L = 2`, `stackOut` recovers the exact 4-term 2-layer expansion. -/
theorem stackOut_two_eq_four_term (A : Fin 2 → Matrix N N ℝ) (OV : Fin 2 → Matrix d d ℝ)
    (X₀ : Matrix N d ℝ) :
    stackOut A OV X₀ =
      X₀ + A 0 * X₀ * OV 0 + A 1 * X₀ * OV 1 +
        virtualHeadPattern (A 1) (A 0) * X₀ * virtualHeadOV (OV 0) (OV 1) := by
  change (X₀ + A 0 * X₀ * OV 0) + A 1 * (X₀ + A 0 * X₀ * OV 0) * OV 1 = _
  unfold virtualHeadPattern virtualHeadOV
  rw [Matrix.mul_add, Matrix.add_mul]
  simp only [Matrix.mul_assoc, add_assoc]

/-- Layer-wise `GL(d_v)` OV gauge invariance across all `2^L` virtual paths. -/
theorem pathOV_gl_dv_gauge_invariant {dv : Type*} [Fintype dv] [DecidableEq dv] {L : ℕ}
    (W_V : Fin L → Matrix d dv ℝ) (W_O : Fin L → Matrix dv d ℝ)
    (G Ginv : Fin L → Matrix dv dv ℝ) (hG : ∀ ℓ, G ℓ * Ginv ℓ = 1) (S : Finset (Fin L)) :
    pathOV (fun ℓ => ovCircuit (W_V ℓ * G ℓ) (Ginv ℓ * W_O ℓ)) S =
      pathOV (fun ℓ => ovCircuit (W_V ℓ) (W_O ℓ)) S := by
  have heq : (fun ℓ => ovCircuit (W_V ℓ * G ℓ) (Ginv ℓ * W_O ℓ)) =
      fun ℓ => ovCircuit (W_V ℓ) (W_O ℓ) := by
    funext ℓ; exact ov_gl_gauge_invariant (W_V ℓ) (W_O ℓ) (G ℓ) (Ginv ℓ) (hG ℓ)
  rw [heq]

omit [DecidableEq N] [DecidableEq d] in
/-- Every depth-`L` residual stack is invariant under independent per-layer `GL(d_v)` OV gauges. -/
theorem stackOut_gl_dv_gauge_invariant {dv : Type*} [Fintype dv] [DecidableEq dv] {L : ℕ}
    (A : Fin L → Matrix N N ℝ)
    (W_V : Fin L → Matrix d dv ℝ) (W_O : Fin L → Matrix dv d ℝ)
    (G Ginv : Fin L → Matrix dv dv ℝ) (hG : ∀ ℓ, G ℓ * Ginv ℓ = 1) (X₀ : Matrix N d ℝ) :
    stackOut A (fun ℓ => ovCircuit (W_V ℓ * G ℓ) (Ginv ℓ * W_O ℓ)) X₀ =
      stackOut A (fun ℓ => ovCircuit (W_V ℓ) (W_O ℓ)) X₀ := by
  have heq : (fun ℓ => ovCircuit (W_V ℓ * G ℓ) (Ginv ℓ * W_O ℓ)) =
      fun ℓ => ovCircuit (W_V ℓ) (W_O ℓ) := by
    funext ℓ; exact ov_gl_gauge_invariant (W_V ℓ) (W_O ℓ) (G ℓ) (Ginv ℓ) (hG ℓ)
  rw [heq]

end ArbitraryDepthPathExpansion

section VirtualPathContraction

variable {N d : Type*} [Fintype N] [Nonempty N] [DecidableEq N] [Fintype d] [DecidableEq d]

/-- Multi-layer Dobrushin submultiplicativity on every virtual path `S`. -/
theorem pathAttn_dobrushin_le_prod :
    ∀ {L : ℕ} {A : Fin L → Matrix N N ℝ}, (∀ ℓ, IsRowStochastic (A ℓ)) →
      ∀ S : Finset (Fin L), dobrushin (pathAttn A S) ≤ ∏ ℓ ∈ S, dobrushin (A ℓ)
  | 0, A, _, S => by
    have hS : S = ∅ := Finset.eq_empty_of_isEmpty S
    subst hS; simp only [pathAttn, Finset.prod_empty]; exact dobrushin_le_one isRowStochastic_one
  | L + 1, A, hA, S => by
    unfold pathAttn
    have ih := pathAttn_dobrushin_le_prod (fun i : Fin L => hA i.castSucc) (restrictInit S)
    split_ifs with hmem
    · rw [prod_fin_succ_of_mem (fun ℓ => dobrushin (A ℓ)) hmem]
      have hmul := dobrushin_mul_le (hA (Fin.last L))
        (pathAttn (fun i : Fin L => A i.castSucc) (restrictInit S))
      exact le_trans hmul (mul_le_mul_of_nonneg_left ih (dobrushin_nonneg _))
    · rw [prod_fin_succ_of_notMem (fun ℓ => dobrushin (A ℓ)) hmem]; exact ih

/-- **Depth-`L` Virtual-Head Dobrushin–Hodge Contraction:**
`τ(pathAttn A S) ≤ ∏_{ℓ ∈ S} tanh(β_ℓ * Ω(L_ℓ) / 4)`. -/
theorem virtualPath_dobrushin_hodge_bound {L : ℕ}
    (β : Fin L → ℝ) (hβ : ∀ ℓ, 0 ≤ β ℓ) (Lmat : Fin L → Matrix N N ℝ) (S : Finset (Fin L)) :
    dobrushin (pathAttn (fun ℓ => rowSoftmaxTemp (β ℓ) (Lmat ℓ)) S) ≤
      ∏ ℓ ∈ S, Real.tanh (β ℓ * hodgeOscillation (Lmat ℓ) / 4) := by
  have hstoch : ∀ ℓ : Fin L, IsRowStochastic (rowSoftmaxTemp (β ℓ) (Lmat ℓ)) :=
    fun ℓ => rowSoftmaxTemp_isRowStochastic (β ℓ) (Lmat ℓ)
  refine le_trans (pathAttn_dobrushin_le_prod hstoch S)
    (Finset.prod_le_prod (fun ℓ _ => dobrushin_nonneg _) fun ℓ _ => ?_)
  rw [dobrushin_eq_dobrushinCoeff]
  exact (dobrushin_rowSoftmaxTemp_le_tanh_hodge (β ℓ) (hβ ℓ) (Lmat ℓ)).1

theorem virtualPath_dobrushinCoeff_hodge_bound {L : ℕ}
    (β : Fin L → ℝ) (hβ : ∀ ℓ, 0 ≤ β ℓ) (Lmat : Fin L → Matrix N N ℝ) (S : Finset (Fin L)) :
    dobrushinCoeff (pathAttn (fun ℓ => rowSoftmaxTemp (β ℓ) (Lmat ℓ)) S) ≤
      ∏ ℓ ∈ S, Real.tanh (β ℓ * hodgeOscillation (Lmat ℓ) / 4) := by
  rw [← dobrushin_eq_dobrushinCoeff]
  exact virtualPath_dobrushin_hodge_bound β hβ Lmat S

/-- Exponential contraction in virtual path length `|S|`: `τ(pathAttn A S) ≤ ρ ^ S.card`. -/
theorem virtualPath_dobrushin_exp_decay_in_length {L : ℕ}
    (β : Fin L → ℝ) (hβ : ∀ ℓ, 0 ≤ β ℓ) (Lmat : Fin L → Matrix N N ℝ)
    (S : Finset (Fin L)) {ρ : ℝ}
    (hρ : ∀ ℓ ∈ S, Real.tanh (β ℓ * hodgeOscillation (Lmat ℓ) / 4) ≤ ρ) :
    dobrushin (pathAttn (fun ℓ => rowSoftmaxTemp (β ℓ) (Lmat ℓ)) S) ≤ ρ ^ S.card := by
  have hbd := virtualPath_dobrushin_hodge_bound β hβ Lmat S
  have hprod_le : ∏ ℓ ∈ S, Real.tanh (β ℓ * hodgeOscillation (Lmat ℓ) / 4) ≤ ∏ _ℓ ∈ S, ρ := by
    refine Finset.prod_le_prod (fun ℓ _ => ?_) hρ
    exact le_trans (dobrushinCoeff_nonneg _)
      (dobrushin_rowSoftmaxTemp_le_tanh_hodge (β ℓ) (hβ ℓ) (Lmat ℓ)).1
  rw [Finset.prod_const] at hprod_le
  exact le_trans hbd hprod_le

/-- If any active layer `ℓ₀ ∈ S` has zero 4-cycle Hodge oscillation (`Ω(L_{ℓ₀}) = 0`), the entire
virtual path collapses identically to rank 1. -/
theorem virtualPath_rankOne_of_any_flat_layer {L : ℕ}
    (β : Fin L → ℝ) (hβ : ∀ ℓ, 0 ≤ β ℓ) (Lmat : Fin L → Matrix N N ℝ)
    (S : Finset (Fin L)) {ℓ₀ : Fin L} (hmem : ℓ₀ ∈ S) (hflat : hodgeOscillation (Lmat ℓ₀) = 0) :
    ∀ i i' j : N,
      pathAttn (fun ℓ => rowSoftmaxTemp (β ℓ) (Lmat ℓ)) S i j =
        pathAttn (fun ℓ => rowSoftmaxTemp (β ℓ) (Lmat ℓ)) S i' j := by
  rw [← dobrushin_eq_zero_iff]
  apply le_antisymm _ (dobrushin_nonneg _)
  have hbd := virtualPath_dobrushin_hodge_bound β hβ Lmat S
  have hzero : ∏ ℓ ∈ S, Real.tanh (β ℓ * hodgeOscillation (Lmat ℓ) / 4) = 0 :=
    Finset.prod_eq_zero hmem (by rw [hflat, mul_zero, zero_div, Real.tanh_zero])
  linarith

/-- View row `i` of a token matrix `X : Matrix N d ℝ` in `EuclideanSpace ℝ d`. -/
def toRowVec (X : Matrix N d ℝ) (i : N) : EuclideanSpace ℝ d :=
  WithLp.toLp 2 (X i)

/-- Euclidean token-spread convex-hull diameter `max_{i, j} ‖X_i - X_j‖₂`. -/
noncomputable def matRowDiam (X : Matrix N d ℝ) : ℝ :=
  vecDiam (toRowVec X)

omit [DecidableEq N] [DecidableEq d] in
theorem matRowDiam_nonneg (X : Matrix N d ℝ) : 0 ≤ matRowDiam X :=
  vecDiam_nonneg (toRowVec X)

omit [Fintype N] [Nonempty N] [DecidableEq N] [Fintype d] [DecidableEq d] in
theorem toRowVec_add (X Y : Matrix N d ℝ) (i : N) :
    toRowVec (X + Y) i = toRowVec X i + toRowVec Y i := by ext c; rfl

omit [Fintype N] [Nonempty N] [DecidableEq N] [Fintype d] [DecidableEq d] in
theorem toRowVec_sum {ι : Type*} (T : Finset ι) (F : ι → Matrix N d ℝ) (i : N) :
    toRowVec (∑ s ∈ T, F s) i = ∑ s ∈ T, toRowVec (F s) i := by
  ext c; simp [toRowVec, Matrix.sum_apply]

omit [Nonempty N] [DecidableEq N] [Fintype d] [DecidableEq d] in
theorem toRowVec_mul_eq_matApply (A : Matrix N N ℝ) (X : Matrix N d ℝ) :
    toRowVec (A * X) = matApply A (toRowVec X) := by
  funext i; ext c; simp [toRowVec, matApply, Matrix.mul_apply]

omit [DecidableEq N] [DecidableEq d] in
theorem matRowDiam_mul_left_le {A : Matrix N N ℝ} (hA : IsRowStochastic A) (X : Matrix N d ℝ) :
    matRowDiam (A * X) ≤ dobrushin A * matRowDiam X := by
  unfold matRowDiam; rw [toRowVec_mul_eq_matApply]; exact dobrushin_diam_contraction hA (toRowVec X)

theorem virtualPath_diam_hodge_bound {L : ℕ}
    (β : Fin L → ℝ) (hβ : ∀ ℓ, 0 ≤ β ℓ) (Lmat : Fin L → Matrix N N ℝ)
    (OV : Fin L → Matrix d d ℝ) (X₀ : Matrix N d ℝ) (S : Finset (Fin L)) :
    matRowDiam (pathAttn (fun ℓ => rowSoftmaxTemp (β ℓ) (Lmat ℓ)) S * X₀ * pathOV OV S) ≤
      (∏ ℓ ∈ S, Real.tanh (β ℓ * hodgeOscillation (Lmat ℓ) / 4)) *
        matRowDiam (X₀ * pathOV OV S) := by
  have hstoch : IsRowStochastic (pathAttn (fun ℓ => rowSoftmaxTemp (β ℓ) (Lmat ℓ)) S) :=
    pathAttn_isRowStochastic (fun ℓ => rowSoftmaxTemp_isRowStochastic (β ℓ) (Lmat ℓ)) S
  rw [Matrix.mul_assoc]
  exact le_trans (matRowDiam_mul_left_le hstoch (X₀ * pathOV OV S))
    (mul_le_mul_of_nonneg_right (virtualPath_dobrushin_hodge_bound β hβ Lmat S)
      (matRowDiam_nonneg _))

omit [DecidableEq N] in
theorem pathOV_diam_le_prod :
    ∀ {L : ℕ} {OV : Fin L → Matrix d d ℝ} {g : Fin L → ℝ},
      (∀ ℓ, 0 ≤ g ℓ) →
      (∀ (ℓ : Fin L) (X : Matrix N d ℝ), matRowDiam (X * OV ℓ) ≤ g ℓ * matRowDiam X) →
      ∀ (S : Finset (Fin L)) (X₀ : Matrix N d ℝ),
        matRowDiam (X₀ * pathOV OV S) ≤ (∏ ℓ ∈ S, g ℓ) * matRowDiam X₀
  | 0, _, _, _, _, S, X₀ => by
    have hS : S = ∅ := Finset.eq_empty_of_isEmpty S; subst hS; simp [pathOV]
  | L + 1, OV, g, hg, hOV, S, X₀ => by
    unfold pathOV
    have ih := pathOV_diam_le_prod (fun i : Fin L => hg i.castSucc)
      (fun i X => hOV i.castSucc X) (restrictInit S) X₀
    split_ifs with hmem
    · rw [prod_fin_succ_of_mem g hmem, ← Matrix.mul_assoc]
      have hlast := hOV (Fin.last L)
        (X₀ * pathOV (fun i : Fin L => OV i.castSucc) (restrictInit S))
      calc matRowDiam (X₀ * pathOV (fun i : Fin L => OV i.castSucc) (restrictInit S) * OV (Fin.last L))
          ≤ g (Fin.last L) *
              matRowDiam (X₀ * pathOV (fun i : Fin L => OV i.castSucc) (restrictInit S)) := hlast
        _ ≤ g (Fin.last L) * ((∏ i ∈ restrictInit S, g i.castSucc) * matRowDiam X₀) :=
              mul_le_mul_of_nonneg_left ih (hg (Fin.last L))
        _ = g (Fin.last L) * (∏ i ∈ restrictInit S, g i.castSucc) * matRowDiam X₀ := by ring
    · rw [prod_fin_succ_of_notMem g hmem]; exact ih

theorem virtualPath_diam_hodge_gain_bound {L : ℕ}
    (β : Fin L → ℝ) (hβ : ∀ ℓ, 0 ≤ β ℓ) (Lmat : Fin L → Matrix N N ℝ)
    (OV : Fin L → Matrix d d ℝ) (g : Fin L → ℝ) (hg : ∀ ℓ, 0 ≤ g ℓ)
    (hOV : ∀ (ℓ : Fin L) (X : Matrix N d ℝ), matRowDiam (X * OV ℓ) ≤ g ℓ * matRowDiam X)
    (X₀ : Matrix N d ℝ) (S : Finset (Fin L)) :
    matRowDiam (pathAttn (fun ℓ => rowSoftmaxTemp (β ℓ) (Lmat ℓ)) S * X₀ * pathOV OV S) ≤
      (∏ ℓ ∈ S, Real.tanh (β ℓ * hodgeOscillation (Lmat ℓ) / 4) * g ℓ) * matRowDiam X₀ := by
  have h1 := virtualPath_diam_hodge_bound β hβ Lmat OV X₀ S
  have h2 := pathOV_diam_le_prod hg hOV S X₀
  have hprod_nn : 0 ≤ ∏ ℓ ∈ S, Real.tanh (β ℓ * hodgeOscillation (Lmat ℓ) / 4) := by
    refine Finset.prod_nonneg fun ℓ _ => ?_
    exact le_trans (dobrushinCoeff_nonneg _)
      (dobrushin_rowSoftmaxTemp_le_tanh_hodge (β ℓ) (hβ ℓ) (Lmat ℓ)).1
  calc matRowDiam (pathAttn (fun ℓ => rowSoftmaxTemp (β ℓ) (Lmat ℓ)) S * X₀ * pathOV OV S)
      ≤ (∏ ℓ ∈ S, Real.tanh (β ℓ * hodgeOscillation (Lmat ℓ) / 4)) *
          matRowDiam (X₀ * pathOV OV S) := h1
    _ ≤ (∏ ℓ ∈ S, Real.tanh (β ℓ * hodgeOscillation (Lmat ℓ) / 4)) *
          ((∏ ℓ ∈ S, g ℓ) * matRowDiam X₀) := mul_le_mul_of_nonneg_left h2 hprod_nn
    _ = (∏ ℓ ∈ S, Real.tanh (β ℓ * hodgeOscillation (Lmat ℓ) / 4) * g ℓ) * matRowDiam X₀ := by
          rw [← mul_assoc, Finset.prod_mul_distrib]

end VirtualPathContraction

section SkipAntiCollapse

/-- Universal reverse-triangle diameter lower bound in any real normed space `E`. -/
theorem vecDiam_add_sum_ge {N ι : Type*} [Fintype N] [Nonempty N]
    {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    (X₀ : N → E) (P : ι → N → E) (T : Finset ι) :
    vecDiam X₀ - ∑ s ∈ T, vecDiam (P s) ≤ vecDiam (fun i => X₀ i + ∑ s ∈ T, P s i) := by
  obtain ⟨pq, _, hpq⟩ := Finset.exists_mem_eq_sup' (Finset.univ_nonempty :
    (Finset.univ : Finset (N × N)).Nonempty) (fun pq : N × N => ‖X₀ pq.1 - X₀ pq.2‖)
  have hbase : ‖X₀ pq.1 - X₀ pq.2‖ = vecDiam X₀ := hpq.symm
  have hle_out :
      ‖(X₀ pq.1 + ∑ s ∈ T, P s pq.1) - (X₀ pq.2 + ∑ s ∈ T, P s pq.2)‖ ≤
        vecDiam (fun i => X₀ i + ∑ s ∈ T, P s i) :=
    Finset.le_sup' (fun ab : N × N => ‖(X₀ ab.1 + ∑ s ∈ T, P s ab.1) -
      (X₀ ab.2 + ∑ s ∈ T, P s ab.2)‖) (Finset.mem_univ pq)
  have hsplit :
      X₀ pq.1 - X₀ pq.2 =
        ((X₀ pq.1 + ∑ s ∈ T, P s pq.1) - (X₀ pq.2 + ∑ s ∈ T, P s pq.2)) -
          ∑ s ∈ T, (P s pq.1 - P s pq.2) := by
    rw [Finset.sum_sub_distrib]; abel
  have htri :
      ‖X₀ pq.1 - X₀ pq.2‖ ≤
        ‖(X₀ pq.1 + ∑ s ∈ T, P s pq.1) - (X₀ pq.2 + ∑ s ∈ T, P s pq.2)‖ +
          ‖∑ s ∈ T, (P s pq.1 - P s pq.2)‖ := by
    conv_lhs => rw [hsplit]
    exact norm_sub_le _ _
  have hsum_norm :
      ‖∑ s ∈ T, (P s pq.1 - P s pq.2)‖ ≤ ∑ s ∈ T, vecDiam (P s) := by
    refine le_trans (norm_sum_le _ _) (Finset.sum_le_sum fun s _ => ?_)
    exact Finset.le_sup' (fun ab : N × N => ‖P s ab.1 - P s ab.2‖) (Finset.mem_univ pq)
  linarith

variable {N d : Type*} [Fintype N] [Nonempty N] [DecidableEq N] [Fintype d] [DecidableEq d]

/-- **Exact Skip-Connection Anti-Collapse Floor:**
`matRowDiam X₀ - ∑_{S ≠ ∅} matRowDiam (pathAttn A S * X₀ * pathOV OV S) ≤ matRowDiam (stackOut A OV X₀)`. -/
theorem skip_path_prevents_rank_collapse {L : ℕ}
    (A : Fin L → Matrix N N ℝ) (OV : Fin L → Matrix d d ℝ) (X₀ : Matrix N d ℝ) :
    matRowDiam X₀ -
        ∑ S ∈ (Finset.univ : Finset (Finset (Fin L))).erase ∅,
          matRowDiam (pathAttn A S * X₀ * pathOV OV S) ≤
      matRowDiam (stackOut A OV X₀) := by
  have hrow : toRowVec (stackOut A OV X₀) =
      fun i => toRowVec X₀ i +
        ∑ S ∈ (Finset.univ : Finset (Finset (Fin L))).erase ∅,
          toRowVec (pathAttn A S * X₀ * pathOV OV S) i := by
    funext i; rw [transformer_L_layer_skip_split, toRowVec_add, toRowVec_sum]
  unfold matRowDiam; rw [hrow]
  exact vecDiam_add_sum_ge (toRowVec X₀)
    (fun S => toRowVec (pathAttn A S * X₀ * pathOV OV S))
    ((Finset.univ : Finset (Finset (Fin L))).erase ∅)

theorem skip_path_strict_diversity_retained {L : ℕ}
    (A : Fin L → Matrix N N ℝ) (OV : Fin L → Matrix d d ℝ) (X₀ : Matrix N d ℝ)
    (hlt : ∑ S ∈ (Finset.univ : Finset (Finset (Fin L))).erase ∅,
        matRowDiam (pathAttn A S * X₀ * pathOV OV S) < matRowDiam X₀) :
    0 < matRowDiam (stackOut A OV X₀) := by
  linarith [skip_path_prevents_rank_collapse A OV X₀]

theorem sum_prod_subsets_eq_prod_one_add :
    ∀ {L : ℕ} (c : Fin L → ℝ),
      ∑ S : Finset (Fin L), ∏ ℓ ∈ S, c ℓ = ∏ ℓ : Fin L, (1 + c ℓ)
  | 0, c => by
    have huniv : (Finset.univ : Finset (Finset (Fin 0))) = {∅} := by
      ext S; simp [Finset.eq_empty_of_isEmpty]
    rw [huniv, Finset.sum_singleton]; simp
  | L + 1, c => by
    rw [sum_finset_fin_succ, Fin.prod_univ_castSucc]
    have h1 :
        ∑ S' : Finset (Fin L), ∏ ℓ ∈ liftInit S', c ℓ = ∏ i : Fin L, (1 + c i.castSucc) := by
      rw [← sum_prod_subsets_eq_prod_one_add (fun i : Fin L => c i.castSucc)]
      refine Finset.sum_congr rfl fun S' _ => ?_
      rw [prod_fin_succ_of_notMem c (last_notMem_liftInit S'), restrictInit_liftInit]
    have h2 :
        ∑ S' : Finset (Fin L), ∏ ℓ ∈ liftInitWithLast S', c ℓ =
          c (Fin.last L) * ∏ i : Fin L, (1 + c i.castSucc) := by
      rw [← sum_prod_subsets_eq_prod_one_add (fun i : Fin L => c i.castSucc), Finset.mul_sum]
      refine Finset.sum_congr rfl fun S' _ => ?_
      rw [prod_fin_succ_of_mem c (last_mem_liftInitWithLast S'), restrictInit_liftInitWithLast]
    rw [h1, h2]; ring

theorem sum_prod_nonempty_subsets_eq_prod_one_add_sub_one {L : ℕ} (c : Fin L → ℝ) :
    ∑ S ∈ (Finset.univ : Finset (Finset (Fin L))).erase ∅, ∏ ℓ ∈ S, c ℓ =
      (∏ ℓ : Fin L, (1 + c ℓ)) - 1 := by
  have hsplit :
      (∏ ℓ ∈ (∅ : Finset (Fin L)), c ℓ) +
        ∑ S ∈ (Finset.univ : Finset (Finset (Fin L))).erase ∅, ∏ ℓ ∈ S, c ℓ =
        ∑ S : Finset (Fin L), ∏ ℓ ∈ S, c ℓ :=
    Finset.add_sum_erase Finset.univ (fun S => ∏ ℓ ∈ S, c ℓ) (Finset.mem_univ ∅)
  rw [Finset.prod_empty, sum_prod_subsets_eq_prod_one_add] at hsplit
  linarith

/-- **Closed-Form Hodge-Gain Skip-Connection Anti-Collapse Theorem.** -/
theorem skip_hodge_gain_anti_collapse_floor {L : ℕ}
    (β : Fin L → ℝ) (hβ : ∀ ℓ, 0 ≤ β ℓ) (Lmat : Fin L → Matrix N N ℝ)
    (OV : Fin L → Matrix d d ℝ) (g : Fin L → ℝ) (hg : ∀ ℓ, 0 ≤ g ℓ)
    (hOV : ∀ (ℓ : Fin L) (X : Matrix N d ℝ), matRowDiam (X * OV ℓ) ≤ g ℓ * matRowDiam X)
    (X₀ : Matrix N d ℝ) :
    (2 - ∏ ℓ : Fin L, (1 + Real.tanh (β ℓ * hodgeOscillation (Lmat ℓ) / 4) * g ℓ)) *
        matRowDiam X₀ ≤
      matRowDiam (stackOut (fun ℓ => rowSoftmaxTemp (β ℓ) (Lmat ℓ)) OV X₀) := by
  have hfloor := skip_path_prevents_rank_collapse
    (fun ℓ => rowSoftmaxTemp (β ℓ) (Lmat ℓ)) OV X₀
  have hsum_le :
      ∑ S ∈ (Finset.univ : Finset (Finset (Fin L))).erase ∅,
          matRowDiam (pathAttn (fun ℓ => rowSoftmaxTemp (β ℓ) (Lmat ℓ)) S * X₀ * pathOV OV S) ≤
        ((∏ ℓ : Fin L, (1 + Real.tanh (β ℓ * hodgeOscillation (Lmat ℓ) / 4) * g ℓ)) - 1) *
          matRowDiam X₀ := by
    calc ∑ S ∈ (Finset.univ : Finset (Finset (Fin L))).erase ∅,
            matRowDiam (pathAttn (fun ℓ => rowSoftmaxTemp (β ℓ) (Lmat ℓ)) S * X₀ * pathOV OV S)
        ≤ ∑ S ∈ (Finset.univ : Finset (Finset (Fin L))).erase ∅,
            (∏ ℓ ∈ S, Real.tanh (β ℓ * hodgeOscillation (Lmat ℓ) / 4) * g ℓ) * matRowDiam X₀ :=
          Finset.sum_le_sum fun S _ =>
            virtualPath_diam_hodge_gain_bound β hβ Lmat OV g hg hOV X₀ S
      _ = (∑ S ∈ (Finset.univ : Finset (Finset (Fin L))).erase ∅,
            ∏ ℓ ∈ S, Real.tanh (β ℓ * hodgeOscillation (Lmat ℓ) / 4) * g ℓ) * matRowDiam X₀ :=
          (Finset.sum_mul _ _ _).symm
      _ = ((∏ ℓ : Fin L, (1 + Real.tanh (β ℓ * hodgeOscillation (Lmat ℓ) / 4) * g ℓ)) - 1) *
            matRowDiam X₀ := by
          rw [sum_prod_nonempty_subsets_eq_prod_one_add_sub_one]
  linarith

/-- Whenever `∏_ℓ (1 + tanh(β_ℓ Ω(L_ℓ) / 4) * g_ℓ) < 2` and `0 < matRowDiam X₀`, the residual
transformer strictly avoids rank collapse. -/
theorem skip_anti_collapse_pos_of_prod_lt_two {L : ℕ}
    (β : Fin L → ℝ) (hβ : ∀ ℓ, 0 ≤ β ℓ) (Lmat : Fin L → Matrix N N ℝ)
    (OV : Fin L → Matrix d d ℝ) (g : Fin L → ℝ) (hg : ∀ ℓ, 0 ≤ g ℓ)
    (hOV : ∀ (ℓ : Fin L) (X : Matrix N d ℝ), matRowDiam (X * OV ℓ) ≤ g ℓ * matRowDiam X)
    (X₀ : Matrix N d ℝ) (hX₀ : 0 < matRowDiam X₀)
    (hprod : ∏ ℓ : Fin L, (1 + Real.tanh (β ℓ * hodgeOscillation (Lmat ℓ) / 4) * g ℓ) < 2) :
    0 < matRowDiam (stackOut (fun ℓ => rowSoftmaxTemp (β ℓ) (Lmat ℓ)) OV X₀) := by
  have hfloor := skip_hodge_gain_anti_collapse_floor β hβ Lmat OV g hg hOV X₀
  have hpos : 0 < (2 - ∏ ℓ : Fin L, (1 + Real.tanh (β ℓ * hodgeOscillation (Lmat ℓ) / 4) * g ℓ)) *
      matRowDiam X₀ := mul_pos (by linarith) hX₀
  linarith

/-- **Depth-Uniform Anti-Collapse Under `c / L` Residual Scaling vs. Skip-Free Exponential Collapse.** -/
theorem skip_residual_scaling_uniform_anti_collapse {L : ℕ} (hL : 1 ≤ L)
    (β : Fin L → ℝ) (hβ : ∀ ℓ, 0 ≤ β ℓ) (Lmat : Fin L → Matrix N N ℝ)
    (OV : Fin L → Matrix d d ℝ) (g : Fin L → ℝ) (hg : ∀ ℓ, 0 ≤ g ℓ)
    (hOV : ∀ (ℓ : Fin L) (X : Matrix N d ℝ), matRowDiam (X * OV ℓ) ≤ g ℓ * matRowDiam X)
    {c ρ : ℝ} (hc_lt : c < Real.log 2)
    (hg_scale : ∀ ℓ : Fin L, g ℓ ≤ c / (L : ℝ))
    (hρ : ∀ ℓ : Fin L, Real.tanh (β ℓ * hodgeOscillation (Lmat ℓ) / 4) ≤ ρ)
    (X₀ : Matrix N d ℝ) :
    0 < 2 - Real.exp c ∧
      (2 - Real.exp c) * matRowDiam X₀ ≤
        matRowDiam (stackOut (fun ℓ => rowSoftmaxTemp (β ℓ) (Lmat ℓ)) OV X₀) ∧
      matRowDiam (pathAttn (fun ℓ => rowSoftmaxTemp (β ℓ) (Lmat ℓ)) Finset.univ * X₀) ≤
        ρ ^ L * matRowDiam X₀ := by
  have hLpos : (0 : ℝ) < (L : ℝ) := Nat.cast_pos.mpr (by omega)
  have hexp_lt2 : Real.exp c < 2 := by
    have h := Real.exp_lt_exp.mpr hc_lt; rwa [Real.exp_log two_pos] at h
  have hprod_le_exp :
      ∏ ℓ : Fin L, (1 + Real.tanh (β ℓ * hodgeOscillation (Lmat ℓ) / 4) * g ℓ) ≤ Real.exp c := by
    have hterm : ∀ ℓ : Fin L,
        1 + Real.tanh (β ℓ * hodgeOscillation (Lmat ℓ) / 4) * g ℓ ≤ Real.exp (c / (L : ℝ)) := fun ℓ => by
      have htanh_lt1 := tanh_lt_one (β ℓ * hodgeOscillation (Lmat ℓ) / 4)
      have hprod_term : Real.tanh (β ℓ * hodgeOscillation (Lmat ℓ) / 4) * g ℓ ≤ c / (L : ℝ) := by
        calc Real.tanh (β ℓ * hodgeOscillation (Lmat ℓ) / 4) * g ℓ
            ≤ 1 * g ℓ := mul_le_mul_of_nonneg_right htanh_lt1.le (hg ℓ)
          _ = g ℓ := one_mul _
          _ ≤ c / (L : ℝ) := hg_scale ℓ
      linarith [Real.add_one_le_exp (c / (L : ℝ))]
    have hterm_nn : ∀ ℓ : Fin L,
        0 ≤ 1 + Real.tanh (β ℓ * hodgeOscillation (Lmat ℓ) / 4) * g ℓ := fun ℓ => by
      have ht_nn : 0 ≤ Real.tanh (β ℓ * hodgeOscillation (Lmat ℓ) / 4) :=
        le_trans (dobrushinCoeff_nonneg _)
          (dobrushin_rowSoftmaxTemp_le_tanh_hodge (β ℓ) (hβ ℓ) (Lmat ℓ)).1
      linarith [mul_nonneg ht_nn (hg ℓ)]
    calc ∏ ℓ : Fin L, (1 + Real.tanh (β ℓ * hodgeOscillation (Lmat ℓ) / 4) * g ℓ)
        ≤ ∏ _ℓ : Fin L, Real.exp (c / (L : ℝ)) :=
          Finset.prod_le_prod (fun ℓ _ => hterm_nn ℓ) (fun ℓ _ => hterm ℓ)
      _ = (Real.exp (c / (L : ℝ))) ^ L := by simp [Finset.prod_const]
      _ = Real.exp ((L : ℝ) * (c / (L : ℝ))) := (Real.exp_nat_mul _ L).symm
      _ = Real.exp c := by rw [mul_div_cancel₀ c hLpos.ne']
  have hfloor := skip_hodge_gain_anti_collapse_floor β hβ Lmat OV g hg hOV X₀
  have hskip_bound :
      (2 - Real.exp c) * matRowDiam X₀ ≤
        matRowDiam (stackOut (fun ℓ => rowSoftmaxTemp (β ℓ) (Lmat ℓ)) OV X₀) :=
    le_trans (mul_le_mul_of_nonneg_right (by linarith) (matRowDiam_nonneg X₀)) hfloor
  have hpure_bound :
      matRowDiam (pathAttn (fun ℓ => rowSoftmaxTemp (β ℓ) (Lmat ℓ)) Finset.univ * X₀) ≤
        ρ ^ L * matRowDiam X₀ := by
    have hstoch : IsRowStochastic (pathAttn (fun ℓ => rowSoftmaxTemp (β ℓ) (Lmat ℓ)) Finset.univ) :=
      pathAttn_isRowStochastic (fun ℓ => rowSoftmaxTemp_isRowStochastic (β ℓ) (Lmat ℓ)) Finset.univ
    have h1 := matRowDiam_mul_left_le hstoch X₀
    have h2 := virtualPath_dobrushin_exp_decay_in_length β hβ Lmat Finset.univ (fun ℓ _ => hρ ℓ)
    rw [Finset.card_univ, Fintype.card_fin] at h2
    exact le_trans h1 (mul_le_mul_of_nonneg_right h2 (matRowDiam_nonneg X₀))
  exact ⟨by linarith, hskip_bound, hpure_bound⟩

end SkipAntiCollapse

end MultiLayerTransformerPathAlgebra

/-! ## Section 3: In-Context Induction Head Circuit & Depth-1 vs. Depth-2 Separation -/

section InContextInductionHeadCircuit

section OneLayerImpossibility

/-- Orthonormal one-hot vocabulary embedding `e_v ∈ EuclideanSpace ℝ V`. -/
noncomputable def tokEmbed {V : Type*} [Fintype V] [DecidableEq V] (v : V) :
    EuclideanSpace ℝ V :=
  WithLp.toLp 2 (Pi.single v (1 : ℝ))

theorem tokEmbed_inner {V : Type*} [Fintype V] [DecidableEq V] (u v : V) :
    inner ℝ (tokEmbed u) (tokEmbed v) = if u = v then 1 else 0 := by
  rw [PiLp.inner_apply]
  simp only [tokEmbed, RCLike.inner_apply, conj_trivial]
  by_cases huv : u = v
  · subst huv
    rw [if_pos rfl, Finset.sum_eq_single u]
    · simp [Pi.single_eq_same]
    · intro j _ hj; simp [Pi.single_eq_of_ne hj]
    · intro hm; exact absurd (Finset.mem_univ _) hm
  · rw [if_neg huv]
    refine Finset.sum_eq_zero fun j _ => ?_
    by_cases hju : j = u
    · subst hju; simp [Pi.single_eq_of_ne huv]
    · simp [Pi.single_eq_of_ne hju]

theorem tokEmbed_norm_eq_one {V : Type*} [Fintype V] [DecidableEq V] (v : V) :
    ‖tokEmbed v‖ = 1 := by
  have hsq : ‖tokEmbed v‖ ^ 2 = 1 := by
    rw [← real_inner_self_eq_norm_sq, tokEmbed_inner]; simp
  simpa only [Real.sqrt_sq (norm_nonneg _), Real.sqrt_one] using congrArg Real.sqrt hsq

theorem tokEmbed_sub_norm_le_sqrt_two {V : Type*} [Fintype V] [DecidableEq V] (u v : V) :
    ‖tokEmbed u - tokEmbed v‖ ≤ Real.sqrt 2 := by
  have hsq : ‖tokEmbed u - tokEmbed v‖ ^ 2 ≤ 2 := by
    rw [norm_sub_sq_real, tokEmbed_norm_eq_one, tokEmbed_norm_eq_one, tokEmbed_inner]
    split_ifs <;> norm_num
  simpa only [Real.sqrt_sq (norm_nonneg _)] using Real.sqrt_le_sqrt hsq

/-- Canonical 5-token induction context `[A, B, C, D, A]` (query `A` predicts `B`). -/
def ctxAB {V : Type*} (A B C D : V) : Fin 5 → V := ![A, B, C, D, A]

/-- Swapped-predecessor 5-token induction context `[C, B, A, D, A]` (query `A` predicts `D`). -/
def ctxCD {V : Type*} (A B C D : V) : Fin 5 → V := ![C, B, A, D, A]

/-- Arbitrary-length (`T ≥ 5`) padded induction context `[A, B, C, D, C, ..., C, A]`. -/
def padCtxAB {V : Type*} (T : ℕ) (A B C D : V) : Fin T → V :=
  fun i =>
    if i.val = 0 then A
    else if i.val = 1 then B
    else if i.val = 2 then C
    else if i.val = 3 then D
    else if i.val = T - 1 then A
    else C

/-- Arbitrary-length (`T ≥ 5`) swapped-predecessor context `[C, B, A, D, C, ..., C, A]`. -/
def padCtxCD {V : Type*} (T : ℕ) (A B C D : V) : Fin T → V :=
  fun i =>
    if i.val = 0 then C
    else if i.val = 1 then B
    else if i.val = 2 then A
    else if i.val = 3 then D
    else if i.val = T - 1 then A
    else C

/-- General 1-layer `H`-head content-only Softmax attention with arbitrary residual skip `wRes`
evaluated at the final query position `qPos`. -/
noncomputable def oneLayerContentMultiHead {V H E : Type*} [Fintype H]
    [NormedAddCommGroup E] [NormedSpace ℝ E] {T : ℕ}
    (β : ℝ) (score : H → V → V → ℝ) (vMap : H → V → E) (wRes : V → E)
    (qPos : Fin T) (x : Fin T → V) : E :=
  wRes (x qPos) +
    ∑ h : H, ∑ t : Fin T,
      softmax β (fun j => score h (x qPos) (x j)) t • vMap h (x t)

/-- **Exact Prefix-Permutation Invariance of Content-Only 1-Layer Multi-Head Attention:**
For any permutation `σ : Equiv.Perm (Fin T)` fixing `qPos`, content-only multi-head Softmax
attention produces the exact same output on `x ∘ σ` and `x`. -/
theorem oneLayerContentMultiHead_perm_invariant {V H E : Type*} [Fintype H]
    [NormedAddCommGroup E] [NormedSpace ℝ E] {T : ℕ}
    (β : ℝ) (score : H → V → V → ℝ) (vMap : H → V → E) (wRes : V → E)
    (qPos : Fin T) (x : Fin T → V) (σ : Equiv.Perm (Fin T)) (hfix : σ qPos = qPos) :
    oneLayerContentMultiHead β score vMap wRes qPos (x ∘ σ) =
      oneLayerContentMultiHead β score vMap wRes qPos x := by
  unfold oneLayerContentMultiHead
  simp only [Function.comp_apply, hfix]
  congr 1
  refine Finset.sum_congr rfl fun h _ => ?_
  have hden := Equiv.sum_comp σ (fun j => Real.exp (β * score h (x qPos) (x j)))
  have hsoft : ∀ t : Fin T,
      softmax β (fun j => score h (x qPos) (x (σ j))) t =
        softmax β (fun j => score h (x qPos) (x j)) (σ t) := fun t => by
    unfold softmax; rw [hden]
  simp_rw [hsoft]
  exact Equiv.sum_comp σ
    (fun j => softmax β (fun r => score h (x qPos) (x r)) j • vMap h (x j))

/-- **1-Layer Content-Only Multi-Head Attention Induction Impossibility:**
On `[A, B, C, D, A]` vs. `[C, B, A, D, A]`, every `H`-head 1-layer content-only Softmax attention
layer produces identical outputs. -/
theorem one_layer_content_multihead_induction_impossible {V H E : Type*} [Fintype H]
    [NormedAddCommGroup E] [NormedSpace ℝ E]
    (A B C D : V) (β : ℝ) (score : H → V → V → ℝ) (vMap : H → V → E) (wRes : V → E) :
    oneLayerContentMultiHead β score vMap wRes (4 : Fin 5) (ctxAB A B C D) =
      oneLayerContentMultiHead β score vMap wRes (4 : Fin 5) (ctxCD A B C D) := by
  let σ : Equiv.Perm (Fin 5) := Equiv.swap (0 : Fin 5) (2 : Fin 5)
  have hcomp : ctxCD A B C D = ctxAB A B C D ∘ σ := by funext i; fin_cases i <;> rfl
  rw [hcomp]
  exact (oneLayerContentMultiHead_perm_invariant β score vMap wRes (4 : Fin 5)
    (ctxAB A B C D) σ (by decide)).symm

private theorem inner_tokEmbed_sum_unique {V : Type*} [Fintype V] [DecidableEq V] {T : ℕ}
    (w : Fin T → ℝ) (ctx : Fin T → V) (tok : V) (i₀ : Fin T)
    (hat : ctx i₀ = tok) (huniq : ∀ j : Fin T, j ≠ i₀ → tok ≠ ctx j) :
    inner ℝ (tokEmbed tok) (∑ t : Fin T, w t • tokEmbed (ctx t)) = w i₀ := by
  rw [inner_sum, Finset.sum_eq_single i₀]
  · rw [real_inner_smul_right, hat, tokEmbed_inner, if_pos rfl, mul_one]
  · intro j _ hj; rw [real_inner_smul_right, tokEmbed_inner, if_neg (huniq j hj), mul_zero]
  · intro hm; exact absurd (Finset.mem_univ _) hm

private theorem one_layer_pos_pair_impossible {V : Type*} [Fintype V] [DecidableEq V] {T : ℕ}
    [Nonempty (Fin T)] (A B D : V) (c₁ c₂ : Fin T → V) (last iB iD : Fin T)
    (hl₁ : c₁ last = A) (hl₂ : c₂ last = A)
    (hB₁ : c₁ iB = B) (hD₁ : c₁ iD = D) (hB₂ : c₂ iB = B) (hD₂ : c₂ iD = D)
    (huB₁ : ∀ j, j ≠ iB → B ≠ c₁ j) (huD₁ : ∀ j, j ≠ iD → D ≠ c₁ j)
    (huB₂ : ∀ j, j ≠ iB → B ≠ c₂ j) (huD₂ : ∀ j, j ≠ iD → D ≠ c₂ j)
    (β : ℝ) (score : V → Fin T → V → ℝ) :
    let out₁ := ∑ t : Fin T, softmax β (fun j => score (c₁ last) j (c₁ j)) t • tokEmbed (c₁ t)
    let out₂ := ∑ t : Fin T, softmax β (fun j => score (c₂ last) j (c₂ j)) t • tokEmbed (c₂ t)
    ¬ (inner ℝ (tokEmbed D) out₁ < inner ℝ (tokEmbed B) out₁ ∧
        inner ℝ (tokEmbed B) out₂ < inner ℝ (tokEmbed D) out₂) := by
  intro out₁ out₂
  rintro ⟨h1, h2⟩
  rw [inner_tokEmbed_sum_unique _ c₁ D iD hD₁ huD₁, inner_tokEmbed_sum_unique _ c₁ B iB hB₁ huB₁] at h1
  rw [inner_tokEmbed_sum_unique _ c₂ B iB hB₂ huB₂, inner_tokEmbed_sum_unique _ c₂ D iD hD₂ huD₂] at h2
  unfold softmax at h1 h2
  have hexp1 := (div_lt_div_iff_of_pos_right (softmax_denom_pos β (fun j => score (c₁ last) j (c₁ j)))).mp h1
  have hexp2 := (div_lt_div_iff_of_pos_right (softmax_denom_pos β (fun j => score (c₂ last) j (c₂ j)))).mp h2
  dsimp only at hexp1 hexp2
  rw [hl₁, hD₁, hB₁] at hexp1
  rw [hl₂, hB₂, hD₂] at hexp2
  exact lt_asymm hexp1 hexp2

/-- **1-Layer Arbitrary-Position Single-Head Attention Induction Impossibility:**
Even with arbitrary position-and-content scores `score : V → Fin 5 → V → ℝ`, a 1-layer Softmax
attention head with orthonormal vocabulary readout cannot separate `ctxAB` (`B > D`) and `ctxCD`
(`D > B`). -/
theorem one_layer_positional_attention_induction_impossible {V : Type*} [Fintype V] [DecidableEq V]
    (A B C D : V) (hAB : A ≠ B) (hAD : A ≠ D) (hBC : B ≠ C) (hBD : B ≠ D) (hCD : C ≠ D)
    (β : ℝ) (score : V → Fin 5 → V → ℝ) :
    let outAB := ∑ t : Fin 5,
      softmax β (fun j => score (ctxAB A B C D 4) j (ctxAB A B C D j)) t •
        tokEmbed (ctxAB A B C D t)
    let outCD := ∑ t : Fin 5,
      softmax β (fun j => score (ctxCD A B C D 4) j (ctxCD A B C D j)) t •
        tokEmbed (ctxCD A B C D t)
    ¬ (inner ℝ (tokEmbed D) outAB < inner ℝ (tokEmbed B) outAB ∧
        inner ℝ (tokEmbed B) outCD < inner ℝ (tokEmbed D) outCD) :=
  one_layer_pos_pair_impossible A B D (ctxAB A B C D) (ctxCD A B C D) 4 1 3
    rfl rfl rfl rfl rfl rfl
    (fun j hj => by fin_cases j <;> simp_all [ctxAB, Ne.symm])
    (fun j hj => by fin_cases j <;> simp_all [ctxAB, Ne.symm])
    (fun j hj => by fin_cases j <;> simp_all [ctxCD, Ne.symm])
    (fun j hj => by fin_cases j <;> simp_all [ctxCD, Ne.symm]) β score

/-- **Arbitrary-Length (`T ≥ 5`) 1-Layer Induction Impossibility:**
Extends both content-only multi-head and arbitrary-position single-head 1-layer impossibility to
every context length `T ≥ 5`. -/
theorem one_layer_induction_impossible_general_len {V H E : Type*} [Fintype V] [DecidableEq V]
    [Fintype H] [NormedAddCommGroup E] [NormedSpace ℝ E]
    {T : ℕ} (hT : 5 ≤ T) (A B C D : V)
    (hAB : A ≠ B) (hAD : A ≠ D) (hBC : B ≠ C) (hBD : B ≠ D) (hCD : C ≠ D)
    (β : ℝ) (scoreC : H → V → V → ℝ) (vMap : H → V → E) (wRes : V → E)
    (scoreP : V → Fin T → V → ℝ) :
    let lastPos : Fin T := ⟨T - 1, by omega⟩
    let outAB := ∑ t : Fin T,
      softmax β (fun j => scoreP (padCtxAB T A B C D lastPos) j (padCtxAB T A B C D j)) t •
        tokEmbed (padCtxAB T A B C D t)
    let outCD := ∑ t : Fin T,
      softmax β (fun j => scoreP (padCtxCD T A B C D lastPos) j (padCtxCD T A B C D j)) t •
        tokEmbed (padCtxCD T A B C D t)
    oneLayerContentMultiHead β scoreC vMap wRes lastPos (padCtxAB T A B C D) =
      oneLayerContentMultiHead β scoreC vMap wRes lastPos (padCtxCD T A B C D) ∧
    ¬ (inner ℝ (tokEmbed D) outAB < inner ℝ (tokEmbed B) outAB ∧
        inner ℝ (tokEmbed B) outCD < inner ℝ (tokEmbed D) outCD) := by
  intro lastPos outAB outCD
  haveI : Nonempty (Fin T) := ⟨⟨0, by omega⟩⟩
  let i0 : Fin T := ⟨0, by omega⟩
  let i1 : Fin T := ⟨1, by omega⟩
  let i2 : Fin T := ⟨2, by omega⟩
  let i3 : Fin T := ⟨3, by omega⟩
  constructor
  · let σ : Equiv.Perm (Fin T) := Equiv.swap i0 i2
    have hfix : σ lastPos = lastPos := Equiv.swap_apply_of_ne_of_ne
      (fun h => by have := congrArg Fin.val h; dsimp only [lastPos, i0] at this; omega)
      (fun h => by have := congrArg Fin.val h; dsimp only [lastPos, i2] at this; omega)
    have hcomp : padCtxCD T A B C D = padCtxAB T A B C D ∘ σ := by
      funext j; simp only [Function.comp_apply]
      by_cases hj0 : j = i0
      · subst hj0; simp [σ, padCtxCD, padCtxAB, i0, i2]
      · by_cases hj2 : j = i2
        · subst hj2; simp [σ, padCtxCD, padCtxAB, i0, i2]
        · rw [Equiv.swap_apply_of_ne_of_ne hj0 hj2]
          have hv0 : j.val ≠ 0 := fun h => hj0 (Fin.ext h)
          have hv2 : j.val ≠ 2 := fun h => hj2 (Fin.ext h)
          simp [padCtxCD, padCtxAB, hv0, hv2]
    rw [hcomp]
    exact (oneLayerContentMultiHead_perm_invariant β scoreC vMap wRes lastPos
      (padCtxAB T A B C D) σ hfix).symm
  · have hln : T - 1 ≠ 0 ∧ T - 1 ≠ 1 ∧ T - 1 ≠ 2 ∧ T - 1 ≠ 3 := by omega
    exact one_layer_pos_pair_impossible A B D (padCtxAB T A B C D) (padCtxCD T A B C D)
      lastPos i1 i3
      (by simp [padCtxAB, lastPos, hln.1, hln.2.1, hln.2.2.1, hln.2.2.2])
      (by simp [padCtxCD, lastPos, hln.1, hln.2.1, hln.2.2.1, hln.2.2.2])
      (by simp [padCtxAB, i1]) (by simp [padCtxAB, i3])
      (by simp [padCtxCD, i1]) (by simp [padCtxCD, i3])
      (fun j hj => by
        have : j.val ≠ 1 := fun h => hj (Fin.ext h)
        unfold padCtxAB; split_ifs <;> first | exact hAB.symm | exact hBC | exact hBD)
      (fun j hj => by
        have : j.val ≠ 3 := fun h => hj (Fin.ext h)
        unfold padCtxAB; split_ifs <;> first | exact hAD.symm | exact hBD.symm | exact hCD.symm)
      (fun j hj => by
        have : j.val ≠ 1 := fun h => hj (Fin.ext h)
        unfold padCtxCD; split_ifs <;> first | exact hAB.symm | exact hBC | exact hBD)
      (fun j hj => by
        have : j.val ≠ 3 := fun h => hj (Fin.ext h)
        unfold padCtxCD; split_ifs <;> first | exact hAD.symm | exact hBD.symm | exact hCD.symm)
      β scoreP

end OneLayerImpossibility

section TwoLayerKComposition

/-- Layer-1 previous-token relative-offset positional score (`Δ_pos` at `j = t - 1`, else `0`). -/
def prevPosScore {T : ℕ} (Δ_pos : ℝ) (t j : Fin T) : ℝ :=
  if j.val + 1 = t.val then Δ_pos else 0

/-- Layer-1 finite-temperature `β₁` previous-token attention weights. -/
noncomputable def prevAttn {T : ℕ} (β₁ Δ_pos : ℝ) (t : Fin T) : Fin T → ℝ :=
  softmax β₁ (prevPosScore Δ_pos t)

/-- Worst-case Layer-1 previous-token attention leakage:
`prevLeakage T β₁ Δ_pos = 1 - needleMassBound T β₁ Δ_pos = (T - 1) / ((T - 1) + exp (β₁ Δ_pos))`. -/
noncomputable def prevLeakage (T : ℕ) (β₁ Δ_pos : ℝ) : ℝ :=
  1 - needleMassBound T β₁ Δ_pos

theorem prevLeakage_eq_exp_form {T : ℕ} (hT : 1 ≤ T) (β₁ Δ_pos : ℝ) :
    prevLeakage T β₁ Δ_pos =
      ((T : ℝ) - 1) / (((T : ℝ) - 1) + Real.exp (β₁ * Δ_pos)) := by
  unfold prevLeakage
  rw [needleMassBound_eq_exp_form]
  have hT1 : (0 : ℝ) ≤ (T : ℝ) - 1 := by
    have : (1 : ℝ) ≤ (T : ℝ) := Nat.one_le_cast.mpr hT; linarith
  have hden : 0 < ((T : ℝ) - 1) + Real.exp (β₁ * Δ_pos) := by linarith [Real.exp_pos (β₁ * Δ_pos)]
  field_simp [hden.ne']; ring

theorem prevLeakage_nonneg {T : ℕ} (hT : 1 ≤ T) (β₁ Δ_pos : ℝ) :
    0 ≤ prevLeakage T β₁ Δ_pos := by
  unfold prevLeakage; linarith [needleMassBound_le_one hT β₁ Δ_pos]

/-- Orthogonal-subspace Layer-1 residual stream state `h¹(t) ∈ V_tok × V_prev`. -/
noncomputable def layer1State {V : Type*} [Fintype V] [DecidableEq V] {T : ℕ}
    (β₁ Δ_pos : ℝ) (tok : Fin T → V) (t : Fin T) :
    EuclideanSpace ℝ V × EuclideanSpace ℝ V :=
  (tokEmbed (tok t),
    if 0 < t.val then ∑ j : Fin T, prevAttn β₁ Δ_pos t j • tokEmbed (tok j) else 0)

/-- Layer-2 K-composition induction-head logit at the final position `T - 1`. -/
noncomputable def kCompLogit {V : Type*} [Fintype V] [DecidableEq V] {T : ℕ} (hT : 1 ≤ T)
    (β₁ Δ_pos Δ_tok : ℝ) (tok : Fin T → V) (t : Fin T) : ℝ :=
  inner ℝ (Δ_tok • (layer1State β₁ Δ_pos tok ⟨T - 1, by omega⟩).1)
    (layer1State β₁ Δ_pos tok t).2

/-- Layer-2 finite-temperature `β₂` K-composition induction-head attention weights. -/
noncomputable def inductionAttn {V : Type*} [Fintype V] [DecidableEq V] {T : ℕ} (hT : 1 ≤ T)
    (β₁ β₂ Δ_pos Δ_tok : ℝ) (tok : Fin T → V) : Fin T → ℝ :=
  softmax β₂ (kCompLogit hT β₁ Δ_pos Δ_tok tok)

/-- Layer-2 finite-temperature K-composition induction-head output vector in `V_tok`. -/
noncomputable def inductionHeadOut {V : Type*} [Fintype V] [DecidableEq V] {T : ℕ} (hT : 1 ≤ T)
    (β₁ β₂ Δ_pos Δ_tok : ℝ) (tok : Fin T → V) : EuclideanSpace ℝ V :=
  ∑ j : Fin T, inductionAttn hT β₁ β₂ Δ_pos Δ_tok tok j • (layer1State β₁ Δ_pos tok j).1

private theorem prob_tokEmbed_bounds {V : Type*} [Fintype V] [DecidableEq V] {T : ℕ}
    {w : Fin T → ℝ} (hw : IsProbVec w) (tok : Fin T → V) (i₀ : Fin T) :
    let out := ∑ j : Fin T, w j • tokEmbed (tok j)
    w i₀ ≤ inner ℝ (tokEmbed (tok i₀)) out ∧
    (∀ a : V, a ≠ tok i₀ → inner ℝ (tokEmbed a) out ≤ 1 - w i₀) := by
  intro out
  have hinner : ∀ u : V, inner ℝ (tokEmbed u) out = ∑ j : Fin T, w j * (if u = tok j then 1 else 0) :=
    fun u => by simp only [out, inner_sum, real_inner_smul_right, tokEmbed_inner]
  refine ⟨?_, fun a ha => ?_⟩
  · rw [hinner (tok i₀)]
    have h := Finset.single_le_sum (f := fun j => w j * (if tok i₀ = tok j then 1 else 0))
      (fun j _ => by split_ifs <;> linarith [hw.1 j]) (Finset.mem_univ i₀)
    simpa only [↓reduceIte, mul_one] using h
  · rw [hinner a, ← Finset.add_sum_erase _ _ (Finset.mem_univ i₀), if_neg ha, mul_zero, zero_add]
    have hle : ∑ j ∈ Finset.univ.erase i₀, w j * (if a = tok j then 1 else 0) ≤
        ∑ j ∈ Finset.univ.erase i₀, w j :=
      Finset.sum_le_sum fun j _ => by split_ifs <;> linarith [hw.1 j]
    have hrest : ∑ j ∈ Finset.univ.erase i₀, w j = 1 - w i₀ := by
      have h := hw.2; rw [← Finset.add_sum_erase _ _ (Finset.mem_univ i₀)] at h; linarith
    linarith

/-- **Layer-1 Previous-Token Attention Mass & Leakage Bounds.** -/
theorem layer1_prev_token_mass_and_leakage {V : Type*} [Fintype V] [DecidableEq V]
    {T : ℕ} (hT : 2 ≤ T) {β₁ : ℝ} (Δ_pos : ℝ) (hβ₁ : 0 ≤ β₁)
    (tok : Fin T → V) (t : Fin T) (ht : 0 < t.val) :
    let prevIdx : Fin T := ⟨t.val - 1, by omega⟩
    1 - prevLeakage T β₁ Δ_pos ≤ prevAttn β₁ Δ_pos t prevIdx ∧
    1 - prevLeakage T β₁ Δ_pos ≤ inner ℝ (tokEmbed (tok prevIdx)) (layer1State β₁ Δ_pos tok t).2 ∧
    (∀ a : V, a ≠ tok prevIdx →
      inner ℝ (tokEmbed a) (layer1State β₁ Δ_pos tok t).2 ≤ prevLeakage T β₁ Δ_pos) := by
  intro prevIdx
  haveI : Nonempty (Fin T) := ⟨⟨0, by omega⟩⟩
  have hgap : ∀ j : Fin T, j ≠ prevIdx →
      Δ_pos ≤ prevPosScore Δ_pos t prevIdx - prevPosScore Δ_pos t j := fun j hj => by
    have hprev : prevIdx.val + 1 = t.val := by dsimp only [prevIdx]; omega
    have hj_ne : j.val + 1 ≠ t.val := fun heq => hj (by ext; dsimp only [prevIdx]; omega)
    simp [prevPosScore, hprev, hj_ne]
  have hmass : 1 - prevLeakage T β₁ Δ_pos ≤ prevAttn β₁ Δ_pos t prevIdx := by
    have h := needle_mass_ge hβ₁ (prevPosScore Δ_pos t) prevIdx hgap
    rw [Fintype.card_fin] at h; unfold prevLeakage prevAttn; linarith
  have hprob : IsProbVec (prevAttn β₁ Δ_pos t) :=
    ⟨fun j => (softmax_pos β₁ _ j).le, softmax_sum_one β₁ _⟩
  have hbd := prob_tokEmbed_bounds hprob tok prevIdx
  simp only [layer1State, ht, ↓reduceIte]
  exact ⟨hmass, hmass.trans hbd.1, fun a ha => (hbd.2 a ha).trans (by linarith)⟩

/-- **Coupled Effective Layer-2 K-Composition Margin (`Δ_eff = Δ_tok * (1 - 2 * ε₁)`).** -/
theorem kCompLogit_effective_margin {V : Type*} [Fintype V] [DecidableEq V]
    {T : ℕ} (hT : 3 ≤ T) {β₁ : ℝ} (Δ_pos : ℝ) {Δ_tok : ℝ} (hβ₁ : 0 ≤ β₁) (hΔt : 0 ≤ Δ_tok)
    (tok : Fin T → V) (p : Fin T) (hp : p.val + 1 < T - 1)
    (hmatch : tok p = tok ⟨T - 1, by omega⟩)
    (huniq : ∀ j : Fin T, j.val < T - 1 → j ≠ p → tok j ≠ tok ⟨T - 1, by omega⟩) :
    let s : Fin T := ⟨p.val + 1, by omega⟩
    ∀ j : Fin T, j ≠ s →
      Δ_tok * (1 - 2 * prevLeakage T β₁ Δ_pos) ≤
        kCompLogit (by omega) β₁ Δ_pos Δ_tok tok s -
          kCompLogit (by omega) β₁ Δ_pos Δ_tok tok j := by
  intro s j hj
  have hlogit_eq : ∀ t : Fin T,
      kCompLogit (by omega) β₁ Δ_pos Δ_tok tok t =
        Δ_tok * inner ℝ (tokEmbed (tok ⟨T - 1, by omega⟩)) (layer1State β₁ Δ_pos tok t).2 := fun t => by
    unfold kCompLogit; rw [real_inner_smul_left]; rfl
  rw [hlogit_eq s, hlogit_eq j, ← mul_sub]
  refine mul_le_mul_of_nonneg_left ?_ hΔt
  have hs_ge : 1 - prevLeakage T β₁ Δ_pos ≤
      inner ℝ (tokEmbed (tok ⟨T - 1, by omega⟩)) (layer1State β₁ Δ_pos tok s).2 := by
    have h1 := (layer1_prev_token_mass_and_leakage (by omega) Δ_pos hβ₁ tok s (by dsimp only [s]; omega)).2.1
    have hprev : (⟨s.val - 1, by omega⟩ : Fin T) = p := by ext; dsimp only [s]; omega
    rwa [hprev, hmatch] at h1
  have hj_le : inner ℝ (tokEmbed (tok ⟨T - 1, by omega⟩)) (layer1State β₁ Δ_pos tok j).2 ≤
      prevLeakage T β₁ Δ_pos := by
    by_cases hj0 : 0 < j.val
    · let jprev : Fin T := ⟨j.val - 1, by omega⟩
      have hjprev_ne : jprev ≠ p := fun heq =>
        hj (by ext; have := congrArg Fin.val heq; dsimp only [jprev, s] at this ⊢; omega)
      exact (layer1_prev_token_mass_and_leakage (by omega) Δ_pos hβ₁ tok j hj0).2.2 _
        (huniq jprev (by have := j.isLt; dsimp only [jprev]; omega) hjprev_ne).symm
    · simp only [layer1State, hj0, ↓reduceIte, inner_zero_right]
      exact prevLeakage_nonneg (by omega) β₁ Δ_pos
  linarith

/-- **Coupled Two-Temperature Copying Error and Logit-Margin Bounds.** -/
theorem two_layer_induction_head_error_bound {V : Type*} [Fintype V] [DecidableEq V]
    {T : ℕ} (hT : 3 ≤ T) {β₁ β₂ : ℝ} (Δ_pos : ℝ) {Δ_tok : ℝ}
    (hβ₁ : 0 ≤ β₁) (hβ₂ : 0 ≤ β₂) (hΔt : 0 ≤ Δ_tok)
    (tok : Fin T → V) (p : Fin T) (hp : p.val + 1 < T - 1)
    (hmatch : tok p = tok ⟨T - 1, by omega⟩)
    (huniq : ∀ j : Fin T, j.val < T - 1 → j ≠ p → tok j ≠ tok ⟨T - 1, by omega⟩) :
    let s : Fin T := ⟨p.val + 1, by omega⟩
    let Δ_eff : ℝ := Δ_tok * (1 - 2 * prevLeakage T β₁ Δ_pos)
    let attn := inductionAttn (by omega) β₁ β₂ Δ_pos Δ_tok tok
    let out := inductionHeadOut (by omega) β₁ β₂ Δ_pos Δ_tok tok
    needleMassBound T β₂ Δ_eff ≤ attn s ∧
    ‖out - tokEmbed (tok s)‖ ≤ Real.sqrt 2 * (1 - needleMassBound T β₂ Δ_eff) ∧
    (∀ c : V, c ≠ tok s →
      2 * attn s - 1 ≤ inner ℝ (tokEmbed (tok s)) out - inner ℝ (tokEmbed c) out) := by
  intro s Δ_eff attn out
  haveI : Nonempty (Fin T) := ⟨⟨0, by omega⟩⟩
  have hmass : needleMassBound T β₂ Δ_eff ≤ attn s := by
    have h := needle_mass_ge hβ₂ (kCompLogit (by omega) β₁ Δ_pos Δ_tok tok) s
      (kCompLogit_effective_margin hT Δ_pos hβ₁ hΔt tok p hp hmatch huniq)
    rwa [Fintype.card_fin] at h
  have hprob : IsProbVec attn :=
    ⟨fun j => (softmax_pos β₂ _ j).le, softmax_sum_one β₂ _⟩
  have herr1 : ‖out - tokEmbed (tok s)‖ ≤ (1 - attn s) * Real.sqrt 2 :=
    probVec_sub_target_norm_le hprob (fun j => (layer1State β₁ Δ_pos tok j).1)
      (fun j k => tokEmbed_sub_norm_le_sqrt_two (tok j) (tok k)) s
  have herr2 : ‖out - tokEmbed (tok s)‖ ≤ Real.sqrt 2 * (1 - needleMassBound T β₂ Δ_eff) := by
    have hmul := mul_le_mul_of_nonneg_right (by linarith : 1 - attn s ≤ 1 - needleMassBound T β₂ Δ_eff)
      (Real.sqrt_nonneg 2)
    linarith
  have hbd : attn s ≤ inner ℝ (tokEmbed (tok s)) out ∧
      ∀ a : V, a ≠ tok s → inner ℝ (tokEmbed a) out ≤ 1 - attn s :=
    prob_tokEmbed_bounds hprob tok s
  exact ⟨hmass, herr2, fun c hc => by linarith [hbd.1, hbd.2 c hc]⟩

/-- Path-algebra bridge for 2-layer K-composition induction heads. -/
theorem two_layer_induction_path_algebra_bridge {N d dk : Type*} [Fintype N] [Fintype d] [Fintype dk]
    (A₁ A₂ : Matrix N N ℝ) (OV₁ OV₂ : Matrix d d ℝ) (X₀ : Matrix N d ℝ)
    (W_Q W_K : Matrix d dk ℝ) (hAnnQ : OV₁ * W_Q = 0) :
    stackOut ![A₁, A₂] ![OV₁, OV₂] X₀ =
      X₀ + A₁ * X₀ * OV₁ + A₂ * X₀ * OV₂ +
        virtualHeadPattern A₂ A₁ * X₀ * virtualHeadOV OV₁ OV₂ ∧
    qkLogits (X₀ + A₁ * X₀ * OV₁) W_Q W_K =
      qkDirect X₀ W_Q W_K + qkKComp X₀ (A₁ * X₀ * OV₁) W_Q W_K := by
  refine ⟨by simpa using stackOut_two_eq_four_term ![A₁, A₂] ![OV₁, OV₂] X₀, ?_⟩
  have h := qk_composition_pure_k_comp_of_annihilated_q (H₁ := Unit)
    (fun _ => A₁) (fun _ => OV₁) X₀ W_Q W_K (fun _ => hAnnQ)
  simpa only [Finset.univ_unique, PUnit.default_eq_unit, Finset.sum_singleton] using h.2.2

end TwoLayerKComposition

section LogTSharpnessAndSeparation

/-- **Exact `O(log T)` Sharpness Threshold for Exact Discrete `argmax = B`.** -/
theorem two_layer_induction_log_T_argmax_cert {V : Type*} [Fintype V] [DecidableEq V]
    {T : ℕ} (hT : 3 ≤ T) {β₁ β₂ Δ_pos Δ_tok : ℝ} (hΔp : 0 < Δ_pos) (hΔt : 0 < Δ_tok)
    (hβ₁ : Real.log (3 * ((T : ℝ) - 1)) / Δ_pos < β₁)
    (hβ₂ : 2 * Real.log ((T : ℝ) - 1) / Δ_tok < β₂)
    (tok : Fin T → V) (p : Fin T) (hp : p.val + 1 < T - 1)
    (hmatch : tok p = tok ⟨T - 1, by omega⟩)
    (huniq : ∀ j : Fin T, j.val < T - 1 → j ≠ p → tok j ≠ tok ⟨T - 1, by omega⟩) :
    let s : Fin T := ⟨p.val + 1, by omega⟩
    let attn := inductionAttn (by omega) β₁ β₂ Δ_pos Δ_tok tok
    let out := inductionHeadOut (by omega) β₁ β₂ Δ_pos Δ_tok tok
    (1 / 2 : ℝ) < attn s ∧
    (∀ c : V, c ≠ tok s → inner ℝ (tokEmbed c) out < inner ℝ (tokEmbed (tok s)) out) ∧
    ‖out - tokEmbed (tok s)‖ ≤
      Real.sqrt 2 * (((T : ℝ) - 1) / (((T : ℝ) - 1) + Real.exp (β₂ * (Δ_tok / 2)))) := by
  intro s attn out
  have hT_ge3 : (3 : ℝ) ≤ (T : ℝ) := Nat.ofNat_le_cast.mpr hT
  have hT1_pos : (0 : ℝ) < (T : ℝ) - 1 := by linarith
  have hβ₁_pos : 0 < β₁ := lt_trans (div_pos (Real.log_pos (by linarith)) hΔp) hβ₁
  have hβ₂_pos : 0 < β₂ :=
    lt_trans (div_pos (by linarith [Real.log_pos (by linarith : (1 : ℝ) < (T : ℝ) - 1)]) hΔt) hβ₂
  have hexp1 : 3 * ((T : ℝ) - 1) < Real.exp (β₁ * Δ_pos) := by
    rw [← Real.exp_log (by positivity : (0 : ℝ) < 3 * ((T : ℝ) - 1))]
    exact Real.exp_lt_exp.mpr ((div_lt_iff₀ hΔp).mp hβ₁)
  have hleak_lt : prevLeakage T β₁ Δ_pos < 1 / 4 := by
    rw [prevLeakage_eq_exp_form (by omega), div_lt_iff₀ (by positivity)]; linarith
  let Δ_eff : ℝ := Δ_tok * (1 - 2 * prevLeakage T β₁ Δ_pos)
  have hΔeff_gt : Δ_tok / 2 < Δ_eff := by dsimp only [Δ_eff]; nlinarith
  have hβΔ_gt : Real.log ((T : ℝ) - 1) < β₂ * Δ_eff :=
    lt_trans (by have := (div_lt_iff₀ hΔt).mp hβ₂; linarith) (mul_lt_mul_of_pos_left hΔeff_gt hβ₂_pos)
  have hexp2 : (T : ℝ) - 1 < Real.exp (β₂ * Δ_eff) := by
    rw [← Real.exp_log hT1_pos]; exact Real.exp_lt_exp.mpr hβΔ_gt
  have hneedle_gt : (1 / 2 : ℝ) < needleMassBound T β₂ Δ_eff := by
    rw [needleMassBound_eq_exp_form, lt_div_iff₀ (by positivity)]; linarith
  have hbound := two_layer_induction_head_error_bound hT Δ_pos hβ₁_pos.le hβ₂_pos.le hΔt.le
    tok p hp hmatch huniq
  have hattn_gt : (1 / 2 : ℝ) < attn s := hneedle_gt.trans_le hbound.1
  have h1sub_le : 1 - needleMassBound T β₂ Δ_eff ≤
      ((T : ℝ) - 1) / (((T : ℝ) - 1) + Real.exp (β₂ * (Δ_tok / 2))) := by
    rw [show 1 - needleMassBound T β₂ Δ_eff = _ from prevLeakage_eq_exp_form (by omega) β₂ Δ_eff]
    have hmono := Real.exp_le_exp.mpr (mul_le_mul_of_nonneg_left hΔeff_gt.le hβ₂_pos.le)
    exact div_le_div_of_nonneg_left hT1_pos.le (by positivity) (by linarith)
  exact ⟨hattn_gt, fun c hc => by linarith [hbound.2.2 c hc],
    hbound.2.1.trans (mul_le_mul_of_nonneg_left h1sub_le (Real.sqrt_nonneg 2))⟩

/-- **Arbitrary `ε`-Precision `O(log (T / ε))` Copying Certificate.** -/
theorem two_layer_induction_eps_copy_cert {V : Type*} [Fintype V] [DecidableEq V]
    {T : ℕ} (hT : 3 ≤ T) {β₁ β₂ Δ_pos Δ_tok ε : ℝ}
    (hΔp : 0 < Δ_pos) (hΔt : 0 < Δ_tok) (hε : 0 < ε)
    (hβ₁ : Real.log (3 * ((T : ℝ) - 1)) / Δ_pos < β₁)
    (hβ₂_arg : 2 * Real.log ((T : ℝ) - 1) / Δ_tok < β₂)
    (hβ₂_eps : 2 * Real.log (Real.sqrt 2 * ((T : ℝ) - 1) / ε) / Δ_tok ≤ β₂)
    (tok : Fin T → V) (p : Fin T) (hp : p.val + 1 < T - 1)
    (hmatch : tok p = tok ⟨T - 1, by omega⟩)
    (huniq : ∀ j : Fin T, j.val < T - 1 → j ≠ p → tok j ≠ tok ⟨T - 1, by omega⟩) :
    let s : Fin T := ⟨p.val + 1, by omega⟩
    let out := inductionHeadOut (by omega) β₁ β₂ Δ_pos Δ_tok tok
    (∀ c : V, c ≠ tok s → inner ℝ (tokEmbed c) out < inner ℝ (tokEmbed (tok s)) out) ∧
    ‖out - tokEmbed (tok s)‖ ≤ ε := by
  intro s out
  have hcert := two_layer_induction_log_T_argmax_cert hT hΔp hΔt hβ₁ hβ₂_arg tok p hp hmatch huniq
  refine ⟨hcert.2.1, hcert.2.2.trans ?_⟩
  have hT1_pos : (0 : ℝ) < (T : ℝ) - 1 := by
    have : (3 : ℝ) ≤ (T : ℝ) := Nat.ofNat_le_cast.mpr hT; linarith
  have hexp_ge : Real.sqrt 2 * ((T : ℝ) - 1) / ε ≤ Real.exp (β₂ * (Δ_tok / 2)) := by
    rw [← Real.exp_log (by positivity : 0 < Real.sqrt 2 * ((T : ℝ) - 1) / ε)]
    exact Real.exp_le_exp.mpr (by have := (div_le_iff₀ hΔt).mp hβ₂_eps; linarith)
  rw [mul_div_assoc', div_le_iff₀ (by positivity)]
  have hmul := (div_le_iff₀ hε).mp hexp_ge
  nlinarith

/-- **End-to-End Depth-1 vs. Depth-2 Bigram Induction Separation.** -/
theorem depth1_vs_depth2_induction_separation {V H E : Type*} [Fintype V] [DecidableEq V]
    [Fintype H] [NormedAddCommGroup E] [NormedSpace ℝ E]
    (A B C D : V) (hAB : A ≠ B) (hAC : A ≠ C) (hAD : A ≠ D)
    (hBC : B ≠ C) (hBD : B ≠ D) (hCD : C ≠ D)
    {β₁ β₂ Δ_pos Δ_tok : ℝ} (hΔp : 0 < Δ_pos) (hΔt : 0 < Δ_tok)
    (hβ₁ : Real.log 12 / Δ_pos < β₁) (hβ₂ : 2 * Real.log 4 / Δ_tok < β₂) :
    (∀ (β : ℝ) (scoreC : H → V → V → ℝ) (vMap : H → V → E) (wRes : V → E),
      oneLayerContentMultiHead β scoreC vMap wRes (4 : Fin 5) (ctxAB A B C D) =
        oneLayerContentMultiHead β scoreC vMap wRes (4 : Fin 5) (ctxCD A B C D)) ∧
    (∀ (β : ℝ) (scoreP : V → Fin 5 → V → ℝ),
      let outAB := ∑ t : Fin 5,
        softmax β (fun j => scoreP (ctxAB A B C D 4) j (ctxAB A B C D j)) t •
          tokEmbed (ctxAB A B C D t)
      let outCD := ∑ t : Fin 5,
        softmax β (fun j => scoreP (ctxCD A B C D 4) j (ctxCD A B C D j)) t •
          tokEmbed (ctxCD A B C D t)
      ¬ (inner ℝ (tokEmbed D) outAB < inner ℝ (tokEmbed B) outAB ∧
          inner ℝ (tokEmbed B) outCD < inner ℝ (tokEmbed D) outCD)) ∧
    (∀ c : V, c ≠ B →
      inner ℝ (tokEmbed c) (inductionHeadOut (by omega) β₁ β₂ Δ_pos Δ_tok (ctxAB A B C D)) <
        inner ℝ (tokEmbed B) (inductionHeadOut (by omega) β₁ β₂ Δ_pos Δ_tok (ctxAB A B C D))) ∧
    (∀ c : V, c ≠ D →
      inner ℝ (tokEmbed c) (inductionHeadOut (by omega) β₁ β₂ Δ_pos Δ_tok (ctxCD A B C D)) <
        inner ℝ (tokEmbed D) (inductionHeadOut (by omega) β₁ β₂ Δ_pos Δ_tok (ctxCD A B C D))) := by
  have hβ₁' : Real.log (3 * ((5 : ℝ) - 1)) / Δ_pos < β₁ := by norm_num; exact hβ₁
  have hβ₂' : 2 * Real.log ((5 : ℝ) - 1) / Δ_tok < β₂ := by norm_num; exact hβ₂
  have hAB_ok := two_layer_induction_log_T_argmax_cert (T := 5) (by omega) hΔp hΔt hβ₁' hβ₂'
    (ctxAB A B C D) (0 : Fin 5) (by decide) rfl
    (fun j hjlt hjne => by fin_cases j <;> simp_all [ctxAB, Ne.symm])
  have hCD_ok := two_layer_induction_log_T_argmax_cert (T := 5) (by omega) hΔp hΔt hβ₁' hβ₂'
    (ctxCD A B C D) (2 : Fin 5) (by decide) rfl
    (fun j hjlt hjne => by fin_cases j <;> simp_all [ctxCD, Ne.symm])
  refine ⟨fun β scoreC vMap wRes =>
      one_layer_content_multihead_induction_impossible A B C D β scoreC vMap wRes,
    fun β scoreP =>
      one_layer_positional_attention_induction_impossible A B C D hAB hAD hBC hBD hCD β scoreP,
    ?_, ?_⟩
  · have htokB : ctxAB A B C D ⟨(0 : Fin 5).val + 1, by omega⟩ = B := rfl
    simpa only [htokB] using hAB_ok.2.1
  · have htokD : ctxCD A B C D ⟨(2 : Fin 5).val + 1, by omega⟩ = D := rfl
    simpa only [htokD] using hCD_ok.2.1

end LogTSharpnessAndSeparation

end InContextInductionHeadCircuit

/-! ## Section 4: Exact Margins and Full Attention Row of the Induction-Head Circuit -/

section InductionHeadExactMargins

/-- Reading a one-hot token direction out of a weighted sum of one-hot embeddings returns the total
weight of positions carrying that token. -/
theorem tokEmbed_inner_weighted_sum {V : Type*} [Fintype V] [DecidableEq V] {T : ℕ}
    (w : Fin T → ℝ) (tok : Fin T → V) (a : V) :
    inner ℝ (tokEmbed a) (∑ j : Fin T, w j • tokEmbed (tok j)) =
      ∑ j : Fin T, w j * (if a = tok j then 1 else 0) := by
  simp only [inner_sum, real_inner_smul_right, tokEmbed_inner]

/-- Exact Layer-1 previous-token attention row at any position `t > 0`. -/
theorem prevAttn_closed_form {T : ℕ} (β₁ Δ_pos : ℝ) (t : Fin T) (ht : 0 < t.val) (j : Fin T) :
    prevAttn β₁ Δ_pos t j =
      (if j.val + 1 = t.val then Real.exp (β₁ * Δ_pos) else 1) /
        (((T : ℝ) - 1) + Real.exp (β₁ * Δ_pos)) := by
  have htlt := t.isLt
  unfold prevAttn softmax
  have hnum : ∀ k : Fin T, Real.exp (β₁ * prevPosScore Δ_pos t k) =
      1 + (if k = (⟨t.val - 1, by omega⟩ : Fin T) then Real.exp (β₁ * Δ_pos) - 1 else 0) := by
    intro k
    unfold prevPosScore
    by_cases hk : k.val + 1 = t.val
    · have hk' : k = (⟨t.val - 1, by omega⟩ : Fin T) := by
        apply Fin.ext; simp only []; omega
      rw [if_pos hk, if_pos hk']; ring
    · have hk' : k ≠ (⟨t.val - 1, by omega⟩ : Fin T) := by
        intro h; apply hk; rw [h]; simp only []; omega
      rw [if_neg hk, if_neg hk', mul_zero, Real.exp_zero, add_zero]
  have hden : ∑ k : Fin T, Real.exp (β₁ * prevPosScore Δ_pos t k) =
      ((T : ℝ) - 1) + Real.exp (β₁ * Δ_pos) := by
    simp_rw [hnum]
    rw [Finset.sum_add_distrib, Finset.sum_ite_eq' Finset.univ, if_pos (Finset.mem_univ _),
      Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul, mul_one]
    ring
  rw [hden]
  congr 1
  unfold prevPosScore
  by_cases hj : j.val + 1 = t.val
  · rw [if_pos hj, if_pos hj]
  · rw [if_neg hj, if_neg hj, mul_zero, Real.exp_zero]

/-- Exact closed form of finite-temperature two-layer K-composition logits and target attention mass. -/
theorem two_layer_induction_exact_kcomp_closed_form {V : Type*} [Fintype V] [DecidableEq V]
    {T : ℕ} (hT : 3 ≤ T) (β₁ β₂ Δ_pos Δ_tok : ℝ)
    (tok : Fin T → V) (p : Fin T) (hp : p.val + 1 < T - 1)
    (hmatch : tok p = tok ⟨T - 1, by omega⟩)
    (huniq : ∀ j : Fin T, j.val < T - 1 → j ≠ p → tok j ≠ tok ⟨T - 1, by omega⟩) :
    let s : Fin T := ⟨p.val + 1, by omega⟩
    let E : ℝ := Real.exp (β₁ * Δ_pos)
    let Z : ℝ := ((T : ℝ) - 1) + E
    kCompLogit (by omega) β₁ Δ_pos Δ_tok tok s = Δ_tok * (E + 1) / Z ∧
      (∀ j : Fin T, j ≠ s → 0 < j.val →
        kCompLogit (by omega) β₁ Δ_pos Δ_tok tok j = 2 * Δ_tok / Z) ∧
      kCompLogit (by omega) β₁ Δ_pos Δ_tok tok ⟨0, by omega⟩ = 0 ∧
      inductionAttn (by omega) β₁ β₂ Δ_pos Δ_tok tok s =
        1 / (1 + ((T : ℝ) - 2) * Real.exp (-(β₂ * (Δ_tok * (E - 1) / Z))) +
          Real.exp (-(β₂ * (Δ_tok * (E + 1) / Z)))) := by
  intro s E Z
  have hsval : s.val = p.val + 1 := rfl
  have hlogit_eq : ∀ t : Fin T,
      kCompLogit (by omega) β₁ Δ_pos Δ_tok tok t =
        Δ_tok * inner ℝ (tokEmbed (tok ⟨T - 1, by omega⟩)) (layer1State β₁ Δ_pos tok t).2 := fun t => by
    unfold kCompLogit; rw [real_inner_smul_left]; rfl
  have hpos : ∀ t : Fin T, 0 < t.val →
      kCompLogit (by omega) β₁ Δ_pos Δ_tok tok t =
        Δ_tok * (prevAttn β₁ Δ_pos t p + prevAttn β₁ Δ_pos t ⟨T - 1, by omega⟩) := by
    intro t ht
    rw [hlogit_eq t]
    simp only [layer1State, ht, ↓reduceIte]
    rw [tokEmbed_inner_weighted_sum]
    congr 1
    have hne : p ≠ (⟨T - 1, by omega⟩ : Fin T) := by
      intro h; have := congrArg Fin.val h; simp only [] at this; omega
    rw [Fintype.sum_eq_add p ⟨T - 1, by omega⟩ hne]
    · rw [if_pos hmatch.symm, if_pos rfl, mul_one, mul_one]
    · rintro x ⟨hxp, hxl⟩
      have hxlt : x.val < T - 1 := by
        have h1 := x.isLt
        have h2 : x.val ≠ T - 1 := fun h => hxl (Fin.ext h)
        omega
      rw [if_neg (fun h => huniq x hxlt hxp h.symm), mul_zero]
  have hs : kCompLogit (by omega) β₁ Δ_pos Δ_tok tok s = Δ_tok * (E + 1) / Z := by
    rw [hpos s (by omega), prevAttn_closed_form β₁ Δ_pos s (by omega),
      prevAttn_closed_form β₁ Δ_pos s (by omega), if_pos hsval.symm,
      if_neg (by simp only []; omega)]
    ring
  have hoth : ∀ j : Fin T, j ≠ s → 0 < j.val →
      kCompLogit (by omega) β₁ Δ_pos Δ_tok tok j = 2 * Δ_tok / Z := by
    intro j hjs hj0
    have hjlt := j.isLt
    have h1 : ¬ (p.val + 1 = j.val) := fun h => hjs (Fin.ext (by rw [hsval]; exact h.symm))
    rw [hpos j hj0, prevAttn_closed_form β₁ Δ_pos j hj0, prevAttn_closed_form β₁ Δ_pos j hj0,
      if_neg h1, if_neg (by simp only []; omega)]
    ring
  have hzero : kCompLogit (by omega) β₁ Δ_pos Δ_tok tok ⟨0, by omega⟩ = 0 := by
    rw [hlogit_eq]; simp [layer1State]
  refine ⟨hs, hoth, hzero, ?_⟩
  unfold inductionAttn softmax
  set a : ℝ := Real.exp (β₂ * (Δ_tok * (E + 1) / Z)) with ha
  set c : ℝ := Real.exp (β₂ * (2 * Δ_tok / Z)) with hc
  have ha_pos : 0 < a := Real.exp_pos _
  have hs0 : s ≠ (⟨0, by omega⟩ : Fin T) := by
    intro h; have := congrArg Fin.val h; simp only [] at this; omega
  have hterm : ∀ j : Fin T, Real.exp (β₂ * kCompLogit (by omega) β₁ Δ_pos Δ_tok tok j) =
      c + (if j = s then a - c else 0) + (if j = (⟨0, by omega⟩ : Fin T) then 1 - c else 0) := by
    intro j
    by_cases hjs : j = s
    · rw [hjs, if_pos rfl, if_neg hs0, hs]; ring
    · by_cases hj0 : j = (⟨0, by omega⟩ : Fin T)
      · rw [if_neg hjs, if_pos hj0, hj0, hzero, mul_zero, Real.exp_zero]; ring
      · have hjpos : 0 < j.val := by
          rcases Nat.eq_zero_or_pos j.val with h | h
          · exact absurd (Fin.ext h) hj0
          · exact h
        rw [if_neg hjs, if_neg hj0, hoth j hjs hjpos]; ring
  have hden : ∑ j : Fin T, Real.exp (β₂ * kCompLogit (by omega) β₁ Δ_pos Δ_tok tok j) =
      a + 1 + ((T : ℝ) - 2) * c := by
    simp_rw [hterm]
    rw [Finset.sum_add_distrib, Finset.sum_add_distrib, Finset.sum_ite_eq' Finset.univ,
      Finset.sum_ite_eq' Finset.univ, if_pos (Finset.mem_univ _), if_pos (Finset.mem_univ _),
      Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
    ring
  have hinv : Real.exp (-(β₂ * (Δ_tok * (E + 1) / Z))) = a⁻¹ := by rw [ha, Real.exp_neg]
  have hgap : Real.exp (-(β₂ * (Δ_tok * (E - 1) / Z))) = c * a⁻¹ := by
    rw [← hinv, hc, ← Real.exp_add]; congr 1; ring
  have hrw : 1 + ((T : ℝ) - 2) * (c * a⁻¹) + a⁻¹ = (a + 1 + ((T : ℝ) - 2) * c) / a := by
    field_simp; ring
  rw [hden, hs, ← ha, hinv, hgap, hrw, one_div, inv_div]

/-- Any two entries of a softmax row differ by the exponential of their scaled logit gap. -/
theorem softmax_entry_ratio {ι : Type*} [Fintype ι] (β : ℝ) (z : ι → ℝ) (i j : ι) :
    softmax β z j = softmax β z i * Real.exp (β * (z j - z i)) := by
  unfold softmax
  have h : β * z i + β * (z j - z i) = β * z j := by ring
  rw [div_mul_eq_mul_div, ← Real.exp_add, h]

/-- **Exact Margins, Full Layer-2 Attention Row & Exact Shortfall of the Effective-Margin Bound.** -/
theorem two_layer_induction_exact_margins_and_full_row {V : Type*} [Fintype V] [DecidableEq V]
    {T : ℕ} (hT : 3 ≤ T) (β₁ β₂ Δ_pos Δ_tok : ℝ)
    (tok : Fin T → V) (p : Fin T) (hp : p.val + 1 < T - 1)
    (hmatch : tok p = tok ⟨T - 1, by omega⟩)
    (huniq : ∀ j : Fin T, j.val < T - 1 → j ≠ p → tok j ≠ tok ⟨T - 1, by omega⟩) :
    let s : Fin T := ⟨p.val + 1, by omega⟩
    let E : ℝ := Real.exp (β₁ * Δ_pos)
    let Z : ℝ := ((T : ℝ) - 1) + E
    let g : ℝ := Δ_tok * (E - 1) / Z
    let l : ℝ := Δ_tok * (E + 1) / Z
    let D : ℝ := 1 + ((T : ℝ) - 2) * Real.exp (-(β₂ * g)) + Real.exp (-(β₂ * l))
    (∀ j : Fin T, j ≠ s → 0 < j.val →
      kCompLogit (by omega) β₁ Δ_pos Δ_tok tok s - kCompLogit (by omega) β₁ Δ_pos Δ_tok tok j = g) ∧
    kCompLogit (by omega) β₁ Δ_pos Δ_tok tok s -
        kCompLogit (by omega) β₁ Δ_pos Δ_tok tok ⟨0, by omega⟩ = l ∧
    inductionAttn (by omega) β₁ β₂ Δ_pos Δ_tok tok s = 1 / D ∧
    (∀ j : Fin T, j ≠ s → 0 < j.val →
      inductionAttn (by omega) β₁ β₂ Δ_pos Δ_tok tok j = Real.exp (-(β₂ * g)) / D) ∧
    inductionAttn (by omega) β₁ β₂ Δ_pos Δ_tok tok ⟨0, by omega⟩ = Real.exp (-(β₂ * l)) / D ∧
    Δ_tok * (1 - 2 * prevLeakage T β₁ Δ_pos) = g - Δ_tok * ((T : ℝ) - 2) / Z ∧
    (0 < Δ_tok → Δ_tok * (1 - 2 * prevLeakage T β₁ Δ_pos) < g) := by
  intro s E Z g l D
  have hT3 : (3 : ℝ) ≤ (T : ℝ) := Nat.ofNat_le_cast.mpr hT
  have hZpos : 0 < Z := by
    have : 0 < E := Real.exp_pos _; show 0 < ((T : ℝ) - 1) + E; linarith
  have h := two_layer_induction_exact_kcomp_closed_form hT β₁ β₂ Δ_pos Δ_tok tok p hp hmatch huniq
  have hs : kCompLogit (by omega) β₁ Δ_pos Δ_tok tok s = l := h.1
  have hoth : ∀ j : Fin T, j ≠ s → 0 < j.val →
      kCompLogit (by omega) β₁ Δ_pos Δ_tok tok j = 2 * Δ_tok / Z := h.2.1
  have hzero : kCompLogit (by omega) β₁ Δ_pos Δ_tok tok ⟨0, by omega⟩ = 0 := h.2.2.1
  have hattn : inductionAttn (by omega) β₁ β₂ Δ_pos Δ_tok tok s = 1 / D := h.2.2.2
  have hratio : ∀ j : Fin T, inductionAttn (by omega) β₁ β₂ Δ_pos Δ_tok tok j =
      inductionAttn (by omega) β₁ β₂ Δ_pos Δ_tok tok s *
        Real.exp (β₂ * (kCompLogit (by omega) β₁ Δ_pos Δ_tok tok j -
          kCompLogit (by omega) β₁ Δ_pos Δ_tok tok s)) :=
    fun j => softmax_entry_ratio β₂ _ s j
  have hgl : 2 * Δ_tok / Z - l = -g := by
    show 2 * Δ_tok / Z - Δ_tok * (E + 1) / Z = -(Δ_tok * (E - 1) / Z); ring
  have hshort : Δ_tok * (1 - 2 * prevLeakage T β₁ Δ_pos) = g - Δ_tok * ((T : ℝ) - 2) / Z := by
    rw [prevLeakage_eq_exp_form (by omega)]
    show Δ_tok * (1 - 2 * (((T : ℝ) - 1) / Z)) = Δ_tok * (E - 1) / Z - Δ_tok * ((T : ℝ) - 2) / Z
    have hZdef : Z = ((T : ℝ) - 1) + E := rfl
    field_simp; rw [hZdef]; ring
  refine ⟨fun j hjs hj0 => ?_, ?_, hattn, fun j hjs hj0 => ?_, ?_, hshort, fun hΔt => ?_⟩
  · rw [hs, hoth j hjs hj0]; linarith
  · rw [hs, hzero, sub_zero]
  · rw [hratio j, hattn, hs, hoth j hjs hj0, hgl]
    have h1 : β₂ * -g = -(β₂ * g) := by ring
    rw [h1]; ring
  · rw [hratio, hattn, hs, hzero]
    have h1 : β₂ * (0 - l) = -(β₂ * l) := by ring
    rw [h1]; ring
  · rw [hshort]
    have h1 : 0 < Δ_tok * ((T : ℝ) - 2) / Z := div_pos (mul_pos hΔt (by linarith)) hZpos
    linarith

end InductionHeadExactMargins

/-! ## Section 5: Head-Conditioned Cross-Sublayer Routing & Subcircuit Slot Transplant -/

section HeadConditionedCrossSublayerRouting

/-- **Isotropic Head-Sum Erasure Identity:**
If `∑_h O_h O_hᵀ = c • 1`, summing head-conditioned bilinear routing scores across all `H` heads
collapses identically to the unconditioned inner product `c * ⟨wg, wu⟩`. -/
theorem isotropic_head_sum_erases_block_routing {H d d_h : ℕ}
    (O : Fin H → Matrix (Fin d) (Fin d_h) ℝ) (c : ℝ)
    (hiso : (∑ h : Fin H, O h * (O h).transpose) = c • (1 : Matrix (Fin d) (Fin d) ℝ))
    (wg wu : Fin d → ℝ) :
    (∑ h : Fin H, ∑ m : Fin d_h, (∑ a : Fin d, O h a m * wg a) * (∑ b : Fin d, O h b m * wu b)) =
      c * (∑ a : Fin d, wg a * wu a) := by
  have hhead : ∀ h : Fin H,
      (∑ m : Fin d_h, (∑ a : Fin d, O h a m * wg a) * (∑ b : Fin d, O h b m * wu b)) =
        ∑ a : Fin d, ∑ b : Fin d, wg a * (O h * (O h).transpose) a b * wu b := by
    intro h
    have hexp : ∀ m : Fin d_h,
        (∑ a : Fin d, O h a m * wg a) * (∑ b : Fin d, O h b m * wu b) =
          ∑ a : Fin d, ∑ b : Fin d, wg a * (O h a m * O h b m) * wu b := by
      intro m
      rw [Finset.sum_mul]
      refine Finset.sum_congr rfl fun a _ => ?_
      rw [Finset.mul_sum]
      refine Finset.sum_congr rfl fun b _ => by ring
    simp_rw [hexp]
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun a _ => ?_
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun b _ => ?_
    simp only [Matrix.mul_apply, Matrix.transpose_apply]
    rw [Finset.mul_sum, Finset.sum_mul]
  simp_rw [hhead]
  rw [Finset.sum_comm]
  have hswap :
      (∑ a : Fin d, ∑ h : Fin H, ∑ b : Fin d, wg a * (O h * (O h).transpose) a b * wu b) =
        ∑ a : Fin d, ∑ b : Fin d, wg a * (∑ h : Fin H, O h * (O h).transpose) a b * wu b := by
    refine Finset.sum_congr rfl fun a _ => ?_
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun b _ => ?_
    simp only [Matrix.sum_apply]
    rw [Finset.mul_sum, Finset.sum_mul]
  rw [hswap, hiso]
  simp only [Matrix.smul_apply, Matrix.one_apply, smul_eq_mul]
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun a _ => ?_
  have hite : ∀ b : Fin d,
      wg a * (c * if a = b then (1 : ℝ) else 0) * wu b =
        if b = a then c * (wg a * wu a) else 0 := fun b => by
    by_cases hab : a = b
    · subst hab; simp; ring
    · have hba : b ≠ a := Ne.symm hab; simp [hab, hba]
  simp_rw [hite]; simp

/-- Concrete 2-head witness where Head 0 routes exclusively to Neuron 0 and Head 1 routes
exclusively to Neuron 1, yet their head-summed scores are identical (`1 = 1`). -/
theorem disjoint_two_head_block_erasure_witness :
    let O : Fin 2 → Matrix (Fin 2) (Fin 1) ℝ :=
      fun h => if h = 0 then Matrix.of (fun a _ => if a = 0 then 1 else 0)
               else Matrix.of (fun a _ => if a = 1 then 1 else 0)
    let w0 : Fin 2 → ℝ := ![1, 0]
    let w1 : Fin 2 → ℝ := ![0, 1]
    (∑ m : Fin 1, (∑ a : Fin 2, O 0 a m * w0 a) ^ 2) = 1 ∧
      (∑ m : Fin 1, (∑ a : Fin 2, O 0 a m * w1 a) ^ 2) = 0 ∧
      (∑ h : Fin 2, ∑ m : Fin 1, (∑ a : Fin 2, O h a m * w0 a) ^ 2) =
        (∑ h : Fin 2, ∑ m : Fin 1, (∑ a : Fin 2, O h a m * w1 a) ^ 2) := by
  norm_num [Fin.sum_univ_two, Fin.sum_univ_one]

/-- **Head-to-SwiGLU-to-Unembedding Gauge Invariance:**
Rotating a head's internal value space by `R_v` with `R_vᵀ * R_v = 1` and shifting the unembedding
matrix `W_U` by any common-mode vector `μ` leaves head-conditioned routing scores invariant. -/
theorem head_conditioned_routing_value_orth_and_softmax_quotient_invariant {d d_h V : ℕ}
    (WO : Matrix (Fin d) (Fin d_h) ℝ) (WV : Matrix (Fin d_h) (Fin d) ℝ)
    (R_v : Matrix (Fin d_h) (Fin d_h) ℝ) (horth : R_v.transpose * R_v = 1)
    (WU : Matrix (Fin V) (Fin d) ℝ) (μ wg wu wd : Fin d → ℝ) (v₁ v₂ : Fin V) :
    let O₁ := WO * WV
    let O₂ := (WO * R_v.transpose) * (R_v * WV)
    (∑ m : Fin d, (∑ a : Fin d, O₂ a m * wg a) * (∑ b : Fin d, O₂ b m * wu b)) *
      (∑ c : Fin d, ((WU v₁ c - μ c) - (WU v₂ c - μ c)) * wd c) =
    (∑ m : Fin d, (∑ a : Fin d, O₁ a m * wg a) * (∑ b : Fin d, O₁ b m * wu b)) *
      (∑ c : Fin d, (WU v₁ c - WU v₂ c) * wd c) := by
  intro O₁ O₂
  have hO : O₂ = O₁ := by
    dsimp [O₁, O₂]
    rw [Matrix.mul_assoc WO R_v.transpose (R_v * WV), ← Matrix.mul_assoc R_v.transpose R_v WV,
      horth, Matrix.one_mul]
  rw [hO]
  congr 1
  refine Finset.sum_congr rfl fun c _ => by ring

/-- **Exact Zero-Ghost Subcircuit Slot Transplant Identity:**
Transplanting an `r_s`-neuron SwiGLU subcircuit onto vacated slots `P` via injection
`idx : Fin r_s ↪ Fin k` (`range(idx) = P`) evaluates `F_base_kept(x) + F_subcircuit(x)`
identically with zero cross-slot interference. -/
theorem transplanted_subcircuit_zero_ghost_and_margin_shift {k n m r_s : ℕ}
    (P : Finset (Fin k)) (idx : Fin r_s ↪ Fin k)
    (hmem : ∀ j : Fin r_s, idx j ∈ P)
    (hsurj : ∀ i ∈ P, ∃ j : Fin r_s, idx j = i)
    (Wg_b Wu_b : Fin k → Fin n → ℝ) (Wd_b : Fin m → Fin k → ℝ)
    (Wg_sub Wu_sub : Fin r_s → Fin n → ℝ) (Wd_sub : Fin m → Fin r_s → ℝ)
    (Wg_tx Wu_tx : Fin k → Fin n → ℝ) (Wd_tx : Fin m → Fin k → ℝ)
    (hkept : ∀ i ∉ P, Wg_tx i = Wg_b i ∧ Wu_tx i = Wu_b i ∧ ∀ o, Wd_tx o i = Wd_b o i)
    (hgraft : ∀ j : Fin r_s, Wg_tx (idx j) = Wg_sub j ∧ Wu_tx (idx j) = Wu_sub j ∧ ∀ o, Wd_tx o (idx j) = Wd_sub o j)
    (x : Fin n → ℝ) (o : Fin m) :
    (∑ i : Fin k, Wd_tx o i * (siluReal (vecDot (Wg_tx i) x) * vecDot (Wu_tx i) x)) =
      (∑ i ∈ Finset.univ.filter (fun i => i ∉ P),
        Wd_b o i * (siluReal (vecDot (Wg_b i) x) * vecDot (Wu_b i) x)) +
      (∑ j : Fin r_s,
        Wd_sub o j * (siluReal (vecDot (Wg_sub j) x) * vecDot (Wu_sub j) x)) := by
  let term : Fin k → ℝ := fun i => Wd_tx o i * (siluReal (vecDot (Wg_tx i) x) * vecDot (Wu_tx i) x)
  have hsplit := (Finset.sum_filter_add_sum_filter_not (Finset.univ : Finset (Fin k))
    (fun i : Fin k => i ∉ P) term).symm
  dsimp [term] at hsplit
  rw [hsplit]
  congr 1
  · refine Finset.sum_congr rfl fun i hi => ?_
    have hnot : i ∉ P := (Finset.mem_filter.mp hi).2
    rcases hkept i hnot with ⟨hg, hu, hd⟩
    rw [hg, hu, hd o]
  · have hfilt_P : Finset.univ.filter (fun i : Fin k => ¬(i ∉ P)) = P := by ext i; simp
    rw [hfilt_P]
    have hmap_P : Finset.map idx Finset.univ = P := by
      ext i; simp only [Finset.mem_map, Finset.mem_univ, true_and]
      exact ⟨fun ⟨j, hj⟩ => hj ▸ hmem j, hsurj i⟩
    rw [← hmap_P, Finset.sum_map]
    refine Finset.sum_congr rfl fun j _ => ?_
    rcases hgraft j with ⟨hg, hu, hd⟩
    rw [hg, hu, hd o]

end HeadConditionedCrossSublayerRouting

/-! ## Section 6: Single-Layer Attention-to-Bilinear-MLP Circuit Routing -/

section AttentionToBilinearMLPRouting

section CrossTokenExpansion

variable {N d : Type*} [Fintype N] [Fintype d]

/-- Pulled-back Attention→Bilinear-MLP cross-token operator `M_v = W_OVᵀ * H * W_OV`. -/
def routedBilinear (W_OV H : Matrix d d ℝ) : Matrix d d ℝ :=
  W_OVᵀ * H * W_OV

/-- Cross-head pulled-back bilinear operator `W₁ᵀ * H * W₂` coupling two attention heads through
a downstream symmetric bilinear matrix `H`. -/
def crossHeadBilinear (W₁ W₂ H : Matrix d d ℝ) : Matrix d d ℝ :=
  W₁ᵀ * H * W₂

/-- Pure single-head attention output at query position `i`: `u_i = ∑_j A_{ij} (W_OV *ᵥ x_j)`. -/
def attnOut (A : Matrix N N ℝ) (W_OV : Matrix d d ℝ) (x : N → (d → ℝ)) (i : N) : d → ℝ :=
  ∑ j : N, A i j • (W_OV.mulVec (x j))

/-- Residual attention output at query position `i`: `z_i = x_i + ∑_j A_{ij} (W_OV *ᵥ x_j)`. -/
def attnResidualOut (A : Matrix N N ℝ) (W_OV : Matrix d d ℝ) (x : N → (d → ℝ)) (i : N) : d → ℝ :=
  x i + attnOut A W_OV x i

/-- Downstream bilinear quadratic readout at query position `i`: `⟨z_i, H z_i⟩`. -/
def attnBilinearReadout (A : Matrix N N ℝ) (W_OV H : Matrix d d ℝ) (x : N → (d → ℝ)) (i : N) : ℝ :=
  (attnResidualOut A W_OV x i) ⬝ᵥ (H.mulVec (attnResidualOut A W_OV x i))

/-- Symmetry preservation: if `H` is symmetric, then `routedBilinear W_OV H = W_OVᵀ H W_OV` is
symmetric. -/
theorem routedBilinear_isSymm (W_OV H : Matrix d d ℝ) (hH : H.IsSymm) :
    (routedBilinear W_OV H).IsSymm := by
  unfold routedBilinear Matrix.IsSymm
  rw [Matrix.transpose_mul, Matrix.transpose_mul, Matrix.transpose_transpose, hH.eq, Matrix.mul_assoc]

/-- Exact bilinear pullback identity: `(W₁ u)ᵀ H (W₂ v) = uᵀ (W₁ᵀ H W₂) v`. -/
theorem dotProduct_crossHeadBilinear_eq (W₁ W₂ H : Matrix d d ℝ) (u v : d → ℝ) :
    (W₁.mulVec u) ⬝ᵥ (H.mulVec (W₂.mulVec v)) = u ⬝ᵥ ((crossHeadBilinear W₁ W₂ H).mulVec v) := by
  unfold crossHeadBilinear
  symm
  rw [Matrix.mul_assoc, ← Matrix.mulVec_mulVec, ← Matrix.mulVec_mulVec,
    Matrix.dotProduct_mulVec, ← Matrix.mulVec_transpose, Matrix.transpose_transpose]

/-- Exact single-head bilinear pullback identity: `(W_OV u)ᵀ H (W_OV v) = uᵀ (W_OVᵀ H W_OV) v`. -/
theorem dotProduct_routedBilinear_eq (W_OV H : Matrix d d ℝ) (u v : d → ℝ) :
    (W_OV.mulVec u) ⬝ᵥ (H.mulVec (W_OV.mulVec v)) = u ⬝ᵥ ((routedBilinear W_OV H).mulVec v) :=
  dotProduct_crossHeadBilinear_eq W_OV W_OV H u v

theorem symm_dotProduct_mulVec_comm {H : Matrix d d ℝ} (hH : H.IsSymm) (u v : d → ℝ) :
    u ⬝ᵥ (H.mulVec v) = v ⬝ᵥ (H.mulVec u) := by
  rw [Matrix.dotProduct_mulVec, ← Matrix.mulVec_transpose, hH.eq, dotProduct_comm]

theorem symm_quad_add {H : Matrix d d ℝ} (hH : H.IsSymm) (u v : d → ℝ) :
    (u + v) ⬝ᵥ (H.mulVec (u + v)) =
      (u ⬝ᵥ H.mulVec u) + 2 * (u ⬝ᵥ H.mulVec v) + (v ⬝ᵥ H.mulVec v) := by
  rw [Matrix.mulVec_add, add_dotProduct, dotProduct_add, dotProduct_add,
    symm_dotProduct_mulVec_comm hH v u]
  ring

theorem mulVec_finset_sum {ι : Type*} (s : Finset ι) (M : Matrix d d ℝ) (f : ι → (d → ℝ)) :
    M.mulVec (∑ j ∈ s, f j) = ∑ j ∈ s, M.mulVec (f j) := by
  funext r
  simp only [Matrix.mulVec, dotProduct, Finset.sum_apply, Finset.mul_sum]
  exact Finset.sum_comm

private theorem dotProduct_mulVec_attnOut (A : Matrix N N ℝ) (W_OV H : Matrix d d ℝ)
    (x : N → (d → ℝ)) (i : N) (u : d → ℝ) :
    u ⬝ᵥ H.mulVec (attnOut A W_OV x i) =
      ∑ j : N, A i j * (u ⬝ᵥ H.mulVec (W_OV.mulVec (x j))) := by
  unfold attnOut
  rw [mulVec_finset_sum, dotProduct_sum]
  exact Finset.sum_congr rfl fun j _ => by rw [Matrix.mulVec_smul, dotProduct_smul, smul_eq_mul]

private theorem attnOut_cross_dotProduct (A₁ A₂ : Matrix N N ℝ) (W₁ W₂ H : Matrix d d ℝ)
    (x : N → (d → ℝ)) (i : N) :
    attnOut A₁ W₁ x i ⬝ᵥ H.mulVec (attnOut A₂ W₂ x i) =
      ∑ j : N, ∑ k : N, A₁ i j * A₂ i k * (x j ⬝ᵥ (crossHeadBilinear W₁ W₂ H).mulVec (x k)) := by
  unfold attnOut
  rw [mulVec_finset_sum, sum_dotProduct]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [dotProduct_sum]
  refine Finset.sum_congr rfl fun k _ => ?_
  rw [smul_dotProduct, Matrix.mulVec_smul, dotProduct_smul, smul_eq_mul, smul_eq_mul,
    dotProduct_crossHeadBilinear_eq]
  ring

theorem attnOut_quad_eq_routedBilinear (A : Matrix N N ℝ) (W_OV H : Matrix d d ℝ)
    (x : N → (d → ℝ)) (i : N) :
    (attnOut A W_OV x i) ⬝ᵥ (H.mulVec (attnOut A W_OV x i)) =
      ∑ j : N, ∑ k : N, A i j * A i k * (x j ⬝ᵥ (routedBilinear W_OV H).mulVec (x k)) :=
  attnOut_cross_dotProduct A A W_OV W_OV H x i

/-- **Exact 3-Term Cross-Token Bilinear Expansion:**
Composing residual attention `z_i = x_i + ∑_j A_{ij} (W_OV x_j)` into any symmetric bilinear
operator `H` decomposes identically into residual, cross-coupling, and pure cross-token terms. -/
theorem attnBilinear_three_term_expansion (A : Matrix N N ℝ) (W_OV H : Matrix d d ℝ)
    (hH : H.IsSymm) (x : N → (d → ℝ)) (i : N) :
    attnBilinearReadout A W_OV H x i =
      (x i ⬝ᵥ H.mulVec (x i)) +
        2 * (∑ j : N, A i j * (x i ⬝ᵥ H.mulVec (W_OV.mulVec (x j)))) +
        ∑ j : N, ∑ k : N, A i j * A i k * (x j ⬝ᵥ (routedBilinear W_OV H).mulVec (x k)) := by
  unfold attnBilinearReadout attnResidualOut
  rw [symm_quad_add hH, attnOut_quad_eq_routedBilinear, dotProduct_mulVec_attnOut]

theorem attnBilinear_three_term_residual_zero (A : Matrix N N ℝ) (W_OV H : Matrix d d ℝ)
    (hH : H.IsSymm) (x : N → (d → ℝ)) (i : N) :
    attnBilinearReadout A W_OV H x i -
      ((x i ⬝ᵥ H.mulVec (x i)) +
        2 * (∑ j : N, A i j * (x i ⬝ᵥ H.mulVec (W_OV.mulVec (x j)))) +
        ∑ j : N, ∑ k : N, A i j * A i k * (x j ⬝ᵥ (routedBilinear W_OV H).mulVec (x k))) = 0 := by
  rw [attnBilinear_three_term_expansion A W_OV H hH x i, sub_self]

/-- **Multi-Head Attention→Bilinear-MLP Cross-Token Expansion.** -/
theorem multiHead_attnBilinear_expansion {H_heads : Type*} [Fintype H_heads]
    (A : H_heads → Matrix N N ℝ) (W_OV : H_heads → Matrix d d ℝ) (H : Matrix d d ℝ)
    (hH : H.IsSymm) (x : N → (d → ℝ)) (i : N) :
    let z := x i + ∑ h : H_heads, attnOut (A h) (W_OV h) x i
    z ⬝ᵥ H.mulVec z =
      (x i ⬝ᵥ H.mulVec (x i)) +
        2 * (∑ h : H_heads, ∑ j : N, A h i j * (x i ⬝ᵥ H.mulVec ((W_OV h).mulVec (x j)))) +
        ∑ h₁ : H_heads, ∑ h₂ : H_heads, ∑ j : N, ∑ k : N,
          A h₁ i j * A h₂ i k *
            (x j ⬝ᵥ (crossHeadBilinear (W_OV h₁) (W_OV h₂) H).mulVec (x k)) := by
  intro z; dsimp only [z]
  rw [symm_quad_add hH]
  have hcross :
      x i ⬝ᵥ H.mulVec (∑ h : H_heads, attnOut (A h) (W_OV h) x i) =
        ∑ h : H_heads, ∑ j : N, A h i j * (x i ⬝ᵥ H.mulVec ((W_OV h).mulVec (x j))) := by
    rw [mulVec_finset_sum, dotProduct_sum]
    exact Finset.sum_congr rfl fun h _ => dotProduct_mulVec_attnOut (A h) (W_OV h) H x i (x i)
  have hquad :
      (∑ h : H_heads, attnOut (A h) (W_OV h) x i) ⬝ᵥ
          H.mulVec (∑ h : H_heads, attnOut (A h) (W_OV h) x i) =
        ∑ h₁ : H_heads, ∑ h₂ : H_heads, ∑ j : N, ∑ k : N,
          A h₁ i j * A h₂ i k *
            (x j ⬝ᵥ (crossHeadBilinear (W_OV h₁) (W_OV h₂) H).mulVec (x k)) := by
    rw [mulVec_finset_sum, sum_dotProduct]
    refine Finset.sum_congr rfl fun h₁ _ => ?_
    rw [dotProduct_sum]
    exact Finset.sum_congr rfl fun h₂ _ =>
      attnOut_cross_dotProduct (A h₁) (A h₂) (W_OV h₁) (W_OV h₂) H x i
  rw [hcross, hquad]

/-- **Bridge to Bias-Free Unit-Sum GLU Even Part:**
For every `UnitSumGate ψ` (`SwiGLU`, `GeGLU`, `ReGLU`), the antipodal even readout after attention
obeys the exact 3-term cross-token expansion governed by `bilinearMatrix Wg Wu Wd v`. -/
theorem attn_glu_even_three_term_expansion {m n p : ℕ} {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (Wg Wu : Matrix (Fin m) (Fin n) ℝ) (Wd : Matrix (Fin p) (Fin m) ℝ) (v : Fin p → ℝ)
    (A : Matrix N N ℝ) (W_OV : Matrix (Fin n) (Fin n) ℝ)
    (x : N → (Fin n → ℝ)) (i : N) :
    let z := attnResidualOut A W_OV x i
    let Hv := bilinearMatrix Wg Wu Wd v
    v ⬝ᵥ (gluMatrix ψ Wg Wu Wd z + gluMatrix ψ Wg Wu Wd (-z)) =
      (x i ⬝ᵥ Hv.mulVec (x i)) +
        2 * (∑ j : N, A i j * (x i ⬝ᵥ Hv.mulVec (W_OV.mulVec (x j)))) +
        ∑ j : N, ∑ k : N, A i j * A i k * (x j ⬝ᵥ (routedBilinear W_OV Hv).mulVec (x k)) := by
  intro z Hv
  rw [dotProduct_gluMatrix_even_eq_bilinearMatrix hψ Wg Wu Wd v z]
  exact attnBilinear_three_term_expansion A W_OV Hv (bilinearMatrix_isSymm Wg Wu Wd v) x i

end CrossTokenExpansion

section SingleLayerGaugeBoundsFirewall

variable {N d dv : Type*} [Fintype N] [Fintype d] [Fintype dv]

omit [Fintype d] in
theorem factoredOV_gl_gauge_invariant [DecidableEq dv]
    (W_O : Matrix d dv ℝ) (W_V : Matrix dv d ℝ)
    (G Ginv : Matrix dv dv ℝ) (hG : Ginv * G = 1) :
    (W_O * Ginv) * (G * W_V) = W_O * W_V := by
  rw [Matrix.mul_assoc, ← Matrix.mul_assoc Ginv G W_V, hG, Matrix.one_mul]

omit [Fintype d] in
theorem factoredOV_eq_ovCircuit_transpose (W_O : Matrix d dv ℝ) (W_V : Matrix dv d ℝ) :
    W_O * W_V = (ovCircuit W_Vᵀ W_Oᵀ)ᵀ := by
  unfold ovCircuit
  rw [Matrix.transpose_mul, Matrix.transpose_transpose, Matrix.transpose_transpose]

/-- **Exact `GL(d_v)` Gauge Invariance of `routedBilinear` & `attnBilinearReadout`.** -/
theorem routedBilinear_gl_dv_gauge_invariant [DecidableEq dv]
    (A : Matrix N N ℝ) (W_O : Matrix d dv ℝ) (W_V : Matrix dv d ℝ)
    (G Ginv : Matrix dv dv ℝ) (hG : Ginv * G = 1)
    (H : Matrix d d ℝ) (x : N → (d → ℝ)) (i : N) :
    routedBilinear ((W_O * Ginv) * (G * W_V)) H = routedBilinear (W_O * W_V) H ∧
      attnBilinearReadout A ((W_O * Ginv) * (G * W_V)) H x i =
        attnBilinearReadout A (W_O * W_V) H x i := by
  rw [factoredOV_gl_gauge_invariant W_O W_V G Ginv hG]; exact ⟨rfl, rfl⟩

/-- **Exact SwiGLU Hidden-Neuron Gauge Invariance of `bilinearMatrix` & `routedBilinear`.** -/
theorem routedBilinear_swiglu_gauge_invariant {m n p : ℕ}
    (Wg Wu : Matrix (Fin m) (Fin n) ℝ) (Wd : Matrix (Fin p) (Fin m) ℝ)
    (α : Fin m → ℝ) (hα : ∀ j : Fin m, α j ≠ 0) (v : Fin p → ℝ)
    (A : Matrix N N ℝ) (W_OV : Matrix (Fin n) (Fin n) ℝ)
    (x : N → (Fin n → ℝ)) (i : N) :
    let Wu' : Matrix (Fin m) (Fin n) ℝ := Matrix.of fun j c => α j * Wu j c
    let Wd' : Matrix (Fin p) (Fin m) ℝ := Matrix.of fun r j => (α j)⁻¹ * Wd r j
    bilinearMatrix Wg Wu' Wd' v = bilinearMatrix Wg Wu Wd v ∧
      routedBilinear W_OV (bilinearMatrix Wg Wu' Wd' v) =
        routedBilinear W_OV (bilinearMatrix Wg Wu Wd v) ∧
      attnBilinearReadout A W_OV (bilinearMatrix Wg Wu' Wd' v) x i =
        attnBilinearReadout A W_OV (bilinearMatrix Wg Wu Wd v) x i := by
  intro Wu' Wd'
  have hP : bilinearMatrix Wg Wu' Wd' v = bilinearMatrix Wg Wu Wd v := by
    ext a b
    simp only [bilinearMatrix, Matrix.of_apply, Wu', Wd']
    congr 1
    refine Finset.sum_congr rfl fun j _ => ?_
    have hpull : (∑ r : Fin p, v r * ((α j)⁻¹ * Wd r j)) = (α j)⁻¹ * ∑ r : Fin p, v r * Wd r j := by
      rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun r _ => by ring
    rw [hpull]
    have hcancel := inv_mul_cancel₀ (hα j)
    linear_combination (∑ r : Fin p, v r * Wd r j) * (Wg j a * Wu j b + Wu j a * Wg j b) * hcancel
  rw [hP]; exact ⟨rfl, rfl, rfl⟩

/-- Exact operator-norm bilinear bound for `M_v = W_OVᵀ H W_OV`. -/
theorem routedBilinear_bilinear_op_bound (W_OV H : Matrix d d ℝ) {L_OV L_H : ℝ}
    (hLH_nn : 0 ≤ L_H)
    (hOV : ∀ u : d → ℝ, ‖WithLp.toLp 2 (W_OV.mulVec u)‖ ≤ L_OV * ‖WithLp.toLp 2 u‖)
    (hH_op : ∀ u : d → ℝ, ‖WithLp.toLp 2 (H.mulVec u)‖ ≤ L_H * ‖WithLp.toLp 2 u‖)
    (u v : d → ℝ) :
    |u ⬝ᵥ (routedBilinear W_OV H).mulVec v| ≤
      L_OV ^ 2 * L_H * ‖WithLp.toLp 2 u‖ * ‖WithLp.toLp 2 v‖ := by
  rw [← dotProduct_routedBilinear_eq]
  have hinner : (W_OV.mulVec u) ⬝ᵥ H.mulVec (W_OV.mulVec v) =
      inner ℝ (WithLp.toLp 2 (W_OV.mulVec u)) (WithLp.toLp 2 (H.mulVec (W_OV.mulVec v))) := by
    rw [EuclideanSpace.inner_eq_star_dotProduct, dotProduct_comm]; simp [star_trivial]
  rw [hinner]
  have hcs := abs_real_inner_le_norm (WithLp.toLp 2 (W_OV.mulVec u))
    (WithLp.toLp 2 (H.mulVec (W_OV.mulVec v)))
  have h2 := (hH_op (W_OV.mulVec v)).trans (mul_le_mul_of_nonneg_left (hOV v) hLH_nn)
  have hprod := mul_le_mul (hOV u) h2 (norm_nonneg _) ((norm_nonneg _).trans (hOV u))
  linarith

/-- Frobenius spectral bound for `M_v = W_OVᵀ H W_OV`. -/
theorem routedBilinear_frobenius_bound (W_OV H : Matrix d d ℝ) :
    frobNorm (routedBilinear W_OV H) ≤ frobNorm W_OV ^ 2 * frobNorm H := by
  unfold frobNorm routedBilinear
  have h1 := frobNormSq_mul_le (W_OVᵀ * H) W_OV
  have h2 := mul_le_mul_of_nonneg_right (frobNormSq_mul_le W_OVᵀ H) (frobNormSq_nonneg W_OV)
  rw [frobNormSq_transpose] at h2
  have hsq : frobNormSq (W_OVᵀ * H * W_OV) ≤ frobNormSq W_OV ^ 2 * frobNormSq H := by linarith
  calc Real.sqrt (frobNormSq (W_OVᵀ * H * W_OV))
      ≤ Real.sqrt (frobNormSq W_OV ^ 2 * frobNormSq H) := Real.sqrt_le_sqrt hsq
    _ = Real.sqrt (frobNormSq W_OV) ^ 2 * Real.sqrt (frobNormSq H) := by
        rw [Real.sqrt_mul (sq_nonneg _), Real.sqrt_sq (frobNormSq_nonneg W_OV),
          Real.sq_sqrt (frobNormSq_nonneg W_OV)]

/-- **Head-Routing Firewall (`range(W_OV) ⊆ ker(H)`):**
Whenever `H * W_OV = 0` for symmetric `H`, `routedBilinear W_OV H = 0`, all residual–attention
cross-couplings vanish, and `attnBilinearReadout A W_OV H x i = x i ⬝ᵥ H *ᵥ x i`. -/
theorem head_routing_firewall_of_range_in_ker (W_OV H : Matrix d d ℝ)
    (hH : H.IsSymm) (hker : H * W_OV = 0) :
    routedBilinear W_OV H = 0 ∧
      (∀ (u w : d → ℝ), u ⬝ᵥ H.mulVec (W_OV.mulVec w) = 0) ∧
      (∀ (A : Matrix N N ℝ) (x : N → (d → ℝ)) (i : N),
        attnBilinearReadout A W_OV H x i = x i ⬝ᵥ H.mulVec (x i)) := by
  have hM : routedBilinear W_OV H = 0 := by
    unfold routedBilinear; rw [Matrix.mul_assoc, hker, Matrix.mul_zero]
  refine ⟨hM, fun u w => by rw [Matrix.mulVec_mulVec, hker, Matrix.zero_mulVec, dotProduct_zero],
    fun A x i => ?_⟩
  rw [attnBilinear_three_term_expansion A W_OV H hH x i, hM]
  simp [Matrix.mulVec_mulVec, hker]

theorem cross_coupling_zero_iff_range_in_ker [DecidableEq d] (W_OV H : Matrix d d ℝ) :
    (∀ (u w : d → ℝ), u ⬝ᵥ H.mulVec (W_OV.mulVec w) = 0) ↔ H * W_OV = 0 := by
  constructor
  · intro hall
    ext r c
    have h := hall (Pi.single r (1 : ℝ)) (Pi.single c (1 : ℝ))
    rw [Matrix.mulVec_mulVec] at h
    simpa [dotProduct, Matrix.mulVec, Pi.single_apply] using h
  · intro hker u w
    rw [Matrix.mulVec_mulVec, hker, Matrix.zero_mulVec, dotProduct_zero]

theorem psd_symm_quad_eq_zero_imp_mulVec_eq_zero {H : Matrix d d ℝ}
    (hH : H.IsSymm) (hpsd : ∀ u : d → ℝ, 0 ≤ u ⬝ᵥ H.mulVec u)
    {w : d → ℝ} (hw : w ⬝ᵥ H.mulVec w = 0) :
    H.mulVec w = 0 := by
  let u : d → ℝ := H.mulVec w
  set a : ℝ := u ⬝ᵥ u
  set b : ℝ := u ⬝ᵥ H.mulVec u
  have ha_nn : 0 ≤ a := Finset.sum_nonneg fun i _ => mul_self_nonneg (u i)
  have hb_nn : 0 ≤ b := hpsd u
  have hquad_nn : ∀ t : ℝ, 0 ≤ 2 * t * a + t ^ 2 * b := fun t => by
    have h := hpsd (w + t • u)
    rw [symm_quad_add hH, hw, zero_add] at h
    simp only [Matrix.mulVec_smul, dotProduct_smul, smul_dotProduct, smul_eq_mul,
      symm_dotProduct_mulVec_comm hH w u] at h
    have huw : u ⬝ᵥ H.mulVec w = a := rfl
    linarith
  have hspec := hquad_nn (-a / (b + 1))
  have halg : 2 * (-a / (b + 1)) * a + (-a / (b + 1)) ^ 2 * b =
      -(a ^ 2 * (b + 2)) / (b + 1) ^ 2 := by
    field_simp [(by linarith : (0 : ℝ) < b + 1).ne']; ring
  rw [halg, div_nonneg_iff] at hspec
  have hnum : 0 ≤ -(a ^ 2 * (b + 2)) := by
    rcases hspec with ⟨h1, _⟩ | ⟨_, h2⟩
    · exact h1
    · nlinarith [sq_pos_of_pos (by linarith : (0 : ℝ) < b + 1)]
  have hsum_zero : ∑ i : d, (u i) ^ 2 = 0 := by
    simpa only [a, dotProduct, sq] using (by nlinarith : a = 0)
  funext i
  exact sq_eq_zero_iff.mp
    ((Finset.sum_eq_zero_iff_of_nonneg fun j _ => sq_nonneg (u j)).mp hsum_zero i (Finset.mem_univ i))

/-- **Sharp PSD Head-Routing Firewall `iff`:**
For any symmetric PSD matrix `H`, `routedBilinear W_OV H = 0 ↔ H * W_OV = 0`. -/
theorem psd_routedBilinear_eq_zero_iff [DecidableEq d] (W_OV H : Matrix d d ℝ)
    (hH : H.IsSymm) (hpsd : ∀ u : d → ℝ, 0 ≤ u ⬝ᵥ H.mulVec u) :
    routedBilinear W_OV H = 0 ↔ H * W_OV = 0 := by
  constructor
  · intro hM
    ext r c
    have hq : (W_OV.mulVec (Pi.single c (1 : ℝ))) ⬝ᵥ
        H.mulVec (W_OV.mulVec (Pi.single c (1 : ℝ))) = 0 := by
      rw [dotProduct_routedBilinear_eq, hM, Matrix.zero_mulVec, dotProduct_zero]
    have hmv := psd_symm_quad_eq_zero_imp_mulVec_eq_zero hH hpsd hq
    rw [Matrix.mulVec_mulVec] at hmv
    simpa [Matrix.mulVec, dotProduct, Pi.single_apply] using congrFun hmv r
  · intro hker; unfold routedBilinear; rw [Matrix.mul_assoc, hker, Matrix.mul_zero]

end SingleLayerGaugeBoundsFirewall

section MobiusSynergyAndDobrushin

variable {N d : Type*} [Fintype N] [Fintype d]

/-- Perturb token at position `p` by additive vector `δ`, leaving all other positions unchanged. -/
def perturbTok [DecidableEq N] (x : N → (d → ℝ)) (p : N) (δ : d → ℝ) : N → (d → ℝ) :=
  fun m => if m = p then x m + δ else x m

/-- Exact 2-position Möbius synergy (mixed 2nd finite difference) of a sequence functional `f`. -/
def mobiusSynergy2 [DecidableEq N] (f : (N → (d → ℝ)) → ℝ)
    (x : N → (d → ℝ)) (j k : N) (δj δk : d → ℝ) : ℝ :=
  f (perturbTok (perturbTok x j δj) k δk) -
    f (perturbTok x j δj) -
    f (perturbTok x k δk) +
    f x

theorem attnResidualOut_perturbTok [DecidableEq N] (A : Matrix N N ℝ) (W_OV : Matrix d d ℝ)
    (x : N → (d → ℝ)) (i p : N) (δ : d → ℝ) :
    attnResidualOut A W_OV (perturbTok x p δ) i =
      attnResidualOut A W_OV x i +
        ((if i = p then δ else 0) + A i p • (W_OV.mulVec δ)) := by
  funext c
  unfold attnResidualOut attnOut perturbTok
  simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul, Finset.sum_apply]
  have hsum :
      (∑ j : N, A i j * (W_OV.mulVec (if j = p then x j + δ else x j)) c) =
        (∑ j : N, A i j * (W_OV.mulVec (x j)) c) + A i p * (W_OV.mulVec δ) c := by
    rw [← Finset.add_sum_erase _ _ (Finset.mem_univ p),
      ← Finset.add_sum_erase _ (fun j => A i j * (W_OV.mulVec (x j)) c) (Finset.mem_univ p)]
    simp only [↓reduceIte, Matrix.mulVec_add, Pi.add_apply]
    have hrest :
        ∑ j ∈ Finset.univ.erase p,
            A i j * (W_OV.mulVec (if j = p then x j + δ else x j)) c =
          ∑ j ∈ Finset.univ.erase p, A i j * (W_OV.mulVec (x j)) c :=
      Finset.sum_congr rfl fun j hj => by simp [(Finset.mem_erase.mp hj).1]
    rw [hrest]; ring
  rw [hsum]; split_ifs <;> simp <;> ring

theorem symm_quad_mobius_diff {H : Matrix d d ℝ} (hH : H.IsSymm) (z u v : d → ℝ) :
    ((z + u + v) ⬝ᵥ H.mulVec (z + u + v)) -
      ((z + u) ⬝ᵥ H.mulVec (z + u)) -
      ((z + v) ⬝ᵥ H.mulVec (z + v)) +
      (z ⬝ᵥ H.mulVec z) = 2 * (u ⬝ᵥ H.mulVec v) := by
  rw [symm_quad_add hH (z + u) v, symm_quad_add hH z u, symm_quad_add hH z v, add_dotProduct]
  ring

/-- **Exact Cross-Position 2-Token Möbius Synergy (`Attention→Bilinear-MLP`):**
For distinct context positions `j ≠ i, k ≠ i`, `Δ_{j,k} = 2 A_{ij} A_{ik} (δ_jᵀ (W_OVᵀ H W_OV) δ_k)`. -/
theorem attnBilinear_mobiusSynergy2_exact [DecidableEq N]
    (A : Matrix N N ℝ) (W_OV H : Matrix d d ℝ) (hH : H.IsSymm)
    (x : N → (d → ℝ)) {i j k : N} (hji : j ≠ i) (hki : k ≠ i)
    (δj δk : d → ℝ) :
    mobiusSynergy2 (fun seq => attnBilinearReadout A W_OV H seq i) x j k δj δk =
      2 * A i j * A i k * (δj ⬝ᵥ (routedBilinear W_OV H).mulVec δk) := by
  dsimp only [mobiusSynergy2, attnBilinearReadout]
  have h1 := attnResidualOut_perturbTok A W_OV x i j δj
  have h2 := attnResidualOut_perturbTok A W_OV x i k δk
  have h12 := attnResidualOut_perturbTok A W_OV (perturbTok x j δj) i k δk
  rw [h1] at h12
  simp only [Ne.symm hji, Ne.symm hki, ↓reduceIte, zero_add] at h1 h2 h12
  rw [h12, h1, h2, symm_quad_mobius_diff hH,
    smul_dotProduct, Matrix.mulVec_smul, dotProduct_smul, smul_eq_mul, smul_eq_mul,
    dotProduct_routedBilinear_eq]
  ring

/-- Query-to-context 2-position Möbius synergy (`j = i, k ≠ i`). -/
theorem attnBilinear_mobiusSynergy2_with_query [DecidableEq N]
    (A : Matrix N N ℝ) (W_OV H : Matrix d d ℝ) (hH : H.IsSymm)
    (x : N → (d → ℝ)) {i k : N} (hki : k ≠ i) (δi δk : d → ℝ) :
    mobiusSynergy2 (fun seq => attnBilinearReadout A W_OV H seq i) x i k δi δk =
      2 * A i k * (δi ⬝ᵥ ((H * W_OV + A i i • routedBilinear W_OV H).mulVec δk)) := by
  dsimp only [mobiusSynergy2, attnBilinearReadout]
  have h1 := attnResidualOut_perturbTok A W_OV x i i δi
  have h2 := attnResidualOut_perturbTok A W_OV x i k δk
  have h12 := attnResidualOut_perturbTok A W_OV (perturbTok x i δi) i k δk
  rw [h1] at h12
  simp only [↓reduceIte, Ne.symm hki, zero_add] at h1 h2 h12
  rw [h12, h1, h2, symm_quad_mobius_diff hH,
    Matrix.add_mulVec, Matrix.smul_mulVec, dotProduct_add, dotProduct_smul, smul_eq_mul,
    Matrix.mulVec_smul, dotProduct_smul, smul_eq_mul, add_dotProduct,
    smul_dotProduct, smul_eq_mul, ← Matrix.mulVec_mulVec, dotProduct_routedBilinear_eq]
  ring

/-- Pure linear attention has identically zero 2-token Möbius synergy. -/
theorem linear_attention_mobiusSynergy2_zero [DecidableEq N]
    (A : Matrix N N ℝ) (W_OV : Matrix d d ℝ) (v : d → ℝ)
    (x : N → (d → ℝ)) (i j k : N) (δj δk : d → ℝ) :
    mobiusSynergy2 (fun seq => v ⬝ᵥ attnResidualOut A W_OV seq i) x j k δj δk = 0 := by
  dsimp only [mobiusSynergy2]
  have h1 := attnResidualOut_perturbTok A W_OV x i j δj
  have h2 := attnResidualOut_perturbTok A W_OV x i k δk
  have h12 := attnResidualOut_perturbTok A W_OV (perturbTok x j δj) i k δk
  rw [h1] at h12
  rw [h12, h1, h2]; simp only [dotProduct_add]; ring

omit [Fintype N] [Fintype d] in
/-- Any nonlinear positionwise MLP has identically zero cross-token 2-position Möbius synergy. -/
theorem single_token_mlp_mobiusSynergy2_zero [DecidableEq N]
    (g : (d → ℝ) → ℝ) (x : N → (d → ℝ)) {i j k : N} (hne : j ≠ i ∨ k ≠ i)
    (δj δk : d → ℝ) :
    mobiusSynergy2 (fun seq => g (seq i)) x j k δj δk = 0 := by
  unfold mobiusSynergy2 perturbTok
  rcases hne with hji | hki
  · by_cases hik : i = k
    · subst hik; simp [hji.symm]
    · simp [hji.symm, hik]
  · simp [hki.symm]

/-- **Strict Expressivity Separation Witness (`Attention→SwiGLU` vs. Pure Attention / Pure MLP):**
For every `n ≥ 1` and `T ≥ 3`, there exists a 1-neuron SwiGLU bilinear matrix and row-stochastic
attention achieving strictly positive 2-token Möbius synergy `1 / 2`. -/
theorem attnBilinear_nonzero_mobiusSynergy2_witness {n T : ℕ} (hn : 0 < n) (hT : 3 ≤ T) :
    ∃ (Wg Wu : Matrix (Fin 1) (Fin n) ℝ) (Wd : Matrix (Fin n) (Fin 1) ℝ) (v : Fin n → ℝ)
      (A : Matrix (Fin T) (Fin T) ℝ) (x : Fin T → (Fin n → ℝ)) (δ₁ δ₂ : Fin n → ℝ),
      IsRowStochastic A ∧
      mobiusSynergy2
        (fun seq => attnBilinearReadout A (1 : Matrix (Fin n) (Fin n) ℝ)
          (bilinearMatrix Wg Wu Wd v) seq ⟨0, by omega⟩)
        x ⟨1, by omega⟩ ⟨2, by omega⟩ δ₁ δ₂ = 1 / 2 := by
  let e0 : Fin n → ℝ := Pi.single ⟨0, hn⟩ (1 : ℝ)
  let Wg : Matrix (Fin 1) (Fin n) ℝ := fun _ c => if c.1 = 0 then (1 : ℝ) else 0
  let Wu : Matrix (Fin 1) (Fin n) ℝ := fun _ c => if c.1 = 0 then (1 : ℝ) else 0
  let Wd : Matrix (Fin n) (Fin 1) ℝ := fun r _ => if r.1 = 0 then (1 : ℝ) else 0
  let A : Matrix (Fin T) (Fin T) ℝ := fun _ j =>
    if j.1 = 1 then (1 / 2 : ℝ) else if j.1 = 2 then (1 / 2 : ℝ) else 0
  have hstoch : IsRowStochastic A := by
    refine ⟨fun r c => by dsimp only [A]; split_ifs <;> norm_num, fun r => ?_⟩
    have h12 : (⟨1, by omega⟩ : Fin T) ≠ ⟨2, by omega⟩ := by simp [Fin.ext_iff]
    rw [← Finset.add_sum_erase _ _ (Finset.mem_univ (⟨1, by omega⟩ : Fin T)),
      ← Finset.add_sum_erase _ _
        (Finset.mem_erase.mpr ⟨h12.symm, Finset.mem_univ (⟨2, by omega⟩ : Fin T)⟩)]
    have hzero : ∑ c ∈ (Finset.univ.erase (⟨1, by omega⟩ : Fin T)).erase ⟨2, by omega⟩, A r c = 0 :=
      Finset.sum_eq_zero fun c hc => by
        have hc2 : c.1 ≠ 2 := fun h => (Finset.mem_erase.mp hc).1 (Fin.ext h)
        have hc1 : c.1 ≠ 1 := fun h => (Finset.mem_erase.mp (Finset.mem_erase.mp hc).2).1 (Fin.ext h)
        simp [A, hc1, hc2]
    rw [hzero, add_zero]; simp [A]; norm_num
  refine ⟨Wg, Wu, Wd, e0, A, fun _ => 0, e0, e0, hstoch, ?_⟩
  rw [attnBilinear_mobiusSynergy2_exact A (1 : Matrix (Fin n) (Fin n) ℝ) (bilinearMatrix Wg Wu Wd e0)
    (bilinearMatrix_isSymm Wg Wu Wd e0) (fun _ => 0) (by simp [Fin.ext_iff]) (by simp [Fin.ext_iff]) e0 e0]
  have hM : routedBilinear (1 : Matrix (Fin n) (Fin n) ℝ) (bilinearMatrix Wg Wu Wd e0) =
      bilinearMatrix Wg Wu Wd e0 := by simp [routedBilinear]
  have hquad : e0 ⬝ᵥ (bilinearMatrix Wg Wu Wd e0).mulVec e0 = 1 := by
    have hdot : e0 ⬝ᵥ (bilinearMatrix Wg Wu Wd e0).mulVec e0 =
        bilinearMatrix Wg Wu Wd e0 ⟨0, hn⟩ ⟨0, hn⟩ := by
      simp [e0, dotProduct, Matrix.mulVec, Pi.single_apply]
    rw [hdot]
    simp only [bilinearMatrix, Matrix.of_apply, Finset.univ_unique, Fin.default_eq_zero,
      Finset.sum_singleton]
    have hwd : ∑ r : Fin n, e0 r * Wd r 0 = 1 := by
      rw [Finset.sum_eq_single (⟨0, hn⟩ : Fin n)]
      · simp [e0, Wd]
      · intro r _ hr; simp [e0, hr]
      · intro hnot; exact (hnot (Finset.mem_univ _)).elim
    rw [hwd]; simp [Wg, Wu]; norm_num
  rw [hM, hquad]; simp [A]

theorem toLp_attnOut_eq_matApply (A : Matrix N N ℝ) (W_OV : Matrix d d ℝ) (x : N → (d → ℝ)) :
    (fun p : N => WithLp.toLp 2 (attnOut A W_OV x p)) =
      matApply A (fun m : N => WithLp.toLp 2 (W_OV.mulVec (x m))) := by
  funext p; ext c
  simp only [attnOut, matApply]
  rw [WithLp.ofLp_sum]
  simp [Finset.sum_apply, WithLp.ofLp_smul]

theorem vecDiam_mulVec_le [Nonempty N] (W_OV : Matrix d d ℝ) {L_OV : ℝ} (hLOV_nn : 0 ≤ L_OV)
    (hOV : ∀ u : d → ℝ, ‖WithLp.toLp 2 (W_OV.mulVec u)‖ ≤ L_OV * ‖WithLp.toLp 2 u‖)
    (x : N → (d → ℝ)) :
    vecDiam (fun m : N => WithLp.toLp 2 (W_OV.mulVec (x m))) ≤
      L_OV * vecDiam (fun m : N => WithLp.toLp 2 (x m)) := by
  unfold vecDiam
  rw [Finset.sup'_le_iff]
  intro pq _
  have hsub : WithLp.toLp 2 (W_OV.mulVec (x pq.1)) - WithLp.toLp 2 (W_OV.mulVec (x pq.2)) =
      WithLp.toLp 2 (W_OV.mulVec (x pq.1 - x pq.2)) := by ext c; simp [Matrix.mulVec_sub]
  have hsub_x : WithLp.toLp 2 (x pq.1 - x pq.2) = WithLp.toLp 2 (x pq.1) - WithLp.toLp 2 (x pq.2) := by
    ext c; rfl
  dsimp only
  rw [hsub]
  refine (hOV (x pq.1 - x pq.2)).trans ?_
  rw [hsub_x]
  exact mul_le_mul_of_nonneg_left
    (Finset.le_sup' (fun ab : N × N => ‖WithLp.toLp 2 (x ab.1) - WithLp.toLp 2 (x ab.2)‖)
      (Finset.mem_univ pq)) hLOV_nn

theorem attnOut_diff_norm_le_dobrushin_hodge [Nonempty N]
    (β : ℝ) (hβ : 0 ≤ β) (Lmat : Matrix N N ℝ) (W_OV : Matrix d d ℝ)
    {L_OV : ℝ} (hLOV_nn : 0 ≤ L_OV)
    (hOV : ∀ u : d → ℝ, ‖WithLp.toLp 2 (W_OV.mulVec u)‖ ≤ L_OV * ‖WithLp.toLp 2 u‖)
    (x : N → (d → ℝ)) (p q : N) :
    let A := rowSoftmaxTemp β Lmat
    ‖WithLp.toLp 2 (attnOut A W_OV x p) - WithLp.toLp 2 (attnOut A W_OV x q)‖ ≤
      Real.tanh (β * hodgeOscillation Lmat / 4) * L_OV *
        vecDiam (fun m : N => WithLp.toLp 2 (x m)) := by
  intro A
  have hdiff_le_diam :
      ‖WithLp.toLp 2 (attnOut A W_OV x p) - WithLp.toLp 2 (attnOut A W_OV x q)‖ ≤
        vecDiam (fun m : N => WithLp.toLp 2 (attnOut A W_OV x m)) :=
    Finset.le_sup' (fun ab : N × N =>
      ‖WithLp.toLp 2 (attnOut A W_OV x ab.1) - WithLp.toLp 2 (attnOut A W_OV x ab.2)‖)
      (Finset.mem_univ (p, q))
  have hcontr :
      vecDiam (fun m : N => WithLp.toLp 2 (attnOut A W_OV x m)) ≤
        dobrushin A * vecDiam (fun m : N => WithLp.toLp 2 (W_OV.mulVec (x m))) := by
    rw [toLp_attnOut_eq_matApply]
    exact dobrushin_diam_contraction (rowSoftmaxTemp_isRowStochastic β Lmat) _
  have hdob_le : dobrushin A ≤ Real.tanh (β * hodgeOscillation Lmat / 4) := by
    rw [dobrushin_eq_dobrushinCoeff]
    exact (dobrushin_rowSoftmaxTemp_le_tanh_hodge β hβ Lmat).1
  have hstep := mul_le_mul hdob_le (vecDiam_mulVec_le W_OV hLOV_nn hOV x)
    (vecDiam_nonneg _) ((dobrushin_nonneg A).trans hdob_le)
  linarith [hdiff_le_diam.trans hcontr]

theorem attnOut_norm_le_of_isRowStochastic {A : Matrix N N ℝ} (hA : IsRowStochastic A)
    (W_OV : Matrix d d ℝ) {L_OV R_X : ℝ} (hLOV_nn : 0 ≤ L_OV)
    (hOV : ∀ u : d → ℝ, ‖WithLp.toLp 2 (W_OV.mulVec u)‖ ≤ L_OV * ‖WithLp.toLp 2 u‖)
    (x : N → (d → ℝ)) (hx : ∀ m : N, ‖WithLp.toLp 2 (x m)‖ ≤ R_X) (p : N) :
    ‖WithLp.toLp 2 (attnOut A W_OV x p)‖ ≤ L_OV * R_X := by
  have hsum_eq :
      WithLp.toLp 2 (attnOut A W_OV x p) =
        ∑ m : N, A p m • WithLp.toLp 2 (W_OV.mulVec (x m)) := by
    ext c; simp only [attnOut]; rw [WithLp.ofLp_sum]; simp [Finset.sum_apply, WithLp.ofLp_smul]
  rw [hsum_eq]
  calc ‖∑ m : N, A p m • WithLp.toLp 2 (W_OV.mulVec (x m))‖
      ≤ ∑ m : N, ‖A p m • WithLp.toLp 2 (W_OV.mulVec (x m))‖ := norm_sum_le _ _
    _ ≤ ∑ m : N, A p m * (L_OV * R_X) := Finset.sum_le_sum fun m _ => by
        rw [norm_smul, Real.norm_eq_abs, abs_of_nonneg (hA.1 p m)]
        exact mul_le_mul_of_nonneg_left
          ((hOV (x m)).trans (mul_le_mul_of_nonneg_left (hx m) hLOV_nn)) (hA.1 p m)
    _ = L_OV * R_X := by rw [← Finset.sum_mul, hA.2 p, one_mul]

/-- **Dobrushin–Hodge Decay of Query-to-Query Attention→Bilinear-MLP Routing Variance.** -/
theorem pureRoutedBilinear_query_variance_dobrushin_hodge_decay [Nonempty N]
    (β : ℝ) (hβ : 0 ≤ β) (Lmat : Matrix N N ℝ) (W_OV H : Matrix d d ℝ)
    (hH : H.IsSymm) (L_OV L_H R_X : ℝ)
    (hLOV_nn : 0 ≤ L_OV) (hLH_nn : 0 ≤ L_H)
    (hOV : ∀ u : d → ℝ, ‖WithLp.toLp 2 (W_OV.mulVec u)‖ ≤ L_OV * ‖WithLp.toLp 2 u‖)
    (hH_op : ∀ u : d → ℝ, ‖WithLp.toLp 2 (H.mulVec u)‖ ≤ L_H * ‖WithLp.toLp 2 u‖)
    (x : N → (d → ℝ)) (hx : ∀ m : N, ‖WithLp.toLp 2 (x m)‖ ≤ R_X) (p q : N) :
    let A := rowSoftmaxTemp β Lmat
    let u_p := attnOut A W_OV x p
    let u_q := attnOut A W_OV x q
    |u_p ⬝ᵥ H.mulVec u_p - u_q ⬝ᵥ H.mulVec u_q| ≤
      2 * L_H * L_OV ^ 2 * R_X *
        vecDiam (fun m : N => WithLp.toLp 2 (x m)) *
        Real.tanh (β * hodgeOscillation Lmat / 4) := by
  intro A u_p u_q
  have hRX_nn : 0 ≤ R_X := (norm_nonneg _).trans (hx p)
  have hstoch : IsRowStochastic A := rowSoftmaxTemp_isRowStochastic β Lmat
  have hdiff_id : u_p ⬝ᵥ H.mulVec u_p - u_q ⬝ᵥ H.mulVec u_q =
      inner ℝ (WithLp.toLp 2 (u_p + u_q)) (WithLp.toLp 2 (H.mulVec (u_p - u_q))) := by
    rw [EuclideanSpace.inner_eq_star_dotProduct]
    simp only [star_trivial]
    rw [dotProduct_comm (H.mulVec (u_p - u_q)) (u_p + u_q),
      Matrix.mulVec_sub, add_dotProduct, dotProduct_sub, dotProduct_sub,
      symm_dotProduct_mulVec_comm hH u_q u_p]
    ring
  rw [hdiff_id]
  have hadd_norm : ‖WithLp.toLp 2 (u_p + u_q)‖ ≤ 2 * (L_OV * R_X) := by
    have h1 : WithLp.toLp 2 (u_p + u_q) = WithLp.toLp 2 u_p + WithLp.toLp 2 u_q := by ext c; rfl
    rw [h1]
    linarith [norm_add_le (WithLp.toLp 2 u_p) (WithLp.toLp 2 u_q),
      attnOut_norm_le_of_isRowStochastic hstoch W_OV hLOV_nn hOV x hx p,
      attnOut_norm_le_of_isRowStochastic hstoch W_OV hLOV_nn hOV x hx q]
  have hsub_norm :
      ‖WithLp.toLp 2 (H.mulVec (u_p - u_q))‖ ≤
        L_H * (Real.tanh (β * hodgeOscillation Lmat / 4) * L_OV *
          vecDiam (fun m : N => WithLp.toLp 2 (x m))) := by
    have h1 : WithLp.toLp 2 (u_p - u_q) = WithLp.toLp 2 u_p - WithLp.toLp 2 u_q := by ext c; rfl
    refine (hH_op (u_p - u_q)).trans ?_
    rw [h1]
    exact mul_le_mul_of_nonneg_left
      (attnOut_diff_norm_le_dobrushin_hodge β hβ Lmat W_OV hLOV_nn hOV x p q) hLH_nn
  have hprod := mul_le_mul hadd_norm hsub_norm (norm_nonneg _) (by positivity)
  linarith [abs_real_inner_le_norm (WithLp.toLp 2 (u_p + u_q))
    (WithLp.toLp 2 (H.mulVec (u_p - u_q)))]

/-- Hodge-flat rank-1 routing collapse: when `Ω(Lmat) = 0`, pure routed bilinear readout is
constant across all queries `p, q : N`. -/
theorem pureRoutedBilinear_constant_of_hodge_flat [Nonempty N]
    (β : ℝ) (hβ : 0 ≤ β) (Lmat : Matrix N N ℝ) (hflat : hodgeOscillation Lmat = 0)
    (W_OV H : Matrix d d ℝ) (x : N → (d → ℝ)) (p q : N) :
    let A := rowSoftmaxTemp β Lmat
    let u_p := attnOut A W_OV x p
    let u_q := attnOut A W_OV x q
    u_p ⬝ᵥ H.mulVec u_p = u_q ⬝ᵥ H.mulVec u_q := by
  intro A u_p u_q
  have hdob0 : dobrushin A = 0 := by
    refine le_antisymm ?_ (dobrushin_nonneg A)
    rw [dobrushin_eq_dobrushinCoeff]
    simpa [hflat] using (dobrushin_rowSoftmaxTemp_le_tanh_hodge β hβ Lmat).1
  have hrows : ∀ j : N, A p j = A q j := (dobrushin_eq_zero_iff A).mp hdob0 p q
  have hu_eq : u_p = u_q := Finset.sum_congr rfl fun j _ => by rw [hrows j]
  rw [hu_eq]

end MobiusSynergyAndDobrushin

end AttentionToBilinearMLPRouting

/-! ## Section 7: Multi-Layer Attention-to-Bilinear-MLP Composition & Residual Kraus Firewall -/

section MultiLayerAttentionBilinearComposition

/-! ### 7.1 Arbitrary-Depth `2^L × 2^L` Virtual-Path Pullback Bilinear Expansion -/

section VirtualPathBilinearExpansion

variable {d : Type*} [Fintype d] [DecidableEq d]

/-- Pulled-back virtual-path bilinear operator coupling active layer subsets `S₁` and `S₂`:
`pathBilinear OV S₁ S₂ H = pathOV OV S₁ * H * (pathOV OV S₂)ᵀ`. -/
def pathBilinear {L : ℕ} (OV : Fin L → Matrix d d ℝ) (S₁ S₂ : Finset (Fin L))
    (H : Matrix d d ℝ) : Matrix d d ℝ :=
  crossHeadBilinear (pathOV OV S₁)ᵀ (pathOV OV S₂)ᵀ H

theorem pathBilinear_eq_mul {L : ℕ} (OV : Fin L → Matrix d d ℝ) (S₁ S₂ : Finset (Fin L))
    (H : Matrix d d ℝ) :
    pathBilinear OV S₁ S₂ H = pathOV OV S₁ * H * (pathOV OV S₂)ᵀ := by
  unfold pathBilinear crossHeadBilinear; rw [Matrix.transpose_transpose]

theorem pathBilinear_diag_eq_routedBilinear {L : ℕ} (OV : Fin L → Matrix d d ℝ)
    (S : Finset (Fin L)) (H : Matrix d d ℝ) :
    pathBilinear OV S S H = routedBilinear (pathOV OV S)ᵀ H := rfl

theorem pathBilinear_diag_isSymm {L : ℕ} (OV : Fin L → Matrix d d ℝ)
    (S : Finset (Fin L)) {H : Matrix d d ℝ} (hH : H.IsSymm) :
    (pathBilinear OV S S H).IsSymm :=
  routedBilinear_isSymm (pathOV OV S)ᵀ H hH

theorem pathBilinear_transpose {L : ℕ} (OV : Fin L → Matrix d d ℝ) (S₁ S₂ : Finset (Fin L))
    (H : Matrix d d ℝ) :
    (pathBilinear OV S₁ S₂ H)ᵀ = pathBilinear OV S₂ S₁ Hᵀ := by
  rw [pathBilinear_eq_mul, pathBilinear_eq_mul, Matrix.transpose_mul, Matrix.transpose_mul,
    Matrix.transpose_transpose, Matrix.mul_assoc]

theorem pathBilinear_empty_empty {L : ℕ} (OV : Fin L → Matrix d d ℝ) (H : Matrix d d ℝ) :
    pathBilinear OV ∅ ∅ H = H := by
  rw [pathBilinear_eq_mul, pathOV_empty, Matrix.one_mul, Matrix.transpose_one, Matrix.mul_one]

theorem stackBilinear_pair_count_eq_four_pow (L : ℕ) :
    (Finset.univ : Finset (Finset (Fin L) × Finset (Fin L))).card = 4 ^ L := by
  simp only [Finset.card_univ, Fintype.card_prod, Fintype.card_finset, Fintype.card_fin]
  rw [← mul_pow]; norm_num

variable {N : Type*} [Fintype N] [DecidableEq N]

/-- Output matrix of virtual path `S : Finset (Fin L)`: `pathAttn A S * X₀ * pathOV OV S`. -/
def pathOutput {L : ℕ} (A : Fin L → Matrix N N ℝ) (OV : Fin L → Matrix d d ℝ)
    (X₀ : Matrix N d ℝ) (S : Finset (Fin L)) : Matrix N d ℝ :=
  pathAttn A S * X₀ * pathOV OV S

/-- Cross-path bilinear contribution of virtual path pair `(S₁, S₂)` at query `i`. -/
def pathPairQuad {L : ℕ} (A : Fin L → Matrix N N ℝ) (OV : Fin L → Matrix d d ℝ)
    (H : Matrix d d ℝ) (X₀ : Matrix N d ℝ) (S₁ S₂ : Finset (Fin L)) (i : N) : ℝ :=
  (pathOutput A OV X₀ S₁ i) ⬝ᵥ (H.mulVec (pathOutput A OV X₀ S₂ i))

/-- Downstream bilinear quadratic readout at query `i` of a depth-`L` residual attention stack. -/
def stackBilinearReadout {L : ℕ} (A : Fin L → Matrix N N ℝ) (OV : Fin L → Matrix d d ℝ)
    (H : Matrix d d ℝ) (X₀ : Matrix N d ℝ) (i : N) : ℝ :=
  (stackOut A OV X₀ i) ⬝ᵥ (H.mulVec (stackOut A OV X₀ i))

theorem pathOutput_empty {L : ℕ} (A : Fin L → Matrix N N ℝ) (OV : Fin L → Matrix d d ℝ)
    (X₀ : Matrix N d ℝ) :
    pathOutput A OV X₀ ∅ = X₀ := by
  unfold pathOutput; rw [pathAttn_empty, pathOV_empty, Matrix.one_mul, Matrix.mul_one]

omit [DecidableEq N] [DecidableEq d] in
theorem mat_mul_row_eq_sum (P : Matrix N N ℝ) (X₀ : Matrix N d ℝ) (M : Matrix d d ℝ) (i : N) :
    (P * X₀ * M) i = ∑ j : N, P i j • (Mᵀ.mulVec (X₀ j)) := by
  funext c
  simp only [Matrix.mul_apply, Matrix.mulVec, dotProduct, Matrix.transpose_apply, Finset.sum_apply,
    Pi.smul_apply, smul_eq_mul]
  calc ∑ r : d, (∑ j : N, P i j * X₀ j r) * M r c
      = ∑ r : d, ∑ j : N, P i j * (M r c * X₀ j r) := by
          refine Finset.sum_congr rfl fun r _ => ?_
          rw [Finset.sum_mul]
          refine Finset.sum_congr rfl fun j _ => by ring
    _ = ∑ j : N, ∑ r : d, P i j * (M r c * X₀ j r) := Finset.sum_comm
    _ = ∑ j : N, P i j * ∑ r : d, M r c * X₀ j r :=
          Finset.sum_congr rfl fun j _ => (Finset.mul_sum _ _ _).symm

theorem pathOutput_row_eq_sum {L : ℕ} (A : Fin L → Matrix N N ℝ) (OV : Fin L → Matrix d d ℝ)
    (X₀ : Matrix N d ℝ) (S : Finset (Fin L)) (i : N) :
    pathOutput A OV X₀ S i = ∑ j : N, pathAttn A S i j • ((pathOV OV S)ᵀ.mulVec (X₀ j)) :=
  mat_mul_row_eq_sum (pathAttn A S) X₀ (pathOV OV S) i

theorem pathOutput_row_eq_attnOut {L : ℕ} (A : Fin L → Matrix N N ℝ) (OV : Fin L → Matrix d d ℝ)
    (X₀ : Matrix N d ℝ) (S : Finset (Fin L)) (i : N) :
    pathOutput A OV X₀ S i = attnOut (pathAttn A S) (pathOV OV S)ᵀ X₀ i :=
  pathOutput_row_eq_sum A OV X₀ S i

theorem pathPairQuad_eq_bilinear_sum {L : ℕ} (A : Fin L → Matrix N N ℝ) (OV : Fin L → Matrix d d ℝ)
    (H : Matrix d d ℝ) (X₀ : Matrix N d ℝ) (S₁ S₂ : Finset (Fin L)) (i : N) :
    pathPairQuad A OV H X₀ S₁ S₂ i =
      ∑ j : N, ∑ k : N,
        pathAttn A S₁ i j * pathAttn A S₂ i k *
          (X₀ j ⬝ᵥ (pathBilinear OV S₁ S₂ H).mulVec (X₀ k)) := by
  unfold pathPairQuad
  rw [pathOutput_row_eq_sum, pathOutput_row_eq_sum, mulVec_finset_sum, sum_dotProduct]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [dotProduct_sum]
  refine Finset.sum_congr rfl fun k _ => ?_
  rw [smul_dotProduct, Matrix.mulVec_smul, dotProduct_smul, smul_eq_mul, smul_eq_mul,
    dotProduct_crossHeadBilinear_eq]
  unfold pathBilinear; ring

theorem stackOut_row_eq_sum_pathOutput {L : ℕ} (A : Fin L → Matrix N N ℝ)
    (OV : Fin L → Matrix d d ℝ) (X₀ : Matrix N d ℝ) (i : N) :
    stackOut A OV X₀ i = ∑ S : Finset (Fin L), pathOutput A OV X₀ S i := by
  funext c; rw [transformer_L_layer_path_expansion, Matrix.sum_apply, Finset.sum_apply]; rfl

/-- **Arbitrary-Depth `2^L × 2^L` Virtual-Path Pullback Bilinear Expansion.** -/
theorem stackBilinear_two_pow_L_expansion {L : ℕ} (A : Fin L → Matrix N N ℝ)
    (OV : Fin L → Matrix d d ℝ) (H : Matrix d d ℝ) (X₀ : Matrix N d ℝ) (i : N) :
    stackBilinearReadout A OV H X₀ i =
      ∑ S₁ : Finset (Fin L), ∑ S₂ : Finset (Fin L),
        ∑ j : N, ∑ k : N,
          pathAttn A S₁ i j * pathAttn A S₂ i k *
            (X₀ j ⬝ᵥ (pathBilinear OV S₁ S₂ H).mulVec (X₀ k)) := by
  unfold stackBilinearReadout
  rw [stackOut_row_eq_sum_pathOutput, mulVec_finset_sum, sum_dotProduct]
  refine Finset.sum_congr rfl fun S₁ _ => ?_
  rw [dotProduct_sum]
  refine Finset.sum_congr rfl fun S₂ _ => ?_
  exact pathPairQuad_eq_bilinear_sum A OV H X₀ S₁ S₂ i

theorem stackBilinear_two_pow_L_residual_zero {L : ℕ} (A : Fin L → Matrix N N ℝ)
    (OV : Fin L → Matrix d d ℝ) (H : Matrix d d ℝ) (X₀ : Matrix N d ℝ) (i : N) :
    stackBilinearReadout A OV H X₀ i -
      ∑ S₁ : Finset (Fin L), ∑ S₂ : Finset (Fin L),
        ∑ j : N, ∑ k : N,
          pathAttn A S₁ i j * pathAttn A S₂ i k *
            (X₀ j ⬝ᵥ (pathBilinear OV S₁ S₂ H).mulVec (X₀ k)) = 0 := by
  rw [stackBilinear_two_pow_L_expansion, sub_self]

/-- Exact skip-vs-active multi-layer bilinear decomposition. -/
theorem stackBilinear_skip_vs_active_split {L : ℕ} (A : Fin L → Matrix N N ℝ)
    (OV : Fin L → Matrix d d ℝ) (H : Matrix d d ℝ) (hH : H.IsSymm)
    (X₀ : Matrix N d ℝ) (i : N) :
    stackBilinearReadout A OV H X₀ i =
      (X₀ i ⬝ᵥ H.mulVec (X₀ i)) +
        2 * (∑ S ∈ (Finset.univ : Finset (Finset (Fin L))).erase ∅,
          ∑ j : N, pathAttn A S i j * (X₀ i ⬝ᵥ H.mulVec ((pathOV OV S)ᵀ.mulVec (X₀ j)))) +
        ∑ S₁ ∈ (Finset.univ : Finset (Finset (Fin L))).erase ∅,
          ∑ S₂ ∈ (Finset.univ : Finset (Finset (Fin L))).erase ∅,
            ∑ j : N, ∑ k : N,
              pathAttn A S₁ i j * pathAttn A S₂ i k *
                (X₀ j ⬝ᵥ (pathBilinear OV S₁ S₂ H).mulVec (X₀ k)) := by
  have hsplit :
      stackOut A OV X₀ i =
        X₀ i + ∑ S ∈ (Finset.univ : Finset (Finset (Fin L))).erase ∅, pathOutput A OV X₀ S i := by
    funext c
    rw [transformer_L_layer_skip_split]
    simp only [Matrix.add_apply, Matrix.sum_apply, Pi.add_apply, Finset.sum_apply]; rfl
  unfold stackBilinearReadout
  rw [hsplit, symm_quad_add hH]
  have hcross :
      X₀ i ⬝ᵥ H.mulVec (∑ S ∈ (Finset.univ : Finset (Finset (Fin L))).erase ∅,
          pathOutput A OV X₀ S i) =
        ∑ S ∈ (Finset.univ : Finset (Finset (Fin L))).erase ∅,
          ∑ j : N, pathAttn A S i j * (X₀ i ⬝ᵥ H.mulVec ((pathOV OV S)ᵀ.mulVec (X₀ j))) := by
    rw [mulVec_finset_sum, dotProduct_sum]
    refine Finset.sum_congr rfl fun S _ => ?_
    rw [pathOutput_row_eq_sum, mulVec_finset_sum, dotProduct_sum]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [Matrix.mulVec_smul, dotProduct_smul, smul_eq_mul]
  have hquad :
      (∑ S ∈ (Finset.univ : Finset (Finset (Fin L))).erase ∅, pathOutput A OV X₀ S i) ⬝ᵥ
          H.mulVec (∑ S ∈ (Finset.univ : Finset (Finset (Fin L))).erase ∅,
            pathOutput A OV X₀ S i) =
        ∑ S₁ ∈ (Finset.univ : Finset (Finset (Fin L))).erase ∅,
          ∑ S₂ ∈ (Finset.univ : Finset (Finset (Fin L))).erase ∅,
            ∑ j : N, ∑ k : N,
              pathAttn A S₁ i j * pathAttn A S₂ i k *
                (X₀ j ⬝ᵥ (pathBilinear OV S₁ S₂ H).mulVec (X₀ k)) := by
    rw [mulVec_finset_sum, sum_dotProduct]
    refine Finset.sum_congr rfl fun S₁ _ => ?_
    rw [dotProduct_sum]
    refine Finset.sum_congr rfl fun S₂ _ => ?_
    exact pathPairQuad_eq_bilinear_sum A OV H X₀ S₁ S₂ i
  rw [hcross, hquad]

omit [DecidableEq N] [DecidableEq d] in
theorem stackBilinear_L1_eq_attnBilinearReadout (A : Fin 1 → Matrix N N ℝ)
    (OV : Fin 1 → Matrix d d ℝ) (H : Matrix d d ℝ) (X₀ : Matrix N d ℝ) (i : N) :
    (stackOut A OV X₀ i) ⬝ᵥ (H.mulVec (stackOut A OV X₀ i)) =
      attnBilinearReadout (A 0) (OV 0)ᵀ H X₀ i := by
  have hrow : stackOut A OV X₀ i = attnResidualOut (A 0) (OV 0)ᵀ X₀ i := by
    change (X₀ + A 0 * X₀ * OV 0) i = X₀ i + attnOut (A 0) (OV 0)ᵀ X₀ i
    have hadd : (X₀ + A 0 * X₀ * OV 0) i = X₀ i + (A 0 * X₀ * OV 0) i := rfl
    rw [hadd, mat_mul_row_eq_sum (A 0) X₀ (OV 0) i]; rfl
  unfold attnBilinearReadout; rw [hrow]

omit [DecidableEq N] [DecidableEq d] in
theorem stackBilinear_L1_three_term (A : Fin 1 → Matrix N N ℝ) (OV : Fin 1 → Matrix d d ℝ)
    (H : Matrix d d ℝ) (hH : H.IsSymm) (X₀ : Matrix N d ℝ) (i : N) :
    stackBilinearReadout A OV H X₀ i =
      (X₀ i ⬝ᵥ H.mulVec (X₀ i)) +
        2 * (∑ j : N, A 0 i j * (X₀ i ⬝ᵥ H.mulVec ((OV 0)ᵀ.mulVec (X₀ j)))) +
        ∑ j : N, ∑ k : N,
          A 0 i j * A 0 i k * (X₀ j ⬝ᵥ (routedBilinear (OV 0)ᵀ H).mulVec (X₀ k)) := by
  unfold stackBilinearReadout
  rw [stackBilinear_L1_eq_attnBilinearReadout]
  exact attnBilinear_three_term_expansion (A 0) (OV 0)ᵀ H hH X₀ i

omit [Fintype d] [DecidableEq d] in
/-- Multi-layer bridge to bias-free unit-sum GLU even parts. -/
theorem stackBilinear_glu_even_expansion {m n p L : ℕ} {ψ : ℝ → ℝ} (hψ : UnitSumGate ψ)
    (Wg Wu : Matrix (Fin m) (Fin n) ℝ) (Wd : Matrix (Fin p) (Fin m) ℝ) (v : Fin p → ℝ)
    (A : Fin L → Matrix N N ℝ) (OV : Fin L → Matrix (Fin n) (Fin n) ℝ)
    (X₀ : Matrix N (Fin n) ℝ) (i : N) :
    let z := stackOut A OV X₀ i
    let Hv := bilinearMatrix Wg Wu Wd v
    v ⬝ᵥ (gluMatrix ψ Wg Wu Wd z + gluMatrix ψ Wg Wu Wd (-z)) =
      ∑ S₁ : Finset (Fin L), ∑ S₂ : Finset (Fin L),
        ∑ j : N, ∑ k : N,
          pathAttn A S₁ i j * pathAttn A S₂ i k *
            (X₀ j ⬝ᵥ (pathBilinear OV S₁ S₂ Hv).mulVec (X₀ k)) := by
  intro z Hv
  rw [dotProduct_gluMatrix_even_eq_bilinearMatrix hψ Wg Wu Wd v z]
  exact stackBilinear_two_pow_L_expansion A OV Hv X₀ i

end VirtualPathBilinearExpansion

/-! ### 7.2 Per-Layer `GL(d_v)` & SwiGLU Gauge Invariance, Norm Bounds & Multi-Layer Firewall -/

section MultiLayerGaugeBoundsFirewall

variable {d : Type*} [Fintype d] [DecidableEq d]

theorem pathBilinear_gl_dv_gauge_invariant {dv : Type*} [Fintype dv] [DecidableEq dv] {L : ℕ}
    (W_V : Fin L → Matrix d dv ℝ) (W_O : Fin L → Matrix dv d ℝ)
    (G Ginv : Fin L → Matrix dv dv ℝ) (hG : ∀ ℓ, G ℓ * Ginv ℓ = 1)
    (S₁ S₂ : Finset (Fin L)) (H : Matrix d d ℝ) :
    pathBilinear (fun ℓ => ovCircuit (W_V ℓ * G ℓ) (Ginv ℓ * W_O ℓ)) S₁ S₂ H =
      pathBilinear (fun ℓ => ovCircuit (W_V ℓ) (W_O ℓ)) S₁ S₂ H := by
  unfold pathBilinear
  rw [pathOV_gl_dv_gauge_invariant W_V W_O G Ginv hG S₁,
    pathOV_gl_dv_gauge_invariant W_V W_O G Ginv hG S₂]

omit [DecidableEq d] in
theorem stackBilinear_gl_dv_gauge_invariant {N dv : Type*} [Fintype N] [DecidableEq N]
    [Fintype dv] [DecidableEq dv] {L : ℕ}
    (A : Fin L → Matrix N N ℝ)
    (W_V : Fin L → Matrix d dv ℝ) (W_O : Fin L → Matrix dv d ℝ)
    (G Ginv : Fin L → Matrix dv dv ℝ) (hG : ∀ ℓ, G ℓ * Ginv ℓ = 1)
    (H : Matrix d d ℝ) (X₀ : Matrix N d ℝ) (i : N) :
    stackBilinearReadout A (fun ℓ => ovCircuit (W_V ℓ * G ℓ) (Ginv ℓ * W_O ℓ)) H X₀ i =
      stackBilinearReadout A (fun ℓ => ovCircuit (W_V ℓ) (W_O ℓ)) H X₀ i := by
  unfold stackBilinearReadout; rw [stackOut_gl_dv_gauge_invariant A W_V W_O G Ginv hG X₀]

omit [Fintype d] [DecidableEq d] in
theorem stackBilinear_swiglu_gauge_invariant {N : Type*} [Fintype N] [DecidableEq N] {m n p L : ℕ}
    (Wg Wu : Matrix (Fin m) (Fin n) ℝ) (Wd : Matrix (Fin p) (Fin m) ℝ)
    (α : Fin m → ℝ) (hα : ∀ j : Fin m, α j ≠ 0) (v : Fin p → ℝ)
    (A : Fin L → Matrix N N ℝ) (OV : Fin L → Matrix (Fin n) (Fin n) ℝ)
    (X₀ : Matrix N (Fin n) ℝ) (S₁ S₂ : Finset (Fin L)) (i : N) :
    let Wu' : Matrix (Fin m) (Fin n) ℝ := Matrix.of fun j c => α j * Wu j c
    let Wd' : Matrix (Fin p) (Fin m) ℝ := Matrix.of fun r j => (α j)⁻¹ * Wd r j
    bilinearMatrix Wg Wu' Wd' v = bilinearMatrix Wg Wu Wd v ∧
      pathBilinear OV S₁ S₂ (bilinearMatrix Wg Wu' Wd' v) =
        pathBilinear OV S₁ S₂ (bilinearMatrix Wg Wu Wd v) ∧
      stackBilinearReadout A OV (bilinearMatrix Wg Wu' Wd' v) X₀ i =
        stackBilinearReadout A OV (bilinearMatrix Wg Wu Wd v) X₀ i := by
  intro Wu' Wd'
  have hP : bilinearMatrix Wg Wu' Wd' v = bilinearMatrix Wg Wu Wd v :=
    (routedBilinear_swiglu_gauge_invariant Wg Wu Wd α hα v
      (1 : Matrix (Fin 1) (Fin 1) ℝ) (1 : Matrix (Fin n) (Fin n) ℝ)
      (fun _ => 0) 0).1
  rw [hP]; exact ⟨rfl, rfl, rfl⟩

theorem frobNorm_pathOV_mul_le :
    ∀ {L : ℕ} (OV : Fin L → Matrix d d ℝ) (S : Finset (Fin L)) (M : Matrix d d ℝ),
      frobNorm (pathOV OV S * M) ≤ (∏ ℓ ∈ S, frobNorm (OV ℓ)) * frobNorm M
  | 0, OV, S, M => by
    have hS : S = ∅ := Finset.eq_empty_of_isEmpty S; subst hS; simp [pathOV]
  | L + 1, OV, S, M => by
    unfold pathOV
    split_ifs with hmem
    · rw [prod_fin_succ_of_mem (fun ℓ => frobNorm (OV ℓ)) hmem, Matrix.mul_assoc]
      have ih := frobNorm_pathOV_mul_le (fun i : Fin L => OV i.castSucc) (restrictInit S)
        (OV (Fin.last L) * M)
      have hmul := frobNorm_mul_le (OV (Fin.last L)) M
      have hprod_nn : 0 ≤ ∏ i ∈ restrictInit S, frobNorm (OV i.castSucc) :=
        Finset.prod_nonneg fun _ _ => Real.sqrt_nonneg _
      calc frobNorm (pathOV (fun i : Fin L => OV i.castSucc) (restrictInit S) *
              (OV (Fin.last L) * M))
          ≤ (∏ i ∈ restrictInit S, frobNorm (OV i.castSucc)) * frobNorm (OV (Fin.last L) * M) := ih
        _ ≤ (∏ i ∈ restrictInit S, frobNorm (OV i.castSucc)) *
              (frobNorm (OV (Fin.last L)) * frobNorm M) :=
            mul_le_mul_of_nonneg_left hmul hprod_nn
        _ = frobNorm (OV (Fin.last L)) * (∏ i ∈ restrictInit S, frobNorm (OV i.castSucc)) *
              frobNorm M := by ring
    · rw [prod_fin_succ_of_notMem (fun ℓ => frobNorm (OV ℓ)) hmem]
      exact frobNorm_pathOV_mul_le (fun i : Fin L => OV i.castSucc) (restrictInit S) M

theorem pathBilinear_frobenius_bound {L : ℕ} (OV : Fin L → Matrix d d ℝ)
    (S₁ S₂ : Finset (Fin L)) (H : Matrix d d ℝ) :
    frobNorm (pathBilinear OV S₁ S₂ H) ≤
      (∏ ℓ ∈ S₁, frobNorm (OV ℓ)) * (∏ ℓ ∈ S₂, frobNorm (OV ℓ)) * frobNorm H := by
  rw [pathBilinear_eq_mul]
  have htr :
      frobNorm (pathOV OV S₁ * H * (pathOV OV S₂)ᵀ) =
        frobNorm (pathOV OV S₂ * (pathOV OV S₁ * H)ᵀ) := by
    rw [← frobNorm_transpose (pathOV OV S₁ * H * (pathOV OV S₂)ᵀ), Matrix.transpose_mul,
      Matrix.transpose_transpose]
  rw [htr]
  have h2 := frobNorm_pathOV_mul_le OV S₂ (pathOV OV S₁ * H)ᵀ
  rw [frobNorm_transpose] at h2
  have h1 := frobNorm_pathOV_mul_le OV S₁ H
  have hprod2_nn : 0 ≤ ∏ ℓ ∈ S₂, frobNorm (OV ℓ) := Finset.prod_nonneg fun _ _ => Real.sqrt_nonneg _
  calc frobNorm (pathOV OV S₂ * (pathOV OV S₁ * H)ᵀ)
      ≤ (∏ ℓ ∈ S₂, frobNorm (OV ℓ)) * frobNorm (pathOV OV S₁ * H) := h2
    _ ≤ (∏ ℓ ∈ S₂, frobNorm (OV ℓ)) * ((∏ ℓ ∈ S₁, frobNorm (OV ℓ)) * frobNorm H) :=
        mul_le_mul_of_nonneg_left h1 hprod2_nn
    _ = (∏ ℓ ∈ S₁, frobNorm (OV ℓ)) * (∏ ℓ ∈ S₂, frobNorm (OV ℓ)) * frobNorm H := by ring

theorem pathOV_transpose_op_bound :
    ∀ {L : ℕ} (OV : Fin L → Matrix d d ℝ) {L_OV : Fin L → ℝ}
      (_hLOV_nn : ∀ ℓ, 0 ≤ L_OV ℓ)
      (_hOV : ∀ (ℓ : Fin L) (u : d → ℝ),
        ‖WithLp.toLp 2 ((OV ℓ)ᵀ.mulVec u)‖ ≤ L_OV ℓ * ‖WithLp.toLp 2 u‖)
      (S : Finset (Fin L)) (u : d → ℝ),
      ‖WithLp.toLp 2 ((pathOV OV S)ᵀ.mulVec u)‖ ≤ (∏ ℓ ∈ S, L_OV ℓ) * ‖WithLp.toLp 2 u‖
  | 0, OV, L_OV, _, _, S, u => by
    have hS : S = ∅ := Finset.eq_empty_of_isEmpty S; subst hS; simp [pathOV]
  | L + 1, OV, L_OV, hLOV_nn, hOV, S, u => by
    unfold pathOV
    split_ifs with hmem
    · rw [prod_fin_succ_of_mem L_OV hmem, Matrix.transpose_mul, ← Matrix.mulVec_mulVec]
      have ih := pathOV_transpose_op_bound (fun i : Fin L => OV i.castSucc)
        (fun i => hLOV_nn i.castSucc) (fun i v => hOV i.castSucc v) (restrictInit S) u
      have hlast := hOV (Fin.last L) ((pathOV (fun i : Fin L => OV i.castSucc) (restrictInit S))ᵀ.mulVec u)
      calc ‖WithLp.toLp 2 ((OV (Fin.last L))ᵀ.mulVec
              ((pathOV (fun i : Fin L => OV i.castSucc) (restrictInit S))ᵀ.mulVec u))‖
          ≤ L_OV (Fin.last L) *
              ‖WithLp.toLp 2 ((pathOV (fun i : Fin L => OV i.castSucc) (restrictInit S))ᵀ.mulVec u)‖ := hlast
        _ ≤ L_OV (Fin.last L) * ((∏ i ∈ restrictInit S, L_OV i.castSucc) * ‖WithLp.toLp 2 u‖) :=
            mul_le_mul_of_nonneg_left ih (hLOV_nn (Fin.last L))
        _ = L_OV (Fin.last L) * (∏ i ∈ restrictInit S, L_OV i.castSucc) * ‖WithLp.toLp 2 u‖ := by ring
    · rw [prod_fin_succ_of_notMem L_OV hmem]
      exact pathOV_transpose_op_bound (fun i : Fin L => OV i.castSucc)
        (fun i => hLOV_nn i.castSucc) (fun i v => hOV i.castSucc v) (restrictInit S) u

theorem pathBilinear_bilinear_op_bound {L : ℕ} (OV : Fin L → Matrix d d ℝ) (H : Matrix d d ℝ)
    {L_OV : Fin L → ℝ} {L_H : ℝ}
    (hLOV_nn : ∀ ℓ, 0 ≤ L_OV ℓ) (hLH_nn : 0 ≤ L_H)
    (hOV : ∀ (ℓ : Fin L) (u : d → ℝ),
      ‖WithLp.toLp 2 ((OV ℓ)ᵀ.mulVec u)‖ ≤ L_OV ℓ * ‖WithLp.toLp 2 u‖)
    (hH_op : ∀ u : d → ℝ, ‖WithLp.toLp 2 (H.mulVec u)‖ ≤ L_H * ‖WithLp.toLp 2 u‖)
    (S₁ S₂ : Finset (Fin L)) (u v : d → ℝ) :
    |u ⬝ᵥ (pathBilinear OV S₁ S₂ H).mulVec v| ≤
      (∏ ℓ ∈ S₁, L_OV ℓ) * (∏ ℓ ∈ S₂, L_OV ℓ) * L_H *
        ‖WithLp.toLp 2 u‖ * ‖WithLp.toLp 2 v‖ := by
  unfold pathBilinear
  rw [← dotProduct_crossHeadBilinear_eq]
  have hinner :
      ((pathOV OV S₁)ᵀ.mulVec u) ⬝ᵥ (H.mulVec ((pathOV OV S₂)ᵀ.mulVec v)) =
        inner ℝ (WithLp.toLp 2 ((pathOV OV S₁)ᵀ.mulVec u))
          (WithLp.toLp 2 (H.mulVec ((pathOV OV S₂)ᵀ.mulVec v))) := by
    rw [EuclideanSpace.inner_eq_star_dotProduct, dotProduct_comm]; simp [star_trivial]
  rw [hinner]
  have hcs := abs_real_inner_le_norm (WithLp.toLp 2 ((pathOV OV S₁)ᵀ.mulVec u))
    (WithLp.toLp 2 (H.mulVec ((pathOV OV S₂)ᵀ.mulVec v)))
  have h1 := pathOV_transpose_op_bound OV hLOV_nn hOV S₁ u
  have h2 := le_trans (hH_op ((pathOV OV S₂)ᵀ.mulVec v))
    (mul_le_mul_of_nonneg_left (pathOV_transpose_op_bound OV hLOV_nn hOV S₂ v) hLH_nn)
  have hprod :
      ‖WithLp.toLp 2 ((pathOV OV S₁)ᵀ.mulVec u)‖ *
          ‖WithLp.toLp 2 (H.mulVec ((pathOV OV S₂)ᵀ.mulVec v))‖ ≤
        ((∏ ℓ ∈ S₁, L_OV ℓ) * ‖WithLp.toLp 2 u‖) *
          (L_H * ((∏ ℓ ∈ S₂, L_OV ℓ) * ‖WithLp.toLp 2 v‖)) :=
    mul_le_mul h1 h2 (norm_nonneg _) (le_trans (norm_nonneg _) h1)
  have halg :
      ((∏ ℓ ∈ S₁, L_OV ℓ) * ‖WithLp.toLp 2 u‖) *
          (L_H * ((∏ ℓ ∈ S₂, L_OV ℓ) * ‖WithLp.toLp 2 v‖)) =
        (∏ ℓ ∈ S₁, L_OV ℓ) * (∏ ℓ ∈ S₂, L_OV ℓ) * L_H *
          ‖WithLp.toLp 2 u‖ * ‖WithLp.toLp 2 v‖ := by ring
  exact le_trans hcs (halg ▸ hprod)

theorem pathOV_factor_last_active :
    ∀ {L : ℕ} (OV : Fin L → Matrix d d ℝ) (S : Finset (Fin L)) (ℓ_max : Fin L),
      ℓ_max ∈ S → (∀ ℓ ∈ S, ℓ ≤ ℓ_max) → ∃ Q : Matrix d d ℝ, pathOV OV S = Q * OV ℓ_max
  | 0, _, _, ℓ_max, _, _ => Fin.elim0 ℓ_max
  | L + 1, OV, S, ℓ_max, hmem, hmax => by
    refine Fin.lastCases ?_ (fun i => ?_) ℓ_max hmem hmax
    · intro hlast _
      exact ⟨pathOV (fun k : Fin L => OV k.castSucc) (restrictInit S), by simp [pathOV, hlast]⟩
    · intro hi_mem hi_max
      have hlast_not : Fin.last L ∉ S := fun hlast_in =>
        not_lt_of_ge (hi_max (Fin.last L) hlast_in) (Fin.castSucc_lt_last i)
      have hi_restr : i ∈ restrictInit S := by simpa [restrictInit] using hi_mem
      have hi_restr_max : ∀ j ∈ restrictInit S, j ≤ i := fun j hj =>
        Fin.castSucc_le_castSucc_iff.mp (hi_max j.castSucc (by simpa [restrictInit] using hj))
      obtain ⟨Q, hQ⟩ := pathOV_factor_last_active (fun k : Fin L => OV k.castSucc)
        (restrictInit S) i hi_restr hi_restr_max
      exact ⟨Q, by simp [pathOV, hlast_not, hQ]⟩

/-- **Multi-Layer Head-Routing Firewall (Terminating-Layer Annihilation).** -/
theorem multilayer_head_routing_firewall_terminating {N : Type*} [Fintype N] [DecidableEq N]
    {L : ℕ} (OV : Fin L → Matrix d d ℝ) (H : Matrix d d ℝ) (hH : H.IsSymm)
    (ℓ_max : Fin L) (hker : H * (OV ℓ_max)ᵀ = 0)
    (S₁ S₂ : Finset (Fin L))
    (hterm : (ℓ_max ∈ S₁ ∧ ∀ ℓ ∈ S₁, ℓ ≤ ℓ_max) ∨ (ℓ_max ∈ S₂ ∧ ∀ ℓ ∈ S₂, ℓ ≤ ℓ_max)) :
    pathBilinear OV S₁ S₂ H = 0 ∧
      ∀ (A : Fin L → Matrix N N ℝ) (X₀ : Matrix N d ℝ) (i : N),
        pathPairQuad A OV H X₀ S₁ S₂ i = 0 := by
  have hleft_ker : OV ℓ_max * H = 0 := by
    have htr := congrArg Matrix.transpose hker
    rw [Matrix.transpose_mul, Matrix.transpose_transpose, hH.eq, Matrix.transpose_zero] at htr
    exact htr
  have hM : pathBilinear OV S₁ S₂ H = 0 := by
    rw [pathBilinear_eq_mul]
    rcases hterm with ⟨hmem₁, hmax₁⟩ | ⟨hmem₂, hmax₂⟩
    · obtain ⟨Q, hQ⟩ := pathOV_factor_last_active OV S₁ ℓ_max hmem₁ hmax₁
      rw [hQ, Matrix.mul_assoc Q (OV ℓ_max) H, hleft_ker, Matrix.mul_zero, Matrix.zero_mul]
    · obtain ⟨Q, hQ⟩ := pathOV_factor_last_active OV S₂ ℓ_max hmem₂ hmax₂
      rw [hQ, Matrix.transpose_mul, Matrix.mul_assoc (pathOV OV S₁) H ((OV ℓ_max)ᵀ * Qᵀ),
        ← Matrix.mul_assoc H (OV ℓ_max)ᵀ Qᵀ, hker, Matrix.zero_mul, Matrix.mul_zero]
  refine ⟨hM, fun A X₀ i => ?_⟩
  rw [pathPairQuad_eq_bilinear_sum, hM]; simp

/-- **All-Layer Multi-Layer Head-Routing Firewall.** -/
theorem multilayer_all_layer_firewall_invariance {N : Type*} [Fintype N] [DecidableEq N]
    {L : ℕ} (OV : Fin L → Matrix d d ℝ) (H : Matrix d d ℝ) (hH : H.IsSymm)
    (hker_all : ∀ ℓ : Fin L, H * (OV ℓ)ᵀ = 0) :
    (∀ S₁ S₂ : Finset (Fin L), (S₁ ≠ ∅ ∨ S₂ ≠ ∅) → pathBilinear OV S₁ S₂ H = 0) ∧
      (∀ (A : Fin L → Matrix N N ℝ) (X₀ : Matrix N d ℝ) (i : N),
        stackBilinearReadout A OV H X₀ i = X₀ i ⬝ᵥ H.mulVec (X₀ i)) := by
  have hall_zero :
      ∀ S₁ S₂ : Finset (Fin L), (S₁ ≠ ∅ ∨ S₂ ≠ ∅) → pathBilinear OV S₁ S₂ H = 0 := by
    intro S₁ S₂ hne
    rcases hne with hne₁ | hne₂
    · have hne₁' : S₁.Nonempty := Finset.nonempty_iff_ne_empty.mpr hne₁
      let ℓ_max := S₁.max' hne₁'
      exact (multilayer_head_routing_firewall_terminating (N := N) OV H hH ℓ_max (hker_all ℓ_max)
        S₁ S₂ (Or.inl ⟨Finset.max'_mem S₁ hne₁', fun ℓ hℓ => Finset.le_max' S₁ ℓ hℓ⟩)).1
    · have hne₂' : S₂.Nonempty := Finset.nonempty_iff_ne_empty.mpr hne₂
      let ℓ_max := S₂.max' hne₂'
      exact (multilayer_head_routing_firewall_terminating (N := N) OV H hH ℓ_max (hker_all ℓ_max)
        S₁ S₂ (Or.inr ⟨Finset.max'_mem S₂ hne₂', fun ℓ hℓ => Finset.le_max' S₂ ℓ hℓ⟩)).1
  refine ⟨hall_zero, fun A X₀ i => ?_⟩
  rw [stackBilinear_two_pow_L_expansion, Finset.sum_eq_single (∅ : Finset (Fin L))]
  · rw [Finset.sum_eq_single (∅ : Finset (Fin L))]
    · rw [pathBilinear_empty_empty, pathAttn_empty]; simp [Matrix.one_apply]
    · intro S₂ _ hS₂; simp [hall_zero ∅ S₂ (Or.inr hS₂)]
    · intro h; exact (h (Finset.mem_univ ∅)).elim
  · intro S₁ _ hS₁
    exact Finset.sum_eq_zero fun S₂ _ => by simp [hall_zero S₁ S₂ (Or.inl hS₁)]
  · intro h; exact (h (Finset.mem_univ ∅)).elim

theorem psd_pathBilinear_diag_eq_zero_iff {L : ℕ} (OV : Fin L → Matrix d d ℝ)
    (S : Finset (Fin L)) (H : Matrix d d ℝ) (hH : H.IsSymm)
    (hpsd : ∀ u : d → ℝ, 0 ≤ u ⬝ᵥ H.mulVec u) :
    pathBilinear OV S S H = 0 ↔ H * (pathOV OV S)ᵀ = 0 :=
  psd_routedBilinear_eq_zero_iff (pathOV OV S)ᵀ H hH hpsd

end MultiLayerGaugeBoundsFirewall

/-! ### 7.3 Exponential Dobrushin–Hodge Decay vs. Positive-Definite Skip Floor -/

section DobrushinDecayAndSkipFloor

variable {N d : Type*} [Fintype N] [Nonempty N] [DecidableEq N] [Fintype d] [DecidableEq d]

omit [DecidableEq N] [DecidableEq d] in
theorem matRowDiam_mul_right_le_of_opNorm (M : Matrix d d ℝ) {g : ℝ} (hg : 0 ≤ g)
    (hM : ∀ u : d → ℝ, ‖WithLp.toLp 2 (Mᵀ.mulVec u)‖ ≤ g * ‖WithLp.toLp 2 u‖)
    (X : Matrix N d ℝ) :
    matRowDiam (X * M) ≤ g * matRowDiam X := by
  have hrow : toRowVec (X * M) = fun m : N => WithLp.toLp 2 (Mᵀ.mulVec (X m)) := by
    funext m; ext c
    simp only [toRowVec, Matrix.mul_apply, Matrix.mulVec, dotProduct, Matrix.transpose_apply]
    exact Finset.sum_congr rfl fun r _ => mul_comm (X m r) (M r c)
  unfold matRowDiam; rw [hrow]; exact vecDiam_mulVec_le Mᵀ hg hM (fun m => X m)

theorem pathOutput_diff_norm_le_dobrushin_hodge {L : ℕ}
    (β : Fin L → ℝ) (hβ : ∀ ℓ, 0 ≤ β ℓ) (Lmat : Fin L → Matrix N N ℝ)
    (OV : Fin L → Matrix d d ℝ) (g : Fin L → ℝ) (hg : ∀ ℓ, 0 ≤ g ℓ)
    (hOV : ∀ (ℓ : Fin L) (X : Matrix N d ℝ), matRowDiam (X * OV ℓ) ≤ g ℓ * matRowDiam X)
    (X₀ : Matrix N d ℝ) (S : Finset (Fin L)) (p q : N) :
    let A := fun ℓ => rowSoftmaxTemp (β ℓ) (Lmat ℓ)
    ‖WithLp.toLp 2 (pathOutput A OV X₀ S p - pathOutput A OV X₀ S q)‖ ≤
      (∏ ℓ ∈ S, Real.tanh (β ℓ * hodgeOscillation (Lmat ℓ) / 4) * g ℓ) * matRowDiam X₀ := by
  intro A
  have hsub :
      WithLp.toLp 2 (pathOutput A OV X₀ S p - pathOutput A OV X₀ S q) =
        toRowVec (pathOutput A OV X₀ S) p - toRowVec (pathOutput A OV X₀ S) q := by ext c; rfl
  rw [hsub]
  have hle_diam :
      ‖toRowVec (pathOutput A OV X₀ S) p - toRowVec (pathOutput A OV X₀ S) q‖ ≤
        matRowDiam (pathOutput A OV X₀ S) := by
    unfold matRowDiam vecDiam
    exact Finset.le_sup'
      (fun ab : N × N => ‖toRowVec (pathOutput A OV X₀ S) ab.1 - toRowVec (pathOutput A OV X₀ S) ab.2‖)
      (Finset.mem_univ (p, q))
  exact le_trans hle_diam (virtualPath_diam_hodge_gain_bound β hβ Lmat OV g hg hOV X₀ S)

omit [DecidableEq d] in
private theorem abs_dot_mulVec_le (H : Matrix d d ℝ) {L_H : ℝ}
    (hH_op : ∀ u : d → ℝ, ‖WithLp.toLp 2 (H.mulVec u)‖ ≤ L_H * ‖WithLp.toLp 2 u‖)
    (a b : d → ℝ) :
    |a ⬝ᵥ H.mulVec b| ≤ L_H * ‖WithLp.toLp 2 a‖ * ‖WithLp.toLp 2 b‖ := by
  have hi : a ⬝ᵥ H.mulVec b = inner ℝ (WithLp.toLp 2 a) (WithLp.toLp 2 (H.mulVec b)) := by
    rw [EuclideanSpace.inner_eq_star_dotProduct, dotProduct_comm]; simp [star_trivial]
  rw [hi]
  have hcs := abs_real_inner_le_norm (WithLp.toLp 2 a) (WithLp.toLp 2 (H.mulVec b))
  have hmul := mul_le_mul_of_nonneg_left (hH_op b) (norm_nonneg (WithLp.toLp 2 a))
  linarith

/-- **Exponential Dobrushin–Hodge Decay of Deep Cross-Path Bilinear Variation.** -/
theorem pathPair_cross_variation_dobrushin_hodge_decay {L : ℕ}
    (β : Fin L → ℝ) (hβ : ∀ ℓ, 0 ≤ β ℓ) (Lmat : Fin L → Matrix N N ℝ)
    (OV : Fin L → Matrix d d ℝ) (g : Fin L → ℝ) (hg : ∀ ℓ, 0 ≤ g ℓ)
    (hOV : ∀ (ℓ : Fin L) (X : Matrix N d ℝ), matRowDiam (X * OV ℓ) ≤ g ℓ * matRowDiam X)
    (H : Matrix d d ℝ) {L_H : ℝ} (hLH_nn : 0 ≤ L_H)
    (hH_op : ∀ u : d → ℝ, ‖WithLp.toLp 2 (H.mulVec u)‖ ≤ L_H * ‖WithLp.toLp 2 u‖)
    (X₀ : Matrix N d ℝ) (S₁ S₂ : Finset (Fin L)) (p q : N) :
    let A := fun ℓ => rowSoftmaxTemp (β ℓ) (Lmat ℓ)
    |(pathOutput A OV X₀ S₁ p - pathOutput A OV X₀ S₁ q) ⬝ᵥ
        H.mulVec (pathOutput A OV X₀ S₂ p - pathOutput A OV X₀ S₂ q)| ≤
      L_H *
        (∏ ℓ ∈ S₁, Real.tanh (β ℓ * hodgeOscillation (Lmat ℓ) / 4) * g ℓ) *
        (∏ ℓ ∈ S₂, Real.tanh (β ℓ * hodgeOscillation (Lmat ℓ) / 4) * g ℓ) *
        (matRowDiam X₀) ^ 2 := by
  intro A
  have h1 := pathOutput_diff_norm_le_dobrushin_hodge β hβ Lmat OV g hg hOV X₀ S₁ p q
  have h2 := pathOutput_diff_norm_le_dobrushin_hodge β hβ Lmat OV g hg hOV X₀ S₂ p q
  have hbase := abs_dot_mulVec_le H hH_op
    (pathOutput A OV X₀ S₁ p - pathOutput A OV X₀ S₁ q)
    (pathOutput A OV X₀ S₂ p - pathOutput A OV X₀ S₂ q)
  have hprod := mul_le_mul_of_nonneg_left
    (mul_le_mul h1 h2 (norm_nonneg _) (le_trans (norm_nonneg _) h1)) hLH_nn
  linarith

/-- **Exponential Decay in Total Active Depth `|S₁| + |S₂|`.** -/
theorem pathPair_cross_variation_exp_decay_in_total_depth {L : ℕ}
    (β : Fin L → ℝ) (hβ : ∀ ℓ, 0 ≤ β ℓ) (Lmat : Fin L → Matrix N N ℝ)
    (OV : Fin L → Matrix d d ℝ) (g : Fin L → ℝ) (hg : ∀ ℓ, 0 ≤ g ℓ)
    (hOV : ∀ (ℓ : Fin L) (X : Matrix N d ℝ), matRowDiam (X * OV ℓ) ≤ g ℓ * matRowDiam X)
    (H : Matrix d d ℝ) {L_H ρ : ℝ} (hLH_nn : 0 ≤ L_H)
    (hH_op : ∀ u : d → ℝ, ‖WithLp.toLp 2 (H.mulVec u)‖ ≤ L_H * ‖WithLp.toLp 2 u‖)
    (X₀ : Matrix N d ℝ) (S₁ S₂ : Finset (Fin L))
    (hρ₁ : ∀ ℓ ∈ S₁, Real.tanh (β ℓ * hodgeOscillation (Lmat ℓ) / 4) * g ℓ ≤ ρ)
    (hρ₂ : ∀ ℓ ∈ S₂, Real.tanh (β ℓ * hodgeOscillation (Lmat ℓ) / 4) * g ℓ ≤ ρ)
    (p q : N) :
    let A := fun ℓ => rowSoftmaxTemp (β ℓ) (Lmat ℓ)
    |(pathOutput A OV X₀ S₁ p - pathOutput A OV X₀ S₁ q) ⬝ᵥ
        H.mulVec (pathOutput A OV X₀ S₂ p - pathOutput A OV X₀ S₂ q)| ≤
      L_H * ρ ^ (S₁.card + S₂.card) * (matRowDiam X₀) ^ 2 := by
  intro A
  have hbase := pathPair_cross_variation_dobrushin_hodge_decay β hβ Lmat OV g hg hOV H
    hLH_nn hH_op X₀ S₁ S₂ p q
  have hterm_nn : ∀ ℓ : Fin L, 0 ≤ Real.tanh (β ℓ * hodgeOscillation (Lmat ℓ) / 4) * g ℓ := fun ℓ =>
    mul_nonneg (le_trans (dobrushinCoeff_nonneg _)
      (dobrushin_rowSoftmaxTemp_le_tanh_hodge (β ℓ) (hβ ℓ) (Lmat ℓ)).1) (hg ℓ)
  have hpow : ∀ (S : Finset (Fin L)),
      (∀ ℓ ∈ S, Real.tanh (β ℓ * hodgeOscillation (Lmat ℓ) / 4) * g ℓ ≤ ρ) →
        ∏ ℓ ∈ S, Real.tanh (β ℓ * hodgeOscillation (Lmat ℓ) / 4) * g ℓ ≤ ρ ^ S.card := fun S hρS =>
    (Finset.prod_le_prod (fun ℓ _ => hterm_nn ℓ) hρS).trans_eq (Finset.prod_const ρ)
  have h1 := hpow S₁ hρ₁
  have h2 := hpow S₂ hρ₂
  have hprod_le :
      (∏ ℓ ∈ S₁, Real.tanh (β ℓ * hodgeOscillation (Lmat ℓ) / 4) * g ℓ) *
          (∏ ℓ ∈ S₂, Real.tanh (β ℓ * hodgeOscillation (Lmat ℓ) / 4) * g ℓ) ≤
        ρ ^ (S₁.card + S₂.card) := by
    rw [pow_add]
    exact mul_le_mul h1 h2 (Finset.prod_nonneg fun ℓ _ => hterm_nn ℓ)
      ((Finset.prod_nonneg fun ℓ _ => hterm_nn ℓ).trans h1)
  have hstep := mul_le_mul_of_nonneg_right
    (mul_le_mul_of_nonneg_left hprod_le hLH_nn) (sq_nonneg (matRowDiam X₀))
  linarith

omit [Nonempty N] in
theorem pathOutput_row_norm_le_prod {L : ℕ}
    {A : Fin L → Matrix N N ℝ} (hA : ∀ ℓ, IsRowStochastic (A ℓ))
    (OV : Fin L → Matrix d d ℝ) {g : Fin L → ℝ} (hg : ∀ ℓ, 0 ≤ g ℓ)
    (hOV_op : ∀ (ℓ : Fin L) (u : d → ℝ),
      ‖WithLp.toLp 2 ((OV ℓ)ᵀ.mulVec u)‖ ≤ g ℓ * ‖WithLp.toLp 2 u‖)
    (X₀ : Matrix N d ℝ) {R_X : ℝ} (hx : ∀ m : N, ‖WithLp.toLp 2 (X₀ m)‖ ≤ R_X)
    (S : Finset (Fin L)) (p : N) :
    ‖WithLp.toLp 2 (pathOutput A OV X₀ S p)‖ ≤ (∏ ℓ ∈ S, g ℓ) * R_X := by
  rw [pathOutput_row_eq_attnOut]
  exact attnOut_norm_le_of_isRowStochastic (pathAttn_isRowStochastic hA S) (pathOV OV S)ᵀ
    (Finset.prod_nonneg fun ℓ _ => hg ℓ) (pathOV_transpose_op_bound OV hg hOV_op S) X₀ hx p

/-- Raw query-to-query cross-path bilinear difference decay. -/
theorem pathPair_query_diff_dobrushin_hodge_decay {L : ℕ}
    (β : Fin L → ℝ) (hβ : ∀ ℓ, 0 ≤ β ℓ) (Lmat : Fin L → Matrix N N ℝ)
    (OV : Fin L → Matrix d d ℝ) (g : Fin L → ℝ) (hg : ∀ ℓ, 0 ≤ g ℓ)
    (hOV_op : ∀ (ℓ : Fin L) (u : d → ℝ),
      ‖WithLp.toLp 2 ((OV ℓ)ᵀ.mulVec u)‖ ≤ g ℓ * ‖WithLp.toLp 2 u‖)
    (H : Matrix d d ℝ) {L_H R_X : ℝ} (hLH_nn : 0 ≤ L_H)
    (hH_op : ∀ u : d → ℝ, ‖WithLp.toLp 2 (H.mulVec u)‖ ≤ L_H * ‖WithLp.toLp 2 u‖)
    (X₀ : Matrix N d ℝ) (hx : ∀ m : N, ‖WithLp.toLp 2 (X₀ m)‖ ≤ R_X)
    (S₁ S₂ : Finset (Fin L)) (p q : N) :
    let A := fun ℓ => rowSoftmaxTemp (β ℓ) (Lmat ℓ)
    |pathPairQuad A OV H X₀ S₁ S₂ p - pathPairQuad A OV H X₀ S₁ S₂ q| ≤
      L_H * R_X * matRowDiam X₀ * (∏ ℓ ∈ S₁, g ℓ) * (∏ ℓ ∈ S₂, g ℓ) *
        ((∏ ℓ ∈ S₁, Real.tanh (β ℓ * hodgeOscillation (Lmat ℓ) / 4)) +
          ∏ ℓ ∈ S₂, Real.tanh (β ℓ * hodgeOscillation (Lmat ℓ) / 4)) := by
  intro A
  have hstoch : ∀ ℓ, IsRowStochastic (A ℓ) := fun ℓ => rowSoftmaxTemp_isRowStochastic (β ℓ) (Lmat ℓ)
  have hOV_diam : ∀ (ℓ : Fin L) (X : Matrix N d ℝ), matRowDiam (X * OV ℓ) ≤ g ℓ * matRowDiam X :=
    fun ℓ X => matRowDiam_mul_right_le_of_opNorm (OV ℓ) (hg ℓ) (hOV_op ℓ) X
  set u₁ := pathOutput A OV X₀ S₁ p
  set u₂ := pathOutput A OV X₀ S₁ q
  set v₁ := pathOutput A OV X₀ S₂ p
  set v₂ := pathOutput A OV X₀ S₂ q
  have hsplit :
      pathPairQuad A OV H X₀ S₁ S₂ p - pathPairQuad A OV H X₀ S₁ S₂ q =
        (u₁ - u₂) ⬝ᵥ H.mulVec v₁ + u₂ ⬝ᵥ H.mulVec (v₁ - v₂) := by
    unfold pathPairQuad; rw [sub_dotProduct, Matrix.mulVec_sub, dotProduct_sub]; ring
  rw [hsplit]
  have hd1 := pathOutput_diff_norm_le_dobrushin_hodge β hβ Lmat OV g hg hOV_diam X₀ S₁ p q
  have hd2 := pathOutput_diff_norm_le_dobrushin_hodge β hβ Lmat OV g hg hOV_diam X₀ S₂ p q
  have hn1 := pathOutput_row_norm_le_prod hstoch OV hg hOV_op X₀ hx S₂ p
  have hn2 := pathOutput_row_norm_le_prod hstoch OV hg hOV_op X₀ hx S₁ q
  rw [Finset.prod_mul_distrib] at hd1 hd2
  have ht1 := mul_le_mul_of_nonneg_left
    (mul_le_mul hd1 hn1 (norm_nonneg _) (le_trans (norm_nonneg _) hd1)) hLH_nn
  have ht2 := mul_le_mul_of_nonneg_left
    (mul_le_mul hn2 hd2 (norm_nonneg _) (le_trans (norm_nonneg _) hn2)) hLH_nn
  linarith [abs_add_le ((u₁ - u₂) ⬝ᵥ H.mulVec v₁) (u₂ ⬝ᵥ H.mulVec (v₁ - v₂)),
    abs_dot_mulVec_le H hH_op (u₁ - u₂) v₁, abs_dot_mulVec_le H hH_op u₂ (v₁ - v₂)]

theorem pathPair_constant_of_flat_layers {L : ℕ}
    (β : Fin L → ℝ) (hβ : ∀ ℓ, 0 ≤ β ℓ) (Lmat : Fin L → Matrix N N ℝ)
    (OV : Fin L → Matrix d d ℝ) (H : Matrix d d ℝ) (X₀ : Matrix N d ℝ)
    (S₁ S₂ : Finset (Fin L)) {ℓ₁ ℓ₂ : Fin L}
    (hmem₁ : ℓ₁ ∈ S₁) (hflat₁ : hodgeOscillation (Lmat ℓ₁) = 0)
    (hmem₂ : ℓ₂ ∈ S₂) (hflat₂ : hodgeOscillation (Lmat ℓ₂) = 0) (p q : N) :
    let A := fun ℓ => rowSoftmaxTemp (β ℓ) (Lmat ℓ)
    pathPairQuad A OV H X₀ S₁ S₂ p = pathPairQuad A OV H X₀ S₁ S₂ q := by
  intro A
  have hr1 := virtualPath_rankOne_of_any_flat_layer β hβ Lmat S₁ hmem₁ hflat₁ p q
  have hr2 := virtualPath_rankOne_of_any_flat_layer β hβ Lmat S₂ hmem₂ hflat₂ p q
  have hu1 : pathOutput A OV X₀ S₁ p = pathOutput A OV X₀ S₁ q := by
    rw [pathOutput_row_eq_sum, pathOutput_row_eq_sum]
    exact Finset.sum_congr rfl fun j _ => by rw [hr1 j]
  have hu2 : pathOutput A OV X₀ S₂ p = pathOutput A OV X₀ S₂ q := by
    rw [pathOutput_row_eq_sum, pathOutput_row_eq_sum]
    exact Finset.sum_congr rfl fun k _ => by rw [hr2 k]
  unfold pathPairQuad; rw [hu1, hu2]

omit [Nonempty N] in
theorem skip_path_bilinear_unattenuated {L : ℕ} (A : Fin L → Matrix N N ℝ)
    (OV : Fin L → Matrix d d ℝ) (H : Matrix d d ℝ) (X₀ : Matrix N d ℝ) :
    pathBilinear OV ∅ ∅ H = H ∧
      ∀ i : N, pathPairQuad A OV H X₀ ∅ ∅ i = X₀ i ⬝ᵥ H.mulVec (X₀ i) := by
  refine ⟨pathBilinear_empty_empty OV H, fun i => ?_⟩
  unfold pathPairQuad; rw [pathOutput_empty]

omit [DecidableEq N] [DecidableEq d] in
private theorem exists_pair_bilinear_ge_of_diam_floor (X : Matrix N d ℝ) (H : Matrix d d ℝ)
    {μ_min m : ℝ} (hμ : 0 ≤ μ_min) (hm : 0 ≤ m) (hle : m ≤ matRowDiam X)
    (hpd : ∀ u : d → ℝ, μ_min * ‖WithLp.toLp 2 u‖ ^ 2 ≤ u ⬝ᵥ H.mulVec u) :
    ∃ p q : N, μ_min * m ^ 2 ≤ (X p - X q) ⬝ᵥ H.mulVec (X p - X q) := by
  obtain ⟨pq, _, hpq⟩ := Finset.exists_mem_eq_sup' (Finset.univ_nonempty :
    (Finset.univ : Finset (N × N)).Nonempty)
    (fun ab : N × N => ‖toRowVec X ab.1 - toRowVec X ab.2‖)
  refine ⟨pq.1, pq.2, ?_⟩
  have hdiam : ‖WithLp.toLp 2 (X pq.1 - X pq.2)‖ = matRowDiam X := by
    have hsub : WithLp.toLp 2 (X pq.1 - X pq.2) = toRowVec X pq.1 - toRowVec X pq.2 := by ext c; rfl
    rw [hsub]; exact hpq.symm
  have hsq : m ^ 2 ≤ ‖WithLp.toLp 2 (X pq.1 - X pq.2)‖ ^ 2 := by
    rw [hdiam]; nlinarith [matRowDiam_nonneg X]
  exact (mul_le_mul_of_nonneg_left hsq hμ).trans (hpd (X pq.1 - X pq.2))

/-- **Positive-Definite Skip-Connection Bilinear Anti-Collapse Floor.** -/
theorem skip_connection_bilinear_anti_collapse_floor {L : ℕ}
    (β : Fin L → ℝ) (hβ : ∀ ℓ, 0 ≤ β ℓ) (Lmat : Fin L → Matrix N N ℝ)
    (OV : Fin L → Matrix d d ℝ) (g : Fin L → ℝ) (hg : ∀ ℓ, 0 ≤ g ℓ)
    (hOV : ∀ (ℓ : Fin L) (X : Matrix N d ℝ), matRowDiam (X * OV ℓ) ≤ g ℓ * matRowDiam X)
    (H : Matrix d d ℝ) {μ_min : ℝ} (hμ : 0 ≤ μ_min)
    (hpd : ∀ u : d → ℝ, μ_min * ‖WithLp.toLp 2 u‖ ^ 2 ≤ u ⬝ᵥ H.mulVec u)
    (X₀ : Matrix N d ℝ)
    (hprod : ∏ ℓ : Fin L, (1 + Real.tanh (β ℓ * hodgeOscillation (Lmat ℓ) / 4) * g ℓ) ≤ 2) :
    let A := fun ℓ => rowSoftmaxTemp (β ℓ) (Lmat ℓ)
    ∃ p q : N,
      μ_min * ((2 - ∏ ℓ : Fin L, (1 + Real.tanh (β ℓ * hodgeOscillation (Lmat ℓ) / 4) * g ℓ)) *
          matRowDiam X₀) ^ 2 ≤
        (stackOut A OV X₀ p - stackOut A OV X₀ q) ⬝ᵥ
          H.mulVec (stackOut A OV X₀ p - stackOut A OV X₀ q) :=
  exists_pair_bilinear_ge_of_diam_floor (stackOut (fun ℓ => rowSoftmaxTemp (β ℓ) (Lmat ℓ)) OV X₀) H
    hμ (mul_nonneg (by linarith) (matRowDiam_nonneg X₀))
    (skip_hodge_gain_anti_collapse_floor β hβ Lmat OV g hg hOV X₀) hpd

/-- **Depth-Uniform `c / L` Bilinear Anti-Collapse vs. Deep Exponential Cross-Path Decay Dichotomy.** -/
theorem skip_residual_scaling_uniform_bilinear_floor {L : ℕ} (hL : 1 ≤ L)
    (β : Fin L → ℝ) (hβ : ∀ ℓ, 0 ≤ β ℓ) (Lmat : Fin L → Matrix N N ℝ)
    (OV : Fin L → Matrix d d ℝ) (g : Fin L → ℝ) (hg : ∀ ℓ, 0 ≤ g ℓ)
    (hOV : ∀ (ℓ : Fin L) (X : Matrix N d ℝ), matRowDiam (X * OV ℓ) ≤ g ℓ * matRowDiam X)
    {c ρ : ℝ} (hc_lt : c < Real.log 2)
    (hg_scale : ∀ ℓ : Fin L, g ℓ ≤ c / (L : ℝ))
    (hρ : ∀ ℓ : Fin L, Real.tanh (β ℓ * hodgeOscillation (Lmat ℓ) / 4) * g ℓ ≤ ρ)
    (H : Matrix d d ℝ) {μ_min L_H : ℝ} (hμ : 0 < μ_min) (hLH_nn : 0 ≤ L_H)
    (hpd : ∀ u : d → ℝ, μ_min * ‖WithLp.toLp 2 u‖ ^ 2 ≤ u ⬝ᵥ H.mulVec u)
    (hH_op : ∀ u : d → ℝ, ‖WithLp.toLp 2 (H.mulVec u)‖ ≤ L_H * ‖WithLp.toLp 2 u‖)
    (X₀ : Matrix N d ℝ) :
    let A := fun ℓ => rowSoftmaxTemp (β ℓ) (Lmat ℓ)
    0 < μ_min * (2 - Real.exp c) ^ 2 ∧
      (∃ p q : N,
        μ_min * ((2 - Real.exp c) * matRowDiam X₀) ^ 2 ≤
          (stackOut A OV X₀ p - stackOut A OV X₀ q) ⬝ᵥ
            H.mulVec (stackOut A OV X₀ p - stackOut A OV X₀ q)) ∧
      (∀ (S₁ S₂ : Finset (Fin L)) (p q : N),
        |(pathOutput A OV X₀ S₁ p - pathOutput A OV X₀ S₁ q) ⬝ᵥ
            H.mulVec (pathOutput A OV X₀ S₂ p - pathOutput A OV X₀ S₂ q)| ≤
          L_H * ρ ^ (S₁.card + S₂.card) * (matRowDiam X₀) ^ 2) := by
  intro A
  have hanti := skip_residual_scaling_uniform_anti_collapse hL β hβ Lmat OV g hg hOV hc_lt
    hg_scale (ρ := 1) (fun ℓ => (tanh_lt_one _).le) X₀
  exact ⟨mul_pos hμ (sq_pos_of_pos hanti.1),
    exists_pair_bilinear_ge_of_diam_floor (stackOut A OV X₀) H hμ.le
      (mul_nonneg hanti.1.le (matRowDiam_nonneg X₀)) hanti.2.1 hpd,
    fun S₁ S₂ p q => pathPair_cross_variation_exp_decay_in_total_depth β hβ Lmat OV g hg hOV H
      hLH_nn hH_op X₀ S₁ S₂ (fun ℓ _ => hρ ℓ) (fun ℓ _ => hρ ℓ) p q⟩

omit [Fintype N] [Nonempty N] [DecidableEq N] [Fintype d] [DecidableEq d] in
/-- Non-vacuity witness exhibiting a nontrivial multi-layer head-routing firewall and a strictly
positive depth-uniform bilinear anti-collapse floor at every depth `L ≥ 1`. -/
theorem multilayer_attn_bilinear_nonvacuous_witness {L : ℕ} (hL : 1 ≤ L) :
    (∃ (OV : Fin L → Matrix (Fin 2) (Fin 2) ℝ) (H : Matrix (Fin 2) (Fin 2) ℝ),
      H.IsSymm ∧ H ≠ 0 ∧ (∀ ℓ, OV ℓ ≠ 0) ∧ (∀ ℓ, H * (OV ℓ)ᵀ = 0) ∧
        (∀ S₁ S₂ : Finset (Fin L), (S₁ ≠ ∅ ∨ S₂ ≠ ∅) → pathBilinear OV S₁ S₂ H = 0)) ∧
    (∃ (β : Fin L → ℝ) (Lmat : Fin L → Matrix (Fin 2) (Fin 2) ℝ)
      (OV : Fin L → Matrix (Fin 2) (Fin 2) ℝ) (H X₀ : Matrix (Fin 2) (Fin 2) ℝ) (p q : Fin 2),
      0 < (stackOut (fun ℓ => rowSoftmaxTemp (β ℓ) (Lmat ℓ)) OV X₀ p -
            stackOut (fun ℓ => rowSoftmaxTemp (β ℓ) (Lmat ℓ)) OV X₀ q) ⬝ᵥ
          H.mulVec (stackOut (fun ℓ => rowSoftmaxTemp (β ℓ) (Lmat ℓ)) OV X₀ p -
            stackOut (fun ℓ => rowSoftmaxTemp (β ℓ) (Lmat ℓ)) OV X₀ q)) := by
  constructor
  · let OV : Fin L → Matrix (Fin 2) (Fin 2) ℝ := fun _ => !![1, 0; 0, 0]
    let H : Matrix (Fin 2) (Fin 2) ℝ := !![0, 0; 0, 1]
    have hH : H.IsSymm := by ext i j; fin_cases i <;> fin_cases j <;> simp [H]
    have hH_ne : H ≠ 0 := fun h0 => by simpa [H] using congrFun (congrFun h0 1) 1
    have hOV_ne : ∀ ℓ, OV ℓ ≠ 0 := fun ℓ h0 => by simpa [OV] using congrFun (congrFun h0 0) 0
    have hker : ∀ ℓ, H * (OV ℓ)ᵀ = 0 := fun ℓ => by
      ext i j; fin_cases i <;> fin_cases j <;> simp [H, OV, Matrix.mul_apply, Fin.sum_univ_two]
    exact ⟨OV, H, hH, hH_ne, hOV_ne, hker,
      (multilayer_all_layer_firewall_invariance (N := Fin 2) OV H hH hker).1⟩
  · let β : Fin L → ℝ := fun _ => 0
    let Lmat : Fin L → Matrix (Fin 2) (Fin 2) ℝ := fun _ => 0
    let OV : Fin L → Matrix (Fin 2) (Fin 2) ℝ := fun _ => 0
    let H : Matrix (Fin 2) (Fin 2) ℝ := 1
    let X₀ : Matrix (Fin 2) (Fin 2) ℝ := !![1, 0; 0, 0]
    have hdiam_pos : 0 < matRowDiam X₀ := by
      refine lt_of_lt_of_le (norm_pos_iff.mpr fun h0 => ?_)
        (Finset.le_sup' (fun ab : Fin 2 × Fin 2 => ‖toRowVec X₀ ab.1 - toRowVec X₀ ab.2‖)
          (Finset.mem_univ (0, 1)))
      have hc : (toRowVec X₀ 0 - toRowVec X₀ 1) 0 = 0 := by rw [h0]; rfl
      simp [toRowVec, X₀] at hc
    have hc_lt : (1 / 2 : ℝ) < Real.log 2 := by
      have hexp : Real.exp (1 / 2 : ℝ) < 2 := by
        have h1 : Real.exp (1 / 2 : ℝ) ^ 2 < 2 ^ 2 := by
          rw [← Real.exp_nat_mul]; norm_num; linarith [Real.exp_one_lt_d9]
        nlinarith [Real.exp_pos (1 / 2 : ℝ)]
      simpa [Real.log_exp] using Real.log_lt_log (Real.exp_pos _) hexp
    have hOV_zero : ∀ (ℓ : Fin L) (X : Matrix (Fin 2) (Fin 2) ℝ),
        matRowDiam (X * OV ℓ) ≤ 0 * matRowDiam X := fun ℓ X =>
      matRowDiam_mul_right_le_of_opNorm (OV ℓ) le_rfl (fun u => by simp [OV]) X
    have hpd : ∀ u : Fin 2 → ℝ, (1 : ℝ) * ‖WithLp.toLp 2 u‖ ^ 2 ≤ u ⬝ᵥ H.mulVec u := fun u => by
      rw [one_mul, EuclideanSpace.norm_sq_eq]; simp [H, dotProduct, Real.norm_eq_abs, sq]
    have hmain := skip_residual_scaling_uniform_bilinear_floor hL β (fun _ => le_rfl) Lmat OV
      (fun _ => 0) (fun _ => le_rfl) hOV_zero (c := 1 / 2) (ρ := 0) hc_lt
      (fun _ => by positivity) (fun _ => by simp [β]) H one_pos zero_le_one hpd
      (fun u => by simp [H]) X₀
    obtain ⟨p, q, hpq⟩ := hmain.2.1
    have hfloor_pos : 0 < (1 : ℝ) * ((2 - Real.exp (1 / 2 : ℝ)) * matRowDiam X₀) ^ 2 := by
      have : (1 : ℝ) * ((2 - Real.exp (1 / 2 : ℝ)) * matRowDiam X₀) ^ 2 =
          ((1 : ℝ) * (2 - Real.exp (1 / 2 : ℝ)) ^ 2) * (matRowDiam X₀) ^ 2 := by ring
      rw [this]; exact mul_pos hmain.1 (sq_pos_of_pos hdiam_pos)
    exact ⟨β, Lmat, OV, H, X₀, p, q, lt_of_lt_of_le hfloor_pos hpq⟩

end DobrushinDecayAndSkipFloor

/-! ### 7.4 `O(L)` Residual Kraus Channel & `4^L` Coherent Virtual-Path Firewall -/

section ResidualKrausVirtualPathFirewall

section ResidualKrausChannel

variable {d : Type*} [Fintype d] [DecidableEq d]

/-- 2-branch residual Kraus operator for a single attention layer with OV matrix `W`:
`false ↦ 1` (skip branch), `true ↦ Wᵀ` (active OV branch). -/
def resKraus (W : Matrix d d ℝ) : Bool → Matrix d d ℝ
  | false => 1
  | true => Wᵀ

/-- Depth-`L` residual Kraus layer list `[resKraus (OV 0), ..., resKraus (OV (L - 1))]`. -/
def resKrausChain {L : ℕ} (OV : Fin L → Matrix d d ℝ) : List (Bool → Matrix d d ℝ) :=
  List.ofFn (fun ℓ : Fin L => resKraus (OV ℓ))

theorem krausPullback_resKraus (W H : Matrix d d ℝ) :
    krausPullback (resKraus W) H = H + W * H * Wᵀ := by
  unfold krausPullback resKraus
  rw [Fintype.sum_bool, add_comm]
  simp only [Matrix.transpose_one, Matrix.one_mul, Matrix.mul_one, Matrix.transpose_transpose]

theorem krausPushforward_resKraus (W Sig : Matrix d d ℝ) :
    krausPushforward (resKraus W) Sig = Sig + Wᵀ * Sig * W := by
  unfold krausPushforward resKraus
  rw [Fintype.sum_bool, add_comm]
  simp only [Matrix.transpose_one, Matrix.one_mul, Matrix.mul_one, Matrix.transpose_transpose]

private lemma krausPullbackChain_append {ι n : Type*} [Fintype ι] [Fintype n] :
    ∀ (Ms₁ Ms₂ : List (ι → Matrix n n ℝ)) (E : Matrix n n ℝ),
      krausPullbackChain (Ms₁ ++ Ms₂) E = krausPullbackChain Ms₁ (krausPullbackChain Ms₂ E)
  | [], _, _ => rfl
  | M :: rest, Ms₂, E => by
    simp only [List.cons_append, krausPullbackChain]
    rw [krausPullbackChain_append rest Ms₂ E]

private lemma krausPushforwardChain_append {ι n : Type*} [Fintype ι] [Fintype n] :
    ∀ (Ms₁ Ms₂ : List (ι → Matrix n n ℝ)) (Sig : Matrix n n ℝ),
      krausPushforwardChain (Ms₁ ++ Ms₂) Sig =
        krausPushforwardChain Ms₂ (krausPushforwardChain Ms₁ Sig)
  | [], _, _ => rfl
  | M :: rest, Ms₂, Sig => by
    simp only [List.cons_append, krausPushforwardChain]
    rw [krausPushforwardChain_append rest Ms₂ (krausPushforward M Sig)]

omit [Fintype d] in
private lemma resKrausChain_succ {L : ℕ} (OV : Fin (L + 1) → Matrix d d ℝ) :
    resKrausChain OV =
      resKrausChain (fun i : Fin L => OV i.castSucc) ++ [resKraus (OV (Fin.last L))] := by
  refine List.ext_getElem ?_ ?_
  · simp [resKrausChain]
  · intro i hi₁ hi₂
    have hi : i < L + 1 := by simpa [resKrausChain] using hi₁
    have hlhs : (resKrausChain OV)[i]'hi₁ = resKraus (OV ⟨i, hi⟩) := by
      unfold resKrausChain; exact List.getElem_ofFn hi₁
    rw [hlhs]
    by_cases hlt : i < L
    · have hlen : i < (resKrausChain (fun k : Fin L => OV k.castSucc)).length := by
        simpa [resKrausChain] using hlt
      rw [List.getElem_append_left hlen]
      unfold resKrausChain; rw [List.getElem_ofFn hlen]; rfl
    · have heq : i = L := by omega
      subst i
      have hlen : (resKrausChain (fun k : Fin L => OV k.castSucc)).length ≤ L := by
        simp [resKrausChain]
      rw [List.getElem_append_right hlen]
      simp [resKrausChain, Fin.last]

/-- **Exponential-to-Linear Pullback Identity (`O(L)` Kraus = `2^L` Diagonal Bilinear Path Sum):**
`krausPullbackChain (resKrausChain OV) H = ∑ S : Finset (Fin L), pathBilinear OV S S H`. -/
theorem resKraus_pullbackChain_eq_sum_diag_pathBilinear :
    ∀ {L : ℕ} (OV : Fin L → Matrix d d ℝ) (H : Matrix d d ℝ),
      krausPullbackChain (resKrausChain OV) H = ∑ S : Finset (Fin L), pathBilinear OV S S H
  | 0, OV, H => by
    have huniv : (Finset.univ : Finset (Finset (Fin 0))) = {∅} := by
      ext S; simp [Finset.eq_empty_of_isEmpty]
    rw [huniv, Finset.sum_singleton, pathBilinear_empty_empty]
    simp [resKrausChain, krausPullbackChain]
  | L + 1, OV, H => by
    let OV' : Fin L → Matrix d d ℝ := fun i => OV i.castSucc
    rw [resKrausChain_succ, krausPullbackChain_append]
    simp only [krausPullbackChain, krausPullback_resKraus]
    rw [resKraus_pullbackChain_eq_sum_diag_pathBilinear OV'
      (H + OV (Fin.last L) * H * (OV (Fin.last L))ᵀ)]
    rw [sum_finset_fin_succ]
    have hsplit :
        (∑ S' : Finset (Fin L),
            pathBilinear OV' S' S' (H + OV (Fin.last L) * H * (OV (Fin.last L))ᵀ)) =
          (∑ S' : Finset (Fin L), pathBilinear OV' S' S' H) +
            ∑ S' : Finset (Fin L),
              pathBilinear OV' S' S' (OV (Fin.last L) * H * (OV (Fin.last L))ᵀ) := by
      rw [← Finset.sum_add_distrib]
      refine Finset.sum_congr rfl fun S' _ => ?_
      rw [pathBilinear_eq_mul, pathBilinear_eq_mul, pathBilinear_eq_mul,
        Matrix.mul_add, Matrix.add_mul]
    rw [hsplit]
    congr 1
    · refine Finset.sum_congr rfl fun S' _ => ?_
      rw [pathBilinear_eq_mul, pathBilinear_eq_mul]
      simp only [pathOV, last_notMem_liftInit, ↓reduceIte, restrictInit_liftInit, OV']
    · refine Finset.sum_congr rfl fun S' _ => ?_
      rw [pathBilinear_eq_mul, pathBilinear_eq_mul]
      simp only [pathOV, last_mem_liftInitWithLast, ↓reduceIte, restrictInit_liftInitWithLast, OV',
        Matrix.transpose_mul, Matrix.mul_assoc]

/-- **Dual Exponential-to-Linear Pushforward Identity (`O(L)` Schrödinger Kraus = `2^L` Path Sum):**
`krausPushforwardChain (resKrausChain OV) Sig = ∑ S, (pathOV OV S)ᵀ * Sig * pathOV OV S`. -/
theorem resKraus_pushforwardChain_eq_sum_pathOV_conj :
    ∀ {L : ℕ} (OV : Fin L → Matrix d d ℝ) (Sig : Matrix d d ℝ),
      krausPushforwardChain (resKrausChain OV) Sig =
        ∑ S : Finset (Fin L), (pathOV OV S)ᵀ * Sig * pathOV OV S
  | 0, OV, Sig => by
    have huniv : (Finset.univ : Finset (Finset (Fin 0))) = {∅} := by
      ext S; simp [Finset.eq_empty_of_isEmpty]
    rw [huniv, Finset.sum_singleton, pathOV_empty]
    simp [resKrausChain, krausPushforwardChain]
  | L + 1, OV, Sig => by
    let OV' : Fin L → Matrix d d ℝ := fun i => OV i.castSucc
    rw [resKrausChain_succ, krausPushforwardChain_append]
    simp only [krausPushforwardChain, krausPushforward_resKraus]
    rw [resKraus_pushforwardChain_eq_sum_pathOV_conj OV' Sig]
    rw [sum_finset_fin_succ]
    congr 1
    · refine Finset.sum_congr rfl fun S' _ => ?_
      simp only [pathOV, last_notMem_liftInit, ↓reduceIte, restrictInit_liftInit, OV']
    · rw [Matrix.mul_sum, Matrix.sum_mul]
      refine Finset.sum_congr rfl fun S' _ => ?_
      simp only [pathOV, last_mem_liftInitWithLast, ↓reduceIte, restrictInit_liftInitWithLast, OV',
        Matrix.transpose_mul, Matrix.mul_assoc]

end ResidualKrausChannel

section FourPowFirewallCertificate

variable {d : Type*} [Fintype d] [DecidableEq d]

theorem pathBilinear_gram_factor {r : Type*} [Fintype r] {L : ℕ}
    (OV : Fin L → Matrix d d ℝ) (B : Matrix r d ℝ) (S₁ S₂ : Finset (Fin L)) :
    pathBilinear OV S₁ S₂ (Bᵀ * B) = (B * (pathOV OV S₁)ᵀ)ᵀ * (B * (pathOV OV S₂)ᵀ) := by
  rw [pathBilinear_eq_mul, Matrix.transpose_mul, Matrix.transpose_transpose]
  simp only [Matrix.mul_assoc]

theorem proj_pathBilinear_gram_factor {r : Type*} [Fintype r] {L : ℕ}
    (OV : Fin L → Matrix d d ℝ) (B : Matrix r d ℝ) (P : Matrix d d ℝ) (hPsym : P.IsSymm)
    (S₁ S₂ : Finset (Fin L)) :
    P * pathBilinear OV S₁ S₂ (Bᵀ * B) * P =
      (B * (pathOV OV S₁)ᵀ * P)ᵀ * (B * (pathOV OV S₂)ᵀ * P) := by
  rw [pathBilinear_gram_factor, Matrix.transpose_mul (B * (pathOV OV S₁)ᵀ) P, hPsym.eq]
  simp only [Matrix.mul_assoc]

theorem resKraus_trace_eq_sum_frobSq {r : Type*} [Fintype r] {L : ℕ}
    (OV : Fin L → Matrix d d ℝ) (B : Matrix r d ℝ) (P : Matrix d d ℝ)
    (hPsym : P.IsSymm) (hPidem : P * P = P) :
    (P * krausPullbackChain (resKrausChain OV) (Bᵀ * B)).trace =
      ∑ S : Finset (Fin L), frobNormSq (B * (pathOV OV S)ᵀ * P) := by
  rw [resKraus_pullbackChain_eq_sum_diag_pathBilinear, Matrix.mul_sum, Matrix.trace_sum]
  refine Finset.sum_congr rfl fun S _ => ?_
  rw [Matrix.trace_mul_comm, pathBilinear_gram_factor]
  exact circuit_key_trace_eq_frobSq (B * (pathOV OV S)ᵀ) P hPsym hPidem

theorem resKraus_pushforward_trace_eq_sum_frobSq {r : Type*} [Fintype r] {L : ℕ}
    (OV : Fin L → Matrix d d ℝ) (B : Matrix r d ℝ) (P : Matrix d d ℝ)
    (hPsym : P.IsSymm) (hPidem : P * P = P) :
    (krausPushforwardChain (resKrausChain OV) P * (Bᵀ * B)).trace =
      ∑ S : Finset (Fin L), frobNormSq (B * (pathOV OV S)ᵀ * P) := by
  rw [← kraus_lhop_duality (resKrausChain OV) P (Bᵀ * B)]
  exact resKraus_trace_eq_sum_frobSq OV B P hPsym hPidem

theorem resKraus_trace_nonneg {r : Type*} [Fintype r] {L : ℕ}
    (OV : Fin L → Matrix d d ℝ) (B : Matrix r d ℝ) (P : Matrix d d ℝ)
    (hPsym : P.IsSymm) (hPidem : P * P = P) :
    0 ≤ (P * krausPullbackChain (resKrausChain OV) (Bᵀ * B)).trace := by
  rw [resKraus_trace_eq_sum_frobSq OV B P hPsym hPidem]
  exact Finset.sum_nonneg fun S _ => frobNormSq_nonneg _

private lemma frobNormSq_eq_zero_iff {r c : Type*} [Fintype r] [Fintype c] (M : Matrix r c ℝ) :
    frobNormSq M = 0 ↔ M = 0 := by
  unfold frobNormSq
  constructor
  · intro hsum
    have hrow : ∀ a ∈ (Finset.univ : Finset r), ∑ b : c, (M a b) ^ 2 = 0 :=
      (Finset.sum_eq_zero_iff_of_nonneg fun a _ =>
        Finset.sum_nonneg fun b _ => sq_nonneg _).mp hsum
    ext a b
    have hab := (Finset.sum_eq_zero_iff_of_nonneg fun k _ => sq_nonneg _).mp
      (hrow a (Finset.mem_univ a)) b (Finset.mem_univ b)
    exact sq_eq_zero_iff.mp hab
  · intro h0; simp [h0]

/-- **Single-Scalar `O(L)` Certificate ↔ All `2^L` Virtual Paths Annihilated.** -/
theorem resKraus_trace_zero_iff_all_paths_annihilated {r : Type*} [Fintype r] {L : ℕ}
    (OV : Fin L → Matrix d d ℝ) (B : Matrix r d ℝ) (P : Matrix d d ℝ)
    (hPsym : P.IsSymm) (hPidem : P * P = P) :
    (P * krausPullbackChain (resKrausChain OV) (Bᵀ * B)).trace = 0 ↔
      ∀ S : Finset (Fin L), B * (pathOV OV S)ᵀ * P = 0 := by
  rw [resKraus_trace_eq_sum_frobSq OV B P hPsym hPidem,
    Finset.sum_eq_zero_iff_of_nonneg fun S _ => frobNormSq_nonneg _]
  exact ⟨fun h S => (frobNormSq_eq_zero_iff _).mp (h S (Finset.mem_univ S)),
    fun h S _ => (frobNormSq_eq_zero_iff _).mpr (h S)⟩

/-- **Single-Scalar `O(L)` Certificate ↔ All `4^L` Coherent Cross-Path Terms Zero.** -/
theorem resKraus_trace_zero_iff_all_four_pow_cross_paths_zero {r : Type*} [Fintype r] {L : ℕ}
    (OV : Fin L → Matrix d d ℝ) (B : Matrix r d ℝ) (P : Matrix d d ℝ)
    (hPsym : P.IsSymm) (hPidem : P * P = P) :
    (P * krausPullbackChain (resKrausChain OV) (Bᵀ * B)).trace = 0 ↔
      ∀ S₁ S₂ : Finset (Fin L), P * pathBilinear OV S₁ S₂ (Bᵀ * B) * P = 0 := by
  rw [resKraus_trace_zero_iff_all_paths_annihilated OV B P hPsym hPidem]
  constructor
  · intro hall S₁ S₂
    rw [proj_pathBilinear_gram_factor OV B P hPsym S₁ S₂, hall S₁, hall S₂]; simp
  · intro hcross S
    have hdiag : (B * (pathOV OV S)ᵀ * P)ᵀ * (B * (pathOV OV S)ᵀ * P) = 0 := by
      rw [← proj_pathBilinear_gram_factor OV B P hPsym S S]; exact hcross S S
    have htr : ((B * (pathOV OV S)ᵀ * P)ᵀ * (B * (pathOV OV S)ᵀ * P)).trace = 0 := by
      rw [hdiag, Matrix.trace_zero]
    have hfrob : frobNormSq (B * (pathOV OV S)ᵀ * P) = 0 := by
      have htr' : ((B * (pathOV OV S)ᵀ * P)ᵀ * (B * (pathOV OV S)ᵀ * P)).trace =
          frobNormSq (B * (pathOV OV S)ᵀ * P) := by
        simp only [frobNormSq, Matrix.trace, Matrix.diag, Matrix.mul_apply, Matrix.transpose_apply]
        rw [Finset.sum_comm]
        refine Finset.sum_congr rfl fun a _ => Finset.sum_congr rfl fun j _ => by ring
      linarith
    exact (frobNormSq_eq_zero_iff _).mp hfrob

theorem resKraus_trace_zero_implies_right_cross_paths_zero {r : Type*} [Fintype r] {L : ℕ}
    (OV : Fin L → Matrix d d ℝ) (B : Matrix r d ℝ) (P : Matrix d d ℝ)
    (hPsym : P.IsSymm) (hPidem : P * P = P)
    (hcert : (P * krausPullbackChain (resKrausChain OV) (Bᵀ * B)).trace = 0)
    (S₁ S₂ : Finset (Fin L)) :
    pathBilinear OV S₁ S₂ (Bᵀ * B) * P = 0 := by
  have hall := (resKraus_trace_zero_iff_all_paths_annihilated OV B P hPsym hPidem).mp hcert
  rw [pathBilinear_gram_factor, Matrix.mul_assoc, hall S₂, Matrix.mul_zero]

theorem resKraus_trace_zero_implies_left_cross_paths_zero {r : Type*} [Fintype r] {L : ℕ}
    (OV : Fin L → Matrix d d ℝ) (B : Matrix r d ℝ) (P : Matrix d d ℝ)
    (hPsym : P.IsSymm) (hPidem : P * P = P)
    (hcert : (P * krausPullbackChain (resKrausChain OV) (Bᵀ * B)).trace = 0)
    (S₁ S₂ : Finset (Fin L)) :
    P * pathBilinear OV S₁ S₂ (Bᵀ * B) = 0 := by
  have hall := (resKraus_trace_zero_iff_all_paths_annihilated OV B P hPsym hPidem).mp hcert
  rw [pathBilinear_gram_factor, ← Matrix.mul_assoc, ← hPsym.eq, ← Matrix.transpose_mul, hall S₁]
  simp

omit [DecidableEq d] in
theorem stackOut_add_linear {N : Type*} [Fintype N] [DecidableEq N] :
    ∀ {L : ℕ} (A : Fin L → Matrix N N ℝ) (OV : Fin L → Matrix d d ℝ) (X₀ Y : Matrix N d ℝ),
      stackOut A OV (X₀ + Y) = stackOut A OV X₀ + stackOut A OV Y
  | 0, _, _, _, _ => rfl
  | L + 1, A, OV, X₀, Y => by
    change stackOut (fun i : Fin L => A i.castSucc) (fun i : Fin L => OV i.castSucc) (X₀ + Y) +
        A (Fin.last L) *
          stackOut (fun i : Fin L => A i.castSucc) (fun i : Fin L => OV i.castSucc) (X₀ + Y) *
          OV (Fin.last L) =
      (stackOut (fun i : Fin L => A i.castSucc) (fun i : Fin L => OV i.castSucc) X₀ +
        A (Fin.last L) *
          stackOut (fun i : Fin L => A i.castSucc) (fun i : Fin L => OV i.castSucc) X₀ *
          OV (Fin.last L)) +
      (stackOut (fun i : Fin L => A i.castSucc) (fun i : Fin L => OV i.castSucc) Y +
        A (Fin.last L) *
          stackOut (fun i : Fin L => A i.castSucc) (fun i : Fin L => OV i.castSucc) Y *
          OV (Fin.last L))
    rw [stackOut_add_linear (fun i : Fin L => A i.castSucc) (fun i : Fin L => OV i.castSucc) X₀ Y,
      Matrix.mul_add, Matrix.add_mul]
    abel

omit [DecidableEq d] in
private lemma mat_mul_row_symm_eq_mulVec {N : Type*} [Fintype N]
    (Z : Matrix N d ℝ) (P : Matrix d d ℝ) (hPsym : P.IsSymm) (j : N) :
    (Z * P) j = P.mulVec (Z j) := by
  funext c
  simp only [Matrix.mul_apply, Matrix.mulVec, dotProduct]
  refine Finset.sum_congr rfl fun k _ => ?_
  have hpk : P k c = P c k := by
    have h := congrFun (congrFun hPsym.eq c) k; simpa [Matrix.transpose_apply] using h
  rw [hpk, mul_comm]

omit [DecidableEq d] in
private lemma mulVec_finset_sum_rect {ι r : Type*} [Fintype r]
    (M : Matrix r d ℝ) (s : Finset ι) (f : ι → d → ℝ) :
    M.mulVec (∑ k ∈ s, f k) = ∑ k ∈ s, M.mulVec (f k) := by
  funext a; simp only [Matrix.mulVec, dotProduct, Finset.sum_apply, Finset.mul_sum]; exact Finset.sum_comm

private lemma factor_stackOut_proj_row {N r : Type*} [Fintype N] [DecidableEq N] [Fintype r]
    {L : ℕ} (A : Fin L → Matrix N N ℝ) (OV : Fin L → Matrix d d ℝ)
    (B : Matrix r d ℝ) (P : Matrix d d ℝ) (hPsym : P.IsSymm)
    (Z : Matrix N d ℝ) (i : N) :
    B.mulVec (stackOut A OV (Z * P) i) =
      ∑ S : Finset (Fin L), ∑ j : N,
        pathAttn A S i j • ((B * (pathOV OV S)ᵀ * P).mulVec (Z j)) := by
  rw [stackOut_row_eq_sum_pathOutput, mulVec_finset_sum_rect]
  refine Finset.sum_congr rfl fun S _ => ?_
  rw [pathOutput_row_eq_sum, mulVec_finset_sum_rect]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [Matrix.mulVec_smul, mat_mul_row_symm_eq_mulVec Z P hPsym j,
    Matrix.mulVec_mulVec, Matrix.mulVec_mulVec, Matrix.mul_assoc]

omit [DecidableEq d] in
private lemma stackBilinearReadout_gram_eq_norm_sq {N r : Type*} [Fintype N] [DecidableEq N]
    [Fintype r] {L : ℕ} (A : Fin L → Matrix N N ℝ) (OV : Fin L → Matrix d d ℝ)
    (B : Matrix r d ℝ) (X : Matrix N d ℝ) (i : N) :
    stackBilinearReadout A OV (Bᵀ * B) X i =
      ‖WithLp.toLp 2 (B.mulVec (stackOut A OV X i))‖ ^ 2 := by
  unfold stackBilinearReadout
  rw [← Matrix.mulVec_mulVec, Matrix.dotProduct_mulVec, Matrix.vecMul_transpose,
    EuclideanSpace.norm_sq_eq]
  simp only [dotProduct, Real.norm_eq_abs, sq_abs]
  refine Finset.sum_congr rfl fun a _ => (sq _).symm

theorem resKraus_trace_zero_implies_stackOut_proj_annihilated {N r : Type*}
    [Fintype N] [DecidableEq N] [Fintype r] {L : ℕ}
    (OV : Fin L → Matrix d d ℝ) (B : Matrix r d ℝ) (P : Matrix d d ℝ)
    (hPsym : P.IsSymm) (hPidem : P * P = P)
    (hcert : (P * krausPullbackChain (resKrausChain OV) (Bᵀ * B)).trace = 0)
    (A : Fin L → Matrix N N ℝ) (Z : Matrix N d ℝ) (i : N) :
    B.mulVec (stackOut A OV (Z * P) i) = 0 := by
  have hall := (resKraus_trace_zero_iff_all_paths_annihilated OV B P hPsym hPidem).mp hcert
  rw [factor_stackOut_proj_row A OV B P hPsym Z i]
  exact Finset.sum_eq_zero fun S _ => Finset.sum_eq_zero fun j _ => by simp [hall S]

/-- **Exact Zero Readout Drift Under `X₀ ↦ X₀ + Z * P` Across All Attention Patterns.** -/
theorem resKraus_trace_zero_implies_stackBilinearReadout_invariant {N r : Type*}
    [Fintype N] [DecidableEq N] [Fintype r] {L : ℕ}
    (OV : Fin L → Matrix d d ℝ) (B : Matrix r d ℝ) (P : Matrix d d ℝ)
    (hPsym : P.IsSymm) (hPidem : P * P = P)
    (hcert : (P * krausPullbackChain (resKrausChain OV) (Bᵀ * B)).trace = 0)
    (A : Fin L → Matrix N N ℝ) (X₀ Z : Matrix N d ℝ) (i : N) :
    stackBilinearReadout A OV (Bᵀ * B) (X₀ + Z * P) i =
      stackBilinearReadout A OV (Bᵀ * B) X₀ i := by
  rw [stackBilinearReadout_gram_eq_norm_sq, stackBilinearReadout_gram_eq_norm_sq,
    stackOut_add_linear]
  have hrow : (stackOut A OV X₀ + stackOut A OV (Z * P)) i =
      stackOut A OV X₀ i + stackOut A OV (Z * P) i := rfl
  rw [hrow, Matrix.mulVec_add,
    resKraus_trace_zero_implies_stackOut_proj_annihilated OV B P hPsym hPidem hcert A Z i,
    add_zero]

private def gateAttn {N : Type*} [DecidableEq N] {L : ℕ} (T : Finset (Fin L)) :
    Fin L → Matrix N N ℝ :=
  fun ℓ => if ℓ ∈ T then 1 else 0

private lemma pathAttn_gateAttn {N : Type*} [Fintype N] [DecidableEq N] :
    ∀ {L : ℕ} (T S : Finset (Fin L)),
      pathAttn (gateAttn (N := N) T) S = if S ⊆ T then 1 else 0
  | 0, T, S => by
    have hS : S = ∅ := Finset.eq_empty_of_isEmpty S; subst hS; simp [pathAttn]
  | L + 1, T, S => by
    have hcast :
        (fun i : Fin L => gateAttn (N := N) T i.castSucc) = gateAttn (N := N) (restrictInit T) := by
      funext i; simp [gateAttn, restrictInit]
    unfold pathAttn
    rw [hcast, pathAttn_gateAttn (restrictInit T) (restrictInit S)]
    have hsub_iff : S ⊆ T ↔
        (Fin.last L ∈ S → Fin.last L ∈ T) ∧ restrictInit S ⊆ restrictInit T := by
      constructor
      · intro h
        refine ⟨fun hmem => h hmem, fun i hi => ?_⟩
        rw [mem_restrictInit_iff] at hi ⊢; exact h hi
      · rintro ⟨hlast, hinit⟩ j hj
        refine Fin.lastCases ?_ (fun i => ?_) j hj
        · exact hlast
        · intro hi; exact (mem_restrictInit_iff T i).mp (hinit ((mem_restrictInit_iff S i).mpr hi))
    by_cases hS : Fin.last L ∈ S
    · simp only [hS, ↓reduceIte, gateAttn]
      by_cases hT : Fin.last L ∈ T
      · simp only [hT, ↓reduceIte, Matrix.one_mul]
        have hiff : S ⊆ T ↔ restrictInit S ⊆ restrictInit T := by rw [hsub_iff]; simp [hT]
        by_cases hr : restrictInit S ⊆ restrictInit T
        · simp [hr, hiff.mpr hr]
        · simp [hr, show ¬ S ⊆ T from fun h => hr (hiff.mp h)]
      · simp only [hT, ↓reduceIte, Matrix.zero_mul]
        have hnot : ¬ S ⊆ T := fun h => hT (h hS); simp [hnot]
    · simp only [hS, ↓reduceIte]
      have hiff : S ⊆ T ↔ restrictInit S ⊆ restrictInit T := by rw [hsub_iff]; simp [hS]
      by_cases hr : restrictInit S ⊆ restrictInit T
      · simp [hr, hiff.mpr hr]
      · simp [hr, show ¬ S ⊆ T from fun h => hr (hiff.mp h)]

/-- **Exact Full-Stack Readout Converse (`↔`).** -/
theorem resKraus_trace_zero_iff_all_perturbation_readout_zero {N r : Type*}
    [Fintype N] [DecidableEq N] [Nonempty N] [Fintype r] {L : ℕ}
    (OV : Fin L → Matrix d d ℝ) (B : Matrix r d ℝ) (P : Matrix d d ℝ)
    (hPsym : P.IsSymm) (hPidem : P * P = P) :
    (P * krausPullbackChain (resKrausChain OV) (Bᵀ * B)).trace = 0 ↔
      ∀ (A : Fin L → Matrix N N ℝ) (Z : Matrix N d ℝ) (i : N),
        stackBilinearReadout A OV (Bᵀ * B) (Z * P) i = 0 := by
  constructor
  · intro hcert A Z i
    rw [stackBilinearReadout_gram_eq_norm_sq,
      resKraus_trace_zero_implies_stackOut_proj_annihilated OV B P hPsym hPidem hcert A Z i]
    simp
  · intro hall
    rw [resKraus_trace_zero_iff_all_paths_annihilated OV B P hPsym hPidem]
    obtain ⟨i₀⟩ := ‹Nonempty N›
    have hgate : ∀ (T : Finset (Fin L)) (v : d → ℝ),
        ∑ S ∈ T.powerset, (B * (pathOV OV S)ᵀ * P).mulVec v = 0 := by
      intro T v
      let Z : Matrix N d ℝ := fun _ c => v c
      have hro := hall (gateAttn T) Z i₀
      rw [stackBilinearReadout_gram_eq_norm_sq, sq_eq_zero_iff, norm_eq_zero] at hro
      have hvec : B.mulVec (stackOut (gateAttn T) OV (Z * P) i₀) = 0 := congrArg WithLp.ofLp hro
      rw [factor_stackOut_proj_row (gateAttn T) OV B P hPsym Z i₀] at hvec
      have hsum :
          (∑ S : Finset (Fin L), ∑ j : N,
              pathAttn (gateAttn T) S i₀ j • ((B * (pathOV OV S)ᵀ * P).mulVec (Z j))) =
            ∑ S ∈ T.powerset, (B * (pathOV OV S)ᵀ * P).mulVec v := by
        have hterm : ∀ S : Finset (Fin L),
            (∑ j : N, pathAttn (gateAttn T) S i₀ j • ((B * (pathOV OV S)ᵀ * P).mulVec (Z j))) =
              if S ⊆ T then (B * (pathOV OV S)ᵀ * P).mulVec v else 0 := by
          intro S; rw [pathAttn_gateAttn T S]
          split_ifs with hsub
          · rw [Finset.sum_eq_single i₀]
            · simp [Z]
            · intro j _ hj; simp [Ne.symm hj]
            · intro h; exact (h (Finset.mem_univ i₀)).elim
          · simp
        simp_rw [hterm]; rw [← Finset.sum_filter]
        refine Finset.sum_congr ?_ (fun _ _ => rfl)
        ext S; simp [Finset.mem_powerset]
      rw [hsum] at hvec; exact hvec
    have hind : ∀ (k : ℕ) (T : Finset (Fin L)), T.card = k →
        ∀ v : d → ℝ, (B * (pathOV OV T)ᵀ * P).mulVec v = 0 := by
      intro k
      induction k using Nat.strong_induction_on with
      | _ k ih =>
        intro T hcard v
        have hsum := hgate T v
        rw [← Finset.add_sum_erase T.powerset (fun S => (B * (pathOV OV S)ᵀ * P).mulVec v)
          (Finset.mem_powerset.mpr (Subset.refl T))] at hsum
        have hrest :
            ∑ S ∈ T.powerset.erase T, (B * (pathOV OV S)ᵀ * P).mulVec v = 0 := by
          refine Finset.sum_eq_zero fun S hS => ?_
          have hne : S ≠ T := (Finset.mem_erase.mp hS).1
          have hsub : S ⊆ T := Finset.mem_powerset.mp (Finset.mem_erase.mp hS).2
          have hlt : S.card < k := hcard ▸ Finset.card_lt_card (Finset.ssubset_iff_subset_ne.mpr ⟨hsub, hne⟩)
          exact ih S.card hlt S rfl v
        rw [hrest, add_zero] at hsum; exact hsum
    intro S; ext a j
    have ha := congrFun (hind S.card S rfl (Pi.single j (1 : ℝ))) a
    simpa [Matrix.mulVec, dotProduct, Pi.single_apply] using ha

end FourPowFirewallCertificate

section EpsilonLeakageBounds

variable {d : Type*} [Fintype d] [DecidableEq d]

theorem resKraus_eps_leakage_frob_sum_sq_bound {r : Type*} [Fintype r] {L : ℕ}
    (OV : Fin L → Matrix d d ℝ) (B : Matrix r d ℝ) (P : Matrix d d ℝ) (ε : ℝ)
    (hPsym : P.IsSymm) (hPidem : P * P = P)
    (hε : (P * krausPullbackChain (resKrausChain OV) (Bᵀ * B)).trace ≤ ε) :
    (∑ S : Finset (Fin L), frobNorm (B * (pathOV OV S)ᵀ * P)) ^ 2 ≤ (2 : ℝ) ^ L * ε := by
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq (Finset.univ : Finset (Finset (Fin L)))
    (fun _ => (1 : ℝ)) (fun S => frobNorm (B * (pathOV OV S)ᵀ * P))
  have hlhs :
      (∑ S : Finset (Fin L), (1 : ℝ) * frobNorm (B * (pathOV OV S)ᵀ * P)) =
        ∑ S : Finset (Fin L), frobNorm (B * (pathOV OV S)ᵀ * P) :=
    Finset.sum_congr rfl fun _ _ => one_mul _
  have hcard : (∑ _S : Finset (Fin L), (1 : ℝ) ^ 2) = (2 : ℝ) ^ L := by simp [Finset.sum_const]
  have hsq :
      (∑ S : Finset (Fin L), frobNorm (B * (pathOV OV S)ᵀ * P) ^ 2) =
        (P * krausPullbackChain (resKrausChain OV) (Bᵀ * B)).trace := by
    rw [resKraus_trace_eq_sum_frobSq OV B P hPsym hPidem]
    exact Finset.sum_congr rfl fun S _ => Real.sq_sqrt (frobNormSq_nonneg _)
  rw [hlhs, hcard, hsq] at hcs
  exact le_trans hcs (mul_le_mul_of_nonneg_left hε (by positivity))

/-- **Quantitative `ε`-Leakage `2^L * ε` Coherent `4^L` Frobenius Sum Bound.** -/
theorem resKraus_eps_leakage_four_pow_frob_sum_bound {r : Type*} [Fintype r] {L : ℕ}
    (OV : Fin L → Matrix d d ℝ) (B : Matrix r d ℝ) (P : Matrix d d ℝ) (ε : ℝ)
    (hPsym : P.IsSymm) (hPidem : P * P = P)
    (hε : (P * krausPullbackChain (resKrausChain OV) (Bᵀ * B)).trace ≤ ε) :
    ∑ S₁ : Finset (Fin L), ∑ S₂ : Finset (Fin L),
      frobNorm (P * pathBilinear OV S₁ S₂ (Bᵀ * B) * P) ≤ (2 : ℝ) ^ L * ε := by
  have hterm : ∀ S₁ S₂ : Finset (Fin L),
      frobNorm (P * pathBilinear OV S₁ S₂ (Bᵀ * B) * P) ≤
        frobNorm (B * (pathOV OV S₁)ᵀ * P) * frobNorm (B * (pathOV OV S₂)ᵀ * P) := fun S₁ S₂ => by
    rw [proj_pathBilinear_gram_factor OV B P hPsym S₁ S₂]
    calc frobNorm ((B * (pathOV OV S₁)ᵀ * P)ᵀ * (B * (pathOV OV S₂)ᵀ * P))
        ≤ frobNorm (B * (pathOV OV S₁)ᵀ * P)ᵀ * frobNorm (B * (pathOV OV S₂)ᵀ * P) :=
          frobNorm_mul_le _ _
      _ = frobNorm (B * (pathOV OV S₁)ᵀ * P) * frobNorm (B * (pathOV OV S₂)ᵀ * P) := by
          rw [frobNorm_transpose]
  calc ∑ S₁ : Finset (Fin L), ∑ S₂ : Finset (Fin L),
        frobNorm (P * pathBilinear OV S₁ S₂ (Bᵀ * B) * P)
      ≤ ∑ S₁ : Finset (Fin L), ∑ S₂ : Finset (Fin L),
          frobNorm (B * (pathOV OV S₁)ᵀ * P) * frobNorm (B * (pathOV OV S₂)ᵀ * P) :=
        Finset.sum_le_sum fun S₁ _ => Finset.sum_le_sum fun S₂ _ => hterm S₁ S₂
    _ = (∑ S : Finset (Fin L), frobNorm (B * (pathOV OV S)ᵀ * P)) ^ 2 := by
        rw [sq, Finset.sum_mul]
        refine Finset.sum_congr rfl fun S₁ _ => (Finset.mul_sum _ _ _).symm
    _ ≤ (2 : ℝ) ^ L * ε := resKraus_eps_leakage_frob_sum_sq_bound OV B P ε hPsym hPidem hε

theorem resKraus_eps_leakage_weighted_four_pow_frob_bound {r : Type*} [Fintype r] {L : ℕ}
    (OV : Fin L → Matrix d d ℝ) (B : Matrix r d ℝ) (P : Matrix d d ℝ)
    (w : Finset (Fin L) → ℝ) (ε : ℝ)
    (hPsym : P.IsSymm) (hPidem : P * P = P) (hw : ∀ S, |w S| ≤ 1)
    (hε : (P * krausPullbackChain (resKrausChain OV) (Bᵀ * B)).trace ≤ ε) :
    ∑ S₁ : Finset (Fin L), ∑ S₂ : Finset (Fin L),
      |w S₁ * w S₂| * frobNorm (P * pathBilinear OV S₁ S₂ (Bᵀ * B) * P) ≤ (2 : ℝ) ^ L * ε := by
  have hle :
      ∑ S₁ : Finset (Fin L), ∑ S₂ : Finset (Fin L),
        |w S₁ * w S₂| * frobNorm (P * pathBilinear OV S₁ S₂ (Bᵀ * B) * P) ≤
      ∑ S₁ : Finset (Fin L), ∑ S₂ : Finset (Fin L),
        frobNorm (P * pathBilinear OV S₁ S₂ (Bᵀ * B) * P) := by
    refine Finset.sum_le_sum fun S₁ _ => Finset.sum_le_sum fun S₂ _ => ?_
    have hw12 : |w S₁ * w S₂| ≤ 1 := by
      rw [abs_mul]
      calc |w S₁| * |w S₂| ≤ 1 * 1 := mul_le_mul (hw S₁) (hw S₂) (abs_nonneg _) zero_le_one
        _ = 1 := one_mul 1
    calc |w S₁ * w S₂| * frobNorm (P * pathBilinear OV S₁ S₂ (Bᵀ * B) * P)
        ≤ 1 * frobNorm (P * pathBilinear OV S₁ S₂ (Bᵀ * B) * P) :=
          mul_le_mul_of_nonneg_right hw12 (Real.sqrt_nonneg _)
      _ = frobNorm (P * pathBilinear OV S₁ S₂ (Bᵀ * B) * P) := one_mul _
  exact le_trans hle (resKraus_eps_leakage_four_pow_frob_sum_bound OV B P ε hPsym hPidem hε)

/-- **Coherent `4^L` Operator-Sum Trace Bound (`≤ 2^L * ε`).** -/
theorem resKraus_eps_leakage_coherent_trace_bound {r : Type*} [Fintype r] {L : ℕ}
    (OV : Fin L → Matrix d d ℝ) (B : Matrix r d ℝ) (P : Matrix d d ℝ) (ε : ℝ)
    (hPsym : P.IsSymm) (hPidem : P * P = P)
    (hε : (P * krausPullbackChain (resKrausChain OV) (Bᵀ * B)).trace ≤ ε) :
    (∑ S₁ : Finset (Fin L), ∑ S₂ : Finset (Fin L),
      P * pathBilinear OV S₁ S₂ (Bᵀ * B) * P).trace ≤ (2 : ℝ) ^ L * ε := by
  let Msum : Matrix r d ℝ := ∑ S : Finset (Fin L), B * (pathOV OV S)ᵀ * P
  have hsum_eq :
      (∑ S₁ : Finset (Fin L), ∑ S₂ : Finset (Fin L), P * pathBilinear OV S₁ S₂ (Bᵀ * B) * P) =
        Msumᵀ * Msum := by
    dsimp only [Msum]
    rw [Matrix.transpose_sum, Matrix.sum_mul]
    refine Finset.sum_congr rfl fun S₁ _ => ?_
    rw [Matrix.mul_sum]
    exact Finset.sum_congr rfl fun S₂ _ => proj_pathBilinear_gram_factor OV B P hPsym S₁ S₂
  have htr_eq : (Msumᵀ * Msum).trace = frobNormSq Msum := by
    simp only [frobNormSq, Matrix.trace, Matrix.diag, Matrix.mul_apply, Matrix.transpose_apply]
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun a _ => Finset.sum_congr rfl fun j _ => by ring
  rw [hsum_eq, htr_eq]
  have hentry : ∀ a : r, ∀ j : d,
      (Msum a j) ^ 2 ≤ (2 : ℝ) ^ L * ∑ S : Finset (Fin L), ((B * (pathOV OV S)ᵀ * P) a j) ^ 2 := by
    intro a j
    have hcs := Finset.sum_mul_sq_le_sq_mul_sq (Finset.univ : Finset (Finset (Fin L)))
      (fun _ => (1 : ℝ)) (fun S => (B * (pathOV OV S)ᵀ * P) a j)
    have hlhs :
        (∑ S : Finset (Fin L), (1 : ℝ) * (B * (pathOV OV S)ᵀ * P) a j) = Msum a j := by
      simp only [Msum, one_mul, Matrix.sum_apply]
    have hcard : (∑ _S : Finset (Fin L), (1 : ℝ) ^ 2) = (2 : ℝ) ^ L := by simp [Finset.sum_const]
    rw [hlhs, hcard] at hcs; exact hcs
  calc frobNormSq Msum
      = ∑ a : r, ∑ j : d, (Msum a j) ^ 2 := rfl
    _ ≤ ∑ a : r, ∑ j : d,
          (2 : ℝ) ^ L * ∑ S : Finset (Fin L), ((B * (pathOV OV S)ᵀ * P) a j) ^ 2 :=
        Finset.sum_le_sum fun a _ => Finset.sum_le_sum fun j _ => hentry a j
    _ = (2 : ℝ) ^ L * ∑ S : Finset (Fin L), frobNormSq (B * (pathOV OV S)ᵀ * P) := by
        simp_rw [← Finset.mul_sum]; congr 1
        calc ∑ a : r, ∑ j : d, ∑ S : Finset (Fin L), ((B * (pathOV OV S)ᵀ * P) a j) ^ 2
            = ∑ a : r, ∑ S : Finset (Fin L), ∑ j : d, ((B * (pathOV OV S)ᵀ * P) a j) ^ 2 :=
              Finset.sum_congr rfl fun a _ => Finset.sum_comm
          _ = ∑ S : Finset (Fin L), ∑ a : r, ∑ j : d, ((B * (pathOV OV S)ᵀ * P) a j) ^ 2 :=
              Finset.sum_comm
    _ = (2 : ℝ) ^ L * (P * krausPullbackChain (resKrausChain OV) (Bᵀ * B)).trace := by
        rw [resKraus_trace_eq_sum_frobSq OV B P hPsym hPidem]
    _ ≤ (2 : ℝ) ^ L * ε := mul_le_mul_of_nonneg_left hε (by positivity)

private lemma mulVec_norm_le_frobNorm {r c : Type*} [Fintype r] [Fintype c]
    (M : Matrix r c ℝ) (u : c → ℝ) :
    ‖WithLp.toLp 2 (M.mulVec u)‖ ≤ frobNorm M * ‖WithLp.toLp 2 u‖ := by
  have hsq :
      ‖WithLp.toLp 2 (M.mulVec u)‖ ^ 2 ≤ frobNormSq M * ‖WithLp.toLp 2 u‖ ^ 2 := by
    rw [EuclideanSpace.norm_sq_eq, EuclideanSpace.norm_sq_eq]
    simp only [Real.norm_eq_abs, sq_abs]
    unfold frobNormSq; rw [Finset.sum_mul]
    refine Finset.sum_le_sum fun a _ => ?_
    simpa only [Matrix.mulVec, dotProduct] using
      Finset.sum_mul_sq_le_sq_mul_sq Finset.univ (fun b => M a b) (fun b => u b)
  have hsqrt := Real.sqrt_le_sqrt hsq
  rw [Real.sqrt_sq (norm_nonneg _), Real.sqrt_mul (frobNormSq_nonneg M),
    Real.sqrt_sq (norm_nonneg _)] at hsqrt
  exact hsqrt

private lemma factor_stackOut_proj_norm_le {N r : Type*} [Fintype N] [DecidableEq N] [Fintype r]
    {L : ℕ} (A : Fin L → Matrix N N ℝ) (OV : Fin L → Matrix d d ℝ)
    (B : Matrix r d ℝ) (P : Matrix d d ℝ) (Z : Matrix N d ℝ) (R : ℝ)
    (hA : ∀ ℓ : Fin L, IsRowStochastic (A ℓ)) (hPsym : P.IsSymm)
    (hZ : ∀ j : N, ‖WithLp.toLp 2 (Z j)‖ ≤ R) (i : N) :
    ‖WithLp.toLp 2 (B.mulVec (stackOut A OV (Z * P) i))‖ ≤
      R * ∑ S : Finset (Fin L), frobNorm (B * (pathOV OV S)ᵀ * P) := by
  rw [factor_stackOut_proj_row A OV B P hPsym Z i]
  have hvec :
      WithLp.toLp 2 (∑ S : Finset (Fin L), ∑ j : N,
        pathAttn A S i j • ((B * (pathOV OV S)ᵀ * P).mulVec (Z j))) =
      ∑ S : Finset (Fin L), ∑ j : N,
        pathAttn A S i j • WithLp.toLp 2 ((B * (pathOV OV S)ᵀ * P).mulVec (Z j)) := by
    ext a; simp
  rw [hvec]
  calc ‖∑ S : Finset (Fin L), ∑ j : N,
          pathAttn A S i j • WithLp.toLp 2 ((B * (pathOV OV S)ᵀ * P).mulVec (Z j))‖
      ≤ ∑ S : Finset (Fin L), ‖∑ j : N,
          pathAttn A S i j • WithLp.toLp 2 ((B * (pathOV OV S)ᵀ * P).mulVec (Z j))‖ :=
        norm_sum_le _ _
    _ ≤ ∑ S : Finset (Fin L), ∑ j : N,
          ‖pathAttn A S i j • WithLp.toLp 2 ((B * (pathOV OV S)ᵀ * P).mulVec (Z j))‖ :=
        Finset.sum_le_sum fun S _ => norm_sum_le _ _
    _ ≤ ∑ S : Finset (Fin L), R * frobNorm (B * (pathOV OV S)ᵀ * P) := by
        refine Finset.sum_le_sum fun S _ => ?_
        have hS := pathAttn_isRowStochastic hA S
        calc ∑ j : N, ‖pathAttn A S i j • WithLp.toLp 2 ((B * (pathOV OV S)ᵀ * P).mulVec (Z j))‖
            ≤ ∑ j : N, pathAttn A S i j * (R * frobNorm (B * (pathOV OV S)ᵀ * P)) := by
              refine Finset.sum_le_sum fun j _ => ?_
              rw [norm_smul, Real.norm_eq_abs, abs_of_nonneg (hS.1 i j)]
              refine mul_le_mul_of_nonneg_left ?_ (hS.1 i j)
              have hmv := mulVec_norm_le_frobNorm (B * (pathOV OV S)ᵀ * P) (Z j)
              have hfn_nn : 0 ≤ frobNorm (B * (pathOV OV S)ᵀ * P) := Real.sqrt_nonneg _
              have hzm := mul_le_mul_of_nonneg_left (hZ j) hfn_nn
              linarith
          _ = (∑ j : N, pathAttn A S i j) * (R * frobNorm (B * (pathOV OV S)ᵀ * P)) :=
              (Finset.sum_mul _ _ _).symm
          _ = R * frobNorm (B * (pathOV OV S)ᵀ * P) := by rw [hS.2 i, one_mul]
    _ = R * ∑ S : Finset (Fin L), frobNorm (B * (pathOV OV S)ᵀ * P) :=
        (Finset.mul_sum _ _ _).symm

/-- **Row-Stochastic Pure Perturbation Readout `2^L R² ε` Bound.** -/
theorem resKraus_eps_leakage_row_stochastic_perturbation_readout_bound {N r : Type*}
    [Fintype N] [DecidableEq N] [Fintype r] {L : ℕ}
    (A : Fin L → Matrix N N ℝ) (OV : Fin L → Matrix d d ℝ)
    (B : Matrix r d ℝ) (P : Matrix d d ℝ) (Z : Matrix N d ℝ) (ε R : ℝ)
    (hA : ∀ ℓ : Fin L, IsRowStochastic (A ℓ))
    (hPsym : P.IsSymm) (hPidem : P * P = P)
    (hZ : ∀ j : N, ‖WithLp.toLp 2 (Z j)‖ ≤ R)
    (hε : (P * krausPullbackChain (resKrausChain OV) (Bᵀ * B)).trace ≤ ε)
    (i : N) :
    stackBilinearReadout A OV (Bᵀ * B) (Z * P) i ≤ (2 : ℝ) ^ L * R ^ 2 * ε := by
  rw [stackBilinearReadout_gram_eq_norm_sq]
  have hnorm := factor_stackOut_proj_norm_le A OV B P Z R hA hPsym hZ i
  have hsq :
      ‖WithLp.toLp 2 (B.mulVec (stackOut A OV (Z * P) i))‖ ^ 2 ≤
        (R * ∑ S : Finset (Fin L), frobNorm (B * (pathOV OV S)ᵀ * P)) ^ 2 :=
    pow_le_pow_left₀ (norm_nonneg _) hnorm 2
  have hcs := resKraus_eps_leakage_frob_sum_sq_bound OV B P ε hPsym hPidem hε
  calc ‖WithLp.toLp 2 (B.mulVec (stackOut A OV (Z * P) i))‖ ^ 2
      ≤ R ^ 2 * (∑ S : Finset (Fin L), frobNorm (B * (pathOV OV S)ᵀ * P)) ^ 2 := by
        simpa [mul_pow] using hsq
    _ ≤ R ^ 2 * ((2 : ℝ) ^ L * ε) := mul_le_mul_of_nonneg_left hcs (sq_nonneg R)
    _ = (2 : ℝ) ^ L * R ^ 2 * ε := by ring

/-- **Full Row-Stochastic Readout Drift Bound under `X₀ ↦ X₀ + Z * P`.** -/
theorem resKraus_eps_leakage_readout_drift_bound {N r : Type*}
    [Fintype N] [DecidableEq N] [Fintype r] {L : ℕ}
    (A : Fin L → Matrix N N ℝ) (OV : Fin L → Matrix d d ℝ)
    (B : Matrix r d ℝ) (P : Matrix d d ℝ) (X₀ Z : Matrix N d ℝ) (ε R : ℝ)
    (hA : ∀ ℓ : Fin L, IsRowStochastic (A ℓ))
    (hPsym : P.IsSymm) (hPidem : P * P = P)
    (hR : 0 ≤ R) (hZ : ∀ j : N, ‖WithLp.toLp 2 (Z j)‖ ≤ R)
    (hε : (P * krausPullbackChain (resKrausChain OV) (Bᵀ * B)).trace ≤ ε)
    (i : N) :
    |stackBilinearReadout A OV (Bᵀ * B) (X₀ + Z * P) i -
        stackBilinearReadout A OV (Bᵀ * B) X₀ i| ≤
      2 * Real.sqrt (stackBilinearReadout A OV (Bᵀ * B) X₀ i) *
        (R * Real.sqrt ((2 : ℝ) ^ L * ε)) + (2 : ℝ) ^ L * R ^ 2 * ε := by
  let y₀ : EuclideanSpace ℝ r := WithLp.toLp 2 (B.mulVec (stackOut A OV X₀ i))
  let δ : EuclideanSpace ℝ r := WithLp.toLp 2 (B.mulVec (stackOut A OV (Z * P) i))
  have hro0 : stackBilinearReadout A OV (Bᵀ * B) X₀ i = ‖y₀‖ ^ 2 :=
    stackBilinearReadout_gram_eq_norm_sq A OV B X₀ i
  have hro1 : stackBilinearReadout A OV (Bᵀ * B) (X₀ + Z * P) i = ‖y₀ + δ‖ ^ 2 := by
    rw [stackBilinearReadout_gram_eq_norm_sq, stackOut_add_linear]
    have hrow : (stackOut A OV X₀ + stackOut A OV (Z * P)) i =
        stackOut A OV X₀ i + stackOut A OV (Z * P) i := rfl
    rw [hrow, Matrix.mulVec_add]; rfl
  have hδsq : ‖δ‖ ^ 2 ≤ (2 : ℝ) ^ L * R ^ 2 * ε := by
    rw [← stackBilinearReadout_gram_eq_norm_sq A OV B (Z * P) i]
    exact resKraus_eps_leakage_row_stochastic_perturbation_readout_bound
      A OV B P Z ε R hA hPsym hPidem hZ hε i
  have hδ : ‖δ‖ ≤ R * Real.sqrt ((2 : ℝ) ^ L * ε) := by
    have hsqrt := Real.sqrt_le_sqrt hδsq
    rw [Real.sqrt_sq (norm_nonneg δ)] at hsqrt
    have hrhs : Real.sqrt ((2 : ℝ) ^ L * R ^ 2 * ε) = R * Real.sqrt ((2 : ℝ) ^ L * ε) := by
      have hre : (2 : ℝ) ^ L * R ^ 2 * ε = R ^ 2 * ((2 : ℝ) ^ L * ε) := by ring
      rw [hre, Real.sqrt_mul (sq_nonneg R), Real.sqrt_sq hR]
    linarith
  rw [hro1, hro0, Real.sqrt_sq (norm_nonneg y₀)]
  have hexp : ‖y₀ + δ‖ ^ 2 - ‖y₀‖ ^ 2 = 2 * inner ℝ y₀ δ + ‖δ‖ ^ 2 := by
    rw [norm_add_sq_real]; ring
  rw [hexp]
  have htri : |2 * inner ℝ y₀ δ + ‖δ‖ ^ 2| ≤ 2 * |inner ℝ y₀ δ| + ‖δ‖ ^ 2 := by
    calc |2 * inner ℝ y₀ δ + ‖δ‖ ^ 2|
        ≤ |2 * inner ℝ y₀ δ| + |‖δ‖ ^ 2| := abs_add_le _ _
      _ = 2 * |inner ℝ y₀ δ| + ‖δ‖ ^ 2 := by
          rw [abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 2), abs_of_nonneg (sq_nonneg ‖δ‖)]
  have hcs := abs_real_inner_le_norm y₀ δ
  have hlin : 2 * |inner ℝ y₀ δ| ≤ 2 * ‖y₀‖ * (R * Real.sqrt ((2 : ℝ) ^ L * ε)) := by
    have h1 : |inner ℝ y₀ δ| ≤ ‖y₀‖ * (R * Real.sqrt ((2 : ℝ) ^ L * ε)) :=
      le_trans hcs (mul_le_mul_of_nonneg_left hδ (norm_nonneg y₀))
    linarith
  linarith

end EpsilonLeakageBounds

section ConcreteKrausWitnesses

/-- Nontrivial proper rank-1 orthogonal projector `diag(1, 0)` on `ℝ²`. -/
def tightProj2 : Matrix (Fin 2) (Fin 2) ℝ :=
  Matrix.diagonal ![(1 : ℝ), 0]

/-- Identity OV stack at arbitrary depth `L` on `ℝ²`. -/
def tightOV (L : ℕ) : Fin L → Matrix (Fin 2) (Fin 2) ℝ :=
  fun _ => (1 : Matrix (Fin 2) (Fin 2) ℝ)

/-- Scaled rank-1 readout factor `c • diag(1, 0)` on `ℝ²`. -/
def tightB (c : ℝ) : Matrix (Fin 2) (Fin 2) ℝ :=
  c • tightProj2

theorem tightProj2_isSymm : tightProj2.IsSymm := by
  change (Matrix.diagonal ![(1 : ℝ), 0])ᵀ = Matrix.diagonal ![(1 : ℝ), 0]
  rw [Matrix.diagonal_transpose]

theorem tightProj2_idem : tightProj2 * tightProj2 = tightProj2 := by
  unfold tightProj2; rw [Matrix.diagonal_mul_diagonal]
  congr 1; ext i; fin_cases i <;> norm_num

theorem tightProj2_ne_zero : tightProj2 ≠ 0 := by
  intro h; have h00 := congrFun (congrFun h 0) 0; simp [tightProj2] at h00

theorem tightProj2_ne_one : tightProj2 ≠ 1 := by
  intro h; have h11 := congrFun (congrFun h 1) 1; simp [tightProj2] at h11

private lemma pathOV_tightOV :
    ∀ {L : ℕ} (S : Finset (Fin L)), pathOV (tightOV L) S = 1
  | 0, _ => rfl
  | L + 1, S => by
    unfold pathOV
    have hcast : (fun i : Fin L => tightOV (L + 1) i.castSucc) = tightOV L := rfl
    rw [hcast, pathOV_tightOV (restrictInit S)]; simp [tightOV]

private lemma frobNormSq_smul_tightProj2 (c : ℝ) :
    frobNormSq (c • tightProj2) = c ^ 2 := by
  simp [frobNormSq, tightProj2, Fin.sum_univ_two]

theorem tight_kraus_trace_eq (L : ℕ) (c : ℝ) :
    (tightProj2 * krausPullbackChain (resKrausChain (tightOV L)) ((tightB c)ᵀ * tightB c)).trace =
      (2 : ℝ) ^ L * c ^ 2 := by
  rw [resKraus_trace_eq_sum_frobSq (tightOV L) (tightB c) tightProj2 tightProj2_isSymm tightProj2_idem]
  have hterm : ∀ S : Finset (Fin L),
      frobNormSq (tightB c * (pathOV (tightOV L) S)ᵀ * tightProj2) = c ^ 2 := fun S => by
    rw [pathOV_tightOV S, Matrix.transpose_one, Matrix.mul_one]
    unfold tightB; rw [Matrix.smul_mul, tightProj2_idem, frobNormSq_smul_tightProj2]
  simp_rw [hterm]; simp [Finset.sum_const]

theorem tight_four_pow_frob_sum_eq (L : ℕ) {c : ℝ} (hc : 0 ≤ c) :
    ∑ S₁ : Finset (Fin L), ∑ S₂ : Finset (Fin L),
      frobNorm (tightProj2 * pathBilinear (tightOV L) S₁ S₂ ((tightB c)ᵀ * tightB c) * tightProj2) =
      (2 : ℝ) ^ L * ((2 : ℝ) ^ L * c ^ 2) := by
  have hterm : ∀ S₁ S₂ : Finset (Fin L),
      frobNorm (tightProj2 * pathBilinear (tightOV L) S₁ S₂ ((tightB c)ᵀ * tightB c) * tightProj2) =
        c ^ 2 := fun S₁ S₂ => by
    rw [proj_pathBilinear_gram_factor (tightOV L) (tightB c) tightProj2 tightProj2_isSymm S₁ S₂,
      pathOV_tightOV S₁, pathOV_tightOV S₂, Matrix.transpose_one, Matrix.mul_one]
    unfold tightB
    rw [Matrix.smul_mul, tightProj2_idem, Matrix.transpose_smul, tightProj2_isSymm.eq,
      Matrix.smul_mul, Matrix.mul_smul, tightProj2_idem, smul_smul]
    unfold frobNorm
    rw [frobNormSq_smul_tightProj2 (c * c), Real.sqrt_sq (mul_nonneg hc hc), sq]
  simp_rw [hterm]
  simp only [Finset.sum_const, path_count_eq_two_pow, nsmul_eq_mul, Nat.cast_pow, Nat.cast_ofNat]

theorem tight_coherent_trace_eq (L : ℕ) (c : ℝ) :
    (∑ S₁ : Finset (Fin L), ∑ S₂ : Finset (Fin L),
      tightProj2 * pathBilinear (tightOV L) S₁ S₂ ((tightB c)ᵀ * tightB c) * tightProj2).trace =
      (2 : ℝ) ^ L * ((2 : ℝ) ^ L * c ^ 2) := by
  rw [Matrix.trace_sum]
  have hinner : ∀ S₁ : Finset (Fin L),
      (∑ S₂ : Finset (Fin L),
        tightProj2 * pathBilinear (tightOV L) S₁ S₂ ((tightB c)ᵀ * tightB c) * tightProj2).trace =
        (2 : ℝ) ^ L * c ^ 2 := fun S₁ => by
    rw [Matrix.trace_sum]
    have hterm : ∀ S₂ : Finset (Fin L),
        (tightProj2 * pathBilinear (tightOV L) S₁ S₂ ((tightB c)ᵀ * tightB c) * tightProj2).trace =
          c ^ 2 := fun S₂ => by
      rw [proj_pathBilinear_gram_factor (tightOV L) (tightB c) tightProj2 tightProj2_isSymm S₁ S₂,
        pathOV_tightOV S₁, pathOV_tightOV S₂, Matrix.transpose_one, Matrix.mul_one]
      unfold tightB
      rw [Matrix.smul_mul, tightProj2_idem, Matrix.transpose_smul, tightProj2_isSymm.eq,
        Matrix.smul_mul, Matrix.mul_smul, tightProj2_idem, smul_smul, Matrix.trace_smul,
        smul_eq_mul]
      have htr : tightProj2.trace = 1 := by simp [tightProj2, Matrix.trace_diagonal]
      rw [htr]; ring
    simp_rw [hterm]
    simp only [Finset.sum_const, path_count_eq_two_pow, nsmul_eq_mul, Nat.cast_pow, Nat.cast_ofNat]
  simp_rw [hinner]
  simp only [Finset.sum_const, path_count_eq_two_pow, nsmul_eq_mul, Nat.cast_pow, Nat.cast_ofNat]

private lemma pathAttn_const_one_fin1 :
    ∀ {L : ℕ} (S : Finset (Fin L)),
      pathAttn (fun _ : Fin L => (1 : Matrix (Fin 1) (Fin 1) ℝ)) S = 1
  | 0, _ => rfl
  | L + 1, S => by
    unfold pathAttn; have ih := pathAttn_const_one_fin1 (restrictInit S); split_ifs <;> simp [ih]

def tightUnitRow : Matrix (Fin 1) (Fin 2) ℝ :=
  fun _ j => if j = 0 then (1 : ℝ) else 0

theorem tight_perturbation_readout_eq (L : ℕ) (c : ℝ) :
    stackBilinearReadout
      (fun _ : Fin L => (1 : Matrix (Fin 1) (Fin 1) ℝ))
      (tightOV L) ((tightB c)ᵀ * tightB c)
      (tightUnitRow * tightProj2) 0 =
      (2 : ℝ) ^ L * ((2 : ℝ) ^ L * c ^ 2) := by
  let A1 : Fin L → Matrix (Fin 1) (Fin 1) ℝ := fun _ => 1
  rw [stackBilinearReadout_gram_eq_norm_sq, factor_stackOut_proj_row A1 (tightOV L) (tightB c)
    tightProj2 tightProj2_isSymm tightUnitRow 0]
  have hsum :
      (∑ S : Finset (Fin L), ∑ j : Fin 1,
        pathAttn A1 S 0 j •
          ((tightB c * (pathOV (tightOV L) S)ᵀ * tightProj2).mulVec (tightUnitRow j))) =
      fun a : Fin 2 => if a = 0 then (2 : ℝ) ^ L * c else 0 := by
    funext a
    simp only [Finset.sum_apply, Fin.sum_univ_one, A1, pathAttn_const_one_fin1, Matrix.one_apply_eq,
      one_smul, pathOV_tightOV, Matrix.transpose_one, Matrix.mul_one]
    have hterm :
        (tightB c * tightProj2).mulVec (tightUnitRow 0) a = if a = 0 then c else 0 := by
      unfold tightB; rw [Matrix.smul_mul, tightProj2_idem]
      change ∑ x : Fin 2, (c • tightProj2) a x * (if x = 0 then (1 : ℝ) else 0) =
        if a = 0 then c else 0
      fin_cases a <;> simp [tightProj2]
    rw [Finset.sum_congr rfl (fun _ _ => hterm)]
    fin_cases a <;> simp [Finset.sum_const]
  rw [hsum, EuclideanSpace.norm_sq_eq]
  simp only [Fin.sum_univ_two, Real.norm_eq_abs, sq_abs, ↓reduceIte,
    show (1 : Fin 2) ≠ 0 by decide]
  ring

def firewallB2 : Matrix (Fin 2) (Fin 2) ℝ :=
  Matrix.diagonal ![(0 : ℝ), 1]

def firewallOV2 (L : ℕ) : Fin L → Matrix (Fin 2) (Fin 2) ℝ :=
  fun _ => Matrix.diagonal ![(1 : ℝ), 2]

theorem firewallB2_ne_zero : firewallB2 ≠ 0 := by
  intro h; have h11 := congrFun (congrFun h 1) 1; simp [firewallB2] at h11

private lemma pathOV_firewallOV2_mul_tightProj2 :
    ∀ {L : ℕ} (S : Finset (Fin L)),
      firewallB2 * (pathOV (firewallOV2 L) S)ᵀ * tightProj2 = 0
  | 0, S => by
    have hS : S = ∅ := Finset.eq_empty_of_isEmpty S; subst hS
    ext i j; fin_cases i <;> fin_cases j <;> simp [pathOV, firewallB2, tightProj2, Matrix.mul_apply,
      Fin.sum_univ_two]
  | L + 1, S => by
    unfold pathOV
    have hcast : (fun i : Fin L => firewallOV2 (L + 1) i.castSucc) = firewallOV2 L := rfl
    rw [hcast]
    split_ifs
    · rw [Matrix.transpose_mul, ← Matrix.mul_assoc,
        show (firewallOV2 (L + 1) (Fin.last L))ᵀ = Matrix.diagonal ![(1 : ℝ), 2] by
          simp [firewallOV2, Matrix.diagonal_transpose]]
      have hcomm : firewallB2 * Matrix.diagonal ![(1 : ℝ), 2] = (2 : ℝ) • firewallB2 := by
        ext i j; fin_cases i <;> fin_cases j <;> simp [firewallB2, Matrix.mul_apply, Fin.sum_univ_two]
      rw [Matrix.mul_assoc firewallB2 (Matrix.diagonal ![(1 : ℝ), 2]), ← Matrix.mul_assoc firewallB2,
        hcomm, Matrix.smul_mul, Matrix.smul_mul, pathOV_firewallOV2_mul_tightProj2 (restrictInit S),
        smul_zero]
    · exact pathOV_firewallOV2_mul_tightProj2 (restrictInit S)

theorem firewall_witness_trace_eq_zero (L : ℕ) :
    (tightProj2 * krausPullbackChain (resKrausChain (firewallOV2 L))
      (firewallB2ᵀ * firewallB2)).trace = 0 := by
  rw [resKraus_trace_zero_iff_all_paths_annihilated (firewallOV2 L) firewallB2 tightProj2
    tightProj2_isSymm tightProj2_idem]
  exact pathOV_firewallOV2_mul_tightProj2

theorem firewall_witness_readout_invariant {N : Type*} [Fintype N] [DecidableEq N]
    (L : ℕ) (A : Fin L → Matrix N N ℝ) (X₀ Z : Matrix N (Fin 2) ℝ) (i : N) :
    stackBilinearReadout A (firewallOV2 L) (firewallB2ᵀ * firewallB2) (X₀ + Z * tightProj2) i =
      stackBilinearReadout A (firewallOV2 L) (firewallB2ᵀ * firewallB2) X₀ i :=
  resKraus_trace_zero_implies_stackBilinearReadout_invariant (firewallOV2 L) firewallB2 tightProj2
    tightProj2_isSymm tightProj2_idem (firewall_witness_trace_eq_zero L) A X₀ Z i

/-- Non-commuting 2-layer OV stack proving layer order in `resKrausChain` is load-bearing. -/
def noncommOV : Fin 2 → Matrix (Fin 2) (Fin 2) ℝ
  | 0 => ![![0, 1], ![0, 0]]
  | 1 => ![![1, 0], ![0, 2]]

theorem noncommOV_pullbackChain_ne_reversed :
    krausPullbackChain (resKrausChain noncommOV) (Matrix.diagonal ![(0 : ℝ), 1]) ≠
      krausPullbackChain (resKrausChain noncommOV).reverse (Matrix.diagonal ![(0 : ℝ), 1]) := by
  intro heq
  have h00 := congrFun (congrFun heq 0) 0
  have hlist : resKrausChain noncommOV = [resKraus (noncommOV 0), resKraus (noncommOV 1)] := by
    simp [resKrausChain, List.ofFn_succ]
  rw [hlist] at h00
  simp only [List.reverse_cons, List.reverse_nil, List.nil_append, List.cons_append,
    krausPullbackChain, krausPullback_resKraus] at h00
  simp [noncommOV, Matrix.mul_apply, Matrix.add_apply, Fin.sum_univ_two] at h00
  norm_num at h00

end ConcreteKrausWitnesses

end ResidualKrausVirtualPathFirewall

end MultiLayerAttentionBilinearComposition

end StandaloneProofs.MechanisticInterpretability.AttentionCircuitCompositionInductionHeadsAndPathAlgebra
