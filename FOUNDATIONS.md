# Foundations

This repository is a library of standalone Lean 4 (`v4.32.1`, Mathlib) proofs spanning mechanistic interpretability, model editing and safety, floating-point verification, optimization, automata, discrete Hodge theory, combinatorial topology, cross-field bridges, and a late-stage number theory branch. Every `.lean` file compiles on its own with `import Mathlib` only, `0 sorry`, and Lean's three standard axioms (`Classical.choice`, `Quot.sound`, `propext`).

The topics look disparate at first glance. A single mathematical habit connects them.

---

## 1. Exact Invariants and Named Obstructions

A trained neural layer, an IEEE-754 floating-point format, a weighted directed graph, and a polynomial ring share one property: each is a deterministic algebraic object. Given the weights, the bit format, the edge weights, or the polynomial coefficients, the forward map is fixed.

The usual instinct in machine learning and numerical analysis is to replace that object with a statistical summary, a learned surrogate, or a loose convex relaxation. Sometimes a relaxation is the right tool. Often it hides the exact mechanism behind approximation slack: when a summary stops improving or a relaxation returns "unknown," you cannot tell whether the underlying property failed or the surrogate blurred it out.

The proofs here take the opposite route. Start from the exact equations of the finite system and decompose them until the remainder is identically zero:

$$f(x) \;=\; \sum_i c_i(x) \;+\; r(x), \qquad r(x) \equiv 0.$$

Because $r(x) \equiv 0$ is an algebraic identity rather than a fit, closure is its own check. When an identity refuses to close, the obstruction is not statistical noise; it is a mathematical object with a name.

- In gated MLPs, summing $B(x) + B(-x)$ annihilates the skip connection, the activation nonlinearity, and the normalization square root at once; dropping zero bias leaves an explicit odd-gate residual, and dropping pairwise orthogonality turns an indefinite quadratic form into $3 I_2 \succ 0$.
- In IEEE-754 arithmetic, a linear system with positive real slack can have zero `binary32` solutions because the discrete rounding lattice contracts faster than an outward-rounded interval box can see.
- On graphs, coalitions, and covers, an additive potential exists if and only if every cycle residue vanishes; when a cycle residue $R$ is nonzero, discrete Hodge theory converts $R$ into an exact $L^2$ and $L^\infty$ lower bound on every additive approximation.
- In arithmetic, replacing polynomial differentiation with a $p$-derivation leaves a Witt carry 2-cocycle in $H^2(\mathbb{F}_p, \mathbb{F}_p)$ and drops zero multiplicity at every prime $q \neq p$.

Exactness always names a grain. Closing an identity at one scale (say, a single bias-free Pre-Norm block or a single rounding envelope) does not discharge the next scale (arbitrary biased multi-layer networks or a particular hardware reduction tree). For that reason, almost every positive theorem in this library is paired with a minimal counterexample or sharp boundary witness marking where the hypotheses stop holding.

---

## 2. Four Five-Minute Footholds

Each example below can be checked on scratch paper in five minutes and links directly to the standalone Lean file that mechanizes it.

### 2.1 Mechanistic Interpretability and Gated-MLP Exact Algebra

Consider a bias-free Pre-Norm gated MLP residual block (Shazeer 2020), the feed-forward block used in Llama, Mistral, and Qwen:

$$B(x) \;=\; x \;+\; W_d\Bigl(\bigl(W_g \tilde{x}\bigr) \odot \psi\bigl(W_g \tilde{x}\bigr) \odot \bigl(W_u \tilde{x}\bigr)\Bigr), \qquad \tilde{x} \;=\; \frac{\Gamma(Cx)}{\sqrt{\varepsilon + \|Cx\|^2 / D}},$$

where $C$ is either the identity (RMSNorm) or mean-centering (LayerNorm), $\Gamma$ is diagonal scaling, and $\psi$ satisfies the unit-sum parity identity $\psi(z) + \psi(-z) = 1$. That covers SwiGLU (logistic sigmoid), GeGLU (Gaussian CDF), and ReGLU (symmetric step).

