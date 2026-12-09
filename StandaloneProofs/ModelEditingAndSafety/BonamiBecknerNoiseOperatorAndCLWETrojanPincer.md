# Bonami–Beckner Noise Operator $T_\rho$ ($L^2$ Spectral Damping) and the cLWE Trojan Pincer

## Problem & Main Results

Cryptographically stealthy backdoors (such as planted continuous-LWE or high-dual-distance code triggers) evade low-degree statistical and tensor audits by matching all degree-$\le d$ moments of clean inputs. Does hiding from low-degree detectors carry an unavoidable physical cost under input smoothing?

This file proves an exact spectral visibility-versus-noise pincer across three harmonic-analysis domains—Boolean Walsh–Fourier, continuous Gaussian Fourier, and Ornstein–Uhlenbeck Hermite expansions:

1. **Discrete Poisson dual-distance invisibility wall.** On $(\mathbb{Z}/2\mathbb{Z})^n$, the character sum over an additive binary code $C$ vanishes outside its dual code $C^\perp$ and equals $|C|$ on $C^\perp$. Consequently, if the dual code $C^\perp$ has minimum Hamming weight $> d$, then every coset $x_0 + C$ has identical degree-$\le d$ Walsh moments to the uniform hypercube, making cosets indistinguishable by any degree-$\le d$ polynomial test. Orthogonality also extends verbatim to arbitrary $q$-ary discrete tori $(\mathbb{Z}/q\mathbb{Z})^n$.
2. **Boolean Bonami–Beckner noise operator $T_\rho$ ($L^2$ spectral damping) pincer.** For the Walsh noise operator $T_\rho$ ($0 \le \rho \le 1$), $T_\rho \chi_S = \rho^{|S|}\chi_S$. Splitting centered energy $E(f) = \sum_{S \neq \emptyset} \widehat{f}(S)^2$ at degree $d$ into low-degree visibility $V_d(f) = \sum_{1 \le |S| \le d} \widehat{f}(S)^2$ and high-degree energy $H_d(f) = \sum_{|S| > d} \widehat{f}(S)^2$ yields the exact upper bound
   $$E(T_\rho f) \le V_d(f) + \rho^{2(d+1)} H_d(f).$$
   Whenever a trigger hides all degree-$\le d$ moments ($V_d(f) = 0$)—including any indicator of a coset whose dual distance exceeds $d$—smoothing collapses its entire variance exponentially: $E(T_\rho f) \le \rho^{2(d+1)} E(f)$.
3. **Continuous cLWE antipodal annihilation and Gaussian/OU pincers.** Along a cLWE pancake cosine wave $\cos(\theta)$, a symmetric antipodal probe at the Nyquist offset $\delta = \pi/2$ cancels the oscillation identically: $\frac{1}{2}(\cos(\theta+\pi/2)+\cos(\theta-\pi/2)) = 0$. Under Gaussian frequency damping $\exp(-\sigma^2 \xi_k^2)$ on spectral energies $E_k \ge 0$, splitting the spectrum at cutoff $\Gamma$ gives
   $$\sum_k E_k e^{-\sigma^2 \xi_k^2} \le \sum_{\xi_k^2 < \Gamma^2} E_k + e^{-\sigma^2 \Gamma^2} \sum_{\xi_k^2 \ge \Gamma^2} E_k,$$
   so pure high-frequency cLWE pancakes collapse super-exponentially ($\le e^{-\sigma^2\Gamma^2} E$) while any low-frequency mode with $\xi_k^2 \le \Omega^2$ retains at least $1 - \sigma^2\Omega^2$ of its energy. The identical spectral-damping pincer holds on finite degree-indexed mode sums under $\rho^{2m}$ weighting: degree-$> d$ stealth forces $E_{\text{OU}} \le \rho^{2(d+1)} E$.

## How the Proof Works

Every pincer in the file relies on the same two-step mechanism: orthogonality converts spatial variance into a nonnegative spectral sum, and monotonicity of the damping kernel ($\rho^{2|S|}$, $e^{-\sigma^2 \xi_k^2}$, or $\rho^{2m}$) splits that sum at the stealth degree $d$ (or frequency cutoff $\Gamma$).

On $\{0, 1\}^n$, `walshChar_orthogonality` is proved by picking a coordinate $i_0 \in S \triangle T$ and pairing each $x$ with its coordinate-flipped partner `flipCoord i₀ x`, which negates $\chi_S(x)\chi_T(x)$ and forces the sum to zero. For an additive code $C \le (\mathbb{Z}/2\mathbb{Z})^n$, translating by a witness $c \in C$ with $\langle u, c\rangle = 1$ gives $\sum_{x \in C} (-1)^{\langle u, x\rangle} = -\sum_{x \in C} (-1)^{\langle u, x\rangle} = 0$, proving the dual-code dichotomy (`subgroup_character_sum_dichotomy`). Applying Parseval to $T_\rho f$ multiplies each squared Fourier coefficient $\widehat{f}(S)^2$ by $\rho^{2|S|}$. Since $0 \le \rho \le 1$, every mode with $|S| \ge 1$ satisfies $\rho^{2|S|} \le 1$ and every mode with $|S| \ge d+1$ satisfies $\rho^{2|S|} \le \rho^{2(d+1)}$.

