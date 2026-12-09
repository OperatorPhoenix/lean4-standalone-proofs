# Möbius–Harsanyi Attribution, Selectope Collapse, Shared-Response Reconciliation, and Shapley Duality

## Problem & Main Results

Let $f : 2^N \to \mathbb{R}$ be any real-valued set function on a finite component roster $N$ (such as an intervention or ablation readout over model components). This file proves five exact laws connecting Möbius–Harsanyi inversion, additive attribution unfaithfulness, selectope ambiguity, shared-carrier response reconciliation, and partial-observation Shapley duality:

1. **Exact Möbius–Harsanyi inversion and coalition sharing-rule intervals.**
   The Harsanyi dividends $\Delta_f(T) = \sum_{U \subseteq T} (-1)^{|T|-|U|} f(U)$ invert $f$ with zero residual, $f(S) = \sum_{T \subseteq S} \Delta_f(T)$, uniquely on $2^N$. Any coalition-supported normalized sharing rule places player $i$'s allocation inside the exact closed interval
   $$\Bigl[\Delta_f(\{i\}) + \sum_{T \ni i,\, |T| \ge 2} \min(0, \Delta_f(T)),\;\; \Delta_f(\{i\}) + \sum_{T \ni i,\, |T| \ge 2} \max(0, \Delta_f(T))\Bigr],$$
   and every point of that interval is attained by an explicit sharing rule.

2. **Hypercube 2-face Hodge bridge, Shapley axioms, and sharp unfaithfulness floors.**
   On any disjoint 2-face $(S, S \cup \{a\}, S \cup \{b\}, S \cup \{a, b\})$, the Harsanyi curl
   $$R := f(S \cup \{a, b\}) - f(S \cup \{a\}) - f(S \cup \{b\}) + f(S)$$
   equals the directed 4-cycle circulation on the $2 \times 2$ square graph and expands as $\sum_{T \subseteq S} \Delta_f(T \cup \{a, b\})$. All four Shapley axioms (efficiency, linearity, dummy, symmetry) are mechanized, and every purely additive surrogate $g(U) = c + \sum_{i \in U} a_i$ (including Shapley/SHAP) incurs simultaneous sharp unfaithfulness floors on any 2-face with curl $R$:
   $$\|f - g\|_{L^2(\text{2-face})}^2 \ge \frac{R^2}{4}, \qquad \|f - g\|_{L^\infty(\text{2-face})} \ge \frac{|R|}{4}, \qquad \max\bigl|\Delta_g - \Delta_f\bigr| \ge \frac{|R|}{2},$$
   with exact attainment.

3. **Five-way player-local selectope collapse and partial-collapse separation.**
   Player $i$'s Harsanyi selectope interval has exact width $\sum_{T \ni i,\, |T| \ge 2} |\Delta_f(T)| \ge |R|$ for every 2-face containing $i$. The width vanishes if and only if all higher dividends containing $i$ vanish, if and only if every 2-face containing $i$ has zero curl (equivalently is exact on the 4-cycle), if and only if player $i$ has constant marginal contribution. Globally, the selectope collapses for all players if and only if $f$ is additive; an explicit 3-player witness (`partialCollapseWitness`) collapses at one player while remaining non-trivial at the other two.

4. **Shared-carrier response reconciliation, $\binom{n}{2}$ curl telescoping, and hotspots.**
   When $f(S) = \min_{x \in \mathcal{X}} \sum_{i \in S} r_i(x)$ is the minimum shared-carrier response (`SharedResponse`), the reconciliation gap $G(S) = f(S) - \sum_{i \in S} f(\{i\}) \ge 0$ equals $\sum_{T \subseteq S,\, |T| \ge 2} \Delta_f(T)$ and telescopes over any prefix ordering into exactly $\binom{|S|}{2}$ 2-face curls. Consequently, $G(N) = 0$ is equivalent to simultaneous minimization, additivity, vanishing higher dividends, all-2-face flatness, and universal selectope collapse. Whenever $G(N) > 0$, some 2-face has positive curl $\ge G(N)/\binom{n}{2}$, forcing positive selectope width and additive $L^\infty$ error $\ge G(N)/(4\binom{n}{2})$.

5. **Partial-observation and polyhedral-uncertainty Shapley contrast duality.**
   From observations on a downset plus the grand coalition under an $\ell^1$ hidden-dividend budget, exact maximum and minimum linear Shapley contrasts are achieved constructively. Via finite affine Farkas duality (`affine_farkas`), strong duality extends to arbitrary coalition query rosters and correlated polyhedral measurement error hulls.

## How the Proof Works

The unfaithfulness floor on a 2-face comes from writing the four corner errors $e_{00}, e_{01}, e_{10}, e_{11}$ of any additive surrogate $g(U) = c + \sum_{i \in U} a_i$. Because $g$ has zero 2-face curl, $e_{11} - e_{10} - e_{01} + e_{00} = R$. By Cauchy–Schwarz on $(e_{00}, -e_{01}, -e_{10}, e_{11})$, $R^2 \le 4(e_{00}^2 + e_{01}^2 + e_{10}^2 + e_{11}^2)$, giving $L^2$ error $\ge R^2/4$ and $L^\infty$ error $\ge |R|/4$; assigning $\pm R/4$ to the four corners attains both bounds simultaneously.

