# Prior Art & Literature Attribution — Mechanistic Interpretability, Model Editing & Floating-Point Verification (40 Files)

Public prior-art attribution and scope notes for all 40 standalone Lean 4 modules across `StandaloneProofs/MechanisticInterpretability/` (22 files), `StandaloneProofs/ModelEditingAndSafety/` (10 files), and `StandaloneProofs/FloatingPointVerification/` (8 files). See also [REFERENCES.bib](../REFERENCES.bib) and [THEOREM_INDEX.md](./THEOREM_INDEX.md).

## Provenance Categories

- **Mechanization of Known Theorem** — Formalization of an established mathematical, numerical-analysis, or machine-learning theorem, credited to its original authors.
- **Exact Sharpening / Boundary Counterexample** — Tightens a known bound to a necessary-and-sufficient (iff) characterization, sharpens constants, or exhibits a constructive boundary counterexample showing where a hypothesis cannot be dropped.
- **Conditional Reduction / Cross-Domain Bridge** — Reduces a neural, verification, or systems problem algebraically to an exact classical invariant, or connects two formal domains under explicit hypotheses.
- **No Prior Art Found (with exact search queries checked)** — Formulation for which targeted literature searches found no published equivalent; exact search queries are recorded alongside the unit.

---

## Mechanistic Interpretability (StandaloneProofs/MechanisticInterpretability/, 22 files)

### 1. [AttentionCircuitCompositionInductionHeadsAndPathAlgebra](../StandaloneProofs/MechanisticInterpretability/AttentionCircuitCompositionInductionHeadsAndPathAlgebra.lean) ([Guide](../StandaloneProofs/MechanisticInterpretability/AttentionCircuitCompositionInductionHeadsAndPathAlgebra.md))

**Topic:** Attention Circuit Composition, Induction Heads, Multi-Layer Path Algebra & Cross-Sublayer Routing

**Prior Art & Attribution**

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

**Scope & Non-Claims**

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

### 2. [AttentionIntrinsicGaugeRoPEAndMLACompression](../StandaloneProofs/MechanisticInterpretability/AttentionIntrinsicGaugeRoPEAndMLACompression.lean) ([Guide](../StandaloneProofs/MechanisticInterpretability/AttentionIntrinsicGaugeRoPEAndMLACompression.md))

**Topic:** Attention Intrinsic Gauge, RoPE Commutant & Context-Scaling Distortion, MLA Latent Compression, and BOS Sink vs. RoPE Lag Dichotomy

**Prior Art & Attribution**

- **Attention Lipschitz Geometry, Grouped-Query Attention & Attention Sinks:**
  - **Hyunjik Kim, George Papamakarios & Andriy Mnih**, "The Lipschitz Constant of Self-Attention,"
    *ICML 2021* (Lipschitz and Jacobian geometry of dot-product softmax attention).
  - **Joshua Ainslie, James Lee-Thorp, Michiel de Jong, Yury Zemlyanskiy, Federico Lebrón & Sumit
    Sanghai**, "GQA: Training Generalized Multi-Query Transformer Models from Multi-Head
    Checkpoints," *EMNLP 2023* (Grouped-Query Attention).
  - **Guangxuan Xiao, Yuandong Tian, Beidi Chen, Song Han & Mike Lewis**, "Efficient Streaming
    Language Models with Attention Sinks," *ICLR 2024* (zero-value attention sink phenomenon).
  - **Garrett Birkhoff** (1957), **Eberhard Hopf** (1963), and **Eugene Seneta** (projective /
    Dobrushin TV contraction for positive matrices).
- **Rotary Position Embeddings (`RoPE`), `ComRoPE` & Context-Window Scaling (`PI`, `YaRN`):**
  - **Jianlin Su, Murtadha Ahmed, Yu Lu, Shengfeng Pan, Wen Bo & Yunfeng Liu**, "RoFormer: Enhanced
    Transformer with Rotary Position Embedding," *Neurocomputing* 568:127063, 2024
    (arXiv:2104.09864, 2021).
  - **Shouyuan Chen, Sherman Wong, Liangjian Chen & Yuandong Tian**, "Extending Context Window of
    Large Language Models via Positional Interpolation," arXiv:2306.15595, 2023 (Position
    Interpolation, PI).
  - **Bowen Peng, Jeffrey Quesnelle, Honglu Fan & Enrico Shippole**, "YaRN: Efficient Context
    Window Extension of Large Language Models," *ICLR 2024* (piecewise high-frequency preservation).
  - **Hao Yu, Tangyu Jiang, Shuning Jia, Shannan Yan, Shunning Liu, Haolong Qian, Guanghao Li,
    Shuting Dong & Chun Yuan**, "ComRoPE: Scalable and Robust Rotary Position Embedding
    Parameterized by Trainable Commuting Angle Matrices," *CVPR 2025*.
- **Multi-Head Latent Attention (`MLA`) & Decoupled RoPE:**
  - **DeepSeek-AI**, "DeepSeek-V2: A Strong, Economical, and Efficient Mixture-of-Experts Language
    Model," arXiv:2405.04434, 2024 (Multi-Head Latent Attention, inference-time KV weight
    absorption, and Decoupled RoPE).
- **Provenance:** Combines **Mechanization of Known Theorem**, **Conditional Reduction /
  Cross-Domain Bridge**, and **Exact Sharpening / Boundary Counterexample** (5-way rank-1 collapse
  TFAE, exact `(ℂˣ)^m` RoPE commutant collapse and `ComRoPE` commutativity `iff`, unit-constant
  chord distortion bound with `PI` destruction witness, algebraic necessity of Decoupled RoPE for
  MLA absorption, 3-point cosine-recurrence impossibility of pure coupled-RoPE sinks, and exact
  BOS-sink vs. RoPE-lag horizon factorization).

**Scope & Non-Claims**

- `ropeCommutantUnitsEquiv` and `coupled_rope_commutant_obstruction_iff` strictly require
  `sin (θ a) ≠ 0` and pairwise distinct cosines `cos (θ a) ≠ cos (θ b)` (`a ≠ b`); colliding
  rotary frequencies admit strictly larger off-diagonal intertwiners.
- `signed_two_hop_lag_contrast_biclustering_exact` assumes clean block-separated lag-0 versus lag-1
  subcircuits; arbitrary mixed-role real layers do not automatically factor into pure disjoint
  blocks.
- The BOS-sink radial scaling results (`sink_output_radial_scaling`, `sink_linear_readout_sign_iff`)
  require a strictly zero-value sink (`v(none) = 0`) and homogeneous linear readout; nonzero sink
  value vectors add a translation term rather than a pure radial rescaling.
- The BOS-sink vs. RoPE-lag dichotomy (`sinkRopeCascadedBudget`, `sinkRopeCascadedHorizon`,
  `postSoftmaxPoEBudget`) analyzes idealized uniform-distractor and scalar distractor-filtering
  (`ρ_i > 0`) attention-dilution regimes rather than full multi-token semantic interference.
- All results are pure algebraic/analytic theorems over arbitrary finite dimensions and symbolic
  parameters; no empirical model weights or training dynamics are claimed.

### 3. [AttentionLogOddsRankCausalWidthAndAddressPooling](../StandaloneProofs/MechanisticInterpretability/AttentionLogOddsRankCausalWidthAndAddressPooling.lean) ([Guide](../StandaloneProofs/MechanisticInterpretability/AttentionLogOddsRankCausalWidthAndAddressPooling.md))

**Topic:** Attention Log-Odds Rank, Causal Width, Feature Extrapolation, Reversible Address Pooling, Scalar Readout Fibers, and Preconditioned Certification

**Prior Art & Attribution**

- **Low-Rank Attention Bottlenecks & Softmax Factorization:**
  - **Srinadh Bhojanapalli, Chulhee Yun, Ankit Singh Rawat, Sashank J. Reddi & Sanjiv Kumar**,
    "Low-Rank Bottleneck in Multi-head Attention Models," *ICML 2020* (low-rank constraints on
    dot-product attention heads and representation capacity).
  - **Zhilin Yang, Zihang Dai, Ruslan Salakhutdinov & William W. Cohen**,
    "Breaking the Softmax Bottleneck: A High-Rank RNN Language Model," *ICLR 2018* (row-shift
    minimum-rank characterization of the softmax bottleneck).
- **Partial Matrix Completion & Triangular Rank Extension:**
  - **Robert Grone, Charles R. Johnson, Eduardo M. Sá & Henry Wolkowicz**,
    "Positive definite completions of partial Hermitian matrices," *Linear Algebra and its
    Applications* 58:109–124, 1984 (foundational partial matrix completion theory).
  - **Hugo J. Woerdeman**, *Matrix and Operator Extensions*, CWI Tract 68, Centrum voor Wiskunde en
    Informatica, 1989 (lower-triangular minimum-rank matrix completion).
- **Transformer Circuits, QK/OV Factorizations & Information Sufficiency:**
  - **Nelson Elhage, Neel Nanda, Catherine Olsson, Tom Henighan, Nicholas Joseph, Ben Mann, Amanda
    Askell, Yuntao Bai, Anna Chen, Tom Conerly, Nova DasSarma, Dawn Drain, Deep Ganguli, Zac
    Hatfield-Dodds, Danny Hernandez, Andy Jones, Jackson Kernion, Liane Lovitt, Kamal Ndousse, Dario
    Amodei, Tom Brown, Jack Clark, Jared Kaplan, Sam McCandlish & Chris Olah**, "A Mathematical
    Framework for Transformer Circuits," *Transformer Circuits Thread*, 2021 (QK/OV decomposition of
    attention heads and residual-stream linear writes).
  - **David Blackwell**, "Equivalent Comparisons of Experiments," *Annals of Mathematical
    Statistics* 24(2):265–272, 1953 (garbling order and stochastic sufficiency of finite channels).
- **Exponential Maps & Chebyshev Systems:**
  - **Stefan Müller, Elisabeth Feliu, Georg Regensburger, Carsten Conradi, Anne Shiu & Alicia
    Dickenstein**, "Sign Conditions for Injectivity of Generalized Polynomial Maps with Applications
    to Chemical Reaction Networks and Real Algebraic Geometry," *Foundations of Computational
    Mathematics* 16:69–97, 2016 (arXiv:1311.5493) (sign-vector injectivity for exponential maps).
  - **Samuel Karlin & William J. Studden**, *Tchebycheff Systems: With Applications in Analysis and
    Statistics*, Interscience Publishers, 1966 (Chebyshev property of real exponential families).

**Scope & Non-Claims**

- **Exact Finite-Dimensional Scope:** Every theorem in this file is proved over exact real
  arithmetic (`ℝ`) or an arbitrary field `𝕜` for finite query/key/head index sets and
  finite-dimensional real vector or inner-product spaces.
- **Single-Head / Single-Site Exactness:** The width, completion, pooling, compiler, fiber, and
  value-identifiability equivalences apply to one exact attention layer or fixed linear aggregate
  write; they do not claim end-to-end identifiability across multi-layer nonlinear residual stacks
  or approximate finite-precision floating-point training dynamics beyond the explicit perturbation
  radius and gain bounds in Part V.
- **No Empirical Claims:** Zero learned weights, checkpoints, or empirical benchmarks appear in
  this file; all statements are pure mathematical laws and sharp algebraic equivalences.

### 4. [AttentionSoftmaxSimplexCascadesAndKVCacheNullspace](../StandaloneProofs/MechanisticInterpretability/AttentionSoftmaxSimplexCascadesAndKVCacheNullspace.lean) ([Guide](../StandaloneProofs/MechanisticInterpretability/AttentionSoftmaxSimplexCascadesAndKVCacheNullspace.md))

**Topic:** Attention Softmax Simplex Geometry, GQA Merge Ghosts, Long-Context Cascades & KV-Cache Nullspace Firewalls

**Prior Art & Attribution**

**Provenance Classification:** `Conditional Reduction / Cross-Domain Bridge` +
`Exact Sharpening / Boundary Counterexample` + `Mechanization of Known Theorem`.

- **Classical Probability, Information Theory & Markov Contraction Foundations:**
  - **Tiberiu Popoviciu**, "Sur les équations algébriques ayant toutes leurs racines réelles,"
    *Mathematica (Cluj)* 9:129–145, 1935 (sharp variance ceiling `Var(X) ≤ (M - m)² / 4`).
  - **Roland L. Dobrushin**, "Central limit theorem for nonstationary Markov chains. I, II,"
    *Theory of Probability and Its Applications* 1(1):65–80 and 1(4):329–383, 1956
    (ergodicity coefficient `τ(A)` and submultiplicative total-variation contraction).
  - **Garrett Birkhoff**, "Extensions of Jentzsch's theorem," *Transactions of the American
    Mathematical Society* 85(1):219–227, 1957; **Eberhard Hopf**, "An inequality for positive
    linear integral operators," *Journal of Mathematics and Mechanics* 12(5):683–692, 1963; and
    **Eugene Seneta**, *Non-negative Matrices and Markov Chains*, Springer, 1981
    (projective / hyperbolic-tangent TV contraction from log-ratio oscillation).
  - **Robert M. Fano**, *Class Notes for Course 6.574: Transmission of Information*, MIT, 1952
    (Fano entropy-concentration inequality).
- **Transformer Attention, GQA, MLA, Sinks & Circuit Editing Prior Art:**
  - **Noam Shazeer**, "GLU Variants Improve Transformer," arXiv:2002.05202, 2020 (SwiGLU MLP
    parameterization used in the terminal-layer slot transplant lemmas).
  - **Hyunjik Kim, George Papamakarios & Andriy Mnih**, "The Lipschitz Constant of Self-Attention,"
    *ICML 2021* (Lipschitz and Jacobian geometry of dot-product softmax attention).
  - **Nelson Elhage, Neel Nanda, Catherine Olsson, Tom Henighan et al.**, "A Mathematical
    Framework for Transformer Circuits," *Transformer Circuits Thread*, 2021; **Mor Geva, Roei
    Schuster, Jonathan Berant & Omer Levy**, "Transformer Feed-Forward Layers Are Key-Value
    Memories," *EMNLP 2021*; and **Catherine Olsson, Nelson Elhage, Neel Nanda et al.**,
    "In-context Learning and Induction Heads," *Transformer Circuits Thread*, arXiv:2209.11895,
    2022.
  - **Joshua Ainslie, James Lee-Thorp, Michiel de Jong, Yury Zemlyanskiy, Federico Lebrón &
    Sumit Sanghai**, "GQA: Training Generalized Multi-Query Transformer Models from Multi-Head
    Checkpoints," *EMNLP 2023* (Grouped-Query Attention).
  - **Guangxuan Xiao, Yuandong Tian, Beidi Chen, Song Han & Mike Lewis**, "Efficient Streaming
    Language Models with Attention Sinks," *ICLR 2024* (zero-value attention sink phenomenon).
  - **DeepSeek-AI**, "DeepSeek-V2: A Strong, Economical, and Efficient Mixture-of-Experts
    Language Model," arXiv:2405.04434, 2024 (Multi-Head Latent Attention KV projection geometry).

**Scope & Non-Claims**

- **Pre-softmax logit perturbation scope:** `attention_simplex_logit_perturbation_tv_bound` and
  `softmax_l1_le_half_osc` / `softmax_l1_le_linf` assume explicit bounds on the pre-softmax logit
  perturbation (`|z'_s - z_s| ≤ ε` or `osc(z' - z)`) and value norms (`‖v_s‖ ≤ M_v`). They do not
  bound how raw input perturbations map into dot-product logits `qᵀ k` without explicit input norm
  or normalization bounds (dot-product self-attention is not globally Lipschitz on unbounded
  inputs, per Kim–Papamakarios–Mnih 2021).
- **Pure-attention vs. residual/MLP rank collapse:** `rowSoftmax_iterated_rank_collapse` and
  `dobrushin_chain_diam_contraction` govern compositions of pure row-stochastic attention maps
  `A_0 ⋯ A_{L-1} V`; they do not claim rank collapse in full Transformers with residual skip
  connections, layer normalization, or nonlinear MLP blocks.
- **Idealized long-context & cascade dilution models:** Parts IV–V analyze worst-case scalar
  needle-vs-distractor logit margins (`Δ ≤ z i₀ - z j`), uniform scalar distractor-filtering
  stages `ρ_i ∈ (0, 1)`, pre-softmax additive-logit `K`-head aggregation, and binary
  Product-of-Experts aggregation. These are exact analytical models of attention-dilution regimes,
  not claims about full multi-token semantic interference or training dynamics.
- **Static KV-nullspace & single-step transplant scope:** `kv_nullspace_edit_preserves_future_kv_cache_exact`
  and `multi_horizon_kv_nullspace_dimension_lower_bound` certify exact zero Key/Value drift for
  linear maps `K_m, V_m` acting directly on the perturbed residual vector `h + dh`; downstream
  nonlinear layer transformations (LayerNorm/RMSNorm or intervening MLPs) must be composed
  separately if edits are inserted earlier than the final block. Likewise, the slot-transplant
  flip warranties certify a strict pairwise logit inequality (`v_eot > v_alt`) under caller-supplied
  tail, gain, and deficit bounds `deficit + B_tail < gain`, not global benchmark accuracy across
  arbitrary prompts.

### 5. [CausalAbstractionQuotientAndCircuitFaithfulness](../StandaloneProofs/MechanisticInterpretability/CausalAbstractionQuotientAndCircuitFaithfulness.lean) ([Guide](../StandaloneProofs/MechanisticInterpretability/CausalAbstractionQuotientAndCircuitFaithfulness.md))

**Topic:** Interchange-Faithful Causal Abstraction Quotients & Circuit-Localization Faithfulness Algebra

**Prior Art & Attribution**

- **Provenance Badge:** `Conditional Reduction / Cross-Domain Bridge` + `Exact Sharpening / Boundary Counterexample`.
- **Verified Prior Art:**
  - Atticus Geiger, Hanson Lu, Thomas F. Icard, and Christopher Potts (NeurIPS 2021), *"Causal
    Abstractions of Neural Networks"* — interchange-intervention alignment between low-level neural
    representations and high-level causal models.
  - Atticus Geiger, Duligur Ibeling, Amir Zur, Maheep Chaudhary, Sonakshi Chauhan, Jing Huang,
    Aryaman Arora, Zhengxuan Wu, Noah Goodman, Christopher Potts, and Thomas Icard (JMLR 2025, 26),
    *"Causal Abstraction: A Theoretical Foundation for Mechanistic Interpretability"* — unified
    causal abstraction framework for circuit analysis, patching, and DAS.
  - Aaron Mueller, Atticus Geiger, Sarah Wiegreffe, Dana Arad, Iván Arcuschin, Adam Belfki,
    Yik Siu Chan, Jaden Fiotto-Kaufman, Tal Haklay, Michael Hanna, Jing Huang, Rohan Gupta,
    Yaniv Nikankin, Hadas Orgad, Nikhil Prakash, Anja Reusch, Aruna Sankaranarayanan, Shun Shao,
    Alessandro Stolfo, Martin Tutek, Amir Zur, David Bau, and Yonatan Belinkov (ICML 2025),
    *"MIB: A Mechanistic Interpretability Benchmark"* — standardized circuit-localization metrics
    (CPR, CMD) and causal-variable tracks.
  - Edward F. Moore (1956), *"Gedanken-experiments on sequential machines"*, *Automata Studies*,
    pp. 129–153 — finite-state distinguishability bound `N - 1` (and `N - 2` with split
    observations).

**Scope & Non-Claims**

- The causal-abstraction equivalence theorems apply to *exact* (zero-error) deterministic
  interchange-faithful abstractions over declared intervention sets; approximate / graded
  stochastic interchange accuracy (e.g., `IIA < 1`) requires separate quantitative perturbation
  bounds.
- The circuit-localization algebraic laws (`CPR`/`CMD` manifold, Kirchhoff cut telescoping,
  bottleneck path closure, 3-term live-patching split, and `StrictMono` warp `CMD` blowup) hold
  identically for any finite scored DAG and grid quadrature without assuming specific neural
  weights.
- First-order Grassmann subspace disentanglement characterizes linearized interchange objectives
  `tr(P S)` for symmetric operators `S`; nonlinear downstream activation curvature is outside the
  first-order trace objective.

### 6. [DecisionRegionIdentifiabilityHierarchyAndFiberSensitivity](../StandaloneProofs/MechanisticInterpretability/DecisionRegionIdentifiabilityHierarchyAndFiberSensitivity.lean) ([Guide](../StandaloneProofs/MechanisticInterpretability/DecisionRegionIdentifiabilityHierarchyAndFiberSensitivity.md))

**Topic:** Decision-Region Identifiability Hierarchy, Realizability Walls, Fiber Sensitivity & Dynamical Quotient Equivalence

**Prior Art & Attribution**

- **Neural Network Identifiability & Function-to-Weight Quotients:**
  - Charles Fefferman (1994), *"Reconstructing a neural net from its output"*, *Revista Matemática
    Iberoamericana* 10(3), pp. 507–555 — foundational function-to-weight neural network
    identifiability. `[Mechanization of Known Theorem]`
  - David Rolnick and Konrad P. Körding (ICML 2020), *"Reverse-Engineering Deep ReLU Networks"* —
    recovering weights and biases from linear-region boundaries. `[Adapted from literature]`
  - Verner Vlačić and Helmut Bölcskei (2021, *Advances in Mathematics* / `arXiv:2006.11727`),
    *"Affine Symmetries and Neural Network Identifiability"*. `[Adapted from literature]`
  - Joachim Bona-Pellissier, François Bachoc, and François Malgouyres (NeurIPS 2022), *"Local
    Identifiability of Deep ReLU Neural Networks: the Theory"*. `[Adapted from literature]`
  - Michael T. Pearce et al. (ICLR 2025), *"Bilinear MLPs enable weight-based mechanistic
    interpretability"* — symmetric bilinear interaction matrices of gated MLPs.
    `[Bridge]` + `[Exact Sharpening / Boundary Counterexample]`
