# Yakubovich's S-Lemma, Finsler's Lemma, Calabi's Theorem, and Trust-Region Exactness

## Problem & Main Results

Quadratic certification—deciding whether one quadratic function $f$ stays nonnegative whenever another quadratic constraint $g \ge 0$ holds, or whether two quadratic forms share a common nonzero zero—underpins trust-region optimization, quadratic readout ball verification, and multi-contrast null-cone steering. When is a single real Lagrange multiplier lossless, when does finite dimensionality matter, and exactly where do the theorems break?

1. **Infinite-dimensional S-Lemma and non-strict Yuan alternative.** On any real vector space $V$ (without assuming finite dimension), if $g(x) = Q_g(x) + \ell_g(x) + c_g$ satisfies Slater's strict feasibility condition $g(x_0) > 0$, then $g(x) \ge 0 \implies f(x) \ge 0$ holds if and only if there exists $\lambda \ge 0$ such that $f - \lambda g \ge 0$ everywhere (`s_lemma`, `s_lemma_homogeneous`, `s_lemma_zero_gap`). For two quadratic forms on any real space, $\max(f(x), g(x)) \ge 0$ everywhere if and only if some nonzero nonnegative combination $a f + b g \ge 0$ (`yuan_nonstrict`).

2. **Finite-dimensional Finsler, strict Yuan, and Calabi ($\dim \ge 3$).** On finite-dimensional real spaces, $f > 0$ on $\{x \neq 0 : g(x) = 0\}$ implies $f + \mu g \succ 0$ for some $\mu \in \mathbb{R}$ (`finsler_lemma`), and $f(x) > 0 \lor g(x) > 0$ on $V \setminus \{0\}$ implies $a f + b g \succ 0$ for some $a, b \ge 0$ (`yuan_alternative`, `s_lemma_strict`). When $\dim V \ge 3$, two quadratic forms have no common nonzero zero if and only if some real combination $a f + b g$ is positive definite (`calabi`).

3. **Ball readouts, trust-region optimality, two-contrast converses, and SOS completeness.** Applying the inhomogeneous S-lemma to a Euclidean ball yields an exact zero-gap threshold `iff` for quadratic readouts (`quadReadout_ball_threshold_iff`) and the Gay–Moré–Sorensen characterization of trust-region minimizers (`trust_region_isMinOn_iff`). Pairing Finsler and Calabi yields exact `iff` converses for two-contrast Sylvester obstructions and all-$\alpha$ steering (`two_contrast_null_cone_iff`, `two_contrast_all_alpha_steering_iff`), and proves sum-of-squares certificate completeness for one quadratic constraint and finite-gain sectors (`one_constraint_certificate_complete`, `sector_certificate_complete`).

4. **Sharp boundary counterexamples for every dropped hypothesis.** Every structural hypothesis—Slater's point, single constraint, strictness in Finsler, $\dim V \ge 3$ in Calabi, two-form cap, symmetry, positive radius/gain, and finite dimensionality—is proved strictly necessary by explicit Lean counterexamples.

## How the Proof Works

Classical proofs of the S-lemma invoke Dines's joint-range convexity theorem and hyperplane separation in finite dimensions. This file replaces both with a single elementary **two-root inequality** (`two_point_scalar`, `two_point_nonneg`): if $g(x) < 0 < g(y)$, the quadratic $q(t) = g(x + t y)$ has two real roots $t_1 < 0 < t_2$, and evaluating $f(x + t_i y) \ge 0$ at whichever root has the favorable sign on the cross term immediately forces $g(y) f(x) - f(y) g(x) \ge 0$. Dividing by $-g(x) g(y) > 0$ separates the ratios $f(y)/g(y)$ above $f(x)/g(x)$, so any scalar $\lambda$ between $\sup_{g<0} f/g$ and $\inf_{g>0} f/g$ satisfies $f - \lambda g \ge 0$ on all of $V$—with no compactness or finite-dimension assumption. Homogenization (`homogenize`) lifts this directly to inhomogeneous quadratics. Finite-dimensional compactness of the unit sphere enters only for strict definiteness (`finsler_lemma`, `yuan_alternative`, `calabi`).

**Three sharp boundary witnesses:**

- **Calabi fails in dimension 2 (`calabi_fails_dim_two`, `two_contrast_null_cone_fails_dim_two`):** On $\mathbb{R}^2$, take $f(x_0, x_1) = x_0^2 - x_1^2$ and $g(x_0, x_1) = x_0 x_1$. Setting $f = g = 0$ forces $x_0^4 = x_0^2 x_1^2 = (x_0 x_1)^2 = 0$, hence $x = 0$ (no common nonzero zero). Yet any combination $a f + b g$ evaluates to $+a$ at $(1, 0)$ and $-a$ at $(0, 1)$, so $a f + b g$ can never be positive definite. Appending $h(x) = x_2^2$ on $\mathbb{R}^3$ yields `calabi_fails_three_forms`.

