import Mathlib

/-!
# SwiGLU Weight Equivalence, Gate Rigidity, Exact Quadratic Width, and Decoder Identifiability

Self-contained Lean 4 formalization (`0 sorry`, standard axioms `{Classical.choice, Quot.sound, propext}`)
of functional weight equivalence, exact minimum hidden width, finite gate-orientation rigidity,
pre-RMSNorm shell bi-Lipschitz injectivity, one-token decoder observability from terminal vocabulary
odds, tied-vocabulary mixture identification, multi-radical splitting-prime certificates, and literal
hard-token (real, integer, and ternary) identifiability obstructions for bias-free `SwiGLU` MLPs:

1. **Section 0 — Shared Primitives (`SiLU`, RMS Normalization, Softmax, Khatri–Rao & Polarization):**
   - `silu`, `silu_sub_neg`, `silu_abs_le_abs`, `silu_sq_le_sq`, `silu_global_two_lipschitz`:
     exact real `SiLU` activation, antipodal identity `silu(z) - silu(-z) = z`, and global `2`-Lipschitzness.
   - `vecL2`, `khatriRao`, `khatriRao_gram_eq_hadamard`, `transpose_op_norm_sq_le_of_gram_le`,
     `swiglu_khatriRao_jacobian_lipschitz_bound`: SVD-free Khatri–Rao differential Jacobian bound
     `‖F(x') - F(x)‖₂ ≤ 3 R √(λ_d λ_kr) ‖x' - x‖₂` on the closed `R`-ball.
   - `normScale`, `normVec`, `normVec_norm_sq_lt_D`, `normVec_two_point_lipschitz`,
     `normVec_eq_iff_radial_source`: positive-offset RMS normalization, exact radial inverse fiber,
     and calculus-free two-point Lipschitz law.
   - `resBlock`, `prenormResBlock`, `rowSoftmax`, `softmaxVec`, `pairProbe`,
     `symmetric_matrix_eq_iff_pair_reads`: residual block wrapper, row-wise softmax log-ratio,
     and exact symmetric-matrix polarization on `choose (n + 1) 2` basis-pair reads.

2. **Section 1 — Sigmoid Tail Separation on Real Rays:**
   - `distinct_sigmoid_tail_rates`, `signed_ray_coefficients`: elementary real-ray exponential
     peeling isolating every distinct positive logistic decay rate (including integer-multiple rates)
     and showing that signed antipodal gate pairs contribute their coefficient sum to the decaying tail.

3. **Section 2 — Functional Equivalence from Signed SwiGLU Gate Rows:**
   - `signedWrite`, `signedWrite_eq_zero_iff`, `signedWrite_eq_iff`: whole-space classification of a
     scalar bias-free `SwiGLU` write by its unsigned gate-class aggregates `p_i + n_i` and its
     residual quadratic `∑_i p_i(x) g_i(x)`.

4. **Section 3 — Exact Minimum Hidden Width of Pure Quadratic SwiGLU Writes:**
   - `chamber_reconstructs_quadratic`, `native_quadratic_pair_count`, `bilinear_width_iff`,
     `native_pure_quadratic_minimum_width`: each open gate chamber of an exactly quadratic `SwiGLU`
     write reconstructs the quadratic globally, proving that the exact minimum native hidden width
     of a quadratic form `Q` is `2 * max (sigPos Q) (sigNeg Q)`.

5. **Section 4 — Finite Certificates for Occupied Width and Gate Orientations:**
   - `occupied_width_le`, `orientations_eq_one`, `real_det_ne_zero_of_modular_minor`,
     `orientations_of_cleared_minor`: modular determinant certificates for real nonsingularity of
     cleared probe minors, pinning every gate orientation coefficient `s_j = 1`.

6. **Section 5 — Raw Neuron Rosters, Occupied Gate Classes & Reciprocal Factor Gauge:**
   - `rawWrite_eq_signedWrite`, `unsignedAtom_eq_of_rawWrite_eq`, `occupied_embedding_of_rawWrite_eq`,
     `rawWrite_add_neg`, `singleton_matching_of_rawWrite_eq`, `raw_orientation_of_cleared_minor`,
     `exists_common_signed_roster`, `rank_one_factor_gauge`, `raw_parameters_of_cleared_minor`:
     upgrades ungrouped raw rosters (with arbitrary widths, zero/repeated/canceling neurons) to
     exact minimum width, unique permutation matching, fixed gate orientations, and reciprocal
     per-neuron `(c • a_i, c⁻¹ • d_i)` scaling gauge.

7. **Section 6 — Pre-RMSNorm Weight Equivalence & Residual Interface Identification:**
   - `normVec_range_eq_ball`, `prenorm_range_sensitive`, `prenorm_probe_completeness`,
     `prenorm_residual_read_iff`: positive-offset RMS normalization maps onto the open ball
     `B(0, √D)`, so analytic continuation along rays extends pre-norm residual agreement to the
     full image of any fixed gain `Γ` (including singular gains).

8. **Section 7 — Weight-Certified Khatri–Rao Exterior-Shell Bi-Lipschitz Injectivity:**
   - `prenormResBlock_shell_bilipschitz_of_ball_lip`, `prenormResBlock_shell_injOn_of_ball_lip`,
     `swiglu_prenorm_shell_injective_of_khatriRao`, `swiglu_prenorm_shell_bilipschitz_of_khatriRao`:
     weights-only two-sided bi-Lipschitz envelope `1 ∓ 3 √D √(λ_d λ_kr) / √(ε + R² / D)` and
     exterior-shell injectivity on `{x | R ≤ ‖x‖}` strictly wider than the global `√ε` regime.

9. **Section 8 — Terminal RMS-Normalized Residual Observability from Vocabulary Odds:**
   - `terminalProb`, `log_odds_eq_contrast`, `odds_roster_eq_iff`, `terminalProb_injective`:
     a full-rank token-to-reference contrast roster removes the softmax offset and, via the exact
     radial inverse of positive-offset RMSNorm, recovers the unnormalized terminal residual.

10. **Section 9 — One-Token Residual Jets & Frozen Attention-MLP Stack Local Equivalence:**
    - `singleton_weighted_value`, `normVec_strict_jet`, `attention_strict_jet`, `mlp_strict_jet`,
      `oneTokenBlock_strict_jet`, `list_local_equivalence`, `native_stack_local_equivalence`:
      at zero, a bias-free `SwiGLU` block has identity strict Fréchet derivative, so any frozen
      stack of attention/MLP blocks is a local diffeomorphism near zero whenever each attention
      Jacobian `I + ε⁻¹/² A_i Γ_{a,i}` is bijective.

11. **Section 10 — Dyadic & Root-Free Singleton Attention Jacobian Certificates:**
    - `signed_root_free`, `integer_pencil_ne_zero`, `decimal_dyadic_jet_ne_zero`,
      `decimal_rms_jet_ne_zero`, `compact_root_free_jet`: proves every dyadic attention matrix has
      nonsingular residual jet at `ε = 10⁻⁵` via reduction modulo `5`, plus a compact GQA
      root-free determinant criterion via Sylvester's determinant identity.

12. **Section 11 — One Mutable MLP Observed Through a Frozen One-Token Decoder:**
    - `upstream_downstream_local_transfer`, `local_conditions_of_jets`, `normVec_locally_reaches`,
      `near_zero_observation_iff_on_gain`, `vocabulary_odds_identify_one_mlp`,
      `frozen_context_regular`, `frozen_decoder_odds_iff_write`: end-to-end identification of one
      mutable MLP inside a frozen multi-layer decoder from near-zero separating vocabulary odds.

13. **Section 12 — Single-Neuron Down-Column Gain Recovery from Three Vocabulary Odds:**
    - `projective_localization`, `projective_amplitude`, `enclosed_activity_ne_zero`,
      `edited_log_odds`, `zero_minor_iff_edited`, `recover_gain_from_log_odds`,
      `terminal_odds_identify_edit`: `3 × 3` determinant elimination of the post-edit RMS scale
      localizes an edited final-layer neuron and recovers its exact signed gain change from three
      token-to-reference probability ratios.

14. **Section 13 — Final-Layer Simultaneous Gain & Gate-Sign Identification and Obstructions:**
    - `checked_approximate_left_inverse`, `checked_row_sums`, `checked_enclosed_minor`,
      `terminal_odds_iff_gains`, `terminal_odds_iff_gate_signs`, `two_tokens_gain_obstruction`,
      `nonzero_two_branch_collision`, `five_tokens_joint_obstruction`: interval-enclosed approximate
      left-inverse certificates for simultaneous gain and binary gate-sign identification, paired
      with sharp token-count obstructions for joint branch+gain identifiability.

15. **Section 14 — Continuous Tied-Vocabulary Mixture Identification:**
    - `hull_eq_probability_mixtures`, `eq_of_vocabulary_hull`, `tied_contrasts_span`,
      `tied_mixture_odds_iff_native_write`: under tied embedding/unembedding, a separating contrast
      roster spans an affinely full-dimensional input simplex, and global real analyticity of the
      one-token decoder transfers equality on continuous embedding mixtures to the full native write.

16. **Section 15 — Literal Hard-Token Vocabulary Obstruction:**
    - `exists_invisible_quadratic`, `finite_scalar_probes_ambiguous`, `invisible_raw_pairs`,
      `native_roster_counts`, `literal_49152_equal_mixture_different`: finite hard-token vocabularies
      below the triangular quadratic dimension cannot exclude appended antipodal `SwiGLU` pairs
      (explicitly `186` neurons in `d = 576, V = 49,152`) that vanish on every literal token yet
      change terminal odds on a continuous mixture of tied embeddings.

17. **Section 16 — Finite Gate-Moment Probe Dimension Bounds & Multi-Radical Splitting Certificates:**
    - `all_amplitudes_distinguished`, `insufficient_vector_reads`: exact linear-algebraic read-count
      boundary for moment amplitudes.
    - `all_signs_certificate`, `three_radical_certificate`, `clear_radicand`,
      `fixed_minor_certificate`, `one_sign_counterexample`, `finite_signed_radical_branches`,
      `all_signed_radical_branches`, `hard_attention_direction`, `independent_moments_of_scaling`:
      iterated quadratic-algebra norm elimination certifying a polynomial or matrix minor at
      simultaneous real square roots (without assuming square-class independence) from all `2^n`
      modular sign specializations at a single splitting prime, plus a `ZMod 7` counterexample
      showing a single sign specialization is insufficient.

18. **Section 17 — Rational Layer-Zero & Integer/Ternary Weight Obstructions:**
    - `integer_quadratic_null_on_radical_inputs`, `signed_unit_silu_realizes_integer_quadratic`,
      `first_feature_radical_form`, `pairedIntegerWrite_eq`, `pairedIntegerWrite_eq_ternary`,
      `integer_roster_counts`, `integer_418_invisible_at_first_mlp`,
      `integer_418_first_layer_end_to_end`: at layer zero with rational weights and embeddings,
      two rational equations per literal token construct an exact integer-weight (`418`-neuron for
      `d = 576, V = 49,152`) — and equivalently finite ternary `{-1, 0, 1}` — `SwiGLU` extension
      invisible on all literal tokens yet detectable on a continuous tied-embedding mixture.

## Prior Art & Attribution
- **Sussmann (1992):** Héctor J. Sussmann, *Uniqueness of the weights for minimal feedforward nets
  with a given input-output map*, *Neural Networks* 5(4):589–593, 1992 (foundational functional
  weight identifiability up to permutation and sign symmetries for minimal `tanh` networks).
- **Fefferman (1994):** Charles Fefferman, *Reconstructing a neural net from its output*, *Revista
  Matemática Iberoamericana* 10(3):507–555, 1994 (reconstructing deep sigmoidal architectures and
  weights from input-output behavior via analytic continuation and pole/singularity structure).
- **Vlačić & Bölcskei (2021):** Verner Vlačić & Helmut Bölcskei, *Affine symmetries and neural
  network identifiability*, *Advances in Mathematics* 376:107485, 2021 (general affine symmetry and
  identifiability classification for feedforward neural networks).
- **Bona-Pellissier et al. (NeurIPS 2022):** Joachim Bona-Pellissier, François Malgouyres, &
  François Bachoc, *Local identifiability of deep ReLU neural networks: the theory*, *NeurIPS 2022*
  (local parameter identifiability and finite-probe rigidity).
- **Konda (2026):** *Identifiability of LLaMA-style decoders*, 2026 (Proposition B.9 gate-measure
  and quadratic invariant for bias-free `SwiGLU` sublayers and decoder-level identifiability).
- **Additional Foundations:** Noam Shazeer (2020, `SwiGLU`); C. G. Khatri & C. R. Rao (1968,
  Khatri–Rao Gram–Hadamard identity); Biao Zhang & Rico Sennrich (NeurIPS 2019, RMSNorm);
  Jens Behrmann et al. (ICML 2019, residual bi-Lipschitz invertibility); Arefin, Heidari, Rish &
  Rabusseau (Theorem 4.6, bilinear atom rank).
- **Exact Formalization Contribution:**
  1. Gives an elementary, purely real-variable ray-peeling proof (`distinct_sigmoid_tail_rates`,
     `signedWrite_eq_iff`) of whole-space `SwiGLU` functional equivalence that requires no complex
     continuation and handles integer-multiple gate rates uniformly.
  2. Determines the exact minimum native `SwiGLU` hidden width of an arbitrary real quadratic form
     (`2 * max (sigPos Q) (sigNeg Q)`), together with finite modular-minor orientation certificates
     (`raw_parameters_of_cleared_minor`), weights-only Khatri–Rao exterior-shell bi-Lipschitz
     injectivity (`swiglu_prenorm_shell_bilipschitz_of_khatriRao`), and single-neuron `3 × 3`
     determinant gain recovery (`terminal_odds_identify_edit`).
  3. Connects local one-token decoder jets (`native_stack_local_equivalence`,
     `decimal_rms_jet_ne_zero`) and global real analyticity on tied-vocabulary simplices
     (`tied_mixture_odds_iff_native_write`) with constructive hard-token real, integer, and ternary
     obstructions (`literal_49152_equal_mixture_different`, `integer_418_first_layer_end_to_end`)
     and an iterated quadratic-algebra splitting-prime certificate for simultaneous real radicals
     (`all_signs_certificate`, `fixed_minor_certificate`).

## Scope & Non-Claims
- All theorems address **bias-free** `SwiGLU` sublayers and **positive-offset** (`ε > 0`, `D > 0`)
  pre-RMSNorm one-token decoders with exact real arithmetic; biases, LayerNorm mean-centering,
  multi-token causal attention interactions, and floating-point rounding errors (except where
  explicitly bounded via interval enclosure in `checked_enclosed_minor`) are out of scope.
- Whole-space and near-zero identifiability theorems (`vocabulary_odds_identify_one_mlp`,
  `tied_mixture_odds_iff_native_write`) identify **one mutable MLP** inside an otherwise frozen
  decoder whose frozen attention Jacobians `I + ε⁻¹/² A_i Γ_{a,i}` are bijective; simultaneous
  cross-layer gauge symmetries when multiple layers vary together are not claimed to be trivial.
- Finite-probe rigidity (`raw_parameters_of_cleared_minor`, `terminal_odds_iff_gains`,
  `terminal_odds_iff_gate_signs`) takes an explicit nonsingular probe minor (via modular determinant
  or interval-enclosed left inverse) as a hypothesis rather than asserting generic nonsingularity
  for arbitrary weight matrices.
- Exterior-shell injectivity (`swiglu_prenorm_shell_injective_of_khatriRao`) holds on `{x | R ≤ ‖x‖}`
  under explicit spectral upper bounds `λ_kr, λ_d` satisfying `3 √D √(λ_d λ_kr) < √(ε + R² / D)`;
  global injectivity near the origin requires the stronger condition `3 √D √(λ_d λ_kr) < √ε`.
- Concrete dimensional theorems (`two_tokens_gain_obstruction`, `five_tokens_joint_obstruction`,
  `literal_49152_equal_mixture_different`, `integer_418_first_layer_end_to_end`) are exact
  instantiations of the general dimension-counting lemmas at `(d = 576, m = 1536, V = 49152)`;
  the ternary realization width `N` in `pairedIntegerWrite_eq_ternary` depends on the integer
  coefficient heights of the null-space witness and is not claimed to be uniformly bounded.
-/

set_option autoImplicit false

namespace StandaloneProofs.MechanisticInterpretability.SwiGLUWeightEquivalenceGateRigidityAndExactWidth

open scoped BigOperators Matrix Topology ContDiff

/-! ## Section 0: Shared Primitives (`SiLU`, Khatri–Rao, RMS Normalization, Softmax & Polarization) -/

section SharedPrimitives

/-- Exact real `SiLU` (Swish-1) activation `silu(t) = t / (1 + exp(-t))`. -/
noncomputable def silu (t : ℝ) : ℝ :=
  t / (1 + Real.exp (-t))

/-- Exact `SiLU` antipodal difference identity: `silu(z) - silu(-z) = z` for all `z ∈ ℝ`. -/
theorem silu_sub_neg (z : ℝ) : silu z - silu (-z) = z := by
  simp only [silu, neg_neg, Real.exp_neg]
  have he := Real.exp_pos z
  field_simp
  ring

/-- Global `SiLU` magnitude envelope: `|silu z| ≤ |z|` for all `z ∈ ℝ`. -/
theorem silu_abs_le_abs (z : ℝ) : |silu z| ≤ |z| := by
  unfold silu
  have hexp : 0 < Real.exp (-z) := Real.exp_pos (-z)
  have hden_pos : 0 < 1 + Real.exp (-z) := by linarith
  rw [abs_div, abs_of_pos hden_pos, div_le_iff₀ hden_pos]
  nlinarith [abs_nonneg z]

/-- Squared `SiLU` magnitude envelope: `(silu z)² ≤ z²` for all `z ∈ ℝ`. -/
theorem silu_sq_le_sq (z : ℝ) : (silu z) ^ 2 ≤ z ^ 2 := by
  rw [← sq_abs, ← sq_abs z]
  exact pow_le_pow_left₀ (abs_nonneg _) (silu_abs_le_abs z) 2

private lemma silu_sub_bounds_nonneg {a b : ℝ} (hb0 : 0 ≤ b) (hba : b ≤ a) :
    0 ≤ silu a - silu b ∧ silu a - silu b ≤ 2 * (a - b) := by
  unfold silu
  set ea := Real.exp (-a)
  set eb := Real.exp (-b)
  have hea_pos : 0 < ea := Real.exp_pos (-a)
  have heb_pos : 0 < eb := Real.exp_pos (-b)
  have hda_pos : 0 < 1 + ea := by linarith
  have hdb_pos : 0 < 1 + eb := by linarith
  have hsplit : a / (1 + ea) - b / (1 + eb) =
      (a - b) / (1 + ea) + b * (eb - ea) / ((1 + ea) * (1 + eb)) := by
    field_simp [hda_pos.ne', hdb_pos.ne']
    ring
  rw [hsplit]
  have hea_le_eb : ea ≤ eb := Real.exp_le_exp.mpr (by linarith)
  have hterm1_nn : 0 ≤ (a - b) / (1 + ea) := div_nonneg (by linarith) hda_pos.le
  have hterm2_nn : 0 ≤ b * (eb - ea) / ((1 + ea) * (1 + eb)) :=
    div_nonneg (mul_nonneg hb0 (by linarith)) (mul_pos hda_pos hdb_pos).le
  refine ⟨by linarith, ?_⟩
  have hterm1_le : (a - b) / (1 + ea) ≤ a - b := by
    rw [div_le_iff₀ hda_pos]
    nlinarith
  have hexp_diff : eb - ea ≤ eb * (a - b) := by
    have hmul : ea = eb * Real.exp (-(a - b)) := by
      dsimp [ea, eb]
      rw [← Real.exp_add]
      congr 1
      ring
    have h1 : 1 - (a - b) ≤ Real.exp (-(a - b)) := by
      have h := Real.add_one_le_exp (-(a - b))
      linarith
    rw [hmul]
    nlinarith
  have hbeb_le : b * eb ≤ (1 + ea) * (1 + eb) := by
    have hb_le_expb : b ≤ Real.exp b := by
      have h := Real.add_one_le_exp b
      linarith
    have hprod1 : Real.exp b * eb = 1 := by
      dsimp [eb]
      rw [← Real.exp_add, add_neg_cancel, Real.exp_zero]
    have hbeb_le_one : b * eb ≤ 1 := by nlinarith
    nlinarith
  have hterm2_le : b * (eb - ea) / ((1 + ea) * (1 + eb)) ≤ a - b := by
    rw [div_le_iff₀ (mul_pos hda_pos hdb_pos)]
    have hstep1 : b * (eb - ea) ≤ (b * eb) * (a - b) := by nlinarith
    have hstep2 : (b * eb) * (a - b) ≤ ((1 + ea) * (1 + eb)) * (a - b) :=
      mul_le_mul_of_nonneg_right hbeb_le (by linarith)
    linarith
  linarith

private lemma silu_lip_ordered {a b : ℝ} (hba : b ≤ a) :
    |silu a - silu b| ≤ 2 * (a - b) := by
  rcases le_or_gt 0 b with hb0 | hb_neg
  · have hbnd := silu_sub_bounds_nonneg hb0 hba
    rw [abs_of_nonneg hbnd.1]
    exact hbnd.2
  · rcases le_or_gt a 0 with ha0 | ha_pos
    · have hbnd := silu_sub_bounds_nonneg (a := -b) (b := -a) (by linarith) (by linarith)
      have ha_anti := silu_sub_neg (-a)
      have hb_anti := silu_sub_neg (-b)
      rw [neg_neg] at ha_anti hb_anti
      have hrew : silu a - silu b = (a - b) - (silu (-b) - silu (-a)) := by linarith
      rw [hrew, abs_le]
      constructor <;> linarith [hbnd.1, hbnd.2]
    · have ha_abs := silu_abs_le_abs a
      have hb_abs := silu_abs_le_abs b
      rw [abs_of_pos ha_pos] at ha_abs
      rw [abs_of_neg hb_neg] at hb_abs
      calc |silu a - silu b|
          ≤ |silu a| + |silu b| := abs_sub _ _
        _ ≤ a + (-b) := add_le_add ha_abs hb_abs
        _ ≤ 2 * (a - b) := by linarith

/-- Calculus-free global `2`-Lipschitz bound for `silu`: `|silu a - silu b| ≤ 2 * |a - b|`. -/
theorem silu_global_two_lipschitz (a b : ℝ) : |silu a - silu b| ≤ 2 * |a - b| := by
  rcases le_total b a with hba | hab
  · simpa [abs_of_nonneg (sub_nonneg.mpr hba)] using silu_lip_ordered hba
  · rw [abs_sub_comm, abs_sub_comm a b]
    simpa [abs_of_nonneg (sub_nonneg.mpr hab)] using silu_lip_ordered hab

/-- Euclidean `ℓ₂` norm `√(∑_j (v j)²)` on `Fin n → ℝ`. -/
noncomputable def vecL2 {n : ℕ} (v : Fin n → ℝ) : ℝ :=
  Real.sqrt (∑ j : Fin n, (v j) ^ 2)

/-- Standard dot product `∑_j u_j v_j` on `Fin n → ℝ`. -/
def vecDot {n : ℕ} (u v : Fin n → ℝ) : ℝ :=
  ∑ j : Fin n, u j * v j

theorem vecL2_nonneg {n : ℕ} (v : Fin n → ℝ) : 0 ≤ vecL2 v :=
  Real.sqrt_nonneg _

theorem vecL2_sq {n : ℕ} (v : Fin n → ℝ) : (vecL2 v) ^ 2 = ∑ j : Fin n, (v j) ^ 2 :=
  Real.sq_sqrt (Finset.sum_nonneg fun _ _ => sq_nonneg _)

