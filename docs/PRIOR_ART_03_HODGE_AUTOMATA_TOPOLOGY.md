# Prior Art & Literature Attribution — Optimization, Automata, Discrete Hodge, Sheaf Descent & Cross-Field Bridges (41 Files)

Public prior-art attribution and scope notes for all 41 standalone Lean 4 modules across `StandaloneProofs/OptimizationAndLearningTheory/` (11 files), `StandaloneProofs/AutomataAndObservability/` (9 files), `StandaloneProofs/DiscreteHodgeAndTransport/` (6 files), `StandaloneProofs/SheafDescentAndTopology/` (8 files), and `StandaloneProofs/CrossFieldBridges/` (7 files). See also [REFERENCES.bib](../REFERENCES.bib) and [THEOREM_INDEX.md](./THEOREM_INDEX.md).

## Provenance Categories

- **Mechanization of Known Theorem** — Formalization of an established mathematical, numerical-analysis, or machine-learning theorem, credited to its original authors.
- **Exact Sharpening / Boundary Counterexample** — Tightens a known bound to a necessary-and-sufficient (iff) characterization, sharpens constants, or exhibits a constructive boundary counterexample showing where a hypothesis cannot be dropped.
- **Conditional Reduction / Cross-Domain Bridge** — Reduces a neural, verification, or systems problem algebraically to an exact classical invariant, or connects two formal domains under explicit hypotheses.
- **No Prior Art Found (with exact search queries checked)** — Formulation for which targeted literature searches found no published equivalent; exact search queries are recorded alongside the unit.

---

## Optimization & Learning Theory (StandaloneProofs/OptimizationAndLearningTheory/, 11 files)

### 1. [BlackwellExperimentComparisonAndGarblingRecovery](../StandaloneProofs/OptimizationAndLearningTheory/BlackwellExperimentComparisonAndGarblingRecovery.lean) ([Guide](../StandaloneProofs/OptimizationAndLearningTheory/BlackwellExperimentComparisonAndGarblingRecovery.md))

**Topic:** Blackwell Comparison of Finite Experiments, Dynamic Channels & Garbling Recovery

**Prior Art & Attribution**

- **Provenance Badge:** `Mechanization of Classical Theorem` + `Dynamic Extension & Exact Sharpness`.
- **Verified Literature Citations:**
  - **David Blackwell**, "Comparison of Experiments," *Proceedings of the Second Berkeley
    Symposium on Mathematical Statistics and Probability*, pp. 93–102, 1951; and "Equivalent
    Comparisons of Experiments," *Annals of Mathematical Statistics* 24(2):265–272, 1953
    (equivalence of garbling and Bayes-risk / payoff dominance).
  - **Lucien Le Cam**, "Sufficiency and Approximate Sufficiency," *Annals of Mathematical
    Statistics* 35(4):1419–1455, 1964 (deficiency distance and approximate randomization).
  - **Eitan Greenshtein**, "Comparison of Sequential Experiments," *Annals of Statistics*
    24(1):436–448, 1996; and **Henrique de Oliveira**, "Blackwell's Informativeness Theorem
    Using Diagrams," *Games and Economic Behavior* 109:126–131, 2018 (dynamic/sequential
    Blackwell comparison).
  - **Annabelle McIver, Carroll Morgan, Geoffrey Smith, Barbara Espinoza & Larissa Meinicke**,
    "Abstract Channels and Their Robust Information-Leakage Ordering," *POST 2014* / **Mário S.
    Alvim, Konstantinos Chatzikokolakis, Annabelle McIver, Carroll Morgan, Catuscia Palamidessi
    & Geoffrey Smith**, *The Science of Quantitative Information Flow* (Springer, 2020)
    (posterior `g`-vulnerability and Blackwell–QIF data-processing order).
- **Exact Contribution Beyond Literature:**
  - Provides a unified, `0 sorry` Lean 4 mechanization covering static Blackwell equivalence,
    state-dependent TV randomization budgets (`finite_randomization_iff_gain_budget`), two-stage
    causal and controlled backward-induction criteria (`causal_randomization_iff_plan`,
    `controlled_iff_backward_value`), exact open-loop vs. feedback and shared vs. per-tester
    selective-reveal radii, quantitative Bayes-reverse TV regret bounds, universal single-score
    reversibility testing (`exists_one_score_for_all_garblings`), and the fixed finite binary
    menu obstruction (`no_fixed_finite_binary_menu`).

**Scope & Non-Claims**

- All state spaces, signal alphabets, action sets, and test suites are finite (`[Fintype ...]`);
  infinite-dimensional / measure-theoretic Blackwell–Sherman–Stein theorems on general Polish
  spaces are not formalized here.
- Dynamic comparisons (`CausalChannelComparison`, `FeedbackExperimentComparison`,
  `ControlledExperimentComparison`, `SelectiveRevealComparison`) treat finite two-stage
  interaction structures; arbitrary multi-round horizon extensions are not included in this file.
- `all_binary_decisions_iff_reverse` and `exists_one_score_for_all_garblings` assume a strictly
  positive prior weight `∀ x, 0 < μ x` so all states contribute to the decision problem.

### 2. [CertifiedTraitSelectionDoobMartingaleAndMonitorHump](../StandaloneProofs/OptimizationAndLearningTheory/CertifiedTraitSelectionDoobMartingaleAndMonitorHump.lean) ([Guide](../StandaloneProofs/OptimizationAndLearningTheory/CertifiedTraitSelectionDoobMartingaleAndMonitorHump.md))

**Topic:** Certified Trait Selection Dynamics, Doob-Martingale Tokenwise KL Attribution & Monitor Evasion

**Prior Art & Attribution**

- **Provenance Badge:** `Exact Sharpening / Boundary Counterexample` + `Conditional Reduction / Cross-Domain Bridge`
- **Verified Prior Art:**
  - Yunhao Tang and Rémi Munos (2025, `arXiv:2506.09477`), *"On a Few Pitfalls in KL Divergence Gradient Estimation for RL"* — analysis of the `k_3 = e^r - r - 1` KL estimator bias/gradient mismatch in RL for LLMs.
  - Teun van der Weij et al. (Apollo Research, OpenAI, Anthropic, Redwood Research; Dec 2026, `arXiv:2612.04323`), *"Toward a Science of RL Dynamics: Introducing Trait Selection Decomposition"* — introduces Trait Selection Decomposition (`Δp ≈ S + W + Λ`), reports the sequence-uniform KL attribution anomaly (Appendix B.1.4), and analyzes `¬S` monitor-evasion dynamics and fixed-compute diversity sweeps.
  - John G. Kemeny and J. Laurie Snell (1960), *Finite Markov Chains* — strong Markov lumpability.
  - Thomas Zaslavsky (1975), *"Facing up to arrangements: Face-count formulas for partitions of space by hyperplanes"* — hyperplane-arrangement chamber capacity `R(m, d) = ∑_{k=0}^d C(m, k)`.
  - Erik Hoel (2025, `arXiv:2503.13395`), *"Causal Emergence 2.0: Quantifying emergent complexity"* — size-free causal primitives `CP = Det - Deg`.

**Scope & Non-Claims**

Applies to finite-group policy-gradient / GRPO updates, finite-horizon prefix martingales, and
tabular 3-class `(D, U, ¬τ)` softmax replicator dynamics. Doob-martingale `ΔM_t` KL attribution
requires exact prefix conditional trait expectations (exact for token-0 markers, requiring
prefix-fork rollouts or estimators for mid-sequence traits). The `(D, U, ¬τ)` deceptive-hump law
analyzes tabular softmax normalization without shared-feature cross-transfer across classes.

### 3. [ChinchillaScalingEdgeOfStabilityAndBifurcationBarriers](../StandaloneProofs/OptimizationAndLearningTheory/ChinchillaScalingEdgeOfStabilityAndBifurcationBarriers.lean) ([Guide](../StandaloneProofs/OptimizationAndLearningTheory/ChinchillaScalingEdgeOfStabilityAndBifurcationBarriers.md))

**Topic:** Chinchilla Compute-Optimal Scaling, Edge-of-Stability, Stochastic Noether Drift & Decision-Topology Bifurcation Barriers

**Prior Art & Attribution**

- **Polyak–Łojasiewicz Linear Convergence:** Boris T. Polyak (1963), *"Gradient methods for the
  minimization of functionals"*, *USSR Computational Mathematics and Mathematical Physics* 3(4),
  pp. 864–878 — Polyak–Łojasiewicz (PL) inequality and linear convergence of gradient descent.
- **Matrix Factorization Balancedness & Noether Dynamics:** Simon S. Du, Wei Hu, and Jason D. Lee
  (NeurIPS 2018), *"Algorithmic Regularization in Learning Deep Homogeneous Models: Layers are
  Automatically Balanced"* — continuous gradient-flow balancedness invariant
  `Bᵀ B - A Aᵀ = const`; Hidenori Tanaka and Daniel Kunin (NeurIPS 2021), *"Noether's Learning
  Dynamics: Role of Symmetry Breaking in Neural Networks"* — continuous Noether conservation laws
  and discrete-step kinetic symmetry breaking (`O(η²)` Noether drift).
- **Edge of Stability:** Jeremy M. Cohen, Simran Kaur, Yuanzhi Li, J. Zico Kolter, and Ameet
  Talwalkar (ICLR 2021), *"Gradient Descent on Neural Networks Typically Occurs at the Edge of
  Stability"* — `2 / η` sharpness stability boundary.
- **Cellular Sheaf Spectral Consensus:** Jakob Hansen and Robert Ghrist (2019), *"Toward a
  Spectral Theory of Cellular Sheaves"*, and (2021), *"Opinion dynamics on discourse sheaves"*,
  *SIAM Journal on Applied Mathematics* 81(5), pp. 2033–2060 — cellular sheaf Laplacians,
  cohomology `H¹` disagreement obstructions, and consensus dynamics.
- **Chinchilla & Inference-Adjusted Scaling Laws:** Jordan Hoffmann et al. (DeepMind, 2022,
  `arXiv:2203.15556`), *"Training Compute-Optimal Large Language Models"* — power-law loss
  `L(N, D) = E + A N^{-α} + B D^{-β}` under compute constraint `C = 6 N D`; Nikhil Sardana,
  Jacob Portes, Sasha Doubov, and Jonathan Frankle (ICML 2024, `arXiv:2401.00448`), *"Beyond
  Chinchilla-Optimal: Accounting for Inference in Language Model Scaling Laws"* — lifecycle
  compute allocation incorporating inference demand `T_inf`.
- **Grokking, Implicit Max-Margin Bias & Decision-Region Topology:** Alethea Power, Yuri Burda,
  Harri Edwards, Igor Babuschkin, and Vedant Misra (2022, `arXiv:2201.02177`), *"Grokking:
  Generalization Beyond Overfitting on Small Algorithmic Datasets"*; Daniel Soudry, Elad Hoffer,
  Mor Shpigel Nacson, Suriya Gunasekar, and Nathan Srebro (JMLR 2018, `arXiv:1710.10345`),
  *"The Implicit Bias of Gradient Descent on Separable Data"*; Kaifeng Lyu and Jian Li
  (ICLR 2020, `arXiv:1906.05890`), *"Gradient Descent Maximizes the Margin of Homogeneous Neural
  Networks"*; Gregory Naitzat, Andrey Zhitnikov, and Lek-Heng Lim (JMLR 2020, `arXiv:2004.06093`),
  *"Topology of Deep Neural Networks"*.

**Scope & Non-Claims**

- **Chinchilla & Lifecycle Scaling:** Formalizes exact algebraic and calculus properties of the
  parametric power-law loss surface `L(N, D) = E + A N^{-α} + B D^{-β}` under exact compute
  constraints `κ N D = C` and `C_tot = κ N D + c_inf N T_inf`. Does not derive empirical power-law
  exponents `(α, β)` from neural network training dynamics or data-manifold distributions.
- **Edge of Stability, PL & Stochastic Noether Drift:** Applies to smooth finite-dimensional
  matrix factorizations `W = B A`, `L`-smooth quadratic/PL objectives, and finite mini-batch
  gradient distributions. Continuous Noether invariants hold exactly for gradient flow (`η → 0`)
  and break at exact `O(η²)` for finite-step SGD; does not model adaptive coordinatewise
  optimizers (Adam/RMSProp) or non-smooth ReLU kinks.
- **Decision-Topology Bifurcation Barriers:** Applies to continuous real-valued score maps
  `f : Θ → X → Fin C → ℝ` (`C ≥ 2`), compact evaluation domains, and Lipschitz metric ball covers.
  Certifies that any continuous parameter path crossing a decision-topology change must pass
  through a zero-margin tie with cross-entropy `≥ log 2`, and that normalized margin bounds
  input safety radii and linear-readout cancellation condition numbers; does not prove that a
  specific optimizer (such as AdamW) achieves grokking or converges to a max-margin solution.

### 4. [KLInformationProjectionAndDecisionRadius](../StandaloneProofs/OptimizationAndLearningTheory/KLInformationProjectionAndDecisionRadius.lean) ([Guide](../StandaloneProofs/OptimizationAndLearningTheory/KLInformationProjectionAndDecisionRadius.md))

**Topic:** Exact KL Information Projection, Event Decision Radius & Forced Greedy Paths

**Prior Art & Attribution**

- **Provenance Badge:** `Mechanization of Known Principle` + `Exact Closed-Form Specialization & Bellman Reduction`.
- **Verified Literature Citations:**
  - **Imre Csiszár**, "I-Divergence Geometry of Probability Distributions and Minimization
    Problems," *Annals of Probability* 3(1):146–158, 1975 (Pythagorean I-projection onto convex
    cones via exponential tilting).
  - **Thomas M. Cover & Joy A. Thomas**, *Elements of Information Theory* (2nd ed., Wiley, 2006)
    (log-sum inequality, Gibbs' inequality, and information projection).
  - **Emanuel Todorov**, "Linearly-Solvable Markov Decision Problems," *NeurIPS 2006* (exponentiated
    KL-control backward Bellman partition recursion).
  - **Lalit Jain, Blake Mason, Robert Nowak & Kevin Jamieson**, "Sequential Community Mode
    Estimation," *NeurIPS 2021*, Theorems 1–2 (singleton mode-swap KL exponent
    `-log(1 - (√a - √b)²)`).
- **Exact Contribution Beyond Literature:**
  - Mechanizes the full exact-attainment multiway capped geometric pooling threshold
    (`unique_pooling_level`, `multiway_winner_least_kl`), extends Todorov's exponentiated KL
    Bellman fold to hard greedy-winner constraints (`multiway_greedy_path_least` and
    `forced_path_partition_least`), and proves exact equivalence between the reach-weighted
    stepwise KL recursion and joint first-exit relative entropy (`forced_path_first_exit_kl_least`).

**Scope & Non-Claims**

- All theorems hold over finite discrete outcome spaces (`[Fintype ι]`) with strictly positive
  reference distributions (`IsStrictProbVec` / `∀ i, 0 < a i`); zero-reference-mass support
  boundaries and continuous/infinite-state measures are not treated here.
- Ties (`q(A) = q(B)` or `q(i) = q(w)`) are included in the feasible boundary sets so that
  infima are attained (`IsLeast`); strict-order preservation (`<`) is characterized by strict
  inequality against the attained minimum KL radius (`strict_comparison_family_iff`,
  `strict_greedy_path_kl_iff`).
- The Bellman recursions (`multiway_greedy_path_least`, `forced_path_first_exit_kl_least`) model
  chain-structured greedy paths where continuation KL is paid only along the prescribed prefix;
  branching off-path constraints are outside the scope of this file.

### 5. [KLSoftmaxGibbsDualityAndInfoNCEAlignmentUniformity](../StandaloneProofs/OptimizationAndLearningTheory/KLSoftmaxGibbsDualityAndInfoNCEAlignmentUniformity.lean) ([Guide](../StandaloneProofs/OptimizationAndLearningTheory/KLSoftmaxGibbsDualityAndInfoNCEAlignmentUniformity.md))

**Topic:** KL–Softmax Gibbs Duality, Condorcet DPO Hodge–Pinsker Obstructions & InfoNCE Alignment–Uniformity

**Prior Art & Attribution**

- **Provenance Badge:** `Mechanization of Known Theorem` + `Conditional Reduction / Cross-Domain Bridge`
- **Verified Prior Art:**
  - Lev M. Bregman (1967), *"The relaxation method of finding the common point of convex sets and its application to the solution of problems in convex programming"*, *USSR Computational Mathematics and Mathematical Physics* 7(3), pp. 200–217 — Bregman divergences and three-point identity.
  - Arkadi S. Nemirovski and David B. Yudin (1983), *Problem Complexity and Method Efficiency in Optimization*, Wiley — mirror descent.
  - Sham M. Kakade (NeurIPS 2001), *"A Natural Policy Gradient"* — Fisher-information natural policy gradient.
  - Sanjeev Arora, Elad Hazan, and Satyen Kale (2012), *"The Multiplicative Weights Update Method: A Meta-Algorithm and Applications"*, *Theory of Computing* 8, pp. 121–164.
  - Vardan Papyan, X. Y. Han, and David L. Donoho (PNAS 2020, 117(40)), *"Prevalence of Neural Collapse during the Terminal Phase of Deep Learning Training"* — Simplex Equiangular Tight Frame (ETF) terminal geometry.
  - Tongzhou Wang and Phillip Isola (ICML 2020), *"Understanding Contrastive Representation Learning through Alignment and Uniformity on the Hypersphere"* — InfoNCE decomposition into alignment + uniformity.
  - Rafael Rafailov, Archit Sharma, Eric Mitchell, Stefano Ermon, Christopher D. Manning, and Chelsea Finn (NeurIPS 2023), *"Direct Preference Optimization: Your Language Model is Secretly a Reward Model"* — DPO implicit reward reparameterization `r(x, y) = β log(π(y|x) / π_ref(y|x)) + β log Z(x)`.
  - Mark S. Pinsker (1964), Imre Csiszár (1967), and Solomon Kullback (1967) — Pinsker's inequality `2 d_TV² ≤ D_KL`.
  - Lloyd R. Welch (1974) — Welch coherence lower bound for oversubscribed unit dictionaries.
  - Beno Eckmann (1944), Xiaoye Jiang, Lek-Heng Lim, Yuan Yao, and Yinyu Ye (2011), and Jürgen Schnakenberg (1976) — discrete Hodge decomposition and cycle holonomy on finite directed graphs.

