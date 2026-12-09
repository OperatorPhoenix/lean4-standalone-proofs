# Radial Normalization Collapse, Visible Quadratic Tomography, and Sharp Fixed-Line Probe Design

## Problem & Main Results

Two recurring problems arise when probing bias-free normalized neural blocks: how stacked positive-offset radial normalizations compose and identify their parameters, and how many finite probes are needed to recover a symmetric quadratic operator through either a linear normalization map or a radial denominator. This standalone file proves four interconnected sets of exact laws:

1. **Multi-stage radial normalization collapse and all-input uniqueness.**
   - Interleaving any finite stack of positive-offset radial normalizations $\nu_{D,\varepsilon}(x) = x / \sqrt{\varepsilon + \|x\|^2/D}$ with linear maps collapses into a single `RadialForm`
     $$f(x) = \frac{A x}{\sqrt{c + Q(x)}},$$
     where $A$ is linear, $c > 0$, and $Q$ is a nonnegative quadratic form. Under composition, $(g \circ f)$ composes the linear numerators, multiplies the positive offsets, and updates the quadratic denominator to $c_g Q_f + Q_g \circ A_f$.
   - Fixing the scale gauge $c = 1$, all-input equality $(1 + Q(x))^{-1/2} A x = (1 + R(x))^{-1/2} B x$ forces $A = B$, and whenever $A \neq 0$, forces $Q = R$ everywhere—including on $\ker A$.

2. **Finite antipodal quadratic tomography and adaptive scalar GLU lower bound.**
   - Evaluating $x^\top H x$ on the $\binom{n + 1}{2}$ unordered basis-pair sums $e_i + e_j$ ($i \le j$) uniquely reconstructs any symmetric matrix $H \in \mathbb{R}^{n \times n}$. Conversely, any strictly smaller fixed list of $k < \binom{n + 1}{2}$ probe vectors leaves a nonzero symmetric matrix $H$ with $p_t^\top H p_t = 0$ for all $t$.
   - For the scalar antipodal oracle $x \mapsto \mathbf{1}^\top(\mathrm{GLU}(x) + \mathrm{GLU}(-x))$ of a bias-free unit-sum GLU block ($\psi(z) + \psi(-z) = 1$), every deterministic adaptive query policy using $k < \binom{n + 1}{2}$ queries returns an all-zero transcript on some nonzero model whose quadratic form does not vanish identically.

3. **Visible-range pullback recovery and exact surjectivity boundary.**
   - Through a known, possibly singular linear normalization map $T : E \to E$ (such as $\Gamma \circ C$ in Pre-RMSNorm or Pre-LayerNorm), finite pair-sum reads at $p_i + p_j$ where $\{T(p_i)\}$ spans $\operatorname{range} T$ identify the visible bilinear pullback $(x, y) \mapsto \langle T x, H(T y) \rangle$ identically—even when $T$ is singular and the transformed probes are linearly dependent. This lifts directly to scalar antipodal reads of bias-free Pre-Norm GLU residual blocks.
   - Any nonzero vector $z \perp \operatorname{range} T$ produces a rank-one symmetric operator $u \mapsto \langle z, u \rangle z$ that is invisible on all inputs yet nonzero at $z$. In finite dimension, all-input visible quadratic reads identify every symmetric ambient operator if and only if $T$ is surjective.

4. **Two-radius inversion, mixed complement equivalence, and sharp fixed-line probe design.**
   - Along any visible ray ($A v \neq 0$) of a unit-offset radial map $f(x) = (1 + Q(x))^{-1/2} A x$, measuring $u = \|f(v)\|^2$ and $w = \|f(2v)\|^2$ yields $u < w$ together with the closed-form inversion
     $$Q(v) = \frac{4u - w}{4(w - u)}, \qquad A v = \sqrt{\frac{3w}{4(w - u)}}\, f(v).$$
   - Because probes on $\ker A$ hide $Q$, finite-roster recovery from $t \in \{1, 2\}$ reduces to recovering $Q$ after arbitrary linear hyperplane erasure. In $\mathbb{R}^d$ ($d > 0$), a fixed roster $v_1, \dots, v_m \in \mathbb{R}^d$ identifies every nonzero-numerator unit-offset positive-semidefinite (PSD) radial model **if and only if** it satisfies the mixed complement property: for every split $(S, S^c)$ of $\{1, \dots, m\}$, either $\{v_i : i \in S\}$ spans $\mathbb{R}^d$ linearly or $\{v_i : i \in S^c\}$ separates all symmetric $d \times d$ matrices quadratically.
   - An identifying fixed-line roster of size $m$ exists **if and only if**
     $$m \ge \binom{d + 1}{2} + d - 1.$$
     For every $m < \binom{d + 1}{2} + d - 1$, an explicit pair of distinct PSD symmetric matrices $(H, K)$ with a shared nonzero scalar numerator produces identical outputs at **every** radius $t \in \mathbb{R}$ on every chosen line. At or above the threshold, any $m$ distinct positive Sidon-power directions $v_i = (t_i^{2^0}, t_i^{2^1}, \dots, t_i^{2^{d-1}})$ ($t_i > 0$) achieve exact identification using only two radii $t \in \{1, 2\}$ per line.