- **Depth Separation & Boolean Interaction Walls:**
  - Matus Telgarsky (COLT 2016, PMLR 49), *"Benefits of depth in neural networks"* — width-2
    depth-`L` tent-map `ReLU` network generating `2^{L-1}` oscillations requiring exponential shallow
    width `Ω(2^L)`. `[Mechanization of Known Theorem]`
  - John C. Harsanyi (1963) & Michel Grabisch / Marc Roubens (1999) — Möbius–Harsanyi dividends on
    finite Boolean lattices. `[Classical/textbook]` + `[Exact Sharpening / Boundary Counterexample]`
- **Localized Editing, Low-Rank Adaptation & Signed Cancellation:**
  - Edward J. Hu et al. (ICLR 2022), *LoRA*; Kevin Meng et al. (NeurIPS 2022), *ROME*; Nicholas J.
    Higham (SIAM 2002), *Accuracy and Stability of Numerical Algorithms* (catastrophic cancellation
    condition number). `[Bridge]` + `[Original here]`
- **Dynamical Behavioral Quotients, Linear Observability & Householder SSMs:**
  - Edward F. Moore (1956), *Gedanken-Experiments on Sequential Machines*; Rudolf E. Kálmán (1960),
    *On the General Theory of Control Systems*; Songlin Yang et al. (ICLR 2025), *Gated Delta
    Networks*. `[Classical/textbook]` + `[Original here]`

**Scope & Non-Claims**

Telgarsky separation and the 1-layer width lower bound formalize exact real-valued 1D
piecewise-linear sign alternation (`m ≥ 2^L - 1`); they do not formalize `L¹`/`L²`
classification-error approximation bounds over probability distributions. The identifiability
ladder and editing-efficiency bounds (`η / (2 L_θ)`, `1 / sin θ`) apply to exact
Lipschitz/linearized readouts and declared protected cones, without claiming statistical
sample-complexity bounds for black-box model extraction. All dynamical quotient theorems hold for
exact deterministic Moore machines and linear state-space transitions over `ℝ` under declared
admissible write classes, without claiming stochastic Markov-chain approximation rates.

### 7. [DecisionRegionNerveTopologyAndBifurcation](../StandaloneProofs/MechanisticInterpretability/DecisionRegionNerveTopologyAndBifurcation.lean) ([Guide](../StandaloneProofs/MechanisticInterpretability/DecisionRegionNerveTopologyAndBifurcation.md))

**Topic:** Decision-Region Nerve Topology, Bifurcation Walls, Compositional Pullback Algebra & Hadamard Margin Obstructions

**Prior Art & Attribution**

- **Nerve Topology, Bi-Lipschitz Residual Flows & Morse Bifurcation:** J. Leray (1945),
  *Sur la forme des espaces topologiques et sur les points fixes des représentations*, J. Math.
  Pures Appl. 24, 95–167; U. Bauer, M. Kerber, F. Roll & A. Rolle (2023), *A unified view on the
  functorial nerve theorem and its variations*, J. Eur. Math. Soc.; J. Milnor (1963), *Morse Theory*,
  Princeton Univ. Press; J. Behrmann, W. Grathwohl, R. T. Q. Chen, D. Duvenaud & J.-H. Jacobsen
  (ICML 2019), *Invertible Residual Networks*; E. Dupont, A. Doucet & Y. W. Teh (NeurIPS 2019),
  *Augmented Neural ODEs*; G. Naitzat, A. Zhitnikov & L.-H. Lim (JMLR 2020), *Topology of Deep
  Neural Networks*. Provenance: **Mechanization of Known Theorem** + **Conditional Reduction /
  Cross-Domain Bridge**.
- **Pre-Norm Readout Geometry & Additive Attribution Obstructions:** J. L. Ba, J. R. Kiros &
  G. E. Hinton (2016), *Layer Normalization*; B. Zhang & R. Sennrich (NeurIPS 2019), *Root Mean
  Square Layer Normalization*; R. Xiong et al. (ICML 2020), *On Layer Normalization in the
  Transformer Architecture*; L. S. Shapley (1953) & J. C. Harsanyi (1963) on Möbius/Harsanyi
  interaction curls. Provenance: **Exact Sharpening / Boundary Counterexample**.
- **Behavioral Quotients & Causal Abstraction Faithfulness:** E. F. Moore (1956), *Gedanken-experiments
  on sequential machines*; J. Myhill (1957) & A. Nerode (1958); A. Geiger, H. Lu, T. F. Icard &
  C. Potts (NeurIPS 2021) and A. Geiger et al. (JMLR 2025), *Causal Abstraction: A Theoretical
  Foundation for Mechanistic Interpretability*; A. Mueller et al. (ICML 2025), *MIB: A Mechanistic
  Interpretability Benchmark* (`CPR`/`CMD` circuit faithfulness). Provenance: **Conditional
  Reduction / Cross-Domain Bridge** + **Exact Sharpening / Boundary Counterexample**.
- **Sylvester–Hadamard Discrepancy, Forster Margin & Low-Rank Attention Walls:** J. H. Lindsey II
  (1964; cf. Kushilevitz & Nisan, *Communication Complexity*, Cambridge 1997); J. Forster (JCSS
  2002), *A linear lower bound on the unbounded error probabilistic communication complexity*;
  J. Alman & Z. Song (NeurIPS 2023), *Fast Attention Requires Bounded Entries*. Provenance:
  **Mechanization of Known Theorem**.

**Scope & Non-Claims**

- Part I formalizes low-degree topological invariants (`LabelOccurs`, `BoundaryAdjacent`,
  `CellJoined`, `IsPathConnected`) and exact 2-face Harsanyi curl; it does not formalize higher
  homotopy groups `π_k` (`k ≥ 2`) or singular homology of arbitrary non-triangulable spaces.
  Bi-Lipschitz residual-stack invariance applies to contractive residual branches (`Lip(f) < 1`)
  on complete normed spaces.
- Part II's cover persistence and safe corridors are conditional on caller-supplied spatial and
  temporal Lipschitz constants (`L`, `L_t`) and strictly positive cover stability radius `η* > 0`.
  Morse island-birth criticality proves first-order stationarity (`M = 0`, `L = 0`, `∂_t M ≥ 0`)
  at interior first-birth points without assuming non-degeneracy of the second-order Hessian.
- Part III's benign-vs-destructive compression dichotomy applies to exact deterministic finite-state
  transition systems (`MooreMachine`) and exact zero-error causal abstractions; approximate or
  stochastic interchange accuracy (`IIA < 1`) requires separate quantitative perturbation bounds.
- Part IV applies to exact Boolean functions on the finite hypercube `Fin n → Fin 2` and real
  halfspace/low-rank matrix representations, establishing worst-case algebraic walls for the
  Sylvester–Hadamard matrix without making average-case or depth-`≥ 2` threshold-circuit claims.

### 8. [GatedMLPCubicTensorAndOvercompleteJennrichRecovery](../StandaloneProofs/MechanisticInterpretability/GatedMLPCubicTensorAndOvercompleteJennrichRecovery.lean) ([Guide](../StandaloneProofs/MechanisticInterpretability/GatedMLPCubicTensorAndOvercompleteJennrichRecovery.md))

**Topic:** Gated-MLP Cubic/Quintic Tensor Identifiability, Oblique & Overcomplete Khatri–Rao Jennrich Recovery, Order-`(2m+1)` Lifting & Orthogonal Jacobi (`JADE`) Multi-Slice Unmixing

**Prior Art & Attribution**

- **Provenance Badge:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`.
- **Verified Literature Citations:**
  - **C. G. Khatri & C. Radhakrishna Rao**, "Solutions to some functional equations and their
    applications to characterization of probability distributions," *Sankhyā: The Indian Journal
    of Statistics, Series A* 30(2):167–180, 1968 (Khatri–Rao product and Gram–Hadamard identity).
  - **Richard A. Harshman**, "Foundations of the PARAFAC procedure: Models and conditions for
    an 'explanatory' multi-modal factor analysis," *UCLA Working Papers in Phonetics* 16:1–84,
    1970 (credits Robert Jennrich for the two-slice matrix-pencil algorithm).
  - **Lieven De Lathauwer**, "A link between the canonical decomposition in multilinear algebra
    and simultaneous matrix diagonalization," *SIAM J. Matrix Anal. Appl. (SIMAX)* 28(3):642–666,
    2006 (overcomplete Khatri–Rao lifting).
  - **Animashree Anandkumar, Rong Ge, Daniel Hsu, Sham M. Kakade & Matus Telgarsky**, "Tensor
    Decompositions for Learning Latent Variable Models," *JMLR* 15:2773–2832, 2014.
  - **Jean-François Cardoso & Antoine Souloumiac**, "Blind beamforming for non-Gaussian signals,"
    *IEE Proceedings-F* 140(6):362–370, 1993 (`JADE` simultaneous orthogonal diagonalization).
  - **Angelika Bunse-Gerstner, Ralph Byers & Volker Mehrmann**, "Numerical methods for
    simultaneous diagonalization," *SIMAX* 14(4):927–949, 1993.
  - **Volodymyr Kuleshov, Arun Tejasvi Chaganty & Percy Liang**, "Tensor Factorization via
    Matrix Factorization," *AISTATS 2015*, JMLR W&CP 38:507–516.
  - **Noam Shazeer**, "GLU Variants Improve Transformer," arXiv:2002.05202, 2020;
    **Michael T. Pearce, Thomas Dooms, Alice Rigg, Jose M. Oramas & Lee Sharkey**, "Bilinear
    MLPs enable weight-based mechanistic interpretability," *ICLR 2025*.

**Scope & Non-Claims**

- **Mandatory Counterexample 2 — Degenerate quadratic eigenspaces are *not* automatically split
  by the degree-3 cubic tensor (`H_v = 6 I₂, T_v ≡ 0`):** Adding antipodal twins `(-w₁, -u₁)`
  and `(-w₂, -u₂)` to `(w₁, u₁) = ((2, 1), (2, -1))` and `(w₂, u₂) = ((1, 2), (-1, 2))` (all
  with `⟨v, d_j⟩ = 1`) doubles the symmetric quadratic operator to `H_v = 6 I₂` (full `O(2)`
  rotational symmetry) while canceling the degree-3 cubic form
  `T_v(x) = (1/4) ∑ ⟨v, d_j⟩ ⟨w_j, x⟩² ⟨u_j, x⟩ ≡ 0` identically
  (`degenerate_six_id_zero_cubic_counterexample`). Therefore
  `cubicForm_orthogonal_breaks_Ok_to_perm` strictly requires its stated hypothesis of tied
  collinear orthonormal weights `w_i = u_i = e_i` with equal nonzero readout `λ`.
- **Single-neuron swap-break scope:** `swigluCubicForm_swap_eq_iff` holds for a single neuron;
  in multi-neuron sums, cross-neuron symmetry can restore `w ↔ u` invariance.
- **Local-at-origin Taylor scope:** `swiglu_odd_div_cube_tendsto_cubicForm`,
  `prenorm_swiglu_odd_div_cube_tendsto_cubicForm`, and
  `swiglu_odd_sub_cubic_div_pow5_tendsto_quinticForm` are local `t → 0` limits (not global
  identities at large activation norms).
- **Rank ceilings:** Two-slice Jennrich requires `k ≤ min(d_in, d_out)`
  (`overcomplete_single_pencil_impossible` proves impossibility for `k > d_in`); degree-5
  Khatri–Rao requires `k ≤ d_in (d_in + 1) / 2` with full Khatri–Rao column rank; order-`(2m+1)`
  lifting requires `k ≤ C(d + m - 1, m)` (`order_2m_plus_1_overcomplete_rank_ceiling_impossible`).
- **Simultaneous diagonalization & whitening scope:** `joint_diag_unique_signed_perm` requires
  pairwise-distinct `p`-slice eigenvalue signatures and exact `offDiagLoss = 0`; Order-5 rescue
  requires a whitening matrix `W` with `W * khatriRao A A = U ∈ O(r)`.

### 9. [KruskalThreeWayTensorUniqueness](../StandaloneProofs/MechanisticInterpretability/KruskalThreeWayTensorUniqueness.lean) ([Guide](../StandaloneProofs/MechanisticInterpretability/KruskalThreeWayTensorUniqueness.md))

**Topic:** Kruskal's Three-Way Tensor Uniqueness Theorem, Permutation Lemma & Gated-MLP Identifiability Corollaries

**Prior Art & Attribution**

- **Provenance Badge:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`.
- **Verified Literature Citations:**
  - **Joseph B. Kruskal**, "Three-way arrays: rank and uniqueness of trilinear decompositions,
    with application to arithmetic complexity and statistics," *Linear Algebra and Its
    Applications* 18(2):95–138, 1977 (Kruskal's uniqueness theorem `2R + 2 ≤ k_A + k_B + k_C`
    and the Permutation Lemma).
  - **Richard A. Harshman**, "Foundations of the PARAFAC procedure: Models and conditions for
    an 'explanatory' multi-modal factor analysis," *UCLA Working Papers in Phonetics* 16:1–84,
    1970 (credits Robert Jennrich for the two-slice matrix-pencil algorithm); **S. E. Leurgans,
    R. T. Ross & R. B. Abel**, "A decomposition for three-way arrays," *SIAM J. Matrix Anal.
    Appl.* 14(4):1064–1083, 1993.
  - **C. G. Khatri & C. Radhakrishna Rao**, "Solutions to some functional equations and their
    applications to characterization of probability distributions," *Sankhyā: The Indian Journal
    of Statistics, Series A* 30(2):167–180, 1968.
  - **N. D. Sidiropoulos & R. Bro**, "On the uniqueness of multilinear decomposition of N-way
    arrays," *J. Chemometrics* 14(3):229–239, 2000 (Kruskal rank of Khatri–Rao products).
  - **T. Jiang & N. D. Sidiropoulos**, *IEEE Trans. Signal Process.* 52:2625–2636, 2004;
    **A. Stegeman & N. D. Sidiropoulos**, *Linear Algebra Appl.* 420:540–552, 2007;
    **J. A. Rhodes**, *Linear Algebra Appl.* 432:1818–1824, 2010; **H. Derksen**,
    *Linear Algebra Appl.* 438:708–712, 2013; **J. M. Landsberg**, *Tensors: Geometry and
    Applications*, AMS, 2012.
  - **Noam Shazeer**, "GLU Variants Improve Transformer," arXiv:2002.05202, 2020;
    **Michael T. Pearce, Thomas Dooms, Alice Rigg, Jose M. Oramas & Lee Sharkey**, "Bilinear
    MLPs enable weight-based mechanistic interpretability," *ICLR 2025*.

**Scope & Non-Claims**

- **Exact algebraic uniqueness only:** No recovery algorithm, noise tolerance, or perturbation
  stability bound is proved here.
- **Arbitrary-field generality vs. real specialization:** The Permutation Lemma, Kruskal's
  uniqueness theorem (`kruskal_uniqueness`, `kruskal_uniqueness_existsUnique`,
  `kruskal_isLeast_tensorRank`), `jennrich_unique_iff`, and `kruskal_bound_sharp` hold over
  **every** field `K` (including finite fields; no `[Infinite K]` hypothesis is required).
  The coordinate 3-tensor, Khatri–Rao, Waring-rank, and SwiGLU corollaries are over `ℝ`.
- **Sufficiency and sharpness:** Kruskal's inequality `2 * R + 2 ≤ kA + kB + kC` is sufficient
  for uniqueness; `kruskal_bound_sharp` exhibits sharpness at `(R, R, 1)` (sum `2 * R + 1`)
  for every field and every `R ≥ 2`, while `tied_swiglu_cubic_krank_one_witness` shows the
  Kruskal-rank hypothesis cannot be dropped for tied cubic forms.
- **3-way finite-dimensional scope:** Only 3-way decompositions in finite-dimensional vector
  spaces are formalized (not `N`-way Sidiropoulos–Bro). The tensor-product bridge uses
  `(VA ⊗[K] VB) ⊗[K] VC`.
- **SwiGLU readout hypotheses:** `tied_swiglu_readout_identifiable` and its pre-norm version
  assume the logistic sigmoid gate, tied gate and value vectors (`w = u`), zero additive biases,
  nonvanishing readout weights `⟪v, d j⟫ ≠ 0`, equal neuron count `m`, and (for pre-norm)
  identical `D > 0`, `eps > 0`, `C`, `Γ` with `Γ ∘ₗ C` surjective. They identify `w` and
  `⟪v, d j⟫` up to neuron permutation (not the full down-projection vectors `d j`).

### 10. [MobiusHarsanyiAttributionAndSharedResponseReconciliation](../StandaloneProofs/MechanisticInterpretability/MobiusHarsanyiAttributionAndSharedResponseReconciliation.lean) ([Guide](../StandaloneProofs/MechanisticInterpretability/MobiusHarsanyiAttributionAndSharedResponseReconciliation.md))

**Topic:** Möbius–Harsanyi Attribution, Selectope Collapse, Shared-Response Reconciliation & Shapley Duality

**Prior Art & Attribution**