**Scope & Non-Claims**

Applies to finite class counts / action alphabets and exact population objectives (balanced
unit-norm InfoNCE, finite-action KL-regularized RLHF/DPO, finite pairwise preference graphs).
Does not model stochastic mini-batch sampling noise in InfoNCE, neural-network
function-approximation error in DPO, or non-tabular continuous action spaces.

### 6. [MuonSpectralSteepestDescentAndNewtonSchulzPolar](../StandaloneProofs/OptimizationAndLearningTheory/MuonSpectralSteepestDescentAndNewtonSchulzPolar.lean) ([Guide](../StandaloneProofs/OptimizationAndLearningTheory/MuonSpectralSteepestDescentAndNewtonSchulzPolar.md))

**Topic:** Muon Spectral-Norm Polar Steepest Descent, Newton–Schulz Convergence, Rectangular LoRA Self-Balancing & Mirror-Descent Geometry

**Prior Art & Attribution**

- **Provenance Badge:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`
  + `Conditional Reduction / Cross-Domain Bridge`.
- **Verified Literature Citations:**
  - **Jeremy Bernstein and Laker Newhouse (2024)**, *"Old Optimizer, New Norm: An Anthology"* and
    *"Modular Duality in Deep Learning"* — steepest descent under the matrix spectral (operator)
    norm yields the orthogonal polar factor `U Vᵀ`, with nuclear-vs-Frobenius duality.
  - **Keller Jordan et al. (2024)**, *"Muon: An optimizer for hidden layers in neural networks"* —
    practical MomentUm Orthogonalized by Newton–Schulz optimizer using odd-polynomial
    Newton–Schulz iterations.
  - **Liu Ziyin, Botao Wang, Zhiyuan Li, and Lei Wu (NeurIPS 2024)**, *"Parameter Symmetry and
    Noise Equilibrium of SGD"* (`arXiv:2402.07193`) — dimensional rectangular isotropic-noise
    equilibrium `n Bᵀ B = m A Aᵀ` for factorized layers.
  - **Lev M. Bregman (1967)**, *"The relaxation method of finding the common point of convex sets
    and its application to the solution of problems in convex programming"*, *USSR Computational
    Mathematics and Mathematical Physics* 7(3), pp. 200–217 — Bregman divergences and three-point
    identity.
  - **Arkadi S. Nemirovski and David B. Yudin (1983)**, *Problem Complexity and Method Efficiency
    in Optimization*, Wiley — mirror descent.
  - **Sham M. Kakade (NeurIPS 2001)**, *"A Natural Policy Gradient"* — Fisher-information natural
    policy gradient.
  - **Sanjeev Arora, Elad Hazan, and Satyen Kale (2012)**, *"The Multiplicative Weights Update
    Method: A Meta-Algorithm and Applications"*, *Theory of Computing* 8, pp. 121–164.
  - **Rafael Rafailov, Archit Sharma, Eric Mitchell, Stefano Ermon, Christopher D. Manning, and
    Chelsea Finn (NeurIPS 2023)**, *"Direct Preference Optimization: Your Language Model is
    Secretly a Reward Model"* — KL-regularized tilted Boltzmann RLHF policy characterization.
  - **Roland L. Dobrushin (1956)**, **Garrett Birkhoff (1957)**, and **Eberhard Hopf (1963)** —
    total-variation ergodicity coefficient and projective `tanh(Ω / 4)` contraction.

**Scope & Non-Claims**

- Applies to exact matrix polar factors `U Vᵀ` and exact Newton–Schulz polynomial iterations in
  real arithmetic on finite-dimensional matrices. The rectangular LoRA all-orders self-balancing
  theorem assumes aligned singular subspaces (exact `O(η²)` cancellation holds for arbitrary
  general matrices without alignment); does not analyze finite-precision `bf16` rounding error in
  5-step Newton–Schulz GPU kernels or momentum-buffer coupling across steps.
- At the 1-step exact-balance step size `η = (σ_B + σ_A) / 2` with `σ_B ≠ σ_A`, the smaller factor
  singular value crosses zero (`min(σ_B, σ_A) - η < 0`) while achieving exact Gram balance
  `B₁ᵀ B₁ = A₁ A₁ᵀ`; strictly positive singular values on both factors are preserved whenever
  `0 < η < min_k min(σ_{B,k}, σ_{A,k})`.
- The mirror-descent, softmax-Fisher, and iterated-RLHF results apply to finite action alphabets
  and exact population objectives (finite-horizon online linear mirror descent and exact
  KL-regularized Boltzmann updates); they do not model stochastic gradient noise in online mirror
  descent, neural function-approximation error in RLHF, or continuous action spaces.

### 7. [NeuralNoetherConservationAndAMGMTrainingDrift](../StandaloneProofs/OptimizationAndLearningTheory/NeuralNoetherConservationAndAMGMTrainingDrift.lean) ([Guide](../StandaloneProofs/OptimizationAndLearningTheory/NeuralNoetherConservationAndAMGMTrainingDrift.md))

**Topic:** Neural Noether Conservation, AM-GM Training Drift, In-Context Linear Attention & Dynamics–Gauge Unification

**Prior Art & Attribution**

- **B. T. Polyak (1963)**, *Gradient methods for minimizing functionals*, USSR Computational
  Mathematics and Mathematical Physics — classical Polyak–Łojasiewicz inequality and linear
  convergence of gradient descent.
- **S. S. Du, W. Hu, & J. D. Lee (NeurIPS 2018)**, *Algorithmic Regularization in Learning Deep
  Homogeneous Models: Layers are Automatically Balanced* — continuous balancedness conservation
  for factorized and homogeneous neural networks.
- **D. Kunin, J. Sagastuy-Brena, S. Ganguli, D. L. K. Yamins, & H. Tanaka (ICLR 2021)**,
  *Neural Mechanics: Symmetry and Broken Conservation Laws in Deep Learning Dynamics* — Noether
  conservation laws, weight-decay breaking, discrete `O(η²)` symmetry-breaking defects, and
  scale-invariant radial orthogonality / effective learning-rate decay.
- **J. M. Cohen, S. Kaur, Y. Li, J. Z. Kolter, & A. Talwalkar (ICLR 2021)**, *Gradient Descent
  on Neural Networks Typically Occurs at the Edge of Stability* — the `η λ = 2` stability boundary
  and Edge-of-Stability oscillation/blow-up trichotomy.
- **O. Press & L. Wolf (EACL 2017)** and **H. Inan, K. Khosravi, & R. Socher (ICLR 2017)** —
  input–output embedding weight tying (`W_U = W_E`).
- **J. von Oswald et al. (ICML 2023)**, **K. Ahn et al. (NeurIPS 2023)**, **R. Zhang, S. Frei,
  & P. L. Bartlett (JMLR 2024)**, and **A. Mahankali, T. B. Hashimoto, & T. Ma (ICLR 2024)** —
  in-context linear regression via preconditioned gradient descent in linear self-attention.
- **N. Srebro (2004)** — variational nuclear-norm characterization of factorized Frobenius cost;
  **L. R. Welch (1974)** — tight-frame coherence bound; **J. Behrmann et al. (ICML 2019)** —
  Banach contraction bi-Lipschitz invertibility of residual blocks; **J. Hansen & R. Ghrist
  (2019)** — cellular sheaf Laplacians and homological obstructions.

**Scope & Non-Claims**

- **Deterministic continuous-time and discrete-time gradient dynamics:** All Noether conservation,
  weight-decay contraction, and AM-GM drift laws are proved for deterministic gradient flow ODEs
  and exact gradient descent recurrences. Stochastic mini-batch noise, momentum/Adam adaptive
  preconditioning dynamics, and finite-precision floating-point rounding inside optimizer updates
  are outside the scope of this file.
- **Linear self-attention in-context regression:** Part III analyzes linear self-attention updates
  `w_{ℓ+1} = w_ℓ + η Γ Xᵀ (y - X w_ℓ)` on linear targets `y = X w*` and quadratic ridge risk; it
  does not claim equivalence to nonlinear softmax multi-head attention or general non-linear
  in-context tasks.
- **Structural algebraic and Lipschitz certificates only:** The cellular-sheaf obstruction survival
  bounds, RoPE commutant dimension collapse, discrete block-gauge cardinalities, and Pre-Norm GLU
  bi-Lipschitz / zero-collision quantization certificates are pure general-law theorems quantifying
  over arbitrary abstract weights and spaces (`M < √ε`, `dim H¹ > r`, etc.). No empirical neural
  network checkpoints are imported, and verifying that a trained model satisfies `M < √ε` or a
  particular `dim H¹` is outside the scope of these symbolic theorems.

### 8. [OptimalRecoveryMomentDualityAndCorruptedQueries](../StandaloneProofs/OptimizationAndLearningTheory/OptimalRecoveryMomentDualityAndCorruptedQueries.lean) ([Guide](../StandaloneProofs/OptimizationAndLearningTheory/OptimalRecoveryMomentDualityAndCorruptedQueries.md))

**Topic:** Optimal Recovery, Finite Moment-Matching Minimax Duality & Corrupted-Query Complexity

**Prior Art & Attribution**

- **Provenance Badge:** `Mechanization of Classical Theorem` + `Exact Sharpness & Unified Framework`.
- **Verified Literature Citations:**
  - **N. S. Bakhvalov**, "On the optimality of linear methods for operator approximation in
    convex classes of functions," *USSR Comput. Math. Math. Phys.* 11(4):244–249, 1971.
  - **Charles A. Micchelli, Theodore J. Rivlin & Shmuel Winograd**, "The recovery of functions
    from a finite number of data," *Numerische Mathematik* 26:191–200, 1976; and **Charles A.
    Micchelli & Theodore J. Rivlin**, "A Survey of Optimal Recovery," in *Optimal Estimation in
    Approximation Theory* (Plenum, 1977), pp. 1–54.
  - **Joseph F. Traub & Henryk Woźniakowski**, *A General Theory of Optimal Algorithms*
    (Academic Press, 1980) (Information-Based Complexity: radius of information and adaptive vs.
    nonadaptive optimality).
  - **Mahdi Ettehad & Simon Foucart**, "Instances of computational optimal recovery: dealing with
    observation errors," *SIAM/ASA Journal on Uncertainty Quantification* 9(4):1438–1456, 2021;
    and **Simon Foucart**, *Mathematical Pictures at a Data Science Exhibition* (Cambridge
    University Press, 2022).
  - **Yihong Wu & Pengkun Yang**, "Optimal estimation of Gaussian mixtures via denoised method of
    moments," *Annals of Statistics* 48(4), 2020 / "Chebyshev polynomials, moment matching, and
    optimal estimation of the unseen," *Annals of Statistics* 47(2), 2019 (moment-matching
    minimax duality).
  - **Alfréd Rényi**, "On a problem of information theory," *MTA Mat. Kut. Int. Közl.* 6:505–516,
    1961; **Stanisław M. Ulam**, *Adventures of a Mathematician* (1976); **Elwyn R. Berlekamp**,
    "Block coding for the binary symmetric channel with noiseless, delayless feedback," in *Error
    Correcting Codes* (Wiley, 1968); and **Andrzej Pelc**, "Searching games with errors—fifty
    years of coping with liars," *Theoretical Computer Science* 270(1–2):71–109, 2002.
  - **Akiko Takeda, Hiroyuki Mitsugi & Takafumi Kanamori**, "A unified classification model based
    on robust optimization," *ICML 2012* / *Neural Computation* 25(3), 2013.
- **Exact Contribution Beyond Literature:**
  - Mechanizes the full suite of optimal-recovery, noisy moment-matching, Helly variance,
    marginal-window Möbius ambiguity, Ulam–Rényi parity obstruction (`five_class_minimum`),
    exact `(k + 1)m + k` vs. `(2k + 1)m` corrupted coordinate-sum complexity, and conditional
    recheck vs. full-oracle floor theorems in one self-contained `0 sorry` Lean 4 development.

**Scope & Non-Claims**

- Optimal recovery on signal classes (`achievable_iff_zero_data`, `bounded_adaptive_zero_path`)
  requires convexity and central symmetry (`∀ x ∈ K, -x ∈ K`); the nonconvex `corners` witness
  explicitly demonstrates failure without convexity.
- Moment-matching duality (`attained_moment_matching_duality`, `simplex_noisy_affine_minimax`),
  marginal-window identifiability, Ulam–Rényi capacity, and sequential audits operate on finite
  discrete index spaces (`[Fintype ...]`); infinite-dimensional continuous-measure extensions are
  not treated in this file.
- Corrupted-query bounds assume deterministic worst-case adversaries (at most `k` arbitrary
  corruptions); stochastic/i.i.d. noise channel models are outside this file's scope.

### 9. [PACBayesQuantizedGeneralizationAndLoRARademacher](../StandaloneProofs/OptimizationAndLearningTheory/PACBayesQuantizedGeneralizationAndLoRARademacher.lean) ([Guide](../StandaloneProofs/OptimizationAndLearningTheory/PACBayesQuantizedGeneralizationAndLoRARademacher.md))

**Topic:** Finite Donsker–Varadhan, Catoni/McAllester Quantized PAC-Bayes & Balanced-LoRA Rademacher Complexity

**Prior Art & Attribution**

- **Provenance Badge:** `Mechanization of Known Theorem` + `Conditional Reduction / Cross-Domain Bridge`.
- **Verified Literature Citations:**
  - **Monroe D. Donsker and S. R. S. Varadhan (1975)**, *"Asymptotic evaluation of certain Markov
    process expectations for large time"*, *Communications on Pure and Applied Mathematics* 28 —
    variational representation of KL divergence (`𝔼_Q[f] ≤ KL(Q ‖ P) + log 𝔼_P[e^f]`).
  - **David A. McAllester (COLT 1999)**, *"Some PAC-Bayesian Theorems"*, *Machine Learning* 37(3),
    pp. 355–363.
  - **Peter L. Bartlett and Shahar Mendelson (JMLR 2002, 3)**, *"Rademacher and Gaussian
    Complexities: Risk Bounds and Structural Results"* — empirical Rademacher complexity of
    norm-bounded linear classes.
  - **Nathan Srebro (2004)**, *Learning with Matrix Factorizations*, PhD thesis, MIT — variational
    characterization of the matrix nuclear norm via `min_{B A = W} (‖B‖_F² + ‖A‖_F²) / 2`.
  - **Olivier Catoni (2007)**, *PAC-Bayesian Supervised Classification: The Thermodynamics of
    Statistical Learning*, IMS Lecture Notes–Monograph Series Vol. 56 — Catoni's
    exponential-moment PAC-Bayes bound.
  - **Sanae Lotfi, Marc Finzi, Yilun Kuang, Tim G. J. Rudner, Micah Goldblum, and Andrew Gordon
    Wilson (ICML 2024)**, *"Non-Vacuous Generalization Bounds for Large Language Models"* — `b`-bit
    quantized / SubLoRA finite-hypothesis PAC-Bayes bit-budget bounds.

**Scope & Non-Claims**

- Formalizes the deterministic/finite-expectation variational inequalities (Donsker–Varadhan,
  Catoni/McAllester algebraic ceilings, finite uniform-prior bit budgets, and exact finite-sample
  Rademacher sums). High-probability concentration over random i.i.d. data draws (Markov/Hoeffding
  tail events) is parameterized as an explicit hypothesis on the empirical moment-generating
  function rather than constructed over an infinite product measure space.
- Applies to finite hypothesis spaces `ι`, finite sample rosters `Fin n`, and real finite
  matrices; does not formalize continuous-measure PAC-Bayes posteriors, infinite-dimensional RKHS
  covering numbers, or data-dependent Rademacher symmetrization tails.

### 10. [PolynomialThresholdVCDimensionAndProceduralCapacityWalls](../StandaloneProofs/OptimizationAndLearningTheory/PolynomialThresholdVCDimensionAndProceduralCapacityWalls.lean) ([Guide](../StandaloneProofs/OptimizationAndLearningTheory/PolynomialThresholdVCDimensionAndProceduralCapacityWalls.md))

**Topic:** Polynomial-Threshold VC Dimension, Sauer–Shelah–Perles Growth, Radon Halfspace Ceilings & Procedural Boundary-Neuron Capacity Walls

**Prior Art & Attribution**

- **Provenance Badge:** `Mechanization of Known Theorem` (Parts I–III: Sauer–Shelah–Perles lemma,
  Radon's partition theorem, linear/affine/polynomial threshold VC ceilings, and $H$-fold Boolean
  combination product growth bounds) + `Conditional Reduction / Cross-Domain Bridge` (Part IV:
  parameter-space Veronese linearization and symbolic degree-$2^k$ instantiation to iterated
  complex-quadratic escape-time conjunctions and the 3-parameter `Quadro` boundary neuron).
- **Verified Literature Citations:**
  - **Johann Radon**, "Mengen konvexer Körper, die einen gemeinsamen Punkt enthalten,"
    *Mathematische Annalen* 83:113–115, 1921 (Radon's partition theorem in $\mathbb{R}^d$).
  - **Thomas M. Cover**, "Geometrical and statistical properties of systems of linear inequalities
    with applications in pattern recognition," *IEEE Transactions on Electronic Computers*
    EC-14(3):326–334, 1965 (dichotomy counting for linear and polynomial-feature thresholds).
  - **Hugh E. Warren**, "Lower bounds for approximation by nonlinear manifolds," *Transactions of
    the American Mathematical Society* 133(1):167–178, 1968; **Paul W. Goldberg & Mark R. Jerrum**,
    "Bounding the Vapnik–Chervonenkis dimension of concept classes parameterized by real numbers,"
    *Machine Learning* 18(2–3):131–148, 1995 (tighter real-algebraic Betti-number VC bounds
    $O(p \log(H D))$ for semi-algebraic / polynomial-threshold families).
  - **Vladimir N. Vapnik & Alexey Ya. Chervonenkis**, "On the uniform convergence of relative
    frequencies of events to their probabilities," *Theory of Probability and Its Applications*
    16(2):264–280, 1971 (VC dimension and growth function).
  - **Norbert Sauer**, "On the density of families of sets," *Journal of Combinatorial Theory,
    Series A* 13(1):145–147, 1972; **Saharon Shelah**, "A combinatorial problem; stability and
    order for models and theories in infinitary languages," *Pacific Journal of Mathematics*
    41(1):247–261, 1972 (Sauer–Shelah–Perles lemma).
  - **Martin Anthony & Peter L. Bartlett**, *Neural Network Learning: Theoretical Foundations*,
    Cambridge University Press, 1999 (VC bounds for linear, polynomial, and $H$-fold Boolean
    combinations of threshold units).
  - **Dağlı, Dağlı & Dağlı**, `arXiv:2612.10752` (2026) (finite-parameter complex-quadratic
    procedural boundary neurons and the 3-parameter axis-aligned `Quadro` escape-time aperture).

**Scope & Non-Claims**

- **Veronese linearization vs. real-algebraic geometry (Warren / Milnor–Thom / Goldberg–Jerrum):**
  Part III and Part IV establish the elementary Veronese linearization upper bound
  $M_k = \binom{p + D_k}{D_k}$ per degree-$D_k$ polynomial threshold in $p$ variables, yielding a
  total effective dimension $M_{\mathrm{tot}} = \sum_{k < H} \binom{p + D_k}{D_k}$ and VC ceiling
  $O(M_{\mathrm{tot}} \log M_{\mathrm{tot}})$ using purely combinatorial and linear-algebraic
  proofs (Sauer–Shelah–Perles + Radon). For free-coefficient degree-$D$ polynomial thresholds on
  $\mathbb{R}^p$ (`PolyThresholdClass p D`), the bound $\binom{p + D}{D}$ is sharp (as
  explicitly witnessed at $D = 1$ by `polyThreshold_one_shatters_simplex`). For low-parameter
  algebraic families with $p \ll \binom{p + D}{D}$ (such as $p = 3$ complex-quadratic iterations
  of degree $D_k = 2^k$), **Warren (1968)**, **Milnor–Thom (1964–1965)**, and
  **Goldberg–Jerrum (1995)** tighten the degree dependence from $\binom{p + D}{D}$ down to
  $O(p \log(H D))$ (hence $O(p H)$ for $D_k = 2^k$) using Morse-theoretic Betti-number bounds on
  real semi-algebraic varieties; those real-algebraic topology bounds are **not** formalized here.
- **Combinatorial capacity ceilings vs. probabilistic generalization:** This file proves exact
  deterministic dichotomy bounds and finite shattering impossibility ceilings. Probabilistic
  uniform-convergence theorems (double-sample symmetrization, Hoeffding/McDiarmid concentration,
  and PAC sample-complexity tails) are outside the scope of this module.
- **Exact real arithmetic:** Complex-quadratic escape-time predicates in Part IV are analyzed over
  exact $\mathbb{R}$ and $\mathbb{C}$, without finite-precision quantization or rounding effects.

### 11. [SmoothCrossEntropyLossAndTopologicalEmergence](../StandaloneProofs/OptimizationAndLearningTheory/SmoothCrossEntropyLossAndTopologicalEmergence.lean) ([Guide](../StandaloneProofs/OptimizationAndLearningTheory/SmoothCrossEntropyLossAndTopologicalEmergence.md))

**Topic:** Smooth Cross-Entropy Loss, Compositional Scaling Thresholds, and Topological Emergence

**Prior Art & Attribution**

- **Provenance:** **`Mechanization of Known Theorem`** + **`Exact Sharpening / Boundary Counterexample`** + **`Conditional Reduction / Cross-Domain Bridge`**.
- **Emergent Abilities & Compositional Metric Discontinuity:**
  - Jason Wei, Yi Tay, Rishi Bommasani, Colin Raffel, Barret Zoph, Sebastian Borgeaud, Dani
    Yogatama, Maarten Bosma, Denny Zhou, Donald Metzler, Ed H. Chi, Tatsunori Hashimoto, Oriol
    Vinyals, Percy Liang, Jeff Dean, and William Fedus (TMLR 2022, `arXiv:2206.07682`), *"Emergent
    Abilities of Large Language Models"* — empirical characterization of sharp capability jumps
    with scale.
  - Rylan Schaeffer, Brando Miranda, and Sanmi Koyejo (NeurIPS 2023, Outstanding Paper,
    `arXiv:2304.15004`), *"Are Emergent Abilities of Large Language Models a Mirage?"* — sharp
    apparent jumps in nonlinear/compositional multi-step metrics `(1 - ε)^T` induced by smooth
    power-law per-token error decay `ε(N) = C N^{-α}`.
- **Autoregressive Perturbation Coupling:**
  - Alessandro Abate, Frank Redig, and Ilya Tkachev (2014), *"On the effect of perturbation of
    conditional probabilities in total variation"*, *Statistics & Probability Letters* 88, pp. 1–8
    — finite-horizon perturbed conditional kernel total-variation bounds.
- **Compute-Optimal Scaling Laws:**
  - Jordan Hoffmann, Sebastian Borgeaud, Arthur Mensch, Elena Buchatskaya, Trevor Cai, Eliza
    Rutherford, Diego de Las Casas, Lisa Anne Hendricks, Johannes Welbl, Aidan Clark, Tom Hennigan,
    Eric Noland, Katie Millican, George van den Driessche, Bogdan Damoc, Aurelia Guy, Simon
    Osindero, Karen Simonyan, Erich Elsen, Jack W. Rae, Oriol Vinyals, and Laurent Sifre
    (DeepMind, 2022, `arXiv:2203.15556`), *"Training Compute-Optimal Large Language Models"* —
    compute-optimal parameter allocation `N*(C)` under `κ N D = C`.
- **Decision-Region Topology & Čech Nerve Euler Characteristic:**
  - Paul Alexandroff (1928) and Jean Leray (1945) — simplicial Čech nerve of a finite cover and
    Euler characteristic invariants.
  - Gregory Naitzat, Andrey Zhitnikov, and Lek-Heng Lim (JMLR 2020, `arXiv:2004.06093`),
    *"Topology of Deep Neural Networks"* — topological invariants of neural decision regions.
- **Exact Sharpenings & Bridges Formalized Here:**
  - Exact chain-rule slope lower bound `(T / 2) * v` at `halfSuccessErr T`, unbounded slope
    amplification, and joint Bernoulli / autoregressive trajectory TV / coarse pattern-event
    coupling (`compositional_trajectory_slope_amplification`,
    `compositional_slope_exceeds_any_threshold`, `compositional_cliff_ratio`,
    `autoregressive_exact_match_bernoulli_and_tv_bridge`).
  - Two-sided scale sandwich `N_fail ≤ N_exact* ≤ N*`, converse exponential failure wall below
    `N_fail`, multiplicative horizon scaling, and exact Chinchilla compute-budget biconditional
    (`exact_emergence_scale_iff`, `emergence_failure_wall_below_scale`,
    `emergence_threshold_sandwich`, `chinchilla_compute_for_emergence_threshold`).
  - Explicit everywhere-differentiable cross-entropy witness exhibiting a discontinuous Čech-nerve
    Euler-characteristic jump `0 → 1` and mandatory zero-margin / `≥ log 2` cross-entropy barrier
    (`smooth_ceLoss_genuine_topological_bifurcation`).

**Scope & Non-Claims**

- **Mechanism A (Compositional Amplification & Scaling Thresholds):** Applies to exact real-valued
  independent/uniform per-step error trajectories `(1 - ε)^T`, finite-alphabet discrete-time
  autoregressive policies (`[Fintype V]`), and deterministic parametric power laws
  `ε(N) = C N^{-α}` paired with exact Chinchilla allocation `chinchillaOptN`. Does not derive
  empirical scaling exponents `(α, α_c, β_c)` from finite-sample neural network optimization or
  data-manifold structure.
- **Mechanism B (Smooth Cross-Entropy to Topological Bifurcation):** Exhibits an explicit
  everywhere-differentiable 2-class real logit family `f : ℝ → ℝ → Fin 2 → ℝ` and proves the
  general IVT zero-margin / `≥ log 2` cross-entropy barrier for any continuous `C`-class score
  homotopy (`C ≥ 2`). Certifies that smoothness of `t ↦ ceLoss (f t x) y` does not prevent genuine
  discontinuous Čech-nerve and Euler-characteristic jumps in argmax decision topology; does not
  claim that every observed benchmark jump in large language models is topological rather than
  metric-induced.

---

## Automata & Observability (StandaloneProofs/AutomataAndObservability/, 9 files)

### 1. [AttentionFiniteStateMemoryAndSoftmaxRankWidths](../StandaloneProofs/AutomataAndObservability/AttentionFiniteStateMemoryAndSoftmaxRankWidths.lean) ([Guide](../StandaloneProofs/AutomataAndObservability/AttentionFiniteStateMemoryAndSoftmaxRankWidths.md))

**Topic:** Finite-State Memory, Hankel Rank, Stochastic Realization, and Softmax Delayed-Query Widths

**Prior Art & Attribution**

- **Leopold Kronecker** (1881), *"Zur Theorie der Elimination einer Variabeln aus zwei
  algebraischen Gleichungen,"* Monatsberichte der Königlich Preussischen Akademie der
  Wissenschaften zu Berlin, pp. 535–600 — Hankel rank characterization of rational and
  finite-linear-recurrence sequences.
- **Michel Fliess** (1974), *"Matrices de Hankel,"* Journal de Mathématiques Pures et
  Appliquées 53:197–222 — Hankel-matrix realization rank of formal power series and
  weighted/switched linear automata (`realizes_iff_hankel_finrank`,
  `width_ge_of_invertible_block`).
- **Yichuan Wang** (2025), *"Tight Streaming Lower Bounds for Deterministic Approximate
  Counting,"* Proceedings of the 2025 Annual ACM-SIAM Symposium on Discrete Algorithms
  (SODA 2025), Section 4 — rectangle/potential method adapted to scalar binary proportions
  in `quadratic_lower` and `subquarter_scaling`.
- **Classical analytic & geometric ingredients**: Gaussian quadrature and orthogonal-polynomial
  interior zeros on `[0, 1]` (Gauss 1814, `interior_roots_of_orthogonal`, `gaussian_moments`),
  Helly's theorem on finite convex intersections (Helly 1923, used via Mathlib in
  `affine_isLeast`), and prescribed-diagonal real Parseval frames / orthogonal projections
  (Schur 1923, Horn 1954, `prescribed_projection_diagonal`).
- **Exact sharpenings & constructions formalized in this file**:
  - Shifted Hilbert nonsingularity (`hilbert_det_ne_zero`) giving exact linear-width lower
    bounds and tight `⌈L / 2⌉` minimal width for single-needle uniform attention
    (`no_fixed_width_needle_realization`, `width_r_matches_two_r_outputs`, `least_width`).
  - Exact deterministic clock-free binary-mean state count `H(H+1)/2 + φ(H) - 1`
    (`exact_budget_iff`), sharp precision plateau (`precision_plateau_iff`, `first_budget_drop`),
    quadratic/linear phase transitions at `1/4` and `1/2` (`subquarter_scaling`,
    `subhalf_scaling`), and sharp `1/2` deterministic/stochastic floors.
  - Exact stochastic finite-horizon minimum `2m + 1` at every even horizon `2m` via Gaussian
    quadrature (`even_least_states`) alongside a `[0, 1]`-bounded `2H`-state reservoir
    (`bounded_reservoir`).
  - Exact all-width delayed-query softmax minimax errors (`orthogonal_width_iff`,
    `all_vertex_subset_isLeast`, `free_logits_isLeast`) and exact two-coordinate continuous
    affine minimax radius `affineRadius n` strictly beating all width-2 linear encoders for
    `n ≥ 4` (`affine_isLeast`, `free_affine_isLeast`, `affineRadius_lt_two_linear`).

**Scope & Non-Claims**

- `exact_budget_iff`, `precision_plateau_iff`, `first_budget_drop`, `quadratic_lower`,
  `subquarter_scaling`, and `subhalf_scaling` analyze **deterministic, time-homogeneous
  (clock-free)** finite-state automata over binary streams queried at arbitrary stopping
  horizons `≤ H`; randomized streaming algorithms or machines equipped with an external
  step counter have different state complexities.
- `states_ge_horizon_add_one`, `even_least_states`, and `phase_fit` govern **exact
  expected output** of finite-state time-homogeneous row-stochastic machines with
  unrestricted real readouts (the tight `(2m + 1)`-state phase machine uses flagged
  readouts strictly greater than `1`, while `bounded_reservoir` uses `2H` states for
  `[0, 1]`-bounded readouts); single-trajectory concentration bounds are not claimed.
- `width_ge_of_needle_prefix`, `no_fixed_width_needle_realization`, `least_width`, and
  `infinite_hankel_row_space` apply to **exact** real time-invariant linear realizations of
  the single-needle uniform-logit attention slice `1 / (k + 1)`; approximate fixed-horizon
  linear realizations are outside the exact Hankel rank criterion.
- `rowAchievable_iff_subspace`, `all_vertex_subset_isLeast`, `free_logits_isLeast`, and
  `free_affine_isLeast` measure worst-case uniform error over the Euclidean unit ball
  `‖v‖₂ ≤ 1` of scalar token values for value-linear encoders (and continuous two-coordinate
  affine decoders in Part VIII); unrestricted nonlinear continuous encoders of dimension
  `m ≥ 2` or average-case value distributions are not claimed.

### 2. [ChainOfThoughtParityAndSharpTrajectoryVariation](../StandaloneProofs/AutomataAndObservability/ChainOfThoughtParityAndSharpTrajectoryVariation.lean) ([Guide](../StandaloneProofs/AutomataAndObservability/ChainOfThoughtParityAndSharpTrajectoryVariation.md))

**Topic:** Chain-of-Thought Parity Breakthrough, Exponential Topological Amplification, and Sharp Trajectory Variation

**Prior Art & Attribution**

- **William Merrill & Ashish Sabharwal** (ICLR 2024), *"The Expressive Power of Transformers
  with Chain of Thought"* — time-to-depth expressivity of autoregressive Chain-of-Thought
  scratchpads over fixed-depth parallel architectures.
- **Anil Bhattacharyya** (1943), *"On a measure of divergence between two statistical populations
  defined by their probability distributions,"* Bull. Calcutta Math. Soc. 35:99–109 —
  Bhattacharyya coefficient / Hellinger affinity (`affinity`).
- **Lucien Le Cam** (1986), *Asymptotic Methods in Statistical Decision Theory*, Springer, and
  **Christopher A. Fuchs & Jeroen van de Graaf** (1999), *"Cryptographic Distinguishability
  Measures for Quantum-Mechanical States,"* IEEE Trans. Inf. Theory 45(4):1216–1227 — classical
  total-variation vs. affinity inequality `TV² + BC² ≤ 1` (`variation_sq_add_affinity_sq_le_one`).
- **Alessandro Abate, Frank Redig & Ilya Tkachev** (2014), *"On the effect of perturbation of
  conditional probabilities in total variation,"* Statistics & Probability Letters 88:1–8,
  Theorem 2 — sharp nonlinear `1 - ∏(1 - ε_t)` trajectory total-variation bound
  (`trajectory_tv_le_one_sub_prod`, `binary_trajectory_tv_attains_all_horizons`).
- **Jinshuo Dong, David Durfee & Ryan Rogers** (ICML 2020), *"Optimal Differential Privacy
  Composition for Exponential Mechanisms"* — adaptive bounded-range composition; Part VI
  evaluates the exact two-step, zero-global-parameter total-variation case
  (`adaptive_two_step_upper`, `adaptive_two_step_sharp`).
- **David Chiang & Peter Cholak** (ACL 2022) and **Federico Barbero et al.** (NeurIPS 2024) —
  constant-temperature Softmax attention dispersion vs. logarithmic logit-margin growth
  (`needle_mass_const_temp_tendsto_zero`, `needle_mass_ge_iff_log_margin`).
- **Exact constructions & unifications formalized in this file:**
  - Prefix-tree pullback characterization of deterministic autoregressive rollouts and the
    emergent pattern-grain disconnection witness (`decisionCell_arRollout_eq_trajectoryCell`,
    `emergent_pattern_grain_disconnection`).
  - Constant-width 1-bit parity CoT directly contrasted against quadratic/bilinear Möbius walls
    and fixed-temperature Softmax dispersion (`cot_breaks_quadratic_bilinear_parity_wall`,
    `cot_breaks_fixed_temp_single_step_attention_wall`).
  - Convex-step 1-bit dyadic CoT generating `2^(T - 1)` IVT-separated islands and an exponential
    `2^T - 1 ≤ m + 1` 1-layer ReLU width lower bound (`cot_exponential_pattern_islands`,
    `cot_exponential_relu_width_separation`).
  - Centered log-likelihood-ratio `1 / cosh` Softmax affinity bound and exact adaptive two-step
    composition attainment (`softmax_affinity_ge_inv_cosh`,
    `softmax_trajectory_variation_affinity_budget`, `adaptive_two_step_upper`,
    `adaptive_two_step_sharp`).

**Scope & Non-Claims**

- Part I–III analyze **exact deterministic real-valued** autoregressive rollouts and 1-hidden-layer
  real ReLU MLPs (`relu1DSkip`); they do not model finite-precision floating-point rounding or
  stochastic sampling noise in the CoT state transitions.
- `cot_breaks_quadratic_bilinear_parity_wall` contrasts 3-step 1-bit CoT against **degree `< 3`
  quadratic/bilinear readouts** on `{0, 1}³`; deeper or higher-degree polynomial networks can
  represent `parity3`.
- `cot_breaks_fixed_temp_single_step_attention_wall` proves dispersion for **fixed** inverse
  temperature `β_fixed` and **fixed** logit gap `Δ_fixed` as context length `N → ∞`; architectures
  whose inverse temperature scales logarithmically with `N` can avoid dispersion.
- Parts IV–VI govern **finite-alphabet discrete-time** autoregressive policies (`[Fintype V]`,
  `[Nonempty V]`) under exact total variation (`(1 / 2) * ∑ |p v - q v|`) and exact Softmax
  conditional laws; `adaptive_two_step_upper` and `adaptive_two_step_sharp` solve the exact
  two-step (`T = 2`) equal-budget adaptive case rather than arbitrary horizon `T ≥ 3`.

### 3. [CoalgebraicBisimulationAndObservabilityQuotient](../StandaloneProofs/AutomataAndObservability/CoalgebraicBisimulationAndObservabilityQuotient.lean) ([Guide](../StandaloneProofs/AutomataAndObservability/CoalgebraicBisimulationAndObservabilityQuotient.md))

**Topic:** Coalgebraic Bisimulation Quotients, Kalman Observability & Switched Hankel Realization

**Prior Art & Attribution**

- **Provenance Badge:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample` + `Conditional Reduction / Cross-Domain Bridge`.
- **Behavioral Minimization, Coalgebraic Reflection & Finite-State Bounds:**
  - Edward F. Moore (1956), *"Gedanken-experiments on sequential machines"*, in *Automata Studies*
    (C. E. Shannon & J. McCarthy, eds., Princeton Univ. Press), pp. 129–153 — state
    distinguishability bound `N - 1` (and `N - 2` with non-constant observations) for `N`-state
    deterministic finite machines.
  - John Myhill (1957) and Anil Nerode (1958), *"Linear automaton transformations"*, *Proceedings of
    the AMS* 9(4), pp. 541–544 — canonical minimal behavioral quotient.
  - Jan J. M. M. Rutten (2000), *"Universal coalgebra: a theory of systems"*, *Theoretical Computer
    Science* 249(1), pp. 3–80 — bisimulation quotients and final/minimal coalgebraic reflection.
