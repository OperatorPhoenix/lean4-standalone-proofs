# POMDP Quantitative Opacity, Hardware Leakage Contracts, and Mobile Sensor Corridors

## Problem & Main Results

Two verification problems outside neural networks share the same mathematical machinery as autoregressive information-flow bounds and convex-cover nerve persistence: (1) bounding multi-cycle microarchitectural side-channel leakage and POMDP quantitative opacity under observation masks, and (2) certifying zero-hole temporal corridors and untrusted-proposer coverage repairs for moving geometric disk sensors.

1. **POMDP belief-marginalized autoregressive channel bridge and $T$-cycle leakage drift.** Every finite-state discrete-time POMDP (`FinitePOMDP`) reduces exactly to an autoregressive trace policy (`pomdpToARPolicy`) whose joint trajectory probabilities match the POMDP forward prefix masses (`trajProb_pomdpToARPolicy_eq_prefixMass`, `pomdpTraceChannel_eq_prefixMass`). Consequently, per-cycle total-variation leakage tolerances telescope additively into a tight global $T$-cycle hardware leakage contract bound (`hardware_leakage_contract_t_cycle_drift`, `pomdp_hardware_contract_t_cycle_drift`, `hardware_leakage_contract_t_cycle_drift_tight`).

2. **POMDP quantitative opacity and optimal lumpable obfuscation.** Refining a trace observation mask can only increase Bayes $g$-vulnerability (`postGVuln_le_of_maskRefines`). Among masks preserving belief dynamics, a belief-lumpable obfuscation achieves optimal quantitative opacity with zero belief-update loss (`pomdp_lumpable_obfuscation_optimal_opacity`, `pomdp_belief_lumpable_implies_zero_loss`), whereas any non-lumpable mask incurs a strict TV loss floor (`pomdp_non_lumpable_mask_tv_loss_floor`).

3. **Mobile sensor coverage corridors, $\pi_0$ persistence, and Morse hole birth.** For Euclidean ball sensors of radii $R_i$ moving with bounded speed $\|p_i(t) - p_i(t_0)\| \le v_{\max}|t - t_0|$, the coverage margin is $1$-Lipschitz in space (`coverageMargin_spatial_lipschitz`) and $v_{\max}$-Lipschitz in time (`coverageMargin_temporal_lipschitz`). A strict initial coverage margin $\eta_0 > 0$ certifies a zero-hole temporal corridor $|t - t_0| < \eta_0 / v_{\max}$ (`mobile_sensor_zero_hole_corridor`) and locks the $\pi_0$ Čech nerve of the covered region (`mobile_sensor_pi0_nerve_persistence`), while crossing zero margin at an interior point witnesses Morse hole birth (`mobile_sensor_interior_hole_birth_morse`).

4. **Soundness of untrusted coverage-repair proposers.** Wrapping an untrusted repair proposer behind a footprint-masked native cover verifier (`mobileSensorCoverNativeVerifier`, `acceptsRepair`) guarantees that every accepted repaired sensor configuration is sound and enjoys a certified zero-hole temporal corridor (`untrusted_proposer_mobile_atom_sound`, `untrusted_repair_proposer_certified_sound`).

## How the Proof Works

In Part I, marginalizing hidden POMDP states into the belief distribution `pomdpBelief` expresses the next-observation probability $P(o_t \mid o_{<t})$ purely as a function of the history $o_{<t}$, turning the POMDP into an `ARPolicy`. Standard inductive total-variation coupling on $P_{1:T}$ then telescopes one-cycle TV deviations $\delta_t$ into $\mathrm{TV}(P_{1:T}, Q_{1:T}) \le \sum_{t<T} \delta_t$, which directly bounds posterior $g$-vulnerability drift via quantitative information flow.

In Part II, the signed coverage margin $\operatorname{coverageMargin}(p, x) = \max_i (R_i - \|x - p_i\|)$ is a finite maximum of $1$-Lipschitz functions in both $x$ and $p_i$. By the reverse triangle inequality, moving every sensor by at most $v_{\max}|t - t_0|$ changes $\operatorname{coverageMargin}$ by at most $v_{\max}|t - t_0|$, preventing any strictly positive margin $\eta_0$ from reaching $0$ before $\Delta t = \eta_0 / v_{\max}$.