Replace $x$ by $-x$. Because $\tilde{x}$ is odd in $x$, the bilinear factor $(W_g(-\tilde{x})) \odot (W_u(-\tilde{x}))$ equals $(W_g\tilde{x}) \odot (W_u\tilde{x})$, while the two gate values add to $\psi(W_g\tilde{x}) + \psi(-W_g\tilde{x}) = 1$. Summing $B(x) + B(-x)$ and pairing with any readout vector $v$ cancels the skip connection $x$, the gate nonlinearity $\psi$, and the normalization square root in two lines of algebra (`prenorm_glu_residual_antipodal_collapse` in [`PreNormGLUBilinearParityAndBalancedSignature.lean`](StandaloneProofs/MechanisticInterpretability/PreNormGLUBilinearParityAndBalancedSignature.lean), extending the bilinear MLP weight analysis of Pearce et al., ICLR 2025):

$$\bigl\langle v,\, B(x) + B(-x) \bigr\rangle \;=\; \frac{\langle \Gamma(Cx),\, H_v\,\Gamma(Cx)\rangle}{\varepsilon + \|Cx\|^2 / D}, \qquad H_v \;=\; \frac{1}{2}\sum_j \langle v, d_j\rangle\bigl(w_j u_j^\top + u_j w_j^\top\bigr).$$

Any nonzero pre-norm shift bias breaks exact cancellation by an explicit odd-gate residual.

Two small 2D counterexamples show why the companion structural hypotheses in this family cannot be relaxed:

1. *Multi-neuron gated MLPs are not automatically indefinite.* Each single non-collinear neuron has orthogonal bisector eigenvectors $\|u\| w \pm \|w\| u$ with opposite-sign eigenvalues, giving signature $(1+, 1-)$. When $k$ neurons span pairwise-orthogonal 2-planes, $H_v$ has signature $(k+, k-)$. Without orthogonality, take two neurons in $\mathbb{R}^2$ with $\langle v, d_j\rangle = 1$:
   $$(w_1, u_1) = \bigl((2,1),\, (2,-1)\bigr), \qquad (w_2, u_2) = \bigl((1,2),\, (-1,2)\bigr).$$
   Check by hand: $\frac{1}{2}(w_1 u_1^\top + u_1 w_1^\top) = \operatorname{diag}(4, -1)$ and $\frac{1}{2}(w_2 u_2^\top + u_2 w_2^\top) = \operatorname{diag}(-1, 4)$, so
   $$H_v \;=\; \operatorname{diag}(4, -1) + \operatorname{diag}(-1, 4) \;=\; 3 I_2 \;\succ\; 0.$$
   Two indefinite neurons sum to a strictly positive definite operator with an empty nonzero null cone (`two_noncollinear_neurons_posDef_three_id_counterexample`).
2. *The degree-3 cubic tensor does not automatically split a degenerate eigenspace.* Near the origin ($t \to 0$), the odd part of SwiGLU extracts the cubic form $\mathcal{T}_v(x) = \frac{1}{4}\sum_j \langle v, d_j\rangle \langle w_j, x\rangle^2 \langle u_j, x\rangle$ ([`GatedMLPCubicTensorAndOvercompleteJennrichRecovery.lean`](StandaloneProofs/MechanisticInterpretability/GatedMLPCubicTensorAndOvercompleteJennrichRecovery.lean)). For tied orthonormal weights $w_i = u_i = e_i$ with equal readout, $\mathcal{T}_v$ breaks $O(k)$ rotational symmetry down to signed permutations $S_k$. Now add the antipodal twins $(-w_1, -u_1)$ and $(-w_2, -u_2)$ (still with $\langle v, d_j\rangle = 1$) to the pair above: $H_v$ doubles to $6 I_2$ (full $O(2)$ symmetry), while every term of $\mathcal{T}_v$ cancels its twin, leaving $\mathcal{T}_v \equiv 0$ (`degenerate_six_id_zero_cubic_counterexample`). Identifiability theorems over gated MLPs live strictly inside their stated orthogonality, Khatri–Rao rank, or Kruskal $k$-rank hypotheses ([`KruskalThreeWayTensorUniqueness.lean`](StandaloneProofs/MechanisticInterpretability/KruskalThreeWayTensorUniqueness.lean)).

A third 5-minute calculation handles the normalization denominator directly. Take a biased RMSNorm or LayerNorm linear readout on a Euclidean ball $B(x_0, r)$ in a real inner-product space of dimension $\ge 2$:

$$f(x) \;=\; b + \frac{A\langle e, x\rangle}{\sqrt{\varepsilon + \|x\|^2 / D}}, \qquad \|e\| = 1,\; A \ge 0.$$