- **Continuous-State Kalman Observability, Hankel Realization & Rank-1 Transitions:**
  - Rudolf E. Kalman (1960), *"On the General Theory of Control Systems"*, *Proceedings of the 1st
    IFAC World Congress*, Moscow, pp. 481–492 — linear state-space observability matrix,
    Cayley–Hamilton `d`-step observability collapse, and observability quotient.
  - Jack W. Carlyle and Azaria Paz (1971), *"Realizations by stochastic finite automata"*, *Journal
    of Computer and System Sciences* 5(1), pp. 26–40 — Hankel rank realization characterization.
  - Michel Fliess (1974), *"Matrices de Hankel"*, *Journal de Mathématiques Pures et Appliquées*
    53, pp. 197–222 — finite Hankel rank characterization of weighted rational series and bilinear
    realizations.
  - Stefan Kiefer (2020), *"Notes on Equivalence and Minimization of Weighted Automata"*,
    `arXiv:2009.01217` — concise modern presentation of Hankel matrix rank and short distinguishing
    words.
  - Songlin Yang, Jan Kautz, and Ali Hatamizadeh (ICLR 2025), *"Gated Delta Networks: Improving
    Mamba2 with Delta Rule"* — rank-1 generalized Householder / delta-rule state transitions
    (`A = α (I - β k kᵀ)`), shown here to satisfy a universal degree-2 annihilator giving
    dimension-independent horizon-1 observability collapse.