**Concrete worked witness (parity / repetition-dual coset).** Let $C \subset (\mathbb{Z}/2\mathbb{Z})^n$ be the even-parity hyperplane $\{x : \sum_i x_i = 0\}$. Its dual code is $C^\perp = \{0, \mathbf{1}\}$, which has dual distance $n > n - 1$. By `clwe_coset_indistinguishable_by_low_degree_polynomials`, the coset indicator $1_C$ matches the uniform hypercube on every polynomial of degree $\le n - 1$ ($V_{n-1}(1_C) = 0$). By `clwe_coset_indicator_exponential_noise_collapse`, passing $1_C$ through $T_\rho$ collapses its centered variance by the factor $\rho^{2n}$—at $\rho = 1/2$ and $n = 10$, less than $2^{-20}$ of its energy survives, while any degree-$1$ clean feature retains $\rho^2 = 1/4$. In the continuous domain, using $e^{-u} \ge 1 - u$ (`low_freq_gaussian_retention_lower_bound`), choosing $\sigma$ with $\sigma^2\Omega^2 \ll 1 \ll \sigma^2\Gamma^2$ simultaneously preserves benign low-frequency energy and erases the cLWE band.

## Prior Art & Exact Scope

**Attribution.** The Boolean noise operator $T_\rho$ and Ornstein–Uhlenbeck spectral damping go back to Bonami (*Ann. Inst. Fourier* 1970) and Beckner (*Ann. Math.* 1975), with O'Donnell (*Analysis of Boolean Functions*, 2014) as the standard Boolean Fourier reference. Dual-distance vanishing of low-degree moments is due to Chor, Goldreich, Håstad, Friedman, Rudich & Smolensky (*FOCS* 1985). LWE and dual-lattice Fourier smoothing originate in Regev (*STOC* 2005 / *J. ACM* 2009); continuous LWE Gaussian pancakes are due to Bruna, Regev, Song & Tang (*STOC* 2021); undetectable cryptographic backdoors are due to Goldwasser, Kim, Vaikuntanathan & Zamir (*FOCS* 2022).

**Exact scope.** The Boolean theorems work directly on the finite hypercube `Fin n → Fin 2` and finite additive subgroups of `Fin n → ZMod 2`, proving exact $L^2$ Parseval spectral damping of $T_\rho$ (not $L^p \to L^q$ hypercontractivity). The continuous Gaussian and Ornstein–Uhlenbeck theorems are proved directly on finite spectral / degree-indexed mode sums (`Fin K` and `Fin M`) with explicit multiplier factors $e^{-\sigma^2 \xi_k^2}$ and $\rho^{2m}$; they do not construct Lebesgue or Gaussian measure-theoretic convolution integrals, nor do they contradict cryptographic hardness of LWE/cLWE. They establish an information-theoretic tradeoff: stealth against degree-$\le d$ audits forces exponential fragility under input smoothing.

## Research Context

Pure theoretical / structural result (no empirical model run); developed to establish information-theoretic and cryptographic-hardness detection walls for stealth neural backdoors by coupling discrete Boolean Bonami–Beckner noise-operator $T_\rho$ ($L^2$ spectral damping) with continuous Gaussian and Ornstein–Uhlenbeck cLWE (continuous Learning With Errors) spectral collapse and discrete Poisson dual-distance extraction bounds. Checked via planted synthetic backdoor unit tests.

## Map to the Lean File

All results are mechanized in [BonamiBecknerNoiseOperatorAndCLWETrojanPincer.lean](./BonamiBecknerNoiseOperatorAndCLWETrojanPincer.lean) (`0 sorry`, standard Lean axioms only).

| Mathematical claim | Verified Lean declaration(s) |
|---|---|
| Boolean Walsh orthogonality & Parseval identity | `walshChar_orthogonality`, `walshChar_parseval`, `card_boolCube` |
| Additive-code character dichotomy & discrete Poisson summation | `subgroup_character_sum_dichotomy`, `discrete_poisson_boolean_coset` |
| Dual-distance $> d$ erases degree-$\le d$ moments & polynomials | `clwe_dual_distance_erases_low_degree_moments`, `clwe_coset_indistinguishable_by_low_degree_polynomials` |
| Arbitrary-modulus $q$-ary torus character orthogonality | `torusChar_orthogonality`, `zmodChar`, `torusChar` |
| Bonami–Beckner operator $T_\rho$ diagonalization & Parseval energy | `walshNoiseOp_walshChar`, `walshCoeff_walshNoiseOp`, `walshNoiseOp_parseval_energy`, `centeredWalshEnergy_split` |
| Boolean no-free-trojan pincer & coset exponential collapse | `spectral_variance_pincer_weights`, `no_free_trojan_variance_pincer`, `stealthed_trigger_exponential_collapse`, `clwe_coset_indicator_exponential_noise_collapse` |
| Continuous cLWE antipodal Nyquist annihilation | `cos_symmetric_antipodal_smoothing`, `nyquist_antipodal_probe_annihilates_clwe`, `trig_wave_symmetric_antipodal_smoothing` |
| Gaussian Fourier & Ornstein–Uhlenbeck Hermite pincers | `gaussian_fourier_pincer_clwe`, `pure_clwe_pancake_superexponential_collapse`, `low_freq_gaussian_retention_lower_bound`, `ou_hermite_no_free_trojan_pincer`, `stealth_hermite_detector_exponential_collapse` |