Decompose $x = t e + w$ and $x_0 = \mu e + v$ with $w, v \perp e$. Because $\|x\|^2 = t^2 + \|w\|^2$, the function $f(x)$ depends on $w$ only through $s = \|w\|$. On each slice $t \in [\mu - r, \mu + r]$, the ball condition $(t - \mu)^2 + \|w - v\|^2 \le r^2$ lets $s$ range over $[\max(0, \|v\| - \rho(t)),\; \|v\| + \rho(t)]$, where $\rho(t) = \sqrt{r^2 - (t - \mu)^2}$, and every value in that interval is attained because $\dim \ge 2$ supplies a unit vector perpendicular to $e$. Monotonicity in $s$ pins the exact slice minimum to one endpoint ($\|v\| + \rho(t)$ for $t \ge 0$, $\max(0, \|v\| - \rho(t))$ for $t < 0$). Clearing square roots under explicit sign guards reduces $\forall x \in B(x_0, r),\; f(x) \ge c$ to a 1D radical-free quartic test with zero relaxation gap (`threshold_iff`, `biased_prenorm_ball_margin_ge_iff` in [`NormalizedBallReadoutConvexityAndControlFlip.lean`](StandaloneProofs/MechanisticInterpretability/NormalizedBallReadoutConvexityAndControlFlip.lean)). The same orthogonal-energy calculation yields the Pre-Norm convexity dichotomy: $\{x \mid f(x) > 0\}$ is convex if and only if $b \le 0$ or $b \ge A\sqrt{D}$.

---

### 2.2 Finite-Precision Arithmetic

Floating-point numbers are a finite, unevenly spaced lattice on $\mathbb{R}$, not a real interval with small noise added. Two elementary witnesses show what exact lattice analysis catches that standard relaxations miss.

First, let $\mathrm{ulp} = 2^{-23}$ be the spacing of IEEE-754 `binary32` at $1$, and restrict $(x_0, x_1)$ to the single-ULP box $[1, 1 + \mathrm{ulp}]^2$ under two unary constraints:

$$x_1 \;\le\; x_0 + \tfrac{3}{4}\,\mathrm{ulp}, \qquad x_0 \;\le\; x_1 - \tfrac{1}{4}\,\mathrm{ulp}.$$

Over $\mathbb{R}$, the cycle has positive slack $+\frac{1}{2}\mathrm{ulp}$, and $(1,\; 1 + \frac{1}{2}\mathrm{ulp})$ lies strictly inside the box. Standard outward-rounded floating-point difference-bound matrices (Miné 2006) round upper bounds upward and report the box as feasible. Over `binary32`, no representable value sits strictly between $1$ and $1 + \mathrm{ulp}$. Embedding finite `binary32` words by their total signed rank $\mathrm{b32Val} : \mathbb{Z} \to \mathbb{R}$ gives an exact floor-rank Galois connection (`b32_galoisConnection`, Cousot–Cousot 1977) that refutes the box in three contractions from $(1 + \mathrm{ulp},\, 1 + \mathrm{ulp})$ (`binary32_rounding_infeasible_real_feasible_witness` in [`IEEE754Binary32RankAndMonotoneAbstractDomain.lean`](StandaloneProofs/FloatingPointVerification/IEEE754Binary32RankAndMonotoneAbstractDomain.lean)):

1. $x_0 \;\le\; \lfloor (1 + \mathrm{ulp}) - \tfrac{1}{4}\mathrm{ulp} \rfloor_{\mathrm{b32}} \;=\; 1$,
2. $x_1 \;\le\; \lfloor 1 + \tfrac{3}{4}\mathrm{ulp} \rfloor_{\mathrm{b32}} \;=\; 1$,
3. $x_0 \;\le\; \lfloor 1 - \tfrac{1}{4}\mathrm{ulp} \rfloor_{\mathrm{b32}} \;<\; 1$.

The same Galois closure separates exact `binary32` octagons from outward-rounded octagons on $2 + \frac{1}{4}\mathrm{ulp} \le x_0 + x_1 \le 2 + \frac{3}{4}\mathrm{ulp}$, because $\mathrm{ulp}(2) = 2\,\mathrm{ulp}(1)$ ([`Binary32OctagonGaloisAndMonotoneLatticeSynthesis.lean`](StandaloneProofs/FloatingPointVerification/Binary32OctagonGaloisAndMonotoneLatticeSynthesis.lean)).

