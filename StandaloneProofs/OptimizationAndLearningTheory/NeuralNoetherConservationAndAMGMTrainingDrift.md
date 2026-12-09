# Neural Noether Conservation, AM-GM Training Drift, and In-Context Linear Attention

## Problem & Main Results

Continuous gradient flow on factorized layers $\Delta W = B A$ obeys an exact matrix conservation law, yet weight decay, finite step sizes $\eta > 0$, non-homogeneous gated activations (`SiLU`, `GELU`), and untied output heads each break symmetry in distinct, quantifiable ways. How do those broken conservation laws interact with in-context linear self-attention and post-training gauge/sheaf invariants?

1. **Continuous Noether conservation, weight-decay contraction, and discrete $O(\eta^2)$ symmetry breaking.** Along factorized gradient flow $B' = -G A^\top$, $A' = -B^\top G$ for any time-varying field $G(t)$, the Gram imbalance $I(B, A) = B^\top B - A A^\top$ is conserved identically (`noether_gramImbalance_conserved`), keeping balanced initializations LoRA-optimal for all time (`noether_balanced_init_stays_lora_optimal`). Weight decay $\lambda > 0$ contracts imbalance exponentially as $I(t) = e^{-2\lambda t} I(0)$ (`weightDecay_gramImbalance_exact`, `weightDecay_gramImbalance_tendsto_zero`), whereas discrete gradient descent introduces the exact $O(\eta^2)$ defect
   $$I(B_1, A_1) = (1 - \eta\lambda)^2 I(B, A) + \eta^2 (A G^\top G A^\top - B^\top G G^\top B)$$
   (`discrete_gd_weightDecay_noether_defect_exact`), kicking even a balanced initialization off the manifold in one step (`discrete_gd_breaks_balanced_init_witness`). For scale-invariant objectives, Euler radial orthogonality $\langle w, g\rangle = 0$ drives discrete radial norm growth $\|w - \eta g\|^2 = \|w\|^2 + \eta^2\|g\|^2$ to equilibrium $\|w^*\|^2 = \eta\|g\|^2 / (\lambda(2 - \eta\lambda))$ (`scaleInvariant_gd_weightDecay_equilibrium_iff`).

2. **Non-homogeneous Euler-defect U-curves and tied vs. untied readout cancellation.** The activation Euler defect $z\sigma'(z) - \sigma(z)$ vanishes for identity and ReLU ($z \neq 0$) yet is strictly positive ($z^2\psi'(z) > 0$) for smooth gated activations $z\psi(z)$ (`eulerDefect_gatedAct_eq`), forcing the imbalance ODE $\Delta'(t) = -2\lambda\Delta(t) - 2F(t)$ onto a nonzero asymptotic floor $|F_\infty|/\lambda$ with exact U-curve sign-crossing and two-phase turn-on rebounds (`forced_imbalance_ucurve_sign_crossing`, `two_phase_euler_turnon_ucurve`). On language-model heads, untied readout rows allow null-component drift driving condition number $\kappa \to \infty$ at fixed margin (`untied_lmhead_kappa_unbounded_at_fixed_margin`), whereas weight tying $W_U = W_E$ certifies $\kappa \le 2 R_E R_x / M$ and a positive flip-radius floor (`tied_lmhead_kappa_bound`, `tied_lmhead_flipRadius_floor`).

3. **In-context linear self-attention, Welch tight-frame bias, and OOD Edge-of-Stability.** $L$-layer parallel linear self-attention matches $L$-step preconditioned gradient descent $w_L - w^* = (I - \eta \Gamma S)^L(w_0 - w^*)$ (`linAttnUpdate_Lstep_error`), achieves unique global ridge optimality at $\Gamma = (S + \lambda I)^{-1}$ (`ridge_preconditioned_linAttn_unique_min`), and obeys the eigenvalue-free Welch tight-frame bias identity $\|I_d - \eta S\|_F^2 = d(1 - \eta m/d)^2 + \eta^2\|S - \frac{m}{d}I_d\|_F^2$ (`unpreconditioned_linAttn_welch_tight_frame_bias`). Under isotropic OOD covariate scale shift $\alpha$, $L$-layer attention exhibits the exact Edge-of-Stability trichotomy ($0 < \eta\alpha < 2$ recovery, $\eta\alpha = 2$ period-2 oscillation, $\eta\alpha > 2$ blow-up; `ood_scale_shift_eos_trichotomy`).

4. **Dynamics–gauge–sheaf–invertibility master unification chains.** Coupling Noether flow, weight decay, and discrete steps directly with LoRA zero-leakage, cellular-sheaf $H^1$ obstruction survival, Gram-KKT Pythagorean surplus, and Pre-Norm GLU bi-Lipschitz/quantized invertibility produces end-to-end structural triads (`noether_lora_flow_balanced_zeroLeakage_sheaf_master`, `prenorm_glu_parity_invertibility_quantized_triad`, `full_block_descent_sheaf_invertibility_triad`).

## How the Proof Works

Differentiating $I(t) = B(t)^\top B(t) - A(t) A(t)^\top$ along $B' = -G A^\top$, $A' = -B^\top G$ cancels every term algebraically:
$$I'(t) = (-A G^\top B - B^\top G A^\top) - (-B^\top G A^\top - A G^\top B) = 0.$$
Adding $-\lambda B$ and $-\lambda A$ turns the derivative into $I'(t) = -2\lambda I(t)$, which solves via the integrating factor $e^{2\lambda t}$ to $I(t) = e^{-2\lambda t} I(0)$. Discretizing to $B_1 = (1 - \eta\lambda)B - \eta G A^\top$ and $A_1 = (1 - \eta\lambda)A - \eta B^\top G$ preserves cross-term cancellation but leaves the quadratic step-size remainder $\eta^2(A G^\top G A^\top - B^\top G G^\top B)$.

