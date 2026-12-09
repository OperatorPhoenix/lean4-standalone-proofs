# Coalgebraic Bisimulation Quotients, Kalman Observability, and Switched Hankel Realization

## Problem & Main Results

Minimizing a dynamical system by identifying states with identical observable futures is the common thread linking finite-state Moore/Myhill–Nerode minimization, coalgebraic bisimulation, continuous-state Kalman observability, and Hankel-rank realization of switched linear systems. This unit formalizes all four in one self-contained framework:

1. **Choice-free coalgebraic bisimulation quotient and right-adjoint future closure.**
   - For any typed deterministic transition system (`DeterministicSystem`), finite-horizon depth signatures induce a descending equivalence tower converging to the maximal sound future congruence (`FutureEquivalent`, `futureEquivalent_iff_step`, `soundCongruence_le_futureEquivalent`).
   - Quotienting by complete futures produces a future-separated minimal realization (`crystalSystem`, `crystalSystem_futureSeparated`) that is canonically isomorphic to the realized signature range (`crystalSignatureEquiv`), satisfies a terminal universal property among effective quotients (`crystal_terminal_effective_quotient`), and forms a right adjoint `futureClosure` preserving arbitrary structural meets (`inclusion_le_iff_le_futureClosure`, `futureClosure_meet`).

2. **Idempotent category-theoretic reflection, product minimization, and exponential horizon gap.**
   - Minimization packages into an idempotent functor and natural isomorphism (`crystalFunctor`, `crystalIdempotentNatIso`) satisfying exact finite-carrier Moore/Hopcroft stabilization bounds (`finite_carrier_moore_bound`, `finite_carrier_moore_bound_of_obs_split`, `moore_bound_tight`).
   - Product systems minimize componentwise (`prodCrystalSystemIso`) and stabilize at the maximum component horizon $\max_i h_i$ rather than the product state count $\prod_i N_i - 1$ (`prodSystem_stabilizes_at_max`, `exponential_product_horizon_gap`).

3. **Continuous-state Kalman observability, Cayley–Hamilton collapse, and horizon-1 Householder law.**
   - Embedding any linear state-space model $(A, C)$ over an arbitrary commutative ring $K$ (including continuous $\mathbb{R}^d$) collapses observability at the degree of any monic annihilator of $A$ (`monic_annihilator_obs_collapse`), giving Cayley–Hamilton depth-$d - 1$ collapse (`cayley_hamilton_obs_collapse`, `ssm_horizon_dim_sub_one_sharp`) and an exact isomorphism between the coalgebraic quotient and the Kalman observability quotient $\mathbb{R}^d / \mathcal{U}$ (`ssm_crystal_equiv_obsQuotient`, `ssm_futureSeparated_iff_obsMatrix_rank_eq_dim`).
   - Every rank-1 generalized Householder / Gated DeltaNet transition $A = \alpha(I - \beta k k^\top)$ satisfies a universal degree-2 monic annihilator (`deltaTransitionMatrix_quadratic_annihilator`), forcing dimension-independent horizon-1 observability collapse (`householder_ssm_stabilizes_at_one`, `householder_horizon_one_sharp`).

4. **Switched linear Hankel realization and finite shift-block identification certificates.**
   - A formal word series admits a width-$r$ switched linear realization if and only if its Hankel continuation row space has dimension $\le r$ (`realizes_iff_hankel_finrank`), with dimension-bounded witnessing words (`exists_short_nonzero_word`), invertible Hankel minor width lower bounds (`width_ge_of_invertible_block`), and full-language identification from one-letter shifted Hankel blocks (`similarity_of_shifted_blocks`, `response_eq_of_shifted_blocks`).

## How the Proof Works

In the coalgebraic setting, identifying states by their complete finite-horizon signature tree avoids the axiom of choice completely: two states have the same signature if and only if they agree in the maximal sound congruence `FutureEquivalent`, and one-step stability immediately transfers finite-carrier partition refinement to the exact Moore bound $N - c_0$. For products of $k$ systems of size $N_i$, two product states differ on some future word if and only if at least one coordinate differs, so distinguishability horizon is $\max_i (N_i - 1)$ even though the product carrier has $\prod_i N_i$ states.

Over continuous state spaces $\mathbb{R}^d$, Cayley–Hamilton expresses $A^d$ as a linear combination of $I, A, \dots, A^{d-1}$, so $\ker(C A^t)$ for all $t \ge d$ already contains $\bigcap_{t < d} \ker(C A^t)$. For rank-1 Householder transitions $A = \alpha(I - \beta k k^\top)$, $A$ acts as $\alpha$ on $k^\perp$ and as $\alpha(1 - \beta\|k\|^2)$ on $\mathrm{span}\{k\}$, obeying the universal quadratic annihilator
$$(A - \alpha I)\bigl(A - \alpha(1 - \beta\|k\|^2) I\bigr) = 0$$
identically, which collapses the entire observability tower at depth $1$ regardless of state dimension $d$.

