# Decision-Region Identifiability Hierarchy, Realizability Walls, Fiber Sensitivity, and Dynamical Quotients

## Problem & Main Results

When two neural parameter vectors implement the same classifier, how much of their internal structure or editing geometry is determined? This file proves five exact laws spanning inverse identifiability quotients, realizability lower bounds, fiber editing sensitivity, signed cancellation ablations, and dynamical quotients:

1. **Four-level inverse identifiability quotient ladder and Softmax shift collapse.**
   Parameter space partitions into a strict four-level hierarchy of equivalence relations, with explicit strict-separation witnesses at every step:
   $$\mathrm{GaugeEquiv} \;\subsetneq\; \mathrm{LogitEquiv} \;\subsetneq\; \mathrm{DecisionEquiv} \;\subsetneq\; \mathrm{DecisionTopologyEquiv}.$$
   For $\beta \neq 0$, $\operatorname{softmax}(\beta z_1) = \operatorname{softmax}(\beta z_2)$ holds if and only if $z_2 = z_1 + c\mathbf{1}$ for a constant $c \in \mathbb{R}$. Under Pre-RMSNorm antipodal probing, symmetric even-bilinear operators are uniquely recovered (`prenorm_antipodal_identifies_evenBilinearOp`), and an eigenvector is identifiable up to $\pm 1$ if and only if its eigenspace is simple.

2. **Realizability walls: Möbius–Harsanyi degree floor, 1-layer ReLU width, and Telgarsky separation.**
   Using exact Möbius–Harsanyi inversion on $2^N$, every degree-$< k$ polynomial incurs explicit $L^\infty$ and $L^2$ error floors on any $k$-order interaction, certifying that 3-bit parity is unattainable by any quadratic/bilinear form (`parity3_unattainable_by_quadratic_bilinear`). In 1D, any single-hidden-layer ReLU network of width $m$ produces at most $m + 1$ alternating sign islands ($m \ge N - 1$). Constructively, an explicit width-2, depth-$L$ tent-map ReLU network attains $2^L + 1$ alternating points on $[0, 1]$, forcing every 1-layer ReLU network matching those sign alternations to have width $m \ge 2^L - 1$ (`telgarsky_exponential_depth_separation`).

3. **Fiber sensitivity and localized weight-editing limits.**
   Flipping a decision cell or changing the Čech nerve requires parameter shift $\operatorname{dist}(\theta, \theta_0) \ge \eta_0 / (2 L_\theta)$. For linear readouts, the two-class minimal edit attains $\eta / (2\|x\|)$, orthogonal zero-collateral editing pays geometric overhead $\|x_t\|/\|x_\perp\| = 1/\sin\theta$, low-rank $W_{\mathrm{down}}$ adapters obey an exact symmetric bilinear firewall, and indefinite null-cone steerers achieve zero-collateral edit efficiency $\|w_{\mathrm{safe}}\| / \sqrt{1 + |\langle s_0, H s_0 \rangle|/|\langle u, H u \rangle|}$. Across equivalence fibers, decision- and topology-equivalent networks exhibit unbounded edit-distance divergence (arbitrary fragility or hardness), whereas the softmax quotient fiber pins the exact linear edit floor (`fiber_editing_sensitivity_dichotomy`).

4. **Signed cancellation, uniform ablation recovery, and $K = 3$ counterexamples.**
   Decomposing $\sum_i c_i = P - N_{\mathrm{neg}}$ with gross mass $P + N_{\mathrm{neg}}$, uniform single-component ablations $\Delta_i = -c_i$ recover exact cancellation via $\sum_i \max(0, \Delta_i) = N_{\mathrm{neg}}$ and $\sum_i |\Delta_i| = P + N_{\mathrm{neg}}$. Two concrete $K = 3$ witnesses show that component variance can strictly fall while cancellation strictly rises (`variance_can_fall_as_cancellation_rises_witness`), and that single-component ablation flip rates can reach $2/3 > 1/2$ (`three_term_ablation_flip_rate_two_thirds_witness`).

5. **Dynamical behavioral quotients, product congruence, and Householder horizon-1 certification.**
   For deterministic Moore machines, two systems share the same dynamical quotient if and only if they have identical behavioral signature ranges, equivalently if and only if they admit a common refinement. Product quotients factor as $\mathrm{Quot}(M_1 \times M_2) \simeq \mathrm{Quot}(M_1) \times \mathrm{Quot}(M_2)$, yielding $2^k$-state systems stabilizing at horizon $1$; rank-1 Householder / Gated DeltaNet linear transitions certify dimension-independent horizon-1 quotients (`householder_horizon1_quotient_certification`). Identical static convex decision regions do not determine dynamical quotients without specifying the admissible write class, witnessed by a $1 \to 2 \to d - 1 \to d$ write-class dimension ladder.

## How the Proof Works

In Part II, each ReLU unit $a_j \max(0, w_j x + b_j)$ has a single slope kink at $x = -b_j / w_j$, so a width-$m$ network has at most $m$ kinks and therefore at most $m + 1$ affine intervals. Because an affine function changes sign at most once per interval, $N$ strict sign alternations require at least $N - 1$ kinks ($m \ge N - 1$). Composing the 2-neuron tent map $t(x) = \max(0, 2x) - 2\max(0, 2x - 1)$ $L$ times doubles the number of monotone pieces per layer, producing $2^L + 1$ alternating extrema in depth $L$ and width $2$, forcing shallow width $m \ge 2^L - 1$.

