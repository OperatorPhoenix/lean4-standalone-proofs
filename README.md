# lean4-standalone-proofs

Self-contained Lean 4 (`v4.32.1`, Mathlib) proofs for: 
- mechanistic interpretability
- model editing and safety
- floating-point verification
- training/RL dynamics
- related mathematics (including number theory)

---

## Why should you care?

Most of mech interp right now is training another probe, tuning another sparse autoencoder, staring at the features that just split in half for no reason like they have a vendetta *to spite you, specifically,* and praying the shadow on the wall of Plato's cave looks vaguely like the thing hiding inside the weights.

Which is fine, whatever. Everybody's been there. The time knife, we've all seen it.

It's funny how much of this stuff turns out to be exact math once you stop squinting at approximations and look at what the weights are actually forced to do.

Sometimes the ugly nonlinear pieces in a transformer cancel out completely and leave clean algebra sitting right there on the table, though most of the time it just silently screws your data.

Sometimes negating a task vector to erase a behavior doubles it instead. Flick the switch off, *it should go off, dammit!* Somebody go get the sage, we're doing a cleanse.

Every now and then, a tiny linear system that looks totally fine in real numbers simply refuses to have a floating-point solution because it's feeling feisty.

Pull on enough loose threads like that and you end up with a whole pile of Lean 4 proofs among the 2 TB of transcripts, agent instructions, general bloat they saved for god knows what reason and that pile turns into a full day cleanup project for the second time this month. *Ta-daaaa!*

(And yeah, I threw in some number theory proofs on a lark because, let's be honest, Levent Alpöge shouldn't get to have *all* the fun.)

So come on 'round, jump on in, shamelessly feed this repo to your agent and watch them spit out yet another twenty-seven pages of proofs you'll nod at knowingly for the eighth turn in a row while frantically Googling unfamiliar terms on your other monitor in a desperate attempt not to embarrass yourself in front of Claude.

---

All jokes aside, the serious stuff is below:

---

- **Standalone:** every `.lean` file compiles on its own (`import Mathlib` only, zero local imports).
- **Verified:** `0 sorry`, `0` warnings (`-DwarningAsError=true`), standard axioms only (`Classical.choice`, `Quot.sound`, `propext`).
- **Readable:** every `.lean` file pairs with a short plain-English guide (`<Name>.md`).

> **Start here:** [Foundations](FOUNDATIONS.md) (10-min overview) · [Connections](CONNECTIONS.md) (shared mechanisms) · [Full Theorem Index](docs/THEOREM_INDEX.md) (all 95 files)

---

## Selected Highlights

1. **Pre-Norm SwiGLU / GeGLU antipodal collapse + 2D counterexamples** ([Guide](StandaloneProofs/MechanisticInterpretability/PreNormGLUBilinearParityAndBalancedSignature.md) · [Lean](StandaloneProofs/MechanisticInterpretability/PreNormGLUBilinearParityAndBalancedSignature.lean) · [Cubic Guide](StandaloneProofs/MechanisticInterpretability/GatedMLPCubicTensorAndOvercompleteJennrichRecovery.md))  
   Summing $B(x) + B(-x)$ cancels the skip connection, gate nonlinearity, and RMSNorm square root at once (`prenorm_glu_residual_antipodal_collapse`). Companion counterexamples show two indefinite neurons can sum to $3I_2 \succ 0$, or $6I_2$ with zero cubic tensor.

2. **Exact 1D quartic test for LayerNorm / RMSNorm ball margins** ([Guide](StandaloneProofs/MechanisticInterpretability/NormalizedBallReadoutConvexityAndControlFlip.md) · [Lean](StandaloneProofs/MechanisticInterpretability/NormalizedBallReadoutConvexityAndControlFlip.lean))  
   Zero-relaxation-gap `iff` reducing universal normalized linear readout checks on any Euclidean ball ($\dim \ge 2$) to a 1D radical-free quartic (`threshold_iff`, `biased_prenorm_ball_margin_ge_iff`), plus the exact convexity dichotomy.