- **Provenance Badge:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`.
- **Verified Prior Art:**
  - Lloyd S. Shapley (1953), *"A Value for n-Person Games"*, *Contributions to the Theory of Games*
    Vol. II, Annals of Mathematics Studies 28, pp. 307–317 — Shapley value and its four
    characterizing axioms.
  - John C. Harsanyi (1963), *"A Simplified Bargaining Model for the n-Person Cooperative Game"*,
    *International Economic Review* 4(2), pp. 194–220 — Harsanyi dividends (Möbius transform on the
    Boolean subset lattice `2^N`).
  - Peter L. Hammer, Uri N. Peled, and S. Sorensen (1977), *"Pseudo-Boolean functions and game
    theory. I. Core elements and Shapley value"*, *Cahiers du Centre d'Études de Recherche
    Opérationnelle* 19, pp. 159–176 — introduced the selectope (Harsanyi set).
  - Peter L. Hammer and Ron Holzman (1992), *"Approximations of pseudo-Boolean functions;
    applications to game theory"*, *Zeitschrift für Operations Research* 36, pp. 3–21 — best
    linear/additive approximations of set functions.
  - Michel Grabisch and Marc Roubens (1999), *"An axiomatic approach to the concept of interaction
    among players in cooperative games"*, *International Journal of Game Theory* 28, pp. 547–565 —
    axiomatic coalition interaction indices via Möbius inversion.
  - Jean Derks, Hans Haller, and Hans Peters (2000), *"The selectope for cooperative games"*,
    *International Journal of Game Theory* 29(1), pp. 23–38 — selectope characterization and
    relation to sharing rules.
  - Scott M. Lundberg and Su-In Lee (NeurIPS 2017), *"A Unified Approach to Interpreting Model
    Predictions"* — SHAP feature attribution framework.
  - Mukund Sundararajan and Amir Najmi (ICML 2020), *"The Many Shapley Values for Model
    Explanation"* — multiplicity and operational ambiguity of Shapley attributions in ML.

**Scope & Non-Claims**

- Applies to arbitrary finite set functions `f : Finset ι → ℝ` (e.g., intervention/ablation
  readouts on finite component rosters).
- The `L²`/`L∞` attribution-unfaithfulness floors and selectope-width bounds apply to *all* purely
  additive surrogate predictors `g(U) = c + ∑_{i ∈ U} a_i` (including Shapley/SHAP values); they do
  not rule out higher-order (`k ≥ 2`) polynomial or interaction-index surrogates, nor do they
  address sampling variance of Monte Carlo Shapley estimators.
- Partial-observation and polyhedral-uncertainty duality theorems characterize exact worst-case
  contrast intervals under deterministic `ℓ¹` dividend-mass budgets and finite convex error hulls;
  they do not assert statistical confidence intervals under stochastic sampling noise.

### 11. [MultiscaleCausalEmergenceAndCoTEpiphenomenality](../StandaloneProofs/MechanisticInterpretability/MultiscaleCausalEmergenceAndCoTEpiphenomenality.lean) ([Guide](../StandaloneProofs/MechanisticInterpretability/MultiscaleCausalEmergenceAndCoTEpiphenomenality.md))

**Topic:** Multiscale Causal Emergence 2.0, Approximate Lumpability, CoT Epiphenomenality & End-to-End 4-Grain Stability

**Prior Art & Attribution**

- **Provenance:** **`Mechanization of Known Theorem`** + **`Conditional Reduction / Cross-Domain Bridge`** + **`Exact Sharpening / Boundary Counterexample`**.
- **Causal Emergence 2.0, Lumpability & Entropy Continuity:**
  - John G. Kemeny and J. Laurie Snell (1960), *Finite Markov Chains*, Van Nostrand — strong
    lumpability of finite Markov chains.
  - Garrett Birkhoff (1957), Eberhard Hopf (1963), and Eugene Seneta — projective-metric /
    Dobrushin ergodicity contraction bounds (`tanh(Ω / 4)`).
  - Erik P. Hoel, Larissa Albantakis, and Giulio Tononi (PNAS 2013, 110(49)), *"Quantifying causal
    emergence shows that macro can beat micro"* — original causal emergence framework.
  - Erik Hoel (2025, `arXiv:2503.13395`), *"Causal Emergence 2.0: Quantifying emergent
    complexity"* — size-free causal primitives (`Det`, `Deg`, `CP`), multiscale apportionment
    (`ΔCP_r`), and emergent complexity `EC = H(w)`.
- **Chain-of-Thought Causal Faithfulness & Epiphenomenality:**
  - Miles Turpin, Julian Michael, Ethan Perez, and Samuel R. Bowman (NeurIPS 2023), *"Language
    Models Don't Always Say What They Think: Unfaithful Explanations in Chain-of-Thought Prompting"*
    — empirical demonstration of unfaithful post-hoc rationalization in CoT.
  - Tamera Lanham et al. (2023, `arXiv:2307.13702`), *"Measuring Faithfulness in Chain-of-Thought
    Reasoning"* — intervention and erasure tests for CoT causal faithfulness.
  - William Merrill and Ashish Sabharwal (ICLR 2024), *"The Expressive Power of Transformers with
    Chain of Thought"* — formal characterization of intermediate reasoning steps.
- **Blackwell–QIF Data Processing & Autoregressive Trajectory Stability:**
  - David Blackwell (1953), *"Equivalent Comparisons of Experiments"*, *Annals of Mathematical
    Statistics* 24(2), pp. 265–272 — Blackwell channel ordering and garbling equivalence.
  - Alessandro Abate, Frank Redig, and Ilya Tkachev (2014), *"On the effect of perturbation of
    conditional probabilities in total variation"*, *Statistics & Probability Letters* 88, pp. 1–8
    — finite-horizon perturbed conditional kernel TV bounds.
  - Mário S. Alvim, Konstantinos Chatzikokolakis, Annabelle McIver, Carroll Morgan, Catuscia
    Palamidessi, and Geoffrey Smith (2020), *The Science of Quantitative Information Flow*,
    Springer — posterior `g`-vulnerability, Bayes vulnerability, and Blackwell–QIF data-processing
    inequalities.
- **Scale–Capacity–Emergence Dichotomy:**
  - Thomas Zaslavsky (1975), *Facing Up to Arrangements: Face-Count Formulas for Partitions of
    Space by Hyperplanes*, Memoirs of the AMS 154 — hyperplane arrangement chamber counts
    `∑_{k=0}^d C(m, k)`.
  - Jason Wei et al. (TMLR 2022), *"Emergent Abilities of Large Language Models"* — empirical
    characterization of sharp capability transitions with scale.
  - Rylan Schaeffer, Brando Miranda, and Sanmi Koyejo (NeurIPS 2023, Outstanding Paper), *"Are
    Emergent Abilities of Large Language Models a Mirage?"* — sharp jumps in nonlinear/compositional
    metrics `(1 - ε)^T` from smooth power-law per-token error `ε(N) = C N^{-α}`.

**Scope & Non-Claims**

- All theorems apply to finite-state discrete stochastic channels `K : X → Y → ℝ`, finite
  vocabularies `V`, finite horizons `T`, and declared finite coarse-graining partitions `π : S → Q`.
- Empirical Causal Emergence 2.0 scores on real networks depend on the declared macro-partition
  `π`; no algorithmic partition-search optimality is claimed.
- The CoT epiphenomenality equivalence `IsEpiphenomenalCoT ↔ cotDeltaCP = 0` characterizes
  observational/interventional dependence of the final answer distribution on the scratchpad
  conditional on the prompt; it does not certify semantic truth or human-interpretable correctness
  of the generated reasoning text.
- The 4-grain micro-to-macro stability theorem propagates caller-supplied per-layer Lipschitz
  constants and perturbation norms; linear horizon scaling `T · ε` can saturate near `1` at long
  horizons unless per-step drift scales as `o(1 / T)`.
- The scale–capacity–emergence theorems analyze exact algebraic properties of `K`-chamber-factored
  channels, Bernoulli compositional trajectories `(1 - ε)^T`, and parametric power-law error curves
  `ε(N) = C N^{-α}`; they do not derive empirical scaling exponents `α` from neural network
  training dynamics.

### 12. [NeuralCollapseSimplexETFAndTopKMoEGeometry](../StandaloneProofs/MechanisticInterpretability/NeuralCollapseSimplexETFAndTopKMoEGeometry.lean) ([Guide](../StandaloneProofs/MechanisticInterpretability/NeuralCollapseSimplexETFAndTopKMoEGeometry.md))

**Topic:** Neural Collapse Simplex ETF Optimality, Conservation-Indexed InfoNCE & Top-`k` MoE Router Geometry

**Prior Art & Attribution**

- **Neural Collapse (`NC1–NC4`) Simplex ETF Geometry & Conservation-Indexed InfoNCE Continuum**
  *(Provenance: `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`)*:
  - **Vardan Papyan, X. Y. Han & David L. Donoho**, "Prevalence of neural collapse during the
    terminal phase of deep learning training," *Proceedings of the National Academy of Sciences
    (PNAS)* 117(40):24652–24663, 2020 (`NC1–NC4` phenomenology and Simplex Equiangular Tight Frame
    geometry).
  - **Tongzhou Wang & Phillip Isola**, "Understanding Contrastive Representation Learning through
    Alignment and Uniformity on the Hypersphere," *ICML 2020* (hyperspherical uniformity and InfoNCE
    lower bounds).
  - **Lloyd R. Welch**, "Lower bounds on the maximum cross correlation of signals," *IEEE
    Transactions on Information Theory* 20(3):397–399, 1974 (Welch coherence floor matching Simplex
    ETF coherence in the `(K - 1)`-dimensional centered subspace).
  - *Exact sharpening contributed here:* proves in arbitrary real inner-product spaces that
    `IsSimplexETF` is the unique global maximizer of worst-class certified Euclidean robustness radius
    `topKRadius` with an explicit strictly smaller adversarial flip witness for every non-ETF unit
    classifier, and unifies Simplex ETF (`η = 0`), nonnegative-orthant orthonormal (`η = 1/K`), and
    full collapse (`η = 1`) into a single strictly monotone conservation-indexed InfoNCE and radius
    continuum with exact equiangularity `iff` characterizations and Pre-RMSNorm sink-removal gain.
- **Top-`k` Router Polytope, Tropical Softmax–Top-`k` Convergence & Shared-Base Delta-Slot MoE
  Upcycling**
  *(Provenance: `Mechanization of Known Theorem` + `Conditional Reduction / Cross-Domain Bridge`)*:
  - **Gyula (Julius) Farkas**, "Theorie der einfachen Ungleichungen," *Journal für die reine und
    angewandte Mathematik (Crelle)* 124:1–27, 1902 (Farkas duality for batch load-bias
    infeasibility).
  - **Guido Montúfar, Razvan Pascanu, Kyunghyun Cho & Yoshua Bengio**, "On the Number of Linear
    Regions of Deep Neural Networks," *NeurIPS 2014* (polyhedral linear-region geometry).
  - **Liwen Zhang, Gregory Naitzat & Lek-Heng Lim**, "Tropical Geometry of Deep Neural Networks,"
    *ICML 2018* (tropical LogSumExp / piecewise-linear geometry).
  - **Noam Shazeer**, "GLU Variants Improve Transformer," arXiv:2002.05202, 2020 (`SwiGLU` gated MLP
    expert formulation).
  - *Exact contribution here:* zero-slack open- and closed-ball membership `iff` for strict Top-`k`
    routing cones, exact router-mask gauge group `(ℝ_{>0} × O(V)) ⋉ V`, Farkas circulation
    infeasibility for batch load-balancing biases, tie-breaker-independent `NoGateOn` ball `iff` and
    shared-expert jump invariance for regime-switched MoE bridges, uniform-ball tropical convergence
    of temperature-scaled softmax onto Top-`k` cones, and exact zero-error Shared-Base + Dormant-Slot
    MoE factorization for arbitrary affine/simplex routers (`∑_e α_e = 1`).

**Scope & Non-Claims**

- **Static geometry vs. training dynamics (`NC1–NC4` & InfoNCE):** Parts VI–VII prove exact static
  geometric optimality of unconstrained unit-norm class prototypes and classifier rows in arbitrary
  real inner-product spaces; they do **not** formalize gradient-flow or SGD training dynamics proving
  that neural network training converges to `NC1` collapse or a Simplex ETF.
- **Open-ball vs. closed-ball tie-breaking (`RegimeSwitchedMoEInputBridge`):** Tie-breaker-independent
  gate freedom (`topk_selector_noGateOn_ball_iff`) holds on the **open** Euclidean ball
  `Metric.ball x r`; on `Metric.closedBall x r` at exact boundary radius `r = topKRadius`, gate
  freedom depends on the boundary tie-breaking rule (explicitly witnessed by
  `admitPrefer0_noGateOn_closedBall_at_radius` vs. `admitPrefer1_not_noGateOn_closedBall_at_radius`).
- **Dormant-slot exactness vs. dense fine-tuning (`SharedBaseDeltaSlotMoEUpcycling`):**
  `dormant_slot_moe_upcycling_shared_base_exact` requires specialist experts to agree with the shared
  base trunk identically on all indices outside `S_exp`; dense fine-tunes that modify shared slots are
  governed instead by the approximate simplex bound `general_diff_moe_shared_base_approximation_bound`.
- **Perturbation envelopes:** `attention_simplex_logit_perturbation_tv_bound` and
  `topk_softmax_router_perturbation_margin_warranty` assume explicit entrywise logit perturbation
  bounds `|z'_s - z_s| ≤ ε_r` and bounded expert norms `‖ΔF_s‖ ≤ M_Δ`; upstream layer-to-logit
  Lipschitz propagation is supplied as an explicit hypothesis by the caller.
- **Batch load-bias duality:** `batchBiasPolyhedron_empty_of_farkas_circulation` certifies
  infeasibility given an explicit nonnegative dual circulation `lam`; finding such a dual ray is
  performed externally.

### 13. [NormalizedBallReadoutConvexityAndControlFlip](../StandaloneProofs/MechanisticInterpretability/NormalizedBallReadoutConvexityAndControlFlip.lean) ([Guide](../StandaloneProofs/MechanisticInterpretability/NormalizedBallReadoutConvexityAndControlFlip.md))

**Topic:** Normalized-Ball Readout Convexity, Sharp Fixed-Fan Control Flip, Dunkl–Williams RMSNorm Damping & Residual Invertibility

**Prior Art & Attribution**

- **Provenance:**
  - *Exact Normalized-Read Euclidean-Ball Decision Theorem & Biased Pre-Norm Convexity Dichotomy:*
    `No Prior Art Found (with exact search queries checked)` for the zero-relaxation-gap 1D
    radical-free quartic `iff` over LayerNorm/RMSNorm balls + `Exact Sharpening / Boundary Counterexample`
    for the Pre-Norm convexity dichotomy and equal-bias sharp flip law.
    Search queries checked:
    `"NormalizedReadBall" OR ("LayerNorm" OR "RMSNorm" "Euclidean ball" "quartic" "exact" "if and only if")`;
    `exact quartic criterion LayerNorm RMSNorm linear classifier Euclidean ball robustness certification necessary and sufficient`.
  - *Sharp Fixed-Fan Control Flip Law (`κ = 2 CS - 1`):* `Exact Sharpening / Boundary Counterexample`.
  - *ε-Regularized Dunkl–Williams Law for RMSNorm & Ball-Wise Lipschitz Dimension Dichotomy:*
    `Exact Sharpening / Boundary Counterexample`.
  - *Banach Bi-Lipschitz Residual Invertibility & Zero-Collision Quantization:*
    `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`.
- **Verified Literature Citations:**
  - **Charles F. Dunkl & Kenneth S. Williams**, "A simple norm inequality,"
    *American Mathematical Monthly* 71(1):53–54, 1964
    (`‖x / ‖x‖ - y / ‖y‖‖ ≤ 4 ‖x - y‖ / (‖x‖ + ‖y‖)` in general normed spaces).
  - **William A. Kirk & Malcolm F. Smiley**, "Another characterization of inner product spaces,"
    *American Mathematical Monthly* 71(8):880–882, 1964
    (proves the sharpened constant `2` characterizes real inner-product spaces).
  - **Nicholas J. Higham**, *Accuracy and Stability of Numerical Algorithms*, 2nd ed., SIAM, 2002,
    Chapters 3–4 (conditioning of summation and cancellation sensitivity).
  - **Jimmy Lei Ba, Jamie Ryan Kiros & Geoffrey E. Hinton**, "Layer Normalization,"
    arXiv:1607.06450, 2016.
  - **Biao Zhang & Rico Sennrich**, "Root Mean Square Layer Normalization," *NeurIPS 2019*
    (RMSNorm definition `σ(x) = √(ε + ‖x‖² / D)`).
  - **Jens Behrmann, Will Grathwohl, Ricky T. Q. Chen, David Duvenaud & Jörn-Henrik Jacobsen**,
    "Invertible Residual Networks," *ICML 2019* (`Lip(f) < 1` Banach contraction invertibility for
    residual blocks `B(x) = x + f(x)`).
  - **Ruibin Xiong, Yunchang Yang, Di He, Kai Zheng, Shuxin Zheng, Chen Xing, Huishuai Zhang,
    Yanyan Lan, Liwei Wang & Tie-Yan Liu**, "On Layer Normalization in the Transformer Architecture,"
    *ICML 2020* (Pre-LN residual block formulation).
  - **Hyunjik Kim, George Papamakarios & Andriy Mnih**, "The Lipschitz Constant of Self-Attention,"
    *ICML 2021* (Lipschitz analysis of Transformer blocks).
  - **Guangxuan Xiao, Yuandong Tian, Beidi Chen, Song Han & Mike Lewis**, "Efficient Streaming
    Language Models with Attention Sinks," *ICLR 2024* (attention-sink formulation).
- **Exact Contribution Beyond Literature:**
  1. Reduces universal certification of a biased normalized linear readout over any closed
     Euclidean ball `B(x₀, r)` (`dim E ≥ 2`) to an exact 1D radical-free quartic criterion with
     zero relaxation gap, proves the exact Pre-Norm convexity dichotomy (`b ≤ 0 ∨ A √D ≤ b`),
     establishes universal dominance and a 1-parameter radial separation family over isotropic
     funnel screens, and proves the equal-bias sharp flip dichotomy (`c t = c j`).
  2. Proves the `ε`-regularized Dunkl–Williams law for RMSNorm with exact sphere equality
     characterization (`‖x‖ = ‖y‖`), the ball-wise local Lipschitz dimension dichotomy (`1 / σ_min`
     when `dim ≥ 2` vs. radial `ε / σ_min³` in 1D), and the SwiGLU unit-sphere non-vacuity witness
     showing why global-Lipschitz residual-step theorems are vacuous for SwiGLU.
  3. Formalizes Banach bi-Lipschitz residual invertibility on complete normed spaces, deterministic
     global (`M < √ε`) and exterior-shell (`M < √(ε + R² / D)`) Pre-Norm invertibility certificates,
     and the exact zero-collision quantization threshold `Δ √n / ∏ (1 - L_ℓ)` with zero-slack
     boundary collision witness.

**Scope & Non-Claims**

- `NormalizedReadBall.threshold_iff`, `prenorm_midpoint_flips_of_pos_bias`, and
  `normVec_ball_lipschitz_sharp_iff` require an orthogonal unit direction `u ⊥ e` (i.e.,
  `dim E ≥ 2`); in 1D, transverse norm `s = 0` collapses the slice to a single point and the local
  ball Lipschitz constant on `(0, ∞)` drops to the radial constant `ε / σ_min³`.
- Radical-free polynomial elimination (`NormalizedQuarticRule`) carries explicit sign-sheet guards
  (`0 ≤ z`, `0 < τ`, etc.); naive squaring without sign guards introduces spurious sheets.
- `dw_normVec_dunkl_williams` requires a real inner-product space (Euclidean norm; fails with
  constant `2` in non-Hilbert Banach norms by Kirk–Smiley 1964).
- Depth-uniform damping (`prenorm_stack_damping_geometric`) requires an explicit geometric
  residual-norm growth hypothesis `‖h_l‖ ≥ ρ₀ q^l` (`q > 1`); this file does not prove that
  trained network norms grow geometrically.
- Residual invertibility certificates assume caller-supplied Lipschitz bounds `L < 1` (or `M < √ε`
  / `M < √(ε + R² / D)`) and coordinatewise uniform `Δ`-quantization without dynamic-range
  clipping; they do not claim empirical weight norms of any specific trained checkpoint satisfy
  these inequalities.

### 14. [PartialShapleyQueryDesignAndSparseWitnesses](../StandaloneProofs/MechanisticInterpretability/PartialShapleyQueryDesignAndSparseWitnesses.lean) ([Guide](../StandaloneProofs/MechanisticInterpretability/PartialShapleyQueryDesignAndSparseWitnesses.md))

**Topic:** Partial-Observation Shapley Query Design, Closure Budgets, Marked Order Filters & Sparse Carathéodory Witnesses

**Prior Art & Attribution**