Second, consider exact sign preservation under floating-point summation. Let a finite sum of signed terms $f_i$ have exact total $M = \sum_i f_i > 0$, positive mass $P = \sum_{f_i > 0} f_i$, gross mass $G = \sum_i |f_i|$, positive share $\mathrm{CS} = P/M$, and condition number $\kappa = G/M = 2\cdot\mathrm{CS} - 1$. Under Higham's (2002) order-independent summation envelope $|\widehat{s} - M| \le \gamma G$, every admitted value stays strictly positive if and only if $\gamma (2\cdot\mathrm{CS} - 1) < 1$. When each term also suffers a relative perturbation $|\delta_i| \le \varepsilon |f_i|$ and rounding scales with the *realized* perturbed gross mass $|\widehat{s} - \sum(f_i + \delta_i)| \le \gamma \sum |f_i + \delta_i|$, sign preservation holds if and only if ([`HighamFloatCancellationAndReductionTreeInvariance.lean`](StandaloneProofs/FloatingPointVerification/HighamFloatCancellationAndReductionTreeInvariance.lean)):

$$\frac{\varepsilon + \gamma}{1 + \varepsilon\gamma}\,(2\cdot\mathrm{CS} - 1) \;<\; 1.$$

This hyperbolic velocity-addition threshold beats the conservative box bound $(\varepsilon + \gamma(1 + \varepsilon))(2\cdot\mathrm{CS} - 1) < 1$ by exact slack $2\varepsilon\gamma P$. Adding a cancelling pair $(+c, -c)$ leaves $M$ unchanged, pushing $\mathrm{CS}$ past the `bfloat16` threshold while keeping it inside the `binary32` threshold. For actual bit-exact `binary32` trees, the five leaves $[2^{24}, \frac{1}{2}, \frac{1}{2}, -2^{24}, -\frac{1}{4}]$ have exact sum $+\frac{3}{4}$: grouped summation returns $+\frac{3}{4}$, while left-to-right summation absorbs both halves into $2^{24}$ and returns $-\frac{1}{4}$.

---

### 2.3 Local-to-Global Obstructions: Discrete Hodge, Attribution, and Čech Gluing

Take a directed 4-cycle $C_4$ with unit edge weights and a 1-cochain $\omega = (\omega_{01}, \omega_{12}, \omega_{23}, \omega_{30})$. Its cycle residue is

$$R \;=\; \omega_{01} + \omega_{12} + \omega_{23} + \omega_{30}.$$

Any exact gradient $(d_0 \phi)_{uv} = \phi(v) - \phi(u)$ sums to $0$ around the loop. By the orthogonal discrete Hodge decomposition $\omega = d_0 \phi + h$ with $d_0^* h = 0$ (Eckmann 1944; Jiang–Lim–Yao–Ye 2011; Lim 2020), the harmonic component on $C_4$ is constant $h_e = R/4$ on every edge. Therefore every additive potential approximation $d_0 \phi$ suffers irreducible error

$$\|\omega - d_0 \phi\|_2^2 \;\ge\; \frac{R^2}{4}, \qquad \|\omega - d_0 \phi\|_\infty \;\ge\; \frac{|R|}{4},$$

with equality attained by the Hodge potential ([`WeightedDiscreteHodgeAndCycleArbitrageObstructions.lean`](StandaloneProofs/DiscreteHodgeAndTransport/WeightedDiscreteHodgeAndCycleArbitrageObstructions.lean)).

That four-line calculation reappears across three distinct parts of the repository.

In *coalition attribution and Möbius–Harsanyi inversion* ([`MobiusHarsanyiAttributionAndSharedResponseReconciliation.lean`](StandaloneProofs/MechanisticInterpretability/MobiusHarsanyiAttributionAndSharedResponseReconciliation.lean)), any 2-face $\{S,\, S \cup \{i\},\, S \cup \{j\},\, S \cup \{i,j\}\}$ of the coalition hypercube has interaction synergy $\Delta_{ij}(S) = f(S \cup \{i,j\}) - f(S \cup \{i\}) - f(S \cup \{j\}) + f(S)$ equal to the 4-cycle residue of the marginal-difference 1-cochain (`twoFaceCurl_eq_squareCycle_residue`). Every additive attribution rule — Shapley values included — hits the exact unfaithfulness floors $R^2/4$ in $L^2$ and $|R|/4$ in $L^\infty$ (`additive_attribution_twoFace_l2_floor`, `additive_attribution_twoFace_linf_floor`). When a shared carrier must serve multiple players at once, the reconciliation gap equals the exact sum of order $\ge 2$ Möbius dividends (`gap_eq_higher_interactions`).