**Concrete worked witnesses:**
- **1-step discrete symmetry breaking (`discrete_gd_breaks_balanced_init_witness`):** Initializing balanced matrices with $B^\top B = A A^\top$ under an asymmetric gradient field $G$ leaves $A G^\top G A^\top \neq B^\top G G^\top B$, so any step size $\eta \neq 0$ immediately creates nonzero Gram imbalance proportional to $\eta^2$.
- **Correlated 2-key separation (`correlated_keys_linAttn_vs_kaczmarz_kkt_separation`):** On two correlated keys where the empirical covariance $S$ deviates from a tight frame, unpreconditioned linear attention incurs strict bias bounded below by $\eta^2 \|S - \frac{m}{d}I_d\|_F^2$, whereas preconditioned GD and Gram-KKT synthesis eliminate the bias cleanly.

## Prior Art & Exact Scope

**Attribution.** Continuous layer balancedness originates with Du, Hu & Lee (*NeurIPS* 2018); neural Noether conservation, weight-decay breaking, discrete $O(\eta^2)$ defects, and scale-invariant radial growth follow Kunin et al. (*ICLR* 2021). Edge of Stability ($\eta\lambda = 2$) is due to Cohen et al. (*ICLR* 2021); weight tying follows Press & Wolf (*EACL* 2017) and Inan et al. (*ICLR* 2017); in-context linear attention as preconditioned GD follows von Oswald et al. (*ICML* 2023), Ahn et al. (*NeurIPS* 2023), Zhang, Frei & Bartlett (*JMLR* 2024), and Mahankali et al. (*ICLR* 2024).

**Exact scope.** Conservation, weight-decay contraction, and U-curve drift laws govern deterministic continuous ODEs and exact discrete gradient descent (not mini-batch stochastic noise, Adam adaptive preconditioning, or floating-point rounding). Part III models linear self-attention on linear regression targets, not nonlinear softmax attention. Part IV states symbolic structural laws conditional on explicit Lipschitz or homological hypotheses ($M < \sqrt{\varepsilon}$, $\dim H^1 > r$).

## Research Context

Directly motivated by tracking AM-GM weight-norm balance, GELU Euler defects, and LayerNorm bias growth across **26 training checkpoints (step 0 $\to$ step 143,000) of `pythia-70m` and `pythia-160m`**, plus **`Qwen3.5-4B`** plain-SGD LoRA runs (5-digit Noether Gram conservation: $0.126283$ at $M = 1$ vs. $0.126287$ at $M = 10$). On `Pythia`, AdamW collapsed initial AM-GM skew $5.33\times$ / $29.78\times$ by step 8,000, and auditing the post-step-8,000 rebound revealed strong negative correlation with raw $z^2 \varphi(z)$ ($r = -0.4055 / -0.9909$) but strong positive correlation with $\|b_{\text{up}}\|_2$ ($r = +0.9253 / +0.9654$) and $2\|\beta\|_2$ ($r = +0.8506 / +0.9792$), directly motivating the exact affine-bias Euler-forcing theorem.

## Map to the Lean File

All results are mechanized in [NeuralNoetherConservationAndAMGMTrainingDrift.lean](./NeuralNoetherConservationAndAMGMTrainingDrift.lean) (`0 sorry`, standard Lean axioms only).

| Mathematical claim | Verified Lean declaration(s) |
|---|---|
| Noether Gram conservation, weight-decay collapse & discrete $O(\eta^2)$ defect | `noether_gramImbalance_conserved`, `noether_balanced_init_stays_lora_optimal`, `weightDecay_gramImbalance_exact`, `weightDecay_gramImbalance_tendsto_zero`, `discrete_gd_weightDecay_noether_defect_exact`, `discrete_gd_breaks_balanced_init_witness` |
| Scale-invariant radial orthogonality, equilibrium radius & angular inertia | `euler_radial_orthogonality`, `scaleInvariant_gd_weightDecay_equilibrium_iff`, `scaleInvariant_gd_angular_inertia_suppression` |
| Activation Euler defect, forced U-curves & tied vs. untied readout $\kappa$ | `homogeneous_weightDecay_imbalance_exact_collapse`, `swiglu_ud_pair_exact_euler_balance`, `eulerDefect_gatedAct_eq`, `forced_imbalance_ucurve_sign_crossing`, `two_phase_euler_turnon_ucurve`, `untied_lmhead_kappa_unbounded_at_fixed_margin`, `tied_lmhead_kappa_bound`, `tied_lmhead_flipRadius_floor` |
| Linear self-attention GD, ridge optimality, Welch bias & OOD trichotomy | `linAttnUpdate_Lstep_error`, `ridge_preconditioned_linAttn_unique_min`, `unpreconditioned_linAttn_welch_tight_frame_bias`, `correlated_keys_linAttn_vs_kaczmarz_kkt_separation`, `ood_isotropic_scale_shift_Lstep`, `ood_scale_shift_eos_trichotomy` |
| Noether–LoRA–sheaf & Pre-Norm GLU invertibility master triads | `noether_lora_flow_balanced_zeroLeakage_sheaf_master`, `weightDecay_lora_flow_contracts_with_sheaf_survival`, `discrete_noether_lora_sheaf_commitment_master`, `lora_zeroLeakage_kkt_pythagorean_bridge`, `prenorm_glu_parity_invertibility_quantized_triad`, `prenorm_glu_triad_nonvacuous_swiglu_witness`, `full_block_descent_sheaf_invertibility_triad` |