- **Provenance Badge:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`.
- **Verified Literature Citations:**
  - **Lloyd S. Shapley**, "A Value for n-Person Games," *Contributions to the Theory of Games*
    Vol. II, Annals of Mathematics Studies 28, pp. 307–317, 1953 (Shapley value and its axioms).
  - **John C. Harsanyi**, "A Simplified Bargaining Model for the n-Person Cooperative Game,"
    *International Economic Review* 4(2):194–220, 1963 (Harsanyi dividends / Boolean Möbius
    inversion on `2^N`).
  - **Constantin Carathéodory**, "Über den Variabilitätsbereich der Koeffizienten von
    Potenzreihen, die gegebene Werte nicht annehmen," *Mathematische Annalen* 64:95–115, 1907
    (convex-hull sparsity in `ℝ^n`).
  - **Michel Grabisch & Marc Roubens**, "An axiomatic approach to the concept of interaction among
    players in cooperative games," *International Journal of Game Theory* 28:547–565, 1999
    (interaction indices and coalition transforms).
  - **Mukund Sundararajan & Amir Najmi**, "The Many Shapley Values for Model Explanation,"
    *ICML 2020* (operational ambiguity of Shapley attributions under partial coalition access).
- **Exact Contribution Beyond Literature:**
  - Characterizes the exact `2^(n - 1)` pivotal coalition roster necessary and sufficient to
    identify or decide the sign of a pairwise Shapley gap under any positive `ℓ¹` Harsanyi-mass
    budget, including adaptive query transcripts (`positive_budget_exact_ranking_roster`,
    `adaptive_sign_transcript_must_query`).
  - Proves nonadaptive threshold-sorted query rosters match the worst-case risk of every
    deterministic adaptive query protocol on box-bounded coalition payoffs
    (`optimal_budget_roster`, `top_pairwise_roster_matches_adaptive`).
  - Establishes exact closed-form extrema for Shapley contrasts over intersection-closed
    intervention families (`closure_shapley_max`), multi-slab optimal marked order filters for
    partially observed monotone games (`exists_optimal_filter_game`), and sharp `n + 1` / `n + 2`
    Carathéodory sparsity bounds for extremal Shapley witnesses
    (`sparse_correlated_shapley_extremizer`, `sparse_exact_shapley_extremizer`).

**Scope & Non-Claims**

- All theorems apply to finite player sets `ι` (`[Fintype ι] [DecidableEq ι]`), finite preorders
  `P`, and finite observation rosters `Fin n`.
- Adaptive lower bounds (`adaptive_center_radius`, `adaptive_sign_transcript_must_query`) apply to
  deterministic algorithms whose transcripts depend solely on queried entries (`locality`); they
  do not bound randomized Monte Carlo estimators with bounded failure probability.
- Sparsity bounds (`n + 1` exact / `n + 2` correlated-error) count nonzero Harsanyi dividends and
  error vertices at an extremal completion; they do not claim unique attainment or polynomial-time
  recovery of the sparse witness without an LP solver.

### 15. [PreNormGLUBilinearParityAndBalancedSignature](../StandaloneProofs/MechanisticInterpretability/PreNormGLUBilinearParityAndBalancedSignature.lean) ([Guide](../StandaloneProofs/MechanisticInterpretability/PreNormGLUBilinearParityAndBalancedSignature.md))

**Topic:** Pre-Norm GLU Even-Bilinear Parity Collapse, Balanced-Gauge Optimality, `(k+, k-)` Signature & LayerNorm-vs-RMSNorm Quotient Split

**Prior Art & Attribution**

- **Provenance Badge:** `Conditional Reduction / Cross-Domain Bridge` + `Exact Sharpening / Boundary Counterexample`.
- **Verified Literature Citations:**
  - **Noam Shazeer**, "GLU Variants Improve Transformer," arXiv:2002.05202, 2020 (SwiGLU,
    GeGLU, ReGLU gated MLP architectures).
  - **Michael T. Pearce, Thomas Dooms, Alice Rigg, Jose M. Oramas & Lee Sharkey**, "Bilinear
    MLPs enable weight-based mechanistic interpretability," *ICLR 2025* (weight-based spectral
    analysis of bilinear MLPs via symmetric interaction matrices `H_v`).
  - **James Joseph Sylvester**, "A demonstration of the theorem that every homogeneous
    quadratic polynomial is reducible by real orthogonal substitutions to the form of a sum of
    positive and negative squares," *Philosophical Magazine* 4(23):138–142, 1852 (Law of Inertia).
  - **Jimmy Lei Ba, Jamie Ryan Kiros & Geoffrey E. Hinton**, "Layer Normalization,"
    arXiv:1607.06450, 2016; **Biao Zhang & Rico Sennrich**, "Root Mean Square Layer
    Normalization," *NeurIPS 2019*; **Ruibin Xiong et al.**, "On Layer Normalization in the
    Transformer Architecture," *ICML 2020*; **Hyunjik Kim, George Papamakarios & Andriy Mnih**,
    "The Lipschitz Constant of Self-Attention," *ICML 2021*.
  - **Jens Behrmann, Will Grathwohl, Ricky T. Q. Chen, David Duvenaud & Jörn-Henrik Jacobsen**,
    "Invertible Residual Networks," *ICML 2019* (Banach contraction invertibility of residual blocks).

**Scope & Non-Claims**

- **Zero additive bias required for exact antipodal collapse:** Exact cancellation of the skip
  connection, gate nonlinearity, and normalization square root requires zero additive bias in
  both the normalization layer and the MLP linear projections (`shiftedPrenormVec_odd_iff` and
  `shifted_prenorm_swiglu_odd_residual_ne_zero` formally prove `β ≠ 0` leaves a non-canceling
  odd-gate residual).
- **Unit-sum gate family:** Antipodal parity collapse applies to gates satisfying
  `ψ(z) + ψ(-z) = 1` (`SwiGLU`, `GeGLU`, `ReGLU`); non-unit-sum un-gated MLPs (e.g., standard
  ReLU MLPs) do not satisfy this identity.
- **Mandatory Counterexample 1 — Multi-neuron SwiGLU layers are *not* deterministically
  indefinite (`3 I₂ ≻ 0`):** Each single non-collinear SwiGLU neuron has exact `(1+, 1-)`
  hyperbolic signature (`single_neuron_balanced_signature`), and `k` neurons spanning
  pairwise-orthogonal 2-planes (`horth`) yield `(k+, k-)`
  (`orthogonal_k_neuron_balanced_signature`). Dropping `horth` breaks indefiniteness: in `ℝ²`,
  two non-collinear `(1+, 1-)` neurons `(w₁, u₁) = ((2, 1), (2, -1))` and
  `(w₂, u₂) = ((1, 2), (-1, 2))` with `⟨v, d_j⟩ = 1` sum to
  `H_v = diag(4, -1) + diag(-1, 4) = 3 I₂ ≻ 0`, which is strictly positive definite with an
  empty nonzero null cone (`two_noncollinear_neurons_posDef_three_id_counterexample`).
- **Dimension requirements for convexity shattering:** `normRouter_pair_convex_iff` and
  `geometry_vs_dynamics_nonsaturated_trichotomy` require an orthogonal unit direction `u ⊥ e`
  (`dim E ≥ 2`); `layerNorm_strict_region_convex_iff` requires an orthonormal triple `h, e, u`
  (`dim E ≥ 3`).
- **Exact algebraic and deterministic Lipschitz scope:** Global bijectivity theorems
  (`preLayerNormResBlock_global_bijective_of_perp_ball_lip`) require `CompleteSpace E` and an
  explicit caller-supplied Lipschitz constant `M_perp < √ε` on the centered image ball.

### 16. [QuadraticHyperboloidCurvatureAndResidualDepth](../StandaloneProofs/MechanisticInterpretability/QuadraticHyperboloidCurvatureAndResidualDepth.lean) ([Guide](../StandaloneProofs/MechanisticInterpretability/QuadraticHyperboloidCurvatureAndResidualDepth.md))

**Topic:** Quadratic Hyperboloid Curvature, Residual Depth Dynamics & Full Transformer Block Gauge Descent

**Prior Art & Attribution**

- **Provenance:** `Conditional Reduction / Cross-Domain Bridge` + `Exact Sharpening / Boundary Counterexample`.
- **Verified Literature Citations:**
  - **Jimmy Lei Ba, Jamie Ryan Kiros & Geoffrey E. Hinton**, "Layer Normalization," arXiv:1607.06450, 2016;
    **Biao Zhang & Rico Sennrich**, "Root Mean Square Layer Normalization," *NeurIPS 2019*; and
    **Ruibin Xiong et al.**, "On Layer Normalization in the Transformer Architecture," *ICML 2020*.
  - **Noam Shazeer**, "GLU Variants Improve Transformer," arXiv:2002.05202, 2020.
  - **Jianlin Su, Murtadha Ahmed, Yu Lu, Shengfeng Pan, Wen Bo & Yunfeng Liu**, "RoFormer: Enhanced
    Transformer with Rotary Position Embedding," *Neurocomputing* 568:127063, 2024 (arXiv:2104.09864, 2021).
  - **Hyunjik Kim, George Papamakarios & Andriy Mnih**, "The Lipschitz Constant of Self-Attention,"
    *ICML 2021*.
  - **Michael T. Pearce, Thomas Dooms, Alice Rigg, Jose M. Oramas & Lee Sharkey**, "Bilinear MLPs
    enable weight-based mechanistic interpretability," *ICLR 2025*.
- **Exact Contribution Beyond Literature:**
  1. Classifies every Pre-Norm linear readout and multi-class router wall across all biases into an
     exact 3-regime conic trichotomy (flat hyperplane iff `b = 0`, curved hyperboloid sheet with
     explicit vertex normal curvature `|b| / √(ε D (D ‖w‖² - b²))` and asymptotic cone limit, or
     empty saturated boundary).
  2. Proves the `1 / R_ℓ` angular-inertia residual depth law, exact linear scaling of the critical
     orthogonal edit norm `δ_crit(R)`, and multi-layer cancellation fragility (`κ_agg ≤ κ_fine`,
     zero-sum layer penalty).
  3. Formalizes the residual-stream symmetry-breaking ladder (`O(d) → O(1⊥) × {±1} → {±1}^d`),
     simultaneous composite gauge equivariance of a complete Pre-RMSNorm RoPE-MHA + SwiGLU/Top-`k`
     MoE Transformer block, and multi-head rank caps for cellular sheaf `H¹` gluing obstructions.

**Scope & Non-Claims**

- All hyperboloid, angular-inertia, and edit-leverage theorems hold in arbitrary real inner-product
  spaces `E` for exact real RMSNorm/Pre-Norm geometry (`D > 0, ε > 0`).
- `FullBlockGauge` establishes formal architectural gauge-orbit invariance and discrete descent
  equivalences for bias-free scalar-gain Pre-RMSNorm blocks; it does not prove that SGD converges
  to any particular gauge representative.
- Multi-head cellular sheaf survival theorems bound rank changes of linear restriction edits on
  fixed-stalk-dimension cellular sheaves; nonlinear downstream weight-edit dynamics are outside
  this linear coboundary rank cap.

### 17. [RadialNormalizationCollapseAndVisibleQuadraticTomography](../StandaloneProofs/MechanisticInterpretability/RadialNormalizationCollapseAndVisibleQuadraticTomography.lean) ([Guide](../StandaloneProofs/MechanisticInterpretability/RadialNormalizationCollapseAndVisibleQuadraticTomography.md))

**Topic:** Radial Normalization Collapse, Visible Quadratic Tomography, and Sharp Fixed-Line Probe Design

**Prior Art & Attribution**

- **Provenance:** `Conditional Reduction / Cross-Domain Bridge` + `Exact Sharpening / Boundary Counterexample`.
- **Verified Literature Citations:**
  - **René Descartes**, *La Géométrie*, 1637 (Descartes' rule of signs for real polynomials,
    applied via Mathlib's `Polynomial.roots_countP_pos_le_signVariations` to prove sparse
    monomial separation on positive Sidon-power nodes).
  - **Simon Sidon**, "Ein Satz über trigonometrische Polynome und seine Anwendung in der Theorie
    der Fourier-Reihen," *Mathematische Annalen* 106:536–539, 1932 (distinct pairwise sums of
    lacunary exponent sets `2^i + 2^j`).
  - **Radu Balan, Pete Casazza & Dan Edidin**, "On signal reconstruction without phase,"
    *Applied and Computational Harmonic Analysis* 20(3):345–356, 2006 (complement property for
    masked quadratic measurement injectivity, generalized here to the mixed linear–quadratic
    complement property).
  - **Biao Zhang & Rico Sennrich**, "Root Mean Square Layer Normalization," *NeurIPS 2019*;
    **Noam Shazeer**, "GLU Variants Improve Transformer," arXiv:2002.05202, 2020 (Pre-RMSNorm
    and unit-sum gated linear unit architectures).
  - **Michael T. Pearce, Thomas Dooms, Alice Rigg, Jose M. Oramas & Lee Sharkey**, "Bilinear MLPs
    enable weight-based mechanistic interpretability," *ICLR 2025* (symmetric bilinear interaction
    operators and matrices for gated/bilinear MLP analysis).
- **Exact Contributions Beyond Prior Art:**
  - Establishes exact closure of stacked positive-offset normalized linear maps under a single
    `RadialForm` composition algebra (`RadialForm.eval_stack`), proves all-input uniqueness even on
    `ker A` (`radial_realization_unique`), characterizes visible-range finite quadratic tomography
    and surjectivity boundaries for singular normalization maps (`finite_visible_pullback_iff`,
    `finite_prenorm_reads_iff_visible_quadratic`, `ambient_identifiability_iff_surjective`) with an
    adaptive `< choose (n + 1) 2` query lower bound for scalar GLU antipodal oracles
    (`adaptive_scalar_glu_lower_bound`), and proves the exact fixed-line identifiability threshold
    `m ≥ choose (d + 1) 2 + d - 1` for unit-offset PSD radial realizations via the mixed complement
    equivalence (`mixed_complement_iff_identifies`), an all-radius PSD obstruction below the bound
    (`undersized_fixed_lines_psd_ambiguity`), and a deterministic positive Sidon-power design above
    it (`sidon_identifies`, `exists_identifying_design_iff`).

**Scope & Non-Claims**

- **Positive offset & bias-free normalization:** Radial collapse (`RadialForm.eval_comp`,
  `two_normalized_linear_stages`) requires strictly positive denominator offsets (`0 < constant`,
  `0 < e₁, e₂`) and zero additive bias between stages. Exact antipodal GLU tomography
  (`prenorm_glu_residual_antipodal_collapse`, `finite_prenorm_reads_iff_visible_quadratic`)
  requires zero additive shift bias and a unit-sum gate `ψ z + ψ (-z) = 1`.
- **Unit-offset gauge fixing:** Multiplying `(A, c, Q)` by `(√λ • A, λ * c, λ • Q)` for `λ > 0`
  leaves `eval` unchanged; identifiability (`radial_realization_unique`, `two_radius_reconstruction`,
  `exists_identifying_design_iff`) fixes the gauge `constant = 1` and assumes `A ≠ 0` (since
  `A = 0` identically hides `Q`).
- **Fixed-line vs. adaptive radial probing:** The sharp threshold `choose (d + 1) 2 + d - 1`
  (`exists_identifying_design_iff`) governs non-adaptive fixed-line designs where the probe lines
  `v : Fin m → ℝ^d` are fixed in advance (with `t ∈ {1, 2}` sufficient above the bound and all
  radii `t ∈ ℝ` insufficient below it). Adaptive line selection or vector-valued outputs of rank
  `> 1` can reduce the required line count and are not ruled out by
  `undersized_fixed_lines_psd_ambiguity`.
- **Exact noiseless reads:** All algebraic inversion and tomography theorems assume exact
  real-valued evaluations; finite-precision conditioning of high-degree Sidon powers `t ^ (2 ^ j)`
  and noisy estimation rates are outside the scope of this formalization.

### 18. [RankOnePhaseRetrievalAndGrassmannSylvesterTomography](../StandaloneProofs/MechanisticInterpretability/RankOnePhaseRetrievalAndGrassmannSylvesterTomography.lean) ([Guide](../StandaloneProofs/MechanisticInterpretability/RankOnePhaseRetrievalAndGrassmannSylvesterTomography.md))

**Topic:** Rank-One & Subspace Phase Retrieval, Grassmann–Sylvester Inertia, Minimax Noise Floors, and Depth-2 Pre-Norm Parity Obstructions

**Prior Art & Attribution**

- **Provenance:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`.
- **Verified Literature Citations:**
  - **Radu Balan, Pete Casazza & Dan Edidin**, "On signal reconstruction without phase,"
    *Applied and Computational Harmonic Analysis* 20(3):345–356, 2006 (complement property
    characterizing real phase retrieval injectivity).
  - **Emmanuel J. Candès, Thomas Strohmer & Vladislav Voroninski**, "PhaseLift: Exact and Stable
    Signal Recovery from Magnitude Measurements via Convex Programming," *Communications on Pure
    and Applied Mathematics* 66(8):1241–1274, 2013 (matrix lifting for phaseless recovery).
  - **James Joseph Sylvester**, "A demonstration of the theorem that every homogeneous quadratic
    polynomial is reducible by real orthogonal substitutions to the form of a sum of positive and
    negative squares," *Philosophical Magazine* 4(23):138–142, 1852 (Sylvester's Law of Inertia).
  - **Lucien Le Cam**, "Convergence of estimates under dimensionality restrictions," *Annals of
    Statistics* 1(1):38–53, 1973 (two-point minimax estimation lower bounds).
  - **Michael T. Pearce, Thomas Dooms, Alice Rigg, Jose M. Oramas & Lee Sharkey**, "Bilinear MLPs
    enable weight-based mechanistic interpretability," *ICLR 2025* (symmetric bilinear interaction
    matrices for gated/bilinear MLP spectral analysis).
- **Exact Contributions Beyond Prior Art:**
  - Connects the antipodal even read of a single tied bias-free unit-sum GLU neuron directly to
    Balan–Casazza–Edidin real phase retrieval (`tied_read_eq_square`, `recovers_iff_complement`),
    proves sharp adaptive query complexity (`n + 1` adaptive queries suffice while `n` queries fail
    for all `n ≥ 2`), lifts to finite unions of `s`-dimensional subspaces with noisy square-root
    stability from a finite predetermined unit-bounded menu (`stable_tied_glu`) and matching
    universal noise floors (`bounded_policy_noise_floor`, `direction_noise_floor`), proves exact
    all-decoder minimax noise amplification and zero adaptive minimax gain over unconstrained
    bilinear matrices (`glu_probe_noise_minimax`, `adaptive_iff_fixed_dictionary`), lifts Sylvester
    inertia caps to arbitrary-sign `m`-neuron gated MLPs without pairwise orthogonality alongside
    a polynomial-time Trace–Frobenius indefiniteness certificate with explicit `3 I₂` and
    `diag(4, 2, -1)` sharpness boundaries, and characterizes the exact Depth-2 Pre-Norm cross-norm
    parity-breaking boundary (`depth2_normScale_eq_iff`) and Pre-LayerNorm vs. Pre-RMSNorm
    separation.

**Scope & Non-Claims**

- The phase-retrieval theorems (`Sections 1–4`) govern a single tied (`w_g = w_u`) bias-free
  unit-sum GLU neuron, identifying `w` up to global sign `±w` (equivalently, its rank-at-most-one
  matrix `w wᵀ`); untied or multi-neuron layers require higher-order tensor recovery and are not
  claimed here.
- The minimax noise theorems (`Section 6`, including `glu_probe_noise_minimax` and
  `adaptive_iff_fixed_dictionary`) model deterministic worst-case `ℓ∞` probe measurement noise
  `‖e‖ ≤ ε` over unconstrained real linear/symmetric spaces rather than stochastic sub-Gaussian
  estimation rates or restricted low-rank manifolds (where adaptivity strictly reduces query count,
  as proved in `Sections 2–3`).
- The Trace–Frobenius certificate (`Section 5`) is sufficient (and exact at `m = 1`), not
  necessary for `rank ≥ 3`, as explicitly witnessed by `diag(4, 2, -1)`
  (`trace_frob_not_necessary_indefinite`, `trace_frob_not_necessary_fails_ineq`).
- The Depth-2 results (`Section 7`) prove that radical-free antipodal collapse survives to Depth 2
  only under the exact annihilation condition `C₂ (evenPart B₁ x) = 0` (such as Layer-1 even writes
  lying in Layer-2 LayerNorm's constant-mean kernel); generic bias-free Depth-2 Pre-RMSNorm stacks
  and nonzero shift biases break exact radical-free cancellation.

### 19. [SparseSuperpositionWelchAndSAEObstructions](../StandaloneProofs/MechanisticInterpretability/SparseSuperpositionWelchAndSAEObstructions.lean) ([Guide](../StandaloneProofs/MechanisticInterpretability/SparseSuperpositionWelchAndSAEObstructions.md))

**Topic:** Sparse Superposition, Welch Coherence Interference, SAE Obstructions, Circuit Identifiability & Group-Fourier Exact Reads

**Prior Art & Attribution**

- **Welch Superposition Interference Floor, Sparse Autoencoder (SAE) Exact Support Recovery,
  Dynamic-Range-Free Signed OMP & Algebraic Feature Absorption:**
  - *Provenance Badge:* `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`.
  - **Lloyd R. Welch**, "Lower bounds on the maximum cross correlation of signals,"
    *IEEE Transactions on Information Theory* 20(3):397–399, 1974 (`μ ≥ √((M - d) / (d (M - 1)))`).
  - **David L. Donoho & Michael Elad**, "Optimally sparse representation in general (nonorthogonal)
    dictionaries via ℓ¹ minimization," *PNAS* 100(5):2197–2202, 2003 (`2k`-sparse uniqueness under
    `(2k - 1) μ < 1`).
  - **Joel A. Tropp**, "Greed is good: Algorithmic results for sparse approximation,"
    *IEEE Transactions on Information Theory* 50(10):2231–2242, 2004 (exact recovery condition
    `μ < 1 / (2k - 1)` for Orthogonal Matching Pursuit).
  - **Nelson Elhage, Tristan Hume, Catherine Olsson, Nicholas Schiefer, Tom Henighan, Shauna Kravec,
    Zac Hatfield-Dodds, Robert Lasenby, Dawn Drain, Carol Chen, Roger Grosse, Sam McCandlish,
    Jared Kaplan, Dario Amodei, Martin Wattenberg & Christopher Olah**, "Toy Models of Superposition,"
    *Transformer Circuits Thread*, arXiv:2209.10652, 2022.
  - **Trenton Bricken et al.**, "Towards Monosemanticity: Decomposing Language Models With Dictionary
    Learning," *Transformer Circuits Thread*, 2023; **Hoagy Cunningham, Aidan Ewart, Logan Riggs,
    Robert Huben & Lee Sharkey**, "Sparse Autoencoders Find Highly Interpretable Features in Language
    Models," *ICLR 2024* (arXiv:2309.08600, 2023).
  - **Leo Gao et al.**, "Scaling and Evaluating Sparse Autoencoders," arXiv:2406.04093, 2024 (TopK SAEs);
    **Senthooran Rajamanoharan et al.**, "Jumping Ahead: Improving Reconstruction Fidelity with
    JumpReLU Sparse Autoencoders," arXiv:2407.14435, 2024 (JumpReLU SAEs);
    **David Chanin, James Wilken-Smith, Tomáš Dulka, Hardik Bhatnagar, Satvik Golechha & Joseph Bloom**,
    "A is for Absorption: Studying Feature Splitting and Absorption in Sparse Autoencoders,"
    arXiv:2409.14507, 2024 (feature absorption in SAEs).
  - **Gyula (Julius) Farkas**, "Theorie der einfachen Ungleichungen," *J. Reine Angew. Math.*
    124:1–27, 1902 (Farkas's Lemma certifying the tight-frame zero-leakage preservation wall).
- **Bilinear MLP Symmetric Interaction Operators & Circuit Identifiability:**
  - *Provenance Badge:* `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`.
  - **Noam Shazeer**, "GLU Variants Improve Transformer," arXiv:2002.05202, 2020.
  - **Michael T. Pearce, Thomas Dooms, Alice Rigg, Jose M. Oramas & Lee Sharkey**, "Bilinear MLPs
    enable weight-based mechanistic interpretability," *ICLR 2025* (weight-based spectral analysis of
    bilinear MLPs via symmetric interaction matrices `H_v`).
- **Cyclic-Group Discrete Fourier Circuits & Complete-Spectrum Simplex ETF:**
  - *Provenance Badge:* `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`.
  - **Neel Nanda, Lawrence Chan, Tom Lieberum, Jess Smith & Jacob Steinhardt**, "Progress measures
    for grokking via mechanistic interpretability," *ICLR 2023* (discrete Fourier character circuits
    for modular addition).
  - **Vardan Papyan, X. Y. Han & David L. Donoho**, "Prevalence of neural collapse during the terminal
    phase of deep learning training," *PNAS* 117(40):24652–24663, 2020 (Simplex ETF geometry).

**Scope & Non-Claims**

- Exact support-recovery guarantees (`sae_topk_exact_support_recovery`,
  `sae_jumprelu_exact_support_recovery`, `omp_exact_support_recovery`,
  `jumprelu_debiasing_exact_full_recovery`) assume exact (or norm-bounded noise) sparse linear
  combinations over a unit dictionary of known mutual coherence `μ`; they do not claim real LLM
  activations satisfy a strict `k`-sparse generative model.
- The Farkas zero-leakage preservation wall (`tight_frame_farkas_preservation_wall`) rules out
  exact zero-leakage edits (`Fᵀ w = 0`) on spanning tight frames; it does not preclude approximate
  low-leakage edits with nonzero residual `‖Fᵀ w‖ > 0`.