In *entropic optimal transport and Sinkhorn scaling* ([`SinkhornOptimalTransportAndBirkhoffIntegralityWall.lean`](StandaloneProofs/DiscreteHodgeAndTransport/SinkhornOptimalTransportAndBirkhoffIntegralityWall.lean)), shifting a cost matrix by row and column potentials $C_{ij} \mapsto C_{ij} + \alpha_i + \beta_j$ is a discrete gradient $d_0 \phi$. It leaves every $2 \times 2$ cross-ratio residue $C_{ij} + C_{kl} - C_{il} - C_{kj}$ invariant. The maximum $2 \times 2$ Hodge oscillation $\Omega$ governs Birkhoff–Hilbert projective contraction $\kappa = \tanh(\Omega / 4)$ (Sinkhorn 1964; Franklin–Lorenz 1989): Sinkhorn scaling converges in a single row-column cycle if and only if $\Omega = 0$.

In *finite Čech descent and causal abstraction* ([`FiniteCechEffectiveDescentAndGluingObstructionSpine.lean`](StandaloneProofs/SheafDescentAndTopology/FiniteCechEffectiveDescentAndGluingObstructionSpine.lean), [`CausalAbstractionQuotientAndCircuitFaithfulness.lean`](StandaloneProofs/MechanisticInterpretability/CausalAbstractionQuotientAndCircuitFaithfulness.lean)), local sections on a finite cover glue to a global section if and only if their overlap transition cocycles match; a cellular sheaf with nonzero $H^1$ keeps a strictly positive disagreement floor under diffusion. For stateful systems and circuit localization, a quotient map is interchange-faithful if and only if its kernel refines the coarsest future-equivalence quotient (Myhill–Nerode / coalgebraic bisimulation); any pair of colliding micro-states with different futures forces a quantitative faithfulness gap ($\mathrm{CMD} \ge |\mathrm{CPR} - 1|$).

---

### 2.4 Number Theory and Arithmetic Obstructions *(Late-Stage Arithmetic Branch)*

At the tail end of the ML and verification work above — partly prompted by inspecting Levent Alpöge's proof-free December 7, 2026 `statements_only.tar.gz` Lean 4 packet — the same exact-obstruction methodology was applied to polynomial and integer `abc` bounds, $p$-derivations, Habiro $q$-deformations, and Arakelov slope bounds.

Start with why the `abc` bound is elementary for polynomials. Let $a, b, c \in K[X]$ be pairwise coprime polynomials over a field $K$ with $a + b = c$ and nonzero Wronskian $W(a,b) = a b' - a' b \neq 0$. Differentiating $a + b = c$ gives

$$W(a,b) \;=\; a b' - a' b \;=\; a c' - a' c \;=\; c b' - c' b.$$

If an irreducible factor $p$ divides $a$ with multiplicity $e \ge 1$, then $p^{e-1}$ divides both $a$ and $a'$, hence $p^{e-1} \mid W(a,b)$. By the same three-way identity, the same holds for every factor of $b$ and $c$. Since $a, b, c$ are pairwise coprime, $\gcd(abc, (abc)') \mid W(a,b)$. Comparing degrees gives the characteristic-free Mason–Stothers theorem (Stothers 1981; Mason 1984; Snyder 2000):

