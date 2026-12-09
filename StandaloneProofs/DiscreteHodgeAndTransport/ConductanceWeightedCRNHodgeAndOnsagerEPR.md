# Conductance-Weighted Chemical Reaction Network Hodge Theory and Onsager Entropy Production

## Problem & Main Results

In a linear-response Onsager chemical reaction network on a finite directed graph $G = (V, E)$, each reaction edge $e$ carries positive conductance $L_e > 0$ linking flux to effective affinity via $J_e = L_e A_e = L_e(\omega_e - (d_0 \varphi)_e)$, producing housekeeping entropy production rate (EPR) $\dot\Sigma_{\mathrm{hk}}(\omega, \varphi) = \sum_e L_e (\omega_e - (d_0 \varphi)_e)^2$. This unit identifies Onsager EPR with conductance-weighted discrete Hodge energy and proves exact cutset localization and false-equilibrium amplification:

1. **Conductance-weighted Hodge decomposition and Wegscheider–Kolmogorov detailed balance.**
   - Under the conductance inner product $\langle \omega_1, \omega_2 \rangle_L = \sum_e L_e \omega_1(e)\omega_2(e)$, every driving force $\omega$ splits uniquely as $\omega = d_0 \varphi^* + h_L$ where $h_L$ is conductance-harmonic ($\mathrm{wdiv}_L h_L = 0$) (`weighted_hodge_decomposition`, `weighted_hodge_decomposition_unique`).
   - Housekeeping EPR splits orthogonally as $\dot\Sigma_{\mathrm{hk}}(\omega, \varphi) = \|h_L\|_L^2 + \|d_0(\varphi^* - \varphi)\|_L^2$ (`weighted_hodge_pythagorean`), formalizing Prigogine's linear-response minimum entropy production principle (`weighted_hodge_min_epr`) and the 4-way detailed-balance equivalence (`detailed_balance_iff_harmonic_zero`).

2. **Cutset localization and strict false-equilibrium EPR amplification.**
   - Suppose a chemical potential $\varphi_{\mathrm{supp}}$ enforces apparent detailed balance ($\omega_e = (d_0 \varphi_{\mathrm{supp}})_e$) on all observed reactions $e \notin S$, hiding the imbalance inside a cutset $S \subseteq E$. Then 100% of housekeeping EPR localizes onto $S$ and obeys the sharp Cauchy–Schwarz localization floor
     $$\bigl(\|h_L\|_L^2\bigr)^2 \le \left(\sum_{e \in S} L_e\, h_L(e)^2\right) \dot\Sigma_{\mathrm{hk}}(\omega, \varphi_{\mathrm{supp}})$$
     (`conductance_weighted_cutset_entropy_amplification`).
   - Apparent detailed balance outside $S$ is impossible unless $S$ intersects the harmonic support (`no_apparent_detailed_balance_if_cutset_misses_harmonic`), and total EPR is strictly amplified whenever harmonic flux extends outside $S$.

3. **Exact weighted $C_n$ NESS harmonic projection and single-edge amplification factor.**
   - On a heterogeneous directed $n$-cycle $C_n$ with conductances $L_e > 0$ and circulation $\Gamma = \sum_e \omega_e$, the minimum steady-state EPR is $\Gamma^2 / \sum_e L_e^{-1}$ (`cycle_weighted_hodge_decomposition`, `cycle_weighted_epr_floor`).
   - Enforcing apparent detailed balance on all $n - 1$ edges outside a single suppressed edge $e^*$ concentrates the entire circulation onto $e^*$ and multiplies total housekeeping EPR by the exact conductance-weighted factor
     $$L_{e^*} \sum_{e \in C_n} L_e^{-1}$$
     (`weighted_single_edge_suppressed_reaction_false_equilibrium`), specializing to $n$ for uniform conductances (`cycle_weighted_amplification_factor_const`) and exceeding $n$ whenever the suppressed reaction is faster than average.

## How the Proof Works

The cutset amplification floor is a one-line application of Hodge orthogonality and Cauchy–Schwarz. Let $r = \omega - d_0 \varphi_{\mathrm{supp}}$ be the effective affinity of the apparent-equilibrium state, which vanishes identically outside $S$. Because $r - h_L = d_0(\varphi^* - \varphi_{\mathrm{supp}}) \in \operatorname{im}(d_0)$ is orthogonal to $h_L$ in the $L$-inner product,
$$\|h_L\|_L^2 = \langle h_L, r \rangle_L = \sum_{e \in S} L_e\, h_L(e)\, r(e).$$
Applying Cauchy–Schwarz over $e \in S$ with weights $L_e > 0$ immediately yields $(\|h_L\|_L^2)^2 \le \bigl(\sum_{e \in S} L_e h_L(e)^2\bigr)\|r\|_L^2$. If $S$ misses the support of $h_L$, the right-hand side vanishes while $\|h_L\|_L^2 > 0$, proving impossibility.