**Concrete 3-player reconciliation witness (`conflictResponse`).** Consider three response objectives on a shared carrier with minimum individual values $0$, pairwise minima $1$ on each pair, and global minimum $2$ on all three. Its Harsanyi dividends are $\Delta(\{i, j\}) = +1$ on all three pairs and $\Delta(\{0, 1, 2\}) = -1$ on the triple: the triple dividend is strictly negative even though the global reconciliation gap $G(\{0,1,2\}) = 2$ is positive. Player $0$ has Shapley value $2/3$ and selectope width $|1| + |1| + |-1| = 3$, illustrating why higher-order cancellation does not erase selectope ambiguity.

For shared-response telescoping, inserting players $x_1, \dots, x_n$ one by one writes $G(\{x_1, \dots, x_n\}) = \sum_{j=2}^n (f(P_{j-1} \cup \{x_j\}) - f(P_{j-1}) - f(\{x_j\}))$; expanding each marginal jump across earlier prefixes produces exactly $\binom{n}{2}$ 2-face curls, so averaging guarantees a hotspot curl $\ge G(N)/\binom{n}{2}$.

## Prior Art & Exact Scope

- **Cooperative game theory, Harsanyi dividends, and the selectope:** L. S. Shapley (1953, *Ann. Math. Stud.* 28, 307–317); J. C. Harsanyi (1963, *Int. Econ. Rev.* 4(2), 194–220); P. L. Hammer, U. N. Peled & S. Sorensen (1977, *Cahiers CERO* 19, 159–176); P. L. Hammer & R. Holzman (1992, *ZOR* 36, 3–21); M. Grabisch & M. Roubens (1999, *Int. J. Game Theory* 28, 547–565); J. Derks, H. Haller & H. Peters (2000, *Int. J. Game Theory* 29(1), 23–38).
- **Machine-learning feature attribution:** S. M. Lundberg & S.-I. Lee (2017, *NeurIPS*, SHAP); M. Sundararajan & A. Najmi (2020, *ICML*).

**Exact scope.** All results apply to arbitrary finite set functions $f : 2^N \to \mathbb{R}$. The $L^2$/$L^\infty$ unfaithfulness floors and selectope widths constrain purely additive surrogates $g(U) = c + \sum_{i \in U} a_i$ (including Shapley/SHAP), not higher-order ($k \ge 2$) interaction surrogates or Monte Carlo estimator variance. Part V gives exact worst-case contrast intervals under deterministic $\ell^1$ budgets and finite convex error hulls rather than statistical confidence intervals.

## Research Context

Motivated by the failure of purely additive component attributions (including Shapley/SHAP values and single-component knockouts) whenever multi-component interaction curl is nonzero—demonstrated empirically on `Qwen2.5-72B` refusal ($\sim 200$-neuron sparse circuit where no single-MLP removal stops refusal because margin $+22$ far exceeds any single carrier) and `GPT-2` scaling ($124\text{M} \to 1.5\text{B}$, where exact-fan collateral correlation stays $1.0000$ while correlational proxies fall $0.73 \to 0.58$). The theorems prove the exact gauge-artifact interval, show that the shared-carrier reconciliation gap equals the exact order-$\ge 2$ Möbius sum, and establish simultaneous $L^\infty$ ($|\mathrm{curl}|/4$) and $L^2$ ($\mathrm{curl}^2/4$) unfaithfulness floors for all additive attributions.

## Map to the Lean File

All declarations live in [MobiusHarsanyiAttributionAndSharedResponseReconciliation.lean](./MobiusHarsanyiAttributionAndSharedResponseReconciliation.lean).

| Mathematical Result | Lean Declaration(s) |
| :--- | :--- |
| Möbius–Harsanyi inversion, uniqueness, and 2-face fan expansion | `mobius_harsanyi_inversion`, `mobius_harsanyi_unique`, `twoFaceCurl_eq_sum_mobiusSynergy` |
| Lower-order error floor & coalition sharing-rule interval `iff` | `mobiusSynergy_lower_order_corner_error`, `gauge_member_range_iff`, `gauge_positive_iff`, `gauge_negative_iff` |
| 2-face Hodge bridge, flatness equivalence, and Shapley axioms | `twoFaceCurl_eq_squareCycle_residue`, `synergy_zero_iff_all_2faces_flat`, `shapley_efficiency`, `shapley_linear`, `shapley_dummy`, `shapley_symmetry_perm` |
| Sharp $L^2$ ($R^2/4$), $L^\infty$ ($|R|/4$), and marginal ($|R|/2$) unfaithfulness floors | `additive_attribution_twoFace_l2_floor`, `additive_attribution_twoFace_linf_floor`, `additive_attribution_twoFace_floors_attained`, `shapley_unfaithful_of_nonzero_curl` |
| Selectope interval, five-way player-local collapse, and 3-player witness | `harsanyiSelectope_mem_iff`, `selectopeWidth_eq_sum_abs`, `player_local_selectope_collapse_iff_higher_dividends_zero`, `universal_selectope_collapse_iff_additive`, `partialCollapseWitness` |
| Shared-response gap, $\binom{n}{2}$ curl telescoping, hotspots, and adversary | `response_gap_eq_higher`, `response_gap_univ_zero_iff_simultaneous_min`, `gap_eq_sum_telescoping_twoFaceCurl`, `response_positive_gap_forces_positive_twoFaceCurl_hotspot`, `zeroUnivGapAdversary`, `negative_dividend_with_positive_gap` |
| Partial-observation & polyhedral-error Shapley contrast strong duality | `signed_partial_shapley_max`, `signed_partial_shapley_min`, `affine_farkas`, `arbitrary_coalition_contrast`, `polyhedral_error_shapley_dual` |