## How the Proof Works

**Radial collapse and kernel bridging.** Composing two radial scales uses the radical identity $\sqrt{b + a^{-1} r}\,\sqrt{a} = \sqrt{ba + r}$ ($a, b > 0, r \ge 0$), turning an arbitrary finite stack into one `RadialForm` by list induction. For all-input uniqueness, comparing squared norms at $x$ and $2x$ gives $\|Ax\|^2 = \|Bx\|^2$ and hence $Q(x) = R(x)$ wherever $Ax \neq 0$; for $x \in \ker A$, picking any $y$ with $Ay \neq 0$ ensures $A(x \pm y) \neq 0$, so the quadratic parallelogram identity $Q(x + y) + Q(x - y) = 2Q(x) + 2Q(y)$ forces $Q(x) = R(x)$ on $\ker A$ as well.

**Visible quadratic tomography and adaptive barrier.** Mapping symmetric-matrix entries indexed by $\operatorname{Sym}^2(\operatorname{Fin} n)$ (dimension $\binom{n + 1}{2}$) to $k$ scalar evaluations is a linear map; whenever $k < \binom{n + 1}{2}$, rank-nullity yields a nonzero symmetric matrix vanishing at all $k$ points. For a deterministic adaptive GLU policy, following its all-zero response history fixes $k$ query points in advance, so the same kernel matrix generates an all-zero transcript while remaining nonzero on some off-schedule input by polarization uniqueness. For a singular map $T$, bilinear polarization recovers $\langle T(p_i), H(T(p_j)) \rangle$ from the pair sums $p_i + p_j$, and `Submodule.span_induction₂` extends equality to all pairs in $\operatorname{range} T$.

**Sharp fixed-line threshold via PSD lifting and Descartes' rule of signs.**
- *Lower bound ($m < \binom{d + 1}{2} + d - 1$):* Choose a subset $S$ of size $\min(m, d - 1) < d$ and pick a nonzero $a \in \mathbb{R}^d$ orthogonal to $\{v_i : i \in S\}$, so $a \cdot (t v_i) = 0$ masks the denominator on $S$ at every radius $t$. The complement $S^c$ has fewer than $\binom{d + 1}{2}$ probes, leaving a nonzero symmetric $J$ vanishing quadratically on $S^c$. Forming the Gram pair $H = (I + J)^\top(I + J)$ and $K = (I - J)^\top(I - J)$ gives distinct PSD symmetric matrices with $H - K = 4J$, keeping both candidate radial models physical while matching identically at every radius on every line.
- *Upper bound ($m \ge \binom{d + 1}{2} + d - 1$):* Take $v_i = (t_i^{2^0}, \dots, t_i^{2^{d-1}})$ with distinct $t_i > 0$. Because binary addition is injective on unordered pairs $\{2^i + 2^j : i \le j\}$, any linear form $v(t) \cdot w$ has at most $d$ monomial terms and any quadratic form $v(t)^\top H v(t)$ has at most $\binom{d + 1}{2}$ distinct monomial terms. By Descartes' rule of signs (`Polynomial.roots_countP_pos_le_signVariations`), a nonzero real polynomial with $r$ monomials has at most $r - 1$ sign variations and therefore at most $r - 1$ positive roots. Hence every $d$-subset of probes separates linear forms and every $\binom{d + 1}{2}$-subset separates symmetric matrices, establishing `MixedComplement` for every split $(S, S^c)$.

## Prior Art & Exact Scope

