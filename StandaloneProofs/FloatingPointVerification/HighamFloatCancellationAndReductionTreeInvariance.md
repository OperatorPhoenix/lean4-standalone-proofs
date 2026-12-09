# Higham Floating-Point Cancellation-Flip Sharpness, Reduction-Tree Invariance, and Bit-Exact Error-Free Summation

## Problem & Main Results

Finite-precision summation can flip the sign or `argmax` of a linear decision whenever opposing terms cancel, or even when the parenthesization or FMA hardware toggle changes. This unit proves sharp necessary-and-sufficient cancellation-flip laws, zero-slack reduction-tree intervals, and the bit-exact standard model with classical error-free transformations across arbitrary binary floating-point formats:

1. **Higham summation and coupled adversarial-rounding cancellation-flip sharpness.**
   - Higham's Lemma 3.1 gives $(1 + u)^n - 1 \le \gamma_n(u) := \frac{nu}{1 - nu}$ and order-independent error $\lvert \widehat{s} - s \rvert \le \gamma_n \sum \lvert f_i \rvert$ on arbitrary binary summation trees.
   - Writing $M = \sum f_i > 0$, $G = \sum \lvert f_i \rvert$, and class share $\mathrm{CS} = P/M$ so $\kappa = G/M = 2\,\mathrm{CS} - 1$, sign preservation over Higham's rounding envelope holds **if and only if** $\gamma(2\,\mathrm{CS} - 1) < 1$ (`rounding_only_sharp_iff`).
   - Under simultaneous coordinatewise relative perturbation $\lvert \delta_i \rvert \le \varepsilon \lvert f_i \rvert$ and realized-mass rounding $\lvert \widehat{s} - \sum(f_i + \delta_i) \rvert \le \gamma \sum \lvert f_i + \delta_i \rvert$, sign preservation holds **if and only if** the hyperbolic velocity-addition threshold
     $$\frac{\varepsilon + \gamma}{1 + \varepsilon\gamma}\,(2\,\mathrm{CS} - 1) < 1$$
     is satisfied (`coupled_realized_sharp_iff`), strictly tightening the conservative box envelope $(\varepsilon + \gamma(1 + \varepsilon))(2\,\mathrm{CS} - 1) < 1$ by exact slack $2\varepsilon\gamma P$ (`coupled_realized_slack_gap`).
   - Injecting a balanced $(+c, -c)$ pair leaves exact real sums invariant and preserves positivity across the `fp32` envelope while silently flipping the `bf16` envelope (`bf16_vs_fp32_silent_flip`).

2. **Zero-relaxation-gap reduction-tree intervals and native `binary32` hardware-flip witnesses.**
   - Every binary summation tree $T$ with per-node relative error bound $u$ has an exact recursive interval enclosure `[treeLo u T, treeHi u T]` whose lower and upper endpoints are both constructively attained (`evalDelta_mem_treeInterval`, `exists_validDelta_eq_treeLo`, `exists_validDelta_eq_treeHi`, `all_trees_hardware_invariant_iff`).
   - Two unconditional native IEEE-754 `Binary32.project` witnesses prove that changing parenthesization alone (`binary32_parenthesization_sign_flip`) or toggling fused vs. unfused multiply-add (`binary32_fma_toggle_argmax_flip`) flips the decision sign or `argmax`.