$$\max(\deg a, \deg b, \deg c) + 1 \;\le\; \deg\!\left(\frac{abc}{\gcd(abc, (abc)')}\right),$$

attained sharply at $a = (X^2 - 1)^2$, $b = 4 X^2$, $c = (X^2 + 1)^2$ in $\mathbb{Q}[X]$.

Now try the exact same argument over $\mathbb{Z}$. It collapses on line one: every $\mathbb{Z}$-derivation $D : \mathbb{Z} \to M$ satisfies $D(1) = D(1 \cdot 1) = 2 D(1) = 0$, so $D(n) = n D(1) = 0$ identically (`int_derivation_eq_zero` in [`PolynomialMasonStothersAndCarryWronskian.lean`](StandaloneProofs/NumberTheory/PolynomialMasonStothersAndCarryWronskian.lean)). Passing to a Buium–Borger $p$-derivation (Buium 1995; Borger 2009), $\delta_p(x) = (x - x^p)/p$, immediately exposes two named algebraic obstructions:

1. *Additive carry cohomology.* $\delta_p(a+b) - \delta_p(a) - \delta_p(b) = -C_p(a,b)$, where $C_p(a,b) = ((a+b)^p - a^p - b^p)/p$ reduces modulo $p$ to a nonzero class in $H^2(\mathbb{F}_p, \mathbb{F}_p)$ (`carryCocycle_mod_p_not_coboundary`).
2. *The single-prime $p$-Wronskian trap.* Forming $W_p(a,b) = a^p \delta_p(b) - b^p \delta_p(a)$ gives $p\,W_p(a,b) = ab(a^{p-1} - b^{p-1})$, which drops $p$-adic multiplicity by $1$ for odd $p$ (`borgerWronskian_exact_p_drop`), yet preserves full multiplicity $q^e \mid W_p(a,b)$ with zero drop at every prime $q \neq p$ (`borgerWronskian_other_prime_no_drop`).

The remaining files in [`StandaloneProofs/NumberTheory/`](StandaloneProofs/NumberTheory/README.md) isolate the analogous structural invariants across Habiro $q$-deformations (`qFrobWronskian_six_nomial_l2_sq_eq_six`, `habiro_H1_all_weights_unramified_vanishing`), Wagner $q$-Hodge and Bost formal-disc slopes (`wagner_qhodge_bivariate_frobenius_comm`, `bost_supercritical_isdisc_evaluated_rank_bound`), Brandt mod-$q$ isotropic flags (`isotropic_jordan_block_flag_of_simple_ker`, `weighted_adjugate_trace_divisibility`), and conditional Diophantine bootstrap reductions (`abc ⇒ Effective Roth`, `|T|-free EffectiveSubspace ⇔ effective linear abc`, `abc ⇒` Fermat–Catalan/Hall). Every bootstrap theorem takes any open conjecture over $\mathbb{Q}$ as an explicit `Prop` hypothesis.

---

## 3. How to Read a Proof File Here

Every proof unit in `StandaloneProofs/<Category>/` comes as a pair:

- `<ProofName>.md` — a short human-readable guide (1–2 pages) written in standard mathematical notation first, followed by the core proof mechanism, prior-art attribution and scope, a `## Research Context` note summarizing separate motivating weight-space experiments (not certified by the Lean proofs), and a table mapping each claim to exact declaration names in the Lean file.
- `<ProofName>.lean` — the self-contained Lean 4 proof itself.

When you open any `<ProofName>.lean`, three conventions hold across the whole repository:

1. Line 1 is `import Mathlib` and nothing else. There are no local cross-file imports or custom proof frameworks. Every auxiliary definition used by a theorem lives in the same file, so you can read or check a single file without traversing a dependency tree.
2. Every module docstring contains two mandatory sections: `## Prior Art & Attribution` (tagging each theorem family with our 4-tier provenance badge so mechanizations of classical theorems are never presented as new discoveries) and `## Scope & Non-Claims` (stating exact hypotheses and explicit non-claims upfront).
3. Single-file verification takes two commands from the repository root (after `lake exe cache get`):

```bash
# Compile one standalone proof file with warnings as errors
lake env lean -DwarningAsError=true StandaloneProofs/MechanisticInterpretability/PreNormGLUBilinearParityAndBalancedSignature.lean

# Audit 0 sorry, exact axioms {Classical.choice, Quot.sound, propext}, import isolation, and headers
python -B -O scripts/audit.py StandaloneProofs/MechanisticInterpretability/PreNormGLUBilinearParityAndBalancedSignature.lean
```

For the full 91-unit map (`232,480` lines, `10,715` named theorems / `23,980` kernel theorems across all nine categories), see [`docs/THEOREM_INDEX.md`](docs/THEOREM_INDEX.md). For cross-domain mechanisms linking categories, see [`CONNECTIONS.md`](CONNECTIONS.md). For literature cross-references and search logs behind the provenance badges, see [`docs/PRIOR_ART_02_VERIFICATION_ML_EDITING.md`](docs/PRIOR_ART_02_VERIFICATION_ML_EDITING.md), [`docs/PRIOR_ART_03_HODGE_AUTOMATA_TOPOLOGY.md`](docs/PRIOR_ART_03_HODGE_AUTOMATA_TOPOLOGY.md), and [`docs/PRIOR_ART_01_NUMBER_THEORY.md`](docs/PRIOR_ART_01_NUMBER_THEORY.md).
