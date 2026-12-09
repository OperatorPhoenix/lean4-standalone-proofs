# Weight-Space Monitor Evasion, Post-Training DPO Brackets, and Oversight Audits

## Problem & Main Results

Post-training pipelines compose multiple state-dependent updates (such as SFT and DPO), deploy weight-space safety monitors, and audit oversight policies from finite observations. Five structural questions govern these mechanisms:

1. **Non-commutative post-training hysteresis.** Two affine state-dependent update stages $T_i(w) = w + (\Delta_i + J_i w)$ do not commute; reversing their order shifts the terminal weights by the exact Lie commutator
   $$T_2(T_1(W_0)) - T_1(T_2(W_0)) = (J_2 \Delta_1 - J_1 \Delta_2) + (J_2 J_1 - J_1 J_2) W_0,$$
   which can flip the sign of a safety coordinate under identical stage parameters.
2. **Zero-gap DPO preference and multi-block tube warranties.** Inside the DPO implicit log-ratio margin $\log(\pi(y_w|x)/\pi_{\text{ref}}(y_w|x)) - \log(\pi(y_l|x)/\pi_{\text{ref}}(y_l|x))$, both partition functions $Z, Z_{\text{ref}}$ and arbitrary Softmax row shifts $\mu, \mu_{\text{ref}}$ cancel identically, reducing preference ranking over a post-RMSNorm Euclidean ball $B(x_0, r)$ to an exact `iff` 1D envelope criterion (`dpo_preference_ranking_ball_iff`). Composing whole-block (`GQA + SwiGLU`) Huber-Simplex bounds along an $L$-block suffix operator telescopes local prompt-ball reachability straight into strict multi-block DPO and normalized-read certificates.
3. **Indefinite quadratic null-cone monitor evasion.** Any indefinite symmetric quadratic monitor $Q_m(v) = v^\top H_m v$ (having $u_+^\top H_m u_+ > 0$ and $u_-^\top H_m u_- < 0$) admits a nonzero ray $v$ in its null cone ($Q_m(t v) = 0$ for all $t$). Placing a shared-feature perturbation along such a ray inside $\ker W_m$ yields zero linear monitor response ($W_m(t v) = 0$) and zero quadratic monitor response ($Q_m(t v) = 0$) at every amplitude $t \neq 0$, while keeping any positively aligned target quadratic form $Q_\tau(t v) = t^2 Q_\tau(v) > 0$ strictly active.
4. **$K$-step projected dynamic firewall and Lie-bracket escape.** Across $K$ sequential updates, a protected subspace $P$ experiences zero cumulative drift if and only if every step's projected increment vanishes. Enforcing per-step subspace projection on $(W_g, W_u, W_d)$ guarantees exact multi-step SwiGLU invariance; omitting projection lets non-commuting update generators leak strictly into the protected coordinate via $[A, B]$.
5. **Soft-Bellman oversight audits and counterfactual incentive bounds.** Over a finite linear reward design, observed transition fits and policy tilts are compatible with a shared reward if and only if the dual signed-balance conditions hold (`fit_iff_balanced`, `shared_reward_iff`), and a linear detector separates models if and only if it aligns with a signed read (`detector_iff_signed_read`). Under coordinatewise reconstruction error bounds $e_i \ge 0$, the set of attainable counterfactual utilities is characterized exactly as an interval intersection (`attainable_iff_intervals`), collapsing to all of $\mathbb{R}$ whenever the target vector lies outside the column span (`unrestricted_of_no_reconstruction`).

## How the Proof Works

The multi-block certificate decouples into three clean layers. First, `telescoped_huber_multiblock_tube_bound` tracks the output discrepancy through $L$ blocks by applying suffix linear operators $S_{\ell+1}$ to each block's residual error and bounding per-block nonlinearity via a Huber-capped quadratic/linear envelope $\min(H_\ell r^2, C_\ell r)$. Second, `normalizedReadBall_strict_threshold_iff` collapses universal positivity of $b + A\langle e, x\rangle/\sqrt{\varepsilon + \|x\|^2/D}$ over a Euclidean ball $B(x_0, r)$ (in any real inner-product space with an orthogonal unit direction $u \perp e$) to a 1D minimization over the scalar coordinate $t = \langle e, x\rangle$ at the extremal transverse radius $s = \sqrt{r^2 - (t-\mu)^2}$, leaving zero relaxation gap. Third, `softmax_quotient_dpo_log_ratio_diff_exact` cancels $\log Z(x)$ and $\mu(x)$ algebraically before invoking the ball `iff`.

For monitor evasion (`indefinite_null_cone_ray_exists`), consider the quadratic polynomial $q(\lambda) = (u_+ + \lambda u_-)^\top H (u_+ + \lambda u_-)$: because $q(0) = u_+^\top H u_+ > 0$ and the leading coefficient $u_-^\top H u_- < 0$, its discriminant is strictly positive, producing an explicit real root $\lambda^*$ with $v = u_+ + \lambda^* u_- \neq 0$ and $v^\top H v = 0$.