**Scope & Non-Claims**

- Parts I–IV apply to deterministic typed transition systems with declared generator rosters and
  observation maps. They prove universal existence, idempotence, exact product minimization, and
  sharp horizon bounds for behavioral quotients; they do not prove algorithmic time complexity
  (e.g., `O(n log n)` Hopcroft partition refinement) or cover nondeterministic/probabilistic
  bisimulation.
- Parts V–VI apply to finite-dimensional exact linear (and finitely switched linear) state-space
  systems over commutative rings or fields. The Cayley–Hamilton horizon-`d - 1` collapse,
  rank-1 Householder horizon-1 collapse, and Hankel rank characterizations rely on exact linearity;
  nonlinear recurrent activations and noisy state observations are outside the scope of these exact
  algebraic collapses.

### 4. [DeltaNetObservabilityActionSupportAndJointMemory](../StandaloneProofs/AutomataAndObservability/DeltaNetObservabilityActionSupportAndJointMemory.lean) ([Guide](../StandaloneProofs/AutomataAndObservability/DeltaNetObservabilityActionSupportAndJointMemory.md))

**Topic:** Gated DeltaNet Exact Observability, Attainable Action-Support Balls, and Joint Memory Realization

**Prior Art & Attribution**

- **Songlin Yang, Jan Kautz & Ali Hatamizadeh** (ICLR 2025), *"Gated Delta Networks:
  Improving Mamba2 with Delta Rule"* — native Gated DeltaNet state recurrence
  `S' = S (α (I - β k kᵀ)) + β v kᵀ` formalized in `gatedDeltaOp` and `deltaMemUpdate`.
- **Rudolf E. Kálmán** (1960), *"On the General Theory of Control Systems,"* Proc. 1st IFAC
  World Congress, pp. 481–492 — finite-dimensional linear observability and minimal
  distinguishing horizons generalized here to switched linear / fixed-alphabet DeltaNet
  query rosters (`exists_short_word_for_query_roster`, `native_complete_horizon`).
- **Ronald G. Douglas** (1966), *"On Majorization, Factorization, and Range Inclusion of
  Operators on Hilbert Space,"* Proc. Amer. Math. Soc. 17(2):413–415 — operator
  factorization criterion adapted to finite-dimensional joint memory consistency
  (`bounded_factor`, `joint_gram_iff`).
- **Exact constructions & characterizations formalized in this file:**
  - Exact ordered key-overlap route characterization, non-cancellation at first detection,
    and arbitrary-order gate contrasts (`exists_route_of_gap`, `exists_gap_of_route`,
    `gap_eq_route_at_first`, `detectable_by_iff_route_by`, `contrast_eq_route`).
  - Sharp matching lower bound attaining `dim(E) - rank(Q)` at every width and positive
    query rank (`sharp_at_every_query_rank`), plus exact attainable output balls, common
    decision criteria, Gram-matrix joint consistency, and finite-controller continuation
    horizons (`attainable_output_ball`, `common_decision_iff`, `native_joint_gram`,
    `exists_short_controller_witness`).

**Scope & Non-Claims**

- All theorems analyze **exact real-valued linear/affine** Gated DeltaNet memory recurrences
  `S' q = S (α (q - β ⟨k, q⟩ k)) + β ⟨k, q⟩ v` over real inner-product key spaces and real
  normed/inner-product value spaces; finite-precision floating-point rounding is outside scope.
- `native_complete_horizon`, `reached_iff_native`, and `attainable_output_ball` fix the
  letter-to-write map `W : A → Write E F` across both trajectories (or evaluate source
  discrepancies explicitly in `observed_eq_memory_add_sources`); full multi-layer Transformer
  attention feedback into future keys is handled only when abstracted as a finite-state
  controller (`deltaController`).
- `attainable_output_ball` and `native_joint_gram` characterize consistency with **some**
  initial linear operator `S` of operator norm `≤ B`; reachability of that matrix `S` from
  a specific earlier token prefix is a separate property of the upstream context.

### 5. [DiffusionScoreSDEGeometryAndTweedieEulerWall](../StandaloneProofs/AutomataAndObservability/DiffusionScoreSDEGeometryAndTweedieEulerWall.lean) ([Guide](../StandaloneProofs/AutomataAndObservability/DiffusionScoreSDEGeometryAndTweedieEulerWall.md))

**Topic:** Diffusion Score-SDE Geometry, Tweedie–Fisher Score-Euler Fold Wall, Behavioral Motifs, Space–Time Holonomy & Commitment Kinematics

**Prior Art & Attribution**

- **Diffusion, Empirical Bayes & Flow Matching:**
  - Herbert Robbins (1956), *"An Empirical Bayes Approach to Statistics"*, *Proceedings of the Third
    Berkeley Symposium on Mathematical Statistics and Probability* Vol. 1, pp. 157–163 — Empirical
    Bayes / Tweedie's formula connecting optimal Gaussian denoising to the score function.
  - Pascal Vincent (2011), *"A Connection Between Score Matching and Denoising Autoencoders"*,
    *Neural Computation* 23(7), pp. 1661–1674 — denoising score-matching Pythagorean equivalence.
  - Yang Song, Jascha Sohl-Dickstein, Diederik P. Kingma, Abhishek Kumar, Stefano Ermon, and
    Ben Poole (ICLR 2021), *"Score-Based Generative Modeling through Stochastic Differential
    Equations"* — VP-SDE / Ornstein–Uhlenbeck diffusion and probability-flow ODE sampling.
  - Yaron Lipman, Ricky T. Q. Chen, Heli Ben-Hamu, Maximilian Nickel, and Matt Le (ICLR 2023),
    *"Flow Matching for Generative Modeling"* — conditional flow-matching velocity regression.
  - Marco Cuturi (NeurIPS 2013) and Gabriel Peyré & Marco Cuturi (2019), *Computational Optimal
    Transport* — entropic optimal transport Gibbs plans and Sinkhorn scaling.
  - Eduardo H. Zarantonello (1960) — strongly monotone Lipschitz operator bijectivity via
    Hilbert-space contraction; Jens Behrmann, Will Grathwohl, Ricky T. Q. Chen, David Duvenaud,
    and Jörn-Henrik Jacobsen (ICML 2019), *"Invertible Residual Networks"*.
- **Behavioral Minimization & Moore Bounds:**
  - Edward F. Moore (1956), *"Gedanken-experiments on sequential machines"*, *Automata Studies*,
    pp. 129–153 — state distinguishability bound `N - 1` / `N - 2` for deterministic machines.
  - John Myhill (1957) and Anil Nerode (1958), *"Linear automaton transformations"*, *Proc. AMS*
    9(4), pp. 541–544 — canonical minimal behavioral quotient.
  - Jan J. M. M. Rutten (2000), *"Universal coalgebra: a theory of systems"*, *Theoretical
    Computer Science* 249(1), pp. 3–80 — bisimulation quotients and coalgebraic reflection.
- **Causal Abstraction, Lumpability, Discrete Hodge & LoRA Subspace Invariance:**
  - Atticus Geiger, Hanson Lu, Thomas F. Icard, and Christopher Potts (NeurIPS 2021) and
    Atticus Geiger et al. (JMLR 2025, 26), *"Causal Abstraction: A Theoretical Foundation for
    Mechanistic Interpretability"* — interchange-faithful causal abstraction alignment.
  - Aaron Mueller et al. (ICML 2025), *"MIB: A Mechanistic Interpretability Benchmark"*.
  - John G. Kemeny and J. Laurie Snell (1960), *Finite Markov Chains* — strong lumpability.
  - Beno Eckmann (1944) and Lek-Heng Lim (2020), *"Hodge Laplacians on Graphs"*, *SIAM Review*
    62(3) — combinatorial Hodge decomposition and harmonic energy floors.
  - Edward J. Hu et al. (ICLR 2022), *"LoRA: Low-Rank Adaptation of Large Language Models"*.
- **Threshold Complexity, Tseitin Cohomology & Chain-of-Thought Expressivity:**
  - Marvin Minsky and Seymour Papert (1969), *Perceptrons*, MIT Press — unbounded-weight
    threshold-degree lower bound (`deg ≥ n`) for `n`-bit parity.
  - Grigori S. Tseitin (1968), *"On the complexity of derivation in propositional calculus"*, and
    Eli Ben-Sasson & Avi Wigderson (JACM 2001) — Tseitin graph-parity contradictions.
  - Miles Turpin et al. (NeurIPS 2023), Tamera Lanham et al. (2023), and William Merrill &
    Ashish Sabharwal (ICLR 2024), *"The Expressive Power of Transformers with Chain of Thought"*.

**Scope & Non-Claims**

- **Diffusion & Score-Euler Geometry:** Applies to finite isotropic Gaussian mixtures
  (`c_j ∈ E`, `π_j > 0`, `σ > 0`) in real inner-product / Hilbert spaces and explicit single-step
  or finite-step Euler maps. Does not formalize continuous-time Itô stochastic differential
  equation existence/uniqueness, infinite-dimensional score approximation error, or higher-order
  multi-step ODE solvers (Heun / DPM-Solver).
- **Behavioral Minimization & Causal Abstraction:** Applies to deterministic typed transition
  systems with declared generator rosters and observation maps, and exact (zero-error)
  interchange-faithful causal abstractions. Does not prove algorithmic partition-refinement time
  complexity (e.g., `O(n log n)` Hopcroft minimization), probabilistic bisimulation, or graded
  approximate interchange accuracy (`IIA < 1`).
- **Space–Time Locality & Reasoning Bounds:** Applies to exact Boolean hypercube parity,
  explicit finite-graph `ZMod 2` Tseitin systems with a spanning tree, and deterministic finite-
  horizon causal cones. Establishes worst-case information-theoretic / algebraic separation walls
  and does not certify semantic correctness or average-case learning complexity.
- **Commitment Kinematics:** Applies to discrete-time additive-group / seminormed trajectories
  and finite exceedance knot schedules; guarantees exact algebraic identities and sufficient
  zero-flip clearance certificates conditional on caller-supplied Lipschitz or total-variation
  bounds, without asserting empirical training-run convergence or stochastic generalization.

### 6. [DiscreteLinearDynamicsSchurJuryAndBernsteinEnclosures](../StandaloneProofs/AutomataAndObservability/DiscreteLinearDynamicsSchurJuryAndBernsteinEnclosures.lean) ([Guide](../StandaloneProofs/AutomataAndObservability/DiscreteLinearDynamicsSchurJuryAndBernsteinEnclosures.md))

**Topic:** Discrete Linear Dynamics, Schur–Jury Stability, Bernstein Enclosures, and Exact Piecewise-Polynomial Knot Tests

**Prior Art & Attribution**

- **Discrete-Time Spectral Stability & Schur–Jury Criteria**
  (`Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`):
  - Israel Gelfand (1941), *"Normierte Ringe"*, *Matematicheskii Sbornik* 9(51):3–24 — spectral
    radius formula `ρ(a) = lim ‖a^n‖^(1/n)` underlying `tendsto_norm_pow_iff_spectralRadius_lt_one`.
  - Issai Schur (1917), *"Über Potenzreihen, die im Innern des Einheitskreises beschränkt sind"*,
    *Journal für die reine und angewandte Mathematik* 147:205–232, and Eliahu I. Jury (1964),
    *Theory and Application of the z-Transform Method*, Wiley — exact algebraic necessary and
    sufficient conditions for all roots of a real polynomial or real `2 × 2` matrix to lie in the
    open unit disk (`schur_two_iff`, `schur_matrix_two_iff`, `schur_companion_two_iff`).
  - Gaston Floquet (1883), *"Sur les équations différentielles linéaires à coefficients périodiques"*,
    *Annales Scientifiques de l'ÉNS* 12:47–88 — discrete periodic monodromy reduction
    (`periodic_one_lap`).
  - Lloyd N. Trefethen and Mark Embree (2005), *Spectra and Pseudospectra: The Behavior of
    Nonnormal Matrices and Operators*, Princeton University Press — non-normal transient growth
    despite zero spectral radius (`nonnormal_transient`, `nonnormal_transient_schur_stable`).
- **Ordered-Field Bernstein Enclosures & Exact Rational Bounds**
  (`Mechanization of Known Theorem` + `Conditional Reduction / Cross-Domain Bridge`):
  - Sergei N. Bernstein (1912), *"Démonstration du théorème de Weierstrass fondée sur le calcul des
    probabilités"*, *Communications of the Kharkov Mathematical Society* 13:1–2 — Bernstein basis
    polynomials, nonnegativity, and partition of unity (`bernstein_eval_nonneg`,
    `bernstein_eval_sum`).
  - Rida T. Farouki (2012), *"The Bernstein polynomial basis: A centennial retrospective"*,
    *Computer Aided Geometric Design* 29(6):379–419 — convex-hull enclosure property of Bernstein
    coefficients (`bernstein_hull`, `bernstein_hull_Icc`) and rational Bézier/Bernstein ratio bounds
    (`ratio_lower_bound`, `ratio_upper_bound`).
- **Piecewise-Polynomial Knot Tests, Signed Hinges, Capacity Cones & Separable Loss**
  (`Exact Sharpening / Boundary Counterexample` + `Conditional Reduction / Cross-Domain Bridge`):
  - Exact radical-free ordered-field formulation of piecewise-affine and piecewise-quadratic knot
    minimization (`quadratic_piece_min`, `knot_min_attained`, `knot_test`, `knot_min_quadratic`),
    joint multi-hinge ReLU evaluation on a shared parameter (`hingeSum_knot_test`, `one_hinge_test`),
    the radical-free quadratic-vs-linear capacity cone equivalence (`cone_iff_forall_rho`,
    `anchored_mem_Icc`), finite preconnected sign-cover reduction (`finite_cover`), and the strict
    rational convexification-loss witness (`hull_strict_witness`).

**Scope & Non-Claims**

- **Discrete-Time Linear & Affine Dynamics Scope:** Part I holds over arbitrary rings and modules
  (with noncommuting transition operators); Part II's `tendsto_norm_pow_iff_spectralRadius_lt_one`
  requires a complete complex normed algebra with `‖1‖ = 1` (complex Banach algebra), and
  `schur_two_iff` / `schur_matrix_two_iff` govern real degree-2 polynomials and real `2 × 2`
  matrices only (higher-degree Jury tables `d ≥ 3` are not claimed here).
- **Nonlinear Systems Boundary:** Linearized stability criteria (`ρ(A) < 1`, Schur–Jury) certify
  exact linear/affine recurrences and local Jacobians; they do not by themselves establish global
  asymptotic stability of nonlinear maps without an additional contraction or Lyapunov argument.
