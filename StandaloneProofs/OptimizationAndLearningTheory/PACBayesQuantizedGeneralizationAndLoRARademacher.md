# Donsker–Varadhan, Quantized PAC-Bayes, and Balanced-LoRA Rademacher Complexity

## Problem & Main Results

How tightly do quantization bit-budgets and low-rank LoRA gauge choices control finite-sample generalization capacity? This file unifies finite-space Donsker–Varadhan variational duality, Catoni and McAllester PAC-Bayes generalization ceilings, $b$-bit quantized uniform-lattice tradeoffs, and $\mathrm{GL}(r)$-balanced LoRA empirical Rademacher bounds:

1. **Finite log-sum inequality and Donsker–Varadhan variational duality.** For finite probability vectors with strictly positive reference prior $P$, the discrete log-sum inequality (`log_sum_inequality`) implies Gibbs' nonnegativity $D_{\mathrm{KL}}(Q \Vert P) \ge 0$ (`klDiv_nonneg`, `klDiv_eq_zero_iff`) and the exact finite Donsker–Varadhan identity
   $$D_{\mathrm{KL}}(Q \Vert P) + \log \mathbb{E}_P[e^f] - \mathbb{E}_Q[f] = D_{\mathrm{KL}}(Q \Vert P_f) \ge 0,$$
   where $P_f$ is the exponentially tilted Gibbs posterior (`donsker_varadhan_exact_identity`, `donsker_varadhan_inequality`, `donsker_varadhan_variational_kl`).

2. **Catoni and optimal-$\lambda^*$ McAllester PAC-Bayes ceilings.** Applying scaled Donsker–Varadhan to an empirical-minus-population risk gap yields temperature-parameterized Catoni ceilings (`pac_bayes_catoni_general`, `pac_bayes_catoni_hoeffding`). Optimizing $\lambda > 0$ via AM-GM (`am_gm_inv_linear_min`) attains the exact square-root McAllester ceiling (`pac_bayes_catoni_optimal_lambda_attained`, `pac_bayes_mcallester_general`, `pac_bayes_mcallester_optimal_lambda`).

3. **$b$-bit quantized hypothesis ceilings and uniform-lattice tradeoff.** Against a uniform prior over a finite quantized codebook of size $|\iota| \le 2^b$, $D_{\mathrm{KL}}(Q \Vert U) = \log |\iota| - H(Q) \le b \log 2$ (`klDiv_uniformPrior_eq_log_card_sub_entropy`, `klDiv_le_bit_budget`), attained with zero slack on deterministic point-mass posteriors (`klDiv_pointMass_uniformPrior_sharp`). Substituting into Catoni and McAllester bounds yields explicit $b$-bit generalization ceilings (`pac_bayes_bit_budget_catoni`, `pac_bayes_bit_budget_mcallester`) and the joint uniform-lattice quantization approximation-versus-generalization tradeoff (`uniform_grid_bit_budget_card`, `quantized_lattice_pac_bayes_tradeoff`).

4. **Rademacher sign orthogonality and balanced-LoRA gauge tightening.** Bit-flip involution proves exact Rademacher cross-term cancellation (`rademacher_cross_term_zero`, `rademacher_sign_orthogonality`), giving the exact Bartlett–Mendelson linear empirical Rademacher ceiling (`empRademacher_linear_sup_attained`, `empRademacher_linear_ceiling`). For a LoRA factorization $\Delta W = B A$, the combined factor capacity proxy $\frac{1}{2}(\|B\|_F^2 + \|A\|_F^2)$ is minimized over its $\mathrm{GL}(r)$ orbit if and only if $B^\top B = A A^\top$ (`loraCapacityProxy_min_iff_balanced_gram`), where it hits the exact variational nuclear-norm floor $\|\Delta W\|_*$ (`loraCapacityProxy_ge_nuclear_and_attained`) and tightens the empirical Rademacher generalization ceiling to its gauge-optimal value (`empRademacher_lora_gauge_ceiling`).

## How the Proof Works

Donsker–Varadhan requires zero measure-theoretic machinery on finite spaces: writing the tilted Gibbs posterior $P_f(i) = P(i) e^{f(i)} / Z_f$ with $Z_f = \sum_j P(j) e^{f(j)}$ immediately gives
$$\sum_i Q(i)\log\frac{Q(i)}{P_f(i)} = \sum_i Q(i)\log\frac{Q(i)}{P(i)} + \log Z_f - \sum_i Q(i) f(i),$$
so nonnegativity of $D_{\mathrm{KL}}(Q \Vert P_f)$ (`klDiv_nonneg`) yields $\mathbb{E}_Q[f] \le D_{\mathrm{KL}}(Q \Vert P) + \log \mathbb{E}_P[e^f]$ with equality if and only if $Q = P_f$. Optimizing the Catoni bound $\frac{1}{\lambda} A + \lambda B$ over $\lambda > 0$ attains $2\sqrt{A B}$ at $\lambda^* = \sqrt{A/B}$ via AM-GM, recovering the McAllester $\sqrt{(D_{\mathrm{KL}} + \log(1/\delta)) / (2n)}$ rate directly.