**Concrete $K = 3$ ablation-flip witness (`three_term_ablation_flip_rate_two_thirds_witness`).** Consider three additive contributors $(c_0, c_1, c_2) = (2, 2, -3)$ with net margin $2 + 2 - 3 = +1 > 0$. Ablating $c_0$ leaves $2 - 3 = -1 < 0$ (flip), ablating $c_1$ leaves $2 - 3 = -1 < 0$ (flip), and ablating $c_2$ leaves $2 + 2 = +4 > 0$ (no flip). Thus $2$ of the $3$ single-component ablations flip the sign even though the net margin is positive and only one contributor is negative.

In Part III, the fiber sensitivity dichotomy scales all logits of a classifier by an arbitrary positive factor $\lambda > 0$: this leaves every decision cell and its topology completely unchanged (`DecisionEquiv`), while multiplying the minimal edit norm by $\lambda$ (ranging from arbitrarily close to $0$ to arbitrarily large). By contrast, fixing the softmax distribution fixes logits up to an additive constant, leaving pairwise margins—and hence the exact linear edit floor—invariant.

## Prior Art & Exact Scope

- **Neural identifiability and bilinear MLPs:** C. Fefferman (1994, *Rev. Mat. Iberoam.* 10(3):507–555); D. Rolnick & K. P. Körding (2020, *ICML*); V. Vlačić & H. Bölcskei (2021, *Adv. Math.*, arXiv:2006.11727); J. Bona-Pellissier, F. Bachoc & F. Malgouyres (2022, *NeurIPS*); M. T. Pearce et al. (2025, *ICLR*).
- **Depth separation, Harsanyi dividends, editing, and Moore/Householder systems:** M. Telgarsky (2016, *COLT*, PMLR 49); J. C. Harsanyi (1963); M. Grabisch & M. Roubens (1999); E. J. Hu et al. (2022, *ICLR*, LoRA); K. Meng et al. (2022, *NeurIPS*, ROME); N. J. Higham (2002, SIAM); E. F. Moore (1956); R. E. Kálmán (1960); S. Yang et al. (2025, *ICLR*, Gated Delta Networks).

**Exact scope.** Telgarsky separation and the 1-layer width bound formalize exact 1D piecewise-linear sign alternation ($m \ge 2^L - 1$), not distributional $L^1$/$L^2$ approximation errors. Editing lower bounds apply to exact Lipschitz/linearized readouts and declared protected cones rather than black-box statistical sample complexity. Dynamical quotient theorems govern exact deterministic Moore machines and real linear state-space transitions under declared write classes.

## Research Context

Motivated by clarifying exactly how much internal structure linear probes, logit equivalence, and decision-boundary equivalence can or cannot recover, and by quantifying the collateral amplification ($1/\sin \theta$) of weight edits on non-orthogonal fibers. It proves the strict four-level $\mathrm{Gauge} \subsetneq \mathrm{Logit} \subsetneq \mathrm{Decision} \subsetneq \mathrm{Decision\text{-}Topology}$ collapse hierarchy, Telgarsky exponential depth separation, and exact $K$-component uniform-ablation cancellation recovery, tested via planted ground-truth checks.

## Map to the Lean File

All declarations live in [DecisionRegionIdentifiabilityHierarchyAndFiberSensitivity.lean](./DecisionRegionIdentifiabilityHierarchyAndFiberSensitivity.lean).

| Mathematical Result | Lean Declaration(s) |
| :--- | :--- |
| 4-level identifiability quotient ladder & Softmax shift collapse `iff` | `GaugeEquiv`, `LogitEquiv`, `DecisionEquiv`, `DecisionTopologyEquiv`, `softmax_eq_iff_const_shift` |
| Pre-RMSNorm antipodal bilinear recovery & simple-spectrum `iff` | `prenorm_antipodal_identifies_evenBilinearOp`, `evenBilinear_eigenvector_identifiable_iff_simple` |
| Möbius–Harsanyi inversion & 3-bit parity quadratic impossibility | `mobius_harsanyi_inversion`, `mobius_harsanyi_unique`, `parity3_unattainable_by_quadratic_bilinear` |
| 1-layer ReLU width lower bound & Telgarsky exponential depth separation | `alternating_islands_relu_width_lower_bound`, `telgarsky_exponential_depth_separation` |
| Minimal edit floors for flips/nerves, LoRA firewall, and fiber dichotomy | `minEditLowerBound_decision_flip`, `minEditLowerBound_cech_nerve_change`, `evenBilinearMatrix_loraWd_firewall`, `fiber_editing_sensitivity_dichotomy` |
| Signed cancellation $K = 3$ variance-drop & $2/3$ ablation-flip witnesses | `variance_can_fall_as_cancellation_rises_witness`, `three_term_ablation_flip_rate_two_thirds_witness` |
| Dynamical behavioral quotient equivalence & Householder horizon-1 certification | `signature_range_iff_quotient_iso`, `surjective_causalAbstraction_sameDynamicalQuotient`, `sameDynamicalQuotient_iff_exists_common_refinement`, `householder_horizon1_quotient_certification` |