- **Descartes' rule of signs and Sidon exponent sets:** R. Descartes (1637, *La Géométrie*); S. Sidon (1932, *Math. Ann.* 106:536–539).
- **Complement property for masked quadratic recovery:** R. Balan, P. Casazza & D. Edidin (2006, *Appl. Comput. Harmon. Anal.* 20(3):345–356).
- **Normalized gated MLPs and bilinear interaction operators:** B. Zhang & R. Sennrich (2019, *NeurIPS*); N. Shazeer (2020, arXiv:2002.05202); M. T. Pearce, T. Dooms, A. Rigg, J. M. Oramas & L. Sharkey (2025, *ICLR*).
- **Provenance:** `Conditional Reduction / Cross-Domain Bridge` + `Exact Sharpening / Boundary Counterexample`.
- **Exact scope:** Radial collapse and Pre-Norm antipodal tomography assume strictly positive denominator offsets ($\varepsilon > 0$ or $c > 0$), zero additive bias, and unit-sum gates ($\psi(z) + \psi(-z) = 1$). Uniqueness and fixed-line identification fix the positive scale gauge $c = 1$ and require a nonzero numerator ($A \neq 0$). The sharp threshold $\binom{d + 1}{2} + d - 1$ governs non-adaptive fixed-line probe rosters for scalar PSD radial models; adaptive line selection, higher-rank vector outputs, and numerical conditioning of high-degree Sidon powers $t^{2^j}$ under finite-precision or noisy measurements are outside the scope of these theorems.

## Research Context

This formalization studies the exact query-complexity and identifiability limits of probing bias-free normalized linear stacks and Pre-Norm gated MLP blocks without access to internal hidden weights. In Pre-RMSNorm and Pre-LayerNorm architectures, radial normalization couples linear projections into quadratic denominators, while antipodal probing of unit-sum GLU blocks exposes a symmetric quadratic operator restricted to the normalization image $\operatorname{range}(\Gamma \circ C)$. The theorems here pinpoint both the exact algebraic collapse of multi-stage radial stacks and the minimum finite probe budgets required—whether probing visible quadratic operators directly ($\binom{n+1}{2}$) or jointly recovering a linear numerator and a PSD radial denominator along fixed lines ($\binom{d+1}{2} + d - 1$).

## Map to the Lean File

All declarations live in [RadialNormalizationCollapseAndVisibleQuadraticTomography.lean](./RadialNormalizationCollapseAndVisibleQuadraticTomography.lean).

| Mathematical Result | Lean Declaration(s) |
| :--- | :--- |
| Positive-offset radial normalization & unit-sum GLU antipodal collapse primitives | `normScale`, `normVec`, `UnitSumGate`, `glu_even_eq_bilinear`, `gluMatrix_even_eq_bilinear`, `prenorm_glu_residual_antipodal_collapse`, `bilinearOp`, `bilinearOp_isSymmetric`, `inner_prenorm_antipodal_eq_bilinearOp` |
| Multi-stage radial normalization collapse & finite stack algebra | `two_normalized_linear_stages`, `RadialForm`, `RadialForm.comp`, `RadialForm.eval_comp`, `RadialForm.stack`, `RadialForm.eval_stack`, `normLinear`, `normLinear_eval` |
| All-input uniqueness of unit-offset radial realizations (including on $\ker A$) | `radial_realization_unique` |
| Basis-pair matrix recovery, undersized invisibility & adaptive GLU scalar lower bound | `pairProbe`, `symmetric_matrix_eq_iff_pair_reads`, `exists_invisible_symmetric_matrix`, `scalar_glu_even_eq_quadratic`, `adaptive_scalar_glu_lower_bound` |
| Visible bilinear pullback recovery, Pre-Norm GLU reads & surjectivity `iff` | `finite_visible_pullback_iff`, `prenormRead`, `finite_prenorm_reads_iff_visible_quadratic`, `orthogonal_direction_invisible`, `ambient_identifiability_iff_surjective` |
| Two-radius algebraic inversion & hyperplane-erasure recovery | `read`, `read_eq_eval`, `read_eq_zero_iff`, `two_radius_reconstruction`, `hyperplane_erasure_recovery` |
| Mixed complement equivalence & all-radius PSD ambiguity below threshold | `MixedComplement`, `Identifies`, `mixed_complement_iff_identifies`, `undersized_fixed_lines_psd_ambiguity` |
| Sidon-power probe design via Descartes' rule & sharp $\binom{d+1}{2} + d - 1$ threshold | `sidonDirection`, `positive_sidon_direction_design`, `sidon_identifies`, `exists_identifying_design_iff` |