- **Infinite-dimensional failure of Finsler, strict S-lemma, Yuan, Calabi, and SOS completeness (`finsler_lemma_fails_infinite_dim`, `s_lemma_strict_fails_infinite_dim`, `calabi_fails_infinite_dim`, `one_constraint_certificate_fails_infinite_dim`):** On the finitely supported sequence space $\mathbb{N} \to_0 \mathbb{R}$, define
  $$f(x) = 2 x_0 \sum_{i \ge 0} x_i - x_0^2, \qquad g(x) = \sum_{i \ge 1} \frac{1}{i} x_i^2.$$
  Since $g(x) \ge 0$ vanishes only on the line $\mathbb{R} e_0$, every nonzero $x$ with $g(x) = 0$ (or $-g(x) \ge 0$) satisfies $f(x) = x_0^2 > 0$. Yet no $\mu \in \mathbb{R}$ makes $f + \mu g$ positive definite: if $\mu \le 0$, evaluating at $e_1$ gives $\mu \le 0$; if $\mu > 0$, choosing an integer $n > \mu$ and evaluating at $e_0 - e_n$ gives $f(e_0 - e_n) + \mu g(e_0 - e_n) = -1 + \mu / n < 0$.

- **Slater point and single-constraint limits (`s_lemma_slater_needed`, `s_procedure_two_constraints_lossy`):** Without a strict Slater point $g(x_0) > 0$, even homogeneous nonnegativity can fail to admit a multiplier; and with two quadratic constraints simultaneously, the linear S-procedure can be strictly lossy even when a common Slater point exists.

## Prior Art & Exact Scope

**Attribution.** Finsler's lemma is from Finsler (*Comment. Math. Helv.* 1937); Calabi's $\dim \ge 3$ theorem is from Calabi (*Proc. AMS* 1964); the S-lemma is due to Yakubovich (*Vestnik Leningrad Univ.* 1971); Yuan's alternative is from Yuan (*Math. Programming* 1990); trust-region optimality is due to Gay (*SIAM J. Sci. Stat. Comput.* 1981) and Moré & Sorensen (*SIAM J. Sci. Stat. Comput.* 1983); Pólik & Terlaky (*SIAM Review* 2007) survey the S-lemma and elementary two-root proofs.

**Exact scope.** The non-strict S-lemma requires a Slater point (`s_lemma_slater_needed`, `s_lemma_homogeneous_slater_needed`) and fails for two simultaneous constraints even with a common Slater point (`s_procedure_two_constraints_lossy`). Strict definiteness theorems (`finsler_lemma`, `yuan_alternative`, `s_lemma_strict`, `one_constraint_certificate_complete`) require finite dimensionality, and `calabi` requires $\dim V \ge 3$ and two forms. Existence of multipliers and SOS decompositions is nonconstructive; `trust_region_isMinOn_iff` characterizes minimizers without asserting that a minimizer is attained on an infinite-dimensional ball.

## Research Context

Pure theoretical / structural result (no empirical model run); developed as the exact quadratic-optimization foundation determining when a weight edit or activation perturbation can simultaneously preserve two quadratic neural responses (via Yakubovich's S-Lemma, Finsler's Lemma, Yuan's Alternative, and Calabi's joint convexity theorem), including explicit infinite-dimensional counterexamples showing where single-constraint certificates break down.

## Map to the Lean File

All results are mechanized in [SLemmaFinslerAndCalabiQuadraticConvexity.lean](./SLemmaFinslerAndCalabiQuadraticConvexity.lean) (`0 sorry`, standard Lean axioms only).

| Mathematical claim | Verified Lean declaration(s) |
|---|---|
| Two-root inequality & infinite-dim non-strict S-lemma / Yuan | `two_point_scalar`, `two_point_nonneg`, `s_lemma_homogeneous`, `s_lemma`, `s_lemma_zero_gap`, `yuan_nonstrict` |
| Finite-dim Finsler, strict Yuan, strict S-lemma & Calabi ($\dim \ge 3$) | `finsler_lemma`, `yuan_alternative`, `s_lemma_strict`, `calabi_common_zero`, `calabi` |
| Ball readout exact threshold & trust-region optimality | `quadReadout_ball_threshold_iff`, `trust_region_isMinOn_iff`, `trust_region_fails_without_symmetry`, `ball_threshold_fails_zero_radius` |
| Two-contrast Sylvester converses & all-$\alpha$ steering iff | `two_contrast_s_lemma_iff`, `two_contrast_finsler_iff`, `two_contrast_nonneg_cone_iff`, `two_contrast_null_cone_iff`, `two_contrast_all_alpha_steering_iff` |
| One-constraint & sector SOS certificate completeness | `psd_sum_squares`, `one_constraint_certificate_exact`, `one_constraint_certificate_complete`, `sector_certificate_complete`, `sector_certificate_fails_zero_gain` |
| Calabi dimension-2, 3-form, Slater & two-constraint counterexamples | `calabi_fails_dim_two`, `calabi_fails_three_forms`, `two_contrast_null_cone_fails_dim_two`, `s_lemma_slater_needed`, `s_procedure_two_constraints_lossy`, `finsler_nonstrict_fails`, `yuan_fails_for_three_forms` |
| Infinite-dimensional failures on `ℕ →₀ ℝ` | `finsler_lemma_fails_infinite_dim`, `yuan_alternative_fails_infinite_dim`, `s_lemma_strict_fails_infinite_dim`, `calabi_fails_infinite_dim`, `one_constraint_certificate_fails_of_not_finiteDimensional`, `one_constraint_certificate_fails_infinite_dim` |