theorem vecL2_add_le {n : ℕ} (u v : Fin n → ℝ) :
    vecL2 (fun j => u j + v j) ≤ vecL2 u + vecL2 v := by
  have hcs_sq : (vecDot u v) ^ 2 ≤ (vecL2 u * vecL2 v) ^ 2 := by
    rw [mul_pow, vecL2_sq, vecL2_sq]
    exact Finset.sum_mul_sq_le_sq_mul_sq Finset.univ u v
  have hcs : vecDot u v ≤ vecL2 u * vecL2 v := by
    have hnn : 0 ≤ vecL2 u * vecL2 v := mul_nonneg (vecL2_nonneg u) (vecL2_nonneg v)
    have habs := Real.sqrt_le_sqrt hcs_sq
    rw [Real.sqrt_sq_eq_abs, Real.sqrt_sq hnn] at habs
    exact (le_abs_self _).trans habs
  have hsq : (vecL2 (fun j => u j + v j)) ^ 2 ≤ (vecL2 u + vecL2 v) ^ 2 := by
    rw [vecL2_sq]
    have hexpand : (∑ j : Fin n, (u j + v j) ^ 2) =
        (∑ j : Fin n, (u j) ^ 2) + 2 * vecDot u v + (∑ j : Fin n, (v j) ^ 2) := by
      unfold vecDot
      rw [Finset.mul_sum, ← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
      refine Finset.sum_congr rfl fun j _ => by ring
    have hrhs : (vecL2 u + vecL2 v) ^ 2 =
        (vecL2 u) ^ 2 + 2 * (vecL2 u * vecL2 v) + (vecL2 v) ^ 2 := by ring
    rw [hexpand, hrhs, vecL2_sq, vecL2_sq]
    linarith
  have hnn : 0 ≤ vecL2 u + vecL2 v := add_nonneg (vecL2_nonneg u) (vecL2_nonneg v)
  have hrt := Real.sqrt_le_sqrt hsq
  rwa [Real.sqrt_sq (vecL2_nonneg _), Real.sqrt_sq hnn] at hrt

/-- Columnwise Kronecker (Khatri–Rao) product `A ⊙ B : ℝ^{(d₁ × d₂) × k}`. -/
def khatriRao {d₁ d₂ k : Type*} (A : Matrix d₁ k ℝ) (B : Matrix d₂ k ℝ) :
    Matrix (d₁ × d₂) k ℝ :=
  Matrix.of fun pq i => A pq.1 i * B pq.2 i

@[simp] theorem khatriRao_apply {d₁ d₂ k : Type*} (A : Matrix d₁ k ℝ) (B : Matrix d₂ k ℝ)
    (pq : d₁ × d₂) (i : k) :
    khatriRao A B pq i = A pq.1 i * B pq.2 i := rfl

/-- Exact Khatri–Rao Gram–Hadamard identity:
`((A ⊙ B)ᵀ (A ⊙ B))_{i, j} = (Aᵀ A)_{i, j} * (Bᵀ B)_{i, j}`. -/
theorem khatriRao_gram_eq_hadamard {d₁ d₂ k : Type*} [Fintype d₁] [Fintype d₂]
    (A : Matrix d₁ k ℝ) (B : Matrix d₂ k ℝ) (i j : k) :
    ((khatriRao A B)ᵀ * khatriRao A B) i j = (Aᵀ * A) i j * (Bᵀ * B) i j := by
  simp only [Matrix.mul_apply, Matrix.transpose_apply, khatriRao_apply, Fintype.sum_prod_type]
  rw [Finset.sum_mul]
  refine Finset.sum_congr rfl fun p _ => ?_
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun q _ => by ring

/-- SVD-free transpose operator-norm duality: `zᵀ (Kᵀ K) z ≤ lam * ∑ z_i²` implies
`‖Kᵀ u‖₂² ≤ lam * ‖u‖₂²` for all `u`. -/
theorem transpose_op_norm_sq_le_of_gram_le {M p : Type*} [Fintype M] [Fintype p]
    (K : Matrix M p ℝ) (lam : ℝ) (hlam_nn : 0 ≤ lam)
    (hgram : ∀ z : p → ℝ,
      (∑ i : p, ∑ j : p, z i * (K.transpose * K) i j * z j) ≤ lam * (∑ i : p, (z i) ^ 2))
    (u : M → ℝ) :
    (∑ i : p, (∑ m : M, K m i * u m) ^ 2) ≤ lam * (∑ m : M, (u m) ^ 2) := by
  let z : p → ℝ := fun i => ∑ m : M, K m i * u m
  change (∑ i : p, (z i) ^ 2) ≤ lam * (∑ m : M, (u m) ^ 2)
  by_cases hz0 : (∑ i : p, (z i) ^ 2) = 0
  · rw [hz0]
    exact mul_nonneg hlam_nn (Finset.sum_nonneg fun _ _ => sq_nonneg _)
  · have hz_pos : 0 < ∑ i : p, (z i) ^ 2 :=
      lt_of_le_of_ne (Finset.sum_nonneg fun _ _ => sq_nonneg _) (Ne.symm hz0)
    have hinner : (∑ i : p, (z i) ^ 2) = ∑ m : M, (∑ i : p, K m i * z i) * u m := by
      calc (∑ i : p, (z i) ^ 2)
          = ∑ i : p, z i * (∑ m : M, K m i * u m) := by
              refine Finset.sum_congr rfl fun i _ => sq (z i)
        _ = ∑ i : p, ∑ m : M, z i * (K m i * u m) := by
              refine Finset.sum_congr rfl fun i _ => Finset.mul_sum _ _ _
        _ = ∑ m : M, ∑ i : p, z i * (K m i * u m) := Finset.sum_comm
        _ = ∑ m : M, (∑ i : p, K m i * z i) * u m := by
              refine Finset.sum_congr rfl fun m _ => ?_
              rw [Finset.sum_mul]
              refine Finset.sum_congr rfl fun i _ => by ring
    have hKz_sq :
        (∑ m : M, (∑ i : p, K m i * z i) ^ 2) =
          ∑ i : p, ∑ j : p, z i * (K.transpose * K) i j * z j := by
      simp only [Matrix.mul_apply, Matrix.transpose_apply, sq]
      calc (∑ m : M, (∑ i : p, K m i * z i) * (∑ j : p, K m j * z j))
          = ∑ m : M, ∑ i : p, ∑ j : p, (K m i * z i) * (K m j * z j) := by
              refine Finset.sum_congr rfl fun m _ => ?_
              rw [Finset.sum_mul]
              refine Finset.sum_congr rfl fun i _ => Finset.mul_sum _ _ _
        _ = ∑ i : p, ∑ m : M, ∑ j : p, (K m i * z i) * (K m j * z j) := Finset.sum_comm
        _ = ∑ i : p, ∑ j : p, ∑ m : M, (K m i * z i) * (K m j * z j) := by
              refine Finset.sum_congr rfl fun i _ => Finset.sum_comm
        _ = ∑ i : p, ∑ j : p, z i * (∑ m : M, K m i * K m j) * z j := by
              refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
              have hms := Finset.mul_sum (Finset.univ : Finset M) (fun m => K m i * K m j) (z i)
              have hsm := Finset.sum_mul (Finset.univ : Finset M)
                (fun m => z i * (K m i * K m j)) (z j)
              rw [hms, hsm]
              refine Finset.sum_congr rfl fun m _ => by ring
    have hcs := Finset.sum_mul_sq_le_sq_mul_sq Finset.univ
      (fun m : M => ∑ i : p, K m i * z i) u
    rw [← hinner, hKz_sq] at hcs
    have hstep : ((∑ i : p, (z i) ^ 2)) ^ 2 ≤
        (lam * (∑ i : p, (z i) ^ 2)) * (∑ m : M, (u m) ^ 2) :=
      hcs.trans (mul_le_mul_of_nonneg_right (hgram z) (Finset.sum_nonneg fun _ _ => sq_nonneg _))
    have hrewrite : (lam * (∑ i : p, (z i) ^ 2)) * (∑ m : M, (u m) ^ 2) =
        (∑ i : p, (z i) ^ 2) * (lam * (∑ m : M, (u m) ^ 2)) := by ring
    rw [sq, hrewrite] at hstep
    exact le_of_mul_le_mul_left hstep hz_pos

private lemma kron_pair_norm_sq {n : ℕ} (u v : Fin n → ℝ) :
    (∑ ab : Fin n × Fin n, (u ab.1 * v ab.2) ^ 2) =
      (∑ a : Fin n, (u a) ^ 2) * (∑ b : Fin n, (v b) ^ 2) := by
  rw [Fintype.sum_prod_type]
  calc (∑ a : Fin n, ∑ b : Fin n, (u a * v b) ^ 2)
      = ∑ a : Fin n, ∑ b : Fin n, (u a) ^ 2 * (v b) ^ 2 := by
          refine Finset.sum_congr rfl fun a _ =>
            Finset.sum_congr rfl fun b _ => mul_pow (u a) (v b) 2
    _ = ∑ a : Fin n, (u a) ^ 2 * (∑ b : Fin n, (v b) ^ 2) := by
          refine Finset.sum_congr rfl fun a _ => (Finset.mul_sum _ _ _).symm
    _ = (∑ a : Fin n, (u a) ^ 2) * (∑ b : Fin n, (v b) ^ 2) := (Finset.sum_mul _ _ _).symm

/-- Khatri–Rao differential Jacobian Lipschitz bound for `SwiGLU`:
across all `‖x‖₂ ≤ R, ‖x'‖₂ ≤ R`, `‖F(x') - F(x)‖₂ ≤ 3 R √(lam_d * lam_kr) ‖x' - x‖₂`. -/
theorem swiglu_khatriRao_jacobian_lipschitz_bound {p n m : ℕ}
    (Wg Wu : Matrix (Fin p) (Fin n) ℝ) (Wd : Fin m → Fin p → ℝ)
    (lam_kr lam_d R : ℝ) (hlkr : 0 ≤ lam_kr) (hld : 0 ≤ lam_d) (hR : 0 ≤ R)
    (hkr_gram : ∀ z : Fin p → ℝ,
      (∑ i : Fin p, ∑ j : Fin p,
        z i * ((Wg * Wg.transpose) i j * (Wu * Wu.transpose) i j) * z j) ≤
        lam_kr * (∑ i : Fin p, (z i) ^ 2))
    (hd_op : ∀ v : Fin p → ℝ,
      (∑ k : Fin m, (∑ i : Fin p, Wd k i * v i) ^ 2) ≤ lam_d * (∑ i : Fin p, (v i) ^ 2))
    (x x' : Fin n → ℝ) (hx : vecL2 x ≤ R) (hx' : vecL2 x' ≤ R) :
    vecL2 (fun k =>
      (∑ i : Fin p, Wd k i * (silu (∑ a : Fin n, Wg i a * x' a) * (∑ b : Fin n, Wu i b * x' b))) -
      (∑ i : Fin p, Wd k i * (silu (∑ a : Fin n, Wg i a * x a) * (∑ b : Fin n, Wu i b * x b)))) ≤
      3 * R * Real.sqrt (lam_d * lam_kr) * vecL2 (fun j => x' j - x j) := by
  let δ : Fin n → ℝ := fun j => x' j - x j
  have hx_sq : (∑ j : Fin n, (x j) ^ 2) ≤ R ^ 2 := by
    rw [← vecL2_sq x]
    exact pow_le_pow_left₀ (vecL2_nonneg x) hx 2
  have hx'_sq : (∑ j : Fin n, (x' j) ^ 2) ≤ R ^ 2 := by
    rw [← vecL2_sq x']
    exact pow_le_pow_left₀ (vecL2_nonneg x') hx' 2
  have hδ_sq : (∑ j : Fin n, (δ j) ^ 2) = (vecL2 δ) ^ 2 := (vecL2_sq δ).symm
  let K : Matrix (Fin n × Fin n) (Fin p) ℝ := khatriRao Wg.transpose Wu.transpose
  have hK_gram : ∀ z : Fin p → ℝ,
      (∑ i : Fin p, ∑ j : Fin p, z i * (K.transpose * K) i j * z j) ≤
        lam_kr * (∑ i : Fin p, (z i) ^ 2) := by
    intro z
    have hEq : (∑ i : Fin p, ∑ j : Fin p, z i * (K.transpose * K) i j * z j) =
        ∑ i : Fin p, ∑ j : Fin p,
          z i * ((Wg * Wg.transpose) i j * (Wu * Wu.transpose) i j) * z j := by
      refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
      have hkr := khatriRao_gram_eq_hadamard Wg.transpose Wu.transpose i j
      simp only [Matrix.transpose_transpose] at hkr
      rw [hkr]
    rw [hEq]
    exact hkr_gram z
  have hK_dot_pair : ∀ (u v : Fin n → ℝ) (i : Fin p),
      (∑ ab : Fin n × Fin n, K ab i * (u ab.1 * v ab.2)) =
        (∑ a : Fin n, Wg i a * u a) * (∑ b : Fin n, Wu i b * v b) := by
    intro u v i
    dsimp [K]
    rw [Fintype.sum_prod_type, Finset.sum_mul]
    refine Finset.sum_congr rfl fun a _ => ?_
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun b _ => by ring
  let f1 : Fin m → ℝ := fun k => ∑ i : Fin p,
    Wd k i * (silu (∑ a : Fin n, Wg i a * x' a) * (∑ b : Fin n, Wu i b * δ b))
  let f2 : Fin m → ℝ := fun k => ∑ i : Fin p,
    Wd k i * ((silu (∑ a : Fin n, Wg i a * x' a) - silu (∑ a : Fin n, Wg i a * x a)) *
      (∑ b : Fin n, Wu i b * x b))
  have hsplit : (fun k =>
      (∑ i : Fin p, Wd k i * (silu (∑ a : Fin n, Wg i a * x' a) * (∑ b : Fin n, Wu i b * x' b))) -
      (∑ i : Fin p, Wd k i * (silu (∑ a : Fin n, Wg i a * x a) * (∑ b : Fin n, Wu i b * x b)))) =
      fun k => f1 k + f2 k := by
    ext k
    dsimp [f1, f2]
    rw [← Finset.sum_sub_distrib, ← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun i _ => ?_
    have hwu_diff : (∑ b : Fin n, Wu i b * x' b) - (∑ b : Fin n, Wu i b * x b) =
        ∑ b : Fin n, Wu i b * δ b := by
      dsimp [δ]
      rw [← Finset.sum_sub_distrib]
      refine Finset.sum_congr rfl fun b _ => by ring
    rw [← hwu_diff]
    ring
  rw [hsplit]
  let u1 : Fin n × Fin n → ℝ := fun ab => x' ab.1 * δ ab.2
  have hdual1 := transpose_op_norm_sq_le_of_gram_le K lam_kr hlkr hK_gram u1
  have hu1_sq : (∑ ab : Fin n × Fin n, (u1 ab) ^ 2) ≤ R ^ 2 * (vecL2 δ) ^ 2 := by
    dsimp [u1]
    rw [kron_pair_norm_sq x' δ, hδ_sq]
    exact mul_le_mul_of_nonneg_right hx'_sq (sq_nonneg _)
  have hf1_sq : (∑ k : Fin m, (f1 k) ^ 2) ≤ (R * vecL2 δ) ^ 2 * (lam_d * lam_kr) := by
    let v1 : Fin p → ℝ := fun i =>
      silu (∑ a : Fin n, Wg i a * x' a) * (∑ b : Fin n, Wu i b * δ b)
    have hv1 : (∑ i : Fin p, (v1 i) ^ 2) ≤ ∑ i : Fin p, (∑ ab : Fin n × Fin n, K ab i * u1 ab) ^ 2 := by
      refine Finset.sum_le_sum fun i _ => ?_
      rw [hK_dot_pair x' δ i]
      dsimp [v1]
      rw [mul_pow, mul_pow]
      exact mul_le_mul_of_nonneg_right (silu_sq_le_sq _) (sq_nonneg _)
    calc (∑ k : Fin m, (f1 k) ^ 2)
        ≤ lam_d * (∑ i : Fin p, (v1 i) ^ 2) := hd_op v1
      _ ≤ lam_d * (∑ i : Fin p, (∑ ab : Fin n × Fin n, K ab i * u1 ab) ^ 2) :=
          mul_le_mul_of_nonneg_left hv1 hld
      _ ≤ lam_d * (lam_kr * (∑ ab : Fin n × Fin n, (u1 ab) ^ 2)) :=
          mul_le_mul_of_nonneg_left hdual1 hld
      _ ≤ lam_d * (lam_kr * (R ^ 2 * (vecL2 δ) ^ 2)) :=
          mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left hu1_sq hlkr) hld
      _ = (R * vecL2 δ) ^ 2 * (lam_d * lam_kr) := by ring
  have hf1_l2 : vecL2 f1 ≤ R * Real.sqrt (lam_d * lam_kr) * vecL2 δ := by
    have hrt := Real.sqrt_le_sqrt hf1_sq
    have hrhs : Real.sqrt ((R * vecL2 δ) ^ 2 * (lam_d * lam_kr)) =
        R * Real.sqrt (lam_d * lam_kr) * vecL2 δ := by
      rw [Real.sqrt_mul (sq_nonneg _), Real.sqrt_sq (mul_nonneg hR (vecL2_nonneg δ))]
      ring
    rwa [hrhs] at hrt
  let u2 : Fin n × Fin n → ℝ := fun ab => δ ab.1 * x ab.2
  have hdual2 := transpose_op_norm_sq_le_of_gram_le K lam_kr hlkr hK_gram u2
  have hu2_sq : (∑ ab : Fin n × Fin n, (u2 ab) ^ 2) ≤ (vecL2 δ) ^ 2 * R ^ 2 := by
    dsimp [u2]
    rw [kron_pair_norm_sq δ x, hδ_sq]
    exact mul_le_mul_of_nonneg_left hx_sq (sq_nonneg _)
  have hf2_sq : (∑ k : Fin m, (f2 k) ^ 2) ≤ (2 * R * vecL2 δ) ^ 2 * (lam_d * lam_kr) := by
    let v2 : Fin p → ℝ := fun i =>
      (silu (∑ a : Fin n, Wg i a * x' a) - silu (∑ a : Fin n, Wg i a * x a)) *
        (∑ b : Fin n, Wu i b * x b)
    have hv2 : (∑ i : Fin p, (v2 i) ^ 2) ≤
        4 * ∑ i : Fin p, (∑ ab : Fin n × Fin n, K ab i * u2 ab) ^ 2 := by
      rw [Finset.mul_sum]
      refine Finset.sum_le_sum fun i _ => ?_
      rw [hK_dot_pair δ x i]
      dsimp [v2]
      have hwg_diff : (∑ a : Fin n, Wg i a * x' a) - (∑ a : Fin n, Wg i a * x a) =
          ∑ a : Fin n, Wg i a * δ a := by
        dsimp [δ]
        rw [← Finset.sum_sub_distrib]
        refine Finset.sum_congr rfl fun a _ => by ring
      have hlip := silu_global_two_lipschitz
        (∑ a : Fin n, Wg i a * x' a) (∑ a : Fin n, Wg i a * x a)
      rw [hwg_diff] at hlip
      have hlip_sq := pow_le_pow_left₀ (abs_nonneg _) hlip 2
      rw [sq_abs, mul_pow, sq_abs] at hlip_sq
      calc ((silu (∑ a, Wg i a * x' a) - silu (∑ a, Wg i a * x a)) * (∑ b, Wu i b * x b)) ^ 2
          = (silu (∑ a, Wg i a * x' a) - silu (∑ a, Wg i a * x a)) ^ 2 * (∑ b, Wu i b * x b) ^ 2 :=
            mul_pow _ _ 2
        _ ≤ (2 ^ 2 * (∑ a, Wg i a * δ a) ^ 2) * (∑ b, Wu i b * x b) ^ 2 :=
            mul_le_mul_of_nonneg_right hlip_sq (sq_nonneg _)
        _ = 4 * ((∑ a, Wg i a * δ a) * (∑ b, Wu i b * x b)) ^ 2 := by ring
    calc (∑ k : Fin m, (f2 k) ^ 2)
        ≤ lam_d * (∑ i : Fin p, (v2 i) ^ 2) := hd_op v2
      _ ≤ lam_d * (4 * ∑ i : Fin p, (∑ ab : Fin n × Fin n, K ab i * u2 ab) ^ 2) :=
          mul_le_mul_of_nonneg_left hv2 hld
      _ ≤ lam_d * (4 * (lam_kr * (∑ ab : Fin n × Fin n, (u2 ab) ^ 2))) :=
          mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left hdual2 (by norm_num)) hld
      _ ≤ lam_d * (4 * (lam_kr * ((vecL2 δ) ^ 2 * R ^ 2))) :=
          mul_le_mul_of_nonneg_left
            (mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left hu2_sq hlkr) (by norm_num)) hld
      _ = (2 * R * vecL2 δ) ^ 2 * (lam_d * lam_kr) := by ring
  have hf2_l2 : vecL2 f2 ≤ 2 * R * Real.sqrt (lam_d * lam_kr) * vecL2 δ := by
    have hrt := Real.sqrt_le_sqrt hf2_sq
    have hrhs : Real.sqrt ((2 * R * vecL2 δ) ^ 2 * (lam_d * lam_kr)) =
        2 * R * Real.sqrt (lam_d * lam_kr) * vecL2 δ := by
      rw [Real.sqrt_mul (sq_nonneg _),
        Real.sqrt_sq (mul_nonneg (mul_nonneg (by norm_num) hR) (vecL2_nonneg δ))]
      ring
    rwa [hrhs] at hrt
  have htri := vecL2_add_le f1 f2
  linarith

section NormalizationPrimitives

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- RMS normalization denominator `σ(x) = √(ε + ‖x‖² / D)`. -/
noncomputable def normScale (D eps : ℝ) (x : E) : ℝ :=
  Real.sqrt (eps + ‖x‖ ^ 2 / D)

/-- RMS-normalized vector `ν(x) = σ(x)⁻¹ • x`. -/
noncomputable def normVec (D eps : ℝ) (x : E) : E :=
  (normScale D eps x)⁻¹ • x

omit [InnerProductSpace ℝ E] in
theorem normScale_pos {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps) (x : E) :
    0 < normScale D eps x :=
  Real.sqrt_pos.mpr (by positivity)

omit [InnerProductSpace ℝ E] in
theorem normScale_sq {D eps : ℝ} (hD : 0 < D) (heps : 0 ≤ eps) (x : E) :
    (normScale D eps x) ^ 2 = eps + ‖x‖ ^ 2 / D :=
  Real.sq_sqrt (by positivity)

/-- Every normalized vector lands strictly inside the open ball `‖ν(x)‖² < D`. -/
theorem normVec_norm_sq_lt_D {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps) (x : E) :
    ‖normVec D eps x‖ ^ 2 < D := by
  have hs := normScale_pos hD heps x
  unfold normVec
  rw [norm_smul, Real.norm_eq_abs, abs_of_nonneg (inv_nonneg.mpr hs.le), mul_pow, inv_pow,
    normScale_sq hD heps.le x, inv_mul_eq_div, div_lt_iff₀ (by positivity)]
  field_simp [hD.ne']; nlinarith

/-- Every normalized vector satisfies `‖normVec D eps z‖ ≤ √D`. -/
theorem norm_normVec_le_sqrt {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps) (z : E) :
    ‖normVec D eps z‖ ≤ Real.sqrt D := by
  have hlt := normVec_norm_sq_lt_D hD heps z
  have hsq : ‖normVec D eps z‖ ^ 2 ≤ (Real.sqrt D) ^ 2 := by
    rw [Real.sq_sqrt hD.le]
    exact hlt.le
  nlinarith [norm_nonneg (normVec D eps z), Real.sqrt_nonneg D]

private theorem normVec_two_point_lipschitz_of_le {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps)
    {x y : E} (hxy : ‖y‖ ≤ ‖x‖) :
    ‖normVec D eps x - normVec D eps y‖ ≤ ‖x - y‖ / normScale D eps y := by
  set sx := normScale D eps x
  set sy := normScale D eps y
  have hsx : 0 < sx := normScale_pos hD heps x
  have hsy : 0 < sy := normScale_pos hD heps y
  have hsx2 : sx ^ 2 = eps + ‖x‖ ^ 2 / D := normScale_sq hD heps.le x
  have hsy2 : sy ^ 2 = eps + ‖y‖ ^ 2 / D := normScale_sq hD heps.le y
  have hsq_le : ‖y‖ ^ 2 ≤ ‖x‖ ^ 2 := pow_le_pow_left₀ (norm_nonneg y) hxy 2
  have hsy_le_sx : sy ≤ sx :=
    Real.sqrt_le_sqrt (add_le_add_right (div_le_div_of_nonneg_right hsq_le hD.le) eps)
  have hvec_sq : ‖sy • x - sx • y‖ ^ 2 ≤ sx ^ 2 * ‖x - y‖ ^ 2 := by
    have hexp1 : ‖sy • x - sx • y‖ ^ 2 =
        sy ^ 2 * ‖x‖ ^ 2 - 2 * sx * sy * inner ℝ x y + sx ^ 2 * ‖y‖ ^ 2 := by
      rw [norm_sub_sq_real, norm_smul, norm_smul, Real.norm_eq_abs, Real.norm_eq_abs,
        abs_of_pos hsx, abs_of_pos hsy, real_inner_smul_left, real_inner_smul_right]; ring
    have hexp2 : sx ^ 2 * ‖x - y‖ ^ 2 =
        sx ^ 2 * ‖x‖ ^ 2 - 2 * sx ^ 2 * inner ℝ x y + sx ^ 2 * ‖y‖ ^ 2 := by
      rw [norm_sub_sq_real]; ring
    have hfact : sx ^ 2 * ‖x - y‖ ^ 2 - ‖sy • x - sx • y‖ ^ 2 =
        (sx - sy) * ((sx + sy) * ‖x‖ ^ 2 - 2 * sx * inner ℝ x y) := by rw [hexp1, hexp2]; ring
    have hbrack : 0 ≤ (sx + sy) * ‖x‖ ^ 2 - 2 * sx * inner ℝ x y := by
      have h1 : 2 * sx * ‖y‖ ≤ (sx + sy) * ‖x‖ := by
        have hcross : sx * ‖y‖ ≤ sy * ‖x‖ := by
          have hdiff : (sy * ‖x‖) ^ 2 - (sx * ‖y‖) ^ 2 = eps * (‖x‖ ^ 2 - ‖y‖ ^ 2) := by
            rw [mul_pow, mul_pow, hsx2, hsy2]; ring
          nlinarith [heps.le, mul_nonneg hsx.le (norm_nonneg y), mul_nonneg hsy.le (norm_nonneg x),
            sq_nonneg (sy * ‖x‖ - sx * ‖y‖)]
        nlinarith [mul_le_mul_of_nonneg_left hxy hsx.le]
      nlinarith [mul_le_mul_of_nonneg_right h1 (norm_nonneg x),
        mul_le_mul_of_nonneg_left (real_inner_le_norm x y) (by positivity : 0 ≤ 2 * sx)]
    nlinarith [sub_nonneg.mpr hsy_le_sx]
  have hrew : normVec D eps x - normVec D eps y = (sx * sy)⁻¹ • (sy • x - sx • y) := by
    unfold normVec; rw [smul_sub, smul_smul, smul_smul,
      show (sx * sy)⁻¹ * sy = sx⁻¹ by field_simp [hsx.ne', hsy.ne'],
      show (sx * sy)⁻¹ * sx = sy⁻¹ by field_simp [hsx.ne', hsy.ne']]
  rw [hrew, norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr (mul_pos hsx hsy)),
    inv_mul_le_iff₀ (mul_pos hsx hsy)]
  have hgoal_sq : ‖sy • x - sx • y‖ ^ 2 ≤ (sx * sy * (‖x - y‖ / sy)) ^ 2 := by
    rw [show sx * sy * (‖x - y‖ / sy) = sx * ‖x - y‖ by field_simp [hsy.ne'], mul_pow]; exact hvec_sq
  nlinarith [norm_nonneg (sy • x - sx • y), show 0 ≤ sx * sy * (‖x - y‖ / sy) by positivity,
    sq_nonneg (sx * sy * (‖x - y‖ / sy) - ‖sy • x - sx • y‖)]

/-- Calculus-free exact two-point Lipschitz law for RMS normalization:
`‖ν(x) - ν(y)‖ ≤ ‖x - y‖ / min (σ(x)) (σ(y))`. -/
theorem normVec_two_point_lipschitz {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps) (x y : E) :
    ‖normVec D eps x - normVec D eps y‖ ≤ ‖x - y‖ / min (normScale D eps x) (normScale D eps y) := by
  have hmono : ∀ a b : E, ‖a‖ ≤ ‖b‖ → normScale D eps a ≤ normScale D eps b := fun a b hab =>
    Real.sqrt_le_sqrt (add_le_add_right
      (div_le_div_of_nonneg_right (pow_le_pow_left₀ (norm_nonneg a) hab 2) hD.le) eps)
  rcases le_total ‖y‖ ‖x‖ with hle | hle
  · rw [min_eq_right (hmono y x hle)]; exact normVec_two_point_lipschitz_of_le hD heps hle
  · rw [min_eq_left (hmono x y hle), norm_sub_rev (normVec D eps x), norm_sub_rev x]
    exact normVec_two_point_lipschitz_of_le hD heps hle

private theorem normScale_smul_eq_iff {D eps s : ℝ} (hD : 0 < D) (heps : 0 < eps)
    (hs : 0 < s) (y : E) :
    normScale D eps (s • y) = s ↔ s ^ 2 * (1 - ‖y‖ ^ 2 / D) = eps := by
  have heq := normScale_sq hD heps.le (s • y)
  rw [norm_smul, Real.norm_eq_abs, abs_of_pos hs, mul_pow] at heq
  have hpos := normScale_pos hD heps (s • y)
  rw [mul_sub, mul_one, ← mul_div_assoc]
  constructor
  · intro h
    rw [h] at heq
    linarith
  · intro h
    have he : normScale D eps (s • y) ^ 2 = s ^ 2 := by linarith
    nlinarith [sq_nonneg (normScale D eps (s • y) - s)]

/-- Exact inverse fiber of positive-offset RMS normalization on the open ball `‖y‖² < D`. -/
theorem normVec_eq_iff_radial_source {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps) (x y : E) :
    normVec D eps x = y ↔ ‖y‖ ^ 2 < D ∧
      x = Real.sqrt (eps / (1 - ‖y‖ ^ 2 / D)) • y := by
  let u := 1 - ‖y‖ ^ 2 / D
  constructor
  · intro h
    have hy : ‖y‖ ^ 2 < D := h ▸ normVec_norm_sq_lt_D hD heps x
    have hu : 0 < u := sub_pos.mpr ((div_lt_one hD).mpr hy)
    let s := normScale D eps x
    have hs : 0 < s := normScale_pos hD heps x
    have hxy : x = s • y := by
      rw [← h, normVec, smul_smul]
      simp [s, (normScale_pos hD heps x).ne']
    have heq : s ^ 2 * u = eps :=
      (normScale_smul_eq_iff hD heps hs y).mp (by rw [← hxy])
    have hroot : Real.sqrt (eps / u) = s := by
      rw [← heq, mul_div_cancel_right₀ _ hu.ne', Real.sqrt_sq hs.le]
    exact ⟨hy, hroot ▸ hxy⟩
  · rintro ⟨hy, hxy⟩
    have hu : 0 < u := sub_pos.mpr ((div_lt_one hD).mpr hy)
    let s := Real.sqrt (eps / u)
    have hs : 0 < s := Real.sqrt_pos.mpr (div_pos heps hu)
    have heq : s ^ 2 * u = eps := by
      rw [show s ^ 2 = eps / u from Real.sq_sqrt (div_pos heps hu).le,
        div_mul_cancel₀ _ hu.ne']
    change x = s • y at hxy
    rw [hxy, normVec, (normScale_smul_eq_iff hD heps hs y).mpr heq,
      smul_smul, inv_mul_cancel₀ hs.ne', one_smul]

/-- Residual block `B(x) = x + f(x)`. -/
def resBlock {V : Type*} [Add V] (f : V → V) (x : V) : V :=
  x + f x

/-- Pre-RMSNorm residual block `B(x) = x + h(normVec D eps x)`. -/
noncomputable def prenormResBlock (D eps : ℝ) (h : E → E) (x : E) : E :=
  resBlock (fun z => h (normVec D eps z)) x

end NormalizationPrimitives

section SoftmaxAndPolarizationPrimitives

/-- Row-wise softmax `A_{ij} = exp(L_{ij}) / ∑_k exp(L_{ik})`. -/
noncomputable def rowSoftmax {Q K : Type*} [Fintype K] (L : Q → K → ℝ) (i : Q) (j : K) : ℝ :=
  Real.exp (L i j) / ∑ k : K, Real.exp (L i k)

/-- Vector softmax `softmaxVec s j = exp(s j) / ∑_k exp(s k)`. -/
noncomputable def softmaxVec {I : Type*} [Fintype I] (s : I → ℝ) (j : I) : ℝ :=
  Real.exp (s j) / ∑ k : I, Real.exp (s k)

theorem rowSoftmax_denom_pos {Q K : Type*} [Fintype K] [Nonempty K] (L : Q → K → ℝ) (i : Q) :
    0 < ∑ k : K, Real.exp (L i k) :=
  Finset.sum_pos (fun k _ => Real.exp_pos (L i k)) Finset.univ_nonempty

theorem rowSoftmax_pos {Q K : Type*} [Fintype K] [Nonempty K] (L : Q → K → ℝ) (i : Q) (j : K) :
    0 < rowSoftmax L i j :=
  div_pos (Real.exp_pos (L i j)) (rowSoftmax_denom_pos L i)

theorem log_rowSoftmax {Q K : Type*} [Fintype K] [Nonempty K] (L : Q → K → ℝ) (i : Q) (j : K) :
    Real.log (rowSoftmax L i j) = L i j - Real.log (∑ k : K, Real.exp (L i k)) := by
  unfold rowSoftmax
  rw [Real.log_div (Real.exp_pos _).ne' (rowSoftmax_denom_pos L i).ne', Real.log_exp]

/-- Unordered basis-pair probe vector `e_i + e_j` for symmetric-matrix polarization. -/
noncomputable def pairProbe {n : ℕ} : Sym2 (Fin n) → (Fin n → ℝ) :=
  Sym2.lift ⟨fun i j => Pi.single i 1 + Pi.single j 1, fun _ _ => add_comm _ _⟩

private theorem basisPair_read {n : ℕ} (H : Matrix (Fin n) (Fin n) ℝ) (hH : H.IsSymm)
    (i j : Fin n) :
    dotProduct (pairProbe s(i, j)) (H.mulVec (pairProbe s(i, j))) =
      H i i + 2 * H i j + H j j := by
  simp only [pairProbe, Sym2.lift_mk, Matrix.mulVec_add, add_dotProduct, dotProduct_add]
  have hji : H j i = H i j := congrFun (congrFun hH i) j
  simp [dotProduct, Matrix.mulVec, Pi.single_apply, hji]
  ring

/-- Exact reconstruction of a symmetric matrix from its `choose (n + 1) 2` basis-pair quadratic reads. -/
theorem symmetric_matrix_eq_iff_pair_reads {n : ℕ} {H K : Matrix (Fin n) (Fin n) ℝ}
    (hH : H.IsSymm) (hK : K.IsSymm) :
    (∀ a : Sym2 (Fin n), dotProduct (pairProbe a) (H.mulVec (pairProbe a)) =
      dotProduct (pairProbe a) (K.mulVec (pairProbe a))) ↔ H = K := by
  constructor
  · intro heq
    have pair (i j : Fin n) := heq s(i, j)
    simp only [basisPair_read H hH, basisPair_read K hK] at pair
    ext i j
    linarith [pair i i, pair j j, pair i j]
  · rintro rfl _
    rfl

end SoftmaxAndPolarizationPrimitives

end SharedPrimitives

/-! ## Section 1: Separation of Sigmoid Rates on a Real Ray -/

section SigmoidTailSeparation

open Filter

private theorem neg_exp_limit {a : ℝ} (ha : 0 < a) :
    Tendsto (fun t : ℝ => Real.exp (-(a * t))) atTop (𝓝 0) :=
  Real.tendsto_exp_neg_atTop_nhds_zero.comp ((tendsto_const_mul_atTop_of_pos ha).2 tendsto_id)

private theorem scaled_tail (m a c t : ℝ) :
    Real.exp (m * t) * (c / (1 + Real.exp (a * t))) =
      c * Real.exp ((m - a) * t) / (1 + Real.exp (-(a * t))) := by
  rw [sub_mul, Real.exp_sub, Real.exp_neg]
  have he := Real.exp_pos (a * t)
  field_simp
  ring

private theorem scaled_tail_limit {m a : ℝ} (c : ℝ) (ha : 0 < a) (hm : m ≤ a) :
    Tendsto (fun t : ℝ => Real.exp (m * t) * (c / (1 + Real.exp (a * t))))
      atTop (𝓝 (if m = a then c else 0)) := by
  simp only [scaled_tail]
  have hden : Tendsto (fun t : ℝ => 1 + Real.exp (-(a * t))) atTop (𝓝 1) := by
    simpa using (tendsto_const_nhds (x := (1 : ℝ))).add (neg_exp_limit ha)
  rcases hm.eq_or_lt with rfl | hlt
  · simp only [sub_self, zero_mul, Real.exp_zero, mul_one]
    simpa [Pi.div_def] using (tendsto_const_nhds (x := c)).div hden one_ne_zero
  · have hnum : Tendsto (fun t : ℝ => Real.exp ((m - a) * t)) atTop (𝓝 0) := by
      simpa only [← neg_mul, neg_sub] using neg_exp_limit (sub_pos.mpr hlt)
    simpa [hlt.ne, Pi.div_def, Pi.mul_def] using
      ((tendsto_const_nhds (x := c)).mul hnum).div hden one_ne_zero

/-- The constant and all coefficients of a vanishing finite sum of distinct positive
logistic tails are zero. It suffices to know the sum on the positive half-line. -/
theorem distinct_sigmoid_tail_rates {ι : Type*} [Fintype ι] (a c : ι → ℝ) (C : ℝ)
    (ha : ∀ i, 0 < a i) (hinj : Function.Injective a)
    (h : ∀ t : ℝ, 0 < t → C + ∑ i, c i / (1 + Real.exp (a i * t)) = 0) :
    C = 0 ∧ ∀ i, c i = 0 := by
  classical
  have hz : Tendsto (fun t : ℝ => ∑ i, c i / (1 + Real.exp (a i * t))) atTop (𝓝 0) := by
    have hterm (i : ι) : Tendsto (fun t : ℝ => c i / (1 + Real.exp (a i * t))) atTop (𝓝 0) := by
      simpa [(ha i).ne] using scaled_tail_limit (m := 0) (c i) (ha i) (ha i).le
    simpa using tendsto_finsetSum Finset.univ (fun i _ => hterm i)
  have hC : C = 0 := by
    have hsum := (tendsto_const_nhds (x := C)).add hz
    have heq : (fun t : ℝ => C + ∑ i, c i / (1 + Real.exp (a i * t))) =ᶠ[atTop] fun _ => 0 :=
      (eventually_gt_atTop (0 : ℝ)).mono h
    simpa using tendsto_nhds_unique hsum (tendsto_const_nhds.congr' heq.symm)
  refine ⟨hC, ?_⟩
  subst C
  simp only [zero_add] at h
  by_contra! hne
  let s := Finset.univ.filter (fun i => c i ≠ 0)
  obtain ⟨j, hj⟩ := hne
  have hs : s.Nonempty := ⟨j, Finset.mem_filter.mpr ⟨Finset.mem_univ j, hj⟩⟩
  obtain ⟨k, hk, hmin⟩ := s.exists_min_image a hs
  have hck : c k ≠ 0 := (Finset.mem_filter.mp hk).2
  have hterm (i : ι) :
      Tendsto (fun t : ℝ => Real.exp (a k * t) * (c i / (1 + Real.exp (a i * t))))
        atTop (𝓝 (if k = i then c i else 0)) := by
    by_cases hi : c i = 0
    · simp [hi]
    · have hm := hmin i (Finset.mem_filter.mpr ⟨Finset.mem_univ i, hi⟩)
      simpa [hinj.eq_iff] using scaled_tail_limit (c i) (ha i) hm
  have hsum := tendsto_finsetSum Finset.univ (fun i _ => hterm i)
  have heq : (fun t : ℝ => ∑ i, Real.exp (a k * t) * (c i / (1 + Real.exp (a i * t))))
      =ᶠ[atTop] fun _ => 0 := by
    filter_upwards [eventually_gt_atTop (0 : ℝ)] with t ht
    rw [← Finset.mul_sum, h t ht, mul_zero]
  exact hck (by simpa using tendsto_nhds_unique hsum (tendsto_const_nhds.congr' heq.symm))

private theorem signed_term (b p n t : ℝ) (hb : b ≠ 0) :
    p * b / (1 + Real.exp (-(b * t))) - n * b / (1 + Real.exp (b * t)) =
    (if 0 < b then p * b else -(n * b)) + (-(p + n) * |b|) / (1 + Real.exp (|b| * t)) := by
  have he := Real.exp_pos (b * t)
  rcases lt_or_gt_of_ne hb with hlt | hgt
  · simp only [abs_of_neg hlt, if_neg hlt.not_gt, neg_mul, Real.exp_neg]
    field_simp
    ring
  · simp only [abs_of_pos hgt, if_pos hgt, Real.exp_neg]
    field_simp
    ring

/-- A signed gate pair contributes its sum of coefficients to the decaying tail,
independently of which gate sign has positive projection onto the chosen ray. -/
theorem signed_ray_coefficients {ι : Type*} [Fintype ι] (b p n : ι → ℝ)
    (hb : ∀ i, b i ≠ 0) (hinj : Function.Injective (fun i => |b i|))
    (h : ∀ t : ℝ, 0 < t → ∑ i, (p i * b i / (1 + Real.exp (-(b i * t))) -
      n i * b i / (1 + Real.exp (b i * t))) = 0) : ∀ i, p i + n i = 0 := by
  have hsum (t : ℝ) (ht : 0 < t) :
      (∑ i, if 0 < b i then p i * b i else -(n i * b i)) +
      (∑ i, -(p i + n i) * |b i| / (1 + Real.exp (|b i| * t))) = 0 := by
    rw [← Finset.sum_add_distrib]
    refine Eq.trans ?_ (h t ht)
    exact Finset.sum_congr rfl fun i _ => (signed_term (b i) (p i) (n i) t (hb i)).symm
  have hc := (distinct_sigmoid_tail_rates (fun i => |b i|) (fun i => -(p i + n i) * |b i|)
    _ (fun i => abs_pos.mpr (hb i)) hinj hsum).2
  intro i
  have hz := (mul_eq_zero.mp (hc i)).resolve_right (abs_ne_zero.mpr (hb i))
  exact neg_eq_zero.mp hz

end SigmoidTailSeparation

/-! ## Section 2: Functional Equivalence from Signed SwiGLU Gate Rows -/

section WeightEquivalence

variable {E ι : Type*} [AddCommGroup E] [Module ℝ E] [Fintype ι]

/-- The scalar output after combining rows with gates exactly equal to `±g`. -/
noncomputable def signedWrite (g p n : ι → Module.Dual ℝ E) (x : E) : ℝ :=
  ∑ i, (p i x * silu (g i x) + n i x * silu (-(g i x)))

private theorem generic_ray (g : ι → Module.Dual ℝ E) (L : Module.Dual ℝ E)
    (hg : ∀ i, g i ≠ 0) (hd : ∀ i j, i ≠ j → g i ≠ g j ∧ g i ≠ -g j)
    (hL : L ≠ 0) :
    ∃ x, L x ≠ 0 ∧ (∀ i, g i x ≠ 0) ∧ Function.Injective (fun i => |g i x|) := by
  classical
  let sums := Finset.univ.image (fun ij : ι × ι => g ij.1 + g ij.2)
  let diffs := Finset.univ.image (fun ij : ι × ι => g ij.1 - g ij.2)
  let fs := (insert L (Finset.univ.image g ∪ (sums ∪ diffs))).erase 0
  obtain ⟨x, hx⟩ := Module.Dual.exists_forall_ne_zero_of_forall_exists
    (fun f : fs => (f.1 : Module.Dual ℝ E)) (by
      intro f
      by_contra! hz
      exact (Finset.mem_erase.mp f.property).1 (LinearMap.ext hz))
  have avoid (f : Module.Dual ℝ E) (h : f ∈ fs) : f x ≠ 0 := hx ⟨f, h⟩
  refine ⟨x, avoid L (by simp [fs, hL]), fun i => avoid (g i) ?_, ?_⟩
  · exact Finset.mem_erase.mpr ⟨hg i, Finset.mem_insert_of_mem <|
      Finset.mem_union_left _ (Finset.mem_image.mpr ⟨i, Finset.mem_univ _, rfl⟩)⟩
  · intro i j hij
    by_contra hne
    obtain ⟨hn, hp⟩ := hd i j hne
    rcases abs_eq_abs.mp hij with h | h
    · apply avoid (g i - g j) (Finset.mem_erase.mpr ⟨sub_ne_zero.mpr hn,
        Finset.mem_insert_of_mem <| Finset.mem_union_right _ <| Finset.mem_union_right _ <|
          Finset.mem_image.mpr ⟨(i, j), Finset.mem_univ _, rfl⟩⟩)
      exact sub_eq_zero.mpr h
    · apply avoid (g i + g j) (Finset.mem_erase.mpr ⟨fun h0 => hp (eq_neg_of_add_eq_zero_left h0),
        Finset.mem_insert_of_mem <| Finset.mem_union_right _ <| Finset.mem_union_left _ <|
          Finset.mem_image.mpr ⟨(i, j), Finset.mem_univ _, rfl⟩⟩)
      exact eq_neg_iff_add_eq_zero.mp h

private theorem drop_gate_pairs (g p n : ι → Module.Dual ℝ E)
    (h : ∀ i, p i + n i = 0) (x : E) :
    signedWrite g p n x = ∑ i, p i x * g i x := by
  apply Finset.sum_congr rfl
  intro i _
  have hzero : p i x + n i x = 0 := LinearMap.congr_fun (h i) x
  have hid := silu_sub_neg (g i x)
  linear_combination (silu (-(g i x))) * hzero + (p i x) * hid

/-- The unsigned linear maps and the residual quadratic classify a scalar `SwiGLU` write. -/
theorem signedWrite_eq_zero_iff
    (g p n : ι → Module.Dual ℝ E) (hg : ∀ i, g i ≠ 0)
    (hd : ∀ i j, i ≠ j → g i ≠ g j ∧ g i ≠ -g j) :
    (∀ x, signedWrite g p n x = 0) ↔
      (∀ i, p i + n i = 0) ∧ (∀ x, ∑ i, p i x * g i x = 0) := by
  constructor
  · intro hw
    have hc (j : ι) : p j + n j = 0 := by
      by_contra hne
      obtain ⟨x, htest, hx, hdist⟩ := generic_ray g (p j + n j) hg hd hne
      apply htest
      apply signed_ray_coefficients (fun i => g i x) (fun i => p i x) (fun i => n i x) hx hdist _ j
      intro t ht
      apply (mul_eq_zero.mp (_ : t ^ 2 * _ = 0)).resolve_left (pow_ne_zero 2 ht.ne')
      rw [Finset.mul_sum]
      convert hw (t • x) using 1
      unfold signedWrite
      apply Finset.sum_congr rfl
      intro i _
      simp only [map_smul, smul_eq_mul, silu, neg_neg, mul_comm t (g i x)]
      ring
    exact ⟨hc, fun x => (drop_gate_pairs g p n hc x).symm.trans (hw x)⟩
  · rintro ⟨hc, hq⟩ x
    exact (drop_gate_pairs g p n hc x).trans (hq x)

/-- Test equality of whole writes from their stored coefficient maps. The common
roster may include gates absent on either side by taking their coefficients to be zero.
For a vector write this criterion applies to each output coordinate. -/
theorem signedWrite_eq_iff (g p n p' n' : ι → Module.Dual ℝ E)
    (hg : ∀ i, g i ≠ 0) (hd : ∀ i j, i ≠ j → g i ≠ g j ∧ g i ≠ -g j) :
    (∀ x, signedWrite g p n x = signedWrite g p' n' x) ↔
      (∀ i, p i + n i = p' i + n' i) ∧
      (∀ x, ∑ i, p i x * g i x = ∑ i, p' i x * g i x) := by
  let dp := fun i => p i - p' i
  let dn := fun i => n i - n' i
  have coeff (i : ι) : dp i + dn i = (p i + n i) - (p' i + n' i) := by
    dsimp [dp, dn]
    abel
  have hw (x : E) : signedWrite g dp dn x = signedWrite g p n x - signedWrite g p' n' x := by
    unfold signedWrite
    rw [← Finset.sum_sub_distrib]
    apply Finset.sum_congr rfl
    intro i _
    simp only [dp, dn, LinearMap.sub_apply]
    ring
  have hq (x : E) : ∑ i, dp i x * g i x =
      (∑ i, p i x * g i x) - ∑ i, p' i x * g i x := by
    simp only [dp, LinearMap.sub_apply, sub_mul, Finset.sum_sub_distrib]
  constructor
  · intro h
    obtain ⟨hc, hr⟩ := (signedWrite_eq_zero_iff g dp dn hg hd).mp
      (fun x => (hw x).trans (sub_eq_zero.mpr (h x)))
    refine ⟨fun i => ?_, fun x => sub_eq_zero.mp ((hq x).symm.trans (hr x))⟩
    exact sub_eq_zero.mp ((coeff i).symm.trans (hc i))
  · rintro ⟨hc, hr⟩ x
    apply sub_eq_zero.mp
    rw [← hw]
    apply (signedWrite_eq_zero_iff g dp dn hg hd).mpr _ x
    refine ⟨fun i => ?_, fun y => (hq y).trans (sub_eq_zero.mpr (hr y))⟩
    exact (coeff i).trans (sub_eq_zero.mpr (hc i))

end WeightEquivalence

/-! ## Section 3: Exact Hidden Width of a Scalar Quadratic SwiGLU Write -/

section QuadraticNativeWidth

open Filter

variable {E : Type*} [AddCommGroup E] [Module ℝ E]

private theorem saturated_limit (a b : ℝ) :
    Tendsto (fun t : ℝ => a * b * Real.sigmoid (t * b)) atTop
      (𝓝 (if 0 < b then a * b else 0)) := by
  rcases lt_trichotomy b 0 with hn | rfl | hp
  · have h := Real.tendsto_sigmoid_atBot.comp ((tendsto_mul_const_atBot_of_neg hn).2 tendsto_id)
    simpa [hn.not_gt, Function.comp_def] using h.const_mul (a * b)
  · simp
  · have h := Real.tendsto_sigmoid_atTop.comp ((tendsto_mul_const_atTop_of_pos hp).2 tendsto_id)
    simpa [hp, Function.comp_def] using h.const_mul (a * b)

private theorem saturated_write {m : ℕ} (Q : QuadraticForm ℝ E)
    (g u : Fin m → Module.Dual ℝ E) (d : Fin m → ℝ)
    (h : ∀ x, ∑ j, d j * u j x * silu (g j x) = Q x) (x : E) :
    Q x = ∑ j, if 0 < g j x then d j * u j x * g j x else 0 := by
  have hs := tendsto_finsetSum Finset.univ (fun j _ => saturated_limit (d j * u j x) (g j x))
  have heq : (fun t : ℝ => ∑ j, d j * u j x * g j x * Real.sigmoid (t * g j x))
      =ᶠ[atTop] fun _ => Q x := by
    filter_upwards [eventually_gt_atTop (0 : ℝ)] with t ht
    apply mul_left_cancel₀ (mul_ne_zero ht.ne' ht.ne') (a := t * t)
    rw [← smul_eq_mul (t * t) (Q x), ← Q.map_smul, ← h, Finset.mul_sum]
    apply Finset.sum_congr rfl
    intro j _
    simp only [map_smul, smul_eq_mul, silu, Real.sigmoid, div_eq_mul_inv]
    ring
  exact tendsto_nhds_unique (tendsto_const_nhds.congr' heq.symm) hs

private theorem sign_stabilizes {m : ℕ} (g : Fin m → Module.Dual ℝ E) (v x : E)
    (hv : ∀ j, g j ≠ 0 → g j v ≠ 0) :
    ∀ᶠ t : ℝ in atTop, ∀ j, (0 < g j (t • v + x)) ↔ (0 < g j v) := by
  apply eventually_all.mpr
  intro j
  by_cases hzero : g j = 0
  · simp [hzero]
  rcases lt_or_gt_of_ne (hv j hzero) with hn | hp
  · have hlim := (tendsto_mul_const_atBot_of_neg hn).2 (tendsto_id (α := ℝ))
    filter_upwards [hlim.eventually_lt_atBot (-(g j x))] with t ht
    simp only [map_add, map_smul, smul_eq_mul]
    dsimp at ht
    exact iff_of_false (by linarith) hn.not_gt
  · have hlim := (tendsto_mul_const_atTop_of_pos hp).2 (tendsto_id (α := ℝ))
    filter_upwards [hlim.eventually_gt_atTop (-(g j x))] with t ht
    simp only [map_add, map_smul, smul_eq_mul]
    dsimp at ht
    exact iff_of_true (by linarith) hp

private theorem quadratic_parallelogram (Q : QuadraticForm ℝ E) (v x : E) :
    Q (v + x) + Q (v + -x) = 2 * Q v + 2 * Q x := by
  have h := Q.polar_neg_right v x
  simp only [QuadraticMap.polar, QuadraticMap.map_neg] at h
  linarith

/-- Each open gate chamber of an exactly quadratic write selects original raw terms
which, after removing their sigmoid gates, reconstruct the quadratic on the whole space. -/
theorem chamber_reconstructs_quadratic {m : ℕ} (Q : QuadraticForm ℝ E)
    (g u : Fin m → Module.Dual ℝ E) (d : Fin m → ℝ)
    (h : ∀ x, ∑ j, d j * u j x * silu (g j x) = Q x)
    (v : E) (hv : ∀ j, g j ≠ 0 → g j v ≠ 0) (x : E) :
    Q x = ∑ j ∈ Finset.univ.filter (fun j => 0 < g j v), d j * u j x * g j x := by
  classical
  let s := Finset.univ.filter (fun j => 0 < g j v)
  let P : QuadraticForm ℝ E := ∑ j ∈ s, QuadraticMap.linMulLin (d j • u j) (g j)
  have peval (z : E) : P z = ∑ j ∈ s, d j * u j z * g j z := by
    simp [P, QuadraticMap.sum_apply, QuadraticMap.linMulLin_apply]
  have agree (z : E) (hz : ∀ j, (0 < g j z) ↔ (0 < g j v)) : Q z = P z := by
    rw [saturated_write Q g u d h, peval, Finset.sum_filter]
    apply Finset.sum_congr rfl
    intro j _
    simp only [hz j]
  have eventual (z : E) : ∀ᶠ t : ℝ in atTop, Q (t • v + z) = P (t • v + z) :=
    (sign_stabilizes g v z hv).mono fun _ => agree _
  obtain ⟨t, ht, ht', ht0⟩ := ((eventual x).and ((eventual (-x)).and (eventual 0))).exists
  simp only [add_zero] at ht0
  rw [← peval]
  linarith [quadratic_parallelogram Q (t • v) x, quadratic_parallelogram P (t • v) x]

/-- The smaller of two opposite raw chambers gives at most half the original width
in bilinear products. Dead, repeated, and canceling neurons are allowed. -/
theorem native_quadratic_pair_count (Q : QuadraticForm ℝ E) {m : ℕ}
    (g u : Fin m → Module.Dual ℝ E) (d : Fin m → ℝ)
    (h : ∀ x, ∑ j, d j * u j x * silu (g j x) = Q x) :
    ∃ (k : ℕ) (a b : Fin k → Module.Dual ℝ E),
      2 * k ≤ m ∧ ∀ x, Q x = ∑ j, a j x * b j x := by
  classical
  obtain ⟨v, hv⟩ := Module.Dual.exists_forall_ne_zero_of_forall_exists
    (fun j : {i : Fin m // g i ≠ 0} => g j) (by
      intro j
      by_contra! hz
      exact j.property (LinearMap.ext fun x => hz x))
  have hreg (j : Fin m) (hj : g j ≠ 0) : g j v ≠ 0 := hv ⟨j, hj⟩
  let active (w : E) := Finset.univ.filter (fun j => 0 < g j w)
  have hdis : Disjoint (active v) (active (-v)) := by
    apply Finset.disjoint_left.mpr
    intro j hj hn
    simp [active] at hj hn
    linarith
  have hcard : (active v).card + (active (-v)).card ≤ m := by
    rw [← Finset.card_union_of_disjoint hdis]
    exact (Finset.card_le_univ _).trans_eq (Fintype.card_fin m)
  have build (w : E) (hw : ∀ j, g j ≠ 0 → g j w ≠ 0) (hc : 2 * (active w).card ≤ m) :
      ∃ (k : ℕ) (a b : Fin k → Module.Dual ℝ E),
        2 * k ≤ m ∧ ∀ x, Q x = ∑ j, a j x * b j x := by
    let e := (active w).equivFin
    refine ⟨_, fun j => d (e.symm j) • u (e.symm j), fun j => g (e.symm j), hc, ?_⟩
    intro x
    rw [chamber_reconstructs_quadratic Q g u d h w hw x]
    change (∑ j ∈ active w, _) = _
    rw [← Finset.sum_coe_sort]
    exact Fintype.sum_equiv e _ _ (by simp [e])
  by_cases hc : 2 * (active v).card ≤ m
  · exact build v hreg hc
  · exact build (-v) (fun j hj => by simpa using hreg j hj) (by omega)

private theorem pad_family {ι V : Type*} [Fintype ι] [Zero V] (f : ι → V) {m : ℕ}
    (hm : Fintype.card ι ≤ m) :
    ∃ p : Fin m → V, ∀ F : V → ℝ, F 0 = 0 → ∑ j, F (p j) = ∑ i, F (f i) := by
  classical
  obtain ⟨r, rfl⟩ := Nat.exists_eq_add_of_le hm
  let e := Fintype.equivFin ι
  refine ⟨Fin.addCases (fun j => f (e.symm j)) (fun _ => 0), ?_⟩
  intro F hF
  rw [Fin.sum_univ_add]
  simp only [Fin.addCases_left, Fin.addCases_right, hF, Finset.sum_const_zero, add_zero]
  exact Fintype.sum_equiv e.symm _ _ fun _ => rfl

variable [FiniteDimensional ℝ E]

private theorem signature_bound (Q : QuadraticForm ℝ E) {k : ℕ}
    (a b : Fin k → Module.Dual ℝ E) (h : ∀ x, Q x = ∑ j, a j x * b j x) :
    max (sigPos Q) (sigNeg Q) ≤ k := by
  have dim_bound (V : Submodule ℝ E) (hn : ∀ x : V, x ≠ 0 → Q x ≠ 0) :
      Module.finrank ℝ V ≤ k := by
    let L : V →ₗ[ℝ] (Fin k → ℝ) := LinearMap.pi fun j => (a j).comp V.subtype
    have hi : Function.Injective L := by
      rw [injective_iff_map_eq_zero]
      intro x hx
      by_contra hx'
      apply hn x hx'
      rw [h]
      apply Finset.sum_eq_zero
      intro j _
      have hz : a j x = 0 := congr_fun hx j
      rw [hz, zero_mul]
    simpa using LinearMap.finrank_le_finrank_of_injective hi
  obtain ⟨P, hP, hp⟩ := exists_finrank_eq_sigPos_and_posDef Q
  obtain ⟨N, hN, hn⟩ := exists_finrank_eq_sigNeg_and_negDef Q
  rw [← hP, ← hN]
  exact max_le (dim_bound P (fun x hx => (hp x hx).ne'))
    (dim_bound N (fun x hx => ne_of_lt (by simpa using hn x hx)))

/-- Real bilinear atom rank: each pair of opposite-sign squares gives one product;
unpaired squares use the same rule with a zero coordinate on the other side. -/
theorem bilinear_width_iff (Q : QuadraticForm ℝ E) (k : ℕ) :
    (∃ a b : Fin k → Module.Dual ℝ E, ∀ x, Q x = ∑ j, a j x * b j x) ↔
      max (sigPos Q) (sigNeg Q) ≤ k := by
  classical
  constructor
  · rintro ⟨a, b, h⟩
    exact signature_bound Q a b h
  intro hk
  obtain ⟨w, hw, he⟩ := Q.equivalent_one_zero_neg_one_weighted_sum_squared
  obtain ⟨e⟩ := he
  let P := Finset.univ.filter (fun i => 0 < w i)
  let N := Finset.univ.filter (fun i => w i < 0)
  let L (i) : Module.Dual ℝ E := (LinearMap.proj i).comp e.toLinearEquiv.toLinearMap
  have hp : Fintype.card P ≤ k := by
    rw [Fintype.card_coe]
    have heq := QuadraticForm.sigPos_of_equiv_weightedSumSquares ⟨e⟩
    simpa [P, heq, Set.ncard_eq_toFinset_card'] using (le_max_left (sigPos Q) (sigNeg Q)).trans hk
  have hn : Fintype.card N ≤ k := by
    rw [Fintype.card_coe]
    have heq := QuadraticForm.sigNeg_of_equiv_weightedSumSquares ⟨e⟩
    simpa [N, heq, Set.ncard_eq_toFinset_card'] using (le_max_right (sigPos Q) (sigNeg Q)).trans hk
  obtain ⟨p, hp'⟩ := pad_family (fun j : P => L j) hp
  obtain ⟨n, hn'⟩ := pad_family (fun j : N => L j) hn
  refine ⟨fun j => p j + n j, fun j => p j - n j, ?_⟩
  intro x
  have hpos := hp' (fun f => (f x) ^ 2) (by simp)
  have hneg := hn' (fun f => (f x) ^ 2) (by simp)
  rw [Finset.sum_coe_sort P (fun i => (L i x) ^ 2)] at hpos
  rw [Finset.sum_coe_sort N (fun i => (L i x) ^ 2)] at hneg
  calc
    Q x = ∑ i, w i * ((L i) x) ^ 2 := by
      rw [← e.map_app x, QuadraticMap.weightedSumSquares_apply]
      simp [L, pow_two]
    _ = (∑ i ∈ P, ((L i) x) ^ 2) - ∑ i ∈ N, ((L i) x) ^ 2 := by
      simp only [P, N, Finset.sum_filter, ← Finset.sum_sub_distrib]
      apply Finset.sum_congr rfl
      intro i _
      rcases hw i with hi | hi | hi <;> norm_num [hi]
    _ = ∑ j, ((p j + n j) x) * ((p j - n j) x) := by
      rw [← hpos, ← hneg, ← Finset.sum_sub_distrib]
      apply Finset.sum_congr rfl
      intro j _
      simp only [LinearMap.add_apply, LinearMap.sub_apply]
      ring

/-- The minimum number of native bias-free `SwiGLU` neurons that implement a scalar
quadratic on the whole input space is twice the larger index of inertia. -/
theorem native_pure_quadratic_minimum_width (Q : QuadraticForm ℝ E) (m : ℕ) :
    (∃ (g u : Fin m → Module.Dual ℝ E) (d : Fin m → ℝ),
      ∀ x, ∑ j, d j * u j x * silu (g j x) = Q x) ↔
      2 * max (sigPos Q) (sigNeg Q) ≤ m := by
  classical
  constructor
  · rintro ⟨g, u, d, h⟩
    obtain ⟨k, a, b, hk, hab⟩ := native_quadratic_pair_count Q g u d h
    exact (Nat.mul_le_mul_left 2 (signature_bound Q a b hab)).trans hk
  intro hm
  let k := max (sigPos Q) (sigNeg Q)
  obtain ⟨a, b, h⟩ := (bilinear_width_iff Q k).2 le_rfl
  let W : Fin k ⊕ Fin k → Module.Dual ℝ E × Module.Dual ℝ E :=
    Sum.elim (fun j => (a j, b j)) (fun j => (-a j, -b j))
  have hc : Fintype.card (Fin k ⊕ Fin k) ≤ m := by simpa [two_mul, k] using hm
  obtain ⟨p, hp⟩ := pad_family W hc
  refine ⟨fun j => (p j).1, fun j => (p j).2, fun _ => 1, ?_⟩
  intro x
  simp only [one_mul]
  rw [hp (fun z => z.2 x * silu (z.1 x)) (by simp), Fintype.sum_sum_type, h, ← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl
  intro j _
  simp only [W, Sum.elim_inl, Sum.elim_inr, LinearMap.neg_apply]
  linear_combination (b j x) * silu_sub_neg (a j x)

end QuadraticNativeWidth

/-! ## Section 4: Finite Certificates for Width and Orientation of a SwiGLU Layer -/

section NativeGateRigidity

/-- Each distinct occupied class requires its own neuron in a competing representation. -/
theorem occupied_width_le {ι ν γ : Type*} [Fintype ι] [Fintype ν]
    (g : ι → γ) (g' : ν → γ) (hg : Function.Injective g)
    (hcover : ∀ i, ∃ j, g' j = g i) : Fintype.card ι ≤ Fintype.card ν := by
  classical
  choose repr hrepr using hcover
  apply Fintype.card_le_of_injective repr
  intro i j hij
  exact hg ((hrepr i).symm.trans ((congrArg g' hij).trans (hrepr j)))

/-- Independent probe columns determine every coefficient in their signed sum. -/
theorem orientations_eq_one {ι κ : Type*} [Fintype ι] (v : ι → κ → ℝ)
    (hv : LinearIndependent ℝ v) (s : ι → ℝ)
    (h : ∀ k, ∑ i, s i * v i k = ∑ i, v i k) : ∀ i, s i = 1 := by
  apply Fintype.linearIndependent_iffₛ.mp hv s (fun _ => 1)
  ext k
  simpa [Finset.sum_apply] using h k

/-- Reduction of a nonzero integer determinant in a residue ring proves real nonsingularity.
This direction works even for composite moduli. -/
theorem real_det_ne_zero_of_modular_minor {n : ℕ} (A : Matrix (Fin n) (Fin n) ℤ)
    (p : ℕ) (h : (A.det : ZMod p) ≠ 0) : (A.map (Int.castRingHom ℝ)).det ≠ 0 := by
  have hi : A.det ≠ 0 := fun hz => h (by simp [hz])
  change (A.map fun x => (x : ℝ)).det ≠ 0
  rw [← Int.cast_det]
  exact_mod_cast hi

/-- The integer minor can be any common denominator clearing of selected real probe rows.
A nonzero minor modulo `p` then certifies every orientation coefficient directly. -/
theorem orientations_of_cleared_minor {n : ℕ} {κ : Type*}
    (v : Fin n → κ → ℝ) (probe : Fin n → κ) (A : Matrix (Fin n) (Fin n) ℤ)
    (den : ℝ) (hentry : ∀ r j, (A r j : ℝ) = den * v j (probe r))
    (p : ℕ) (hmod : (A.det : ZMod p) ≠ 0) (s : Fin n → ℝ)
    (h : ∀ k, ∑ j, s j * v j k = ∑ j, v j k) : ∀ j, s j = 1 := by
  let B := A.map (Int.castRingHom ℝ)
  have hi : LinearIndependent ℝ B.col :=
    Matrix.linearIndependent_cols_iff_isUnit.mpr ((Matrix.isUnit_iff_isUnit_det B).mpr
      (isUnit_iff_ne_zero.mpr (real_det_ne_zero_of_modular_minor A p hmod)))
  apply orientations_eq_one B.col hi s
  intro r
  change ∑ j, s j * (A r j : ℝ) = ∑ j, (A r j : ℝ)
  simp_rw [hentry, mul_left_comm (s _) den]
  simpa only [Finset.mul_sum] using congrArg (den * ·) (h (probe r))

end NativeGateRigidity

/-! ## Section 5: Raw Neurons, Occupied Gate Classes, and Reciprocal Factor Gauge -/

section RawGateRigidity

noncomputable section

variable {E C I J K : Type*} [AddCommGroup E] [Module ℝ E]
variable [Fintype C] [Fintype I] [Fintype J]

/-- A class is an exact gate row modulo sign. Positive rescalings retain their magnitude. -/
abbrev Tag (C : Type*) := Option (C × Bool)

def signedGate (g : C → Module.Dual ℝ E) : Tag C → Module.Dual ℝ E
  | none => 0
  | some (i, true) => g i
  | some (i, false) => -g i

/-- Coordinate observable of an ungrouped roster. For a native neuron the atom
is the output coefficient times the up-row linear form. -/
def rawWrite (gate : I → Module.Dual ℝ E) (atom : I → K → Module.Dual ℝ E)
    (x : E) (o : K) : ℝ := ∑ j, atom j o x * silu (gate j x)

def signedAtom (tag : I → Tag C) (atom : I → K → Module.Dual ℝ E)
    (c : C) (b : Bool) (o : K) : Module.Dual ℝ E := by
  classical
  exact ∑ j, if tag j = some (c, b) then atom j o else 0

def unsignedAtom (tag : I → Tag C) (atom : I → K → Module.Dual ℝ E)
    (c : C) (o : K) : Module.Dual ℝ E := by
  classical
  exact ∑ j, if (tag j).map Prod.fst = some c then atom j o else 0

omit [Fintype C] in
private theorem sum_signedAtom (tag : I → Tag C) (atom : I → K → Module.Dual ℝ E) (c : C) (o : K) :
    signedAtom tag atom c true o + signedAtom tag atom c false o = unsignedAtom tag atom c o := by
  classical
  rw [signedAtom, signedAtom, unsignedAtom, ← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl
  intro j _
  cases h : tag j with
  | none => simp
  | some p =>
    obtain ⟨a, b⟩ := p
    cases b <;> by_cases ha : a = c <;> simp [ha]

/-- Regroup the actual neuron sum. Arbitrary signed multiplicities are allowed. -/
theorem rawWrite_eq_signedWrite (g : C → Module.Dual ℝ E) (gate : I → Module.Dual ℝ E)
    (tag : I → Tag C) (hgate : ∀ j, gate j = signedGate g (tag j))
    (atom : I → K → Module.Dual ℝ E) (x : E) (o : K) :
    rawWrite gate atom x o = signedWrite g (fun c => signedAtom tag atom c true o)
      (fun c => signedAtom tag atom c false o) x := by
  classical
  simp only [rawWrite, signedWrite, signedAtom, LinearMap.sum_apply, Finset.sum_mul,
    ← Finset.sum_add_distrib]
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro j _
  rw [hgate]
  cases h : tag j with
  | none => simp [signedGate, silu]
  | some p =>
    obtain ⟨a, b⟩ := p
    cases b <;> simp [signedGate, apply_ite, ite_apply, ite_mul]

/-- Functional equality forces the same aggregate in every unsigned class and output. -/
theorem unsignedAtom_eq_of_rawWrite_eq
    (g : C → Module.Dual ℝ E) (hg : ∀ c, g c ≠ 0)
    (hd : ∀ i j, i ≠ j → g i ≠ g j ∧ g i ≠ -g j)
    (u : I → Module.Dual ℝ E) (v : J → Module.Dual ℝ E)
    (t : I → Tag C) (s : J → Tag C)
    (hu : ∀ i, u i = signedGate g (t i)) (hv : ∀ j, v j = signedGate g (s j))
    (A : I → K → Module.Dual ℝ E) (B : J → K → Module.Dual ℝ E)
    (he : ∀ x o, rawWrite u A x o = rawWrite v B x o) :
    ∀ c o, unsignedAtom t A c o = unsignedAtom s B c o := by
  intro c o
  have hobs (x : E) := (rawWrite_eq_signedWrite g u t hu A x o).symm.trans
    ((he x o).trans (rawWrite_eq_signedWrite g v s hv B x o))
  simpa only [sum_signedAtom] using ((signedWrite_eq_iff g _ _ _ _ hg hd).mp hobs).1 c

omit [Fintype C] in
private theorem exists_matching (s : J → Tag C) (B : J → K → Module.Dual ℝ E)
    {c : C} (hne : ∃ o, unsignedAtom s B c o ≠ 0) :
    ∃ j, (s j).map Prod.fst = some c := by
  classical
  by_contra! h
  obtain ⟨o, ho⟩ := hne
  exact ho (by simp [unsignedAtom, h])

/-- Any list of distinct occupied classes injects into the competing neurons.
Both raw representations may have repeated, canceled, zero, or extra classes. -/
theorem occupied_embedding_of_rawWrite_eq {L : Type*} [Fintype L]
    (g : C → Module.Dual ℝ E) (hg : ∀ c, g c ≠ 0)
    (hd : ∀ i j, i ≠ j → g i ≠ g j ∧ g i ≠ -g j)
    (u : I → Module.Dual ℝ E) (v : J → Module.Dual ℝ E)
    (t : I → Tag C) (s : J → Tag C)
    (hu : ∀ i, u i = signedGate g (t i)) (hv : ∀ j, v j = signedGate g (s j))
    (A : I → K → Module.Dual ℝ E) (B : J → K → Module.Dual ℝ E)
    (he : ∀ x o, rawWrite u A x o = rawWrite v B x o)
    (r : L ↪ C) (hn : ∀ i, ∃ o, unsignedAtom t A (r i) o ≠ 0) :
    (∃ p : L ↪ J, ∀ i, (s (p i)).map Prod.fst = some (r i)) ∧
      Fintype.card L ≤ Fintype.card J := by
  classical
  have hag := unsignedAtom_eq_of_rawWrite_eq g hg hd u v t s hu hv A B he
  have hmatch (i : L) : ∃ j, (s j).map Prod.fst = some (r i) := by
    apply exists_matching s B
    simpa only [← hag] using hn i
  choose p hp using hmatch
  have hi : Function.Injective p := by
    intro i j hj
    apply r.injective
    exact Option.some.inj ((hp i).symm.trans ((congrArg (fun z => (s z).map Prod.fst) hj).trans (hp j)))
  exact ⟨⟨⟨p, hi⟩, hp⟩, Fintype.card_le_of_injective p hi⟩

/-- The even part of a raw write is its full signed quadratic moment. -/
theorem rawWrite_add_neg (u : I → Module.Dual ℝ E) (A : I → K → Module.Dual ℝ E) (x : E) (o : K) :
    rawWrite u A x o + rawWrite u A (-x) o = ∑ i, A i o x * u i x := by
  simp only [rawWrite, map_neg, ← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl
  intro i _
  linear_combination (A i o x) * silu_sub_neg (u i x)

omit [Fintype C] in
private theorem unsigned_of_equiv (r : I ↪ C) (e : I ≃ J) (s : J → Tag C)
    (ht : ∀ i, (s (e i)).map Prod.fst = some (r i))
    (B : J → K → Module.Dual ℝ E) (i : I) (o : K) :
    unsignedAtom s B (r i) o = B (e i) o := by
  classical
  unfold unsignedAtom
  rw [← e.sum_comp]
  simp [ht, r.injective.eq_iff]

omit [Fintype C] in
private theorem signedGate_alternative (g : C → Module.Dual ℝ E) {a b : Tag C} {c : C}
    (ha : a.map Prod.fst = some c) (hb : b.map Prod.fst = some c) :
    signedGate g a = signedGate g b ∨ signedGate g a = -signedGate g b := by
  cases a with
  | none => simp at ha
  | some p =>
    obtain ⟨i, bi⟩ := p
    cases b with
    | none => simp at hb
    | some q =>
      obtain ⟨j, bj⟩ := q
      simp only [Option.map_some, Option.some.injEq] at ha hb
      subst i
      subst j
      cases bi <;> cases bj <;> simp [signedGate]

/-- A reference with distinct nonzero unsigned classes and one nonzero atom in
each class attains minimum width. At that width the unsigned class correspondence
is a permutation and identifies the complete atoms in every output coordinate. -/
theorem singleton_matching_of_rawWrite_eq
    (g : C → Module.Dual ℝ E) (hg : ∀ c, g c ≠ 0)
    (hd : ∀ i j, i ≠ j → g i ≠ g j ∧ g i ≠ -g j)
    (u : I → Module.Dual ℝ E) (v : J → Module.Dual ℝ E)
    (t : I → Tag C) (s : J → Tag C)
    (hu : ∀ i, u i = signedGate g (t i)) (hv : ∀ j, v j = signedGate g (s j))
    (A : I → K → Module.Dual ℝ E) (B : J → K → Module.Dual ℝ E)
    (he : ∀ x o, rawWrite u A x o = rawWrite v B x o)
    (r : I ↪ C) (ht : ∀ i, (t i).map Prod.fst = some (r i))
    (hn : ∀ i, ∃ o, A i o ≠ 0) :
    Fintype.card I ≤ Fintype.card J ∧ (Fintype.card I = Fintype.card J →
      ∃ e : I ≃ J, ∀ i, (s (e i)).map Prod.fst = some (r i) ∧
        (v (e i) = u i ∨ v (e i) = -u i) ∧ B (e i) = A i) := by
  classical
  have ref (i : I) (o : K) : unsignedAtom t A (r i) o = A i o :=
    unsigned_of_equiv r (Equiv.refl I) t ht A i o
  have hag := unsignedAtom_eq_of_rawWrite_eq g hg hd u v t s hu hv A B he
  obtain ⟨⟨p, hp⟩, hsize⟩ := occupied_embedding_of_rawWrite_eq g hg hd u v t s hu hv A B he r
    (fun i => by simpa only [ref] using hn i)
  refine ⟨hsize, fun hc => ?_⟩
  let e := Equiv.ofBijective p ((Fintype.bijective_iff_injective_and_card p).mpr ⟨p.injective, hc⟩)
  have hs (i : I) : (s (e i)).map Prod.fst = some (r i) := hp i
  refine ⟨e, fun i => ⟨hs i, ?_, funext fun o => ?_⟩⟩
  · rw [hu, hv]
    exact signedGate_alternative g (hs i) (ht i)
  · exact (unsigned_of_equiv r e s hs B i o).symm.trans ((hag (r i) o).symm.trans (ref i o))

/-- A nonsingular cleared minor of the physical quadratic evaluations fixes every
gate orientation in an equivalent minimum-width raw list, alongside every atom. -/
theorem raw_orientation_of_cleared_minor {n : ℕ}
    (g : C → Module.Dual ℝ E) (hg : ∀ c, g c ≠ 0)
    (hd : ∀ i j, i ≠ j → g i ≠ g j ∧ g i ≠ -g j)
    (u : Fin n → Module.Dual ℝ E) (v : J → Module.Dual ℝ E)
    (t : Fin n → Tag C) (s : J → Tag C)
    (hu : ∀ i, u i = signedGate g (t i)) (hv : ∀ j, v j = signedGate g (s j))
    (A : Fin n → K → Module.Dual ℝ E) (B : J → K → Module.Dual ℝ E)
    (he : ∀ x o, rawWrite u A x o = rawWrite v B x o)
    (r : Fin n ↪ C) (ht : ∀ i, (t i).map Prod.fst = some (r i)) (hn : ∀ i, ∃ o, A i o ≠ 0)
    (probe : Fin n → E × K) (M : Matrix (Fin n) (Fin n) ℤ) (den : ℝ)
    (hentry : ∀ l i, (M l i : ℝ) = den * (A i (probe l).2 (probe l).1 * u i (probe l).1))
    (p : ℕ) (hm : (M.det : ZMod p) ≠ 0) (hc : n = Fintype.card J) :
    ∃ e : Fin n ≃ J, ∀ i, v (e i) = u i ∧ B (e i) = A i := by
  classical
  obtain ⟨e, h⟩ := (singleton_matching_of_rawWrite_eq g hg hd u v t s hu hv A B he r ht hn).2
    (by simpa using hc)
  let sign (i : Fin n) : ℝ := if v (e i) = u i then 1 else -1
  have hsign (i : Fin n) (x : E) : v (e i) x = sign i * u i x := by
    by_cases hi : v (e i) = u i
    · simp [sign, hi]
    · have hneg := (h i).2.1.resolve_left hi
      simp only [sign, if_neg hi, hneg, LinearMap.neg_apply, neg_one_mul]
  let col (i : Fin n) (k : E × K) := A i k.2 k.1 * u i k.1
  have horient := orientations_of_cleared_minor col probe M den hentry p hm sign (fun k => by
    have mom : (∑ j, B j k.2 k.1 * v j k.1) = ∑ i, A i k.2 k.1 * u i k.1 := by
      simp only [← rawWrite_add_neg, he]
    rw [← e.sum_comp] at mom
    simpa only [col, (h _).2.2, hsign, mul_left_comm (sign _) _ _] using mom)
  refine ⟨e, fun i => ⟨?_, (h i).2.2⟩⟩
  ext x
  rw [hsign, horient, one_mul]

/-- Any two raw rosters admit a common signed labeling. The finite classes are the
actual unordered gate pairs, including both signs in each pair and omitting zero. -/
theorem exists_common_signed_roster (u : I → Module.Dual ℝ E) (v : J → Module.Dual ℝ E) :
    ∃ (classes : Finset (Finset (Module.Dual ℝ E))) (g : classes → Module.Dual ℝ E)
      (t : I → Tag classes) (s : J → Tag classes),
      (∀ c, g c ≠ 0) ∧ (∀ i j, i ≠ j → g i ≠ g j ∧ g i ≠ -g j) ∧
      (∀ i, u i = signedGate g (t i)) ∧ (∀ j, v j = signedGate g (s j)) := by
  classical
  let rows := Finset.univ.image u ∪ Finset.univ.image v
  let pair (f : Module.Dual ℝ E) : Finset (Module.Dual ℝ E) := {f, -f}
  let classes := (rows.erase 0).image pair
  have witness (c : classes) : ∃ f ∈ rows.erase 0, pair f = c.val := Finset.mem_image.mp c.property
  choose g hmem hpair using witness
  have hneg (f : Module.Dual ℝ E) : pair (-f) = pair f := by simp [pair, Finset.pair_comm]
  have hd (i j : classes) (hij : i ≠ j) : g i ≠ g j ∧ g i ≠ -g j := by
    constructor
    · intro h
      exact hij (Subtype.ext ((hpair i).symm.trans ((congrArg pair h).trans (hpair j))))
    · intro h
      exact hij (Subtype.ext ((hpair i).symm.trans ((congrArg pair h).trans ((hneg _).trans (hpair j)))))
  have label (f : Module.Dual ℝ E) (hf : f ∈ rows) :
      ∃ a : Tag classes, f = signedGate g a := by
    by_cases h0 : f = 0
    · exact ⟨none, h0⟩
    · let c : classes := ⟨pair f, Finset.mem_image.mpr ⟨f, Finset.mem_erase.mpr ⟨h0, hf⟩, rfl⟩⟩
      have he : pair (g c) = pair f := hpair c
      have h : g c ∈ pair f := he ▸ (show g c ∈ pair (g c) by simp [pair])
      rcases Finset.mem_insert.mp h with hp | hn
      · exact ⟨some (c, true), hp.symm⟩
      · have hh : g c = -f := Finset.mem_singleton.mp hn
        exact ⟨some (c, false), by change f = -g c; rw [hh, neg_neg]⟩
  choose t ht using fun i => label (u i) (Finset.mem_union_left _ (Finset.mem_image_of_mem u (Finset.mem_univ i)))
  choose s hs using fun j => label (v j) (Finset.mem_union_right _ (Finset.mem_image_of_mem v (Finset.mem_univ j)))
  exact ⟨classes, g, t, s, fun c => (Finset.mem_erase.mp (hmem c)).1, hd, ht, hs⟩

omit [Fintype C] [Fintype I] in
private theorem reference_classes (g : C → Module.Dual ℝ E) (u : I → Module.Dual ℝ E)
    (t : I → Tag C) (hu : ∀ i, u i = signedGate g (t i)) (hn : ∀ i, u i ≠ 0)
    (hd : ∀ i j, i ≠ j → u i ≠ u j ∧ u i ≠ -u j) :
    ∃ r : I ↪ C, ∀ i, (t i).map Prod.fst = some (r i) := by
  classical
  have htag (i : I) : ∃ c, (t i).map Prod.fst = some c := by
    cases ht : t i with
    | none => exact False.elim (hn i ((hu i).trans (by rw [ht]; rfl)))
    | some p => exact ⟨p.1, rfl⟩
  choose r hr using htag
  refine ⟨⟨r, ?_⟩, hr⟩
  intro i j he
  by_contra hij
  have := signedGate_alternative g (hr i) ((hr j).trans (congrArg some he.symm))
  rw [← hu, ← hu] at this
  exact this.elim (hd i j hij).1 (hd i j hij).2

/-- Scalar factorizations of the same nonzero full output atom differ by a single
nonzero reciprocal scale. A coordinate at which the down vector vanishes is allowed. -/
theorem rank_one_factor_gauge (d d' : K → ℝ) (l l' : Module.Dual ℝ E)
    (hn : ∃ o, d o • l ≠ 0) (ha : ∀ o, d o • l = d' o • l') :
    ∃ c : ℝ, c ≠ 0 ∧ l' = c • l ∧ ∀ o, d' o = c⁻¹ * d o := by
  obtain ⟨k, hk⟩ := hn
  have hd : d k ≠ 0 := fun h => hk (by simp [h])
  have hd' : d' k ≠ 0 := fun h => hk ((ha k).trans (by simp [h]))
  have hl : l ≠ 0 := fun h => hk (by simp [h])
  have exists_x : ∃ x, l x ≠ 0 := by
    by_contra! h
    exact hl (LinearMap.ext h)
  obtain ⟨x, hx⟩ := exists_x
  let c := (d' k)⁻¹ * d k
  have hc : c ≠ 0 := mul_ne_zero (inv_ne_zero hd') hd
  have hrow : l' = c • l := by
    rw [show c = (d' k)⁻¹ * d k from rfl, ← smul_smul, ha k, inv_smul_smul₀ hd']
  refine ⟨c, hc, hrow, fun o => ?_⟩
  have h := LinearMap.congr_fun (ha o) x
  rw [hrow] at h
  simp only [LinearMap.smul_apply, smul_eq_mul] at h
  rw [← mul_assoc] at h
  have hdscale := mul_right_cancel₀ hx h
  rw [hdscale, mul_left_comm, inv_mul_cancel₀ hc, mul_one]

/-- A test on the raw gate, up and down arrays themselves. In every equivalent
roster the hidden width is at least `n`. At width `n` its gates are permuted copies
and its up/down factors are unique up to reciprocal per-neuron scaling. -/
theorem raw_parameters_of_cleared_minor {n : ℕ}
    (u : Fin n → Module.Dual ℝ E) (v : J → Module.Dual ℝ E)
    (a : Fin n → Module.Dual ℝ E) (b : J → Module.Dual ℝ E) (d : Fin n → K → ℝ) (f : J → K → ℝ)
    (hu : ∀ i, u i ≠ 0) (hd : ∀ i j, i ≠ j → u i ≠ u j ∧ u i ≠ -u j)
    (hn : ∀ i, ∃ o, d i o • a i ≠ 0)
    (he : ∀ x o, rawWrite u (fun i k => d i k • a i) x o = rawWrite v (fun j k => f j k • b j) x o)
    (probe : Fin n → E × K) (M : Matrix (Fin n) (Fin n) ℤ) (den : ℝ)
    (hentry : ∀ l i, (M l i : ℝ) = den * (d i (probe l).2 * a i (probe l).1 * u i (probe l).1))
    (p : ℕ) (hm : (M.det : ZMod p) ≠ 0) :
    n ≤ Fintype.card J ∧ (n = Fintype.card J → ∃ e : Fin n ≃ J, ∀ i,
      v (e i) = u i ∧ ∃ c : ℝ, c ≠ 0 ∧ b (e i) = c • a i ∧ ∀ o, f (e i) o = c⁻¹ * d i o) := by
  classical
  obtain ⟨classes, g, t, s, hg, hgd, hut, hvs⟩ := exists_common_signed_roster u v
  obtain ⟨r, hrt⟩ := reference_classes g u t hut hu hd
  let A (i : Fin n) (o : K) := d i o • a i
  let B (j : J) (o : K) := f j o • b j
  have hmatch := singleton_matching_of_rawWrite_eq g hg hgd u v t s hut hvs A B he r hrt hn
  refine ⟨by simpa using hmatch.1, fun hc => ?_⟩
  obtain ⟨e, hem⟩ := raw_orientation_of_cleared_minor g hg hgd u v t s hut hvs A B he r hrt hn
    probe M den hentry p hm hc
  refine ⟨e, fun i => ⟨(hem i).1, ?_⟩⟩
  exact rank_one_factor_gauge (d i) (f (e i)) (a i) (b (e i)) (hn i)
    (fun o => congrFun (hem i).2.symm o)

end
end RawGateRigidity

/-! ## Section 6: Identifying a Native SwiGLU Write at the Pre-RMSNorm Residual Interface -/

section PreNormWeightEquivalence

open Filter

variable {E ι ν : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
variable [Fintype ι] [Fintype ν]

/-- The inverse RMS scaling is finite everywhere strictly inside the normalization ball. -/
theorem normVec_range_eq_ball {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps) :
    Set.range (normVec (E := E) D eps) = Metric.ball 0 (Real.sqrt D) := by
  ext y
  rw [Metric.mem_ball, dist_zero_right]
  constructor
  · rintro ⟨x, rfl⟩
    have hs := normScale_pos hD heps x
    have heq := normScale_sq hD heps.le x
    have hsq := Real.sq_sqrt hD.le
    have hprod : D * (normScale D eps x) ^ 2 = D * eps + ‖x‖ ^ 2 := by
      rw [heq]
      field_simp
    have hroot : 0 < Real.sqrt D := Real.sqrt_pos.mpr hD
    rw [normVec, norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr hs), ← div_eq_inv_mul]
    apply (div_lt_iff₀ hs).2
    nlinarith [show 0 ≤ ‖x‖ by positivity,
      show 0 ≤ Real.sqrt D * normScale D eps x by positivity,
      show ‖x‖ ^ 2 < (Real.sqrt D * normScale D eps x) ^ 2 by
        rw [mul_pow, hsq, hprod]; linarith [mul_pos hD heps]]
  · intro hy
    have hgap : 0 < 1 - ‖y‖ ^ 2 / D := by
      have hsq := Real.sq_sqrt hD.le
      have hlt := sq_lt_sq' (by linarith [norm_nonneg y, Real.sqrt_pos.mpr hD]) hy
      exact sub_pos.mpr ((div_lt_one hD).2 (by linarith))
    let r := Real.sqrt (eps / (1 - ‖y‖ ^ 2 / D))
    have hr : 0 < r := Real.sqrt_pos.mpr (div_pos heps hgap)
    have hr2 : r ^ 2 * (1 - ‖y‖ ^ 2 / D) = eps :=
      (eq_div_iff hgap.ne').mp (Real.sq_sqrt (div_pos heps hgap).le)
    have hs : normScale D eps (r • y) = r := by
      have h := normScale_sq hD heps.le (r • y)
      rw [norm_smul, Real.norm_eq_abs, abs_of_pos hr, mul_pow] at h
      nlinarith [normScale_pos hD heps (r • y),
        show r ^ 2 * ‖y‖ ^ 2 / D = r ^ 2 * (‖y‖ ^ 2 / D) by ring]
    exact ⟨r • y, by simp [normVec, hs, smul_smul, hr.ne']⟩

private theorem analytic_ray (g u : ι → E →ₗ[ℝ] ℝ) (y : E) :
    AnalyticOnNhd ℝ (fun t : ℝ => ∑ i, u i (t • y) * silu (g i (t • y))) Set.univ := by
  intro t _
  apply Finset.analyticAt_fun_sum
  intro i _
  simp only [map_smul, smul_eq_mul, silu]
  apply AnalyticAt.mul
  · fun_prop
  apply AnalyticAt.div
  · fun_prop
  · fun_prop
  · positivity

/-- Arbitrary residual inputs identify a whole `SiLU` write exactly on the image of the
fixed normalization gain. The two neuron rosters may have different widths. -/
theorem prenorm_range_sensitive (g u : ι → E →ₗ[ℝ] ℝ) (g' u' : ν → E →ₗ[ℝ] ℝ)
    (Γ : E →ₗ[ℝ] E) (D eps : ℝ) (hD : 0 < D) (heps : 0 < eps) :
    (∀ x : E, ∑ i, u i (Γ (normVec D eps x)) * silu (g i (Γ (normVec D eps x))) =
      ∑ j, u' j (Γ (normVec D eps x)) * silu (g' j (Γ (normVec D eps x)))) ↔
    (∀ y ∈ LinearMap.range Γ, ∑ i, u i y * silu (g i y) = ∑ j, u' j y * silu (g' j y)) := by
  constructor
  · intro h y hy
    obtain ⟨v, rfl⟩ := hy
    have hsmall : ∀ᶠ t : ℝ in 𝓝 0, t • v ∈ Metric.ball (0 : E) (Real.sqrt D) := by
      apply (by fun_prop : Continuous (fun t : ℝ => t • v)).continuousAt.preimage_mem_nhds
      simpa using Metric.ball_mem_nhds (0 : E) (Real.sqrt_pos.mpr hD)
    have hagree : (fun t : ℝ => ∑ i, u i (t • Γ v) * silu (g i (t • Γ v))) =ᶠ[𝓝 0]
        (fun t : ℝ => ∑ j, u' j (t • Γ v) * silu (g' j (t • Γ v))) := by
      filter_upwards [hsmall] with t ht
      rw [← normVec_range_eq_ball hD heps] at ht
      obtain ⟨x, hx⟩ := ht
      simpa only [hx, map_smul] using h x
    have hid := (analytic_ray g u (Γ v)).eq_of_eventuallyEq (analytic_ray g' u' (Γ v)) hagree
    simpa using congrFun hid 1
  · exact fun h x => h _ ⟨normVec D eps x, rfl⟩

/-- An invertible fixed gain preserves identification of the write on its entire domain. -/
theorem prenorm_probe_completeness (g u : ι → E →ₗ[ℝ] ℝ) (g' u' : ν → E →ₗ[ℝ] ℝ)
    (Γ : E ≃ₗ[ℝ] E) (D eps : ℝ) (hD : 0 < D) (heps : 0 < eps) :
    (∀ x : E, ∑ i, u i (Γ (normVec D eps x)) * silu (g i (Γ (normVec D eps x))) =
      ∑ j, u' j (Γ (normVec D eps x)) * silu (g' j (Γ (normVec D eps x)))) ↔
    (∀ y, ∑ i, u i y * silu (g i y) = ∑ j, u' j y * silu (g' j y)) := by
  simpa using prenorm_range_sensitive g u g' u' Γ.toLinearMap D eps hD heps

/-- A fixed additive residual read cancels pointwise, including when the gain is singular. -/
theorem prenorm_residual_read_iff (skip : E → ℝ) (g u : ι → E →ₗ[ℝ] ℝ)
    (g' u' : ν → E →ₗ[ℝ] ℝ) (Γ : E →ₗ[ℝ] E) (D eps : ℝ) (hD : 0 < D) (heps : 0 < eps) :
    (∀ x : E, skip x + ∑ i, u i (Γ (normVec D eps x)) * silu (g i (Γ (normVec D eps x))) =
      skip x + ∑ j, u' j (Γ (normVec D eps x)) * silu (g' j (Γ (normVec D eps x)))) ↔
    (∀ y ∈ LinearMap.range Γ, ∑ i, u i y * silu (g i y) = ∑ j, u' j y * silu (g' j y)) := by
  simpa only [add_right_inj] using prenorm_range_sensitive g u g' u' Γ D eps hD heps

end PreNormWeightEquivalence

/-! ## Section 7: Weight-Certified Khatri–Rao Exterior-Shell Bi-Lipschitz Injectivity -/

section WeightCertifiedShellInjectivity

private theorem vecL2_ofLp_eq_norm {n : ℕ} (a : EuclideanSpace ℝ (Fin n)) :
    vecL2 a.ofLp = ‖a‖ := by
  rw [EuclideanSpace.norm_eq]
  unfold vecL2
  congr 1
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [Real.norm_eq_abs, sq_abs]

section ShellBallLip

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- Exterior-shell pre-norm bi-Lipschitz law with the sublayer Lipschitz only on the closed
`√D`-ball (the image of `normVec`): on `{x | R ≤ ‖x‖}`,
`(1 - M / √(ε + R² / D)) ‖x - y‖ ≤ ‖B x - B y‖ ≤ (1 + M / √(ε + R² / D)) ‖x - y‖`. -/
theorem prenormResBlock_shell_bilipschitz_of_ball_lip {D eps R M : ℝ} {h : E → E}
    (hD : 0 < D) (heps : 0 < eps) (hR : 0 ≤ R) (hM0 : 0 ≤ M)
    (hLip : ∀ a b : E, ‖a‖ ≤ Real.sqrt D → ‖b‖ ≤ Real.sqrt D → ‖h a - h b‖ ≤ M * ‖a - b‖)
    {x y : E} (hx : R ≤ ‖x‖) (hy : R ≤ ‖y‖) :
    (1 - M / Real.sqrt (eps + R ^ 2 / D)) * ‖x - y‖ ≤
        ‖prenormResBlock D eps h x - prenormResBlock D eps h y‖ ∧
      ‖prenormResBlock D eps h x - prenormResBlock D eps h y‖ ≤
        (1 + M / Real.sqrt (eps + R ^ 2 / D)) * ‖x - y‖ := by
  have hrad : 0 < eps + R ^ 2 / D := by positivity
  have hsqrt_pos : 0 < Real.sqrt (eps + R ^ 2 / D) := Real.sqrt_pos.mpr hrad
  have hmin : Real.sqrt (eps + R ^ 2 / D) ≤ min (normScale D eps x) (normScale D eps y) := by
    apply le_min
    · unfold normScale
      exact Real.sqrt_le_sqrt (add_le_add_right
        (div_le_div_of_nonneg_right (pow_le_pow_left₀ hR hx 2) hD.le) eps)
    · unfold normScale
      exact Real.sqrt_le_sqrt (add_le_add_right
        (div_le_div_of_nonneg_right (pow_le_pow_left₀ hR hy 2) hD.le) eps)
  have hnv : ‖normVec D eps x - normVec D eps y‖ ≤ ‖x - y‖ / Real.sqrt (eps + R ^ 2 / D) :=
    le_trans (normVec_two_point_lipschitz hD heps x y)
      (div_le_div_of_nonneg_left (norm_nonneg _) hsqrt_pos hmin)
  have hbr : ‖h (normVec D eps x) - h (normVec D eps y)‖ ≤
      (M / Real.sqrt (eps + R ^ 2 / D)) * ‖x - y‖ := by
    calc ‖h (normVec D eps x) - h (normVec D eps y)‖
        ≤ M * ‖normVec D eps x - normVec D eps y‖ :=
          hLip _ _ (norm_normVec_le_sqrt hD heps x) (norm_normVec_le_sqrt hD heps y)
      _ ≤ M * (‖x - y‖ / Real.sqrt (eps + R ^ 2 / D)) := mul_le_mul_of_nonneg_left hnv hM0
      _ = (M / Real.sqrt (eps + R ^ 2 / D)) * ‖x - y‖ := by ring
  have hdiff : prenormResBlock D eps h x - prenormResBlock D eps h y =
      (x - y) + (h (normVec D eps x) - h (normVec D eps y)) := by
    unfold prenormResBlock resBlock
    abel
  rw [hdiff]
  constructor
  · have htri : ‖x - y‖ - ‖h (normVec D eps x) - h (normVec D eps y)‖ ≤
        ‖(x - y) + (h (normVec D eps x) - h (normVec D eps y))‖ := by
      have h' := norm_sub_norm_le (x - y) (-(h (normVec D eps x) - h (normVec D eps y)))
      rw [sub_neg_eq_add, norm_neg] at h'
      exact h'
    linarith
  · have htri : ‖(x - y) + (h (normVec D eps x) - h (normVec D eps y))‖ ≤
        ‖x - y‖ + ‖h (normVec D eps x) - h (normVec D eps y)‖ := norm_add_le _ _
    linarith

/-- Exterior-shell injectivity with the sublayer Lipschitz only on the closed `√D`-ball. -/
theorem prenormResBlock_shell_injOn_of_ball_lip {D eps R M : ℝ} {h : E → E}
    (hD : 0 < D) (heps : 0 < eps) (hR : 0 ≤ R) (hM0 : 0 ≤ M)
    (hM : M < Real.sqrt (eps + R ^ 2 / D))
    (hLip : ∀ a b : E, ‖a‖ ≤ Real.sqrt D → ‖b‖ ≤ Real.sqrt D → ‖h a - h b‖ ≤ M * ‖a - b‖) :
    Set.InjOn (prenormResBlock D eps h) {x : E | R ≤ ‖x‖} := by
  intro x hx y hy heq
  have hlo := (prenormResBlock_shell_bilipschitz_of_ball_lip hD heps hR hM0 hLip hx hy).1
  rw [heq, sub_self, norm_zero] at hlo
  have hsqrt_pos : 0 < Real.sqrt (eps + R ^ 2 / D) := Real.sqrt_pos.mpr (by positivity)
  have hpos : 0 < 1 - M / Real.sqrt (eps + R ^ 2 / D) :=
    sub_pos.mpr ((div_lt_one hsqrt_pos).mpr hM)
  have hnorm0 : ‖x - y‖ ≤ 0 := nonpos_of_mul_nonpos_right hlo hpos
  exact sub_eq_zero.mp (norm_eq_zero.mp (le_antisymm hnorm0 (norm_nonneg _)))

end ShellBallLip

/-- The `SwiGLU` map `a ↦ Wd (silu (Wg a) ⊙ Wu a)` on `EuclideanSpace` is
`3 R √(λ_d λ_kr)`-Lipschitz on the closed `R`-ball. -/
private theorem swigluEuclid_ball_lipschitz {p n m : ℕ}
    (Wg Wu : Matrix (Fin p) (Fin n) ℝ) (Wd : Matrix (Fin m) (Fin p) ℝ)
    (lam_kr lam_d R : ℝ) (hlkr : 0 ≤ lam_kr) (hld : 0 ≤ lam_d) (hR : 0 ≤ R)
    (hkr_gram : ∀ z : Fin p → ℝ,
      (∑ i : Fin p, ∑ j : Fin p,
        z i * ((Wg * Wg.transpose) i j * (Wu * Wu.transpose) i j) * z j) ≤
        lam_kr * (∑ i : Fin p, (z i) ^ 2))
    (hd_op : ∀ v : Fin p → ℝ,
      (∑ k : Fin m, (∑ i : Fin p, Wd k i * v i) ^ 2) ≤ lam_d * (∑ i : Fin p, (v i) ^ 2))
    (a b : EuclideanSpace ℝ (Fin n)) (ha : ‖a‖ ≤ R) (hb : ‖b‖ ≤ R) :
    ‖(WithLp.toLp 2 (fun k => ∑ i : Fin p, Wd k i *
        (silu (∑ j : Fin n, Wg i j * a.ofLp j) * (∑ j : Fin n, Wu i j * a.ofLp j))) :
          EuclideanSpace ℝ (Fin m)) -
      WithLp.toLp 2 (fun k => ∑ i : Fin p, Wd k i *
        (silu (∑ j : Fin n, Wg i j * b.ofLp j) * (∑ j : Fin n, Wu i j * b.ofLp j)))‖ ≤
      3 * R * Real.sqrt (lam_d * lam_kr) * ‖a - b‖ := by
  have key := swiglu_khatriRao_jacobian_lipschitz_bound Wg Wu Wd lam_kr lam_d R hlkr hld hR
    hkr_gram hd_op b.ofLp a.ofLp (by rw [vecL2_ofLp_eq_norm]; exact hb)
    (by rw [vecL2_ofLp_eq_norm]; exact ha)
  rw [← vecL2_ofLp_eq_norm, ← vecL2_ofLp_eq_norm (a - b)]
  exact key

/-- Spectral Khatri–Rao exterior-shell injectivity certificate for a pre-RMSNorm `SwiGLU` block. -/
theorem swiglu_prenorm_shell_injective_of_khatriRao {p n : ℕ}
    (Wg Wu : Matrix (Fin p) (Fin n) ℝ) (Wd : Matrix (Fin n) (Fin p) ℝ)
    (lam_kr lam_d D eps R : ℝ) (hlkr : 0 ≤ lam_kr) (hld : 0 ≤ lam_d)
    (hD : 0 < D) (heps : 0 < eps) (hR : 0 ≤ R)
    (hkr_gram : ∀ z : Fin p → ℝ,
      (∑ i : Fin p, ∑ j : Fin p,
        z i * ((Wg * Wg.transpose) i j * (Wu * Wu.transpose) i j) * z j) ≤
        lam_kr * (∑ i : Fin p, (z i) ^ 2))
    (hd_op : ∀ v : Fin p → ℝ,
      (∑ k : Fin n, (∑ i : Fin p, Wd k i * v i) ^ 2) ≤ lam_d * (∑ i : Fin p, (v i) ^ 2))
    (hcert : 3 * Real.sqrt D * Real.sqrt (lam_d * lam_kr) < Real.sqrt (eps + R ^ 2 / D)) :
    let F : EuclideanSpace ℝ (Fin n) → EuclideanSpace ℝ (Fin n) := fun a =>
      WithLp.toLp 2 (fun k => ∑ i : Fin p, Wd k i *
        (silu (∑ j : Fin n, Wg i j * a.ofLp j) * (∑ j : Fin n, Wu i j * a.ofLp j)))
    Set.InjOn (prenormResBlock D eps F) {x : EuclideanSpace ℝ (Fin n) | R ≤ ‖x‖} := by
  intro F
  have hM0 : 0 ≤ 3 * Real.sqrt D * Real.sqrt (lam_d * lam_kr) :=
    mul_nonneg (mul_nonneg (by norm_num) (Real.sqrt_nonneg D)) (Real.sqrt_nonneg _)
  exact prenormResBlock_shell_injOn_of_ball_lip hD heps hR hM0 hcert
    (fun a b ha hb => swigluEuclid_ball_lipschitz Wg Wu Wd lam_kr lam_d (Real.sqrt D)
      hlkr hld (Real.sqrt_nonneg D) hkr_gram hd_op a b ha hb)

/-- On the exterior shell `{x | R ≤ ‖x‖}` the pre-RMSNorm `SwiGLU` block is bi-Lipschitz with
explicit weights-only constants `1 ∓ 3 √D √(λ_d λ_kr) / √(ε + R² / D)`. -/
theorem swiglu_prenorm_shell_bilipschitz_of_khatriRao {p n : ℕ}
    (Wg Wu : Matrix (Fin p) (Fin n) ℝ) (Wd : Matrix (Fin n) (Fin p) ℝ)
    (lam_kr lam_d D eps R : ℝ) (hlkr : 0 ≤ lam_kr) (hld : 0 ≤ lam_d)
    (hD : 0 < D) (heps : 0 < eps) (hR : 0 ≤ R)
    (hkr_gram : ∀ z : Fin p → ℝ,
      (∑ i : Fin p, ∑ j : Fin p,
        z i * ((Wg * Wg.transpose) i j * (Wu * Wu.transpose) i j) * z j) ≤
        lam_kr * (∑ i : Fin p, (z i) ^ 2))
    (hd_op : ∀ v : Fin p → ℝ,
      (∑ k : Fin n, (∑ i : Fin p, Wd k i * v i) ^ 2) ≤ lam_d * (∑ i : Fin p, (v i) ^ 2))
    (x y : EuclideanSpace ℝ (Fin n)) (hx : R ≤ ‖x‖) (hy : R ≤ ‖y‖) :
    let F : EuclideanSpace ℝ (Fin n) → EuclideanSpace ℝ (Fin n) := fun a =>
      WithLp.toLp 2 (fun k => ∑ i : Fin p, Wd k i *
        (silu (∑ j : Fin n, Wg i j * a.ofLp j) * (∑ j : Fin n, Wu i j * a.ofLp j)))
    (1 - 3 * Real.sqrt D * Real.sqrt (lam_d * lam_kr) / Real.sqrt (eps + R ^ 2 / D)) * ‖x - y‖ ≤
        ‖prenormResBlock D eps F x - prenormResBlock D eps F y‖ ∧
      ‖prenormResBlock D eps F x - prenormResBlock D eps F y‖ ≤
        (1 + 3 * Real.sqrt D * Real.sqrt (lam_d * lam_kr) / Real.sqrt (eps + R ^ 2 / D)) * ‖x - y‖ := by
  intro F
  have hM0 : 0 ≤ 3 * Real.sqrt D * Real.sqrt (lam_d * lam_kr) :=
    mul_nonneg (mul_nonneg (by norm_num) (Real.sqrt_nonneg D)) (Real.sqrt_nonneg _)
  exact prenormResBlock_shell_bilipschitz_of_ball_lip hD heps hR hM0
    (fun a b ha hb => swigluEuclid_ball_lipschitz Wg Wu Wd lam_kr lam_d (Real.sqrt D)
      hlkr hld (Real.sqrt_nonneg D) hkr_gram hd_op a b ha hb) hx hy

/-- Non-vacuity witness: `p = n = 1`, `Wg = Wu = Wd = (1)`, `λ_kr = λ_d = 1`, `D = ε = 1`, `R = 3`.
Here `3 √D √(λ_d λ_kr) = 3 < √10 = √(ε + R² / D)` holds while the global bound `3 < √ε = 1`
fails, demonstrating the exterior-shell certificate is strictly wider than the global one. -/
theorem swiglu_prenorm_shell_injective_nonvacuity :
    Set.InjOn (prenormResBlock (1 : ℝ) 1
        (fun a : EuclideanSpace ℝ (Fin 1) =>
          (WithLp.toLp 2 (fun k => ∑ i : Fin 1, (1 : Matrix (Fin 1) (Fin 1) ℝ) k i *
            (silu (∑ j : Fin 1, (1 : Matrix (Fin 1) (Fin 1) ℝ) i j * a.ofLp j) *
              (∑ j : Fin 1, (1 : Matrix (Fin 1) (Fin 1) ℝ) i j * a.ofLp j))) :
            EuclideanSpace ℝ (Fin 1))))
      {x : EuclideanSpace ℝ (Fin 1) | (3 : ℝ) ≤ ‖x‖} := by
  refine swiglu_prenorm_shell_injective_of_khatriRao (1 : Matrix (Fin 1) (Fin 1) ℝ) 1 1
    1 1 1 1 3 zero_le_one zero_le_one one_pos one_pos (by norm_num) ?_ ?_ ?_
  · intro z
    simp
    exact le_of_eq (by ring)
  · intro v
    simp
  · have h10 : (3 : ℝ) < Real.sqrt (1 + 3 ^ 2 / 1) := by
      rw [Real.lt_sqrt (by norm_num)]
      norm_num
    simpa using h10

end WeightCertifiedShellInjectivity

/-! ## Section 8: Observability of a Terminal RMS-Normalized Residual from Vocabulary Odds -/

section VocabularyOddsObservability

variable {E V : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [Fintype V] [Nonempty V]

/-- Terminal next-token probability vector after RMS normalization, gain `G`, and unembedding `U`. -/
noncomputable def terminalProb (U : V → E →ₗ[ℝ] ℝ) (G : E →ₗ[ℝ] E)
    (D eps : ℝ) (x : E) : V → ℝ :=
  rowSoftmax (fun _ : Unit => fun i : V => U i (G (normVec D eps x))) ()

/-- The logarithm of a token-to-reference odds ratio is exactly a stored row contrast. -/
theorem log_odds_eq_contrast (U : V → E →ₗ[ℝ] ℝ) (G : E →ₗ[ℝ] E)
    (D eps : ℝ) (x : E) (i ref : V) :
    Real.log (terminalProb U G D eps x i / terminalProb U G D eps x ref) =
      U i (G (normVec D eps x)) - U ref (G (normVec D eps x)) := by
  unfold terminalProb
  rw [Real.log_div (rowSoftmax_pos ..).ne' (rowSoftmax_pos ..).ne',
    log_rowSoftmax, log_rowSoftmax]
  ring

/-- Recover the real residual from a separating set of vocabulary odds ratios. -/
theorem odds_roster_eq_iff (U : V → E →ₗ[ℝ] ℝ) (ref : V) (roster : Finset V)
    (hU : ∀ a b : E, (∀ i ∈ roster, U i a - U ref a = U i b - U ref b) → a = b)
    (G : E ≃ₗ[ℝ] E) (D eps : ℝ) (hD : 0 < D) (heps : 0 < eps) (x y : E) :
    (∀ i ∈ roster, terminalProb U G D eps x i / terminalProb U G D eps x ref =
      terminalProb U G D eps y i / terminalProb U G D eps y ref) ↔ x = y := by
  constructor
  · intro h
    have he : normVec D eps x = normVec D eps y := by
      apply G.injective
      apply hU
      intro i hi
      have hlog := congrArg Real.log (h i hi)
      rw [log_odds_eq_contrast, log_odds_eq_contrast] at hlog
      exact hlog
    exact ((normVec_eq_iff_radial_source hD heps x _).mp he).2.trans
      ((normVec_eq_iff_radial_source hD heps y _).mp rfl).2.symm
  · rintro rfl i _
    rfl

/-- A separating vocabulary contrast map makes the full next-token law injective. -/
theorem terminalProb_injective (U : V → E →ₗ[ℝ] ℝ) (ref : V)
    (hU : Function.Injective (fun x : E => fun i => U i x - U ref x))
    (G : E ≃ₗ[ℝ] E) (D eps : ℝ) (hD : 0 < D) (heps : 0 < eps) :
    Function.Injective (terminalProb U (G : E →ₗ[ℝ] E) D eps) := by
  intro x y he
  apply (odds_roster_eq_iff U ref Finset.univ
    (fun a b h => hU (funext (fun i => h i (Finset.mem_univ _))))
    G D eps hD heps x y).mp
  intro i _
  rw [he]

end VocabularyOddsObservability

/-! ## Section 9: One-Token Residual Derivatives at Zero & Frozen Attention-MLP Stacks -/

section SingleTokenResidualJet

open Filter

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

omit [NormedAddCommGroup E] [InnerProductSpace ℝ E] in
/-- Without an attention sink, a one-token head returns its value for every query/key score. -/
theorem singleton_weighted_value [AddCommGroup E] [Module ℝ E] (s : Unit → ℝ) (v : Unit → E) :
    (∑ j, softmaxVec s j • v j) = v () := by
  simp [softmaxVec, (Real.exp_pos (s ())).ne']

private theorem normVec_zero (D eps : ℝ) : normVec (E := E) D eps 0 = 0 := by
  simp [normVec]

/-- The linearization of RMS normalization at the origin is scalar multiplication. -/
theorem normVec_strict_jet (D eps : ℝ) (hD : 0 < D) (he : 0 < eps) :
    HasStrictFDerivAt (normVec (E := E) D eps)
      ((Real.sqrt eps)⁻¹ • ContinuousLinearMap.id ℝ E) 0 := by
  let scale := fun x : E => (normScale D eps x)⁻¹
  have hscale : ContDiffAt ℝ 1 scale 0 := by
    apply ContDiffAt.inv _ (normScale_pos hD he (0 : E)).ne'
    apply ContDiffAt.sqrt _ (by simpa using he.ne')
    simp only [div_eq_mul_inv]
    exact contDiffAt_const.add ((contDiff_norm_sq ℝ (E := E)).contDiffAt.mul contDiffAt_const)
  have hs := (hscale.hasStrictFDerivAt one_ne_zero).smul (hasStrictFDerivAt_id (𝕜 := ℝ) (0 : E))
  change HasStrictFDerivAt (scale • (id : E → E)) _ 0
  simpa [scale, normScale] using hs

/-- Linear attention factors are ordered value first, grouped-query repeats next and output
projection last. Their composition is `A`. The residual Jacobian includes the identity. -/
theorem attention_strict_jet (A Γ : E →L[ℝ] E) (D eps : ℝ) (hD : 0 < D) (he : 0 < eps) :
    HasStrictFDerivAt (fun x => x + A (Γ (normVec D eps x)))
      (ContinuousLinearMap.id ℝ E + (Real.sqrt eps)⁻¹ • A.comp Γ) 0 := by
  have h := (A.comp Γ).hasStrictFDerivAt.comp 0 (normVec_strict_jet D eps hD he)
  simpa [ContinuousLinearMap.comp_smul, Pi.add_def] using
    (hasStrictFDerivAt_id (𝕜 := ℝ) (0 : E)).add h

theorem attention_fixes_zero (A Γ : E →L[ℝ] E) (D eps : ℝ) :
    (0 : E) + A (Γ (normVec D eps 0)) = 0 := by
  simp [normVec_zero]

section MLPJet

variable {ι : Type*} [Fintype ι]

private theorem bare_mlp_strict_jet (g u : ι → E →L[ℝ] ℝ) (d : ι → E) :
    HasStrictFDerivAt (𝕜 := ℝ) (fun y : E => ∑ j, (u j y * silu (g j y)) • d j) 0 0 := by
  have hsilu : ContDiffAt ℝ 1 silu 0 := by
    unfold silu
    fun_prop (disch := positivity)
  have hterm (j : ι) :
      HasStrictFDerivAt (𝕜 := ℝ) (fun y : E => (u j y * silu (g j y)) • d j) 0 0 := by
    have hs := hsilu.hasStrictFDerivAt one_ne_zero
    have hsg := (show HasStrictFDerivAt silu _ (g j 0) by simpa only [map_zero] using hs).comp
      0 (g j).hasStrictFDerivAt
    have h := ((u j).hasStrictFDerivAt.mul hsg).smul_const (d j)
    simpa [silu, Pi.mul_def] using h
  simpa using HasStrictFDerivAt.fun_sum (u := Finset.univ) (fun j _ => hterm j)

/-- The native bias-free pre-normalized `SwiGLU` residual has the identity strict derivative
at zero for every choice of its weights, gain and finite hidden width. -/
theorem mlp_strict_jet (g u : ι → E →L[ℝ] ℝ) (d : ι → E) (Γ : E →L[ℝ] E)
    (D eps : ℝ) (hD : 0 < D) (he : 0 < eps) :
    HasStrictFDerivAt (fun x : E => x + ∑ j, (u j (Γ (normVec D eps x)) *
      silu (g j (Γ (normVec D eps x)))) • d j) (ContinuousLinearMap.id ℝ E) 0 := by
  have hn := Γ.hasStrictFDerivAt.comp 0 (normVec_strict_jet D eps hD he)
  have hw := bare_mlp_strict_jet g u d
  have hz : Γ (normVec D eps 0) = 0 := by simp [normVec_zero]
  rw [← hz] at hw
  have h := (hasStrictFDerivAt_id (𝕜 := ℝ) (0 : E)).add (hw.comp 0 hn)
  simpa [Pi.add_def] using h

theorem mlp_fixes_zero (g u : ι → E →L[ℝ] ℝ) (d : ι → E) (Γ : E →L[ℝ] E) (D eps : ℝ) :
    (0 : E) + ∑ j, (u j (Γ (normVec D eps 0)) * silu (g j (Γ (normVec D eps 0)))) • d j = 0 := by
  simp [normVec_zero]

/-- The MLP reads the post-attention residual, using its own stored normalization gain. -/
noncomputable def oneTokenBlock (A Γa Γm : E →L[ℝ] E) (g u : ι → E →L[ℝ] ℝ)
    (d : ι → E) (D eps : ℝ) (x : E) : E :=
  let z := x + A (Γa (normVec D eps x))
  z + ∑ j, (u j (Γm (normVec D eps z)) * silu (g j (Γm (normVec D eps z)))) • d j

theorem oneTokenBlock_fixes_zero (A Γa Γm : E →L[ℝ] E) (g u : ι → E →L[ℝ] ℝ)
    (d : ι → E) (D eps : ℝ) : oneTokenBlock A Γa Γm g u d D eps 0 = 0 := by
  simp [oneTokenBlock, normVec_zero]

/-- At zero the MLP contributes no first-order correction after the attention residual. -/
theorem oneTokenBlock_strict_jet (A Γa Γm : E →L[ℝ] E) (g u : ι → E →L[ℝ] ℝ)
    (d : ι → E) (D eps : ℝ) (hD : 0 < D) (he : 0 < eps) :
    HasStrictFDerivAt (oneTokenBlock A Γa Γm g u d D eps)
      (ContinuousLinearMap.id ℝ E + (Real.sqrt eps)⁻¹ • A.comp Γa) 0 := by
  have hm := mlp_strict_jet g u d Γm D eps hD he
  rw [← attention_fixes_zero A Γa D eps] at hm
  unfold oneTokenBlock
  simpa using hm.comp 0 (attention_strict_jet A Γa D eps hD he)

end MLPJet

section ListJet

variable {κ : Type*}

/-- Strict derivative of a frozen list in execution order. The head of the list acts first. -/
theorem list_strict_jet (f : κ → E → E) (J : κ → E ≃L[ℝ] E)
    (hf : ∀ i, HasStrictFDerivAt (f i) (J i : E →L[ℝ] E) 0) (hz : ∀ i, f i 0 = 0)
    (s : List κ) : HasStrictFDerivAt (s.foldr (fun i k => k ∘ f i) id)
    ((s.foldr (fun i k => (J i).trans k) (ContinuousLinearEquiv.refl ℝ E) : E ≃L[ℝ] E) : E →L[ℝ] E) 0 := by
  induction s with
  | nil => exact hasStrictFDerivAt_id (𝕜 := ℝ) 0
  | cons i s ih =>
    have h := (show HasStrictFDerivAt _ _ (f i 0) by simpa only [hz] using ih).comp 0 (hf i)
    exact h

omit [InnerProductSpace ℝ E] in
theorem list_fixes_zero (f : κ → E → E) (hz : ∀ i, f i 0 = 0) (s : List κ) :
    (s.foldr (fun i k => k ∘ f i) id) 0 = 0 := by
  induction s with
  | nil => rfl
  | cons i s ih => simpa only [List.foldr_cons, Function.comp_apply, hz] using ih

/-- Every list slice with invertible frozen derivatives maps the zero neighborhood onto
itself as a filter and is injective on a neighborhood of zero. -/
theorem list_local_equivalence [CompleteSpace E] (f : κ → E → E) (J : κ → E ≃L[ℝ] E)
    (hf : ∀ i, HasStrictFDerivAt (f i) (J i : E →L[ℝ] E) 0) (hz : ∀ i, f i 0 = 0)
    (s : List κ) :
    Filter.map (s.foldr (fun i k => k ∘ f i) id) (𝓝 0) = 𝓝 0 ∧
      ∃ U ∈ 𝓝 (0 : E), Set.InjOn (s.foldr (fun i k => k ∘ f i) id) U := by
  let F := s.foldr (fun i k => k ∘ f i) id
  have h := list_strict_jet f J hf hz s
  refine ⟨?_, ?_⟩
  · simpa only [list_fixes_zero f hz s] using h.map_nhds_eq_of_equiv
  · let e := h.toOpenPartialHomeomorph F
    exact ⟨e.source, e.open_source.mem_nhds h.mem_toOpenPartialHomeomorph_source, e.injOn⟩

/-- A stack of actual attention/MLP blocks has local reach and injectivity on any chosen
list of layers once each stored attention Jacobian is bijective. MLP widths may vary. -/
theorem native_stack_local_equivalence [CompleteSpace E] (n : κ → ℕ)
    (A Γa Γm : κ → E →L[ℝ] E) (g u : (i : κ) → Fin (n i) → E →L[ℝ] ℝ)
    (d : (i : κ) → Fin (n i) → E) (D eps : ℝ) (hD : 0 < D) (he : 0 < eps)
    (hJ : ∀ i, Function.Bijective (ContinuousLinearMap.id ℝ E +
      (Real.sqrt eps)⁻¹ • (A i).comp (Γa i))) (s : List κ) :
    let F := fun i => oneTokenBlock (A i) (Γa i) (Γm i) (g i) (u i) (d i) D eps
    Filter.map (s.foldr (fun i k => k ∘ F i) id) (𝓝 0) = 𝓝 0 ∧
      ∃ U ∈ 𝓝 (0 : E), Set.InjOn (s.foldr (fun i k => k ∘ F i) id) U := by
  let K := fun i => ContinuousLinearMap.id ℝ E + (Real.sqrt eps)⁻¹ • (A i).comp (Γa i)
  let J := fun i => ContinuousLinearEquiv.ofBijective (K i)
    (LinearMap.ker_eq_bot.mpr (hJ i).injective) (LinearMap.range_eq_top.mpr (hJ i).surjective)
  apply list_local_equivalence _ J _ _ s
  · intro i
    exact oneTokenBlock_strict_jet (A i) (Γa i) (Γm i) (g i) (u i) (d i) D eps hD he
  · intro i
    exact oneTokenBlock_fixes_zero (A i) (Γa i) (Γm i) (g i) (u i) (d i) D eps

end ListJet

end SingleTokenResidualJet

/-! ## Section 10: Nonsingular Singleton Attention Jacobian at Zero for Dyadic Weights -/

section DyadicAttentionJet

private instance : Fact (Nat.Prime 5) := ⟨by decide⟩

/-- A nonsingular difference of squares certifies the positive signed factor. -/
theorem signed_root_free {n : ℕ} (A : Matrix (Fin n) (Fin n) ℝ) (c : ℝ)
    (h : IsUnit ((c ^ 2 • (1 : Matrix (Fin n) (Fin n) ℝ) - A * A).det)) :
    IsUnit ((c • (1 : Matrix (Fin n) (Fin n) ℝ) + A).det) := by
  have hp : (c • (1 : Matrix (Fin n) (Fin n) ℝ) + A) * (c • 1 - A) =
      c ^ 2 • 1 - A * A := by
    simp only [add_mul, mul_sub, Matrix.smul_mul, Matrix.mul_smul, one_mul, mul_one, smul_smul,
      sq]
    abel
  rw [← hp, Matrix.det_mul] at h
  exact isUnit_of_mul_isUnit_left h

private theorem map_pencil {R : Type*} [CommRing R] {n : ℕ} (B : Matrix (Fin n) (Fin n) ℤ)
    (a z : ℤ) :
    (Int.castRingHom R).mapMatrix (a • (1 : Matrix (Fin n) (Fin n) ℤ) - z • (B * B)) =
      (a : R) • 1 - (z : R) • ((Int.castRingHom R).mapMatrix B * (Int.castRingHom R).mapMatrix B) := by
  simp only [map_sub, map_zsmul, map_one, map_mul, Int.cast_smul_eq_zsmul]

/-- The integer determinant reduces to a nonzero scalar determinant modulo five. -/
theorem integer_pencil_ne_zero {n : ℕ} (B : Matrix (Fin n) (Fin n) ℤ) (a z : ℤ)
    (ha : (a : ZMod 5) ≠ 0) (hz : (z : ZMod 5) = 0) :
    (a • (1 : Matrix (Fin n) (Fin n) ℤ) - z • (B * B)).det ≠ 0 := by
  let N := a • (1 : Matrix (Fin n) (Fin n) ℤ) - z • (B * B)
  have hmap : ((Int.castRingHom (ZMod 5)).mapMatrix N).det ≠ 0 := by
    dsimp only [N]
    rw [map_pencil, hz, zero_smul, sub_zero, Matrix.det_smul, Matrix.det_one, mul_one]
    exact pow_ne_zero _ ha
  intro hn
  apply hmap
  rw [← RingHom.map_det]
  change (N.det : ZMod 5) = 0
  simp [show N.det = 0 from hn]

/-- Every dyadic weight matrix leads to a nonsingular attention residual jet for the
decimal convention `s² = 100000`, irrespective of integer numerators or denominator exponent. -/
theorem decimal_dyadic_jet_ne_zero {n : ℕ} (A : Matrix (Fin n) (Fin n) ℤ) (k : ℕ)
    (s : ℝ) (hs : s ^ 2 = 100000) :
    (1 + (s / (2 : ℝ) ^ k) • (Int.castRingHom ℝ).mapMatrix A).det ≠ 0 := by
  let q : ℤ := 2 ^ k
  let B := (Int.castRingHom ℝ).mapMatrix A
  have hq : (q : ℝ) ≠ 0 := by dsimp [q]; positivity
  have hq5 : ((q ^ 2 : ℤ) : ZMod 5) ≠ 0 := by
    simp only [q, Int.cast_pow, Int.cast_ofNat]
    exact pow_ne_zero _ (pow_ne_zero _ (by decide))
  have hn := integer_pencil_ne_zero A (q ^ 2) 100000 hq5 (by decide)
  have hr : ((q : ℝ) ^ 2 • (1 : Matrix (Fin n) (Fin n) ℝ) -
      (100000 : ℝ) • (B * B)).det ≠ 0 := by
    have hh := (Int.castRingHom ℝ).map_det
      ((q ^ 2) • (1 : Matrix (Fin n) (Fin n) ℤ) - (100000 : ℤ) • (A * A))
    rw [map_pencil] at hh
    push_cast at hh
    rw [← hh]
    simp only [Int.coe_castRingHom]
    exact_mod_cast hn
  have hu := signed_root_free (s • B) (q : ℝ) (by
    apply isUnit_iff_ne_zero.mpr
    rw [Matrix.smul_mul, Matrix.mul_smul, smul_smul, ← sq, hs]
    exact hr)
  have hc : (q : ℝ) • (1 + (s / q) • B) = (q : ℝ) • 1 + s • B := by
    rw [smul_add, smul_smul, show (q : ℝ) * (s / q) = s by field_simp]
  have hreal : (q : ℝ) = 2 ^ k := by simp [q]
  rw [← hreal]
  intro h0
  apply isUnit_iff_ne_zero.mp hu
  rw [← hc, Matrix.det_smul, h0, mul_zero]

/-- Specialize the decimal theorem to the positive square root used by RMS normalization. -/
theorem decimal_rms_jet_ne_zero {n : ℕ} (A : Matrix (Fin n) (Fin n) ℤ) (k : ℕ) :
    (1 + ((Real.sqrt (1 / 100000 : ℝ))⁻¹ / (2 : ℝ) ^ k) • (Int.castRingHom ℝ).mapMatrix A).det ≠ 0 := by
  apply decimal_dyadic_jet_ne_zero
  rw [inv_pow, Real.sq_sqrt (by positivity)]
  norm_num

/-- A root-free certificate on the compact GQA space proves the full residual derivative nonsingular. -/
theorem compact_root_free_jet {n h : ℕ} (O : Matrix (Fin n) (Fin h) ℝ)
    (V : Matrix (Fin h) (Fin n) ℝ) (eps : ℝ) (he : 0 < eps)
    (hp : (eps • (1 : Matrix (Fin h) (Fin h) ℝ) - (V * O) * (V * O)).det ≠ 0) :
    (1 + (Real.sqrt eps)⁻¹ • (O * V)).det ≠ 0 := by
  let r := Real.sqrt eps
  have hr : r ≠ 0 := (Real.sqrt_pos.mpr he).ne'
  have hunit := signed_root_free (V * O) r (by
    rw [show r ^ 2 = eps from Real.sq_sqrt he.le]
    exact isUnit_iff_ne_zero.mpr hp)
  have hn : (r⁻¹ • (r • (1 : Matrix (Fin h) (Fin h) ℝ) + V * O)).det ≠ 0 := by
    rw [Matrix.det_smul]
    exact mul_ne_zero (pow_ne_zero _ (inv_ne_zero hr)) (isUnit_iff_ne_zero.mp hunit)
  change (1 + r⁻¹ • (O * V)).det ≠ 0
  rw [← Matrix.smul_mul, Matrix.det_one_add_mul_comm, Matrix.mul_smul]
  simpa only [smul_add, smul_smul, inv_mul_cancel₀ hr, one_smul] using hn

end DyadicAttentionJet

/-! ## Section 11: One Changed MLP Observed Through a Frozen One-Token Decoder -/

section SingleMLPObservation

open Filter
noncomputable section

section Transfer
variable {E Z : Type*} [NormedAddCommGroup E]

/-- Cancel a locally reachable prefix, locally injective suffix, and separating
readout on the neighborhood where both replacement states are observed. -/
theorem upstream_downstream_local_transfer (P S F G : E → E) (R : E → Z)
    (hR : Function.Injective R) (hp : 𝓝 (0 : E) ≤ Filter.map P (𝓝 0))
    (hs : ∃ U ∈ 𝓝 (0 : E), Set.InjOn S U)
    (hf : ContinuousAt F 0) (hg : ContinuousAt G 0) (hf0 : F 0 = 0) (hg0 : G 0 = 0)
    (h : ∀ᶠ x in 𝓝 (0 : E), R (S (F (P x))) = R (S (G (P x)))) : F =ᶠ[𝓝 0] G := by
  obtain ⟨U, hU, hS⟩ := hs
  have he : ∀ᶠ y in 𝓝 (0 : E), R (S (F y)) = R (S (G y)) := hp h
  have hF : ∀ᶠ y in 𝓝 (0 : E), F y ∈ U := hf.preimage_mem_nhds (by rwa [hf0])
  have hG : ∀ᶠ y in 𝓝 (0 : E), G y ∈ U := hg.preimage_mem_nhds (by rwa [hg0])
  filter_upwards [he, hF, hG] with y heq hfy hgy using hS hfy hgy (hR heq)

/-- Regular strict derivatives at zero supply both local conditions. Only the
prefix must fix zero for its image neighborhood to be centered there. -/
theorem local_conditions_of_jets [NormedSpace ℝ E] [CompleteSpace E] (P S : E → E) (DP DS : E ≃L[ℝ] E)
    (hP : HasStrictFDerivAt P (DP : E →L[ℝ] E) 0) (hp0 : P 0 = 0)
    (hS : HasStrictFDerivAt S (DS : E →L[ℝ] E) 0) :
    𝓝 (0 : E) ≤ Filter.map P (𝓝 0) ∧ ∃ U ∈ 𝓝 (0 : E), Set.InjOn S U := by
  refine ⟨by rw [hP.map_nhds_eq_of_equiv, hp0], ?_⟩
  let e := hS.toOpenPartialHomeomorph S
  exact ⟨e.source, e.open_source.mem_nhds hS.mem_toOpenPartialHomeomorph_source, e.injOn⟩

end Transfer

section NativeMLP
variable {E Z I J K : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
variable [Fintype I] [Fintype J]

/-- The actual vector write with arbitrary hidden gates, up rows and down columns. -/
def write (g a : I → E →L[ℝ] ℝ) (d : I → E) (x : E) : E :=
  ∑ i, (a i x * silu (g i x)) • d i

private theorem write_continuous (g a : I → E →L[ℝ] ℝ) (d : I → E) : Continuous (write g a d) := by
  unfold write silu
  fun_prop (disch := intros; positivity)

private theorem write_ray_analytic (g a : I → E →L[ℝ] ℝ) (d : I → E) (w : E) :
    AnalyticOnNhd ℝ (fun t : ℝ => write g a d (t • w)) Set.univ := by
  intro t _
  unfold write
  apply Finset.analyticAt_fun_sum
  intro i _
  simp only [map_smul, smul_eq_mul, silu]
  apply AnalyticAt.smul
  · apply AnalyticAt.mul
    · fun_prop
    · apply AnalyticAt.div
      · fun_prop
      · fun_prop
      · positivity
  · exact analyticAt_const

private theorem normVec_continuous {D eps : ℝ} (hD : 0 < D) (he : 0 < eps) :
    Continuous (normVec (E := E) D eps) := by
  unfold normVec
  apply Continuous.smul _ continuous_id
  apply Continuous.inv₀ _ (fun x => (normScale_pos hD he x).ne')
  unfold normScale
  fun_prop

/-- Positive-offset RMS maps even arbitrarily small input neighborhoods onto
neighborhoods of zero, via its explicit continuous local right inverse. -/
theorem normVec_locally_reaches {D eps : ℝ} (hD : 0 < D) (he : 0 < eps) :
    𝓝 (0 : E) ≤ Filter.map (normVec D eps) (𝓝 0) := by
  let inv (y : E) := Real.sqrt (eps / (1 - ‖y‖ ^ 2 / D)) • y
  have hi : ContinuousAt inv 0 := by
    unfold inv
    fun_prop (disch := norm_num)
  have hi0 : inv 0 = 0 := by simp [inv]
  have hinv : ∀ᶠ y : E in 𝓝 0, normVec D eps (inv y) = y := by
    have hsmall : ∀ᶠ y : E in 𝓝 0, ‖y‖ ^ 2 < D :=
      (show ContinuousAt (fun y : E => ‖y‖ ^ 2) 0 by fun_prop).eventually_lt_const (by simpa using hD)
    exact hsmall.mono fun y hy => (normVec_eq_iff_radial_source hD he _ y).2 ⟨hy, rfl⟩
  intro U hU
  change (normVec D eps) ⁻¹' U ∈ 𝓝 (0 : E) at hU
  have hpre : ∀ᶠ y : E in 𝓝 0, normVec D eps (inv y) ∈ U :=
    (show Tendsto inv (𝓝 0) (𝓝 0) by simpa only [hi0] using hi.tendsto) hU
  filter_upwards [hpre, hinv] with y h₁ h₂ using h₂ ▸ h₁

/-- Full decoded observation at a continuously varied soft residual, with exactly
one mutable pre-normalized residual MLP. -/
def observation (P S : E → E) (R : E → Z) (Γ : E →L[ℝ] E) (D eps : ℝ)
    (g a : I → E →L[ℝ] ℝ) (d : I → E) (x : E) : Z :=
  R (S (P x + write g a d (Γ (normVec D eps (P x)))))

/-- Observation in any neighborhood of zero identifies the entire native write
on the fixed gain's image. The gain may be singular. -/
theorem near_zero_observation_iff_on_gain (P S : E → E) (R : E → Z)
    (hR : Function.Injective R) (hp : 𝓝 (0 : E) ≤ Filter.map P (𝓝 0))
    (hs : ∃ U ∈ 𝓝 (0 : E), Set.InjOn S U) (Γ : E →L[ℝ] E)
    (D eps : ℝ) (hD : 0 < D) (he : 0 < eps)
    (g a : I → E →L[ℝ] ℝ) (d : I → E) (g' a' : J → E →L[ℝ] ℝ) (d' : J → E) :
    (observation P S R Γ D eps g a d =ᶠ[𝓝 0] observation P S R Γ D eps g' a' d') ↔
      ∀ x, write g a d (Γ x) = write g' a' d' (Γ x) := by
  constructor
  · intro h
    let N := fun x : E => Γ (normVec D eps x)
    have hN : Continuous N := Γ.continuous.comp (normVec_continuous hD he)
    have hN0 : N 0 = 0 := by simp [N, normVec]
    have hres := upstream_downstream_local_transfer P S
      (fun y => y + write g a d (N y)) (fun y => y + write g' a' d' (N y)) R hR hp hs
      ((continuous_id.add ((write_continuous g a d).comp hN)).continuousAt)
      ((continuous_id.add ((write_continuous g' a' d').comp hN)).continuousAt)
      (by simp [hN0, write]) (by simp [hN0, write]) h
    have hlocal : ∀ᶠ z : E in 𝓝 0, write g a d (Γ z) = write g' a' d' (Γ z) :=
      normVec_locally_reaches hD he (hres.mono fun _ eq => add_left_cancel eq)
    intro x
    have hsmul : Tendsto (fun t : ℝ => t • x) (𝓝 0) (𝓝 0) := by
      simpa using (by fun_prop : Continuous (fun t : ℝ => t • x)).continuousAt.tendsto (x := 0)
    have hagree : (fun t : ℝ => write g a d (t • Γ x)) =ᶠ[𝓝 0]
        (fun t : ℝ => write g' a' d' (t • Γ x)) := by
      change ∀ᶠ t : ℝ in 𝓝 0, write g a d (t • Γ x) = write g' a' d' (t • Γ x)
      simpa only [map_smul] using (show ∀ᶠ t : ℝ in 𝓝 0,
        write g a d (Γ (t • x)) = write g' a' d' (Γ (t • x)) from hsmul hlocal)
    simpa using congrFun ((write_ray_analytic g a d (Γ x)).eq_of_eventuallyEq
      (write_ray_analytic g' a' d' (Γ x)) hagree) 1
  · exact fun h => Eventually.of_forall (fun x => by simp only [observation, h])

private theorem raw_coordinate (q : E →ₗ[ℝ] ℝ) (g a : I → E →L[ℝ] ℝ) (d : I → E) (x : E) :
    q (write g a d x) =
      rawWrite (fun i => (g i).toLinearMap)
        (fun i (_ : Unit) => q (d i) • (a i).toLinearMap) x () := by
  simp only [write, rawWrite, map_sum, map_smul, smul_eq_mul,
    LinearMap.smul_apply, ContinuousLinearMap.coe_coe]
  exact Finset.sum_congr rfl fun i _ => by ring

/-- The roster of ideal next-token odds obtained after the frozen suffix and final
RMS normalization. Each coordinate is one token relative to the same reference. -/
def terminalOdds {V : Type*} [Fintype V] [Nonempty V] (U : V → E →ₗ[ℝ] ℝ)
    (ref : V) (roster : Finset V) (G : E ≃ₗ[ℝ] E) (D eps : ℝ) (x : E) : roster → ℝ :=
  fun i => terminalProb U G D eps x i.val / terminalProb U G D eps x ref

/-- End-to-end, one mutable MLP: local identity of the specified vocabulary odds
forces minimum hidden width and, at that width, the full raw gauge orbit. The two
normalization offsets and gains may differ between the MLP and final readout.
The probe minor uses ordinary output coordinates of the actual residual writes. -/
theorem vocabulary_odds_identify_one_mlp {n : ℕ} {V : Type*} [Fintype V] [Nonempty V]
    (P S : E → E) (hp : 𝓝 (0 : E) ≤ Filter.map P (𝓝 0)) (hs : ∃ U ∈ 𝓝 (0 : E), Set.InjOn S U)
    (Γ : E ≃L[ℝ] E) (D eps : ℝ) (hD : 0 < D) (he : 0 < eps)
    (U : V → E →ₗ[ℝ] ℝ) (ref : V) (roster : Finset V)
    (hU : ∀ x y : E, (∀ i ∈ roster, U i x - U ref x = U i y - U ref y) → x = y)
    (G : E ≃ₗ[ℝ] E) (Df ef : ℝ) (hDf : 0 < Df) (hef : 0 < ef)
    (g a : Fin n → E →L[ℝ] ℝ) (d : Fin n → E) (g' a' : J → E →L[ℝ] ℝ) (d' : J → E)
    (hu : ∀ i, g i ≠ 0) (hd : ∀ i j, i ≠ j → g i ≠ g j ∧ g i ≠ -g j)
    (q : K → E →ₗ[ℝ] ℝ) (hsep : ∀ x y, (∀ k, q k x = q k y) → x = y)
    (hn : ∀ i, ∃ k, q k (d i) • (a i).toLinearMap ≠ 0)
    (probe : Fin n → E × K) (M : Matrix (Fin n) (Fin n) ℤ) (den : ℝ)
    (hentry : ∀ l i, (M l i : ℝ) =
      den * (q (probe l).2 (d i) * a i (probe l).1 * g i (probe l).1))
    (p : ℕ) (hm : (M.det : ZMod p) ≠ 0)
    (h : let R := terminalOdds U ref roster G Df ef
      observation P S R Γ D eps g a d =ᶠ[𝓝 0] observation P S R Γ D eps g' a' d') :
    n ≤ Fintype.card J ∧ (n = Fintype.card J → ∃ e : Fin n ≃ J, ∀ i,
      g' (e i) = g i ∧ ∃ c : ℝ, c ≠ 0 ∧ a' (e i) = c • a i ∧ d' (e i) = c⁻¹ • d i) := by
  let R := terminalOdds U ref roster G Df ef
  have hR : Function.Injective R := by
    intro x y hxy
    apply (odds_roster_eq_iff U ref roster hU G Df ef hDf hef x y).mp
    exact fun i hi => congrFun hxy ⟨i, hi⟩
  have hwrite := (near_zero_observation_iff_on_gain P S R hR hp hs Γ D eps hD he g a d g' a' d').mp h
  have hw (x : E) : write g a d x = write g' a' d' x := by
    simpa using hwrite (Γ.symm x)
  have un (i : Fin n) : (g i).toLinearMap ≠ 0 :=
    fun h0 => hu i (ContinuousLinearMap.coe_injective h0)
  have distinct (i j : Fin n) (hij : i ≠ j) :
      (g i).toLinearMap ≠ (g j).toLinearMap ∧ (g i).toLinearMap ≠ -(g j).toLinearMap :=
    ⟨fun h0 => (hd i j hij).1 (ContinuousLinearMap.coe_injective h0),
      fun h0 => (hd i j hij).2 (ContinuousLinearMap.coe_injective h0)⟩
  have raw := raw_parameters_of_cleared_minor
    (fun i => (g i).toLinearMap) (fun j => (g' j).toLinearMap)
    (fun i => (a i).toLinearMap) (fun j => (a' j).toLinearMap)
    (fun i k => q k (d i)) (fun j k => q k (d' j)) un distinct hn
    (fun x k => (raw_coordinate (q k) g a d x).symm.trans
      ((congrArg (q k) (hw x)).trans (raw_coordinate (q k) g' a' d' x))) probe M den hentry p hm
  refine ⟨raw.1, fun hc => ?_⟩
  obtain ⟨e, hem⟩ := raw.2 hc
  refine ⟨e, fun i => ?_⟩
  obtain ⟨hg, c, hc', ha, hd'⟩ := hem i
  refine ⟨ContinuousLinearMap.coe_injective hg, c, hc',
    ContinuousLinearMap.coe_injective ha, hsep _ _ (fun k => ?_)⟩
  simpa only [map_smul, smul_eq_mul] using hd' k

end NativeMLP

section FrozenDecoder
variable {E L J V : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [CompleteSpace E]
variable [Fintype J] [Fintype V] [Nonempty V]
variable (n : L → ℕ) (A Γa Γm : L → E →L[ℝ] E)
variable (g a : (l : L) → Fin (n l) → E →L[ℝ] ℝ) (d : (l : L) → Fin (n l) → E)
variable (D eps : ℝ)

omit [CompleteSpace E] in
/-- Frozen full blocks in execution order. The current block's attention precedes
the changed MLP and belongs to its fixed prefix. -/
def frozenSlice (s : List L) : E → E :=
  s.foldr (fun i next => next ∘ oneTokenBlock (A i) (Γa i) (Γm i) (g i) (a i) (d i) D eps) id

omit [CompleteSpace E] in
def beforeMLP (pre : List L) (l : L) : E → E :=
  (fun y => y + A l (Γa l (normVec D eps y))) ∘ frozenSlice n A Γa Γm g a d D eps pre

/-- The native attention Jacobians determine all local interface premises for any
split, including the target block's own attention residual. -/
theorem frozen_context_regular (hD : 0 < D) (he : 0 < eps)
    (hJ : ∀ i, Function.Bijective (ContinuousLinearMap.id ℝ E + (Real.sqrt eps)⁻¹ • (A i).comp (Γa i)))
    (pre post : List L) (l : L) :
    𝓝 (0 : E) ≤ Filter.map (beforeMLP n A Γa Γm g a d D eps pre l) (𝓝 0) ∧
      ∃ U ∈ 𝓝 (0 : E), Set.InjOn (frozenSlice n A Γa Γm g a d D eps post) U := by
  have hpre := (native_stack_local_equivalence n A Γa Γm g a d D eps hD he hJ pre).1
  have hpost := (native_stack_local_equivalence n A Γa Γm g a d D eps hD he hJ post).2
  let K := ContinuousLinearMap.id ℝ E + (Real.sqrt eps)⁻¹ • (A l).comp (Γa l)
  let T := ContinuousLinearEquiv.ofBijective K (LinearMap.ker_eq_bot.mpr (hJ l).1)
    (LinearMap.range_eq_top.mpr (hJ l).2)
  have hat : HasStrictFDerivAt (fun x => x + A l (Γa l (normVec D eps x))) (T : E →L[ℝ] E) 0 :=
    attention_strict_jet (A l) (Γa l) D eps hD he
  refine ⟨?_, hpost⟩
  rw [beforeMLP, ← Filter.map_map]
  change Filter.map (frozenSlice n A Γa Γm g a d D eps pre) (𝓝 0) = 𝓝 0 at hpre
  rw [hpre, hat.map_nhds_eq_of_equiv, attention_fixes_zero]

/-- Replace exactly one MLP in a one-token decoder, keeping all preceding blocks,
its own attention, and all subsequent blocks fixed. Observing separating terminal
odds near the zero soft token is equivalent to complete equality of the two
native writes on the target gain's image. Arbitrary unequal widths are allowed. -/
theorem frozen_decoder_odds_iff_write (hD : 0 < D) (he : 0 < eps)
    (hJ : ∀ i, Function.Bijective (ContinuousLinearMap.id ℝ E + (Real.sqrt eps)⁻¹ • (A i).comp (Γa i)))
    (pre post : List L) (l : L) (g' a' : J → E →L[ℝ] ℝ) (d' : J → E)
    (U : V → E →ₗ[ℝ] ℝ) (ref : V) (roster : Finset V)
    (hU : ∀ x y : E, (∀ i ∈ roster, U i x - U ref x = U i y - U ref y) → x = y)
    (G : E ≃ₗ[ℝ] E) (Df ef : ℝ) (hDf : 0 < Df) (hef : 0 < ef) :
    let P := beforeMLP n A Γa Γm g a d D eps pre l
    let S := frozenSlice n A Γa Γm g a d D eps post
    let R := terminalOdds U ref roster G Df ef
    (observation P S R (Γm l) D eps (g l) (a l) (d l) =ᶠ[𝓝 0]
      observation P S R (Γm l) D eps g' a' d') ↔
      ∀ x, write (g l) (a l) (d l) (Γm l x) = write g' a' d' (Γm l x) := by
  intro P S R
  obtain ⟨hP, hS⟩ := frozen_context_regular n A Γa Γm g a d D eps hD he hJ pre post l
  apply near_zero_observation_iff_on_gain P S R _ hP hS (Γm l) D eps hD he _ _ _ _ _ _
  intro x y hxy
  apply (odds_roster_eq_iff U ref roster hU G Df ef hDf hef x y).mp
  exact fun i hi => congrFun hxy ⟨i, hi⟩

end FrozenDecoder
end
end SingleMLPObservation

/-! ## Section 12: Identifying One Final-Layer Down-Column Gain from Three Vocabulary Odds -/

section SingleNeuronOdds

/-- Different directions cannot give the same projective observation under the
indicated three-vector separation condition and a nonzero first edit. -/
theorem projective_localization {E I : Type*} [AddCommGroup E] [Module ℝ E]
    (b : E) (v : I → E)
    (h : ∀ i j, i ≠ j → ∀ x y z : ℝ, x • b + y • v i + z • v j = 0 → y = 0)
    {i j : I} {a c t u : ℝ} (ha : a ≠ 0) (ht : t ≠ 0)
    (he : a • (b + t • v i) = c • (b + u • v j)) : i = j := by
  by_contra hij
  apply mul_ne_zero ha ht
  apply h i j hij (a - c) (a * t) (-(c * u))
  calc
    _ = a • (b + t • v i) - c • (b + u • v j) := by module
    _ = 0 := sub_eq_zero.mpr he

/-- Once the direction is known, the independent baseline coefficient fixes
the projective rescaling and then the scalar edit amplitude. -/
theorem projective_amplitude {E : Type*} [AddCommGroup E] [Module ℝ E] (b v : E)
    (h : ∀ x y : ℝ, x • b + y • v = 0 → x = 0 ∧ y = 0)
    {a c t u : ℝ} (ha : a ≠ 0) (he : a • (b + t • v) = c • (b + u • v)) : t = u := by
  obtain ⟨hscale, hamp⟩ := h (a - c) (a * t - c * u) (by
    calc
      _ = a • (b + t • v) - c • (b + u • v) := by module
      _ = 0 := sub_eq_zero.mpr he)
  obtain rfl := sub_eq_zero.mp hscale
  exact mul_left_cancel₀ ha (sub_eq_zero.mp hamp)

/-- Sign-excluding native gate and up intervals certify a nonzero original activity. -/
theorem enclosed_activity_ne_zero (g u lo hi lo' hi' : ℝ) (hg : lo ≤ g ∧ g ≤ hi)
    (hu : lo' ≤ u ∧ u ≤ hi') (h1 : 0 < lo ∨ hi < 0) (h2 : 0 < lo' ∨ hi' < 0) :
    u * (g / (1 + Real.exp (-g))) ≠ 0 := by
  apply mul_ne_zero (by rcases h2 with h | h <;> intro e <;> linarith)
  apply div_ne_zero (by rcases h1 with h | h <;> intro e <;> linarith)
  positivity

abbrev Triple := Fin 3 → ℝ

/-- Oriented determinant of three ordered contrast rows. -/
noncomputable def det3 (b v w : Triple) : ℝ := Matrix.det (Matrix.of ![b, v, w])

private theorem numerator (a t : ℝ) (b v w : Triple) :
    det3 b (a • (b + t • v)) w = a * t * det3 b v w := by
  simp [det3, Matrix.det_fin_three, Pi.smul_apply, Pi.add_apply]
  ring

private theorem denominator (a t : ℝ) (b v w : Triple) :
    det3 (a • (b + t • v)) v w = a * det3 b v w := by
  simp [det3, Matrix.det_fin_three, Pi.smul_apply, Pi.add_apply]
  ring

private theorem det_repeat (b v : Triple) : det3 b v v = 0 := by
  simp [det3, Matrix.det_fin_three]
  ring

section ThreeOdds

variable {E V I : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [Fintype V] [Nonempty V]

/-- Three unnormalized token-to-reference row contrasts, with terminal gain folded in. -/
noncomputable def contrast (U : V → E →ₗ[ℝ] ℝ) (G : E →ₗ[ℝ] E) (tokens : Fin 3 → V) (ref : V) :
    E →ₗ[ℝ] Triple := LinearMap.pi fun k => ((U (tokens k)) - U ref).comp G

noncomputable def logOdds (U : V → E →ₗ[ℝ] ℝ) (G : E →ₗ[ℝ] E) (tokens : Fin 3 → V)
    (ref : V) (D eps : ℝ) (y : E) : Triple := fun k =>
  Real.log (terminalProb U G D eps y (tokens k) / terminalProb U G D eps y ref)

/-- The scale is the actual post-edit RMS scale. -/
theorem edited_log_odds (U : V → E →ₗ[ℝ] ℝ) (G : E →ₗ[ℝ] E) (tokens : Fin 3 → V)
    (ref : V) (D eps : ℝ) (x d : E) (t : ℝ) :
    logOdds U G tokens ref D eps (x + t • d) =
      (normScale D eps (x + t • d))⁻¹ •
        (contrast U G tokens ref x + t • contrast U G tokens ref d) := by
  ext k
  rw [logOdds, log_odds_eq_contrast]
  simp [normVec, contrast, mul_sub]
  ring

/-- A nonzero gain change makes exactly the edited direction's determinant vanish. -/
theorem zero_minor_iff_edited (U : V → E →ₗ[ℝ] ℝ) (G : E →ₗ[ℝ] E) (tokens : Fin 3 → V)
    (ref : V) {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps) (x : E) (d : I → E)
    (activity : I → ℝ) (ha : ∀ i, activity i ≠ 0)
    (hd : ∀ i j, i ≠ j → det3 (contrast U G tokens ref x) (contrast U G tokens ref (d i))
      (contrast U G tokens ref (d j)) ≠ 0) (i j : I) {δ : ℝ} (hδ : δ ≠ 0) :
    det3 (contrast U G tokens ref x)
      (logOdds U G tokens ref D eps (x + (δ * activity i) • d i)) (contrast U G tokens ref (d j)) = 0
      ↔ i = j := by
  rw [edited_log_odds, numerator]
  have hscale := (normScale_pos hD heps (x + (δ * activity i) • d i)).ne'
  constructor
  · intro hz
    by_contra hij
    exact mul_ne_zero (mul_ne_zero (inv_ne_zero hscale) (mul_ne_zero hδ (ha i))) (hd i j hij) hz
  · rintro rfl
    simp [det_repeat]

/-- For any second neuron with a separating determinant, the log odds give the
signed gain change explicitly, even if it is zero. -/
theorem recover_gain_from_log_odds (U : V → E →ₗ[ℝ] ℝ) (G : E →ₗ[ℝ] E) (tokens : Fin 3 → V)
    (ref : V) {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps) (x v w : E) (h δ : ℝ) (hh : h ≠ 0)
    (hd : det3 (contrast U G tokens ref x) (contrast U G tokens ref v) (contrast U G tokens ref w) ≠ 0) :
    let C := contrast U G tokens ref
    let o := logOdds U G tokens ref D eps (x + (δ * h) • v)
    det3 (C x) o (C w) / (h * det3 o (C v) (C w)) = δ := by
  dsimp only
  rw [edited_log_odds, numerator, denominator]
  have hs := (normScale_pos hD heps (x + (δ * h) • v)).ne'
  field_simp

/-- All three observed probability ratios agree exactly for the same gain change on the
same neuron, or when both proposed gain changes are zero. -/
theorem terminal_odds_identify_edit [Nontrivial I] (U : V → E →ₗ[ℝ] ℝ) (G : E →ₗ[ℝ] E)
    (tokens : Fin 3 → V) (ref : V) {D eps : ℝ} (hD : 0 < D) (heps : 0 < eps)
    (x : E) (d : I → E) (activity : I → ℝ) (ha : ∀ i, activity i ≠ 0)
    (hd : ∀ i j, i ≠ j → det3 (contrast U G tokens ref x) (contrast U G tokens ref (d i))
      (contrast U G tokens ref (d j)) ≠ 0) (i j : I) (δ η : ℝ) :
    (∀ k : Fin 3, let p := terminalProb U G D eps (x + (δ * activity i) • d i)
                  let q := terminalProb U G D eps (x + (η * activity j) • d j)
                  p (tokens k) / p ref = q (tokens k) / q ref) ↔
      (δ = 0 ∧ η = 0) ∨ (i = j ∧ δ = η) := by
  constructor
  · intro hp
    have ho : logOdds U G tokens ref D eps (x + (δ * activity i) • d i) =
        logOdds U G tokens ref D eps (x + (η * activity j) • d j) :=
      funext fun k => congrArg Real.log (hp k)
    let C := contrast U G tokens ref
    have hid : i ≠ j → δ = 0 ∧ η = 0 := by
      intro hij
      constructor
      · by_contra hδ
        apply hij
        apply (zero_minor_iff_edited U G tokens ref hD heps x d activity ha hd i j hδ).mp
        rw [ho, edited_log_odds, numerator, det_repeat, mul_zero]
      · by_contra hη
        apply hij.symm
        apply (zero_minor_iff_edited U G tokens ref hD heps x d activity ha hd j i hη).mp
        rw [← ho, edited_log_odds, numerator, det_repeat, mul_zero]
    by_cases hij : i = j
    · subst j
      obtain ⟨k, hk⟩ := exists_ne i
      have recover (t : ℝ) := recover_gain_from_log_odds U G tokens ref hD heps x (d i) (d k)
        (activity i) t (ha i) (hd i k hk.symm)
      exact Or.inr ⟨rfl, (recover δ).symm.trans ((congrArg
        (fun o => det3 (C x) o (C (d k)) / (activity i * det3 o (C (d i)) (C (d k)))) ho).trans (recover η))⟩
    · exact Or.inl (hid hij)
  · rintro (⟨rfl, rfl⟩ | ⟨rfl, rfl⟩) k <;> simp

end ThreeOdds

end SingleNeuronOdds

/-! ## Section 13: Final-Layer Simultaneous Gain & Gate-Sign Identification and Token Obstructions -/

section FinalLayerGainIdentification

/-- A certified contraction of the residual of a proposed left inverse proves injectivity. -/
theorem checked_approximate_left_inverse {E F : Type*} [NormedAddCommGroup E] [NormedAddCommGroup F]
    [NormedSpace ℝ E] [NormedSpace ℝ F] (A : E →ₗ[ℝ] F) (B : F →ₗ[ℝ] E) {q : ℝ} (hq : q < 1)
    (h : ∀ x, ‖x - B (A x)‖ ≤ q * ‖x‖) : Function.Injective A := by
  rw [injective_iff_map_eq_zero]
  intro x hx
  by_contra hn
  have hb := h x
  rw [hx, map_zero, sub_zero] at hb
  nlinarith [norm_pos_iff.mpr hn]

/-- The checker may bound the absolute row sums of `I - B A` in the coordinate sup norm. -/
theorem checked_row_sums {I : Type*} [Fintype I] [DecidableEq I] (A B : Matrix I I ℝ)
    {q : ℝ} (hq0 : 0 ≤ q) (hq : q < 1) (hr : ∀ r, ∑ j, |(1 - B * A) r j| ≤ q) :
    Function.Injective A.mulVec := by
  apply checked_approximate_left_inverse A.mulVecLin B.mulVecLin hq
  intro x
  change ‖x - B *ᵥ (A *ᵥ x)‖ ≤ _
  have residual : x - B *ᵥ (A *ᵥ x) = (1 - B * A) *ᵥ x := by
    rw [Matrix.sub_mulVec, Matrix.one_mulVec, Matrix.mulVec_mulVec]
  rw [residual]
  apply (pi_norm_le_iff_of_nonneg (mul_nonneg hq0 (norm_nonneg x))).mpr
  intro r
  change ‖∑ j, (1 - B * A) r j * x j‖ ≤ _
  calc
    _ ≤ ∑ j, ‖(1 - B * A) r j * x j‖ := norm_sum_le _ _
    _ ≤ ∑ j, |(1 - B * A) r j| * ‖x‖ := by
      apply Finset.sum_le_sum
      intro j _
      rw [norm_mul, Real.norm_eq_abs]
      exact mul_le_mul_of_nonneg_left (norm_le_pi_norm x j) (abs_nonneg _)
    _ = (∑ j, |(1 - B * A) r j|) * ‖x‖ := (Finset.sum_mul ..).symm
    _ ≤ _ := mul_le_mul_of_nonneg_right (hr r) (norm_nonneg x)

/-- A midpoint and an entrywise absolute radius suffice to bound the true inverse
residual. The proposed left multiplier is treated as an exact matrix. -/
theorem checked_enclosed_minor {I : Type*} [Fintype I] [DecidableEq I]
    (A C R B : Matrix I I ℝ) (hA : ∀ i j, |C i j - A i j| ≤ R i j)
    {q : ℝ} (hq0 : 0 ≤ q) (hq : q < 1)
    (hc : ∀ i, (∑ j, (|(1 - B * C) i j| + ∑ k, |B i k| * R k j)) ≤ q) :
    Function.Injective A.mulVec := by
  apply checked_row_sums A B hq0 hq
  intro i
  refine (Finset.sum_le_sum (fun j _ => ?_)).trans (hc i)
  have diff : (1 - B * A) i j = (1 - B * C) i j + ∑ k, B i k * (C k j - A k j) := by
    simp only [Matrix.sub_apply, Matrix.mul_apply, mul_sub, Finset.sum_sub_distrib]
    ring
  rw [diff]
  refine (abs_add_le ..).trans (add_le_add le_rfl ?_)
  refine (Finset.abs_sum_le_sum_abs ..).trans (Finset.sum_le_sum (fun k _ => ?_))
  rw [abs_mul]
  exact mul_le_mul_of_nonneg_left (hA k j) (abs_nonneg _)

/-- Sample any square collection of token/coordinate rows of an `E`-valued design. -/
noncomputable def selectedMinor {I T E : Type*} [AddCommGroup E] [Module ℝ E]
    (v : I → T → E) (token : I → T) (coordinate : I → E →ₗ[ℝ] ℝ) : Matrix I I ℝ :=
  fun r i => coordinate r (v i (token r))

theorem independent_of_selected_minor {I T E : Type*} [Fintype I] [AddCommGroup E] [Module ℝ E]
    (v : I → T → E) (token : I → T) (coordinate : I → E →ₗ[ℝ] ℝ)
    (h : Function.Injective (selectedMinor v token coordinate).mulVec) : LinearIndependent ℝ v := by
  apply Fintype.linearIndependent_iffₛ.mpr
  intro a c he i
  apply congrFun (h _) i
  ext r
  have hz := congrArg (fun z : T → E => coordinate r (z (token r))) he
  simpa [Matrix.mulVec, dotProduct, selectedMinor, Finset.sum_apply, mul_comm] using hz

theorem stacked_reads_recover_gains {I T E : Type*} [Fintype I] [AddCommGroup E] [Module ℝ E]
    (v : I → T → E) (h : LinearIndependent ℝ v) (b : T → E) (a c : I → ℝ)
    (he : ∀ t, b t + ∑ i, a i • v i t = b t + ∑ i, c i • v i t) : a = c := by
  apply funext
  apply Fintype.linearIndependent_iffₛ.mp h
  ext t
  simpa [Finset.sum_apply] using add_left_cancel (he t)

section FinalLayerDecoder

variable {I T E V : Type*} [Fintype I] [NormedAddCommGroup E] [InnerProductSpace ℝ E]
variable [Fintype V] [Nonempty V]

/-- Column `i` of the gain design on the token roster. -/
noncomputable def gainColumn (g u : I → T → ℝ) (d : I → E) (i : I) (t : T) : E :=
  (u i t * silu (g i t)) • d i

/-- Column `i` of the sign-flip design. The fixed original gain is included in `d`. -/
noncomputable def flipColumn (g u : I → T → ℝ) (d : I → E) (i : I) (t : T) : E :=
  (u i t * g i t) • d i

noncomputable def gainResidual (g u : I → T → ℝ) (d : I → E) (skip : T → E)
    (a : I → ℝ) (t : T) : E := skip t + ∑ i, a i • gainColumn g u d i t

noncomputable def flipResidual (g u : I → T → ℝ) (d : I → E) (skip : T → E)
    (b : I → Bool) (t : T) : E :=
  skip t + ∑ i, (u i t * silu (if b i then -(g i t) else g i t)) • d i

/-- Equality of the selected terminal token-to-reference odds for each input. -/
def SameOdds (U : V → E →ₗ[ℝ] ℝ) (G : E ≃ₗ[ℝ] E) (ref : V) (roster : Finset V)
    (D eps : ℝ) (x y : T → E) : Prop :=
  ∀ t k, k ∈ roster →
    terminalProb U G D eps (x t) k / terminalProb U G D eps (x t) ref =
    terminalProb U G D eps (y t) k / terminalProb U G D eps (y t) ref

private theorem sameOdds_iff (U : V → E →ₗ[ℝ] ℝ) (G : E ≃ₗ[ℝ] E) (ref : V) (roster : Finset V)
    (hU : ∀ a b : E, (∀ k ∈ roster, U k a - U ref a = U k b - U ref b) → a = b)
    {D eps : ℝ} (hD : 0 < D) (he : 0 < eps) (x y : T → E) :
    SameOdds U G ref roster D eps x y ↔ x = y := by
  constructor
  · intro h
    exact funext fun t => (odds_roster_eq_iff U ref roster hU G D eps hD he (x t) (y t)).mp (h t)
  · rintro rfl t k _
    rfl

/-- With the gate orientations fixed, the genuine terminal odds identify every real
gain simultaneously, including zero and negative gains. -/
theorem terminal_odds_iff_gains (U : V → E →ₗ[ℝ] ℝ) (G : E ≃ₗ[ℝ] E) (ref : V) (roster : Finset V)
    (hU : ∀ a b : E, (∀ k ∈ roster, U k a - U ref a = U k b - U ref b) → a = b)
    {D eps : ℝ} (hD : 0 < D) (he : 0 < eps) (g u : I → T → ℝ) (d : I → E) (skip : T → E)
    (token : I → T) (coordinate : I → E →ₗ[ℝ] ℝ)
    (hM : Function.Injective (selectedMinor (gainColumn g u d) token coordinate).mulVec)
    (a c : I → ℝ) :
    SameOdds U G ref roster D eps (gainResidual g u d skip a) (gainResidual g u d skip c) ↔ a = c := by
  rw [sameOdds_iff U G ref roster hU hD he]
  constructor
  · intro h
    exact stacked_reads_recover_gains _ (independent_of_selected_minor _ token coordinate hM)
      skip a c (congrFun h)
  · rintro rfl
    rfl

private theorem signed_flip_residual (g u : I → T → ℝ) (d : I → E) (skip : T → E)
    (b : I → Bool) (t : T) : flipResidual g u d skip b t =
    gainResidual g u d skip (fun _ => 1) t -
      ∑ i, (if b i then (1 : ℝ) else 0) • flipColumn g u d i t := by
  unfold flipResidual gainResidual
  rw [add_sub_assoc, ← Finset.sum_sub_distrib]
  congr 1
  apply Finset.sum_congr rfl
  intro i _
  by_cases hb : b i
  · simp only [hb, if_true, gainColumn, flipColumn, one_smul, ← sub_smul]
    congr 1
    linear_combination -(u i t) * silu_sub_neg (g i t)
  · simp [hb, gainColumn, flipColumn]

/-- With the down and up weights fixed, the genuine terminal odds identify all
independent binary gate orientation choices. -/
theorem terminal_odds_iff_gate_signs (U : V → E →ₗ[ℝ] ℝ) (G : E ≃ₗ[ℝ] E) (ref : V)
    (roster : Finset V)
    (hU : ∀ a b : E, (∀ k ∈ roster, U k a - U ref a = U k b - U ref b) → a = b)
    {D eps : ℝ} (hD : 0 < D) (he : 0 < eps) (g u : I → T → ℝ) (d : I → E) (skip : T → E)
    (token : I → T) (coordinate : I → E →ₗ[ℝ] ℝ)
    (hM : Function.Injective (selectedMinor (flipColumn g u d) token coordinate).mulVec)
    (a c : I → Bool) :
    SameOdds U G ref roster D eps (flipResidual g u d skip a) (flipResidual g u d skip c) ↔ a = c := by
  rw [sameOdds_iff U G ref roster hU hD he]
  constructor
  · intro h
    let coeff (b : I → Bool) (i : I) : ℝ := if b i then 1 else 0
    have hc : coeff a = coeff c := by
      apply stacked_reads_recover_gains _ (independent_of_selected_minor _ token coordinate hM)
        (fun _ => 0)
      intro t
      have ht := congrFun h t
      rw [signed_flip_residual, signed_flip_residual] at ht
      simpa [coeff] using sub_right_inj.mp ht
    funext i
    have hi := congrFun hc i
    cases ha : a i <;> cases hb : c i <;> simp_all [coeff]
  · rintro rfl
    rfl

end FinalLayerDecoder

/-- Two `576`-dimensional residuals cannot identify `1,536` unrestricted real gains. -/
theorem two_tokens_gain_obstruction {t : ℕ} (ht : t ≤ 2)
    (A : (Fin 1536 → ℝ) →ₗ[ℝ] (Fin (576 * t) → ℝ)) : ¬Function.Injective A := by
  intro h
  have hd := LinearMap.finrank_le_finrank_of_injective h
  simp at hd
  omega

/-- Distinct orientation branches cannot both identify unrestricted gains jointly below
twice the hidden width, even if each branch alone is injective. Both colliding gains
produce a nonzero common stacked write. -/
theorem nonzero_two_branch_collision {n m : ℕ}
    (A B : (Fin n → ℝ) →ₗ[ℝ] (Fin m → ℝ)) (ha : Function.Injective A)
    (hb : Function.Injective B) (hd : m < 2 * n) :
    ∃ x y, x ≠ 0 ∧ y ≠ 0 ∧ A x ≠ 0 ∧ A x = B y := by
  let L : ((Fin n → ℝ) × (Fin n → ℝ)) →ₗ[ℝ] (Fin m → ℝ) :=
    A.comp (LinearMap.fst ℝ _ _) - B.comp (LinearMap.snd ℝ _ _)
  have hnot : ¬ Function.Injective L := by
    intro hi
    have hdim := LinearMap.finrank_le_finrank_of_injective hi
    simp at hdim
    omega
  rw [injective_iff_map_eq_zero] at hnot
  push Not at hnot
  obtain ⟨⟨x, y⟩, hxy, hn⟩ := hnot
  have hEq : A x = B y := sub_eq_zero.mp hxy
  have hx : x ≠ 0 := by
    rintro rfl
    have hy : y = 0 := hb (by simpa using hEq.symm)
    exact hn (by simp [hy])
  have hax : A x ≠ 0 := fun eq => hx (ha (by simpa using eq))
  exact ⟨x, y, hx, fun hy => hax (by simp [hEq, hy]), hax, hEq⟩

/-- For `1,536` neurons and `576` residual coordinates, even five literal inputs leave
a branch ambiguity (or a gain collision on an individual branch). -/
theorem five_tokens_joint_obstruction {t : ℕ} (ht : t ≤ 5)
    (A B : (Fin 1536 → ℝ) →ₗ[ℝ] (Fin (576 * t) → ℝ)) :
    ¬Function.Injective A ∨ ¬Function.Injective B ∨
    ∃ x y, x ≠ 0 ∧ y ≠ 0 ∧ A x ≠ 0 ∧ A x = B y := by
  by_cases ha : Function.Injective A
  · by_cases hb : Function.Injective B
    · exact Or.inr (Or.inr (nonzero_two_branch_collision A B ha hb (by omega)))
    · exact Or.inr (Or.inl hb)
  · exact Or.inl ha

end FinalLayerGainIdentification

/-! ## Section 14: Continuous Mixtures of Stored Tied Embeddings Identify One Changed Native MLP -/

section VocabularyMixtureIdentification

open Filter Set
noncomputable section

/-- The convex-hull probe convention is exactly the image of the probability
simplex under the weighted sum of the listed stored embeddings. -/
theorem hull_eq_probability_mixtures {E T : Type*} [AddCommGroup E] [Module ℝ E] [Fintype T]
    (e : T → E) : convexHull ℝ (Set.range e) =
      (fun α : T → ℝ => ∑ i, α i • e i) '' stdSimplex ℝ T := by
  classical
  let B : (T → ℝ) →ₗ[ℝ] E := ∑ i, (LinearMap.proj (R := ℝ) i).smulRight (e i)
  have hB (z : T → ℝ) : B z = ∑ i, z i • e i := by simp [B, LinearMap.sum_apply]
  rw [show (fun z : T → ℝ => ∑ i, z i • e i) = ⇑B from funext fun z => (hB z).symm]
  rw [← convexHull_rangle_single_eq_stdSimplex, LinearMap.image_convexHull, ← Set.range_comp]
  congr 2
  funext i
  simp [Function.comp_apply, hB, Pi.single_apply, ite_smul]

/-- An affinely spanning probe hull determines a globally analytic observable. -/
theorem eq_of_vocabulary_hull {E F : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    [FiniteDimensional ℝ E] [NormedAddCommGroup F] [NormedSpace ℝ F]
    (s : Set E) (hs : affineSpan ℝ s = ⊤) (f g : E → F)
    (hf : AnalyticOnNhd ℝ f univ) (hg : AnalyticOnNhd ℝ g univ)
    (h : EqOn f g (convexHull ℝ s)) : f = g := by
  obtain ⟨x, hx⟩ := interior_convexHull_nonempty_iff_affineSpan_eq_top.mpr hs
  apply hf.eq_of_eventuallyEq hg (z₀ := x)
  exact Filter.mem_of_superset (mem_interior_iff_mem_nhds.mp hx) h

section TiedSimplex

variable {E V L J : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

omit [NormedAddCommGroup E] [InnerProductSpace ℝ E] in
/-- The input vectors whose logits furnish the selected contrasts, together with
the reference vector. A token mixture is a point of their convex hull. -/
def selectedEmbeddings (w : V → E) (ref : V) (roster : Finset V) : Set E :=
  insert (w ref) (w '' (roster : Set V))

/-- Tying makes the same output contrast test certify a full-dimensional input
simplex or hull. Distinct vocabulary indices may have coincident embeddings. -/
theorem tied_contrasts_span [FiniteDimensional ℝ E] (w : V → E) (U : V → E →ₗ[ℝ] ℝ)
    (htie : ∀ i x, U i x = inner ℝ (w i) x) (ref : V) (roster : Finset V)
    (hU : ∀ x y : E, (∀ i ∈ roster, U i x - U ref x = U i y - U ref y) → x = y) :
    affineSpan ℝ (selectedEmbeddings w ref roster) = ⊤ := by
  let T := selectedEmbeddings w ref roster
  have href : w ref ∈ T := Set.mem_insert _ _
  apply (AffineSubspace.affineSpan_eq_top_iff_vectorSpan_eq_top_of_nonempty ℝ E E ⟨_, href⟩).mpr
  apply Submodule.orthogonal_eq_bot_iff.mp
  apply le_antisymm _ bot_le
  intro x hx
  change x = 0
  apply hU x 0
  intro i hi
  have hwi : w i ∈ T := Set.mem_insert_of_mem _ ⟨i, hi, rfl⟩
  have hdiff : w i - w ref ∈ vectorSpan ℝ T := vsub_mem_vectorSpan ℝ hwi href
  have hzero := (Submodule.mem_orthogonal _ x).mp hx _ hdiff
  simpa only [htie, inner_sub_left, inner_zero_right, sub_zero] using hzero

private theorem rms_analytic (D eps : ℝ) (hD : 0 < D) (he : 0 < eps) :
    ContDiff ℝ ω (normVec (E := E) D eps) := by
  unfold normVec
  apply ContDiff.smul _ contDiff_id
  apply ContDiff.inv _ (fun x => (normScale_pos hD he x).ne')
  unfold normScale
  exact (contDiff_const.add ((contDiff_norm_sq ℝ).div_const D)).sqrt (by intro x; positivity)

private theorem write_analytic {I : Type*} [Fintype I] (g a : I → E →L[ℝ] ℝ) (d : I → E) :
    ContDiff ℝ ω (write g a d) := by
  unfold write silu
  fun_prop (disch := intros; positivity)

private theorem residual_analytic {I : Type*} [Fintype I] (g a : I → E →L[ℝ] ℝ)
    (d : I → E) (Γ : E →L[ℝ] E) (D eps : ℝ) (hD : 0 < D) (he : 0 < eps) :
    ContDiff ℝ ω (fun x => x + write g a d (Γ (normVec D eps x))) :=
  contDiff_id.add ((write_analytic g a d).comp (Γ.contDiff.comp (rms_analytic D eps hD he)))

private theorem attention_analytic (A Γ : E →L[ℝ] E) (D eps : ℝ) (hD : 0 < D) (he : 0 < eps) :
    ContDiff ℝ ω (fun x => x + A (Γ (normVec D eps x))) :=
  contDiff_id.add (A.contDiff.comp (Γ.contDiff.comp (rms_analytic D eps hD he)))

variable (n : L → ℕ) (A Γa Γm : L → E →L[ℝ] E)
variable (g a : (l : L) → Fin (n l) → E →L[ℝ] ℝ) (d : (l : L) → Fin (n l) → E)
variable (D eps : ℝ) (hD : 0 < D) (he : 0 < eps)
include hD he

private theorem frozen_analytic (s : List L) :
    ContDiff ℝ ω (frozenSlice n A Γa Γm g a d D eps s) := by
  induction s with
  | nil => exact contDiff_id
  | cons i tail ih =>
    exact ih.comp ((residual_analytic (g i) (a i) (d i) (Γm i) D eps hD he).comp
      (attention_analytic (A i) (Γa i) D eps hD he))

/-- The concrete frozen decoder needs neither a near-zero assumption on the queries
nor a separate analyticity assumption. Continuous mixtures of just the tied
contrast roster and reference suffice, with arbitrary competing hidden width. -/
theorem tied_mixture_odds_iff_native_write [FiniteDimensional ℝ E] [CompleteSpace E] [Fintype J]
    [Fintype V] [Nonempty V]
    (hJ : ∀ i, Function.Bijective (ContinuousLinearMap.id ℝ E + (Real.sqrt eps)⁻¹ • (A i).comp (Γa i)))
    (pre post : List L) (l : L) (g' a' : J → E →L[ℝ] ℝ) (d' : J → E)
    (w : V → E) (U : V → E →ₗ[ℝ] ℝ) (htie : ∀ i x, U i x = inner ℝ (w i) x)
    (ref : V) (roster : Finset V)
    (hU : ∀ x y : E, (∀ i ∈ roster, U i x - U ref x = U i y - U ref y) → x = y)
    (G : E ≃ₗ[ℝ] E) (Df ef : ℝ) (hDf : 0 < Df) (hef : 0 < ef) :
    let P := beforeMLP n A Γa Γm g a d D eps pre l
    let S := frozenSlice n A Γa Γm g a d D eps post
    let R := terminalOdds U ref roster G Df ef
    EqOn (observation P S R (Γm l) D eps (g l) (a l) (d l)) (observation P S R (Γm l) D eps g' a' d')
      (convexHull ℝ (selectedEmbeddings w ref roster)) ↔
      ∀ x, write (g l) (a l) (d l) (Γm l x) = write g' a' d' (Γm l x) := by
  intro P S R
  constructor
  · intro h
    have hR : Function.Injective R := by
      intro x y hxy
      exact (odds_roster_eq_iff U ref roster hU G Df ef hDf hef x y).mp
        (fun i hi => congrFun hxy ⟨i, hi⟩)
    have hp : ContDiff ℝ ω P := (attention_analytic (A l) (Γa l) D eps hD he).comp
      (frozen_analytic n A Γa Γm g a d D eps hD he pre)
    have hs := frozen_analytic n A Γa Γm g a d D eps hD he post
    let left := observation P S id (Γm l) D eps (g l) (a l) (d l)
    let right := observation P S id (Γm l) D eps g' a' d'
    have hleft : ContDiff ℝ ω left :=
      hs.comp ((residual_analytic (g l) (a l) (d l) (Γm l) D eps hD he).comp hp)
    have hright : ContDiff ℝ ω right :=
      hs.comp ((residual_analytic g' a' d' (Γm l) D eps hD he).comp hp)
    have heq := eq_of_vocabulary_hull _ (tied_contrasts_span w U htie ref roster hU) left right
      hleft.analyticOnNhd hright.analyticOnNhd (fun x hx => hR (h hx))
    apply (frozen_decoder_odds_iff_write n A Γa Γm g a d D eps hD he hJ pre post l g' a' d'
      U ref roster hU G Df ef hDf hef).mp
    exact Eventually.of_forall fun x => congrArg R (congrFun heq x)
  · intro h x _
    simp only [observation, h]

end TiedSimplex
end
end VocabularyMixtureIdentification

/-! ## Section 15: A Finite Hard-Token Vocabulary Can Hide an Exact Native MLP Change -/

section LiteralVocabularyObstruction

open Matrix
noncomputable section

private abbrev Coeff (k d : ℕ) := (i : Fin k) × Fin (d - i.val)
private abbrev CoordVec (d : ℕ) := Fin d → ℝ

private def coefficient {k d : ℕ} (i : Fin k) (j : Fin d) : (Coeff k d → ℝ) →ₗ[ℝ] ℝ :=
  if h : i.val ≤ j.val then LinearMap.proj (R := ℝ) (φ := fun _ => ℝ)
    ⟨i, ⟨j.val - i.val, by omega⟩⟩ else 0

private def row {k d : ℕ} (c : Coeff k d → ℝ) (i : Fin k) (j : Fin d) := coefficient i j c

private def bilin {k d : ℕ} (hkd : k ≤ d) (c : Coeff k d → ℝ) (x y : CoordVec d) :=
  ∑ i, x (Fin.castLE hkd i) * dotProduct (row c i) y

private def sampleMap {k d m : ℕ} (hkd : k ≤ d) (x : Fin m → CoordVec d) :
    (Coeff k d → ℝ) →ₗ[ℝ] (Fin m → ℝ) :=
  LinearMap.pi fun l => ∑ i : Fin k, ∑ j : Fin d,
    (x l (Fin.castLE hkd i) * x l j) • coefficient i j

private theorem sample_eq {k d m : ℕ} (hkd : k ≤ d) (x : Fin m → CoordVec d)
    (c : Coeff k d → ℝ) (l : Fin m) :
    sampleMap hkd x c l = bilin hkd c (x l) (x l) := by
  simp only [sampleMap, LinearMap.pi_apply, LinearMap.sum_apply, LinearMap.smul_apply,
    smul_eq_mul, bilin, dotProduct, row, Finset.mul_sum]
  exact Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => by ring

private theorem coeff_zero_of_diagonal_zero {k d : ℕ} (hkd : k ≤ d) (c : Coeff k d → ℝ)
    (hc : ∀ x, bilin hkd c x x = 0) : c = 0 := by
  classical
  have skew (x y : CoordVec d) : bilin hkd c x y + bilin hkd c y x = 0 := by
    have hadd : bilin hkd c (x + y) (x + y) =
        (bilin hkd c x x + bilin hkd c x y) + (bilin hkd c y x + bilin hkd c y y) := by
      simp only [bilin, Pi.add_apply, dotProduct_add, add_mul, mul_add, Finset.sum_add_distrib]
      abel
    rw [hc, hc, hc, zero_add, add_zero] at hadd
    exact hadd.symm
  have read (i : Fin k) (j : Fin d) :
      bilin hkd c (Pi.single (Fin.castLE hkd i) 1) (Pi.single j 1) = row c i j := by
    simp [bilin, Pi.single_apply, ite_mul]
  funext p
  obtain ⟨i, t⟩ := p
  change c ⟨i, t⟩ = 0
  let j : Fin d := ⟨i.val + t.val, by omega⟩
  have hval : row c i j = c ⟨i, t⟩ := by
    simp [row, coefficient, j, LinearMap.proj_apply]
  by_cases hzero : t.val = 0
  · have he : j = Fin.castLE hkd i := Fin.ext (by simp [j, hzero])
    have h := (read i j).symm.trans (by rw [he, hc])
    exact hval.symm.trans h
  · have ht : i.val < j.val := by dsimp [j]; omega
    have back : bilin hkd c (Pi.single j 1) (Pi.single (Fin.castLE hkd i) 1) = 0 := by
      apply Finset.sum_eq_zero
      intro l _
      rw [dotProduct_single_one]
      by_cases he : Fin.castLE hkd l = j
      · have hlt : ¬l.val ≤ (Fin.castLE hkd i).val := by
          have hle := congrArg Fin.val he
          change l.val = j.val at hle
          change ¬l.val ≤ i.val
          omega
        simp only [row, coefficient, dif_neg hlt, LinearMap.zero_apply, mul_zero]
      · simp [he]
    have h := skew (Pi.single (Fin.castLE hkd i) 1) (Pi.single j 1)
    simpa only [read, hval, back, add_zero] using h

/-- No finite hard-feature roster shorter than the triangular coefficient dimension
can detect all perturbations from `k` gate/up products. The witness is a genuinely
nonzero polynomial on the whole input space. -/
theorem exists_invisible_quadratic {k d m : ℕ} (hkd : k ≤ d)
    (hm : m < ∑ i : Fin k, (d - i.val)) (x : Fin m → CoordVec d) :
    ∃ a : Fin k → CoordVec d,
      (∀ l, ∑ i : Fin k, x l (Fin.castLE hkd i) * dotProduct (a i) (x l) = 0) ∧
      ∃ y : CoordVec d, ∑ i : Fin k, y (Fin.castLE hkd i) * dotProduct (a i) y ≠ 0 := by
  classical
  have hnon : ¬Function.Injective (sampleMap hkd x) := by
    intro hi
    have hdim := LinearMap.finrank_le_finrank_of_injective hi
    simp only [Module.finrank_fintype_fun_eq_card, Fintype.card_fin, Coeff, Fintype.card_sigma] at hdim
    omega
  rw [Function.Injective] at hnon
  push Not at hnon
  obtain ⟨a, b, he, hne⟩ := hnon
  let c := a - b
  have hc : c ≠ 0 := sub_ne_zero.mpr hne
  have hz : sampleMap hkd x c = 0 := by simp [c, map_sub, he]
  refine ⟨row c, fun l => (sample_eq hkd x c l).symm.trans (congrFun hz l), ?_⟩
  by_contra! hall
  exact hc (coeff_zero_of_diagonal_zero hkd c hall)

/-- No fixed finite set of real inputs determines a scalar `SwiGLU` with unrestricted
width, even with every gate on one positive ray and every up row fixed. -/
theorem finite_scalar_probes_ambiguous {m : ℕ} (x : Fin m → ℝ) :
    ∃ c : Fin (m + 1) → ℝ,
      (∀ l, ∑ i, c i * x l * silu (((i.val : ℝ) + 1) * x l) = 0) ∧
      ∃ y : ℝ, ∑ i, c i * y * silu (((i.val : ℝ) + 1) * y) ≠ 0 := by
  let P : (Fin (m + 1) → ℝ) →ₗ[ℝ] (Fin m → ℝ) := LinearMap.pi fun l =>
    ∑ i : Fin (m + 1), (x l * silu (((i.val : ℝ) + 1) * x l)) • LinearMap.proj (R := ℝ) i
  have hnot : ¬Function.Injective P := by
    intro hi
    have hdim := LinearMap.finrank_le_finrank_of_injective hi
    simp at hdim
  rw [Function.Injective] at hnot
  push Not at hnot
  obtain ⟨v, w, he, hne⟩ := hnot
  let c := v - w
  have hc : c ≠ 0 := sub_ne_zero.mpr hne
  have hp : P c = 0 := by simp [c, map_sub, he]
  refine ⟨c, fun l => ?_, ?_⟩
  · have := congrFun hp l
    simpa [P, LinearMap.sum_apply, mul_comm, mul_assoc, mul_left_comm] using this
  · by_contra! hall
    let gate (i : Fin (m + 1)) : Module.Dual ℝ ℝ := ((i.val : ℝ) + 1) • LinearMap.id
    let atom (i : Fin (m + 1)) : Module.Dual ℝ ℝ := c i • LinearMap.id
    have val (i : Fin (m + 1)) : gate i 1 = (i.val : ℝ) + 1 := by simp [gate]
    have hg (i : Fin (m + 1)) : gate i ≠ 0 := by
      intro hz
      have h := val i
      rw [hz, LinearMap.zero_apply] at h
      have hpos : 0 < (i.val : ℝ) + 1 := by positivity
      linarith
    have hd (i j : Fin (m + 1)) (hij : i ≠ j) : gate i ≠ gate j ∧ gate i ≠ -gate j := by
      constructor
      · intro h
        have hh := LinearMap.congr_fun h 1
        rw [val, val] at hh
        exact hij (Fin.ext (by exact_mod_cast add_right_cancel hh))
      · intro h
        have hh := LinearMap.congr_fun h 1
        rw [val, LinearMap.neg_apply, val] at hh
        have hi : (0 : ℝ) ≤ i.val := by positivity
        have hj : (0 : ℝ) ≤ j.val := by positivity
        linarith
    have hzero (y : ℝ) : signedWrite gate atom (fun _ => 0) y = 0 := by
      simpa [signedWrite, gate, atom] using hall y
    have alleq := ((signedWrite_eq_zero_iff gate atom (fun _ => 0) hg hd).mp hzero).1
    apply hc
    funext i
    simpa [atom] using LinearMap.congr_fun (alleq i) 1

section Realization
variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

private theorem pair_write {k : ℕ} (g a : Fin k → E →L[ℝ] ℝ) (v : E) (x : E) :
    write (Sum.elim g (fun i => -g i)) (Sum.elim a a)
      (Sum.elim (fun _ : Fin k => v) (fun _ : Fin k => -v)) x =
      (∑ i, g i x * a i x) • v := by
  simp only [write, Fintype.sum_sum_type, Sum.elim_inl, Sum.elim_inr,
    smul_neg, ← Finset.sum_add_distrib, Finset.sum_smul, ← sub_eq_add_neg, ← sub_smul]
  apply Finset.sum_congr rfl
  intro i _
  change (a i x * silu (g i x) - a i x * silu (-(g i x))) • v = _
  rw [← mul_sub, silu_sub_neg, mul_comm]

/-- The null polynomial itself is an added native vector write with exactly `2k`
available hidden rows. The fixed nonzero output direction is arbitrary. -/
theorem invisible_raw_pairs {k d m : ℕ} (hkd : k ≤ d) (hm : m < ∑ i : Fin k, (d - i.val))
    (coord : E ≃L[ℝ] CoordVec d) (v : E) (hv : v ≠ 0) (x : Fin m → E) :
    ∃ (g a : (Fin k ⊕ Fin k) → E →L[ℝ] ℝ) (down : (Fin k ⊕ Fin k) → E),
      (∀ l, write g a down (x l) = 0) ∧ ∃ y, write g a down y ≠ 0 := by
  obtain ⟨rows, hrows, y, hy⟩ := exists_invisible_quadratic hkd hm (fun l => coord (x l))
  let proj (j : Fin d) := (ContinuousLinearMap.proj (R := ℝ) (φ := fun _ : Fin d => ℝ) j).comp
    coord.toContinuousLinearMap
  let g (i : Fin k) := proj (Fin.castLE hkd i)
  let a (i : Fin k) := ∑ j, rows i j • proj j
  have ha (i : Fin k) (z : E) : a i z = dotProduct (rows i) (coord z) := by
    simp [a, proj, dotProduct]
  refine ⟨Sum.elim g (fun i => -g i), Sum.elim a a,
    Sum.elim (fun _ : Fin k => v) (fun _ : Fin k => -v), fun l => ?_, coord.symm y, ?_⟩
  · rw [pair_write]
    simp only [ha, g, proj, ContinuousLinearMap.comp_apply, ContinuousLinearMap.proj_apply,
      ContinuousLinearEquiv.coe_coe, hrows, zero_smul]
  · rw [pair_write]
    simpa only [ha, g, proj, ContinuousLinearMap.comp_apply, ContinuousLinearMap.proj_apply,
      ContinuousLinearEquiv.coe_coe, ContinuousLinearEquiv.apply_symm_apply, smul_ne_zero_iff] using
      (show (∑ i : Fin k, y (Fin.castLE hkd i) * dotProduct (rows i) y) ≠ 0 ∧ v ≠ 0 from ⟨hy, hv⟩)

/-- Append the witness without changing any existing gate, up row, or down column. -/
theorem write_append {I T : Type*} [Fintype I] [Fintype T]
    (g a : I → E →L[ℝ] ℝ) (d₀ : I → E) (g' a' : T → E →L[ℝ] ℝ) (d' : T → E) (x : E) :
    write (Sum.elim g g') (Sum.elim a a') (Sum.elim d₀ d') x =
      write g a d₀ x + write g' a' d' x := by
  simp [write, Fintype.sum_sum_type]

end Realization

section NativeVocabulary
variable {E L : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
variable [FiniteDimensional ℝ E] [CompleteSpace E]

/-- The exact triangular roster count used by the `576`-dimensional, `49,152`-token
case. All `93` signed gate pairs need at most `186` additional hidden neurons. -/
theorem native_roster_counts :
    (∑ i : Fin 93, (576 - i.val)) = 49290 ∧ Fintype.card (Fin 93 ⊕ Fin 93) = 186 := by
  constructor
  · decide
  · simp

/-- For any reference MLP of dimensional shape `d = 576, V = 49,152`, some extension by `186`
native neurons leaves every literal one-token output unchanged, yet differs on
a continuous mixture of the selected tied embeddings. The pre-existing neurons
are kept verbatim in the left summand. -/
theorem literal_49152_equal_mixture_different
    (coord : E ≃L[ℝ] CoordVec 576) (v : E) (hv : v ≠ 0)
    (n : L → ℕ) (A Γa Γm : L → E →L[ℝ] E)
    (g a : (l : L) → Fin (n l) → E →L[ℝ] ℝ) (d₀ : (l : L) → Fin (n l) → E)
    (D eps : ℝ) (hD : 0 < D) (he : 0 < eps)
    (hJ : ∀ i, Function.Bijective (ContinuousLinearMap.id ℝ E + (Real.sqrt eps)⁻¹ • (A i).comp (Γa i)))
    (pre post : List L) (l : L) (hsurj : Function.Surjective (Γm l))
    (w : Fin 49152 → E) (U : Fin 49152 → E →ₗ[ℝ] ℝ)
    (htie : ∀ i x, U i x = inner ℝ (w i) x) (ref : Fin 49152) (roster : Finset (Fin 49152))
    (hU : ∀ x y : E, (∀ i ∈ roster, U i x - U ref x = U i y - U ref y) → x = y)
    (G : E ≃ₗ[ℝ] E) (Df ef : ℝ) (hDf : 0 < Df) (hef : 0 < ef) :
    let P := beforeMLP n A Γa Γm g a d₀ D eps pre l
    let S := frozenSlice n A Γa Γm g a d₀ D eps post
    let R := terminalOdds U ref roster G Df ef
    ∃ (ge ae : (Fin 93 ⊕ Fin 93) → E →L[ℝ] ℝ) (de : (Fin 93 ⊕ Fin 93) → E),
      let gg := Sum.elim (g l) ge
      let aa := Sum.elim (a l) ae
      let dd := Sum.elim (d₀ l) de
      (∀ i, observation P S id (Γm l) D eps (g l) (a l) (d₀ l) (w i) =
        observation P S id (Γm l) D eps gg aa dd (w i)) ∧
      ∃ z ∈ convexHull ℝ (selectedEmbeddings w ref roster),
        observation P S R (Γm l) D eps (g l) (a l) (d₀ l) z ≠ observation P S R (Γm l) D eps gg aa dd z := by
  classical
  intro P S R
  let xs (i : Fin 49152) := Γm l (normVec D eps (P (w i)))
  obtain ⟨ge, ae, de, heq, y, hy⟩ := invisible_raw_pairs (k := 93) (by decide : 93 ≤ 576)
    (by rw [native_roster_counts.1]; decide : 49152 < ∑ i : Fin 93, (576 - i.val)) coord v hv xs
  refine ⟨ge, ae, de, ?_⟩
  intro gg aa dd
  refine ⟨fun i => ?_, ?_⟩
  · have hx := heq i
    simp only [xs] at hx
    simp only [observation, gg, aa, dd, write_append, hx, add_zero]
  · by_contra! hall
    have hfun := (tied_mixture_odds_iff_native_write n A Γa Γm g a d₀ D eps hD he hJ pre post l
      gg aa dd w U htie ref roster hU G Df ef hDf hef).mp (fun x hx => hall x hx)
    obtain ⟨z, hz⟩ := hsurj y
    have h := hfun z
    rw [hz, show write gg aa dd y = write (g l) (a l) (d₀ l) y + write ge ae de y from write_append ..] at h
    exact hy (add_eq_left.mp h.symm)

end NativeVocabulary

end
end LiteralVocabularyObstruction

/-! ## Section 16: Finite Gate-Moment Probe Dimension Bounds & Multi-Radical Splitting Certificates -/

section FiniteGateMomentProbesAndRadicals

/-- A family of continuous amplitudes is identifiable through a design with independent columns. -/
theorem all_amplitudes_distinguished {ι κ : Type*} [Fintype ι] (v : ι → κ → ℝ)
    (hv : LinearIndependent ℝ v) (s t : ι → ℝ) :
    (∀ k, ∑ i, s i * v i k = ∑ i, t i * v i k) ↔ s = t := by
  constructor
  · intro h
    apply funext
    apply Fintype.linearIndependent_iffₛ.mp hv
    ext k
    simpa [Finset.sum_apply] using h k
  · rintro rfl k
    rfl

/-- The continuous coefficient count cannot exceed the number of scalar read coordinates. -/
theorem insufficient_vector_reads {n m q : ℕ} (v : Fin n → Fin m × Fin q → ℝ)
    (h : m * q < n) : ¬ LinearIndependent ℝ v := by
  intro hi
  have hn := hi.fintype_card_le_finrank
  simp [Module.finrank_fintype_fun_eq_card] at hn
  exact (Nat.not_le_of_lt h) hn

section MultiRadicalCertificate

open MvPolynomial

private abbrev Poly (n : ℕ) := MvPolynomial (Fin n) ℤ
private abbrev ev {K : Type*} [CommRing K] {n : ℕ} (x : Fin n → K) :=
  eval₂Hom (Int.castRingHom K) x

private def rootEval {R K : Type*} [CommRing R] [CommRing K] {a : R} (f : R →+* K)
    (r : K) (hr : r ^ 2 = f a) : QuadraticAlgebra R a 0 →+* K where
  toFun z := f z.re + f z.im * r
  map_zero' := by simp
  map_one' := by change f 1 + f 0 * r = 1; simp
  map_add' z w := by simp; ring
  map_mul' z w := by simp [← hr]; ring

private theorem root_norm {R K : Type*} [CommRing R] [CommRing K] {a : R} (f : R →+* K)
    (r : K) (hr : r ^ 2 = f a) (z : QuadraticAlgebra R a 0) :
    f z.norm = rootEval f r hr z * rootEval f (-r) (by simpa using hr) z := by
  simp [QuadraticAlgebra.norm_def, rootEval, ← hr]
  ring

private abbrev Adjoined (n : ℕ) (a : ℤ) := QuadraticAlgebra (Poly n) (a : Poly n) 0

private noncomputable def adjoinedVars {n : ℕ} (a : ℤ) : Fin (n + 1) → Adjoined n a :=
  Fin.cases ⟨0, 1⟩ (fun i => ⟨X i, 0⟩)

private noncomputable def removeRoot {n : ℕ} (P : Poly (n + 1)) (a : ℤ) : Poly n :=
  (ev (adjoinedVars a) P).norm

private theorem evaluate_adjoined {n : ℕ} (P : Poly (n + 1)) (a : ℤ) {K : Type*} [CommRing K]
    (x : Fin n → K) (r : K) (hr : r ^ 2 = (a : K)) :
    rootEval (ev x) r (by simpa using hr) (ev (adjoinedVars a) P) = ev (Fin.cases r x) P := by
  rw [MvPolynomial.map_eval₂Hom]
  apply MvPolynomial.eval₂Hom_congr _ _ rfl
  · exact Subsingleton.elim _ _
  · funext i
    refine Fin.cases ?_ (fun j => ?_) i <;> simp [adjoinedVars, rootEval, ev]

private theorem evaluate_removeRoot {n : ℕ} (P : Poly (n + 1)) (a : ℤ) {K : Type*} [CommRing K]
    (x : Fin n → K) (r : K) (hr : r ^ 2 = (a : K)) :
    ev x (removeRoot P a) = ev (Fin.cases r x) P * ev (Fin.cases (-r) x) P := by
  unfold removeRoot
  rw [root_norm (ev x) r (by simpa using hr), evaluate_adjoined P a x r hr,
    evaluate_adjoined P a x (-r) (by simpa using hr)]

private theorem cast_constant_polynomial {K : Type*} [CommRing K] (P : Poly 0) (x : Fin 0 → K) :
    ((ev (Fin.elim0 : Fin 0 → ℤ) P : ℤ) : K) = ev x P := by
  change (Int.castRingHom K) (ev _ P) = _
  rw [MvPolynomial.map_eval₂Hom]
  apply MvPolynomial.eval₂Hom_congr _ _ rfl
  · exact Subsingleton.elim _ _
  · exact Subsingleton.elim _ _

/-- A nonzero evaluation at every residue sign forces a nonzero evaluation at every real
tuple with the indicated squares, for any finite number of integer radicands. -/
theorem all_signs_certificate {n : ℕ} (P : MvPolynomial (Fin n) ℤ) (a : Fin n → ℤ)
    {p : ℕ} [Fact p.Prime] (s : Fin n → ZMod p) (x : Fin n → ℝ)
    (hs : ∀ i, s i ^ 2 = (a i : ZMod p)) (hx : ∀ i, x i ^ 2 = (a i : ℝ))
    (h : ∀ b : Fin n → Bool, eval₂Hom (Int.castRingHom (ZMod p))
      (fun i => if b i then s i else -s i) P ≠ 0) :
    eval₂Hom (Int.castRingHom ℝ) x P ≠ 0 := by
  induction n with
  | zero =>
    let z : ℤ := ev (Fin.elim0 : Fin 0 → ℤ) P
    have hmod : (z : ZMod p) ≠ 0 := by
      rw [show (z : ZMod p) = _ from cast_constant_polynomial P (fun i => if true then s i else -s i)]
      exact h (fun _ => true)
    rw [← cast_constant_polynomial P x]
    exact_mod_cast (fun hz : z = 0 => hmod (by simp [hz]))
  | succ n ih =>
    let y := fun i : Fin n => x i.succ
    let t := fun i : Fin n => s i.succ
    let c := fun i : Fin n => a i.succ
    let Q := removeRoot P (a 0)
    have hmod (b : Fin n → Bool) : ev (fun i => if b i then t i else -t i) Q ≠ 0 := by
      rw [show Q = removeRoot P (a 0) from rfl, evaluate_removeRoot _ _ _ (s 0) (hs 0)]
      apply mul_ne_zero
      · convert h (Fin.cases true b) using 2
        apply congrArg (eval₂Hom (Int.castRingHom (ZMod p)))
        funext i
        exact Fin.cases (by simp) (fun j => by simp [t]) i
      · convert h (Fin.cases false b) using 2
        apply congrArg (eval₂Hom (Int.castRingHom (ZMod p)))
        funext i
        exact Fin.cases (by simp) (fun j => by simp [t]) i
    have hn : ev y Q ≠ 0 := ih Q c t y (fun i => hs i.succ) (fun i => hx i.succ) hmod
    have hsplit := evaluate_removeRoot P (a 0) y (x 0) (hx 0)
    change ev y Q = _ at hsplit
    have hfirst : ev (Fin.cases (x 0) y) P ≠ 0 := left_ne_zero_of_mul (hsplit ▸ hn)
    have hxy : Fin.cases (x 0) y = x := funext (fun i => Fin.cases rfl (fun _ => rfl) i)
    simpa only [hxy] using hfirst

/-- Three radicands give the eight residue sign evaluations used for a fixed
minor of three stacked token-moment matrices. -/
theorem three_radical_certificate (P : MvPolynomial (Fin 3) ℤ) (a : Fin 3 → ℤ)
    {p : ℕ} [Fact p.Prime] (s : Fin 3 → ZMod p) (x : Fin 3 → ℝ)
    (hs : ∀ i, s i ^ 2 = (a i : ZMod p)) (hx : ∀ i, x i ^ 2 = (a i : ℝ))
    (h : ∀ b : Fin 3 → Bool, eval₂Hom (Int.castRingHom (ZMod p))
      (fun i => if b i then s i else -s i) P ≠ 0) :
    eval₂Hom (Int.castRingHom ℝ) x P ≠ 0 :=
  all_signs_certificate P a s x hs hx h

/-- Clearing the denominator of a radicand `u / v` replaces its root `r` by `v * r` and
the radicand by `u * v`. The same lemma checks the real and modular specializations. -/
theorem clear_radicand {K : Type*} [Field K] (u v r : K) (hv : v ≠ 0)
    (hr : r ^ 2 = u / v) : (v * r) ^ 2 = u * v := by
  rw [mul_pow, hr]
  field_simp

/-- A common square minor can be formed before or after specialization. All sign
choices refer to the same rows and columns of the integer polynomial matrix. -/
theorem fixed_minor_certificate {n m p : ℕ} [Fact p.Prime]
    (A : Matrix (Fin m) (Fin m) (MvPolynomial (Fin n) ℤ))
    (a : Fin n → ℤ) (s : Fin n → ZMod p) (x : Fin n → ℝ)
    (hs : ∀ i, s i ^ 2 = (a i : ZMod p)) (hx : ∀ i, x i ^ 2 = (a i : ℝ))
    (h : ∀ b : Fin n → Bool, ((eval₂Hom (Int.castRingHom (ZMod p))
      (fun i => if b i then s i else -s i)).mapMatrix A).det ≠ 0) :
    ((eval₂Hom (Int.castRingHom ℝ) x).mapMatrix A).det ≠ 0 := by
  rw [← RingHom.map_det]
  apply all_signs_certificate A.det a s x hs hx
  intro b
  rw [RingHom.map_det]
  exact h b

/-- Inconsistent signs of equal radicals can make a single residue test pass while
the same integer polynomial `X₀ - X₁` is zero at the chosen positive real roots. -/
theorem one_sign_counterexample :
    (3 : ZMod 7) ^ 2 = 2 ∧ (-3 : ZMod 7) ^ 2 = 2 ∧
    (3 : ZMod 7) - (-3) ≠ 0 ∧ Real.sqrt 2 - Real.sqrt 2 = 0 := by
  exact ⟨by decide, by decide, by decide, sub_self _⟩

/-- A split-prime certificate works for any finite number of radicals, with arbitrary dependencies
among their square classes. The same integer polynomial is tested on every modular branch. -/
theorem finite_signed_radical_branches {n : ℕ} (P : MvPolynomial (Fin n) ℤ) (a : Fin n → ℤ)
    {p : ℕ} [Fact p.Prime] (s : Fin n → ZMod p) (x : Fin n → ℝ)
    (hs : ∀ i, s i ^ 2 = (a i : ZMod p)) (hx : ∀ i, x i ^ 2 = (a i : ℝ))
    (h : ∀ b : Fin n → Bool, eval₂Hom (Int.castRingHom (ZMod p))
      (fun i => if b i then s i else -s i) P ≠ 0) :
    eval₂Hom (Int.castRingHom ℝ) x P ≠ 0 :=
  all_signs_certificate P a s x hs hx h

/-- Specialization to the first RMS radicals for three literal input tokens. -/
theorem all_signed_radical_branches (P : MvPolynomial (Fin 3) ℤ) (a : Fin 3 → ℤ)
    {p : ℕ} [Fact p.Prime] (s : Fin 3 → ZMod p) (x : Fin 3 → ℝ)
    (hs : ∀ i, s i ^ 2 = (a i : ZMod p)) (hx : ∀ i, x i ^ 2 = (a i : ℝ))
    (h : ∀ b : Fin 3 → Bool, eval₂Hom (Int.castRingHom (ZMod p))
      (fun i => if b i then s i else -s i) P ≠ 0) :
    eval₂Hom (Int.castRingHom ℝ) x P ≠ 0 :=
  finite_signed_radical_branches P a s x hs hx h

/-- The post-attention linear gain sees the algebraic direction up to a common positive factor. -/
theorem hard_attention_direction {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (A Γ : E →ₗ[ℝ] E) (D eps : ℝ) (hD : 0 < D) (he : 0 < eps) (x : E) :
    Γ (x + A (normVec D eps x)) =
      (normScale D eps x)⁻¹ • Γ ((normScale D eps x) • x + A x) := by
  have h := (normScale_pos hD he x).ne'
  simp [normVec, map_add, smul_add, smul_smul, h]

/-- A nonzero row-wise normalization preserves independence of the moment columns. -/
theorem independent_moments_of_scaling {ι κ : Type*} [Fintype ι] (v : ι → κ → ℝ)
    (c : κ → ℝ) (hc : ∀ k, c k ≠ 0) (h : LinearIndependent ℝ v) :
    LinearIndependent ℝ (fun j k => c k * v j k) := by
  apply Fintype.linearIndependent_iffₛ.mpr
  intro s t he
  apply Fintype.linearIndependent_iffₛ.mp h
  ext k
  have hp := congrFun he k
  simp only [Finset.sum_apply, Pi.smul_apply, smul_eq_mul, mul_left_comm (s _) (c k),
    mul_left_comm (t _) (c k), ← Finset.mul_sum] at hp
  simpa [Finset.sum_apply] using mul_left_cancel₀ (hc k) hp

end MultiRadicalCertificate

end FiniteGateMomentProbesAndRadicals

/-! ## Section 17: Integer-Weight & Ternary Obstructions at the First MLP of a One-Token Decoder -/

section RationalLayerZeroObstruction

open Matrix
noncomputable section

private abbrev Idx (k d : ℕ) := (i : Fin k) × Fin (d - i.val)
private def col {k d : ℕ} (i : Fin k) (t : Fin (d - i.val)) : Fin d := ⟨i.val + t.val, by omega⟩

private theorem integral_kernel {α β : Type*} [Fintype α] [Fintype β]
    (hshort : Fintype.card β < Fintype.card α) (w : β → α → ℚ) :
    ∃ z : α → ℤ, z ≠ 0 ∧ ∀ b, ∑ i, (z i : ℚ) * w b i = 0 := by
  let P : (α → ℚ) →ₗ[ℚ] (β → ℚ) := LinearMap.pi fun b => ∑ i, w b i • LinearMap.proj (R := ℚ) i
  have hni : ¬Function.Injective P := by
    intro hi
    have hdim := LinearMap.finrank_le_finrank_of_injective hi
    simp only [Module.finrank_fintype_fun_eq_card] at hdim
    omega
  rw [Function.Injective] at hni
  push Not at hni
  obtain ⟨u, v, hp, huv⟩ := hni
  let c := u - v
  have hc : c ≠ 0 := sub_ne_zero.mpr huv
  have hPc : P c = 0 := by simp [c, map_sub, hp]
  obtain ⟨den, hden⟩ := IsLocalization.exist_integer_multiples_of_finite (nonZeroDivisors ℤ) c
  choose z hz using hden
  have hcast (i : α) : (z i : ℚ) = (den.val : ℚ) * c i := by
    simpa [Algebra.smul_def] using hz i
  have hden' : (den.val : ℚ) ≠ 0 := by exact_mod_cast (mem_nonZeroDivisors_iff_ne_zero.mp den.prop)
  refine ⟨z, ?_, ?_⟩
  · intro h0
    apply hc
    funext i
    have h := hcast i
    rw [h0] at h
    exact (mul_eq_zero.mp (by simpa using h.symm)).resolve_left hden'
  · intro b
    have hsum : ∑ i, c i * w b i = 0 := by
      simpa [P, LinearMap.sum_apply, mul_comm] using congrFun hPc b
    simp_rw [hcast, mul_assoc, ← Finset.mul_sum, hsum, mul_zero]

private def expand {k d : ℕ} (z : Idx k d → ℤ) (i : Fin k) : Fin d → ℤ :=
  ∑ t : Fin (d - i.val), Pi.single (col i t) (z ⟨i, t⟩)

private theorem expand_read {k d : ℕ} (z : Idx k d → ℤ) (i : Fin k) (t : Fin (d - i.val)) :
    expand z i (col i t) = z ⟨i, t⟩ := by
  have hi : Function.Injective (col (d := d) i) :=
    fun _ _ h => Fin.ext (Nat.add_left_cancel (congrArg Fin.val h))
  simp [expand, Finset.sum_apply, Pi.single_apply, hi.eq_iff]

private theorem expand_lower {k d : ℕ} (z : Idx k d → ℤ) (i : Fin k) (j : Fin d) (hji : j.val < i.val) :
    expand z i j = 0 := by
  simp only [expand, Finset.sum_apply]
  apply Finset.sum_eq_zero
  intro t _
  have hne : j ≠ col i t := fun h => by
    have he := congrArg Fin.val h
    dsimp [col] at he
    omega
  simp [hne]

private theorem expand_form {k d : ℕ} (hkd : k ≤ d) (z : Idx k d → ℤ) (x : CoordVec d) :
    (∑ i : Fin k, x (Fin.castLE hkd i) * dotProduct (fun j => (expand z i j : ℝ)) x) =
    ∑ p : Idx k d, (z p : ℝ) * (x (Fin.castLE hkd p.1) * x (col p.1 p.2)) := by
  classical
  rw [Fintype.sum_sigma]
  apply Finset.sum_congr rfl
  intro i _
  simp only [expand, dotProduct, Finset.sum_apply, Int.cast_sum, Finset.sum_mul, Finset.mul_sum]
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro t _
  simp [Pi.single_apply, apply_ite, ite_mul, mul_left_comm]

/-- The canonical matrix polarization test recovers an upper triangular array:
its symmetric part vanishes only when every array entry vanishes. -/
private theorem triangular_visible {k d : ℕ} (hkd : k ≤ d) (z : Idx k d → ℤ) (hn : z ≠ 0) :
    ∃ y : CoordVec d,
      ∑ i : Fin k, y (Fin.castLE hkd i) * dotProduct (fun j => (expand z i j : ℝ)) y ≠ 0 := by
  classical
  by_contra! hall
  let M : Matrix (Fin d) (Fin d) ℝ := ∑ i : Fin k,
    vecMulVec (Pi.single (Fin.castLE hkd i) 1) (fun j => (expand z i j : ℝ))
  have hm (x : CoordVec d) : dotProduct x (M.mulVec x) = 0 := by
    simpa only [M, sum_mulVec, dotProduct_sum, vecMulVec_mulVec, dotProduct_smul,
      op_smul_eq_smul, smul_eq_mul, dotProduct_single_one, mul_comm] using hall x
  have hM : M + M.transpose = 0 := by
    apply (symmetric_matrix_eq_iff_pair_reads
      (isSymm_add_transpose_self M) Matrix.isSymm_zero).mp
    intro p
    simp only [add_mulVec, dotProduct_add, dotProduct_transpose_mulVec, hm, add_zero,
      zero_mulVec, dotProduct_zero]
  have entry (i : Fin k) (j : Fin d) : M (Fin.castLE hkd i) j = (expand z i j : ℝ) := by
    simp [M, Matrix.sum_apply, vecMulVec_apply, Pi.single_apply, ite_mul]
  apply hn
  funext p
  obtain ⟨i, t⟩ := p
  let j := col i t
  have h := congrArg (fun T : Matrix (Fin d) (Fin d) ℝ => T (Fin.castLE hkd i) j) hM
  simp only [Matrix.add_apply, transpose_apply, Matrix.zero_apply, entry] at h
  by_cases h0 : t.val = 0
  · have he : j = Fin.castLE hkd i := Fin.ext (by simp [j, col, h0])
    have h' : M j (Fin.castLE hkd i) = (expand z i j : ℝ) := he ▸ entry i (Fin.castLE hkd i)
    rw [h', expand_read] at h
    exact_mod_cast (by linarith : (z ⟨i, t⟩ : ℝ) = 0)
  · have ht : i.val < j.val := by dsimp [j, col]; omega
    have hlow : M j (Fin.castLE hkd i) = 0 := by
      simp only [M, Matrix.sum_apply, vecMulVec_apply]
      apply Finset.sum_eq_zero
      intro l _
      by_cases hj : j = Fin.castLE hkd l
      · have hlt : (Fin.castLE hkd i).val < l.val := by simpa [hj] using ht
        simp [expand_lower z l _ hlt]
      · simp [hj]
    rw [hlow, add_zero, expand_read] at h
    exact_mod_cast h

private def momentRows {k d m : ℕ} (hkd : k ≤ d) (e b : Fin m → Fin d → ℚ) (r : Fin m → ℚ)
    (l : Fin m × Bool) (p : Idx k d) : ℚ :=
  let i := Fin.castLE hkd p.1
  let j := col p.1 p.2
  if l.2 then e l.1 i * b l.1 j + b l.1 i * e l.1 j
  else r l.1 * (e l.1 i * e l.1 j) + b l.1 i * b l.1 j

/-- Two rational equations per literal input annihilate a nonzero integer quadratic
at the actual real radical vector, including any subsequent RMS scaling. -/
theorem integer_quadratic_null_on_radical_inputs {k d m : ℕ} (hkd : k ≤ d)
    (hm : 2 * m < ∑ i : Fin k, (d - i.val)) (e b : Fin m → Fin d → ℚ) (r : Fin m → ℚ)
    (hr : ∀ l, 0 < r l) (s : Fin m → ℝ) :
    ∃ a : Fin k → Fin d → ℤ,
      (∀ l, let x : Fin d → ℝ := fun j => s l * ((e l j : ℝ) + (b l j : ℝ) / Real.sqrt (r l : ℝ))
        ∑ i : Fin k, x (Fin.castLE hkd i) * dotProduct (fun j => (a i j : ℝ)) x = 0) ∧
      ∃ y : Fin d → ℝ, ∑ i : Fin k, y (Fin.castLE hkd i) * dotProduct (fun j => (a i j : ℝ)) y ≠ 0 := by
  have hdim : Fintype.card (Fin m × Bool) < Fintype.card (Idx k d) := by
    simpa [Idx, Nat.mul_comm] using hm
  obtain ⟨z, hn, hz⟩ := integral_kernel hdim (momentRows hkd e b r)
  refine ⟨expand z, fun l => ?_, triangular_visible hkd z hn⟩
  intro x
  rw [expand_form]
  let i (p : Idx k d) := Fin.castLE hkd p.1
  let j (p : Idx k d) := col p.1 p.2
  let q := Real.sqrt (r l : ℝ)
  have hpos : 0 < (r l : ℝ) := by exact_mod_cast hr l
  have hq : 0 < q := Real.sqrt_pos.mpr hpos
  have hq2 : q ^ 2 = (r l : ℝ) := Real.sq_sqrt hpos.le
  let diag (p : Idx k d) : ℝ :=
    (r l : ℝ) * ((e l (i p) : ℝ) * e l (j p)) + (b l (i p) : ℝ) * b l (j p)
  let cross (p : Idx k d) : ℝ :=
    (e l (i p) : ℝ) * b l (j p) + (b l (i p) : ℝ) * e l (j p)
  have hdiag : ∑ p, (z p : ℝ) * diag p = 0 := by
    dsimp [diag, i, j]
    exact_mod_cast (show ∑ p, (z p : ℚ) * momentRows hkd e b r (l, false) p = 0 from hz _)
  have hcross : ∑ p, (z p : ℝ) * cross p = 0 := by
    dsimp [cross, i, j]
    exact_mod_cast (show ∑ p, (z p : ℚ) * momentRows hkd e b r (l, true) p = 0 from hz _)
  have lift (u : Fin d) : q * x u = s l * (q * (e l u : ℝ) + (b l u : ℝ)) := by
    change q * (s l * ((e l u : ℝ) + (b l u : ℝ) / q)) = _
    field_simp
  have hterm (p : Idx k d) : (r l : ℝ) * ((z p : ℝ) * (x (i p) * x (j p))) =
      (s l) ^ 2 * ((z p : ℝ) * diag p + q * ((z p : ℝ) * cross p)) := by
    calc
      _ = (z p : ℝ) * ((q * x (i p)) * (q * x (j p))) := by rw [← hq2]; ring
      _ = _ := by rw [lift, lift]; dsimp [diag, cross]; rw [← hq2]; ring
  suffices hzero : (r l : ℝ) * (∑ p, (z p : ℝ) * (x (i p) * x (j p))) = 0 from
    (mul_eq_zero.mp hzero).resolve_left hpos.ne'
  simp_rw [Finset.mul_sum, hterm, ← Finset.mul_sum, Finset.sum_add_distrib, ← Finset.mul_sum,
    hdiag, hcross, mul_zero, add_zero]
  exact mul_zero _

/-- Expand integer coefficients into signed copies of unit-coordinate pairs.
This is a finite network using only entries `-1, 0, 1`; `N` counts pairs, not neurons. -/
theorem signed_unit_silu_realizes_integer_quadratic {k d : ℕ} (hkd : k ≤ d)
    (a : Fin k → Fin d → ℤ) :
    ∃ (N : ℕ) (gate up : Fin N → Fin d) (positive : Fin N → Bool), ∀ x : Fin d → ℝ,
      (∑ i : Fin k, x (Fin.castLE hkd i) * dotProduct (fun j => (a i j : ℝ)) x) =
      ∑ u : Fin N, (if positive u then (1 : ℝ) else -1) * x (up u) *
        (silu (x (gate u)) - silu (-(x (gate u)))) := by
  let T := (p : Fin k × Fin d) × Fin (a p.1 p.2).natAbs
  let e := Fintype.equivFin T
  refine ⟨Fintype.card T, fun u => Fin.castLE hkd (e.symm u).1.1,
    fun u => (e.symm u).1.2, fun u => decide (0 ≤ a (e.symm u).1.1 (e.symm u).1.2), ?_⟩
  intro x
  rw [← e.sum_comp]
  simp only [T, Equiv.symm_apply_apply, silu_sub_neg, decide_eq_true_eq, Fintype.sum_sigma,
    Fintype.sum_prod_type, dotProduct, Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro i _
  apply Finset.sum_congr rfl
  intro j _
  change _ = ∑ _ : Fin (a i j).natAbs,
    (if 0 ≤ a i j then (1 : ℝ) else -1) * x j * x (Fin.castLE hkd i)
  rw [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
  have hv : ((a i j).natAbs : ℝ) = |(a i j : ℝ)| := by
    rw [← Int.cast_natCast, Int.natCast_natAbs, Int.cast_abs]
  rw [hv]
  by_cases h : 0 ≤ a i j
  · rw [if_pos h, abs_of_nonneg (by exact_mod_cast h)]
    ring
  · rw [if_neg h, abs_of_neg (by exact_mod_cast lt_of_not_ge h)]
    ring

section NativeLayerZero

abbrev State (d : ℕ) := EuclideanSpace ℝ (Fin d)

/-- The one-token attention residual followed by the MLP's actual normalization
and gain. The attention value/output composite includes grouped-query replication. -/
def firstFeature {d : ℕ} (A Γa Γm : State d →L[ℝ] State d) (D eps : ℝ) (x : State d) : State d :=
  Γm (normVec D eps (x + A (Γa (normVec D eps x))))

def embedding {d : ℕ} (w : Fin d → ℚ) : State d := WithLp.toLp 2 (fun j => (w j : ℝ))

/-- Stored rational embeddings, gains, and the one-token attention value/output
matrix produce precisely the single-radical coordinates needed by the theorem.
The norm here is the Euclidean norm used by RMS normalization. -/
theorem first_feature_radical_form {d m : ℕ} (w : Fin m → Fin d → ℚ) (D eps : ℚ)
    (hD : 0 < D) (he : 0 < eps)
    (A Γa Γm : State d →L[ℝ] State d) (W : Matrix (Fin d) (Fin d) ℚ) (ga gm : Fin d → ℚ)
    (hA : ∀ y j, A y j = ∑ t, (W j t : ℝ) * y t)
    (hGa : ∀ y j, Γa y j = (ga j : ℝ) * y j) (hGm : ∀ y j, Γm y j = (gm j : ℝ) * y j) :
    ∃ (e b : Fin m → Fin d → ℚ) (r : Fin m → ℚ) (s : Fin m → ℝ),
      (∀ l, 0 < r l) ∧ ∀ l j, firstFeature A Γa Γm D eps (embedding (w l)) j =
        s l * ((e l j : ℝ) + (b l j : ℝ) / Real.sqrt (r l : ℝ)) := by
  let e (l : Fin m) (j : Fin d) := gm j * w l j
  let b (l : Fin m) (j : Fin d) := gm j * ∑ t, W j t * (ga t * w l t)
  let r (l : Fin m) := eps + (∑ j, (w l j) ^ 2) / D
  let z (l : Fin m) := embedding (w l) + A (Γa (normVec D eps (embedding (w l))))
  let s (l : Fin m) := (normScale D eps (z l))⁻¹
  refine ⟨e, b, r, s, fun l => ?_, fun l j => ?_⟩
  · dsimp [r]
    positivity
  · have hr : normScale (D : ℝ) eps (embedding (w l)) = Real.sqrt (r l : ℝ) := by
      simp [normScale, EuclideanSpace.real_norm_sq_eq, r, embedding]
    have hz : Γm (z l) = Γm (embedding (w l)) +
        (Real.sqrt (r l : ℝ))⁻¹ • Γm (A (Γa (embedding (w l)))) := by
      simp [z, normVec, hr]
    change (Γm (normVec D eps (z l))) j = _
    simp only [normVec, map_smul, hz, PiLp.smul_apply, PiLp.add_apply, smul_eq_mul]
    simp only [hGm, hGa, hA, e, b, embedding, Rat.cast_mul, Rat.cast_sum,
      s, div_eq_inv_mul]

private def coordinate {d : ℕ} (j : Fin d) : State d →L[ℝ] ℝ :=
  (ContinuousLinearMap.proj (R := ℝ) (φ := fun _ : Fin d => ℝ) j).comp
    (PiLp.continuousLinearEquiv 2 ℝ (fun _ : Fin d => ℝ)).toContinuousLinearMap

def integerGate {k d : ℕ} (hkd : k ≤ d) : Fin k ⊕ Fin k → State d →L[ℝ] ℝ :=
  Sum.elim (fun i => coordinate (Fin.castLE hkd i)) (fun i => -coordinate (Fin.castLE hkd i))

def integerUp {k d : ℕ} (a : Fin k → Fin d → ℤ) : Fin k ⊕ Fin k → State d →L[ℝ] ℝ :=
  let row := fun i : Fin k => ∑ j, (a i j : ℝ) • coordinate j
  Sum.elim row row

def integerDown {k d : ℕ} (o : Fin d) : Fin k ⊕ Fin k → State d :=
  Sum.elim (fun _ => EuclideanSpace.single o 1) (fun _ => -EuclideanSpace.single o 1)

/-- The two opposite gates and down columns are signed unit vectors. The learned
up row in each pair has exactly the supplied integer coefficients. -/
def pairedIntegerWrite {k d : ℕ} (hkd : k ≤ d) (a : Fin k → Fin d → ℤ) (o : Fin d) :
    State d → State d :=
  write (integerGate hkd) (integerUp a) (integerDown o)

theorem pairedIntegerWrite_eq {k d : ℕ} (hkd : k ≤ d) (a : Fin k → Fin d → ℤ) (o : Fin d)
    (x : State d) :
    pairedIntegerWrite hkd a o x =
      (∑ i : Fin k, x (Fin.castLE hkd i) * dotProduct (fun j => (a i j : ℝ)) x) •
        EuclideanSpace.single o 1 := by
  simp only [pairedIntegerWrite, integerGate, integerUp, integerDown, write,
    Fintype.sum_sum_type, Sum.elim_inl, Sum.elim_inr,
    smul_neg, ← Finset.sum_add_distrib, Finset.sum_smul, ← sub_eq_add_neg, ← sub_smul]
  apply Finset.sum_congr rfl
  intro i _
  have hlin : (∑ j, (a i j : ℝ) • coordinate j) x = dotProduct (fun j => (a i j : ℝ)) x := by
    simp [coordinate, dotProduct]
  change (((∑ j, (a i j : ℝ) • coordinate j) x * silu (x (Fin.castLE hkd i)) -
    (∑ j, (a i j : ℝ) • coordinate j) x * silu (-(x (Fin.castLE hkd i))))) • _ = _
  rw [hlin, ← mul_sub, silu_sub_neg, mul_comm]

/-- An actual raw `SiLU` roster, using signed coordinate gates, coordinate up rows
and signed unit output columns. All stored parameter entries belong to `{-1, 0, 1}`. -/
def ternaryWrite {d N : ℕ} (gate up : Fin N → Fin d) (positive : Fin N → Bool) (o : Fin d) :
    State d → State d :=
  let g := fun i : Fin N => coordinate (gate i)
  let u := fun i : Fin N => coordinate (up i)
  let v := fun i : Fin N => (if positive i then (1 : ℝ) else -1) • EuclideanSpace.single o 1
  write (Sum.elim g (fun i => -g i)) (Sum.elim u u) (Sum.elim v (fun i => -v i))

/-- Expanding the integer up rows gives an equivalent finite ternary raw network
on all real inputs. The pair count depends on the integer coefficient heights. -/
theorem pairedIntegerWrite_eq_ternary {k d : ℕ} (hkd : k ≤ d) (a : Fin k → Fin d → ℤ) (o : Fin d) :
    ∃ (N : ℕ) (gate up : Fin N → Fin d) (positive : Fin N → Bool),
      pairedIntegerWrite hkd a o = ternaryWrite gate up positive o := by
  obtain ⟨N, g, u, sign, h⟩ := signed_unit_silu_realizes_integer_quadratic hkd a
  refine ⟨N, g, u, sign, funext fun x => ?_⟩
  rw [pairedIntegerWrite_eq, h]
  simp only [ternaryWrite, write, Fintype.sum_sum_type, Sum.elim_inl, Sum.elim_inr,
    smul_neg, ← Finset.sum_add_distrib, Finset.sum_smul, ← sub_eq_add_neg, ← sub_smul]
  apply Finset.sum_congr rfl
  intro i _
  change _ = (x (u i) * silu (x (g i)) - x (u i) * silu (-(x (g i)))) •
    ((if sign i then (1 : ℝ) else -1) • EuclideanSpace.single o 1)
  rw [smul_smul, ← mul_sub]
  congr 1
  ring

set_option maxRecDepth 16000 in
theorem integer_roster_counts : (∑ i : Fin 208, (576 - i.val)) = 98280 ∧
    (∑ i : Fin 209, (576 - i.val)) = 98648 ∧ Fintype.card (Fin 209 ⊕ Fin 209) = 418 := by
  exact ⟨by decide, by decide, by simp⟩

/-- Concrete layer-zero dimensions (`d = 576, V = 49,152`): a nonzero `418`-neuron integer write
can be appended to any fixed reference MLP and is zero on all `49,152` literal MLP inputs. -/
theorem integer_418_invisible_at_first_mlp
    (w : Fin 49152 → Fin 576 → ℚ) (D eps : ℚ) (hD : 0 < D) (he : 0 < eps)
    (A Γa Γm : State 576 →L[ℝ] State 576) (W : Matrix (Fin 576) (Fin 576) ℚ) (ga gm : Fin 576 → ℚ)
    (hA : ∀ y j, A y j = ∑ t, (W j t : ℝ) * y t)
    (hGa : ∀ y j, Γa y j = (ga j : ℝ) * y j) (hGm : ∀ y j, Γm y j = (gm j : ℝ) * y j)
    (o : Fin 576) : ∃ a : Fin 209 → Fin 576 → ℤ,
      (∀ l, pairedIntegerWrite (by decide) a o (firstFeature A Γa Γm D eps (embedding (w l))) = 0) ∧
      ∃ y, pairedIntegerWrite (by decide) a o y ≠ 0 := by
  obtain ⟨e, b, r, s, hr, hx⟩ := first_feature_radical_form w D eps hD he A Γa Γm W ga gm hA hGa hGm
  obtain ⟨a, ha, y, hy⟩ := integer_quadratic_null_on_radical_inputs (by decide : 209 ≤ 576)
    (by rw [integer_roster_counts.2.1]; decide : 2 * 49152 < ∑ i : Fin 209, (576 - i.val))
    e b r hr s
  refine ⟨a, fun l => ?_, WithLp.toLp 2 y, ?_⟩
  · rw [pairedIntegerWrite_eq]
    have h := ha l
    change (∑ i : Fin 209, firstFeature A Γa Γm D eps (embedding (w l)) (Fin.castLE _ i) *
      dotProduct (fun j => (a i j : ℝ)) (fun j => firstFeature A Γa Γm D eps (embedding (w l)) j)) • _ = 0
    simp only [hx, h, zero_smul]
  · rw [pairedIntegerWrite_eq]
    exact smul_ne_zero hy (by simp)

/-- Appending the `418` integer-valued rows to the first MLP preserves the terminal
residual on all literal tokens and changes selected next-token odds on a tied
embedding mixture. The same added write has a finite ternary realization. -/
theorem integer_418_first_layer_end_to_end {L : Type*}
    (n : L → ℕ) (A Γa Γm : L → State 576 →L[ℝ] State 576)
    (g a : (l : L) → Fin (n l) → State 576 →L[ℝ] ℝ) (d₀ : (l : L) → Fin (n l) → State 576)
    (D eps : ℚ) (hD : 0 < D) (he : 0 < eps)
    (hJ : ∀ i, Function.Bijective (ContinuousLinearMap.id ℝ (State 576) +
      (Real.sqrt eps)⁻¹ • (A i).comp (Γa i)))
    (l : L) (post : List L) (hsurj : Function.Surjective (Γm l))
    (W : Matrix (Fin 576) (Fin 576) ℚ) (ga gm : Fin 576 → ℚ)
    (hA : ∀ y j, A l y j = ∑ t, (W j t : ℝ) * y t)
    (hGa : ∀ y j, Γa l y j = (ga j : ℝ) * y j) (hGm : ∀ y j, Γm l y j = (gm j : ℝ) * y j)
    (w : Fin 49152 → Fin 576 → ℚ) (U : Fin 49152 → State 576 →ₗ[ℝ] ℝ)
    (htie : ∀ i x, U i x = inner ℝ (embedding (w i)) x) (ref : Fin 49152) (roster : Finset (Fin 49152))
    (hU : ∀ x y : State 576, (∀ i ∈ roster, U i x - U ref x = U i y - U ref y) → x = y)
    (G : State 576 ≃ₗ[ℝ] State 576) (Df ef : ℝ) (hDf : 0 < Df) (hef : 0 < ef) (o : Fin 576) :
    let P := beforeMLP n A Γa Γm g a d₀ D eps [] l
    let S := frozenSlice n A Γa Γm g a d₀ D eps post
    let R := terminalOdds U ref roster G Df ef
    ∃ rows : Fin 209 → Fin 576 → ℤ,
      let gg := Sum.elim (g l) (integerGate (by decide : 209 ≤ 576))
      let aa := Sum.elim (a l) (integerUp rows)
      let dd := Sum.elim (d₀ l) (integerDown (k := 209) o)
      (∀ i, observation P S id (Γm l) D eps (g l) (a l) (d₀ l) (embedding (w i)) =
        observation P S id (Γm l) D eps gg aa dd (embedding (w i))) ∧
      (∃ z ∈ convexHull ℝ (selectedEmbeddings (fun i => embedding (w i)) ref roster),
        observation P S R (Γm l) D eps (g l) (a l) (d₀ l) z ≠
          observation P S R (Γm l) D eps gg aa dd z) ∧
      ∃ (N : ℕ) (gate up : Fin N → Fin 576) (positive : Fin N → Bool),
        pairedIntegerWrite (by decide) rows o = ternaryWrite gate up positive o := by
  classical
  intro P S R
  obtain ⟨rows, hrows, y, hy⟩ := integer_418_invisible_at_first_mlp w D eps hD he
    (A l) (Γa l) (Γm l) W ga gm hA hGa hGm o
  refine ⟨rows, ?_⟩
  intro gg aa dd
  refine ⟨fun i => ?_, ?_, pairedIntegerWrite_eq_ternary _ rows o⟩
  · have hi := hrows i
    change write (integerGate _) (integerUp rows) (integerDown o)
      (Γm l (normVec D eps (P (embedding (w i))))) = 0 at hi
    simp only [observation, gg, aa, dd, write_append, hi, add_zero]
  · by_contra! hall
    have h := (tied_mixture_odds_iff_native_write n A Γa Γm g a d₀ D eps
      (by exact_mod_cast hD) (by exact_mod_cast he) hJ [] post l gg aa dd
      (fun i => embedding (w i)) U htie ref roster hU G Df ef hDf hef).mp (fun z hz => hall z hz)
    obtain ⟨z, hz⟩ := hsurj y
    have hwrite := h z
    have hsum : write gg aa dd y = write (g l) (a l) (d₀ l) y + pairedIntegerWrite _ rows o y :=
      write_append (g l) (a l) (d₀ l) (integerGate (by decide : 209 ≤ 576)) (integerUp rows)
        (integerDown (k := 209) o) y
    rw [hz, hsum] at hwrite
    exact hy (add_eq_left.mp hwrite.symm)

end NativeLayerZero
end
end RationalLayerZeroObstruction

end StandaloneProofs.MechanisticInterpretability.SwiGLUWeightEquivalenceGateRigidityAndExactWidth