3. **Real-feasible / IEEE-754 `binary32`-infeasible 3-edge cycle** ([Guide](StandaloneProofs/FloatingPointVerification/IEEE754Binary32RankAndMonotoneAbstractDomain.md) · [Lean](StandaloneProofs/FloatingPointVerification/IEEE754Binary32RankAndMonotoneAbstractDomain.lean))  
   A linear system on $[1, 1+\mathrm{ulp}]^2$ has positive real slack $+\frac{1}{2}\mathrm{ulp}$ but zero `binary32` solutions. The floor-rank Galois connection (`b32_galoisConnection`) refutes it in three contractions where outward-rounded interval boxes fail.

4. **Shapley curl floor & `cLWE` backdoor noise pincer** ([Attribution Guide](StandaloneProofs/MechanisticInterpretability/MobiusHarsanyiAttributionAndSharedResponseReconciliation.md) · [Lean](StandaloneProofs/MechanisticInterpretability/MobiusHarsanyiAttributionAndSharedResponseReconciliation.lean) · [Backdoor Guide](StandaloneProofs/ModelEditingAndSafety/BonamiBecknerNoiseOperatorAndCLWETrojanPincer.md) · [Lean](StandaloneProofs/ModelEditingAndSafety/BonamiBecknerNoiseOperatorAndCLWETrojanPincer.lean))  
   Every additive attribution rule (Shapley included) incurs exact error $R^2/4$ ($L^2$) and $|R|/4$ ($L^\infty$) on any 2-face with interaction residue $R$. For backdoors, Bonami–Beckner noise-operator $T_\rho$ ($L^2$ spectral damping) + `cLWE` coset annihilators force an explicit stealth-vs-noise pincer (`clwe_coset_indicator_exponential_noise_collapse`).

5. **Kruskal 3-way tensor uniqueness & Habiro $H^1$ vanishing** ([Kruskal Guide](StandaloneProofs/MechanisticInterpretability/KruskalThreeWayTensorUniqueness.md) · [Lean](StandaloneProofs/MechanisticInterpretability/KruskalThreeWayTensorUniqueness.lean) · [Habiro Guide](StandaloneProofs/NumberTheory/HabiroQPrismaticFrobeniusAndMotivicCohomology.md) · [Lean](StandaloneProofs/NumberTheory/HabiroQPrismaticFrobeniusAndMotivicCohomology.lean))  
   Full mechanization of Kruskal (1977) over arbitrary fields ($k_A + k_B + k_C \ge 2R + 2$), alongside all-weights unramified polynomial Habiro $H^1$ vanishing.

---

## Quick Start

Requires Lean 4 (`elan`, auto-pinned to `v4.32.1` via [`lean-toolchain`](lean-toolchain)) and Python 3 (stdlib only). Single-file checks take ~15–30s after `lake exe cache get`; a cold full 95-file build + audit takes several minutes.

```bash
# 1. Download prebuilt Mathlib oleans
lake exe cache get

# 2. Verify a single proof (~15-30s)
lake env lean -DwarningAsError=true StandaloneProofs/MechanisticInterpretability/PreNormGLUBilinearParityAndBalancedSignature.lean
python -B -O scripts/audit.py StandaloneProofs/MechanisticInterpretability/PreNormGLUBilinearParityAndBalancedSignature.lean

# 3. Or build & audit all 95 files
python -B -O scripts/audit.py
```

---

## What's Inside