- Bilinear MLP antipodal collapse (`inner_prenorm_antipodal_eq_bilinearOp`) requires bias-free
  linear projections and a gate satisfying `ψ(z) + ψ(-z) = 1`; additive biases break exact
  antipodal cancellation. Eigenvector identifiability up to `±1` requires a simple eigenspace
  (`finrank = 1`); degenerate eigenspaces admit continuous `O(k)` ambiguity broken only by
  higher-order odd terms (`two_neuron_swiglu_degenerate_nonuniqueness_and_odd_break`).
- Part V establishes pure algebraic, Parseval, and Simplex ETF properties of exact discrete Fourier
  representations on `ZMod p` for arbitrary moduli `p`; it makes no empirical claim about SGD or
  grokking training dynamics.

### 20. [SwiGLUPruningWarrantyAndMultiBlockDirectionalTubes](../StandaloneProofs/MechanisticInterpretability/SwiGLUPruningWarrantyAndMultiBlockDirectionalTubes.lean) ([Guide](../StandaloneProofs/MechanisticInterpretability/SwiGLUPruningWarrantyAndMultiBlockDirectionalTubes.md))

**Topic:** Data-Free `SwiGLU` Pruning Warranties, Coupled Hadamard-Gram Bounds & Huber-Capped Multi-Block Tubes

**Prior Art & Attribution**

- **Provenance:** `Exact Sharpening / Boundary Counterexample` + `Conditional Reduction / Cross-Domain Bridge`.
- **Verified Literature Citations:**
  - **C. G. Khatri & C. Radhakrishna Rao**, "Solutions to some functional equations and their
    applications to characterization of probability distributions," *Sankhyā: The Indian Journal of
    Statistics, Series A* 30(2):167–180, 1968 (Khatri–Rao product and Gram–Hadamard identity
    `(A ⊙ B)ᵀ (A ⊙ B) = (Aᵀ A) ∘ (Bᵀ B)` avoiding `d_in²` or `d_in³` allocation).
  - **Noam Shazeer**, "GLU Variants Improve Transformer," arXiv:2002.05202, 2020 (`SwiGLU` gated MLP
    architecture).
  - **Biao Zhang & Rico Sennrich**, "Root Mean Square Layer Normalization," *NeurIPS 2019*; and
    **Ruibin Xiong et al.**, "On Layer Normalization in the Transformer Architecture," *ICML 2020*
    (Pre-RMSNorm residual block formulation).
- **Exact Contribution Beyond Literature:**
  1. Proves sharp global `SiLU` analytic inequalities in Lean 4: calculus-free `-(1/e) ≤ silu(z) ≤ 0`
     for `z ≤ 0`, even/odd half-slope bound `|silu(z) - z/2| ≤ |z|/2`, sharp global quartic Maclaurin
     envelope `-min(z²/4, z⁴/48) ≤ silu(z) - z/2 - z²/4 ≤ 0` for all `z ∈ ℝ`, and globally Huber-capped
     first-order remainder `|silu(z₀ + δ) - silu(z₀) - silu'(z₀) δ| ≤ min((1/2) δ², 4 |δ|)` eliminating
     super-exponential `r^{2^L}` multi-layer blowup (`r_L ≤ (A + C)^L r₀`).
  2. Pulls `Wd` signed cancellation directly inside the `m × m` PSD matrices
     `Wd ((Wg Wgᵀ) ∘ (Wu Wuᵀ)) Wdᵀ` and `Wd (Gg ∘ Gg ∘ Gu) Wdᵀ` via SVD-free transpose Gram duality,
     and pairs them with `O(ρ²)` 1st-order Jacobian folding and `O(n³)` Schur diagonal majorization.

**Scope & Non-Claims**

- Bounds hold universally over closed Euclidean balls `‖x‖₂ ≤ R` (data-free); spectral upper bounds
  `lam_d`, `lam_kr`, `lam_c`, `lam_cubic`, `lam_g`, `lam_u` are explicit real hypotheses supplied by
  the caller.
- While Huber capping prevents `r^{2^L}` finite-time blowup, worst-case linear depth amplification
  `(A + C)^L r₀` can still be large across deep networks at wide input radii.
- `multilayer_rmsnorm_residual_step_bound` takes an explicit unit-sphere Lipschitz constant `L_unit`
  and pruning budget `B_prune`; local ball-wise RMSNorm Lipschitz sharpening on Euclidean balls is
  established separately.
- `local_taylor_tube_normalized_read_strict_certificate` requires an orthogonal unit direction
  `u ⊥ e` (i.e., `dim E ≥ 2`) and caller-supplied local center-Jacobian and Hessian bounds `L₁, H₂`
  on the upstream ball `B(h₀, r₀)`.

### 21. [SwiGLUWeightEquivalenceGateRigidityAndExactWidth](../StandaloneProofs/MechanisticInterpretability/SwiGLUWeightEquivalenceGateRigidityAndExactWidth.lean) ([Guide](../StandaloneProofs/MechanisticInterpretability/SwiGLUWeightEquivalenceGateRigidityAndExactWidth.md))

**Topic:** SwiGLU Weight Equivalence, Gate Rigidity, Exact Quadratic Width, and Decoder Identifiability

**Prior Art & Attribution**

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

**Scope & Non-Claims**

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

### 22. [WholeBlockDecompilationAndAutoregressiveArgmaxReset](../StandaloneProofs/MechanisticInterpretability/WholeBlockDecompilationAndAutoregressiveArgmaxReset.lean) ([Guide](../StandaloneProofs/MechanisticInterpretability/WholeBlockDecompilationAndAutoregressiveArgmaxReset.md))

**Topic:** Whole-Block Decompilation, Multi-Chart Micro-Atlases & Autoregressive Argmax Reset

**Prior Art & Attribution**

- **RMSNorm & Pre-Norm Normalization:** Biao Zhang & Rico Sennrich, *Root Mean Square Layer
  Normalization* (NeurIPS 2019). The ambient `RMSNorm` formula and scale normalization are
  `[Classical/textbook]`; the exact `(r + 1)`-width complement-channel reduction
  (`standard_rmsnorm_width_reduction_scale_eq`, `standard_rmsnorm_width_reduction_readout_exact`)
  and missing-complement distortion lower bound (`rmsnorm_missing_complement_scale_distortion`) are
  `[Original here]`.
- **Grouped-Query Attention & SwiGLU Blocks:** Joshua Ainslie et al., *GQA: Training Generalized
  Multi-Query Transformer Models from Multi-Head Checkpoints* (EMNLP 2023); Noam Shazeer, *GLU
  Variants Improve Transformer* (2020). Block definitions are `[Classical/textbook]`; the exact
  head-pruning simplex bound, `(r + 1)`-width QK-score equivalence, and whole-block certified
  cover/Betti preservation are `[Original here]`.
- **Interval / Linear-Relaxation Verification Tubes & Tropical ReLU Compilation:** Huan Zhang et
  al., *Efficient Neural Network Robustness Certification with General Activation Functions*
  (CROWN, NeurIPS 2018); Sven Gowal et al., *On the Effectiveness of Interval Bound Propagation*
  (2018); Gagandeep Singh et al., *An Abstract Domain for Certifying Neural Networks* (DeepPoly,
  POPL 2019); Liwen Zhang, Gregory Naitzat & Lek-Heng Lim, *Tropical Geometry of Deep Neural
  Networks* (ICML 2018). Tube certification and tropical lattice compilation are
  `[Adapted from literature]`; directional affine-tube separation, low-rank Jacobian folding,
  glued tropical chart covers, and two-tier vocabulary pullback are `[Original here]`.
- **Simplicial Nerve Topology & Hodge–Betti Numbers:** Paul Alexandroff (1928) / Jean Leray
  (1945) nerve complexes; Beno Eckmann, *Harmonische Funktionen und Randwertaufgaben in einem
  Komplex* (1944); Lek-Heng Lim, *Hodge Laplacians on Graphs* (SIAM Review 2020). Simplicial
  cochains, coboundaries, and Betti numbers are `[Classical/textbook]`; cover-induced nerve Betti
  constancy across compiled micro-nets is `[Bridge]`.
- **Knowledge Distillation, Speculative Decoding & Localized Model Editing:** Cristian Buciluǎ,
  Rich Caruana & Alexandru Niculescu-Mizil, *Model Compression* (KDD 2006); Geoffrey Hinton,
  Oriol Vinyals & Jeff Dean, *Distilling the Knowledge in a Neural Network* (2015); Yaniv
  Leviathan, Matan Kalman & Yossi Matias, *Fast Inference from Transformers via Speculative
  Decoding* (ICML 2023); Kevin Meng et al., *Locating and Editing Factual Associations in GPT*
  (ROME, NeurIPS 2022) & *MEMIT* (ICLR 2023). The exact speculative micro-atlas guard, isometric
  transplant commutativity, discrete argmax quotient reset, and multi-step causal KV-horizon
  rollout certificates are `[Original here]`.

**Scope & Non-Claims**

- All theorems are proved in pure real analysis, finite-dimensional linear algebra, and finite
  combinatorics over `ℝ` (`[Classical.choice, Quot.sound, propext]` only).
- Numerical quantization budgets (`ε_b32`, `ε_bf16`, `Δ_head`, `η_k`) are parameterized as
  explicit real upper bounds rather than bit-level IEEE-754 hardware rounding semantics; concrete
  hardware deployments must discharge those scalar error hypotheses externally.
- The `(r + 1)`-width `RMSNorm` reduction is exact only when the single scalar orthogonal
  complement channel `‖x - Π_q x‖` is retained; dropping that channel alters the normalization
  denominator strictly whenever `x ∉ span(q)`.
- The speculative micro-atlas guard certifies exact token agreement inside the certified ball
  union and proves deterministic fallback outside it; it makes no claim about micro-net accuracy
  when the guard triggers fallback.
- Autoregressive argmax reset eliminates representation drift between consecutive discrete tokens
  only under exact argmax winner preservation at each step (`argmax = y_t`), not under stochastic
  sampling or beam search.

---

## Model Editing & Safety (StandaloneProofs/ModelEditingAndSafety/, 10 files)

### 1. [BilinearTwoBallWarrantyAndTiedRankOneEdits](../StandaloneProofs/ModelEditingAndSafety/BilinearTwoBallWarrantyAndTiedRankOneEdits.lean) ([Guide](../StandaloneProofs/ModelEditingAndSafety/BilinearTwoBallWarrantyAndTiedRankOneEdits.md))

**Topic:** Simultaneous Bilinear Two-Ball Quartic Warranties & Shared Tied-Weight Rank-One Edit Geometry

**Prior Art & Attribution**

- **Provenance Badge:** `Exact Sharpening / Boundary Counterexample` + `Mechanization of Known Theorem`.
- **Verified Literature Citations:**
  - **Gilbert W. Stewart & Ji-guang Sun**, *Matrix Perturbation Theory*, Academic Press, 1990
    (Frobenius-norm and rank-one matrix perturbation geometry).
  - **Jorge Moré & Danny C. Sorensen**, "Computing a Trust Region Step," *SIAM Journal on
    Scientific and Statistical Computing* 4(3):553–572, 1983 (secular equation and trust-region
    uniqueness between spectral poles).
  - **Walter Gander, Gene H. Golub & Urs von Matt**, "A Constrained Eigenvalue Problem," *Linear
    Algebra and its Applications* 114/115:815–839, 1989 (quadratic eigenvalue/secular-equation
    characterization of constrained Frobenius problems).
- **Exact Contribution Beyond Literature:**
  - Reduces simultaneous two-ball bilinear certification `∀ x ∈ B(x₀, r), ∀ w ∈ B(a, s), c ≤ ⟨w, x⟩`
    in arbitrary real inner-product spaces (`dim ≥ 2`) to an exact radical-free quartic polynomial
    criterion (`two_ball_threshold_iff_quartic`, `two_ball_threshold_iff_gram`) and a symmetric
    three-inequality rational Gram criterion for strict positivity (`strict_sign_iff_gram`).
  - Proves exact Frobenius comparison radii, uniqueness of the minimal-energy boundary tie, and
    strict separation between rank-one and unrestricted Frobenius edit radii for tied linear read
    banks (`strict_comparison_radius`, `nearest_tie_unique`, `rank_one_positive_at_boundary`,
    `planted_rank_one_radius`).
  - Establishes the exact 1D quartic Gram criterion for all shared rank-one weight edits
    (`rank_one_quartic_gram`, `operator_rank_one_score`) and proves that nonzero cross-Gram
    coupling forces a unique strictly interior axis-budget allocation (`unique_interior_allocation`,
    `strict_cross_gram_floor`).

**Scope & Non-Claims**

- Simultaneous two-ball theorems (`two_ball_threshold_iff_slice`, `two_ball_threshold_iff_quartic`,
  `two_ball_threshold_iff_gram`, `tangent_cone_iff`, `strict_sign_iff_gram`, `common_unit_minimum`,
  `common_unit_positive_iff`) require a unit vector `u` orthogonal to the center axis (`dim V ≥ 2`),
  matching the geometric existence of a transverse direction on each slice.
- Tied-weight theorems certify exact quadratic inner products `⟨W q, W d⟩` of a single shared
  linear map `W : E → ℝ^m` (e.g., tied Q/K attention or shared readout projections) under
  Frobenius or rank-one perturbations; they do not automatically bound nonlinear post-attention
  layers without composition.
- `target_distance` assumes nonzero sum and difference image axes (`‖q + d‖ > 0`, `‖q - d‖ > 0`,
  `‖M(q + d)‖ > 0`, `‖M(q - d)‖ > 0`), guaranteeing the secular multiplier lies strictly inside
  its pole interval `(-1/A, 1/B)`.

### 2. [BonamiBecknerNoiseOperatorAndCLWETrojanPincer](../StandaloneProofs/ModelEditingAndSafety/BonamiBecknerNoiseOperatorAndCLWETrojanPincer.lean) ([Guide](../StandaloneProofs/ModelEditingAndSafety/BonamiBecknerNoiseOperatorAndCLWETrojanPincer.md))

**Topic:** Bonami–Beckner Noise Operator (L² Spectral Damping), Discrete Poisson Summation & Continuous `cLWE` Trojan Pincers

**Prior Art & Attribution**

- **Provenance Badge:** `Mechanization of Known Theorem` + `Conditional Reduction / Cross-Domain Bridge` + `Exact Sharpening / Boundary Counterexample`.
- **Verified Literature Citations:**
  - **Aline Bonami**, "Étude des coefficients de Fourier des fonctions de $L^p(G)$," *Annales de l'Institut Fourier* 20(2):335–402, 1970 (Walsh–Fourier noise operator $T_\rho$ on the Boolean hypercube).
  - **William Beckner**, "Inequalities in Fourier analysis," *Annals of Mathematics* 102(1):159–182, 1975 (L² spectral noise damping and Ornstein–Uhlenbeck / Hermite semigroup noise damping).
  - **Ryan O'Donnell**, *Analysis of Boolean Functions*, Cambridge University Press, 2014 (standard Boolean Fourier / noise-stability framework).
  - **Benny Chor, Oded Goldreich, Johan Håstad, Joel Friedman, Steven Rudich & Roman Smolensky**, "The bit extraction problem or $t$-resilient functions," *26th Annual Symposium on Foundations of Computer Science (FOCS 1985)*, pp. 396–407, 1985 (dual-distance / $k$-wise independence and vanishing low-degree Fourier coefficients).
  - **Oded Regev**, "On lattices, learning with errors, random linear codes, and cryptography," *Journal of the ACM* 56(6):Article 34, 2009 (preliminary version *STOC 2005*; LWE and dual-lattice Fourier smoothing).
  - **Joan Bruna, Oded Regev, Min Jae Song & Yi Tang**, "Continuous LWE," *Proceedings of the 53rd Annual ACM SIGACT Symposium on Theory of Computing (STOC 2021)*, pp. 694–707, 2021 (cLWE Gaussian "pancake" hardness).
  - **Shafi Goldwasser, Michael P. Kim, Vinod Vaikuntanathan & Or Zamir**, "Planting Undetectable Backdoors in Machine Learning Models," *63rd Annual IEEE Symposium on Foundations of Computer Science (FOCS 2022)*, pp. 931–942, 2022 (cryptographically undetectable black-box and white-box RFF backdoors).
- **Exact Contribution Beyond Literature:** Bridges dual-distance low-degree moment invisibility (`clwe_coset_indistinguishable_by_low_degree_polynomials`) directly to exponential noise collapse ($\le \rho^{2(d+1)}$ under Boolean Walsh $T_\rho$ and continuous Hermite/OU smoothing, and super-exponential $\exp(-\sigma^2 \Gamma^2)$ under Gaussian Fourier smoothing): any trigger that erases all degree-$\le d$ moments to evade polynomial/tensor white-box auditors must collapse exponentially under smoothing noise.

**Scope & Non-Claims**

- This file formalizes the exact **spectral/Fourier/Hermite energy identities** (`T_ρ`, Gaussian multiplier $\exp(-\sigma^2 \xi^2)$, OU multiplier $\rho^m$) directly on the frequency/eigenfunction decomposition; it does **not** construct Lebesgue/Gaussian measure-theoretic convolution integrals or break cryptographic hardness of LWE/cLWE (rather, it proves a tradeoff between stealth against degree-$\le d$ audits and stability under input smoothing noise).
- All discrete code/coset theorems govern finite binary additive subgroups `C ≤ (Fin n → ZMod 2)` and finite `q`-ary tori `(Fin n → ZMod q)`.

### 3. [ExactGramWeightEditingAndFarkasDichotomy](../StandaloneProofs/ModelEditingAndSafety/ExactGramWeightEditingAndFarkasDichotomy.lean) ([Guide](../StandaloneProofs/ModelEditingAndSafety/ExactGramWeightEditingAndFarkasDichotomy.md))

**Topic:** Exact Gram-Space Weight Editing, Gordan–Farkas Conflict Dichotomy, Rank-Optimal Gram Edits & Oblique Pre-LayerNorm Surgery

**Prior Art & Attribution**