**Concrete worked witnesses:**
- **2-secret, 2-state, 2-cycle hardware/POMDP contract witness (`hwWitnessPOMDP_valid`, `rtlWitnessPOMDP_valid`, `twoCycle_hardware_pomdp_contract_witness`):** Explicitly constructs a valid 2-state specification POMDP and an RTL implementation POMDP over 2 clock cycles, verifying that the $T$-cycle hardware leakage contract bound is non-vacuous and tight.
- **2-sensor planar barrier-coverage corridor (`witnessPos_vel_bound`, `witness_2sensor_planar_corridor_exact_and_sharp`):** Two unit-speed planar disks moving apart along the $x$-axis remain strictly hole-free across the entire certified time window and open a coverage hole at the exact boundary time predicted by $\eta_0 / v_{\max}$.

## Prior Art & Exact Scope

**Attribution.** Channel garbling and strong Markov lumpability originate with Blackwell (1953) and Kemeny & Snell (1960). State-based opacity in discrete event systems is due to Saboori & Hadjicostis (*IEEE CDC* 2007; *IEEE T-ASE* 2011); $g$-vulnerability quantitative information flow is synthesized by Alvim et al. (*The Science of Quantitative Information Flow*, 2020); cycle-by-cycle hardware-software leakage contracts follow Mohr, Guarnieri & Reineke (2024, LeaSyn). Geometric ball-cover nerves follow Leray (1945) and Bauer et al. (2023); topological sensor coverage repair draws on Yadokoro & Bhattacharya (2024).

**Exact scope.** Part I models finite-state, finite-observation discrete-time POMDPs and abstract stochastic trace channels over $T$ cycles, not cycle-accurate Verilog/SystemVerilog RTL semantics or analog physical noise. Part II models finite Euclidean disk sensors with known radii and speed limits over compact/finite check domains, certifying soundness of accepted repairs without proving convergence of any specific repair optimizer.

## Research Context

Pure theoretical / structural result (no empirical model run); developed as two cross-field transfers of quantitative information flow and Leray convex-cover Čech nerve homology: certifying $T$-cycle hardware leakage and POMDP quantitative opacity drift contracts under autoregressive lumpability, and proving exact 2-sensor planar barrier-coverage corridor existence and velocity sharpness.

## Map to the Lean File

All results are mechanized in [POMDPQuantitativeOpacityAndMobileSensorCorridors.lean](./POMDPQuantitativeOpacityAndMobileSensorCorridors.lean) (`0 sorry`, standard Lean axioms only).

| Mathematical claim | Verified Lean declaration(s) |
|---|---|
| POMDP-to-autoregressive channel bridge & forward prefix mass | `FinitePOMDP`, `pomdpToARPolicy_valid`, `trajProb_pomdpToARPolicy_eq_prefixMass`, `pomdpTraceChannel_eq_prefixMass` |
| $T$-cycle hardware leakage contract drift & tightness | `hardware_leakage_contract_t_cycle_drift`, `pomdp_hardware_contract_t_cycle_drift`, `hardware_leakage_contract_t_cycle_drift_tight` |
| Mask refinement, lumpable optimal opacity & non-lumpable TV floor | `postGVuln_le_of_maskRefines`, `pomdp_lumpable_obfuscation_optimal_opacity`, `pomdp_belief_lumpable_implies_zero_loss`, `pomdp_non_lumpable_mask_tv_loss_floor` |
| Concrete 2-secret, 2-state, 2-cycle hardware/POMDP witness | `hwWitnessPOMDP_valid`, `rtlWitnessPOMDP_valid`, `twoCycle_hardware_pomdp_contract_witness` |
| Mobile sensor spatial/temporal Lipschitz laws & zero-hole corridors | `coverageMargin_spatial_lipschitz`, `coverageMargin_temporal_lipschitz`, `mobile_sensor_mixed_corridor`, `mobile_sensor_zero_hole_corridor`, `mobile_sensor_pi0_nerve_persistence`, `mobile_sensor_interior_hole_birth_morse` |
| Untrusted repair verifier soundness & 2-sensor planar sharpness | `untrusted_proposer_mobile_atom_sound`, `untrusted_repair_proposer_certified_sound`, `witnessPos_vel_bound`, `witness_2sensor_planar_corridor_exact_and_sharp` |