3. **Optimal $u/(1+u)$ bit-exact standard model, error-free transformations, and Lange–Rump bound.**
   - Across every binary format `FloatFormat`, integer-tick RNE rounding satisfies the Jeannerod–Rump optimal relative bound
     $$\lvert \mathrm{rn}(x) - x \rvert \le \frac{u}{1 + u}\lvert x \rvert$$
     (`roundMag_relErr_sharp`), with exact equality set characterization (`roundMag_relErr_eq_iff`: $n = 0$ or $n = (2^{m+1}+1)2^k$) and constant optimality (`relErr_const_optimal`).
   - Classical error-free transformations hold bit-exactly in every format: representable addition error (`rep_add_err`), Dekker's `Fast2Sum` (`fast2sum`) paired with an explicit `fp4` counterexample proving $\lvert b \rvert \le \lvert a \rvert$ cannot be dropped (`fp4_fast2sum_needs_order`), Sterbenz's Lemma (`sterbenz`), and Knuth–Møller branch-free 6-rounding `TwoSum` (`two_sum`).
   - Any bit-exact summation tree `flTree` obeys the sharpened Lange–Rump any-order bound $(n - 1)\frac{u}{1 + u}\sum \lvert x_i \rvert$ (`flTree_rump_bound`, `flTree_rump_bound_real`), and `binary32_project_relErr` enforces the finite-range cap with an explicit overflow counterexample (`binary32_project_relErr_needs_finite`).

## How the Proof Works

The realized-mass velocity-addition law tracks how an adversary minimizes $\sum(f_i + \delta_i) - \gamma \sum \lvert f_i + \delta_i \rvert$: shrinking positive terms ($f_i > 0$) by $(1 - \varepsilon)$ simultaneously reduces the rounding penalty $\gamma \lvert f_i + \delta_i \rvert$ by $(1 - \varepsilon)$, while inflating negative terms by $(1 + \varepsilon)$ scales both terms together, yielding $(1 - \varepsilon)(1 - \gamma) P - (1 + \varepsilon)(1 + \gamma) N > 0$, which rearranges directly to $\frac{\varepsilon + \gamma}{1 + \varepsilon\gamma}(2\,\mathrm{CS} - 1) < 1$ with exact slack $2\varepsilon\gamma P$ below the decoupled box bound.

For Jeannerod–Rump optimality on integer ticks, splitting $n = q \cdot s + r$ ($0 \le r < s$) with $s = 2^{\lfloor \log_2 n \rfloor - m}$ shows the worst relative error occurs at the midpoint $r = s/2$ on the smallest binade $q = 2^m$, where
$$\frac{s/2}{2^m s + s/2} = \frac{1}{2^{m+1} + 1} = \frac{u}{1 + u}.$$
The Lange–Rump bound inductively tracks the unit-in-first-place (`ufp`) rounding residual without introducing $O(u^2)$ terms, and every error-free transformation (`fast2sum`, `two_sum`, `sterbenz`) reduces to exact divisibility on the common coarser grid of the two operands.

**Worked native `binary32` and `fp4` counterexamples.**
- *Parenthesization sign flip (`binary32_parenthesization_sign_flip`):* the 5 exact `binary32` leaves $[2^{24},\, \frac{1}{2},\, \frac{1}{2},\, -2^{24},\, -\frac{1}{4}]$ have exact sum $+\frac{3}{4} > 0$. Grouped evaluation $(2^{24} - 2^{24}) + (\frac{1}{2} + \frac{1}{2} - \frac{1}{4})$ returns $+\frac{3}{4} > 0$, whereas left-to-right accumulation absorbs both $\frac{1}{2}$ terms into $2^{24}$ (by RNE ties-to-even) and returns $-\frac{1}{4} < 0$.
- *FMA toggle `argmax` flip (`binary32_fma_toggle_argmax_flip`):* with $a = 1 + 2^{-23}$, $b = 1 - 2^{-23}$, $c = -1$, and $L_2 = -2^{-47}$, exact and fused FMA arithmetic evaluate $a b + c = -2^{-46} < L_2$, while unfused $\mathrm{fl}(\mathrm{fl}(a b) + c) = 0 > L_2$ reverses the `argmax` winner.
- *Ordering necessity in `Fast2Sum` (`fp4_fast2sum_needs_order`):* in `fp4`, swapping operands so $\lvert b \rvert > \lvert a \rvert$ breaks the error-free sum identity $s + e = a + b$, certifying why branch-free `TwoSum` requires 6 roundings instead of 3.

## Prior Art & Exact Scope