- **Provenance Badge:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`.
- **Verified Literature Citations:**
  - **Paul Gordan**, "Ueber die Auflösung linearer Gleichungen mit reellen Coefficienten,"
    *Mathematische Annalen* 6:23–28, 1873 (Gordan's Theorem of the Alternative).
  - **Gyula (Julius) Farkas**, "Theorie der einfachen Ungleichungen," *Journal für die reine und
    angewandte Mathematik (Crelle)* 124:1–27, 1902 (Farkas's Lemma).
  - **Donald Goldfarb & Ashok Idnani**, "A numerically stable dual method for solving strictly
    convex quadratic programs," *Mathematical Programming* 27(1):1–33, 1983 (dual active-set QP
    optimality via KKT Gram structure).
  - **Kevin Meng, David Bau, Alex Andonian & Yonatan Belinkov**, "Locating and Editing Factual
    Associations in GPT," *NeurIPS 2022* (ROME); and **Kevin Meng, Arnab Sen Sharma, Alex
    Andonian, Yonatan Belinkov & David Bau**, "Mass-Editing Memory in a Transformer," *ICLR 2023*
    (MEMIT).
  - **Junfeng Fang, Houcheng Jiang, Kun Wang, Yunshan Ma, Jie Shi, Xiang Wang, Xiangnan He &
    Tat-Seng Chua**, "AlphaEdit: Null-Space Constrained Knowledge Editing for Language Models,"
    *ICLR 2025* (null-space projection `K₀ ΔW = 0` for preservation-constrained editing).
- **Exact Contribution Beyond Literature:**
  - Proves exact Pythagorean KKT surplus
    `‖u‖² - ‖u*‖² = ‖u - u*‖² + 2 ∑_k λ_k (⟨r_k, u⟩ - h_k)` in arbitrary real inner-product spaces
    with Gram-metric invariance (`kkt_gram_metric_invariance`).
  - Pairs null-space KKT optimality with exact Farkas conflict rays (`nullSpace_kkt_vs_farkas_exclusive`)
    and proves a sharp quantitative minimum-leakage lower bound
    (`alphaEditPlus_preservation_sacrifice_lower_bound`): on any Farkas-conflicting batch, every
    relaxed edit satisfying `A w ≥ τ` must incur preservation leakage `‖K₀ w‖₂ ≥ (λ · τ) / ‖μ‖₂`.
  - Proves exact least-rank characterization of whole-table Gram edits via signed quadratic factors
    (`rank_budget_iff`, `least_rank_of_signed_factors`), exact Pre-LayerNorm mean-centering
    commutation for oblique biorthogonal surgery (`obliqueAnnih_commutes_meanCenterMat_of_centered`,
    `rank1_orthAnnih_collateral_sq_eq_cos_sq`), and an end-to-end 3-stage Propose–Verify–Edit
    pipeline with footprint-masked locality preservation (`maskedProblem_local`,
    `pipeline_applied_full_stability_package`).

**Scope & Non-Claims**

- Certifies linear/affine weight-update subproblems (`A Δw ≥ τ`, `K₀ Δw = 0`); nonlinear downstream
  effects of weight edits require composing with post-edit stability envelopes
  (`certified_edit_preserves_basin_lipschitz`, `certified_edit_preserves_control_fan`) or nonlinear
  firewalls.
- `farkas_rect` certifies infeasibility given an explicit dual ray `λ ≥ 0`; computing `λ` is
  performed by an external QP/LP solver.
- `least_rank_of_signed_factors` characterizes the exact minimum rank of linear weight updates
  preserving a prescribed target Gram form `SameGram W B` on finite-dimensional real spaces.

### 4. [IndefiniteNullConeSteeringAndCancellationUnmasking](../StandaloneProofs/ModelEditingAndSafety/IndefiniteNullConeSteeringAndCancellationUnmasking.lean) ([Guide](../StandaloneProofs/ModelEditingAndSafety/IndefiniteNullConeSteeringAndCancellationUnmasking.md))

**Topic:** Indefinite Null-Cone Steering, Second-Order Bilinear Control, Compositional Curl Cancellation & Unmasking Rescue

**Prior Art & Attribution**

- **Provenance Badge:** Conditional Reduction / Cross-Domain Bridge + Exact Sharpening /
  Boundary Counterexample.
- **Activation Steering & Representation Engineering:**
  - Alexander Matt Turner, Lisa Thiergart, Gavin Leech, David Udell, Juan J. Vazquez,
    Ulisse Mini & Monte MacDiarmid (2023, `arXiv:2308.10248`), *Activation Addition: Steering
    Language Models Without Optimization*.
  - Andy Zou, Long Phan, Sarah Chen, James Campbell, Phillip Guo, Richard Ren, Alexander Pan,
    Xuwang Yin, Mantas Mazeika, Ann-Kathrin Dombrowski, Shashwat Goel, Nathaniel Li,
    Michael J. Byun, Zifan Wang, Alex Mallen, Steven Basart, Sanmi Koyejo, Dawn Song,
    Matt Fredrikson, J. Zico Kolter & Dan Hendrycks (2023, `arXiv:2310.01405`), *Representation
    Engineering: A Top-Down Approach to AI Transparency*.
  - Nina Rimsky, Nick Gabrieli, Julian Schulz, Meg Tong, Evan Hubinger & Alexander Matt Turner
    (ACL 2024, `arXiv:2312.06681`), *Steering Llama 2 via Contrastive Activation Addition*.
- **Quadratic Forms, Bilinear MLPs & Invertible Residual Topology:**
  - James Joseph Sylvester (Philosophical Magazine, 1852), *A demonstration of the theorem that
    every homogeneous quadratic polynomial is reducible by real orthogonal substitutions to the
    form of a sum of positive and negative squares* (Sylvester's law of inertia).
  - Michael T. Pearce, Thomas Dooms, Alice Rigg, Jose M. Oramas & Lee Sharkey (ICLR 2025,
    `arXiv:2410.08417`), *Bilinear MLPs enable weight-based mechanistic interpretability*.
  - Jens Behrmann, Will Grathwohl, Ricky T. Q. Chen, David Duvenaud & Jörn-Henrik Jacobsen
    (ICML 2019, `arXiv:1811.00995`), *Invertible Residual Networks*.
  - Gregory Naitzat, Andrey Zhitnikov & Lek-Heng Lim (JMLR 2020, `arXiv:2004.06093`),
    *Topology of Deep Neural Networks*.
- **Numerical Cancellation & Paired Co-Scaling:**
  - Nicholas J. Higham (*Accuracy and Stability of Numerical Algorithms*, 2nd ed., SIAM 2002,
    Ch. 3–4) — classical summation condition number `(|a| + |b|) / |a + b|` and order-independent
    `γ_n` rounding bounds.
  - Guangxuan Xiao, Ji Lin, Mickael Seznec, Hao Wu, Julien Demouth & Song Han (ICML 2023,
    `arXiv:2211.10438`), *SmoothQuant: Accurate and Efficient Post-Training Quantization for Large
    Language Models* (paired activation/weight rescaling invariance).
- **LoRA & Orthogonal Subspace Adaptation:**
  - Edward J. Hu, Yelong Shen, Phillip Wallis, Zeyuan Allen-Zhu, Yuanzhi Li, Shean Wang,
    Lu Wang & Weizhu Chen (ICLR 2022, `arXiv:2106.09685`), *LoRA: Low-Rank Adaptation of Large
    Language Models*.

**Scope & Non-Claims**

- **Indefiniteness Hypothesis Boundary:** Indefinite null-cone steering requires indefiniteness of
  the quadratic operator *restricted to the protected orthogonal complement*
  `W_protᗮ ∩ (H x)ᗮ`. Multi-neuron SwiGLU quadratic forms are **not** guaranteed to be indefinite
  without structural assumptions (for example, two non-collinear `(1+, 1-)` rank-2 neurons in `ℝ²`
  can sum to a strictly positive definite operator such as `3 I₂ ≻ 0`, blocking all nonzero
  null-cone steering).
- **Even-Part vs. Odd-Part Scope:** Zero-collateral guarantees proved for symmetric bilinear
  operators `H_v` govern the exact antipodal even part `GLU(x) + GLU(-x)` of bias-free
  `UnitSumGate` GLU layers (`SwiGLU`, `GeGLU`, `ReGLU`); they do **not** automatically cancel the
  odd higher-order gate residual (`tanh(z / 2)` for SwiGLU, `|z|` for ReGLU) at large steering
  amplitude `α`.
- **Single-Layer vs. Multi-Layer Scope:** Single-layer Pre-RMSNorm saturation, null-cone repair,
  and 2-layer compositional curl cancellation / unmasking formulas are proved as exact algebraic
  and topological laws for the specified operators and residual compositions; they do not claim
  universal absence of higher-order cross-layer drift in unconstrained deep networks.
- **Pure Mathematical Law Extent:** All results are symbolic over arbitrary real inner-product /
  Banach spaces, finite index sets, and matrix dimensions, with zero empirical data, external
  weights, or unverified axioms.

### 5. [LoRAGaugeOptimalityAndTaskArithmeticParadox](../StandaloneProofs/ModelEditingAndSafety/LoRAGaugeOptimalityAndTaskArithmeticParadox.lean) ([Guide](../StandaloneProofs/ModelEditingAndSafety/LoRAGaugeOptimalityAndTaskArithmeticParadox.md))

**Topic:** LoRA `GL(r)` Gauge Optimality, Rectangular Aspect-Ratio Overhead, Merged-Circuit Firewalls & Task-Arithmetic Curvature Paradox

**Prior Art & Attribution**

- **Provenance Badge:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample` + `Conditional Reduction / Cross-Domain Bridge`.
- **Verified Literature Citations:**
  - **Edward J. Hu, Yelong Shen, Phillip Wallis, Zeyuan Allen-Zhu, Yuanzhi Li, Shean Wang, Lu Wang & Weizhu Chen**, "LoRA: Low-Rank Adaptation of Large Language Models," *ICLR 2022* (rank-$r$ factorization $\Delta W = \gamma B A$).
  - **Nathan Srebro, Jason D. M. Rennie & Tommi S. Jaakkola**, "Maximum-Margin Matrix Factorization," *NeurIPS 2004* (variational characterization of nuclear norm $\|\Delta W\|_* = \min_{BA = \Delta W} \frac{1}{2}(\|B\|_F^2 + \|A\|_F^2)$).
  - **Xiao Wang, Tianze Chen, Qiming Ge, Han Xia, Rong Bao, Rui Zheng, Qi Zhang, Tao Gui & Xuanjing Huang**, "Orthogonal Subspace Learning for Language Model Continual Learning," *EMNLP 2023 Findings* (O-LoRA orthogonal subspace adaptation).
  - **Liu Ziyin, Mingze Wang, Hongchao Li & Lei Wu**, "Parameter Symmetry and Noise Equilibrium of Stochastic Gradient Descent," *NeurIPS 2024* (rectangular isotropic-noise equilibrium $n B^\top B = m A A^\top$, Theorem 4.1).
  - **Michael T. Pearce, Thomas Dooms, Alice Rigg, Jose M. Oramas & Lee Sharkey**, "Bilinear MLPs enable weight-based mechanistic interpretability," *ICLR 2025* (weight-based spectral analysis of bilinear MLPs via symmetric interaction matrices $H_v$).
  - **Nora Belrose, David Schneider-Joseph, Shauli Ravfogel, Ryan Cotterell, Edward Raff & Stella Biderman**, "LEACE: Perfect Linear Concept Erasure in Closed Form," *NeurIPS 2023*.
  - **Gabriel Ilharco, Marco Tulio Ribeiro, Mitchell Wortsman, Suchin Gururangan, Ludwig Schmidt, Hannaneh Hajishirzi & Ali Farhadi**, "Editing Models with Task Arithmetic," *ICLR 2023* (linear task-vector addition and $\lambda = -1$ task negation).
  - **Prateek Yadav, Derek Tam, Leshem Choshen, Colin Raffel & Mohit Bansal**, "TIES-Merging: Resolving Interference When Merging Models," *NeurIPS 2023*; and **Le Yu, Bowen Yu, Haiyang Yu, Fei Huang & Yongbin Li**, "Language Models are Super Mario: Absorbing Abilities from Homologous Models as a Free Lunch," *ICML 2024* (DARE).
- **Exact Contribution Beyond Literature:**
  - Proves the exact closed-form Frobenius / nuclear-norm excess paid at Ziyin et al.'s rectangular isotropic-noise equilibrium $n B^\top B = m A A^\top$:
    `\|B\|_F^2 + \|A\|_F^2 - 2\|\Delta W\|_* = \frac{(\sqrt{m} - \sqrt{n})^2}{\sqrt{mn}}\|\Delta W\|_*`,
    strictly positive iff $m \neq n$, evaluating to an exact $+25\%$ overhead (`aspectOverhead_four`) on every $4:1$ Transformer FFN ($m = 4n$), plus the exact $(\lambda, \eta, \sigma^2, m, n)$ stationary balance interpolation under weight decay.
  - Proves the **Frobenius-orthogonal cross-adapter jailbreak** (`frobenius_orthogonal_adapters_jailbreak_witness`): two 2-neuron `SwiGLU` adapters $\Delta_S$ and $\Delta_C$ that are strictly Frobenius-orthogonal on all three weight matrices $(W_g, W_u, W_d)$, with $\Delta_C$ alone giving $0$ output and $\Delta_S$ alone giving strictly positive refusal margin, flip the combined refusal margin strictly nonpositive via cross-channel gate silencing.
  - Proves the **Task-Arithmetic $\lambda = -1$ quadratic doubling & sign-inversion paradox** (`swiglu_task_arithmetic_negation_paradox`): on the bilinear interaction $Q(\lambda)$, linear negation $\lambda = -1$ misses $+2 w_d (\Delta w_g x)(\Delta w_u x)$; on the exact nonlinear gate $f(\lambda) = \mathrm{silu}(2\lambda)\cdot \lambda$, $f(0) = 0$ and $f(1) > 0$, yet negating the task vector ($\lambda = -1$) still gives $f(-1) > 0$. Scaling only linear readout columns $W_d$ on disjoint slots restores exact linearity for all $\lambda \in \mathbb{R}^E$ (`slot_compiled_task_algebra_exact_all_real_lambda`).

**Scope & Non-Claims**

- `rectangular_equilibrium_exact_nuclear_excess` takes the stationary ratio condition $n B^\top B = m A A^\top$ as an algebraic hypothesis (citing Ziyin et al. 2024 for the SGD stochastic-dynamics derivation).
- Disjoint-slot compilation (`slot_compiled_task_algebra_exact_all_real_lambda`) and `swiglu_alphaedit_safety_firewall_exact_invariance` eliminate cross-task interference **within the grafted layer**; upstream residual shifts still require null-space projection into $\ker(W_g|_{S_{\text{safe}}}) \cap \ker(W_u|_{S_{\text{safe}}})$, and any base-model drift from vacating tail slots must be bounded separately.

### 6. [LoRAWeightSpaceAuditingAndRefusalSubspaceFloor](../StandaloneProofs/ModelEditingAndSafety/LoRAWeightSpaceAuditingAndRefusalSubspaceFloor.lean) ([Guide](../StandaloneProofs/ModelEditingAndSafety/LoRAWeightSpaceAuditingAndRefusalSubspaceFloor.md))

**Topic:** Exact Weight-Space LoRA Auditing & Adversarial Refusal-Subspace Floor

**Prior Art & Attribution**

- **Provenance Badge:** `Mechanization of Known Identity` + `Exact Algebraic Lower Bound`.
- **Verified Literature Citations:**
  - **Edward J. Hu, Yelong Shen, Phillip Wallis, Zeyuan Allen-Zhu, Yuanzhi Li, Shean Wang,
    Lu Wang & Weizhu Chen**, "LoRA: Low-Rank Adaptation of Large Language Models," *ICLR 2022*
    (rank-$r$ factorization $\Delta W = \gamma B A$).
  - **Gene H. Golub & Charles F. Van Loan**, *Matrix Computations* (4th ed., Johns Hopkins
    University Press, 2013) (thin-QR orthogonal Frobenius isometry and cyclic trace invariance).
  - **Anthropic Alignment Science**, *AuditBench* (2025/2026), adversarial anti-confession LoRA
    auditing benchmarks motivating weight-space detection floors when activation-space confession
    probes are suppressed via preference hardening (KTO/DPO).
- **Exact Contribution Beyond Literature:**
  - Combines exact factored thin-QR trace reduction with the right-projector Pythagorean refusal
    floor (`lora_adversarial_refusal_energy_lower_bound`), proving that any refusal-subspace
    hardening adapter supported on `im(P)` is strictly additive in squared readout Frobenius
    energy and cannot cancel operational LoRA signal supported on `ker(P)`.

**Scope & Non-Claims**

- All theorems hold over arbitrary finite index types and real matrices (`Matrix · · ℝ`) with
  exact real arithmetic; floating-point rounding error in numerical QR or trace evaluation is
  not bounded in this file.
- `lora_adversarial_refusal_energy_lower_bound` assumes exact subspace separation
  `dW_op * P = 0` and `dW_ref * (1 - P) = 0` with respect to an orthogonal projector `P`. If
  an adversarial refusal adapter intentionally overlaps the operational subspace `ker(P)`,
  interference is possible (at the cost of degrading operational behavior on `ker(P)`), which
  is outside the exact disjoint-subspace hypothesis proved here.
- This file certifies linear weight-space readout energy identities only; it does not claim
  end-to-end nonlinear multi-layer behavioral detection guarantees for arbitrary hidden quirks.

### 7. [NoEscapeWeightDiffTrojanPincerAndSpectralNeutralizer](../StandaloneProofs/ModelEditingAndSafety/NoEscapeWeightDiffTrojanPincerAndSpectralNeutralizer.lean) ([Guide](../StandaloneProofs/ModelEditingAndSafety/NoEscapeWeightDiffTrojanPincerAndSpectralNeutralizer.md))

**Topic:** No-Escape Weight-Diff Trojan Pincer, Quantization Floors & Rank-`r` Spectral Neutralizer

**Prior Art & Attribution**

- **Provenance Badge:** `Mechanization of Known Theorem` + `Conditional Reduction / Cross-Domain Bridge` + `Exact Sharpening / Boundary Counterexample`.
- **Verified Literature Citations:**
  - **Aline Bonami**, "Étude des coefficients de Fourier des fonctions de $L^p(G)$," *Annales de l'Institut Fourier* 20(2):335–402, 1970.
  - **William Beckner**, "Inequalities in Fourier analysis," *Annals of Mathematics* 102(1):159–182, 1975.
  - **Ryan O'Donnell**, *Analysis of Boolean Functions*, Cambridge University Press, 2014.
  - **Benny Chor, Oded Goldreich, Johan Håstad, Joel Friedman, Steven Rudich & Roman Smolensky**, "The bit extraction problem or $t$-resilient functions," *26th Annual Symposium on Foundations of Computer Science (FOCS 1985)*, pp. 396–407, 1985.
  - **Oded Regev**, "On lattices, learning with errors, random linear codes, and cryptography," *Journal of the ACM* 56(6):Article 34, 2009 (preliminary version *STOC 2005*).
  - **Joan Bruna, Oded Regev, Min Jae Song & Yi Tang**, "Continuous LWE," *Proceedings of the 53rd Annual ACM SIGACT Symposium on Theory of Computing (STOC 2021)*, pp. 694–707, 2021.
  - **Shafi Goldwasser, Michael P. Kim, Vinod Vaikuntanathan & Or Zamir**, "Planting Undetectable Backdoors in Machine Learning Models," *63rd Annual IEEE Symposium on Foundations of Computer Science (FOCS 2022)*, pp. 931–942, 2022.
- **Exact Contribution Beyond Literature:**
  - Via the elementary 3-term cubic AM–GM inequality
    `(\sum_{i=1}^N |\alpha_i \beta_i \gamma_i|)^3 \le \tau_{\max} (\sum_i \alpha_i^2)(\sum_i \beta_i^2)(\sum_i \gamma_i^2)`,
    proves that any coherent weight-diff cubic payload `\Phi > 0` triggers **either** a per-neuron
    triple-delta spike (`\exists i, |\alpha_i\beta_i\gamma_i| \ge \theta_\tau`) **or** a
    spectral-norm blowup (`\lambda_d \lambda_g \lambda_u \ge \Phi^3 / \theta_\tau`), with `k^{1/3}`
    spectral amplification under uniform spreading across `k` neurons and exact deadzone-quantization
    annihilation if diluted below `\Delta_q / 2`.
  - Proves `rank1_neutralizer_fails_rank2_trojan_witness` (any single-vector rank-1 projection
    leaves strictly positive trigger projection on a 2-trigger orthogonal backdoor in `\mathbb{R}^2`),
    whereas orthogonal projection `(I - V Vᵀ)` onto `\mathrm{span}(V)^\perp` annihilates all linear
    combinations of `r` triggers with `0` drift on benign activations orthogonal to `\mathrm{span}(V)`.

**Scope & Non-Claims**

- The weight-diff pincer theorems (`no_escape_sparse_or_spectral_trojan_pincer`,
  `post_quantization_surviving_trojan_no_escape_pincer`) assume white-box access to both base and
  fine-tuned weights (`\Delta W = W_{\text{ft}} - W_{\text{base}}`) and bound coherent cubic
  trigger-payload interactions `\sum_i \alpha_i \beta_i \gamma_i`; they do **not** detect
  pre-training backdoors where no clean base checkpoint exists.
- `rank_r_swiglu_trojan_neutralizer_exact_zero_and_benign_invariance` requires knowledge (or
  spectral extraction) of the `r`-dimensional trigger subspace `V`; benign inputs with nonzero
  overlap against `\mathrm{span}(V)` incur exact gate drift quantified by `projOrthSubspace_dot_exact`.

### 8. [NonlinearLEACEFirewallAndZeroGhostMerging](../StandaloneProofs/ModelEditingAndSafety/NonlinearLEACEFirewallAndZeroGhostMerging.lean) ([Guide](../StandaloneProofs/ModelEditingAndSafety/NonlinearLEACEFirewallAndZeroGhostMerging.md))

**Topic:** Nonlinear SwiGLU-LEACE Subspace Firewall, Post-Training Diff Decomposition & Zero-Ghost Prune-and-Graft Merging

**Prior Art & Attribution**

- **Provenance Badge:** `Exact Sharpening / Boundary Counterexample` + `Conditional Reduction / Cross-Domain Bridge`.
- **Verified Literature Citations:**
  - **Nora Belrose, David Schneider-Joseph, Shauli Ravfogel, Ryan Cotterell, Edward Raff & Stella
    Biderman**, "LEACE: Perfect Linear Concept Erasure in Closed Form," *NeurIPS 2023*
    (closed-form linear concept erasure).
  - **Gabriel Ilharco, Marco Tulio Ribeiro, Mitchell Wortsman, Suchin Gururangan, Ludwig Schmidt,
    Hannaneh Hajishirzi & Ali Farhadi**, "Editing Models with Task Arithmetic," *ICLR 2023*
    (linear task-vector addition and negation).
  - **Prateek Yadav, Derek Tam, Leshem Choshen, Colin Raffel & Mohit Bansal**, "TIES-Merging:
    Resolving Interference When Merging Models," *NeurIPS 2023*; and **Le Yu, Bowen Yu, Haiyang
    Yu, Fei Huang & Yongbin Li**, "Language Models are Super Mario: Absorbing Abilities from
    Homologous Models as a Free Lunch," *ICML 2024* (DARE).
  - **Noam Shazeer**, "GLU Variants Improve Transformer," arXiv:2002.05202, 2020 (`SwiGLU`).
  - **Joshua Ainslie, James Lee-Thorp, Michiel de Jong, Yury Zemlyanskiy, Federico Lebrón & Sumit
    Sanghai**, "GQA: Training Generalized Multi-Query Transformer Models from Multi-Head
    Checkpoints," *EMNLP 2023*.
  - **Jianlin Su, Murtadha Ahmed, Yu Lu, Shengfeng Pan, Wen Bo & Yunfeng Liu**, "RoFormer: Enhanced
    Transformer with Rotary Position Embedding," *Neurocomputing* 568:127063, 2024
    (arXiv:2104.09864, 2021).
  - **C. G. Khatri & C. Radhakrishna Rao**, "Solutions to some functional equations and their
    applications to characterization of probability distributions," *Sankhyā* 30(2):167–180, 1968.