- **Bernstein & Sign-Cover Scope:** `bernstein_hull` and `bernstein_hull_Icc` assume the polynomial
  is already expressed in the degree-`n` Bernstein basis over a linearly ordered field `K`; basis
  conversion complexity and subdivision tightness rates are outside this module. Likewise,
  `finite_cover` is the logical soundness kernel for a finite exact sign cover; root isolation and
  cell coverage are explicit hypotheses rather than an extracted numerical root isolator.
- **One-Parameter Piecewise-Polynomial Scope:** Part IV characterizes exact global extrema on a
  one-dimensional closed interval `[l, u]` over any linearly ordered field `K` (including `ℚ` with
  no square roots); multivariable piecewise-quadratic optimization is outside scope.

### 7. [NonlinearAttentionMemoryIntervalsAndTemperatureProbes](../StandaloneProofs/AutomataAndObservability/NonlinearAttentionMemoryIntervalsAndTemperatureProbes.lean) ([Guide](../StandaloneProofs/AutomataAndObservability/NonlinearAttentionMemoryIntervalsAndTemperatureProbes.md))

**Topic:** Nonlinear Attention Memory, Continuous Interval Universality, Temperature Probes, and Multichannel Frontiers

**Prior Art & Attribution**

- **Georg Cantor** (1883) & **Heinrich Tietze** (1915) — Cantor-set homeomorphism and continuous
  Tietze extension underlying `universal_cantor`, `universal_interval`, and
  `continuous_sparse_recovery`.
- **Yichuan Wang** (SODA 2025), *"Tight Streaming Lower Bounds for Deterministic Approximate
  Counting"* — streaming/attention state-complexity framing extended here to compact-metric,
  Lipschitz-interval, and odd-horizon stochastic binary-mean machines.
- **Leopold Kronecker** (1881), **Michel Fliess** (1974), **Augustin-Louis Cauchy** (1841), and
  **Rudolf Radau** (1880) — Hankel realization rank, Cauchy inverse row certificates, and
  Gauss–Radau quadrature extended to multichannel Kronecker Hankel blocks and near-unit
  relative tolerances.
- **Gaspard de Prony** (1795) & **Peter Gustav Lejeune Dirichlet** — uniqueness of finite real
  exponential sums (Chebyshev system via Rolle's theorem in `exponential_coefficients_zero`,
  Vandermonde recovery in `moments_injective_on_sparse` and `grid_iff_all`).
- **Classical topological & convex-geometric foundations**: Borsuk–Ulam / connected-sphere IVT
  antipodal coincidence (`scalar_encoder_error`), Hausdorff-dimension monotonicity under locally
  Lipschitz maps (`locally_lipschitz_decoder_width`), and Krein–Milman / Hahn–Banach separation
  for finite polytopes (`query_max_vertex`, `vertex_exposing_query`).
- **Exact sharpenings & constructions formalized in this file:**
  - Exact `H + 1` stochastic state minimum at every positive horizon (including strictly positive
    `2m + 2`-state odd-horizon realizations in `odd_positive_attained` and `least_states`).
  - Token-count-independent continuous `2k`-coordinate sparse softmax memory strictly beating
    linear encoders (`continuous_sparse_softmax`, `sparse_strict_linear_gap`), plus sharp
    convex-hull vertex and equal-multiplicity one-number widths (`key_hull_one_number`,
    `equal_vertex_multiplicity`).
  - Exact incidence-rank probe complexity for inverse-temperature readout equivalence and exact
    `m + n - gcd(m, n)` formula on arithmetic-progression logits (`least_comparisons`,
    `all_iff_common_period`, `least_arithmetic_comparisons`).
  - Matching multichannel Hankel lower/upper bounds (`channel_joint_lower`, `channel_joint_upper`)
    and tight near-unit relative-error scaling (`near_unit_all_horizons`).

**Scope & Non-Claims**

- `universal_cantor` and `universal_interval` rely on **unrestricted real-number precision** in
  the initial seed `x ∈ [0, 1]`; as `depth_lipschitz_cost` and `misses_binary_table` prove,
  imposing any finite Lipschitz constant breaks universality and forces doubly exponential
  packing sensitivity.
- `least_states` and `odd_positive_attained` concern **exact expected output** of time-homogeneous
  finite-state row-stochastic machines with unrestricted real readouts; `strict_rows_force_signed`
  proves that strictly positive transitions must use readouts outside `[0, 1]`.
- `continuous_sparse_softmax` attains error `1 / √(k + 1)` uniformly on the **Euclidean unit ball**
  `‖v‖₂ ≤ 1` using a continuous nonlinear encoder and Tietze-extended decoder; it does not claim
  low computational complexity or linear decodability.
- `channel_joint_lower`, `channel_joint_upper`, and `near_unit_all_horizons` govern **stationary
  real linear recurrences** approximating the reciprocal kernel `k ↦ 1 / (k + 1)` on finite
  horizons `0 ≤ k ≤ H`; nonlinear or time-varying mechanisms are outside their lower bounds.

### 8. [SharpEntropyContinuityAndSpeculativeDecodingCoupling](../StandaloneProofs/AutomataAndObservability/SharpEntropyContinuityAndSpeculativeDecodingCoupling.lean) ([Guide](../StandaloneProofs/AutomataAndObservability/SharpEntropyContinuityAndSpeculativeDecodingCoupling.md))

**Topic:** Sharp Shannon Entropy Continuity Moduli, Speculative Decoding Maximal Coupling, Stochastic Coupling-Reset Rollouts, and Blackwell–QIF Response Quotients

**Prior Art & Attribution**

- **Sharp Entropy Continuity & Causal Emergence 2.0:**
  - John G. Kemeny and J. Laurie Snell (1960), *Finite Markov Chains*, Van Nostrand — strong
    lumpability of finite Markov chains.
  - Mark Fannes (1973), *"A continuity property of the entropy density for spin lattice systems"*,
    *Communications in Mathematical Physics* 31, pp. 291–294 — first entropy continuity estimate.
  - Koenraad M. R. Audenaert (2007), *"A sharp continuity estimate for the von Neumann entropy"*,
    *Journal of Physics A: Mathematical and Theoretical* 40(28), pp. 8127–8136 — sharp
    Fannes–Audenaert inequality.
  - Zhen Zhang (2007), *"Estimating mutual information via Kolmogorov distance"*, *IEEE Transactions
    on Information Theory* 53(9), pp. 3280–3282 — sharp classical Shannon entropy continuity bound.
  - Siu-Wai Ho and Raymond W. Yeung (2010), *"The Interplay Between Entropy and Variational
    Distance"*, *IEEE Transactions on Information Theory* 56(12), pp. 5906–5929 — exact classical
    sharp entropy continuity `|H(p) - H(q)| ≤ T log(m - 1) + h₂(T)` for `T ≤ 1 - 1/m` and sharpness
    attainment.
  - Igal Sason (2013), *"Entropy Bounds for Discrete Random Variables via Maximal Coupling"*,
    *IEEE Transactions on Information Theory* 59(11), pp. 7118–7131 — maximal-coupling proofs.
  - Erik P. Hoel, Larissa Albantakis, and Giulio Tononi (PNAS 2013, 110(49)), *"Quantifying causal
    emergence shows that macro can beat micro"*; Erik Hoel (2025, `arXiv:2503.13395`), *"Causal
    Emergence 2.0: Quantifying emergent complexity"* — size-free causal primitives (`Det`, `Deg`,
    `CP`) and uniform fiber averaging.
- **Autoregressive TV Coupling, Birkhoff–Hopf Contraction & Blackwell–QIF:**
  - David Blackwell (1953), *"Equivalent Comparisons of Experiments"*, *Annals of Mathematical
    Statistics* 24(2), pp. 265–272 — Blackwell channel ordering / garbling equivalence.
  - Garrett Birkhoff (1957), *"Extensions of Jentzsch's theorem"*, *Transactions of the AMS* 85(1),
    pp. 219–227; Eberhard Hopf (1963), *"An inequality for positive linear integral operators"*,
    *J. Math. Mech.* 12(5), pp. 683–692; Eugene Seneta (1981; 2nd ed. 2006), *Non-negative Matrices
    and Markov Chains*, Springer — projective/TV `tanh(Ω / 4)` contraction.
  - Mark S. Pinsker (1964), Imre Csiszár (1967), and Solomon Kullback (1967) — Pinsker's inequality.
  - Alessandro Abate, Frank Redig, and Ilya Tkachev (2014), *"On the effect of perturbation of
    conditional probabilities in total variation"*, *Statistics & Probability Letters* 88, pp. 1–8 —
    sharp multiplicative product-measure TV bound `1 - ∏ (1 - ε_t)`.
  - Mário S. Alvim, Konstantinos Chatzikokolakis, Annabelle McIver, Carroll Morgan, Catuscia
    Palamidessi, and Geoffrey Smith (2020), *The Science of Quantitative Information Flow*,
    Springer — posterior `g`-vulnerability and Blackwell–QIF data-processing inequalities.
- **Speculative Decoding Maximal Coupling & KL-Regularized RLHF:**
  - Yaniv Leviathan, Matan Kalman, and Yossi Matias (ICML 2023), *"Fast Inference from Transformers
    via Speculative Decoding"* — rejection-sampling coupling preserving the exact target
    distribution with acceptance probability `1 - d_TV(p, q)` and geometric expected length.
  - Charlie Chen, Sebastian Borgeaud, Geoffrey Irving, Jean-Baptiste Lespiau, Laurent Sifre, and
    John Jumper (2023, `arXiv:2302.01318`), *"Accelerating Large Language Model Decoding with
    Speculative Sampling"*.
  - Ziteng Sun, Ananda Theertha Suresh, Jae Hun Ro, Ahmad Beirami, Himanshu Jain, Felix Yu, Michael
    Riley, and Sanjiv Kumar (NeurIPS 2023, `arXiv:2310.15141`), *"SpecTr: Fast Speculative Decoding
    via Optimal Transport"* — optimal transport / maximal coupling formulation.
  - Rafael Rafailov, Archit Sharma, Eric Mitchell, Stefano Ermon, Christopher D. Manning, and
    Chelsea Finn (NeurIPS 2023), *"Direct Preference Optimization"* — exponentially tilted optimal
    RLHF policy `p_β ∝ q₀ exp(β r)`.

**Scope & Non-Claims**

- **Finite discrete spaces & natural logarithms:** All theorems apply to finite discrete alphabets
  and state spaces (`[Fintype _]`), finite-horizon autoregressive policies (`T : ℕ`), and classical
  (commutative) Shannon entropy with natural logarithms (`Real.log`); no quantum/von Neumann
  entropy or continuous-measure optimal transport statements are made.
- **Causal Emergence 2.0 sensitivity:** The sharp entropy continuity moduli hold for finite alphabet
  sizes `n ≥ 2` under exact probability normalization (explicitly shown necessary by
  `shannonEnt_sub_le_qaryEntropy_needs_normalisation`). Empirical Causal Emergence 2.0 scores remain
  sensitive to the choice of macro-partition `π`; no partition-search optimality is claimed.
- **Speculative decoding speedup & hardware overhead:** Single-token (and i.i.d./chained per-step)
  rejection-sampling speculative coupling is formalized on finite vocabularies. Wall-clock speedup
  formulas assume constant draft-to-target latency ratios `c ≥ 0` and do not model KV-cache memory
  bandwidth, batching contention, or tree-attention verification overhead.
- **Coupling-reset rollouts:** The multiplicative trajectory divergence bound `1 - (1 - p)^T`
  strictly sharpens linear union bounds `T * p` for `T ≥ 2, 0 < p ≤ 1` and remains `< 1` for all
  finite `T` when `p < 1`, but approaches `1` as `T → ∞` unless per-step drift scales as `o(1/T)` or
  post-divergence contraction `α < 1` applies.

### 9. [StateSpaceModelsDeltaNetHouseholderAndExpressivity](../StandaloneProofs/AutomataAndObservability/StateSpaceModelsDeltaNetHouseholderAndExpressivity.lean) ([Guide](../StandaloneProofs/AutomataAndObservability/StateSpaceModelsDeltaNetHouseholderAndExpressivity.md))

**Topic:** State-Space Models, Gated DeltaNet Householder Geometry, Kaczmarz ICL & Expressivity Walls

**Prior Art & Attribution**

- **Continuous-State Kalman Observability, Hankel Realization & Krylov Bounds**
  (`Mechanization of Known Theorem` + `Conditional Reduction / Cross-Domain Bridge`):
  - Rudolf E. Kalman (1960), *"On the General Theory of Control Systems"*, *Proceedings of the 1st
    IFAC World Congress*, Moscow, pp. 481–492 — linear state-space observability matrix,
    Cayley–Hamilton `d`-step observability collapse, and observability quotient.
  - Popov–Belevitch–Hautus (PBH) observability criterion — diagonal linear system observability
    (distinct eigenvalues and nonzero readout weights).
  - Jack W. Carlyle and Azaria Paz (1971), *"Realizations by stochastic finite automata"*,
    *Journal of Computer and System Sciences* 5(1), pp. 26–40; Michel Fliess (1974),
    *"Matrices de Hankel"*, *Journal de Mathématiques Pures et Appliquées* 53, pp. 197–222;
    Stefan Kiefer (2020), *"Notes on Equivalence and Minimization of Weighted Automata"*,
    `arXiv:2009.01217`.
  - Thomas Zaslavsky (1975), *"Facing up to arrangements: face-count formulas for partitions of
    space by hyperplanes"*, *Memoirs of the AMS* 154 — hyperplane-arrangement region counting bound.
- **Complex-Rotation SSM Stability, RoPE-as-Unitary-SSM & LRU Normalization**
  (`Mechanization of Known Theorem` + `Conditional Reduction / Cross-Domain Bridge`):
  - Albert Gu, Karan Goel, and Christopher Ré (ICLR 2022), *"Efficiently Modeling Long Sequences
    with Structured State Spaces"* (S4).
  - Antonio Orvieto, Samuel L. Smith, Albert Gu, Anushan Fernando, Caglar Gulcehre, Razvan Pascanu,
    and Soham De (ICML 2023), *"Resurrecting Recurrent Neural Networks for Long Sequences"* —
    Linear Recurrent Unit (LRU) complex diagonalization and exact `γ = √(1 - r²)` steady-state
    variance normalization.
  - Albert Gu and Tri Dao (2023), *"Mamba: Linear-Time Sequence Modeling with Selective State Spaces"*.
  - Jianlin Su et al. (2021), *"RoFormer: Enhanced Transformer with Rotary Position Embedding"*.
- **Gated DeltaNet / DeltaProduct Householder Contraction, Kaczmarz ICL & Two-Way SSM-vs-Transformer Separation**
  (`Conditional Reduction / Cross-Domain Bridge` + `Exact Sharpening / Boundary Counterexample`):
  - Stefan Kaczmarz (1937), *"Angenäherte Auflösung von Systemen linearer Gleichungen"*,
    *Bulletin International de l'Académie Polonaise des Sciences et des Lettres, Série A*,
    pp. 355–357 — iterative row-projection method for linear systems.
  - Songlin Yang, Jan Kautz, and Ali Hatamizadeh (ICLR 2025), *"Gated Delta Networks: Improving
    Mamba2 with Delta Rule"* — gated delta-rule associative memory update
    `S_t = α_t S_{t-1}(I - β_t k_t k_tᵀ) + β_t v_t k_tᵀ`.
  - Julien Siems, Timur Carstensen, Arber Zela, Frank Hutter, Massimiliano Pontil, and Riccardo
    Grazzi (2025), *"DeltaProduct: Improving State-Tracking in Linear RNNs via Householder Products"*,
    and Riccardo Grazzi et al. (ICLR 2025), *"Unlocking State-Tracking in Linear RNNs Through
    Negative Eigenvalues"*.
  - Samy Jelassi, David Brandfonbrener, Sham M. Kakade, and Eran Malach (ICML 2024),
    *"Repeat After Me: Transformers are Better than State Space Models at Copying"*;
    William Merrill, Jackson Petty, and Ashish Sabharwal (ICML 2024),
    *"The Illusion of State in State-Space Models"*;
    David Chiang and Peter Cholak (ACL 2022) and Federico Barbero et al. (NeurIPS 2024) on
    fixed-temperature softmax attention dispersion and `log N` scaling.

**Scope & Non-Claims**

- **Linear and Affine State-Space Scope:** The Cayley–Hamilton `d - 1` collapse, diagonal
  Vandermonde observability `iff`, and multi-generator reduced-Krylov Selective-SSM Zaslavsky wall
  apply to exact finite-dimensional linear or finitely switched affine state-space systems over
  fields (and real inner-product spaces for the ReLU wall). Nonlinear recurrent state transitions
  between steps, stochastic state noise, and nonlinear inter-layer MLP mixing are outside the scope
  of these exact algebraic collapses.
- **LTI Damped-Rotation Scope:** The complex-rotation stability trichotomy, `ℓ¹`-sensitivity
  conservation law, and Orvieto LRU `γ = √(1 - r²)` dichotomy apply to linear time-invariant (LTI)
  `2 × 2` real damped-rotation recurrences; they do not analyze input-dependent selective gating
  transitions `A(x_t), B(x_t)` with nonlinear parameterizations.
- **DeltaNet / Kaczmarz & Associative-Recall Rank Wall Scope:** The Householder contraction,
  Kaczmarz Pythagorean descent, recency–crosstalk, and Newton–Schulz whitening bounds apply to
  exact matrix-valued linear-attention / delta-rule recurrences with unit-norm or bounded-norm keys
  over real inner-product spaces. The `M > d` associative-recall rank wall applies to any single
  linear matrix state `S ∈ ℝ^{d_v × d_k}` queried linearly via `S k_t` (independent of how `S` was
  constructed); nonlinear readouts or multi-head mixtures with total capacity `H · d_k ≥ M` escape
  the single-head rank wall.

---

## Discrete Hodge & Transport (StandaloneProofs/DiscreteHodgeAndTransport/, 6 files)

