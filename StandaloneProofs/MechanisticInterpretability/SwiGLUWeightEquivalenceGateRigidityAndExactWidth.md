# SwiGLU Weight Equivalence, Gate Rigidity, Exact Quadratic Width, and Decoder Identifiability

## Problem & Main Results

Bias-free `SwiGLU` MLPs compute $F(x) = \sum_{j=1}^m d_j\,\mathrm{SiLU}(\langle g_j, x \rangle)\,\langle u_j, x \rangle$, where $\mathrm{SiLU}(t) = t / (1 + e^{-t})$ splits into a linear ramp plus an exponentially decaying logistic tail. This module formalizes whole-space weight equivalence, exact minimum hidden width, finite modular gate-orientation certificates, exterior-shell Khatri–Rao bi-Lipschitz injectivity, one-token decoder observability from terminal vocabulary odds, and hard-token vs. continuous-mixture identifiability obstructions:

1. **Real-Ray Sigmoid Peeling, Functional Equivalence, and Exact Quadratic Width.**
   - On real rays $t \mapsto t x$, distinct positive logistic decay rates separate cleanly without complex continuation (`distinct_sigmoid_tail_rates`, `signed_ray_coefficients`).
   - Two bias-free `SwiGLU` writes agree globally on $\mathbb{R}^d$ if and only if they have the same unsigned gate-class aggregates $p_i + n_i$ and the same residual quadratic form $\sum_i p_i(x) g_i(x)$ (`signedWrite_eq_zero_iff`, `signedWrite_eq_iff`).
   - Each open gate chamber of an exactly quadratic `SwiGLU` write reconstructs the quadratic globally (`chamber_reconstructs_quadratic`), proving that the exact minimum native hidden width realizing a real quadratic form $Q$ is
     $$m_{\min}(Q) = 2 \max\bigl(\mathrm{sig}_+(Q), \mathrm{sig}_-(Q)\bigr)$$
     (`native_pure_quadratic_minimum_width`).

2. **Raw Roster Matching, Modular Orientation Certificates, and Pre-RMSNorm Shell Injectivity.**
   - Ungrouped raw neuron rosters (allowing zero, repeated, or canceling neurons) upgrade to occupied-width lower bounds, unique permutation matching, and reciprocal per-neuron scaling gauge $(c\,a_i, c^{-1} d_i)$ (`occupied_embedding_of_rawWrite_eq`, `singleton_matching_of_rawWrite_eq`, `rank_one_factor_gauge`). Nonsingularity of a cleared integer probe minor modulo a prime certifies every gate orientation $s_j = 1$ (`real_det_ne_zero_of_modular_minor`, `raw_parameters_of_cleared_minor`).
   - Positive-offset RMSNorm maps $\mathbb{R}^d$ onto the open ball $B(0, \sqrt{D})$ (`normVec_range_eq_ball`), extending pre-norm residual agreement across the full gain image (`prenorm_residual_read_iff`). Combining the Khatri–Rao Gram–Hadamard identity with two-point RMSNorm Lipschitzness certifies two-sided exterior-shell bi-Lipschitz injectivity on $\{x : \|x\| \ge R\}$ with envelope $1 \mp 3\sqrt{D\lambda_d\lambda_{\mathrm{kr}}} / \sqrt{\varepsilon + R^2/D}$ (`swiglu_prenorm_shell_injective_of_khatriRao`, `swiglu_prenorm_shell_bilipschitz_of_khatriRao`).

3. **One-Token Decoder Jets, Single-Edit Localization, and Tied-Vocabulary Identification.**
   - At $x = 0$, a bias-free `SwiGLU` block has identity strict Fréchet derivative (`mlp_strict_jet`), so a frozen stack of attention/MLP blocks is a local diffeomorphism near $0$ whenever each singleton attention Jacobian $I + \varepsilon^{-1/2} A_i \Gamma_{a,i}$ is bijective (`native_stack_local_equivalence`), certified for dyadic weights at $\varepsilon = 10^{-5}$ via reduction mod $5$ (`decimal_rms_jet_ne_zero`).
   - Full-rank terminal token-to-reference log-odds invert RMSNorm radially (`terminalProb_injective`) and identify one mutable MLP inside a frozen decoder from near-zero odds (`vocabulary_odds_identify_one_mlp`, `frozen_decoder_odds_iff_write`). For a final-layer down-column edit, $3 \times 3$ determinant elimination localizes the neuron and recovers its exact signed gain from three vocabulary odds (`terminal_odds_identify_edit`), while interval-enclosed approximate left inverses certify simultaneous gains and gate signs alongside sharp token-count obstructions (`terminal_odds_iff_gains`, `two_tokens_gain_obstruction`, `five_tokens_joint_obstruction`).

4. **Continuous Mixture Identification vs. Hard-Token Real, Integer, and Ternary Obstructions.**
   - Under tied embeddings, a separating contrast roster spans a full-dimensional simplex, and global real analyticity lifts agreement on continuous embedding mixtures to the full native write (`tied_mixture_odds_iff_native_write`).
   - Conversely, whenever literal vocabulary size $V$ falls below the quadratic dimension $\binom{d+1}{2}$, antipodal `SwiGLU` pairs invisible on every literal hard token alter continuous-mixture odds (`literal_49152_equal_mixture_different`: $186$ neurons at $d = 576, V = 49{,}152$). At rational layer zero, two rational equations per token yield an exact integer-weight — and finite ternary $\{-1, 0, 1\}$ — invisible extension (`integer_418_first_layer_end_to_end`: $418$ neurons; `pairedIntegerWrite_eq_ternary`), paired with an iterated splitting-prime norm certificate for simultaneous real radicals (`all_signs_certificate`, `one_sign_counterexample`).