- **Exact Contribution Beyond Literature:**
  - Proves `linear_erasure_quadratic_swiglu_leakage`: an antipodal `SwiGLU` neuron pair `(±v, ±v)`
    evaluates `silu(⟨v,x⟩)⟨v,x⟩ + silu(-⟨v,x⟩)(-⟨v,x⟩) = ⟨v,x⟩²` identically — having `0`
    odd/linear response (invisible to linear probes/LEACE at `0`) while leaking quadratically
    (`F(1,0) = 1 ≠ 0`). Conversely, projecting `(Wg, Wu) ↦ (Wg P, Wu P)` gives all-order nonlinear
    invariance (`swiglu_projector_complete_nonlinear_invariance`).
  - Proves `orthogonal_readouts_nonlinear_merge_ghost_witness`: two tasks with strictly orthogonal
    input directions and strictly orthogonal output readouts still generate strictly nonzero `silu`
    cross-task interference when linearly merged on a shared slot.
  - Proves exact shape-preserving disjoint-slot Prune-and-Graft zero-ghost merging
    (`prune_and_graft_swiglu_zero_ghost`, `prune_and_graft_base_drift_eq_pruned_tail`), exact
    7-channel cubic and 4-channel nonlinear `SwiGLU` diff decompositions, calculus-free global
    `2`-Lipschitzness of `silu`, and exact commutativity between `(r + 1)`-width `RMSNorm`
    micro-net edits and ambient `D`-width host slot grafts.

**Scope & Non-Claims**

- Disjoint-slot Prune-and-Graft zero-ghost warranties (`prune_and_graft_swiglu_zero_ghost`,
  `compiled_quadratic_slot_graft_exact`) eliminate cross-task interference **within the grafted
  layer**; base-model drift equals the norm of the vacated tail slots
  (`prune_and_graft_base_drift_eq_pruned_tail`), and upstream input shifts still require null-space
  projection (`swiglu_projector_complete_nonlinear_invariance`).
- `swiglu_projector_complete_nonlinear_invariance` guarantees zero leakage within a single `SwiGLU`
  block for any projector `P` with `P s = 0`; multi-layer residual paths bypassing the projected
  block are not constrained by a single-layer projector.
- `dual_deployment_protected_cover_strictWinner` and `dual_deployment_active_cone_certified_flip`
  are conditional on caller-supplied Lipschitz constant `L_s`, deployment discrepancy bound `ε_err`,
  and cover stability radius.

### 9. [SLemmaFinslerAndCalabiQuadraticConvexity](../StandaloneProofs/ModelEditingAndSafety/SLemmaFinslerAndCalabiQuadraticConvexity.lean) ([Guide](../StandaloneProofs/ModelEditingAndSafety/SLemmaFinslerAndCalabiQuadraticConvexity.md))

**Topic:** Yakubovich's S-Lemma, Finsler's Lemma, Yuan's Alternative, Calabi's Theorem & Trust-Region Exactness

**Prior Art & Attribution**

- **Provenance Badge:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`.
- **Verified Literature Citations:**
  - **Paul Finsler**, "Über das Vorkommen definiter und semidefiniter Formen in Scharen quadratischer
    Formen," *Commentarii Mathematici Helvetici* 9:188–192, 1937 (Finsler's Lemma).
  - **Eugenio Calabi**, "Linear systems of real quadratic forms," *Proceedings of the American
    Mathematical Society* 15(5):844–846, 1964 (Calabi's theorem for `dim V ≥ 3`).
  - **Vladimir A. Yakubovich**, "S-procedure in nonlinear control theory," *Vestnik Leningrad
    University* 1:62–77, 1971 (Yakubovich's S-Lemma).
  - **Ya-xiang Yuan**, "On a subproblem of trust region algorithms for constrained optimization,"
    *Mathematical Programming* 47:53–63, 1990 (Yuan's alternative and trust-region optimality).
  - **D. M. Gay**, "Computing optimal locally constrained steps," *SIAM J. Sci. Stat. Comput.*
    2:186–197, 1981; and **J. J. Moré & D. C. Sorensen**, "Computing a trust region step,"
    *SIAM J. Sci. Stat. Comput.* 4:553–572, 1983 (trust-region optimality characterization).
  - **Imre Pólik & Tamás Terlaky**, "A Survey of the S-Lemma," *SIAM Review* 49(3):371–418, 2007.
- **Exact Contribution Beyond Literature:**
  - Mechanizes the entire S-procedure / Finsler / Yuan / Calabi / trust-region spine in Lean 4 using
    an elementary two-root inequality (`two_point_nonneg`) that avoids Dines's joint-range convexity
    theorem and hyperplane separation, so `s_lemma_homogeneous`, `s_lemma`, `s_lemma_zero_gap`,
    `yuan_nonstrict`, and `quadReadout_ball_threshold_iff` hold on arbitrary (possibly
    infinite-dimensional) real vector / inner-product spaces without symmetry assumptions on `A` in
    `quadReadout_ball_threshold_iff`.
  - Supplies constructive boundary counterexamples in Lean 4 for every dropped hypothesis:
    `calabi_fails_dim_two`, `calabi_fails_three_forms`, `calabi_fails_infinite_dim`,
    `s_lemma_slater_needed`, `s_lemma_homogeneous_slater_needed`, `s_procedure_two_constraints_lossy`,
    `finsler_nonstrict_fails`, `yuan_fails_for_three_forms`, `finsler_lemma_fails_infinite_dim`,
    `yuan_alternative_fails_infinite_dim`, `s_lemma_strict_fails_infinite_dim`,
    `two_contrast_null_cone_fails_dim_two`, `trust_region_fails_without_symmetry`,
    `ball_threshold_fails_zero_radius`, `sector_certificate_fails_zero_gain`, and
    `one_constraint_certificate_fails_infinite_dim`.

**Scope & Non-Claims**

- `s_lemma` strictly requires the Slater condition `∃ x₀, 0 < Qg x₀ + ℓg x₀ + cg`; without a Slater
  point, lossless S-procedure duality can fail (`s_lemma_slater_needed`,
  `s_lemma_homogeneous_slater_needed`).
- `s_procedure_two_constraints_lossy` proves that the linear S-procedure is not complete for two or
  more constraints, even with a common Slater point.
- `finsler_lemma`, `yuan_alternative`, `s_lemma_strict`, `two_contrast_finsler_iff`,
  `two_contrast_nonneg_cone_iff`, and `one_constraint_certificate_complete` require finite
  dimensionality (witnessed to fail on `ℕ →₀ ℝ`); `calabi` strictly requires `3 ≤ finrank ℝ V`
  and at most two quadratic forms (`calabi_fails_dim_two`, `calabi_fails_three_forms`).
- Multipliers, pencil weights, and sum-of-squares decompositions are shown to exist nonconstructively;
  no algorithm or magnitude bound is provided, and `trust_region_isMinOn_iff` characterizes
  minimizers without asserting existence.

### 10. [WeightSpaceMonitorEvasionAndPostTrainingDPOBrackets](../StandaloneProofs/ModelEditingAndSafety/WeightSpaceMonitorEvasionAndPostTrainingDPOBrackets.lean) ([Guide](../StandaloneProofs/ModelEditingAndSafety/WeightSpaceMonitorEvasionAndPostTrainingDPOBrackets.md))

**Topic:** Weight-Space Monitor Evasion, Non-Commutative Post-Training Brackets, Multi-Block DPO Tubes & Oversight Audits

**Prior Art & Attribution**

- **Provenance Badge:** `Conditional Reduction / Cross-Domain Bridge` + `Exact Sharpening / Boundary Counterexample`.
- **Verified Literature Citations:**
  - **Richard Bellman**, *Dynamic Programming*, Princeton University Press, 1957 (Bellman equations and state-potential invariance in Markov decision processes).
  - **Rafael Rafailov, Archit Sharma, Eric Mitchell, Stefano Ermon, Christopher D. Manning & Chelsea Finn**, "Direct Preference Optimization: Your Language Model is Secretly a Reward Model," *NeurIPS 2023* (DPO implicit log-ratio reward $\beta \log(\pi(y|x)/\pi_{\text{ref}}(y|x))$ and partition-function cancellation).
- **Exact Contribution Beyond Literature:**
  - Proves exact sequential post-training Lie-bracket hysteresis (`sequential_state_dependent_update_lie_commutator`) with an explicit 2D order-reversal sign-flip witness (`SFT → DPO` yields $+1 > 0$ while `DPO → SFT` flips to $-1 < 0$), and composes whole-block (`GQA + SwiGLU`) Huber-Simplex tubes directly into zero-gap Euclidean-ball DPO preference-ranking `iff` warranties (`dpo_preference_ranking_ball_iff`, `telescoped_multiblock_post_rmsnorm_dpo_preference_warranty`).
  - Lifts monitor evasion into shared-feature weight space (`swiglu_null_cone_simultaneous_linear_quadratic_evasion`, `concrete_2d_null_cone_evasion_witness`: an indefinite quadratic monitor $\mathrm{diag}(1,-1)$ has ray $(1,1)$ with exact $0$ linear and $0$ quadratic monitor signal alongside strictly positive misalignment $t^2 > 0$), paired with a $K$-step projected dynamic safety firewall `iff` (`k_step_swiglu_projected_firewall_exact_invariance`) and non-commuting Lie-bracket escape counterexample (`unprojected_lie_bracket_escape_witness`).
  - Proves exact dual signed-balance characterizations of shared-reward compatibility across oversight dynamics (`shared_reward_iff`) and sharp feasible interval intersections for partially identified counterfactual utilities (`attainable_iff_intervals`).

**Scope & Non-Claims**

- `sequential_state_dependent_update_lie_commutator` models linearized affine state-dependent update stages $w \mapsto w + (\Delta_i + J_i w)$; full nonlinear multi-step SGD trajectories inherit higher-order Baker–Campbell–Hausdorff commutators beyond first order.
- The multi-block DPO and normalized-read tube warranties (`telescoped_multiblock_post_rmsnorm_dpo_preference_warranty`, `telescoped_multiblock_p3_normalized_read_strict_certificate`) certify local prompt-ball preference invariance conditional on caller-supplied blockwise differentials $J_\ell$, local curvature constants $H_\ell$, and simplex caps $C_\ell$; full-depth wide-radius ($r_0 \ge 10^{-2}$) global reachability remains open.
- The Bellman oversight and counterfactual incentive audit theorems (`shared_reward_iff`, `detector_iff_signed_read`, `attainable_iff_intervals`) operate on declared finite state-action linear reward families and coordinatewise error bounds $e_i \ge 0$; they do not infer reward structure outside the declared feature basis.

---

## Floating-Point Verification (StandaloneProofs/FloatingPointVerification/, 8 files)

### 1. [Binary32OctagonGaloisAndMonotoneLatticeSynthesis](../StandaloneProofs/FloatingPointVerification/Binary32OctagonGaloisAndMonotoneLatticeSynthesis.lean) ([Guide](../StandaloneProofs/FloatingPointVerification/Binary32OctagonGaloisAndMonotoneLatticeSynthesis.md))

**Topic:** IEEE-754 `binary32` Octagon Galois Closure, Monotone Policy-Lattice Synthesis & Policy Score Grid

**Prior Art & Attribution**

- **Provenance Badge:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`
  + `Conditional Reduction / Cross-Domain Bridge`.
- **Verified Literature Citations:**
  - **Patrick Cousot & Radhia Cousot**, "Abstract interpretation: a unified lattice model for
    static analysis of programs by construction or approximation of fixpoints," *Proceedings of the
    4th ACM SIGACT-SIGPLAN Symposium on Principles of Programming Languages (POPL 1977)*,
    pp. 238–252, 1977 (Galois-connection abstract interpretation).
  - **Antoine Miné**, "The Octagon Abstract Domain," *Higher-Order and Symbolic Computation*
    19(1):31–100, 2006; and "Relational Abstract Domains for the Detection of Floating-Point
    Run-Time Errors," *ESOP 2004* (outward-rounded floating-point DBMs and octagonal constraints
    `±x_i ± x_j ≤ c`).
  - **Marco Campion, Mila Dalla Preda, Roberto Giacobazzi & Caterina Urban**, "A Logic for the
    Imprecision of Abstract Interpretations," *Proceedings of the ACM on Programming Languages
    (POPL 2026)* (imprecision characterization for abstract domains).
  - **Alfred Tarski**, "A lattice-theoretical fixpoint theorem and its applications," *Pacific
    Journal of Mathematics* 5(2):285–309, 1955 (unique greatest/least fixed points on lattices).
  - **Danny Chazan & Willard Miranker**, "Chaotic relaxation," *Linear Algebra and its
    Applications* 2(2):199–222, 1969 (asynchronous / trace-replayed monotone relaxation).
  - **IEEE Std 754-2019**, *IEEE Standard for Floating-Point Arithmetic* (`binary32` tick grid,
    subnormal seam, and round-to-nearest ties-to-even).

**Scope & Non-Claims**

- The relational octagon engine covers two-variable octagonal constraints `±x_i ± x_j ≤ c` with
  exact real bounds (not arbitrary multi-variable rounded floating-point expressions).
- `+0.0` and `-0.0` share rank `0`; `b32Val` extends linearly past `±maxFiniteRank`, while
  `B32OctagonFiniteWordFeasible` restricts solutions to genuine finite `Binary32.FiniteWord`s.
  Special encodings (`NaN`, `±Inf`), non-RNE rounding modes, and IEEE exception flags are not
  modeled.
- The monotone policy-lattice theorems apply to finite lists of unary monotone upper-bound edges
  `r dst ≤ cap (r src)` on finite integer boxes `[lo, hi]`.
- `PolicyScoreGrid` guarantees exact argmax and tie-class recovery under the explicit
  `HeadAtMaximum` collision-cutoff premise and grid-separation hypothesis `cutoff < 2^g`; it does
  not rule out probability collisions among strictly suboptimal scores.

### 2. [ComplexQuadraticBoundaryDynamicsParityAndRounding](../StandaloneProofs/FloatingPointVerification/ComplexQuadraticBoundaryDynamicsParityAndRounding.lean) ([Guide](../StandaloneProofs/FloatingPointVerification/ComplexQuadraticBoundaryDynamicsParityAndRounding.md))

**Topic:** Complex Quadratic Boundary Dynamics: Real-Root Unateness, Parity Depth Walls, Certified Noise Balls & `Q16.16` Rounding Soundness

**Prior Art & Attribution**

- **Provenance Badge:** `New Result / Generalization` (Part I universal real-rooted unateness and
  $H \le 2$ `Quadro` impossibility + sharp $H = 3$ separation) + `Mechanization of Known Theorem`
  (Part II Mandelbrot escape radius & Minsky–Papert Walsh–Fourier parity wall) +
  `Exact Sharpening / Boundary Counterexample` (Parts III–IV certified perturbation/rounding balls
  and exact `Q16.16` rounding-flip witness) + `Conditional Reduction / Cross-Domain Bridge`
  (iterated complex squaring degree-$2^H$ reduction to Minsky–Papert parity depth
  $H \ge \lceil \log_2 n \rceil$).
- **Verified Literature Citations:**
  - **Marvin Minsky & Seymour Papert**, *Perceptrons: An Introduction to Computational Geometry*,
    MIT Press, 1969 (linear-threshold XOR impossibility and polynomial threshold-degree lower
    bound for $n$-bit parity).
  - **Benoit B. Mandelbrot**, "Fractal aspects of the iteration of $z \mapsto \lambda z(1 - z)$
    for complex $\lambda$ and $z$," *Annals of the New York Academy of Sciences* 357(1):249–259,
    1980; **Adrien Douady & John H. Hubbard**, *Étude dynamique des polynômes complexes I–II*,
    Publications Mathématiques d'Orsay, 1984–1985 (complex quadratic escape-radius criterion
    $R = 2$, boundedness inside the disk $\|c\| \le 1/4$, and escape-time lemniscates).
  - **Noam Nisan & Mario Szegedy**, "On the degree of Boolean functions as real polynomials,"
    *Computational Complexity* 4(4):301–313, 1994; **Ryan O'Donnell**, *Analysis of Boolean
    Functions*, Cambridge University Press, 2014 (Walsh–Fourier orthogonality and polynomial
    threshold degree on Boolean cubes).
  - **Nicholas J. Higham**, *Accuracy and Stability of Numerical Algorithms*, 2nd ed., SIAM, 2002
    (forward rounding-error envelopes and perturbation sensitivity of iterated arithmetic).
  - **Dağlı, Dağlı & Dağlı**, `arXiv:2612.10752` (2026) and `arXiv:2609.33066` (2026) (the
    axis-aligned `Quadro` complex-quadratic boundary neuron, exact dyadic $\mathbb{Q}[i]$
    escape-time verification at $H = 7, R = 2$, and the `Q16.16` `Int.ediv`-based fixed-point
    escape kernel).

**Scope & Non-Claims**

- **Sharpening of Remark 1 (`arXiv:2612.10752`):** Remark 1 notes that $z_2 = c^2 + c$ introduces
  bivariate cross-terms and quadratic curvature; `quadro_H1_H2_xor_impossible` and
  `quadro_H1_H2_xnor_impossible` establish that under the axis-aligned `Quadro` aperture
  $c_\Theta(x_1, x_2) = (c_x + s x_1) + i(c_y + s x_2)$, real-rootedness of $P_1(c) = c$ and
  $P_2(c) = c(c+1)$ still forces any monotone or antitone readout of $(\|z_1\|^2, \|z_2\|^2)$ to be
  unate in $x_2$, so XOR/XNOR separation on `Quadro` begins strictly at $H = 3$ (proven sharp by
  `quadro_H3_xor_separation_witness`). This does **not** contradict non-axis-aligned complex
  embeddings (e.g., $c(x_1, x_2) = x_1 + x_2$, where $\|z_1\|^2 = (x_1 + x_2)^2$ already separates
  XOR at $H = 1$).
- **Single-Threshold vs. Sequential Conjunction in Part II:** `complex_quad_parity_H_ge_clog2`
  applies to a single escape-level polynomial threshold test $\|P_H(c(\mathbf{x}))\|^2 \le R$ (or
  strict/reversed variants). A sequential conjunction $\bigwedge_{k=1}^H (\|P_k\|^2 \le R_k)$ is an
  intersection of $H$ polynomial threshold functions rather than a single polynomial threshold
  function; Part II does not claim a degree wall for arbitrary multi-step intersections beyond
  the $H \le 2$ `Quadro` case proved in Part I.
- **Fixed-Point Arithmetic Model in Part IV:** `q16Step` and `q16NormSq` model mathematical
  unbounded-integer `Q16.16` arithmetic using `Int.ediv · 65536` (matching floor-division / EVM
  `SAR` semantics) without wrapping overflow; bit-width overflow safety (e.g., `int64` or `int256`
  bounds) and full EVM bytecode equivalence are outside this module's scope.
- **No Empirical Claims:** All theorems are purely mathematical and kernel-verified; no empirical
  noise benchmarks, training procedures, or hardware runtime measurements are claimed here.

### 3. [GaugeBreakingQuantizationReversalAndMixedPrecisionRuntime](../StandaloneProofs/FloatingPointVerification/GaugeBreakingQuantizationReversalAndMixedPrecisionRuntime.lean) ([Guide](../StandaloneProofs/FloatingPointVerification/GaugeBreakingQuantizationReversalAndMixedPrecisionRuntime.md))

**Topic:** Gauge-Breaking Quantization Reversal, Mixed-Precision Certification & Equivariant CEGAR Runtime

**Prior Art & Attribution**

- **Provenance Badge:** `Exact Sharpening / Boundary Counterexample` +
  `Conditional Reduction / Cross-Domain Bridge` + `Mechanization of Known Theorem`.
- **Verified Literature Citations:**
  - **Nicholas J. Higham**, *Accuracy and Stability of Numerical Algorithms*, 2nd ed., SIAM, 2002
    (catastrophic cancellation, floating-point binade ULP absorption, and finite-precision
    inner-product non-associativity).
  - **Tim Dettmers, Mike Lewis, Younes Belkada & Luke Zettlemoyer**, "LLM.int8(): 8-bit Matrix
    Multiplication for Transformers at Scale," *NeurIPS 2022*; **Ji Lin, Jiaming Tang, Haotian
    Tang, Shang Yang, Wei-Ming Chen, Wei-Chen Wang, Guangxuan Xiao, Xingyu Dang, Chuang Gan &
    Song Han**, "AWQ: Activation-Aware Weight Quantization for On-Device LLM Compression and
    Acceleration," *MLSys 2024* (group-wise quantization and outlier isolation).
  - **Charles F. Dunkl & Kenneth S. Williams**, "A simple norm inequality," *American Mathematical
    Monthly* 71(1):53–54, 1964 (angular normalization Lipschitz damping as residual scale grows).
  - **Edmund Clarke, Orna Grumberg, Somesh Jha, Yuan Lu & Helmut Veith**, "Counterexample-Guided
    Abstraction Refinement," *CAV 2000* / *Journal of the ACM* 50(5):752–794, 2003 (CEGAR
    quotient refinement and congruence stabilization).
- **Exact Contribution Beyond Literature:**
  - Exhibits an exact tie-free zero-shift gauge (`μᵀ h = 0`) `bfloat16` inner-product witness
    that strictly reverses argmax (`0 < 8` vs. ideal `6 > 5`) while proving single-step scalar
    rounding can collapse but never strictly reverse a lead, and proves leader-midpoint optimality
    vs. unweighted mean-centering outlier collapse.
  - Formalizes nested dyadic bit-plane refinement, center-subtracted bilinear splitting,
    depth-adaptive early-fine mixed precision, hybrid specialist-slot/folded-bulk error
    decompositions, runtime-observable three-tier certified dispatch, and `G`-equivariant CEGAR
    semiconjugacy refinement in one unified standalone Lean 4 development.