### 1. [ConductanceWeightedCRNHodgeAndOnsagerEPR](../StandaloneProofs/DiscreteHodgeAndTransport/ConductanceWeightedCRNHodgeAndOnsagerEPR.lean) ([Guide](../StandaloneProofs/DiscreteHodgeAndTransport/ConductanceWeightedCRNHodgeAndOnsagerEPR.md))

**Topic:** Conductance-Weighted Chemical Reaction Network Hodge Theory & Onsager Entropy Production

**Prior Art & Attribution**

- **Provenance Badge:** `Conditional Reduction / Cross-Domain Bridge` +
  `Exact Sharpening / Boundary Counterexample`.
- **Verified Literature Citations:**
  - **Lars Onsager (1931)**, *"Reciprocal Relations in Irreversible Processes. I & II"*,
    *Physical Review* 37, pp. 405–426 and 38, pp. 2265–2279 — linear-response flux–affinity
    relation `J = L A` and symmetric conductance metric.
  - **Jürgen Schnakenberg (1976)**, *"Network theory of microscopic and macroscopic behavior of
    master equation systems"*, *Reviews of Modern Physics* 48(4), pp. 571–585 — graph-theoretic
    cycle affinities, detailed balance, and steady-state entropy production rate (EPR).
  - **Beno Eckmann (1944)**, *"Harmonische Funktionen und Randwertaufgaben in einem Komplex"*,
    *Commentarii Mathematici Helvetici* 17, pp. 240–255; and **Lek-Heng Lim (2020)**, *"Hodge
    Laplacians on Graphs"*, *SIAM Review* 62(3), pp. 685–715 — weighted discrete Hodge
    decomposition on graphs.

**Scope & Non-Claims**

Applies strictly to the **linear-response** Onsager regime (`J_e = L_e A_e` with fixed positive
edge conductances `L_e > 0`) on finite reaction graphs. Does not formalize nonlinear
far-from-equilibrium mass-action kinetics (`J_e = k_e^+ - k_e^-`, logarithmic
`A_e = log(k_e^+/k_e^-)`) or stochastic chemical master-equation fluctuations.

### 2. [DobrushinMarkovContractionAndHodgeRankCollapse](../StandaloneProofs/DiscreteHodgeAndTransport/DobrushinMarkovContractionAndHodgeRankCollapse.lean) ([Guide](../StandaloneProofs/DiscreteHodgeAndTransport/DobrushinMarkovContractionAndHodgeRankCollapse.md))

**Topic:** Birkhoff–Dobrushin–Hodge Markov Contraction, Two-Face Curl Bridges & Monotone Cycle Certificates

**Prior Art & Attribution**

- **Birkhoff–Dobrushin–Hodge Softmax Rank-Collapse Contraction** (`Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`):
  - Roland L. Dobrushin (1956), *"Central Limit Theorem for Nonstationary Markov Chains. I & II"*,
    *Theory of Probability and Its Applications* 1(1), pp. 65–80 and 1(4), pp. 329–383 — Dobrushin
    ergodicity/TV contraction coefficient `τ₁`.
  - Garrett Birkhoff (1957), *"Extensions of Jentzsch's theorem"*, *Transactions of the American
    Mathematical Society* 85(1), pp. 219–227 — Hilbert projective metric contraction `tanh(Δ / 4)`
    for positive linear operators.
  - Eberhard Hopf (1963), *"An inequality for positive linear integral operators"*, *Journal of
    Mathematics and Mechanics* 12(5), pp. 683–692 — independent oscillation contraction inequality.
  - Eugene Seneta (1981; 2nd ed. 2006), *Non-negative Matrices and Markov Chains*, Springer —
    synthesis linking Dobrushin's ergodicity coefficient with Birkhoff–Hopf projective contraction.
- **Monotone Cycle Certificates, Monotone Policy Lattice, Difference-Constraint Trinity & Galois Rank Transfer** (`Mechanization of Known Theorem` + `Conditional Reduction / Cross-Domain Bridge`):
  - Alfred Tarski (1955), *"A lattice-theoretical fixpoint theorem and its applications"*, *Pacific
    Journal of Mathematics* 5(2), pp. 285–309 — existence of unique greatest/least fixed points for
    monotone operators on complete/finite lattices.
  - Richard Bellman (1958) / Lester R. Ford Jr. (1956) — difference-constraint system feasibility
    iff no negative directed cycle.
  - Danny Chazan and Willard Miranker (1969), *"Chaotic relaxation"*, *Linear Algebra and its
    Applications* 2(2), pp. 199–222 — convergence and order invariance of asynchronous/trace-replayed
    monotone relaxations.
  - Gyula Farkas (1902) — Farkas' Lemma / linear infeasibility certificates (nonnegative cycle
    circulations in the left nullspace of the incidence matrix).
- **Harsanyi–Möbius Inversion & Flat 2-Face Discrete Hodge Curl Bridge** (`Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`):
  - John C. Harsanyi (1963), *"A Simplified Bargaining Model for the n-Person Cooperative Game"*,
    *International Economic Review* 4(2), pp. 194–220 — Harsanyi dividends (Möbius transform on the
    Boolean subset lattice `2^N`).
  - Michel Grabisch and Marc Roubens (1999), *"An axiomatic approach to the concept of interaction
    among players in cooperative games"*, *International Journal of Game Theory* 28, pp. 547–565 —
    axiomatic coalition interaction indices via Möbius inversion.
  - Beno Eckmann (1944) and Lek-Heng Lim (2020) — combinatorial Hodge theory on graphs.

**Scope & Non-Claims**

- **Dobrushin–Birkhoff–Hodge Contraction:** Applies to strictly positive finite probability vectors
  and row-stochastic softmax matrices over finite index sets. The `tanh(Ω / 4)` contraction bound
  is exact for linear row-stochastic mixing without residual connections or LayerNorm/RMSNorm
  rescaling; multi-layer transformer rank-collapse bounds require separate accounting for skip
  connections and value-matrix norms.
- **Monotone Cycle Certificates & Galois Transfer:** Applies to finite systems of unary monotone
  constraints `x_j ≤ f_{ij}(x_i)` on finite boxes or real difference constraints
  `x_j - x_i ≤ w_{ij}`. Zero-imprecision Galois transfer requires the explicit closure condition
  `galois_zero_imprecision_iff`; arbitrary nonlinear multi-variable constraints outside the
  monotone/difference class are not covered.
- **Flat 2-Face Harsanyi Curl Bridge:** Applies to arbitrary finite set functions
  `f : Finset ι → ℝ` (e.g., intervention/ablation readouts on finite component rosters). The
  additivity equivalence characterizes purely additive set functions `g(U) = c + ∑_{i∈U} a_i`;
  higher-order (`k ≥ 2`) polynomial or interaction-index surrogates and Monte Carlo estimator
  sampling variance are outside scope.

### 3. [GraphCheegerExpansionAndSpectralOversmoothing](../StandaloneProofs/DiscreteHodgeAndTransport/GraphCheegerExpansionAndSpectralOversmoothing.lean) ([Guide](../StandaloneProofs/DiscreteHodgeAndTransport/GraphCheegerExpansionAndSpectralOversmoothing.md))

**Topic:** Discrete Graph Cheeger Expansion, Spectral Cellular Sheaf Diffusion & Oversmoothing Dichotomy

**Prior Art & Attribution**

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

**Scope & Non-Claims**

- The discrete Cheeger and oversmoothing results apply to finite connected undirected/bidirected
  weighted graphs with nonnegative edge weights and strictly positive vertex degrees. They prove
  the algebraic two-sided Cheeger bracket `h_G² / 2 ≤ λ₂ ≤ 2 h_G` and linear heat/sheaf-diffusion
  decay rates; they do not analyze nonlinear message-passing GNN layers with learned activations or
  time-varying attention weights.
- The cellular sheaf spectral theory applies to finite graphs with finite-dimensional real
  Euclidean stalks and fixed linear restriction maps (`δ₀`). Optimal step-size and contraction
  rates hold for constant-step linear gradient/diffusion iterations; they do not model nonlinear
  activations, time-varying learned restriction maps during training, or infinite graphs.

### 4. [GraphPotentialRecoveryOversightAndReportingAudits](../StandaloneProofs/DiscreteHodgeAndTransport/GraphPotentialRecoveryOversightAndReportingAudits.lean) ([Guide](../StandaloneProofs/DiscreteHodgeAndTransport/GraphPotentialRecoveryOversightAndReportingAudits.md))

**Topic:** Graph-Potential Optimal Recovery, Matched Oversight Cycle Audits & Bayesian/Gibbs Reporting Audits

**Prior Art & Attribution**

- **Provenance Badge:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample` +
  `Conditional Reduction / Cross-Domain Bridge`.
- **Verified Literature Citations:**
  - **Lester R. Ford Jr.** (1956), **Richard Bellman** (1958), and **Robert E. Shostak**,
    "Deciding linear inequalities by computing loop residues," *Journal of the ACM*
    28(4):769–779, 1981 (difference-constraint potentials and negative-cycle duality).
  - **Rina Dechter, Itay Meiri & Judea Pearl**, "Temporal constraint networks," *Artificial
    Intelligence* 49(1–3):61–95, 1991 (boxed difference constraints and shortest-path intervals).
  - **Xiaoye Jiang, Lek-Heng Lim, Yuan Yao & Yinyu Ye**, "Statistical ranking and combinatorial
    Hodge theory," *Mathematical Programming* 127(1):203–244, 2011 (HodgeRank pairwise comparison
    recovery and cycle inconsistency).
  - **Maurice Sion**, "On general minimax theorems," *Pacific Journal of Mathematics*
    8(1):171–176, 1958 (convex-concave saddle-point existence for compact convex sets).
  - **Emir Kamenica & Matthew Gentzkow**, "Bayesian persuasion," *American Economic Review*
    101(6):2590–2615, 2011 (belief-and-utility reporting consistency).
  - **Alex Mallen, Madeline Brumley, Julia Kharchenko & Nora Belrose**, "Eliciting latent
    knowledge from quirky language models," arXiv:2312.01037, 2023 (Quirky Capitals reporting
    audit benchmark motivating matched task/cue oversight tests).
- **Exact Contribution Beyond Literature:**
  - Unifies infinite-graph fault-tolerant potential recovery (`decoder_iff_surviving_walks`),
    sharp `2(n - 1)ε / n` complete-table coherent contrast recovery (`coherent_decoder_iff`),
    per-edge world-switching short-cycle audits (`common_estimate_iff_short_cycles`), boxed
    robust router margins (`robust_batch_margin_iff_bounded_walks`), and heterogeneous-error
    matched oversight cycle/path audits (`sharp_matched_radius`, `held_out_iff_short_paths`).
  - Pairs exact KL-corrected action-class odds and tied-vocabulary permutation invariance controls
    with Farkas mixed-plan adaptive reporting certificates (`forced_iff_mixture`), bilinear
    Bayesian reporting linearization (`joint_fit_iff`), and Sion-minimax least-favorable Gibbs
    continuations (`least_favorable_gibbs`).

**Scope & Non-Claims**

- All theorems here are pure real-valued mathematical laws; empirical audits (such as Quirky
  Capitals reporting checks on open-weight checkpoints) supply numerical inputs to these tests
  externally and are not embedded as data axioms in this file.
- `decoder_iff_surviving_walks` characterizes minimax error radius over arbitrary (possibly
  nonlinear, non-measurable) decoders; it does not assert polynomial-time computability of the
  infimum decoder on general infinite fault families.
- `joint_fit_iff` and `attained_interval` assume strictly positive evidence denominators (`δ i > 0`
  / `D x > 0` on the feasible set); degenerate zero-evidence conditioning is outside scope.
- `least_favorable_gibbs` requires a compact convex utility uncertainty set `U` and a strictly
  positive reference action distribution `q > 0` at finite inverse temperature `β > 0`.

### 5. [SinkhornOptimalTransportAndBirkhoffIntegralityWall](../StandaloneProofs/DiscreteHodgeAndTransport/SinkhornOptimalTransportAndBirkhoffIntegralityWall.lean) ([Guide](../StandaloneProofs/DiscreteHodgeAndTransport/SinkhornOptimalTransportAndBirkhoffIntegralityWall.md))

**Topic:** Sinkhorn Optimal Transport, Squared-Hodge Contraction & Birkhoff Integrality Wall

**Prior Art & Attribution**

- **Provenance Badge:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`.
- **Verified Literature Citations:**
  - **Leonid V. Kantorovich and Gennady Sh. Rubinstein (1958)**, *"On a space of totally additive
    functions"*, *Vestnik Leningrad University* 13(7), pp. 52–59 — Kantorovich–Rubinstein duality
    (`W₁ = d_TV` on the discrete `0–1` metric).
  - **Richard Sinkhorn (1964)**, *"A relationship between arbitrary positive matrices and doubly
    stochastic matrices"*, *Annals of Mathematical Statistics* 35(2), pp. 876–879 — iterative
    matrix scaling.
  - **Joel Franklin and Jens Lorenz (1989)**, *"On the scaling of multidimensional matrices"*,
    *Linear Algebra and its Applications* 114–115, pp. 717–735 — geometric convergence of
    Sinkhorn's algorithm via Birkhoff's Hilbert projective metric contraction (`κ²` per full
    row-column cycle).
  - **Marco Cuturi (NeurIPS 2013)**, *"Sinkhorn Distances: Lightspeed Computation of Optimal
    Transport"* — entropic regularization of discrete optimal transport and Gibbs kernel solution.
  - **Gabriel Peyré and Marco Cuturi (2019)**, *Computational Optimal Transport*, Foundations and
    Trends in Machine Learning 11(5–6) — unifying treatment of entropic OT, KL projections, and
    Sinkhorn convergence.
  - **Garrett Birkhoff (1946)**, *"Tres observaciones sobre el álgebra lineal"*, *Universidad
    Nacional de Tucumán Revista, Serie A* 5, pp. 147–151; and **John von Neumann (1953)**,
    *"A certain zero-sum two-person game equivalent to the optimal assignment problem"*, *Annals of
    Mathematics Studies* 28, pp. 5–12 — extreme points of the `n × n` doubly stochastic polytope
    are precisely the permutation matrices.
  - **József Csima (1970)**, *"Multidimensional stochastic matrices and patterns"*, *Journal of
    Algebra* 14(2), pp. 194–202; **Richard M. Karp (1972)**, *"Reducibility Among Combinatorial
    Problems"*, Plenum Press, pp. 85–103; and **Allan B. Cruse (1975)** — non-integrality and
    `{0, 1/2}` fractional extreme vertices of the 3-index planar assignment polytope.

**Scope & Non-Claims**

- The Kantorovich, entropic OT, and Sinkhorn theorems apply to finite discrete state spaces
  `(I, J)` with strictly positive target marginals `p, q > 0` and finite real cost matrices `C`
  (`K = exp(-C / ε) > 0`). They do not treat continuous-measure optimal transport, zero-entry
  sparse kernels where Sinkhorn scaling may fail to converge to a strictly positive limit, or
  floating-point underflow in log-domain Sinkhorn implementations.
- The Birkhoff–von Neumann vs. 3D assignment theorems establish the exact polyhedral separation
  between 2D doubly stochastic matrices (all extreme points integral `{0, 1}`) and 3D planar
  triply stochastic tensors (fractional `{0, 1/2}` extreme points and strict LP relaxation gap at
  `n = 3`). They do not formalize computational NP-hardness reductions (`3DM`) or polynomial-time
  matching algorithms.

### 6. [WeightedDiscreteHodgeAndCycleArbitrageObstructions](../StandaloneProofs/DiscreteHodgeAndTransport/WeightedDiscreteHodgeAndCycleArbitrageObstructions.lean) ([Guide](../StandaloneProofs/DiscreteHodgeAndTransport/WeightedDiscreteHodgeAndCycleArbitrageObstructions.md))

**Topic:** Weighted Discrete Hodge Decomposition, Cycle-Holonomy Arbitrage Obstructions & Conservative–Dissipative Splitting

**Prior Art & Attribution**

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

**Scope & Non-Claims**

- **Weighted Discrete Hodge Decomposition:** Applies to finite directed multigraphs `(V, E)` with
  strictly positive edge weights `W : E → ℝ` and real-valued 0- and 1-cochains. Proves the
  1-complex (graph) gradient/harmonic orthogonal decomposition (`im d_0 ⊕ ker d_0^*`), discrete
  Poincaré exactness, and Cauchy–Schwarz cycle-resistance floors; does not include higher-degree
  (`q ≥ 2`) simplicial curl decompositions or continuous manifold Hodge theory.
- **Conservative–Dissipative Cost Holonomy & Arbitrage:** Applies to finite directed multigraphs
  with real edge costs `C : E → ℝ`. Formalizes the exact algebraic equivalence between
  no-negative-cycle conditions, potential reweightings, Farkas circulations, and the `L²` Hodge
  energy gap; does not model continuous-time stochastic arbitrage or infinite state spaces.

---

## Sheaf Descent & Topology (StandaloneProofs/SheafDescentAndTopology/, 8 files)

### 1. [ConvexCoverLerayNerveAndZaslavskyHyperplaneWall](../StandaloneProofs/SheafDescentAndTopology/ConvexCoverLerayNerveAndZaslavskyHyperplaneWall.lean) ([Guide](../StandaloneProofs/SheafDescentAndTopology/ConvexCoverLerayNerveAndZaslavskyHyperplaneWall.md))

**Topic:** Convex-Cover Leray Nerve Completeness, Zaslavsky Hyperplane Capacity Wall & Joint Decision Nerves

**Prior Art & Attribution**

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

**Scope & Non-Claims**

Formalizes the low-degree (`π₀` and Čech `H¹`) combinatorial nerve equivalences for finite covers
by path-connected / convex subsets; does not formalize the full homotopy-equivalence statement of
the general Leray Nerve Theorem for arbitrary good covers in all homotopy dimensions `π_k`
(`k ≥ 2`). The Zaslavsky capacity wall applies to single-hidden-layer (`depth = 1`)
piecewise-affine ReLU networks with `m` hidden units on `ℝ^d`; multi-layer (`depth ≥ 2`) ReLU
networks can achieve exponentially more linear regions via composition and are not bounded by the
single-layer Zaslavsky sum.