## How the Proof Works

The antipodal identity $\mathrm{SiLU}(z) - \mathrm{SiLU}(-z) = z$ (`silu_sub_neg`) separates every `SwiGLU` neuron pair into a pure quadratic polynomial plus a decaying logistic tail $z/(e^{\lvert z \rvert} + 1)$. Evaluating along a ray $t \mapsto t x$ as $t \to +\infty$ peels off distinct decay rates inductively (`distinct_sigmoid_tail_rates`), matching unsigned gate directions and reducing the remainder to a quadratic polynomial polarized by $\binom{d+1}{2}$ basis-pair reads (`symmetric_matrix_eq_iff_pair_reads`).

**Worked constructive obstructions.**
- *Literal hard-token invisibility (`literal_49152_equal_mixture_different`, `integer_418_first_layer_end_to_end`):* for $d = 576$, symmetric quadratic forms have dimension $\binom{577}{2} = 166{,}176 > 49{,}152 = V$, leaving a large kernel on the $V$ literal token embeddings. Realizing a nonzero kernel form by antipodal `SwiGLU` pairs vanishes identically on all $49{,}152$ hard tokens yet changes logits on continuous tied-embedding mixtures.
- *Single-sign radical failure (`one_sign_counterexample`):* evaluating a polynomial at one square-root sign branch modulo $7$ can stay nonzero even when the real value vanishes, showing why `all_signs_certificate` checks all $2^n$ sign branches of the iterated quadratic norm.

## Prior Art & Exact Scope

- **Neural identifiability and SwiGLU:** H. J. Sussmann (*Neural Networks* 5(4), 1992); C. Fefferman (*Rev. Mat. Iberoam.* 10(3), 1994); V. Vlačić & H. Bölcskei (*Adv. Math.* 376, 2021); J. Bona-Pellissier, F. Malgouyres & F. Bachoc (NeurIPS 2022); Konda (2026, Prop. B.9); N. Shazeer (2020); B. Zhang & R. Sennrich (NeurIPS 2019); C. G. Khatri & C. R. Rao (1968); J. Behrmann et al. (ICML 2019).
- **Provenance:** `Exact Sharpening / Boundary Counterexample` + `Mechanization of Known Theorem`.
- **Exact scope:** Applies to bias-free `SwiGLU` sublayers and positive-offset ($\varepsilon > 0$) pre-RMSNorm one-token decoders over exact real arithmetic (`ℝ`), identifying one mutable MLP inside an otherwise frozen bijective-jet stack; biases, multi-token causal attention, and simultaneous multi-layer gauge symmetries are outside scope.

## Research Context

Directly validated across all `30` feedforward blocks (`1,536` hidden neurons, `576`-dim residual) of `SmolLM2-135M` using exact dyadic rational `bf16` lifting and integer minors modulo `3` and `257`. The theorems certified that every functionally equivalent bias-free `SwiGLU` layer computing the same real vector function requires at least `1,536` hidden neurons and fixes all `1,536` oriented gate rows up to permutation (and reciprocal up/down scaling), and extended exact identifiability to single-MLP replacement observed solely through `576` terminal next-token odds ratios.

## Map to the Lean File

All declarations live in [SwiGLUWeightEquivalenceGateRigidityAndExactWidth.lean](./SwiGLUWeightEquivalenceGateRigidityAndExactWidth.lean).

| Mathematical Claim | Lean Declaration(s) |
|---|---|
| SiLU antipodal identity, ray peeling & whole-space functional equivalence | `silu_sub_neg`, `distinct_sigmoid_tail_rates`, `signed_ray_coefficients`, `signedWrite_eq_zero_iff`, `signedWrite_eq_iff` |
| Exact quadratic minimum width $2\max(\mathrm{sig}_+, \mathrm{sig}_-)$ & raw roster matching | `chamber_reconstructs_quadratic`, `native_pure_quadratic_minimum_width`, `occupied_embedding_of_rawWrite_eq`, `singleton_matching_of_rawWrite_eq`, `rank_one_factor_gauge`, `real_det_ne_zero_of_modular_minor`, `raw_parameters_of_cleared_minor` |
| Pre-RMSNorm residual read & Khatri–Rao exterior-shell bi-Lipschitz injectivity | `normVec_range_eq_ball`, `prenorm_residual_read_iff`, `swiglu_prenorm_shell_injective_of_khatriRao`, `swiglu_prenorm_shell_bilipschitz_of_khatriRao` |
| Terminal odds radial inverse, one-token jets & dyadic mod-5 certificates | `terminalProb_injective`, `mlp_strict_jet`, `native_stack_local_equivalence`, `decimal_rms_jet_ne_zero`, `vocabulary_odds_identify_one_mlp`, `frozen_decoder_odds_iff_write` |
| Single-edit $3\times 3$ gain recovery, interval left inverses & token obstructions | `terminal_odds_identify_edit`, `checked_enclosed_minor`, `terminal_odds_iff_gains`, `terminal_odds_iff_gate_signs`, `two_tokens_gain_obstruction`, `five_tokens_joint_obstruction` |
| Tied-vocabulary continuous mixtures vs. hard-token real/integer/ternary walls | `tied_mixture_odds_iff_native_write`, `literal_49152_equal_mixture_different`, `all_signs_certificate`, `one_sign_counterexample`, `pairedIntegerWrite_eq_ternary`, `integer_418_first_layer_end_to_end` |