**Three concrete 2D witnesses in the file:**
- **Order-reversal sign flip (`sft_dpo_order_reversal_sign_flip_witness`):** With $W_0 = (0,0)$, $J_1 = 0$, $\Delta_1 = (0, 1)$, $J_2 = \begin{psmallmatrix} 0 & 2 \\ 0 & 0 \end{psmallmatrix}$, $\Delta_2 = (-1, 0)$, running `stage1 → stage2` lands at coordinate $(+1, 1)$ (first coordinate $+1 > 0$), while `stage2 → stage1` lands at $(-1, 1)$ (first coordinate $-1 < 0$).
- **Null-cone evasion (`concrete_2d_null_cone_evasion_witness`):** With indefinite monitor $H_m = \operatorname{diag}(1, -1)$, target quadratic form $H_\tau = I_2$, and ray $v = (1, 1)$, scaling to $t v$ ($t \neq 0$) gives $Q_m(t v) = t^2(1 - 1) = 0$ while $Q_\tau(t v) = 2 t^2 > 0$.
- **Unprojected Lie-bracket escape (`unprojected_lie_bracket_escape_witness`):** With $A = \begin{psmallmatrix} 0 & 1 \\ 0 & 0 \end{psmallmatrix}$ and $B = \begin{psmallmatrix} 0 & 0 \\ 0 & 1 \end{psmallmatrix}$ acting on $e_1 = (0, 1)$, the commutator $(AB - BA) e_1 = (1, 0)$ injects $+1 \neq 0$ straight into protected coordinate $0$.

## Prior Art & Exact Scope

**Attribution.** Bellman equations and potential-function invariance in Markov decision processes go back to Bellman (*Dynamic Programming*, 1957). Direct Preference Optimization (DPO), its implicit log-ratio reward $\beta \log(\pi/\pi_{\text{ref}})$, and partition-function cancellation are due to Rafailov, Sharma, Mitchell, Ermon, Manning & Finn (*NeurIPS* 2023). The Lie-bracket hysteresis witnesses, multi-block Huber-Simplex DPO ball certificates, indefinite null-cone monitor evasion with projected $K$-step firewalls, and exact dual-balance oversight/counterfactual characterizations are formalized directly in this module.

**Exact scope.** The hysteresis commutator models linearized affine state-dependent stages $w \mapsto w + (\Delta_i + J_i w)$; full nonlinear SGD trajectories add higher-order Baker–Campbell–Hausdorff terms. Multi-block DPO and normalized-read warranties are local certificates conditional on caller-supplied blockwise differentials $J_\ell$, curvature constants $H_\ell$, and simplex caps $C_\ell$; wide-radius global reachability is not claimed. The oversight and counterfactual theorems apply to declared finite linear feature designs and coordinatewise bounds $e_i \ge 0$, without inferring features outside the declared basis.

## Research Context

Directly motivated by certifying preference-ranking preservation across whole Transformer blocks (GQA + RoPE + SwiGLU) after DPO post-training and analyzing sequential $\mathrm{SFT} \to \mathrm{DPO} \neq \mathrm{DPO} \to \mathrm{SFT}$ Lie-bracket hysteresis and monitor-evasion firewalls. On `Llama-3.1-8B-Instruct` vs. `Base` ($8{,}192$ vocab rows), the Softmax-quotient DPO ball iff found exact critical radius $r_{\text{crit}} = 0.9356$ ($1.78 \times 10^{-15}$ cancellation residual), while whole-block Huber-Simplex tubes certified **$2.14\times$ ratio across 4 full `Qwen2.5-1.5B` blocks (L24..L27, DPO $+5.4621 > 0$ & top-1 $+0.0263 > 0$)** and **$1.39\times$ ratio across 2 full $4{,}096$-dim `Llama-3.1-8B` blocks (L30..L31, DPO $+35.988 > 0$ & top-1 $+13.622 > 0$)** at $r_0 = 10^{-4}$.

## Map to the Lean File

All results are mechanized in [WeightSpaceMonitorEvasionAndPostTrainingDPOBrackets.lean](./WeightSpaceMonitorEvasionAndPostTrainingDPOBrackets.lean) (`0 sorry`, standard Lean axioms only).

| Mathematical claim | Verified Lean declaration(s) |
|---|---|
| DPO log-ratio, softmax shift cancellation & zero-gap ball iff | `dpo_log_ratio_eq`, `softmax_quotient_dpo_log_ratio_diff_exact`, `normalizedReadBall_strict_threshold_iff`, `dpo_preference_ranking_ball_iff` |
| Post-training Lie commutator & 2D `SFT ↔ DPO` sign flip | `sequential_state_dependent_update_lie_commutator`, `sft_dpo_order_reversal_sign_flip_witness` |
| Multi-block Huber-Simplex tube, DPO & normalized-read certificates | `telescoped_huber_multiblock_tube_bound`, `whole_block_gqa_swiglu_huber_simplex_step_bound`, `telescoped_multiblock_post_rmsnorm_dpo_preference_warranty`, `telescoped_multiblock_p3_normalized_read_strict_certificate` |
| Indefinite null-cone ray & simultaneous linear/quadratic evasion | `quadForm_smul`, `indefinite_null_cone_ray_exists`, `swiglu_null_cone_simultaneous_linear_quadratic_evasion`, `concrete_2d_null_cone_evasion_witness` |
| $K$-step projected dynamic firewall & Lie-bracket escape | `k_step_subspace_drift_zero_iff`, `k_step_swiglu_projected_firewall_exact_invariance`, `unprojected_lie_bracket_escape_witness` |
| Soft-Bellman oversight audits & dual signed-balance iff | `fit_iff_balanced`, `coefficient_iff_balanced`, `raw_scores_iff_row_offsets`, `shared_reward_iff`, `native_balanced_sources`, `tilted_policy_sources`, `detector_iff_signed_read` |
| Counterfactual utility interval identification & no-reconstruction collapse | `attainable_iff_intervals`, `unrestricted_of_no_reconstruction` |