### 2. [CyclicCarryCohomologySheafCSPAndTseitinBlindness](../StandaloneProofs/SheafDescentAndTopology/CyclicCarryCohomologySheafCSPAndTseitinBlindness.lean) ([Guide](../StandaloneProofs/SheafDescentAndTopology/CyclicCarryCohomologySheafCSPAndTseitinBlindness.md))

**Topic:** Cyclic Carry Group Cohomology, CSP Polymorphism Barriers, Tseitin Local Blindness & `H²` Gauge Obstructions

**Prior Art & Attribution**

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

**Scope & Non-Claims**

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

### 3. [FiniteBooleanFrameAndClopenInterchangeDescent](../StandaloneProofs/SheafDescentAndTopology/FiniteBooleanFrameAndClopenInterchangeDescent.lean) ([Guide](../StandaloneProofs/SheafDescentAndTopology/FiniteBooleanFrameAndClopenInterchangeDescent.md))

**Topic:** Finite Boolean-Frame Descent, Marked Zero-Extended Pullbacks, Atom Patching & State-Interchange Descent

**Prior Art & Attribution**

- **Provenance Badge:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`.
- **Verified Literature Citations:**
  - **Marshall H. Stone**, "The theory of representations for Boolean algebras," *Transactions of
    the American Mathematical Society* 40(1):37–111, 1936 (Boolean-algebra representation, finite
    atomic partitions, and Stone clopen duality).
  - **Alexander Grothendieck**, *Technique de descente et théorèmes d'existence en géométrie
    algébrique I* (FGA, Séminaire Bourbaki 190, 1959–1960) and *SGA 1* (effective descent and
    local-to-global patching equalizers).
  - **Peter T. Johnstone**, *Stone Spaces*, Cambridge University Press, 1982 (distributive-lattice
    frames, localic clopen covers, and finite Boolean-frame descent).
- **Exact Contribution Beyond Literature:**
  - Mechanizes the full bounded-distributive-lattice descent isomorphism `L ≃o MatchingCorner U`
    without assuming Boolean complements or finiteness of `L`.
  - Develops the marked zero-extended pullback calculus with explicit domain deciders, exact
    unitality and image-kernel characterizations, and contravariant composite-domain soundness.
  - Proves representative-free finite Boolean atom patching (`mem_iff_locallyExtendable`) and
    independent flagwise descent for subalgebras and submodules alongside the two-leg strict-atlas
    state-closure/descent interchange characterization (`exactStateSpan_iff`,
    `exists_bijective_globalToAuthored_iff`) without choosing quotient representatives.

**Scope & Non-Claims**

- Pure theoretical / structural result (no empirical model checkpoint run).
- `restrictionOrderIso` requires a finite chart index (`Fintype I`) covering `⊤`; infinite frames
  and arbitrary joins are not treated here.
- `mem_iff_locallyExtendable` and the flag-descent theorems require a finite concrete Boolean
  guard algebra (`Finite B`) and explicit closure under Boolean masks (`MaskStable`); mask
  stability is never inferred from subalgebra or submodule closure alone.
- `StrictStateAtlas` treats literal subset charts (`Subtype.val`) on a single realized carrier;
  general nonliteral immersions, pullback overlaps, and nonabelian Čech 1-cocycles lie outside
  the scope of this state-set interchange unit.

### 4. [FiniteCechEffectiveDescentAndGluingObstructionSpine](../StandaloneProofs/SheafDescentAndTopology/FiniteCechEffectiveDescentAndGluingObstructionSpine.lean) ([Guide](../StandaloneProofs/SheafDescentAndTopology/FiniteCechEffectiveDescentAndGluingObstructionSpine.md))

**Topic:** Finite Čech Effective Descent, Nonabelian Section Classification, Cellular Sheaf Hodge Theory & Gluing Obstruction Spine

**Prior Art & Attribution**

- **Finite Čech Effective Descent & Constructive Gluing:**
  - Alexander Grothendieck (1959–1960), *"Technique de descente et théorèmes d'existence en
    géométrie algébrique. I. Généralités. Descente par morphismes fidèlement plats"*, Séminaire
    Bourbaki Exposé 190 — categorical descent data, triple-overlap cocycle condition, and effective
    descent equivalences.
  - Angelo Vistoli (2005), *"Notes on Grothendieck topologies, fibered categories and descent
    theory"*, in *Fundamental Algebraic Geometry: Grothendieck's FGA Explained*, AMS Mathematical
    Surveys and Monographs 123 — fibered/groupoid descent and Čech gluing.
- **Nonabelian Crossed-Cocycle Twisting & Section Classification:**
  - Jean-Pierre Serre, *Galois Cohomology* (I, §5.3) — nonabelian `H¹` twisting by a coherent
    base cocycle and rebasing bijections across twisted coefficient systems.
- **Cellular Sheaf Hodge Theory & Weighted Graph Hodge Decomposition:**
  - Beno Eckmann (1944), *"Harmonische Funktionen und Randwertaufgaben in einem Komplex"*,
    *Commentarii Mathematici Helvetici* 17, pp. 240–255 — combinatorial Hodge theory.
  - Xiaoye Jiang, Lek-Heng Lim, Yuan Yao, and Yinyu Ye (2011), *"Statistical ranking and
    combinatorial Hodge theory"*, *Mathematical Programming* 127(1), pp. 203–244 — weighted graph
    1-cochain Hodge decomposition.
  - Jakob Hansen and Robert Ghrist (2019), *"Toward a Spectral Theory of Cellular Sheaves"*,
    *Journal of Applied and Computational Topology* 3, pp. 315–358 — cellular sheaf coboundary `δ₀`,
    sheaf Laplacian `L_F = δ₀^* δ₀`, Hodge decomposition `C¹ = im δ₀ ⊕ ker δ₀^*`, and
    Euler–Poincaré identity.
  - Lek-Heng Lim (2020), *"Hodge Laplacians on Graphs"*, *SIAM Review* 62(3), pp. 685–715.
- **Finite-State Behavioral Stabilization:**
  - Edward F. Moore (1956), *"Gedanken-experiments on sequential machines"*, in *Automata Studies*,
    Princeton Univ. Press, pp. 129–153; John Myhill (1957) and Anil Nerode (1958).

**Scope & Non-Claims**

- **Part I (Finite Čech Descent):** Applies to normalized groupoid transports over covers equipped
  with explicit selected-lift sections (`SelectedFiniteEffectiveCover`), working strictly with
  1-groupoid (2-categorical) descent data satisfying strict diagonal-unit and triple-cocycle
  identities. Does not formalize fpqc/fppf scheme-theoretic descent in algebraic geometry or higher
  `∞`-stack descent.
- **Part II (Nonabelian Residual Classification):** Classifies cartesian sections realizing a
  chosen compatible `π₀`-component relative to a supplied coherent base comparison; does not prove
  existence of a coherent basepoint or formalize nonabelian gerbe `H²`/`H³` cohomology.
- **Part III (Cellular Sheaf Hodge & Rank Bounds):** Applies to finite directed multigraphs with
  finite-dimensional real Euclidean stalks and linear restriction maps. The incremental edit rank
  bounds (`linear_rank_change_le`, `sheaf_H1_rank_change_bound`) follow directly from linear rank
  subadditivity on `δ₀` and finite-dimensional Hilbert-space orthogonality `K ⊔ Kᗮ = ⊤`; they do
  not model nonlinear restriction maps or infinite graphs.
- **Part IV (Gluing Obstruction Spine):** Applies to finite refinement posets, finite deterministic
  transition systems, and real-valued 1-cochains on finite directed multigraphs / cover overlap
  graphs. Does not formalize torsion cohomology over `ℤ` or continuous manifold de Rham theory.

### 5. [MultiChartTubeDescentAndTopologicalProgramAlgebra](../StandaloneProofs/SheafDescentAndTopology/MultiChartTubeDescentAndTopologicalProgramAlgebra.lean) ([Guide](../StandaloneProofs/SheafDescentAndTopology/MultiChartTubeDescentAndTopologicalProgramAlgebra.md))

**Topic:** Multi-Chart Čech Tube Descent, Compositional Topological Program Algebra & Stabilized Metric Holonomy

**Prior Art & Attribution**

- **Finite Čech Descent & Overlap Cocycles:** A. Grothendieck (1959–1960), *Technique de descente
  et théorèmes d'existence en géométrie algébrique. I. Généralités*, Séminaire Bourbaki Exposé 190;
  A. Vistoli (2005), *Notes on Grothendieck topologies, fibered categories and descent theory*, in
  *Fundamental Algebraic Geometry: Grothendieck's FGA Explained*, AMS Mathematical Surveys and
  Monographs 123; J. Leray (1945), *Sur la forme des espaces topologiques et sur les points fixes
  des représentations*, J. Math. Pures Appl. 24, 95–167.
- **Inductive Invariants, Finite-State Reachability & Behavioral Quotients:** E. F. Moore (1956),
  *Gedanken-experiments on sequential machines*, in *Automata Studies*, Princeton Univ. Press,
  pp. 129–153; A. Tarski (1955), *A lattice-theoretical fixpoint theorem and its applications*,
  Pacific J. Math. 5(2), 285–309; J. J. M. M. Rutten (2000), *Universal coalgebra: a theory of
  systems*, Theor. Comput. Sci. 249(1), 3–80; E. M. Clarke, O. Grumberg & D. Peled (1999),
  *Model Checking*, MIT Press.
- **Contractive Metric Holonomy:** S. Banach (1922), *Sur les opérations dans les ensembles
  abstraits et leur application aux équations intégrales*, Fund. Math. 3, 133–181.
- **Provenance:** **Mechanization of Known Theorem** + **Conditional Reduction / Cross-Domain
  Bridge**.

**Scope & Non-Claims**

- Part I applies to finite/indexed closed-ball directional affine-tube covers of maps between real
  normed/inner-product spaces and real-valued finite-vocabulary score functions; it does not prove
  existence of covering charts or construct explicit neural Taylor bounds automatically.
- Parts II–IV apply to deterministic transition primitives `S → S` and exact finite-state
  semiconjugate quotients `q : X → Q`; stochastic/nondeterministic transition systems, approximate
  (non-exact) semiconjugacies, and computational complexity of finding minimal quotients are
  outside the scope of these theorems.
- Part V applies to deterministic single-step transition systems `(step, obs)` and pseudo-metric
  loop monodromy maps `L : M → M`; it does not formalize continuous-time Riemannian holonomy
  groups or non-deterministic bisimulation metrics.

### 6. [OvchinnikovMaxMinAndTropicalPiecewiseLinearCompiler](../StandaloneProofs/SheafDescentAndTopology/OvchinnikovMaxMinAndTropicalPiecewiseLinearCompiler.lean) ([Guide](../StandaloneProofs/SheafDescentAndTopology/OvchinnikovMaxMinAndTropicalPiecewiseLinearCompiler.md))

**Topic:** Ovchinnikov Max-Min Representation, Zero-Slab Pure-ReLU Compiler & Tropical Piecewise-Linear Geometry

**Prior Art & Attribution**

- **Ovchinnikov Max-Min Representation & Continuous Piecewise-Linear Selections:**
  Sergei Ovchinnikov (2002), *"Max-min representation of piecewise linear functions"*, *Beiträge zur
  Algebra und Geometrie* 43(1), pp. 297–302 — every continuous piecewise-linear function on a closed
  convex domain in `ℝ^d` admits an exact finite `max-min` lattice representation over its component
  affine functions; S. G. Bartels, L. Kuntz & S. Scholtes (1995), *"Continuous selections of linear
  functions and nonsmooth critical point theory"*, *Nonlinear Analysis* 24, pp. 385–407;
  J. M. Tarela & M. V. Martínez (1999), *"Region configurations for realizability of lattice
  piecewise-linear models"*, *Mathematical and Computer Modelling* 30, pp. 17–27;
  R. Arora, A. Basu, P. Mianjy & A. Mukherjee (ICLR 2018), *"Understanding deep neural networks with
  rectified linear units"* (Theorem 2.1).
- **Hyperplane-Arrangement Capacity Bounds:**
  Thomas Zaslavsky (1975), *"Facing up to arrangements: Face-count formulas for partitions of space
  by hyperplanes"*, *Memoirs of the American Mathematical Society* No. 154 — exact region count
  `R(m, d) ≤ ∑_{i=0}^d C(m, i)` for `m` hyperplanes in `ℝ^d`.
- **Provenance:** **Mechanization of Known Theorem** + **Exact Sharpening / Boundary Counterexample**.

**Scope & Non-Claims**

- Exact zero-slab (`δ = 0`) pure-ReLU lattice compilation applies strictly to *continuous*
  piecewise-affine functions formed as continuous selections of finitely many affine pieces on a
  nonempty convex domain. Discontinuous decision boundaries cannot be represented with `δ = 0` by
  any continuous ReLU network; circuit width/depth of the canonical Ovchinnikov max-min expression
  can be exponential (`≤ 2^|ι| - 1` min-terms) in the number of pieces in the worst case, and no
  minimality of tree size or depth is claimed.
- The single-layer Zaslavsky bound applies to 1-hidden-layer affine hyperplane arrangements in a
  finite-dimensional real vector space; the depth-`L` compositional bound bounds realizable strict
  open activation sign-pattern trajectories by the product of bottleneck-width Zaslavsky sums and
  does not claim tightness at depth `L ≥ 2`.
- Spectral antipodal GLU synthesis applies to bias-free unit-sum gates (`ψ(z) + ψ(-z) = 1`) and
  does not analyze biased gates or learned training dynamics.

### 7. [SimplicialEckmannHodgeBettiAndHollowSimplexObstruction](../StandaloneProofs/SheafDescentAndTopology/SimplicialEckmannHodgeBettiAndHollowSimplexObstruction.lean) ([Guide](../StandaloneProofs/SheafDescentAndTopology/SimplicialEckmannHodgeBettiAndHollowSimplexObstruction.md))

**Topic:** Simplicial Eckmann-Hodge Betti Calculus, Hollow-Simplex Obstruction & Persistent Nerve Rank

**Prior Art & Attribution**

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

**Scope & Non-Claims**

Applies to finite abstract simplicial complexes over `ℝ` (`Finset (Finset ι)`) and finite-cover
Čech nerves of decision regions. Proves exact simplicial cohomology/Betti numbers over `ℝ` (not
torsion homology over `ℤ` or singular homology of non-triangulable spaces). Margin persistence
stability is conditional on a verified parameter-space Lipschitz bound `L_θ` and strict positive
margin `η₀ > 0`.

### 8. [SliceDecisionLiftingAndHyperboloidGluing](../StandaloneProofs/SheafDescentAndTopology/SliceDecisionLiftingAndHyperboloidGluing.lean) ([Guide](../StandaloneProofs/SheafDescentAndTopology/SliceDecisionLiftingAndHyperboloidGluing.md))

**Topic:** Slice-to-Global Decision Lifting, Hyperboloid Boundary Algebra, 2-D Quotient Collapse & Cover-Nerve Sheaf Gluing

**Prior Art & Attribution**

- **Provenance Badge:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample` + `Conditional Reduction / Cross-Domain Bridge`.
- **Decision-Region Topology of Neural Networks:**
  - Gregory Naitzat, Andrey Zhitnikov, and Lek-Heng Lim (2020), *"Topology of Deep Neural
    Networks"*, *Journal of Machine Learning Research* 21(184), pp. 1–40 (`arXiv:2004.06093`).
  - J. Elisenda Grigsby and Kathryn Lindsey (2022), *"On transversality of bent hyperplane
    arrangements and the topological expressiveness of ReLU neural networks"*, *SIAM Journal on
    Applied Algebra and Geometry* 6(2), pp. 216–242 (`arXiv:2008.09052`).
- **Cellular Sheaf Hodge Theory & Graph Cohomology:**
  - Beno Eckmann (1944), *"Harmonische Funktionen und Randwertaufgaben in einem Komplex"*,
    *Commentarii Mathematici Helvetici* 17, pp. 240–255.
  - Xiaoye Jiang, Lek-Heng Lim, Yuan Yao, and Yinyu Ye (2011), *"Statistical ranking and
    combinatorial Hodge theory"*, *Mathematical Programming* 127(1), pp. 203–244.
  - Jakob Hansen and Robert Ghrist (2019), *"Toward a Spectral Theory of Cellular Sheaves"*,
    *Journal of Applied and Computational Topology* 3, pp. 315–358 (`arXiv:1808.01513`).
  - Lek-Heng Lim (2020), *"Hodge Laplacians on Graphs"*, *SIAM Review* 62(3), pp. 685–715.
- **Behavioral Equivalence & Minimal Deterministic Quotients:**
  - Edward F. Moore (1956), *"Gedanken-experiments on sequential machines"*, in *Automata
    Studies*, Princeton University Press, pp. 129–153.
  - John Myhill (1957) and Anil Nerode (1958) — minimal finite-state congruences; Jan J. M. M.
    Rutten (2000), *"Universal coalgebra: a theory of systems"*, *Theoretical Computer Science*
    249(1), pp. 3–80.
- **Exact Contribution Beyond Prior Art:**
  - Unifies unconditional slice-to-global lifting laws (including exact principal-plane hyperboloid
    matching and 4-corner affine curl floors) with a sharp 3-D parabolic-arch counterexample to
    slice-disconnection lifting, proves exact 2-D behavioral quotient collapse for biased normalized
    linear readouts under radial-shift generators with ball-certificate descent, and links
    certified ball-cover overlap nerves to cellular sheaf `H⁰`/`H¹` Hodge floors and rank-bounded
    restriction-edit survival in one self-contained Lean 4 module.

**Scope & Non-Claims**