For switched linear systems over an alphabet $\Sigma$, the Hankel matrix $H_{u, v} = f(uv)$ has row rank at most $r$ if and only if the continuation functionals lie in an $r$-dimensional subspace; selecting an invertible $r \times r$ minor $(P, S)$ reconstructs every transition matrix $M_a$ directly from the one-letter shifted blocks $H_{P a, S}$.

**Worked sharpness witnesses.**
- *Exponential product horizon gap (`exponential_product_horizon_gap`):* taking the product of $k$ delay-line automata of size $N$ creates $N^k$ reachable states, yet complete behavioral minimization finishes in $N - 1$ steps instead of $N^k - 1$.
- *Sharp linear & Householder horizons (`ssm_horizon_dim_sub_one_sharp`, `householder_horizon_one_sharp`):* a $d \times d$ nilpotent shift chain delays observability to exact depth $d - 1$, whereas a rank-1 Householder matrix needs depth $1$ and never depth $2$.

## Prior Art & Exact Scope

- **Automata minimization and coalgebra:** E. F. Moore (1956); J. Myhill (1957); A. Nerode (*Proc. AMS* 9(4), 1958); J. J. M. M. Rutten (*Theor. Comput. Sci.* 249(1), 2000).
- **Kalman observability, Hankel realization, and DeltaNet:** R. E. Kalman (*IFAC 1960*); J. W. Carlyle & A. Paz (*JCSS* 5(1), 1971); M. Fliess (*JMPA* 53, 1974); S. Kiefer (arXiv:2009.01217, 2020); S. Yang, J. Kautz & A. Hatamizadeh (ICLR 2025).
- **Provenance:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample` + `Conditional Reduction / Cross-Domain Bridge`.
- **Exact scope:** Parts I–IV apply to deterministic typed transition systems (no nondeterministic/probabilistic bisimulation or algorithmic Hopcroft time-complexity bounds). Parts V–VI apply to exact finite-dimensional linear and switched linear systems; nonlinear recurrent activations and observation noise are outside scope.

## Research Context

Pure theoretical / structural result (no empirical model run); developed as the core behavioral-minimization spine unifying choice-free Myhill–Nerode / Moore coalgebraic reflection, exponential product-horizon collapse ($\max_i(N_i - 1)$ vs. $\prod_i N_i - 1$), continuous-state Kalman observability collapse at depth $d - 1$ via Cayley–Hamilton, and finite/switched Hankel realization certificates.

## Map to the Lean File

All declarations live in [CoalgebraicBisimulationAndObservabilityQuotient.lean](./CoalgebraicBisimulationAndObservabilityQuotient.lean).

| Mathematical Claim | Lean Declaration(s) |
|---|---|
| Future congruence, choice-free behavioral quotient & terminal property | `FutureEquivalent`, `futureEquivalent_iff_step`, `crystalSystem`, `crystalSystem_futureSeparated`, `crystalSignatureEquiv`, `crystal_terminal_effective_quotient` |
| Right-adjoint future closure & arbitrary structural meet preservation | `futureClosure`, `inclusion_le_iff_le_futureClosure`, `completeFutureCongruence_eq_futureClosure_present`, `futureClosure_meet` |
| Idempotent functor, Moore bounds, exact products & exponential gap | `crystalFunctor`, `crystalIdempotentNatIso`, `finite_carrier_moore_bound`, `moore_bound_tight`, `prodCrystalSystemIso`, `prodSystem_stabilizes_at_max`, `exponential_product_horizon_gap` |
| Cayley–Hamilton Kalman observability & horizon-1 Householder collapse | `monic_annihilator_obs_collapse`, `cayley_hamilton_obs_collapse`, `ssm_horizon_dim_sub_one_sharp`, `ssm_crystal_equiv_obsQuotient`, `ssm_futureSeparated_iff_obsMatrix_rank_eq_dim`, `deltaTransitionMatrix_quadratic_annihilator`, `householder_ssm_stabilizes_at_one`, `householder_horizon_one_sharp` |
| Carlyle–Paz–Fliess Hankel realization & shifted-block identification | `realizes_iff_hankel_finrank`, `exists_short_nonzero_word`, `width_ge_of_invertible_block`, `similarity_of_shifted_blocks`, `response_eq_of_shifted_blocks`, `exists_short_invertible_block` |