| Category | Files | Focus |
|---|---:|---|
| [**Mechanistic Interpretability**](StandaloneProofs/MechanisticInterpretability/README.md) | 22 | Gated-MLP algebra, radial collapse & quadratic tomography, Kruskal/Jennrich recovery, attention gauge, superposition/SAE, attribution, decision topology |
| [**Model Editing & Safety**](StandaloneProofs/ModelEditingAndSafety/README.md) | 10 | Gram/Farkas editing, S-Lemma/Calabi convexity, nonlinear LEACE, LoRA/task arithmetic, trojan pincers, DPO |
| [**Floating-Point Verification**](StandaloneProofs/FloatingPointVerification/README.md) | 8 | `binary32` Galois & octagon domains, Higham cancellation, `bfloat16` argmax reversals, SmoothQuant/$E_8$, `Q16.16` quadratic dynamics |
| [**Optimization & Learning Theory**](StandaloneProofs/OptimizationAndLearningTheory/README.md) | 11 | Neural Noether drift, Muon/polar descent, PAC-Bayes, KL–Gibbs RLHF, GRPO Doob martingales, Blackwell, emergence thresholds & polynomial VC walls |
| [**Automata & Observability**](StandaloneProofs/AutomataAndObservability/README.md) | 9 | Coalgebraic bisimulation, SSMs/DeltaNet, Schur–Jury & Bernstein enclosures, CoT parity, attention memory widths, entropy & diffusion walls |
| [**Discrete Hodge & Transport**](StandaloneProofs/DiscreteHodgeAndTransport/README.md) | 6 | Weighted Hodge decomposition, cycle arbitrage & audits, Cheeger oversmoothing, Sinkhorn, Onsager EPR |
| [**Sheaf Descent & Topology**](StandaloneProofs/SheafDescentAndTopology/README.md) | 8 | Čech & Boolean-frame descent, cellular sheaves, slice lifting & hyperboloid gluing, Eckmann–Hodge Betti, Leray nerves, tropical ReLU, CSPs |
| [**Cross-Field Bridges**](StandaloneProofs/CrossFieldBridges/README.md) | 7 | Strassen tensor rank, Eventown/Fourier & Boolean-cube minimax walls, Lawvere fixed points, Eisenberg–Noe clearing, POMDP opacity |
| [**Number Theory**](StandaloneProofs/NumberTheory/README.md) *(late-stage branch)* | 14 | Mason–Stothers, $p$-derivations, conditional `abc`/Roth/Subspace, Habiro cohomology, Hecke/Brandt, Selberg sieve |

**Totals** ([`docs/THEOREM_INDEX.md`](docs/THEOREM_INDEX.md)): **95** files · **239,604** lines · **11,032** named theorems (**24,718** kernel theorems) · `0 sorry` · standard 3 axioms.

---

## Attribution & Scope

Every file carries explicit provenance badges (`Mechanization of Known Theorem`, `Exact Sharpening / Boundary Counterexample`, `Conditional Reduction / Cross-Domain Bridge`, or `No Prior Art Found`) backed by literature logs ([ML & Verification](docs/PRIOR_ART_02_VERIFICATION_ML_EDITING.md) · [Hodge, Automata & Topology](docs/PRIOR_ART_03_HODGE_AUTOMATA_TOPOLOGY.md) · [Number Theory](docs/PRIOR_ART_01_NUMBER_THEORY.md) · [`REFERENCES.bib`](REFERENCES.bib) · [`CITATION.cff`](CITATION.cff)).

- **Hypothesis boundaries:** Every theorem holds strictly within its stated assumptions; minimal counterexamples sit in the same files where dropping a hypothesis breaks the result.
- **Companion-guide empirical notes:** `## Research Context` sections summarize separate motivating weight-space experiments and are **not** certified by Lean.
- **Conditional number theory & Levent Alpöge:** No file claims an unconditional proof of `abc` over $\mathbb{Q}$, Effective Roth/Subspace/Mordell, RH/ERH, or Ramanujan–Petersson; open conjectures enter as explicit `Prop` hypotheses. Where files examine interfaces from **Levent Alpöge's** December 7, 2026 proof-free `statements_only.tar.gz` packet, he is credited explicitly; nothing here duplicates or supplies his forthcoming proofs.

---

## License & Provenance

- **Lean code & scripts:** Apache License 2.0 ([`LICENSE`](LICENSE)).
- **Markdown guides & docs:** CC BY 4.0 ([`LICENSE-docs.txt`](LICENSE-docs.txt)).

*Provenance:* Extracted, refactored to `import Mathlib`-only, and independently literature-audited from the broader `ATLAS-RELIC` formalization effort. Only self-contained mathematical, interpretability, and verification theorems are included here.