On the directed cycle $C_n$, $\mathrm{wdiv}_L h_L = 0$ forces constant current $J = L_e h_L(e)$ around the cycle, so $\Gamma = J \sum_e L_e^{-1}$ gives minimum NESS EPR
$$\dot\Sigma_{\min} = \frac{\Gamma^2}{\sum_{e \in C_n} L_e^{-1}}, \qquad \dot\Sigma_{\mathrm{supp}}(e^*) = L_{e^*}\,\Gamma^2 = \left(L_{e^*} \sum_{e \in C_n} L_e^{-1}\right) \dot\Sigma_{\min}.$$

**Worked heterogeneous 3-reaction cycle witness (`witness3_heterogeneous_crn_cutset_and_cycle`).**
- Take a 3-reaction cycle with heterogeneous conductances $L = (1, 2, 4)$ and driving vector $\omega = (1, 2, 4)$ ($\Gamma = 7$, series resistance $\sum L_e^{-1} = 1 + \frac{1}{2} + \frac{1}{4} = \frac{7}{4}$). The unconstrained NESS harmonic EPR is $7^2 / (7/4) = 28$.
- Suppressing the fast reaction $e_2$ ($L_2 = 4$) gives amplification factor $4 \cdot \frac{7}{4} = 7$, blowing up total EPR $7\times$ to $196$ (more than double the uniform $3\times$ factor of `witness3_uniform_crn_exact_3x`), suppressing the slow reaction $e_0$ ($L_0 = 1$) multiplies EPR by $\frac{7}{4}$, and hiding imbalance in the 2-edge cutset $S = \{1, 2\}$ strictly inflates EPR from $28$ to $108$.

## Prior Art & Exact Scope

- **Linear-response thermodynamics and network dissipation:** L. Onsager (*Phys. Rev.* 37, 38, 1931); J. Schnakenberg (*Rev. Mod. Phys.* 48(4):571–585, 1976).
- **Weighted combinatorial Hodge theory:** B. Eckmann (*Comment. Math. Helv.* 17, 1944); L.-H. Lim (*SIAM Rev.* 62(3), 2020).
- **Provenance:** `Conditional Reduction / Cross-Domain Bridge` + `Exact Sharpening / Boundary Counterexample`.
- **Exact scope:** Applies strictly to the linear-response Onsager regime ($J_e = L_e A_e$ with fixed positive conductances $L_e > 0$) on finite reaction graphs. Nonlinear far-from-equilibrium mass-action kinetics ($J_e = k_e^+ - k_e^-$, $A_e = \log(k_e^+/k_e^-)$) and stochastic master-equation fluctuations are outside scope.

## Research Context

Pure theoretical / structural result (no empirical model run); developed to bridge linear-response Onsager chemical reaction networks ($J_e = L_e A_e$) with weighted discrete Hodge theory — proving that housekeeping entropy production equals squared harmonic norm and that enforcing apparent detailed balance outside a hidden cutset amplifies localized dissipation (exact $7\times$ witness on $L = (1, 2, 4)$), and directly feeding the Condorcet-preference Hodge-energy floor in [KLSoftmaxGibbsDualityAndInfoNCEAlignmentUniformity.md](../OptimizationAndLearningTheory/KLSoftmaxGibbsDualityAndInfoNCEAlignmentUniformity.md).

## Map to the Lean File

All declarations live in [ConductanceWeightedCRNHodgeAndOnsagerEPR.lean](./ConductanceWeightedCRNHodgeAndOnsagerEPR.lean).

| Mathematical Claim | Lean Declaration(s) |
|---|---|
| Conductance-weighted Hodge split, Prigogine min EPR & detailed balance | `onsagerFlux`, `effAffinity`, `cutsetWeightedEnergy`, `weighted_hodge_pythagorean`, `weighted_hodge_min_epr`, `weighted_hodge_decomposition`, `weighted_hodge_decomposition_unique`, `detailed_balance_iff_harmonic_zero` |
| Cutset localization floor & harmonic-support intersection necessity | `conductance_weighted_cutset_entropy_amplification`, `no_apparent_detailed_balance_if_cutset_misses_harmonic` |
| Weighted $C_n$ NESS EPR floor & exact $L_{e^*} \sum L_e^{-1}$ amplification | `cycle_weighted_hodge_decomposition`, `cycle_weighted_epr_floor`, `weighted_single_edge_suppressed_reaction_false_equilibrium`, `cycle_weighted_amplification_factor_const` |
| Heterogeneous $7\times$ vs. uniform $3\times$ 3-reaction cycle witnesses | `witness3_heterogeneous_crn_cutset_and_cycle`, `witness3_uniform_crn_exact_3x` |