- **Floating-point standard models and error-free summation:** IEEE Std 754-2019; N. J. Higham (*Accuracy and Stability of Numerical Algorithms*, 2nd ed., SIAM, 2002, Ch. 2–4); C.-P. Jeannerod & S. M. Rump (*Math. Comp.* 87(310):803–819, 2018); S. M. Rump, T. Ogita & S. Oishi (*SISC* 31(1), 2008); M. Lange & S. M. Rump (*BIT* 57:927–941, 2017); T. J. Dekker (*Numer. Math.* 18(3), 1971); O. Møller (*BIT* 5, 1965); D. E. Knuth (*TAOCP* Vol. 2, §4.2.2, 1997); P. H. Sterbenz (1974); G. Bohlender et al. (*ARITH 1991*); S. Boldo & M. Daumas (*ARITH 2003*).
- **Provenance:** `Mechanization of Known Theorem` + `Exact Sharpening / Boundary Counterexample`.
- **Exact scope:** Cancellation-flip biconditionals are exact over Higham's relative-error envelope class, not for one fixed deterministic hardware reduction order (separately treated by `flTree` and `Binary32.project`). `FloatFormat.roundMag` uses an unbounded exponent grid (`NaN`, `±Inf`, non-RNE modes, and flags excluded); `binary32_project_relErr` enforces the finite overflow cap. `flTree_rump_bound` attains exact equality at $n = 2$; sharpness for $n \ge 3$ is not claimed.

## Research Context

Motivated by diagnosing silent `bfloat16` vs. `float32` readout flips and hardware reduction-order / FMA sensitivity in real language models. Across 8 cached models ($194$ layers), untied unembedding heads (`Mistral-7B` $\kappa = 182.3$, `pythia-410m` $\kappa = 127.3$, `ViT-base` $\kappa = 63.8$) failed worst-case `bf16` cancellation bounds ($0/5$ vs. $5/5$ `fp32`), whereas tied heads (`gpt2-xl` $\kappa = 2.2$, `gpt2` $\kappa = 8.1$) passed $19/20$ `bf16` checks; this unit proves the exact realized-mass hyperbolic no-flip criterion, sharp binary reduction-tree intervals, Knuth `TwoSum` compensated summation, and explicit 5-leaf `binary32` parenthesization and FMA-toggle `argmax` flips.

## Map to the Lean File

All declarations live in [HighamFloatCancellationAndReductionTreeInvariance.lean](./HighamFloatCancellationAndReductionTreeInvariance.lean).

| Mathematical Claim | Lean Declaration(s) |
|---|---|
| Higham Lemma 3.1, rounding-only & realized-mass velocity-addition flip laws | `higham_lemma_3_1`, `roundedEval_higham_bound`, `rounding_only_sharp_iff`, `coupled_box_sharp_iff`, `coupled_realized_sharp_iff`, `coupled_realized_slack_gap`, `bf16_vs_fp32_silent_flip` |
| Zero-slack tree interval enclosure & native `binary32` hardware-flip witnesses | `evalDelta_mem_treeInterval`, `exists_validDelta_eq_treeLo`, `exists_validDelta_eq_treeHi`, `all_trees_hardware_invariant_iff`, `binary32_parenthesization_sign_flip`, `binary32_fma_toggle_argmax_flip` |
| Optimal $u/(1+u)$ standard model, equality set & ufp bound | `roundMag_relErr_sharp`, `roundMag_relErr_eq_iff`, `relErr_const_optimal`, `roundMag_relErr_result`, `roundMag_err_ufp`, `binary32_project_relErr`, `binary32_project_relErr_needs_finite` |
| Bit-exact Fast2Sum, ordering counterexample, Sterbenz & TwoSum | `rep_add_err`, `fast2sum`, `fp4_fast2sum_needs_order`, `sterbenz`, `two_sum` |
| Bit-exact summation trees & sharpened $(n-1)u/(1+u)$ Lange–Rump bound | `flTree_roundedEval_iff`, `flTree_higham_bound`, `flTree_safe_margin`, `flTree_rump_bound`, `flTree_rump_bound_real`, `flTree_rump_bound_attained` |