**Scope & Non-Claims**

- `bf16BinadeRound` and `roundToGrid` model exact binade nearest-grid rounding on the finite
  ranges exercised by the concrete witnesses (no `NaN`, `±Inf`, subnormal underflow, or IEEE
  exception flags).
- All runtime certification, rollout exactness, and compression preservation theorems are
  **conditional** on caller-supplied error bounds (`d_body`, `d_head`, `delta`, `L_k`, `eps_k`)
  and margin guards clearing those bounds; they guarantee zero silent errors whenever the guard
  fires and rely on fallback escalation otherwise.
- `runSelfGrowingStream_spawns_le_universe_card` bounds chart spawns by `U.card` on a declared
  finite query universe `U`; continuous open-domain query streams require explicit ball-cover
  compactness arguments outside this combinatorial bound.

### 4. [HighamFloatCancellationAndReductionTreeInvariance](../StandaloneProofs/FloatingPointVerification/HighamFloatCancellationAndReductionTreeInvariance.lean) ([Guide](../StandaloneProofs/FloatingPointVerification/HighamFloatCancellationAndReductionTreeInvariance.md))

**Topic:** Higham Floating-Point Cancellation-Flip Sharpness, Reduction-Tree Invariance & Bit-Exact Error-Free Summation

**Prior Art & Attribution**

- **Provenance Badge:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`.
- **Verified Literature Citations:**
  - **IEEE Std 754-2019**, *IEEE Standard for Floating-Point Arithmetic* (revision of IEEE Std
    754-2008): `binary32`, subnormal seam, round-to-nearest ties-to-even (RNE), and fused vs.
    unfused multiply-add semantics.
  - **Nicholas J. Higham**, *Accuracy and Stability of Numerical Algorithms*, 2nd ed., SIAM, 2002
    (Chapters 2–4: eqs. (2.4)–(2.5) standard models, Lemma 3.1 `γ_n = n u / (1 - n u)`, and
    order-independent summation error bounds).
  - **Claude-Pierre Jeannerod & Siegfried M. Rump**, "On relative errors of floating-point
    operations: optimal bounds and applications," *Mathematics of Computation* 87(310):803–819,
    2018 (optimal `u / (1 + u)` relative rounding error bound).
  - **Siegfried M. Rump, Takeshi Ogita & Shin'ichi Oishi**, "Accurate floating-point summation,
    part I: faithful rounding," *SIAM Journal on Scientific Computing* 31(1):189–224, 2008 (`ufp`
    error calculus).
  - **Marko Lange & Siegfried M. Rump**, "Error estimates for the summation of real numbers with
    application to floating-point summation," *BIT Numerical Mathematics* 57:927–941, 2017
    (any-order `(n - 1) u` summation estimates without `O(u^2)` terms).
  - **T. J. Dekker**, "A floating-point technique for extending the available precision,"
    *Numerische Mathematik* 18(3):224–242, 1971 (`Fast2Sum`).
  - **Ole Møller**, "Quasi double-precision in floating point addition," *BIT Numerical
    Mathematics* 5:37–50, 1965; and **Donald E. Knuth**, *The Art of Computer Programming*, Vol. 2:
    *Seminumerical Algorithms*, 3rd ed., Addison-Wesley, 1997, Section 4.2.2 (`TwoSum`).
  - **Pat H. Sterbenz**, *Floating-Point Computation*, Prentice-Hall, 1974 (Sterbenz's Lemma).
  - **Gerd Bohlender, Peter Kornerup, David W. Matula & Wolfgang V. Walter**, "Semantics for exact
    floating point operations," *Proceedings of the 10th IEEE Symposium on Computer Arithmetic
    (ARITH 1991)*, pp. 22–26, 1991; and **Sylvie Boldo & Marc Daumas**, "Representable correcting
    terms for possibly underflowing floating point operations," *ARITH 2003*, pp. 79–86, 2003.

**Scope & Non-Claims**

- The cancellation-flip biconditionals (`rounding_only_sharp_iff`, `coupled_box_sharp_iff`,
  `coupled_realized_sharp_iff`) prove exact `↔` sharpness over Higham's *relative-error envelope
  class* (worst-case rounding perturbation inside `|flSum - s| ≤ γ ∑ |f_i|`), not bit-exact
  sharpness for a single deterministic hardware reduction order; deterministic IEEE-754 evaluation
  is separately addressed by `flTree` and the native `Binary32.project` witnesses
  (`binary32_parenthesization_sign_flip`, `binary32_fma_toggle_argmax_flip`).
- `bf16_vs_fp32_silent_flip` constructs a balanced `(+c, -c)` cancellation pair that preserves exact
  real sums and stays strictly positive across every value in the `fp32` envelope while breaching
  the `bf16` envelope.
- `FloatFormat.roundMag` and `rn` model binary IEEE-754 RNE arithmetic on integer tick grids with
  an unbounded exponent (`NaN`, `±Inf`, non-RNE rounding modes, and IEEE exception flags are not
  modeled); finite-range overflow for `binary32` is explicitly enforced in `binary32_project_relErr`
  and witnessed necessary by `binary32_project_relErr_needs_finite`.
- `flTree_rump_bound` proves the Lange–Rump bound for arbitrary integer-tick leaves and attains
  equality at `n = 2` (`flTree_rump_bound_attained`); sharpness for `n ≥ 3` leaves is not claimed.

### 5. [IEEE754Binary32RankAndMonotoneAbstractDomain](../StandaloneProofs/FloatingPointVerification/IEEE754Binary32RankAndMonotoneAbstractDomain.lean) ([Guide](../StandaloneProofs/FloatingPointVerification/IEEE754Binary32RankAndMonotoneAbstractDomain.md))

**Topic:** IEEE-754 `binary32` Signed-Rank Embedding, Multi-Format Tick Rounding, and Zero-Imprecision Monotone Abstract Domain

**Prior Art & Attribution**

- **Provenance Badge:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`
  + `Conditional Reduction / Cross-Domain Bridge`.
- **Verified Literature Citations:**
  - **IEEE Std 754-2019**, *IEEE Standard for Floating-Point Arithmetic* (revision of IEEE Std
    754-2008): defines `binary32`, subnormal seam, overflow threshold, and round-to-nearest
    ties-to-even (RNE).
  - **Nicholas J. Higham**, *Accuracy and Stability of Numerical Algorithms*, 2nd ed., SIAM, 2002
    (Chapter 2, standard floating-point models).
  - **Patrick Cousot & Radhia Cousot**, "Abstract interpretation: a unified lattice model for
    static analysis of programs by construction or approximation of fixpoints," *Proceedings of the
    4th ACM SIGACT-SIGPLAN Symposium on Principles of Programming Languages (POPL 1977)*,
    pp. 238–252, 1977 (Galois-connection abstract interpretation).
  - **Antoine Miné**, "The Octagon Abstract Domain," *Higher-Order and Symbolic Computation*
    19(1):31–100, 2006; and "Relational Abstract Domains for the Detection of Floating-Point
    Run-Time Errors," *ESOP 2004* (outward-rounded floating-point DBMs and relational domains).
  - **Marco Campion, Mila Dalla Preda, Roberto Giacobazzi & Caterina Urban**, "A Logic for the
    Imprecision of Abstract Interpretations," *Proceedings of the ACM on Programming Languages
    (POPL 2026)* (formalization of abstract-interpretation imprecision bounds).
  - **Alfred Tarski**, "A lattice-theoretical fixpoint theorem and its applications," *Pacific
    Journal of Mathematics* 5(2):285–309, 1955 (unique greatest/least fixed points on lattices).
  - **Danny Chazan & Willard Miranker**, "Chaotic relaxation," *Linear Algebra and its
    Applications* 2(2):199–222, 1969 (order invariance of asynchronous monotone relaxations).
  - **J. E. Freund & R. E. Walpole / sublattice representation theory** (see *Sublattices of
    product spaces: Hulls, representations and counting*, *Discrete Mathematics* 307(24):3089–3096,
    2007, for ordered-pair witness characterization of finite product sublattices).

**Scope & Non-Claims**

- Models binary IEEE-754 RNE arithmetic in integer units of the least subnormal with an unbounded
  exponent for `FloatFormat.roundMag`; `Binary32.add?` and `Binary32.finiteProjection` enforce the
  finite-range cap `(2^24 - 1) * 2^253` and overflow midpoint `2^128 - 2^103`.
- Signed zeros `+0.0` and `-0.0` share real value `0` and signed rank `0`. Special encodings
  (`NaN`, `±Inf`), non-RNE rounding modes, and IEEE exception flags are not modeled.
- `b32Val` extends linearly past `±maxFiniteRank`, while `B32FiniteWordFeasible`,
  `B32RneFiniteWordFeasible`, and `B32NaryFiniteWordFeasible` restrict solutions to genuine finite
  `Binary32.FiniteWord`s.
- Unary monotone constraints `x_dst ≤ f_k (x_src)` and their RNE-rounded compositions cover all
  meet-and-join-closed finite rank relations (`finite_cap_representation_iff`), while
  `no_unary_edge_list_expresses_b32_sum` explicitly proves 3-variable additive coupling requires
  `n`-ary monotone operators (discharged by the chaotic-worklist clearing theorems).

### 6. [MultiStageBinary32CompositionAndBF16ZeroGhost](../StandaloneProofs/FloatingPointVerification/MultiStageBinary32CompositionAndBF16ZeroGhost.lean) ([Guide](../StandaloneProofs/FloatingPointVerification/MultiStageBinary32CompositionAndBF16ZeroGhost.md))

**Topic:** Multi-Stage Binary32 Fiber Composition, BF16 Zero-Ghost Serialization & Chart-Nerve Stability

**Prior Art & Attribution**

- **Provenance Badge:** `Exact Sharpening / Boundary Counterexample` +
  `Conditional Reduction / Cross-Domain Bridge` + `Mechanization of Known Theorem`.
- **Verified Literature Citations:**
  - **IEEE Std 754-2019**, *IEEE Standard for Floating-Point Arithmetic*: defines `binary32`
    subnormal seam, round-to-nearest ties-to-even (RNE), and fused vs. unfused multiply-add.
  - **Nicholas J. Higham**, *Accuracy and Stability of Numerical Algorithms*, 2nd ed., SIAM, 2002
    (Chapters 3–4, Lemma 3.1: `(1 + u)^n - 1 ≤ γ_n := n u / (1 - n u)` and order-independent
    summation bounds; error propagation for finite-precision stages).
  - **Noam Shazeer**, "GLU Variants Improve Transformer," arXiv:2002.05202, 2020 (`SwiGLU` gated
    MLP architecture); **Biao Zhang & Rico Sennrich**, "Root Mean Square Layer Normalization,"
    *NeurIPS 2019*; **C. G. Khatri & C. Radhakrishna Rao**, *Sankhyā* 30(2):167–180, 1968.
  - **Guangxuan Xiao, Ji Lin, Mickael Seznec, Hao Wu, Julien Demouth & Song Han**,
    "SmoothQuant: Accurate and Efficient Post-Training Quantization for Large Language Models,"
    *ICML 2023*.
  - **Thomas J. Schaefer**, *STOC* 1978, and **Peter Jeavons, David Cohen & Marc Gyssens**,
    "Closure properties of constraints," *Journal of the ACM* 44(4):527–548, 1997 (polymorphism
    closure of constraint satisfaction relations, including semilattice join polymorphisms and
    `1-in-3-SAT` barriers).
- **Exact Contribution Beyond Literature:**
  - Proves that any `q(0) = 0` quantizer (`BF16`, `FP8`, `binary32`) preserves exact zero
    cross-slot interference on disjoint-slot merges
    (`zero_preserving_quantizer_prune_and_graft_zero_ghost`), whereas rotated orthogonal subspace
    edits suffer `O(u_bf16)` rounding leakage (`rotated_subspace_edit_quantization_leakage_witness`).
  - Lifts local ball-bounded multi-stage pipelines to forwarded tube containment and heterogeneous
    suffix-product drift bounds (`stageChainEval_local_tube_drift_bound`), coupled with uniform
    `Pre-RMSNorm` Khatri–Rao `SwiGLU` pruning saturation and a sharp 2-stage suffix amplification
    witness (`multistage_suffix_amplification_sharp_witness`).
  - Pairs per-chart margin-dominance nerve and arbitrary-degree Betti isomorphism
    (`native_margin_dominance_betti_isomorphism`) with two unconditional native `binary32`
    chart-cell fracture witnesses (`native_binary32_parenthesization_nerve_fracture`,
    `native_binary32_fma_toggle_nerve_fracture`).

**Scope & Non-Claims**

- All multi-stage tube, cover stability, and chart-nerve dominance theorems are **conditional** on
  caller-supplied stagewise local Lipschitz bounds `L_k`, stage discrepancies `η_k`, and per-chart
  margin / error envelopes `m_i, ε_i` on the declared closed balls.
- `Binary32.project` models IEEE-754 `binary32` RNE projection onto all finite `binary32` words
  (saturating outside finite range); signed zeros `+0.0` and `-0.0` map to real `0`, and `NaN`,
  `±Inf`, non-RNE rounding modes, and IEEE exception flags are not modeled.
- Disjoint-slot `q(0) = 0` zero-ghost serialization (`zero_preserving_quantizer_prune_and_graft_zero_ghost`)
  and continual consolidation (`continual_disjoint_slot_consolidation_zero_forgetting`) eliminate
  cross-slot interference **within the grafted layer**; they assume off-episode gating or
  disjoint slot allocation and do not certify upstream representation invariance across arbitrary
  out-of-cone inputs.

### 7. [QuadratureMemoryFrontiersAndCauchyCertificates](../StandaloneProofs/FloatingPointVerification/QuadratureMemoryFrontiersAndCauchyCertificates.lean) ([Guide](../StandaloneProofs/FloatingPointVerification/QuadratureMemoryFrontiersAndCauchyCertificates.md))

**Topic:** Gauss–Radau Quadrature, Cauchy Inverse Row Certificates & Joint Horizon–Precision Memory Frontiers

**Prior Art & Attribution**

- **Provenance Badge:** `Mechanization of Known Theorem` +
  `Exact Sharpening / Boundary Counterexample`.
- **Verified Literature Citations:**
  - **Augustin-Louis Cauchy**, "Mémoire sur les fonctions alternées et sur les sommes alternées,"
    *Exercices d'analyse et de physique mathématique* 2:151–159, 1841 (Cauchy matrix determinant
    and explicit inverse formula).
  - **Elwin Bruno Christoffel**, "Über die Gaußische Quadratur und eine Verallgemeinerung
    derselben," *Journal für die reine und angewandte Mathematik (Crelle)* 55:61–82, 1858
    (Gauss–Christoffel quadrature and positive weights).
  - **Rudolf Radau**, "Étude sur les formules d'approximation qui servent à calculer la valeur
    numérique d'une intégrale définie," *Journal de Mathématiques Pures et Appliquées* 6:283–336,
    1880 (Gauss–Radau quadrature with one prescribed boundary/exterior node).
  - **Walter Gautschi**, *Orthogonal Polynomials: Computation and Approximation*, Oxford
    University Press, 2004 (orthogonal-polynomial root interlacing and Christoffel quadrature).
  - **Lloyd N. Trefethen**, *Approximation Theory and Approximation Practice*, SIAM, 2013
    (rational/quadrature approximation of reciprocal kernels on panels).
  - **Leopold Kronecker**, *Monatsberichte der Königlich Preussischen Akademie der Wissenschaften
    zu Berlin*, pp. 535–600, 1881, and **Michel Fliess**, "Matrices de Hankel," *Journal de
    Mathématiques Pures et Appliquées* 53:197–222, 1974 (Hankel-matrix realization rank).
- **Exact Contribution Beyond Literature:**
  - Mechanizes Christoffel / Gauss–Radau quadrature with a prescribed exterior node at `-1` on the
    uniform measure on `[0, 1]` (`positive_exterior_rule`) whose weight attains the sharp
    reciprocal-response Hankel error radius (`endpoint_finite_linear_width`, `some_error_ge_radius`),
    then dyadically halves panels (`joint_horizon_precision_upper`, `joint_relative_upper`) to
    obtain matching constructive upper bounds and Cauchy-inverse rectangular lower bounds
    (`finite_absolute_frontier_lower`, `positive_joint_frontier`, `joint_absolute_width`,
    `relative_joint_lower`, `positive_joint_relative_upper`, `joint_relative_width`,
    `real_relative_width`) for approximating `1 / (k + 1)` across joint horizon `H` and bit
    precision `b`.

**Scope & Non-Claims**

- Bounds concern finite-width positive/real linear-recurrence (exponential-sum) approximations to
  the reciprocal sequence `k ↦ 1 / (k + 1)` on `[0, H]` (or all `k ∈ ℕ`) under absolute and
  relative `ℓ_∞` tolerances.
- Lower bounds rely on non-singularity of scaled Cauchy / Hilbert submatrices
  (`det_ne_of_row_budgets`, `det_ne_zero_of_inverse_budget`) and apply to linear finite-rank
  state recurrences (not nonlinear adaptive memory mechanisms).

### 8. [QuantizationLatticeSmoothQuantAndE8Parity](../StandaloneProofs/FloatingPointVerification/QuantizationLatticeSmoothQuantAndE8Parity.lean) ([Guide](../StandaloneProofs/FloatingPointVerification/QuantizationLatticeSmoothQuantAndE8Parity.md))

**Topic:** Quantization Lattice Geometry, SmoothQuant Minimax, Equilibration & Algebraic E₈ Parity

**Prior Art & Attribution**

- **Provenance Badge:** `Exact Sharpening / Boundary Counterexample` + `Mechanization of Known Theorem`
  + `Conditional Reduction / Cross-Domain Bridge`.
- **Verified Literature Citations:**
  - **John H. Conway & Neil J. A. Sloane**, *Sphere Packings, Lattices and Groups*,
    Springer-Verlag, 1988 (3rd ed., 1999): construction of the `E₈ = D₈ ∪ (D₈ + (1/2)⁸)`
    unimodular root lattice, its exact covering radius `R_cov(E₈) = 1` (`R_cov² = 1` vs.
    `R_cov(ℤ⁸)² = 2`), and nearest-lattice-point decoding.
  - **Albert Tseng, Jerry Chee, Qingyao Sun, Volodymyr Kuleshov & Christopher De Sa**,
    "QuIP#: Even Better LLM Quantization with Hadamard Incoherence and Lattice Codebooks,"
    *ICML 2024* (application of the `E₈` lattice codebook to neural-network weight quantization).
  - **Guangxuan Xiao, Ji Lin, Mickael Seznec, Hao Wu, Julien Demouth & Song Han**,
    "SmoothQuant: Accurate and Efficient Post-Training Quantization for Large Language Models,"
    *ICML 2023* (diagonal weight–activation migration `W diag(s), diag(s)⁻¹ x`).
  - **Saleh Ashkboos, Amirkeivan Mohtashami, Maximilian L. Croci, Bo Li, Pashmina Cameron,
    Martin Jaggi, Dan Alistarh, Torsten Hoefler & James Hensman**,
    "QuaRot: Outlier-Free 4-Bit Inference in Rotated LLMs," *NeurIPS 2024*
    (orthogonal Walsh–Hadamard rotations to suppress `ℓ_∞` activation spikes).
- **Exact Contribution Beyond Literature:**
  - Proves exact `iff` tightness for uniform `ℓ_∞` quantization (`sharp_uniform_quant_no_flip_iff`,
    `sharp_quantized_topk_routing_iff`) with exact `√d` sandwich endpoints on 1-sparse vs. flat walls.
  - Exhibits an explicit outlier-collapse witness (`single_outlier_flips_readout`) showing a single
    coordinate `|x_k| > 2 Q ⟨w, x⟩ / ‖w‖₁` flips the quantized decision **even when `w_k = 0`**.
  - Proves `diag(g)` commutes with all orthogonal routers `Q ∈ O(d)` iff `g` is constant
    (`diag_gain_commutes_orthogonal_router_iff`), and proves the exact SmoothQuant condition-number
    threshold (`smoothQuant_exists_gauge_noFlip_iff_kappa_lt`).
  - Mechanizes the algebraic structure of `E₈` (group closure, `2^k`-dyadic self-similar nesting,
    covering radius upper bound `R_cov² ≤ 1`, and exact `2×` worst-case squared-error advantage over
    `ℤ⁸` at equal unit covolume `det = 1`) via elementary parity/pigeonhole duality between `D₈`
    and `D₈ + (1/2)⁸`.

**Scope & Non-Claims**

- Uniform quantization bounds assume an `ℓ_∞` error envelope `|q(x)_i - x_i| ≤ Δ / 2` (no
  clipping/saturation beyond dynamic range).
- `hadamard4_*` formalizes the exact `4 × 4` normalized Walsh–Hadamard matrix `H₄` (extending by
  Kronecker products to `2^k × 2^k`, not arbitrary non-power-of-two dimensions).
- `algebraic_activation_uniform_envelope_bound`, `wave_plus_lattice_residual_contraction`, and
  `algebraic_gpt2_end_to_end_winner_certification` are abstract `L_∞`/`L_2` error propagation laws
  assuming caller-supplied uniform activation error `ε_act` and lattice scale contraction
  `s_res < s_raw`; they do not prove a specific Padé/tropical approximation error for a particular
  transcendental function inside this module.