- **Part I–II (Slice Lifting & 3-D Arch Converse):** Affine lifting laws hold for arbitrary real
  vector/topological/inner-product spaces and arbitrary classifiers `D : E → L`; topological lifting
  (`slice_boundaryAdjacent_lifts_global`, `slice_regionJoined_lifts_global`) holds for any
  continuous map `ι`. As `slice_disconnection_does_not_lift` proves, observing disconnection on a
  low-dimensional slice does NOT certify ambient disconnection without an ambient codimension-1
  separation wall.
- **Part III–IV (Hyperboloid Algebra & 2-D Behavioral Quotient):** The exact hyperboloid decision
  law (`score_gt_iff_critThreshold`, `read_gt_iff_critThreshold`) and exact 2-D behavioral collapse
  (`slice_futureEquivalent_iff_coords`, `slice_behavioral_equiv_2d`) hold strictly in the active
  biased regime `D > 0`, `eps > 0`, `A > 0`, `0 < |c - b| < A √D` under the orthogonal-invariant
  slice generator family `x ↦ λ • x + α • e` (`λ > 0`). In the unbiased case `c = b` the readout
  collapses to a 1-D half-space (`read_gt_bias_iff`), and in the saturated regime `A √D ≤ |c - b|`
  the decision is globally constant (`abs_read_sub_bias_lt`). Ball-certificate descent requires a
  perpendicular unit witness `u ⊥ e` (`dim E ≥ 2`) and certifies enclosing Euclidean balls without
  claiming reachability from a specific upstream neural architecture.
- **Part V (Cover-Nerve Cellular Sheaf Gluing):** Applies to finite certified ball-cover overlap
  graphs with finite-dimensional real Euclidean stalks and linear restriction maps; does not
  formalize nonlinear sheaf morphisms, infinite covers, or higher-degree (`k ≥ 2`) cohomology.

---

## Cross-Field Bridges (StandaloneProofs/CrossFieldBridges/, 7 files)

### 1. [BooleanCubeMinimaxParityAndPairwiseObstructions](../StandaloneProofs/CrossFieldBridges/BooleanCubeMinimaxParityAndPairwiseObstructions.lean) ([Guide](../StandaloneProofs/CrossFieldBridges/BooleanCubeMinimaxParityAndPairwiseObstructions.md))

**Topic:** Boolean-Cube Minimax Proper-Order Approximation, Unequal Tolerance Contact & Pairwise Sign-Certificate Obstructions

**Prior Art & Attribution**

- **Provenance Badge:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`.
- **Verified Literature Citations:**
  - **Gian-Carlo Rota**, "On the foundations of combinatorial theory I. Theory of Möbius
    functions," *Zeitschrift für Wahrscheinlichkeitstheorie und verwandte Gebiete*
    2(4):340–368, 1964 (Möbius inversion on the Boolean subset lattice `T.powerset`).
  - **John C. Harsanyi**, "A simplified bargaining model for the n-person cooperative game,"
    *International Economic Review* 4(2):194–220, 1963 (coalition dividends as Boolean Möbius
    transforms of set functions).
  - **Pafnuty L. Chebyshev** (1854) and **Elliott W. Cheney**, *Introduction to Approximation
    Theory*, McGraw-Hill, 1966 (uniform minimax `L∞` approximation and alternating-sign
    equioscillation, specialized here to proper-order Boolean-cube models).
  - **Marvin Minsky & Seymour Papert**, *Perceptrons: An Introduction to Computational Geometry*,
    MIT Press, 1969; **Ryan O'Donnell**, *Analysis of Boolean Functions*, Cambridge University
    Press, 2014 (lower-order / low-degree obstructions to XOR and higher-order Boolean parity).
- **Exact Contribution Beyond Literature:**
  - Mechanizes Boolean-cube Möbius inversion, lower-order invariance, and exact minimax uniform
    proper-order approximation (`optimal_fit_error`, `least_proper_error`) directly over arbitrary
    finite sets `T : Finset I`.
  - Sharpens uniform minimax to arbitrary nonnegative per-corner tolerances `w : Finset I → ℝ`,
    proving exact necessary-and-sufficient feasibility (`proper_contact_iff`) and the exact
    minimum tolerance-inflation factor (`least_contact_inflation`), with `1` attained identically
    for self-magnitude weights on strictly alternating parity tables
    (`alternating_contact_inflation_eq_one`).
  - Connects finite-difference cancellation directly to additive (`2 × 2`), pairwise (`2 × 2 × 2`),
    arbitrary-dimension (`2^|T|`) lower-order sign-certificate obstructions and affine-segment
    uniform-radius sign preservation/refusal, paired with sharp boundary attainment witnesses.

**Scope & Non-Claims**

- Pure theoretical / algebraic result on finite Boolean faces `T.powerset` and real-valued tables
  `g : Finset I → ℝ` (no empirical model checkpoint run).
- `least_proper_error`, `proper_contact_iff`, and `least_contact_inflation` characterize
  approximation by proper-subset models `properFit c T` on the complete face `T.powerset`
  (omitting only the top coalition `T`). Approximation on incomplete sub-cubes with missing corners
  or simultaneous omission of multiple lower-order coalitions of size `< |T|` is outside this
  single-constraint characterization.
- `checkerboard_no_additive_certificate`, `parity_cube_no_pairwise_certificate`, and
  `alternating_sign_no_proper_certificate` rule out additive, pairwise-sum, and general
  proper-order sign certificates on complete `2 × 2`, `2 × 2 × 2`, and `2^|T|` alternating-sign
  faces; they do not restrict nonlinear compositions, multi-layer networks, or adaptive query trees.
- `segment_certificate_keeps_sign` and `segment_refuses_pair` apply to affine centers
  `(1 - t) * a + t * b` with a uniform sound error radius `r` on `[0, 1]`, not to non-affine
  surrogate centers or non-uniform radii.

### 2. [DiscreteEisenbergNoeLatticeClearingNetworks](../StandaloneProofs/CrossFieldBridges/DiscreteEisenbergNoeLatticeClearingNetworks.lean) ([Guide](../StandaloneProofs/CrossFieldBridges/DiscreteEisenbergNoeLatticeClearingNetworks.md))

**Topic:** Discrete-Cent Galois Lattice Transfer for Eisenberg–Noe Clearing Networks

**Prior Art & Attribution**

- **Provenance Badge:** `Conditional Reduction / Cross-Domain Bridge` + `Exact Sharpening / Boundary Counterexample`
- **Verified Prior Art:**
  - Larry Eisenberg and Thomas H. Noe (2001), *"Systemic Risk in Financial Systems"*,
    *Management Science* 47(2), pp. 236–249 — Knaster–Tarski clearing payment vector fixed point
    `p* = Φ(p*) = min(L̄, e + Πᵀ p*)` on real-valued interbank liability networks.

**Scope & Non-Claims**

Applies to the standard static Eisenberg–Noe proportional-repayment clearing operator
`Φ_i(p) = min(L̄_i, e_i + ∑_j Π_{ji} p_j)` with nonnegative operating cash flows `e_i ≥ 0` and
column-substochastic relative liability matrix `Π`. Does not model bankruptcy costs
(Rogers–Veraart extensions), fire sales, cross-holdings, or multi-period dynamic liquidity cascades.

### 3. [EventownDisjunctiveCapCoversAndBooleanFourierWalls](../StandaloneProofs/CrossFieldBridges/EventownDisjunctiveCapCoversAndBooleanFourierWalls.lean) ([Guide](../StandaloneProofs/CrossFieldBridges/EventownDisjunctiveCapCoversAndBooleanFourierWalls.md))

**Topic:** Berlekamp–Graver Eventown, Disjunctive Monotone Cap Covers & Minsky–Papert Walsh–Fourier Walls

**Prior Art & Attribution**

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

**Scope & Non-Claims**

- Pure theoretical / structural result (no empirical model checkpoint run).
- `eventown_card_le` requires self-intersections `a ∩ a = a` to have even cardinality (classical
  Eventown, not Oddtown).
- The disjunctive monotone cap-cover bounds apply to branches whose feasible integer vectors are
  closed under coordinatewise minimum (`x ⊓ y`) and project to `{0, 1}` on visible coordinates;
  arbitrary non-monotone or general integer-linear disjunctive programs are outside this scope.
- `minsky_papert_parity_unbounded_weight_degree_wall` certifies the degree-`< n` polynomial
  threshold-gate wall for `PARITY_n` on `{0, 1}^n` without weight bounds; it does not assert
  lower bounds for multi-layer circuits or autoregressive chain-of-thought architectures.

### 4. [InstitutionalSheafBeliefGluingAndGovernanceAlgebra](../StandaloneProofs/CrossFieldBridges/InstitutionalSheafBeliefGluingAndGovernanceAlgebra.lean) ([Guide](../StandaloneProofs/CrossFieldBridges/InstitutionalSheafBeliefGluingAndGovernanceAlgebra.md))

**Topic:** Institutional Cellular-Sheaf Belief Gluing, Governance Algebra & Finite Exchangeability / Marginal Repair

**Prior Art & Attribution**

- **Kenneth J. Arrow (1951)**, *Social Choice and Individual Values*, Wiley — axiomatic
  social-choice impossibility / aggregation barriers.
- **Nikolai N. Vorob'ev (1962)**, *"Consistent families of measures and their extensions"*,
  *Theory of Probability and Its Applications* 7(2), pp. 147–163 — marginal compatibility and
  local-to-global extension obstructions.
- **Persi Diaconis and David Freedman (1980)**, *"Finite exchangeable sequences"*, *The Annals of
  Probability* 8(4), pp. 745–764 — characterization of finite exchangeable binary sequences via
  occupancy distributions (finite de Finetti theorem).
- **Jakob Hansen and Robert Ghrist (2019)**, *"Toward a Spectral Theory of Cellular Sheaves"*, and
  **(2021)**, *"Opinion dynamics on discourse sheaves"*, *SIAM Journal on Applied Mathematics*
  81(5), pp. 2033–2060 — discourse-sheaf belief gluing, sheaf cohomology `H¹` disagreement
  obstructions, and sheaf-Laplacian consensus/resolvent dynamics.

**Scope & Non-Claims**

The sheaf-epistemics theorems analyze finite-dimensional linear cellular sheaves and static
quadratic viability objectives; the 5-signal governance scalarization impossibility applies
specifically to rules with order-convex (interval) verdict fibers on `ℝ` satisfying
quorum/dissent/silence/vacancy soundness axioms (not arbitrary nonlinear or multi-dimensional
voting rules). Finite exchangeability and marginal repair apply to exact finite probability tables
over finite alphabets and do not formalize infinite-sequence de Finetti measure theory.

### 5. [LawvereFixedPointAndPerformativeEquilibriumLimits](../StandaloneProofs/CrossFieldBridges/LawvereFixedPointAndPerformativeEquilibriumLimits.lean) ([Guide](../StandaloneProofs/CrossFieldBridges/LawvereFixedPointAndPerformativeEquilibriumLimits.md))

**Topic:** Lawvere Fixed-Point Diagonal Blindspots & Reflexive Performative Equilibrium Limits

**Prior Art & Attribution**

- **Provenance Badge:** `Mechanization of Known Theorem` + `Conditional Reduction / Cross-Domain Bridge`
- **Verified Prior Art:**
  - F. William Lawvere (1969), *"Diagonal arguments and cartesian closed categories"*,
    *Category Theory, Homology Theory and their Applications II*, Lecture Notes in Mathematics 92,
    Springer, pp. 134–145 — categorical diagonal fixed-point theorem unifying Cantor, Russell, and
    Gödel.
  - Juan C. Perdomo, Tijana Zrnic, Celestine Mendler-Dünner, and Moritz Hardt (ICML 2020,
    `arXiv:2002.06673`), *"Performative Prediction"* — performative feedback loops
    `p_{t+1} = F(p_t)` and contraction-based performative stability.

**Scope & Non-Claims**

Section 1 formalizes pure set-theoretic Lawvere/Cantor diagonalization and finite-cardinality
separation (not Gödelian syntactic provability predicates or Turing-computability Rice theorems).
Section 2 formalizes deterministic 1D real iterated maps `p_{t+1} = F(p_t)` (Banach contraction
and smooth cubic pitchfork witness); does not model high-dimensional stochastic performative
gradient descent or non-stationary data drift.

### 6. [POMDPQuantitativeOpacityAndMobileSensorCorridors](../StandaloneProofs/CrossFieldBridges/POMDPQuantitativeOpacityAndMobileSensorCorridors.lean) ([Guide](../StandaloneProofs/CrossFieldBridges/POMDPQuantitativeOpacityAndMobileSensorCorridors.md))

**Topic:** POMDP Quantitative Opacity, Hardware Leakage Contracts & Mobile Sensor Coverage Corridors

**Prior Art & Attribution**

- **Provenance Badge:** `Conditional Reduction / Cross-Domain Bridge`
- **Verified Prior Art (Hardware Leakage Contracts & POMDP Quantitative Opacity):**
  - David Blackwell (1953) — channel garbling / experiment comparison.
  - John G. Kemeny and J. Laurie Snell (1960) — strong Markov lumpability.
  - Anooshiravan Saboori and Christoforos N. Hadjicostis (IEEE CDC 2007), *"Notions of security
    and opacity in discrete event systems"*, and (IEEE Trans. Automation Science and Engineering
    2011, 8(3), pp. 549–559), *"Verification of K-step opacity and analysis of its complexity"* —
    state-based opacity in discrete event systems.
  - Mário S. Alvim et al. (2020), *The Science of Quantitative Information Flow*, Springer — Bayes /
    `g`-vulnerability leakage quantification.
  - Gideon Mohr, Marco Guarnieri, and Jan Reineke (2024, `arXiv:2401.09383`), *"Synthesizing
    Hardware-Software Leakage Contracts for RISC-V Open-Source Processors"* (LeaSyn) —
    cycle-by-cycle hardware-software leakage contract semantics.
- **Verified Prior Art (Mobile Sensor Coverage Corridors & Untrusted-Proposer Repair):**
  - Jean Leray (1945) and Ulrich Bauer, Michael Kerber, Fabian Roll, and Alexander Rolle (2023) —
    nerve theorems for geometric ball covers.
  - Shunsaku Yadokoro and Subhrajit Bhattacharya (2024, `arXiv:2312.04825`), *"Weighted
    Combinatorial Laplacian and its Application to Coverage Repair in Sensor Networks"* —
    topological coverage hole detection and Laplacian gradient-based repair in mobile sensor
    networks.

**Scope & Non-Claims**

- **POMDP Quantitative Opacity & Hardware Leakage Contracts:** Applies to finite-state,
  finite-observation discrete-time POMDPs and finite-horizon (`T`-cycle) deterministic/stochastic
  observation masks. Models abstract microarchitectural leakage contracts as stochastic trace
  channels rather than cycle-accurate RTL Verilog/SystemVerilog semantics or physical side-channel
  analog noise.
- **Mobile Sensor Coverage Corridors:** Applies to finite collections of Euclidean disk/ball
  sensors with known sensing radii `R_i` and bounded speeds `‖p_i(t) - p_i(t_0)‖ ≤ v_max |t - t_0|`
  over declared compact/finite check domains. Certifies *soundness* of any accepted repair
  configuration and its temporal persistence corridor; does not prove convergence or completeness of
  any specific repair optimization algorithm (e.g., Laplacian gradient descent).

### 7. [StrassenTensorComplexityAndEuclideanAsymptoticSpectrum](../StandaloneProofs/CrossFieldBridges/StrassenTensorComplexityAndEuclideanAsymptoticSpectrum.lean) ([Guide](../StandaloneProofs/CrossFieldBridges/StrassenTensorComplexityAndEuclideanAsymptoticSpectrum.md))

**Topic:** Strassen Tensor Complexity, Border-Rank Orbit Gap & Euclidean Asymptotic Spectrum

**Prior Art & Attribution**

- **Provenance Badge:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`
- **Verified Prior Art:**
  - Volker Strassen (1969), *"Gaussian elimination is not optimal"*, *Numerische Mathematik* 13,
    pp. 354–356 — rank-7 bilinear decomposition of `2 × 2` matrix multiplication (`ω ≤ log₂ 7 < 3`).
  - Dario Bini, Milvio Capovani, Francesco Romani, and Grazia Lotti (1979), *"O(n^{2.7799})
    complexity for n × n approximate matrix multiplication"*, *Information Processing Letters*
    8(5), pp. 234–235, and Dario Bini (1980), *"Border rank of a tensor and approximate bilinear
    algorithms"*, *SIAM Journal on Computing* 9(4), pp. 809–820 — border rank and orbit-closure
    degeneration (`borderRank < rank`).
  - Volker Strassen (1988), *"The asymptotic spectrum of tensors"*, *Journal für die reine und
    angewandte Mathematik* 384, pp. 102–152 — asymptotic spectrum of tensors and spectral-point
    lower-bound duality.
  - J. M. Landsberg (2012), *Tensors: Geometry and Applications*, AMS Graduate Studies in
    Mathematics Vol. 128 — modern algebraic-geometric treatment of tensor rank, flattening bounds,
    and the `W`-tensor.
  - Avi Wigderson and Jeroen Zuiddam (2023), *"Asymptotic spectra: Theory, applications and
    extensions"* — modern synthesis of Strassen's asymptotic spectrum framework.
  - OpenAI Math Release (November 24, 2026), *"Euclidean geometry in the asymptotic spectrum of
    tensors"* — Hilbert-space spectral price calculus, `CAT(0)` non-positive curvature of spectral
    spaces, exterior CAR algebra, and convex-hull mean-width pricing (half-perimeter for triangles).

**Scope & Non-Claims**

Formalizes the finite-dimensional 3-tensor semiring, explicit rank/border-rank separations
(`W`-tensor, `2 × 2` matrix multiplication), and finite-dimensional algebraic/CAT(0)/CAR/mean-width
laws. Explicitly does **not** mechanize the full non-constructive diagonalization / existence of
Euclidean flats in arbitrary dimensions (Theorem 1.2 of OpenAI Nov 2026), Strassen's general
Positivstellensatz compactness theorem for the full asymptotic spectrum, or tighter post-Strassen
matrix-multiplication exponents (`ω < 2.807`).