For Rademacher orthogonality (`rademacher_cross_term_zero`), pairing each sign vector $\sigma \in \{-1, +1\}^n$ with $\sigma$ flipped at index $i \neq j$ negates $\sigma_i \sigma_j$ while preserving the uniform sum over all $2^n$ sign assignments, forcing $\mathbb{E}[\sigma_i \sigma_j] = \delta_{ij}$ and $\mathbb{E}[\|\sum_i \sigma_i x_i\|^2] = \sum_i \|x_i\|^2$.

**Concrete sharpness witnesses:**
- **Deterministic point-mass bit-budget saturation (`klDiv_pointMass_uniformPrior_sharp`):** On any $2^b$-element uniform quantized codebook, placing a point-mass posterior $Q = \delta_{h^*}$ drives Shannon entropy $H(Q) = 0$ and attains the exact ceiling $D_{\mathrm{KL}}(\delta_{h^*} \Vert U) = b \log 2$ with zero slack.
- **Balanced-SVD nuclear attainment (`loraCapacityProxy_ge_nuclear_and_attained`):** Rescaling a thin SVD $\Delta W = U \Sigma V^\top$ into $(B, A) = (U \Sigma^{1/2}, \Sigma^{1/2} V^\top)$ achieves $B^\top B = A A^\top = \Sigma$ and attains the exact variational floor $\frac{1}{2}(\|B\|_F^2 + \|A\|_F^2) = \|\Delta W\|_*$, strictly tightening any unbalanced $\mathrm{GL}(r)$ representative inside `empRademacher_lora_gauge_ceiling`.

## Prior Art & Exact Scope

**Attribution.** Variational KL duality is due to Donsker & Varadhan (*Comm. Pure Appl. Math.* 1975); PAC-Bayes bounds originate with McAllester (*COLT* 1999) and Catoni (*IMS Lecture Notes* 56, 2007); empirical Rademacher complexity of linear classes is due to Bartlett & Mendelson (*JMLR* 2002); the variational nuclear-norm characterization is Srebro (2004); $b$-bit quantized / SubLoRA finite-hypothesis PAC-Bayes bit-budget bounds follow Lotfi et al. (*ICML* 2024).

**Exact scope.** Formalizes deterministic finite-expectation variational inequalities, finite uniform-prior bit budgets, and exact finite-sample Rademacher sums over finite hypothesis sets `ι` and finite sample rosters `Fin n`. High-probability concentration over random i.i.d. draws (Markov/Hoeffding events) is passed as an explicit hypothesis on the empirical moment-generating function rather than constructed on an infinite product probability space. Continuous-measure PAC-Bayes posteriors and infinite-dimensional RKHS covering numbers are outside this scope.

## Research Context

Pure theoretical / structural result (no empirical model run); developed to mechanize finite Donsker–Varadhan variational duality, Catoni and McAllester PAC-Bayes generalization bounds, $b$-bit uniform quantization lattice PAC-Bayes compression tradeoffs, and balanced-gauge nuclear-norm ceilings for low-rank LoRA empirical Rademacher complexity.

## Map to the Lean File

All results are mechanized in [PACBayesQuantizedGeneralizationAndLoRARademacher.lean](./PACBayesQuantizedGeneralizationAndLoRARademacher.lean) (`0 sorry`, standard Lean axioms only).

| Mathematical claim | Verified Lean declaration(s) |
|---|---|
| Log-sum inequality, Gibbs nonnegativity & Donsker–Varadhan duality | `log_sum_inequality`, `klDiv_nonneg`, `klDiv_eq_zero_iff`, `donsker_varadhan_exact_identity`, `donsker_varadhan_inequality`, `donsker_varadhan_variational_kl` |
| Catoni & optimal-$\lambda^*$ McAllester PAC-Bayes ceilings | `pac_bayes_catoni_general`, `pac_bayes_catoni_hoeffding`, `am_gm_inv_linear_min`, `pac_bayes_catoni_optimal_lambda_attained`, `pac_bayes_mcallester_general`, `pac_bayes_mcallester_optimal_lambda` |
| $b$-bit uniform-prior KL cap & quantized lattice tradeoff | `klDiv_uniformPrior_eq_log_card_sub_entropy`, `klDiv_le_bit_budget`, `klDiv_pointMass_uniformPrior_sharp`, `pac_bayes_bit_budget_catoni`, `pac_bayes_bit_budget_mcallester`, `uniform_grid_bit_budget_card`, `quantized_lattice_pac_bayes_tradeoff` |
| Rademacher sign orthogonality & Bartlett–Mendelson linear ceiling | `rademacher_cross_term_zero`, `rademacher_sign_orthogonality`, `rademacher_cauchy_schwarz_norm_avg`, `empRademacher_linear_sup_attained`, `empRademacher_linear_ceiling` |
| Balanced-Gram LoRA nuclear floor & gauge-tightened Rademacher bound | `loraCapacityProxy_min_iff_balanced_gram`, `loraCapacityProxy_surplus_identity`, `loraCapacityProxy_ge_nuclear_and_attained`, `empRademacher_lora_gauge_ceiling` |
