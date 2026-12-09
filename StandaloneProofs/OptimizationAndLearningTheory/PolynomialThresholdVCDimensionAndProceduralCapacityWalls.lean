import Mathlib

/-!
# Polynomial-Threshold VC Dimension, Sauer–Shelah–Perles Growth, Radon Halfspace Ceilings & Procedural Boundary-Neuron Capacity Walls

A self-contained Lean 4 formalization of classical combinatorial and geometric VC-dimension
theory lifted through Veronese feature maps and $H$-fold Boolean combinations to finite-parameter
procedural boundary neurons (including iterated complex-quadratic escape-time conjunctions):

1. **Part I — Sauer–Shelah–Perles Growth Lemma & Exponential Gap:**
   - Defines shattering (`Shatters`), finite VC-dimension ceilings (`VCDimLe`,
     `vcDimLe_iff_no_shatter_succ`), trace/growth count (`growthCount`,
     `shatters_iff_growthCount_eq_pow_two`), and the Sauer binomial sum
     $\Phi(n, d) = \sum_{i=0}^{d} \binom{n}{i}$ (`sauerSum`).
   - Proves the full inductive **Sauer–Shelah–Perles Lemma** (`sauer_shelah_card_le`): any
     concept class $C$ on an $n$-element universe shattering no $(d+1)$-subset satisfies
     $|C| \le \sum_{i=0}^{d} \binom{n}{i}$, together with the polynomial envelope
     $\Phi(n, d) \le (n + 1)^d$ (`sauerSum_le_succ_pow`) and the strict exponential gap
     $\Phi(n, d) < 2^n$ for all $d < n$ (`sauerSum_strict_lt_pow_two`,
     `sauer_shelah_strict_lt_pow_two`).
   - Bridges directly to arbitrary Boolean hypothesis classes $H \subseteq \{0, 1\}^X$ via
     `DichotomiesOn`, `HypShatters`, `HypVCDimLe`, and `sauer_shelah_dichotomies_le`.

2. **Part II — Radon's Partition Theorem & Linear/Affine Halfspace VC Ceilings:**
   - Proves **Radon's partition theorem** (`radon_partition_exists`,
     `radon_convexHull_inter_nonempty`): any $d + 2$ points in $\mathbb{R}^d$ admit a disjoint
     nonempty partition $(P, N)$ whose convex hulls intersect, derived directly from linear
     dependence of $d + 2$ lifted vectors in $\mathbb{R}^{d+1}$ via `Module.finrank`.
   - Deduces the exact **affine halfspace VC ceiling** (`affine_halfspace_not_shatter`,
     `affine_halfspace_vc_le`: $\operatorname{VC}(\mathcal{H}_{\mathrm{aff}}^d) \le d + 1$) and
     the **homogeneous linear halfspace VC ceiling** (`linear_halfspace_not_shatter`,
     `linear_halfspace_vc_le`: $\operatorname{VC}(\mathcal{H}_{\mathrm{lin}}^d) \le d$).
   - Exhibits sharp attainment witnesses showing that the $d$ standard basis vectors are shattered
     by homogeneous linear halfspaces (`linear_halfspace_shatters_basis`) and the $d + 1$ simplex
     vertices $\{0, e_1, \dots, e_d\}$ are shattered by affine halfspaces
     (`affine_halfspace_shatters_simplex`).

3. **Part III — Veronese Feature-Map Lifting & Degree-$D$ Polynomial Threshold VC Wall:**
   - For any finite feature map $\Phi : X \to \mathbb{R}^M$, proves that the induced threshold
     class $\{x \mapsto [\langle \theta, \Phi(x) \rangle \ge 0]\}$ has VC dimension $\le M$
     (`feature_threshold_vc_le`, `feature_threshold_dichotomies_le`,
     `feature_threshold_not_shatter_of_gt`), with analogous bounds for $\le 0$ and affine feature
     thresholds (`featureLe_threshold_vc_le`, `affineFeature_threshold_vc_le`).
   - Proves the exact stars-and-bars monomial dimension identity
     $|\{\alpha \in \mathbb{N}^p : \sum_i \alpha_i \le D\}| = \binom{p + D}{D}$
     (`card_degLeFinset`), constructs the explicit Veronese monomial lift (`veroneseMap`,
     `mvPolynomial_eval_eq_dotProd_veronese`), and deduces the degree-$D$ polynomial threshold VC
     ceiling (`polynomial_threshold_vc_le_monomial_dim`, `polynomial_threshold_dichotomies_le`)
     with sharp attainment at $D = 1$ (`polyThreshold_one_shatters_simplex`).
   - Dualizes to **parameter-space polynomial families** (`ParamPolyThresholdClass`,
     `param_poly_threshold_vc_le`, `param_poly_affine_threshold_vc_le`): over any input domain $X$,
     any family $x \mapsto [G(x)(\Theta) \le 0]$ whose score is a degree-$\le D$ polynomial in
     $\Theta \in \mathbb{R}^p$ has VC dimension $\le \binom{p + D}{D}$ (or $+ 1$ with a free
     threshold bias).

4. **Part IV — $H$-Fold Boolean Combinations & Procedural Boundary-Neuron Capacity Walls:**
   - Proves the general product growth bound for arbitrary $H$-fold Boolean combinations and
     conjunctions of hypothesis classes (`boolean_combination_dichotomies_le_prod`,
     `conjunction_dichotomies_le_prod`, `boolean_combination_sauer_bound`,
     `boolean_combination_poly_bound`).
   - Proves the elementary near-linear polynomial-vs-exponential crossing lemma
     $(m + 1)^D < 2^m$ for all $m \ge D (2 \lfloor \log_2 D \rfloor + 5) + 1$
     (`succ_pow_lt_two_pow_near_linear`) and derives explicit finite shattering ceilings for
     $H$-fold Boolean combinations (`boolean_combination_cannot_shatter_large_m`,
     `boolean_combination_vc_le`).
   - Instantiates the framework to $p$-parameter degree-$D_k$ procedural conjunctions
     (`procedural_conjunction_dichotomies_le`, `procedural_conjunction_cannot_shatter_large_m`,
     `procedural_conjunction_vc_le`) and specifically to iterated complex-quadratic escape-time
     predicates $\bigwedge_{k=1}^{H} (\|P_k(c_\Theta(x))\|^2 \le R_k^2)$ (`paramQuadNormSqPoly`,
     `paramQuadNormSqPoly_totalDegree_le`, `complex_quad_escape_dichotomies_le`,
     `complex_quad_escape_cannot_shatter_large_m`, `complex_quad_escape_vc_le`), including the
     3-parameter axis-aligned `Quadro` aperture (`quadroAperture`, `quadro_escape_vc_le`).

## Prior Art & Attribution

- **Provenance Badge:** `Mechanization of Known Theorem` (Parts I–III: Sauer–Shelah–Perles lemma,
  Radon's partition theorem, linear/affine/polynomial threshold VC ceilings, and $H$-fold Boolean
  combination product growth bounds) + `Conditional Reduction / Cross-Domain Bridge` (Part IV:
  parameter-space Veronese linearization and symbolic degree-$2^k$ instantiation to iterated
  complex-quadratic escape-time conjunctions and the 3-parameter `Quadro` boundary neuron).
- **Verified Literature Citations:**
  - **Johann Radon**, "Mengen konvexer Körper, die einen gemeinsamen Punkt enthalten,"
    *Mathematische Annalen* 83:113–115, 1921 (Radon's partition theorem in $\mathbb{R}^d$).
  - **Thomas M. Cover**, "Geometrical and statistical properties of systems of linear inequalities
    with applications in pattern recognition," *IEEE Transactions on Electronic Computers*
    EC-14(3):326–334, 1965 (dichotomy counting for linear and polynomial-feature thresholds).
  - **Hugh E. Warren**, "Lower bounds for approximation by nonlinear manifolds," *Transactions of
    the American Mathematical Society* 133(1):167–178, 1968; **Paul W. Goldberg & Mark R. Jerrum**,
    "Bounding the Vapnik–Chervonenkis dimension of concept classes parameterized by real numbers,"
    *Machine Learning* 18(2–3):131–148, 1995 (tighter real-algebraic Betti-number VC bounds
    $O(p \log(H D))$ for semi-algebraic / polynomial-threshold families).
  - **Vladimir N. Vapnik & Alexey Ya. Chervonenkis**, "On the uniform convergence of relative
    frequencies of events to their probabilities," *Theory of Probability and Its Applications*
    16(2):264–280, 1971 (VC dimension and growth function).
  - **Norbert Sauer**, "On the density of families of sets," *Journal of Combinatorial Theory,
    Series A* 13(1):145–147, 1972; **Saharon Shelah**, "A combinatorial problem; stability and
    order for models and theories in infinitary languages," *Pacific Journal of Mathematics*
    41(1):247–261, 1972 (Sauer–Shelah–Perles lemma).
  - **Martin Anthony & Peter L. Bartlett**, *Neural Network Learning: Theoretical Foundations*,
    Cambridge University Press, 1999 (VC bounds for linear, polynomial, and $H$-fold Boolean
    combinations of threshold units).
  - **Dağlı, Dağlı & Dağlı**, `arXiv:2612.10752` (2026) (finite-parameter complex-quadratic
    procedural boundary neurons and the 3-parameter axis-aligned `Quadro` escape-time aperture).

## Scope & Non-Claims

- **Veronese linearization vs. real-algebraic geometry (Warren / Milnor–Thom / Goldberg–Jerrum):**
  Part III and Part IV establish the elementary Veronese linearization upper bound
  $M_k = \binom{p + D_k}{D_k}$ per degree-$D_k$ polynomial threshold in $p$ variables, yielding a
  total effective dimension $M_{\mathrm{tot}} = \sum_{k < H} \binom{p + D_k}{D_k}$ and VC ceiling
  $O(M_{\mathrm{tot}} \log M_{\mathrm{tot}})$ using purely combinatorial and linear-algebraic
  proofs (Sauer–Shelah–Perles + Radon). For free-coefficient degree-$D$ polynomial thresholds on
  $\mathbb{R}^p$ (`PolyThresholdClass p D`), the bound $\binom{p + D}{D}$ is sharp (as
  explicitly witnessed at $D = 1$ by `polyThreshold_one_shatters_simplex`). For low-parameter
  algebraic families with $p \ll \binom{p + D}{D}$ (such as $p = 3$ complex-quadratic iterations
  of degree $D_k = 2^k$), **Warren (1968)**, **Milnor–Thom (1964–1965)**, and
  **Goldberg–Jerrum (1995)** tighten the degree dependence from $\binom{p + D}{D}$ down to
  $O(p \log(H D))$ (hence $O(p H)$ for $D_k = 2^k$) using Morse-theoretic Betti-number bounds on
  real semi-algebraic varieties; those real-algebraic topology bounds are **not** formalized here.
- **Combinatorial capacity ceilings vs. probabilistic generalization:** This file proves exact
  deterministic dichotomy bounds and finite shattering impossibility ceilings. Probabilistic
  uniform-convergence theorems (double-sample symmetrization, Hoeffding/McDiarmid concentration,
  and PAC sample-complexity tails) are outside the scope of this module.
- **Exact real arithmetic:** Complex-quadratic escape-time predicates in Part IV are analyzed over
  exact $\mathbb{R}$ and $\mathbb{C}$, without finite-precision quantization or rounding effects.
-/

set_option autoImplicit false

namespace StandaloneProofs.OptimizationAndLearningTheory.PolynomialThresholdVCDimensionAndProceduralCapacityWalls

open scoped BigOperators Classical

/-! ## Part I — Sauer–Shelah–Perles Growth Lemma & Exponential Gap -/

/-- A finite set family `C` shatters a finite set `A` if every subset `T ⊆ A` is realized as
`c ∩ A` for some `c ∈ C`. -/
def Shatters {α : Type*} [DecidableEq α] (C : Finset (Finset α)) (A : Finset α) : Prop :=
  ∀ T ⊆ A, ∃ c ∈ C, c ∩ A = T

/-- `VCDimLe C d` states that every set shattered by `C` has cardinality at most `d`. -/
def VCDimLe {α : Type*} [DecidableEq α] (C : Finset (Finset α)) (d : ℕ) : Prop :=
  ∀ A : Finset α, Shatters C A → A.card ≤ d

/-- The number of distinct traces (restrictions) of `C` on a finite universe `U`. -/
def growthCount {α : Type*} [DecidableEq α] (C : Finset (Finset α)) (U : Finset α) : ℕ :=
  (C.image (fun c => c ∩ U)).card

/-- The Sauer–Shelah–Perles binomial partial sum `Φ(n, d) = ∑_{i=0}^{d} C(n, i)`. -/
def sauerSum (n d : ℕ) : ℕ :=
  ∑ i ∈ Finset.range (d + 1), Nat.choose n i

lemma shatters_subset {α : Type*} [DecidableEq α] {C : Finset (Finset α)} {A B : Finset α}
    (hB : Shatters C B) (hAB : A ⊆ B) : Shatters C A := by
  intro T hTA
  obtain ⟨c, hcC, hcT⟩ := hB T (hTA.trans hAB)
  refine ⟨c, hcC, ?_⟩
  ext x
  simp only [Finset.mem_inter]
  constructor
  · rintro ⟨hxc, hxA⟩
    have hxB : x ∈ B := hAB hxA
    have : x ∈ c ∩ B := Finset.mem_inter.mpr ⟨hxc, hxB⟩
    rwa [hcT] at this
  · intro hxT
    have hxB : x ∈ c ∩ B := by rwa [hcT]
    exact ⟨(Finset.mem_inter.mp hxB).1, hTA hxT⟩

lemma vcDimLe_iff_no_shatter_succ {α : Type*} [DecidableEq α]
    (C : Finset (Finset α)) (d : ℕ) :
    VCDimLe C d ↔ ∀ A : Finset α, A.card = d + 1 → ¬ Shatters C A := by
  constructor
  · intro hvc A hcard hsh
    have := hvc A hsh
    omega
  · intro hno A hsh
    by_contra hgt
    have hle : d + 1 ≤ A.card := by omega
    obtain ⟨B, hBA, hBcard⟩ := Finset.exists_subset_card_eq hle
    exact hno B hBcard (shatters_subset hsh hBA)

lemma vcDimLe_mono {α : Type*} [DecidableEq α] {C : Finset (Finset α)} {d₁ d₂ : ℕ}
    (h : VCDimLe C d₁) (hd : d₁ ≤ d₂) : VCDimLe C d₂ :=
  fun A hsh => (h A hsh).trans hd

lemma trace_subset_powerset {α : Type*} [DecidableEq α]
    (C : Finset (Finset α)) (U : Finset α) :
    C.image (fun c => c ∩ U) ⊆ U.powerset := by
  intro T hT
  rcases Finset.mem_image.mp hT with ⟨c, _, rfl⟩
  exact Finset.mem_powerset.mpr Finset.inter_subset_right

lemma shatters_iff_trace_eq_powerset {α : Type*} [DecidableEq α]
    (C : Finset (Finset α)) (A : Finset α) :
    Shatters C A ↔ C.image (fun c => c ∩ A) = A.powerset := by
  constructor
  · intro hsh
    apply Finset.Subset.antisymm (trace_subset_powerset C A)
    intro T hT
    obtain ⟨c, hcC, hcT⟩ := hsh T (Finset.mem_powerset.mp hT)
    exact Finset.mem_image.mpr ⟨c, hcC, hcT⟩
  · intro heq T hTA
    have hmem : T ∈ C.image (fun c => c ∩ A) := by
      rw [heq]
      exact Finset.mem_powerset.mpr hTA
    exact Finset.mem_image.mp hmem

lemma shatters_iff_growthCount_eq_pow_two {α : Type*} [DecidableEq α]
    (C : Finset (Finset α)) (A : Finset α) :
    Shatters C A ↔ growthCount C A = 2 ^ A.card := by
  rw [shatters_iff_trace_eq_powerset, growthCount]
  constructor
  · intro h
    rw [h, Finset.card_powerset]
  · intro hcard
    exact Finset.eq_of_subset_of_card_le (trace_subset_powerset C A)
      (by rw [Finset.card_powerset, hcard])

lemma sauerSum_zero_right (n : ℕ) : sauerSum n 0 = 1 := by
  simp [sauerSum]

lemma sauerSum_zero_left (d : ℕ) : sauerSum 0 d = 1 := by
  induction d with
  | zero => simp [sauerSum]
  | succ d ih =>
    unfold sauerSum at ih ⊢
    rw [Finset.sum_range_succ, ih, Nat.choose_zero_succ]

lemma sauerSum_succ_succ (n d : ℕ) :
    sauerSum (n + 1) (d + 1) = sauerSum n (d + 1) + sauerSum n d := by
  unfold sauerSum
  rw [Finset.sum_range_succ', Finset.sum_range_succ' (fun i => Nat.choose n i) (d + 1)]
  simp only [Nat.choose_zero_right, Nat.choose_succ_succ, Nat.succ_eq_add_one]
  rw [Finset.sum_add_distrib]
  omega

lemma sauerSum_mono_right {n d₁ d₂ : ℕ} (h : d₁ ≤ d₂) : sauerSum n d₁ ≤ sauerSum n d₂ := by
  unfold sauerSum
  exact Finset.sum_le_sum_of_subset (Finset.range_mono (Nat.add_le_add_right h 1))

lemma sauerSum_eq_two_pow_of_ge {n d : ℕ} (h : n ≤ d) : sauerSum n d = 2 ^ n := by
  unfold sauerSum
  have hsub : Finset.range (n + 1) ⊆ Finset.range (d + 1) :=
    Finset.range_mono (Nat.add_le_add_right h 1)
  have hsum : ∑ i ∈ Finset.range (d + 1), Nat.choose n i =
      ∑ i ∈ Finset.range (n + 1), Nat.choose n i := by
    symm
    apply Finset.sum_subset hsub
    intro i _ hi
    have hgt : n < i := by
      simp only [Finset.mem_range] at hi
      omega
    exact Nat.choose_eq_zero_of_lt hgt
  rw [hsum, Nat.sum_range_choose]

lemma sauerSum_le_two_pow (n d : ℕ) : sauerSum n d ≤ 2 ^ n := by
  by_cases h : d ≤ n
  · rw [← sauerSum_eq_two_pow_of_ge (le_refl n)]
    exact sauerSum_mono_right h
  · rw [sauerSum_eq_two_pow_of_ge (by omega)]

/-- Strict exponential gap: whenever `d < n`, `∑_{i ≤ d} C(n, i) < 2^n`. -/
theorem sauerSum_strict_lt_pow_two {n d : ℕ} (h : d < n) : sauerSum n d < 2 ^ n := by
  rw [← Nat.sum_range_choose n]
  unfold sauerSum
  have hsub : Finset.range (d + 1) ⊆ Finset.range (n + 1) :=
    Finset.range_mono (by omega)
  have hmem : n ∈ Finset.range (n + 1) \ Finset.range (d + 1) := by
    simp only [Finset.mem_sdiff, Finset.mem_range]
    omega
  have hsplit := Finset.sum_sdiff hsub (f := fun i => Nat.choose n i)
  have hpos : 0 < ∑ i ∈ Finset.range (n + 1) \ Finset.range (d + 1), Nat.choose n i := by
    have hle : Nat.choose n n ≤
        ∑ i ∈ Finset.range (n + 1) \ Finset.range (d + 1), Nat.choose n i :=
      Finset.single_le_sum (fun _ _ => Nat.zero_le _) hmem
    rw [Nat.choose_self] at hle
    omega
  omega

/-- Clean universal polynomial upper bound `Φ(n, d) ≤ (n + 1) ^ d` for all `n, d : ℕ`. -/
theorem sauerSum_le_succ_pow (n d : ℕ) : sauerSum n d ≤ (n + 1) ^ d := by
  induction n generalizing d with
  | zero =>
    rw [sauerSum_zero_left]
    simp
  | succ n ih =>
    cases d with
    | zero =>
      rw [sauerSum_zero_right]
      simp
    | succ d =>
      rw [sauerSum_succ_succ]
      have h1 := ih (d + 1)
      have h2 := ih d
      have hmul : (n + 1) ^ (d + 1) + (n + 1) ^ d = (n + 1) ^ d * (n + 2) := by
        rw [pow_succ]
        ring
      have hpow : (n + 1) ^ d * (n + 2) ≤ (n + 1 + 1) ^ (d + 1) := by
        rw [show n + 1 + 1 = n + 2 by omega, pow_succ]
        exact Nat.mul_le_mul_right (n + 2) (Nat.pow_le_pow_left (by omega) d)
      omega

private lemma card_le_one_of_vcDimLe_zero {α : Type*} [DecidableEq α]
    {C : Finset (Finset α)} (hvc : VCDimLe C 0) : C.card ≤ 1 := by
  by_contra hgt
  have htwo : 1 < C.card := by omega
  obtain ⟨c₁, hc₁, c₂, hc₂, hne⟩ := Finset.one_lt_card.mp htwo
  have hdiff : ∃ x, (x ∈ c₁ ∧ x ∉ c₂) ∨ (x ∈ c₂ ∧ x ∉ c₁) := by
    by_contra hall
    push Not at hall
    apply hne
    ext x
    have := hall x
    tauto
  obtain ⟨x, hx⟩ := hdiff
  have hsh : Shatters C {x} := by
    intro T hT
    rcases Finset.subset_singleton_iff.mp hT with rfl | rfl
    · rcases hx with ⟨_, hx₂⟩ | ⟨_, hx₁⟩
      · refine ⟨c₂, hc₂, ?_⟩
        ext y
        simp only [Finset.mem_inter, Finset.mem_singleton, Finset.notMem_empty, iff_false, not_and]
        rintro hy rfl
        exact hx₂ hy
      · refine ⟨c₁, hc₁, ?_⟩
        ext y
        simp only [Finset.mem_inter, Finset.mem_singleton, Finset.notMem_empty, iff_false, not_and]
        rintro hy rfl
        exact hx₁ hy
    · rcases hx with ⟨hx₁, _⟩ | ⟨hx₂, _⟩
      · refine ⟨c₁, hc₁, ?_⟩
        ext y
        simp only [Finset.mem_inter, Finset.mem_singleton]
        constructor
        · exact And.right
        · rintro rfl; exact ⟨hx₁, rfl⟩
      · refine ⟨c₂, hc₂, ?_⟩
        ext y
        simp only [Finset.mem_inter, Finset.mem_singleton]
        constructor
        · exact And.right
        · rintro rfl; exact ⟨hx₂, rfl⟩
  have hcard := hvc {x} hsh
  simp at hcard

/-- **Sauer–Shelah–Perles Lemma (Full Inductive Proof):** If a finite set family `C` on a finite
universe `U` shatters no subset of size `d + 1` (i.e., `VCDimLe C d`), then
`|C| ≤ ∑_{i=0}^{d} C(|U|, i)`. -/
theorem sauer_shelah_card_le {α : Type*} [DecidableEq α]
    (U : Finset α) (C : Finset (Finset α)) (d : ℕ)
    (hsub : ∀ c ∈ C, c ⊆ U)
    (hvc : VCDimLe C d) :
    C.card ≤ sauerSum U.card d := by
  induction U using Finset.induction_on generalizing C d with
  | empty =>
    rw [Finset.card_empty, sauerSum_zero_left]
    have hCsub : C ⊆ {∅} := by
      intro c hc
      rw [Finset.mem_singleton, Finset.subset_empty.mp (hsub c hc)]
    exact (Finset.card_le_card hCsub).trans (by simp)
  | @insert x U' hxU' ih =>
    cases d with
    | zero =>
      rw [sauerSum_zero_right]
      exact card_le_one_of_vcDimLe_zero hvc
    | succ d' =>
      rw [Finset.card_insert_of_notMem hxU', sauerSum_succ_succ]
      let C_out : Finset (Finset α) := C.filter (fun c => x ∉ c)
      let C_in : Finset (Finset α) := C.filter (fun c => x ∈ c)
      let B : Finset (Finset α) := C_in.image (fun c => c.erase x)
      let C₁ : Finset (Finset α) := C_out ∪ B
      let C₂ : Finset (Finset α) := C_out ∩ B
      -- Step 1: Cardinality split `C.card = C₁.card + C₂.card`
      have hB_card : B.card = C_in.card := by
        apply Finset.card_image_of_injOn
        intro c₁ hc₁ c₂ hc₂ heq
        dsimp only at heq
        have hx₁ : x ∈ c₁ := (Finset.mem_filter.mp hc₁).2
        have hx₂ : x ∈ c₂ := (Finset.mem_filter.mp hc₂).2
        rw [← Finset.insert_erase hx₁, ← Finset.insert_erase hx₂, heq]
      have hC_card : C.card = C₁.card + C₂.card := by
        have hpart : C.card = C_out.card + C_in.card := by
          have h := Finset.card_filter_add_card_filter_not (s := C) (p := fun c => x ∉ c)
          simpa [C_out, C_in] using h.symm
        have hui := Finset.card_union_add_card_inter C_out B
        change C.card = (C_out ∪ B).card + (C_out ∩ B).card
        omega
      -- Step 2: Every member of `C₁` (hence `C₂`) is a subset of `U'` and avoids `x`
      have hC₁_sub : ∀ s ∈ C₁, s ⊆ U' := by
        intro s hs
        rcases Finset.mem_union.mp hs with hsOut | hsB
        · rcases Finset.mem_filter.mp hsOut with ⟨hsC, hxs⟩
          intro y hy
          have hyU : y ∈ insert x U' := hsub s hsC hy
          rcases Finset.mem_insert.mp hyU with rfl | hyU'
          · exact absurd hy hxs
          · exact hyU'
        · rcases Finset.mem_image.mp hsB with ⟨c, hcIn, rfl⟩
          have hcC : c ∈ C := (Finset.mem_filter.mp hcIn).1
          intro y hy
          rcases Finset.mem_erase.mp hy with ⟨hyx, hyc⟩
          have hyU : y ∈ insert x U' := hsub c hcC hyc
          rcases Finset.mem_insert.mp hyU with rfl | hyU'
          · exact absurd rfl hyx
          · exact hyU'
      have hC₂_sub : ∀ s ∈ C₂, s ⊆ U' :=
        fun s hs => hC₁_sub s (Finset.mem_union_left B (Finset.mem_inter.mp hs).1)
      -- Step 3: `VCDimLe C₁ (d' + 1)`
      have hC₁_vc : VCDimLe C₁ (d' + 1) := by
        intro S hS
        have hxS : x ∉ S := by
          intro hxmem
          obtain ⟨s, hsC₁, hsS⟩ := hS S (Finset.Subset.refl S)
          have hxs : x ∈ s := by
            have : x ∈ s ∩ S := by rw [hsS]; exact hxmem
            exact (Finset.mem_inter.mp this).1
          exact hxU' (hC₁_sub s hsC₁ hxs)
        apply hvc S
        intro T hTS
        obtain ⟨s, hsC₁, hsT⟩ := hS T hTS
        rcases Finset.mem_union.mp hsC₁ with hsOut | hsB
        · exact ⟨s, (Finset.mem_filter.mp hsOut).1, hsT⟩
        · rcases Finset.mem_image.mp hsB with ⟨c, hcIn, rfl⟩
          refine ⟨c, (Finset.mem_filter.mp hcIn).1, ?_⟩
          rw [← hsT]
          ext y
          simp only [Finset.mem_inter, Finset.mem_erase]
          constructor
          · rintro ⟨hyc, hyS⟩
            exact ⟨⟨fun hyx => hxS (hyx ▸ hyS), hyc⟩, hyS⟩
          · rintro ⟨⟨_, hyc⟩, hyS⟩
            exact ⟨hyc, hyS⟩
      -- Step 4: `VCDimLe C₂ d'`
      have hC₂_vc : VCDimLe C₂ d' := by
        intro S hS
        have hxS : x ∉ S := by
          intro hxmem
          obtain ⟨s, hsC₂, hsS⟩ := hS S (Finset.Subset.refl S)
          have hxs : x ∈ s := by
            have : x ∈ s ∩ S := by rw [hsS]; exact hxmem
            exact (Finset.mem_inter.mp this).1
          exact hxU' (hC₂_sub s hsC₂ hxs)
        have hsh_ins : Shatters C (insert x S) := by
          intro T hT
          have hT'sub : T.erase x ⊆ S := by
            intro y hy
            rcases Finset.mem_erase.mp hy with ⟨hyx, hyT⟩
            rcases Finset.mem_insert.mp (hT hyT) with rfl | hyS
            · exact absurd rfl hyx
            · exact hyS
          obtain ⟨s, hsC₂, hsT'⟩ := hS (T.erase x) hT'sub
          rcases Finset.mem_inter.mp hsC₂ with ⟨hsOut, hsB⟩
          rcases Finset.mem_filter.mp hsOut with ⟨hsC, hxs⟩
          rcases Finset.mem_image.mp hsB with ⟨c, hcIn, hce⟩
          rcases Finset.mem_filter.mp hcIn with ⟨hcC, hxc⟩
          by_cases hxT : x ∈ T
          · refine ⟨c, hcC, ?_⟩
            ext y
            simp only [Finset.mem_inter, Finset.mem_insert]
            constructor
            · rintro ⟨hyc, rfl | hyS⟩
              · exact hxT
              · have hyx : y ≠ x := fun h => hxS (h ▸ hyS)
                have hys : y ∈ s := by rw [← hce]; exact Finset.mem_erase.mpr ⟨hyx, hyc⟩
                have : y ∈ s ∩ S := Finset.mem_inter.mpr ⟨hys, hyS⟩
                rw [hsT'] at this
                exact (Finset.mem_erase.mp this).2
            · intro hyT
              by_cases hyx : y = x
              · subst hyx; exact ⟨hxc, Or.inl rfl⟩
              · have hyTe : y ∈ T.erase x := Finset.mem_erase.mpr ⟨hyx, hyT⟩
                rw [← hsT'] at hyTe
                rcases Finset.mem_inter.mp hyTe with ⟨hys, hyS⟩
                rw [← hce] at hys
                exact ⟨(Finset.mem_erase.mp hys).2, Or.inr hyS⟩
          · refine ⟨s, hsC, ?_⟩
            ext y
            simp only [Finset.mem_inter, Finset.mem_insert]
            constructor
            · rintro ⟨hys, rfl | hyS⟩
              · exact absurd hys hxs
              · have : y ∈ s ∩ S := Finset.mem_inter.mpr ⟨hys, hyS⟩
                rw [hsT'] at this
                exact (Finset.mem_erase.mp this).2
            · intro hyT
              have hyx : y ≠ x := fun h => hxT (h ▸ hyT)
              have hyTe : y ∈ T.erase x := Finset.mem_erase.mpr ⟨hyx, hyT⟩
              rw [← hsT'] at hyTe
              rcases Finset.mem_inter.mp hyTe with ⟨hys, hyS⟩
              exact ⟨hys, Or.inr hyS⟩
        have hle := hvc (insert x S) hsh_ins
        rw [Finset.card_insert_of_notMem hxS] at hle
        omega
      -- Step 5: Combine via IH
      have h1 := ih C₁ (d' + 1) hC₁_sub hC₁_vc
      have h2 := ih C₂ d' hC₂_sub hC₂_vc
      omega

/-- Trace growth bound: for any concept class `C` with `VCDimLe C d` and any finite `U`,
`growthCount C U ≤ sauerSum U.card d`. -/
theorem growthCount_le_sauerSum {α : Type*} [DecidableEq α]
    (C : Finset (Finset α)) (U : Finset α) (d : ℕ) (hvc : VCDimLe C d) :
    growthCount C U ≤ sauerSum U.card d := by
  unfold growthCount
  apply sauer_shelah_card_le U (C.image (fun c => c ∩ U)) d
  · intro s hs
    rcases Finset.mem_image.mp hs with ⟨c, _, rfl⟩
    exact Finset.inter_subset_right
  · intro A hA
    have hAU : A ⊆ U := by
      obtain ⟨s, hs, hsA⟩ := hA A (Finset.Subset.refl A)
      rcases Finset.mem_image.mp hs with ⟨c, _, rfl⟩
      intro x hx
      have : x ∈ (c ∩ U) ∩ A := by rw [hsA]; exact hx
      exact (Finset.mem_inter.mp (Finset.mem_inter.mp this).1).2
    apply hvc A
    intro T hTA
    obtain ⟨s, hs, hsT⟩ := hA T hTA
    rcases Finset.mem_image.mp hs with ⟨c, hcC, rfl⟩
    refine ⟨c, hcC, ?_⟩
    rw [← hsT]
    ext x
    simp only [Finset.mem_inter]
    constructor
    · rintro ⟨hxc, hxA⟩; exact ⟨⟨hxc, hAU hxA⟩, hxA⟩
    · rintro ⟨⟨hxc, _⟩, hxA⟩; exact ⟨hxc, hxA⟩

/-- Strict exponential gap on trace growth: if `VCDimLe C d` and `d < U.card`, then `C` realizes
strictly fewer than `2 ^ U.card` distinct subsets on `U`. -/
theorem growthCount_strict_lt_pow_two {α : Type*} [DecidableEq α]
    (C : Finset (Finset α)) (U : Finset α) (d : ℕ)
    (hvc : VCDimLe C d) (h : d < U.card) :
    growthCount C U < 2 ^ U.card :=
  lt_of_le_of_lt (growthCount_le_sauerSum C U d hvc) (sauerSum_strict_lt_pow_two h)

/-! ### Hypothesis-Class Bridge (`H : Set (X → Bool)`) -/

/-- The finite set of all Boolean labelings (`Fin m → Bool`) realized by a hypothesis class `H`
on an `m`-tuple of sample points `xs : Fin m → X`. -/
noncomputable def DichotomiesOn {X : Type*} {m : ℕ}
    (H : Set (X → Bool)) (xs : Fin m → X) : Finset (Fin m → Bool) :=
  Finset.univ.filter (fun y => ∃ h ∈ H, ∀ i : Fin m, h (xs i) = y i)

lemma mem_dichotomiesOn {X : Type*} {m : ℕ}
    {H : Set (X → Bool)} {xs : Fin m → X} {y : Fin m → Bool} :
    y ∈ DichotomiesOn H xs ↔ ∃ h ∈ H, ∀ i : Fin m, h (xs i) = y i := by
  simp [DichotomiesOn]

/-- A hypothesis class `H` shatters an `m`-tuple `xs : Fin m → X` if every Boolean labeling
`y : Fin m → Bool` is realized on `xs` by some `h ∈ H`. -/
def HypShatters {X : Type*} {m : ℕ} (H : Set (X → Bool)) (xs : Fin m → X) : Prop :=
  ∀ y : Fin m → Bool, ∃ h ∈ H, ∀ i : Fin m, h (xs i) = y i

/-- `HypVCDimLe H d` means `H` cannot shatter any tuple of more than `d` points. -/
def HypVCDimLe {X : Type*} (H : Set (X → Bool)) (d : ℕ) : Prop :=
  ∀ (m : ℕ) (xs : Fin m → X), HypShatters H xs → m ≤ d

lemma hypShatters_iff_dichotomiesOn_eq_univ {X : Type*} {m : ℕ}
    (H : Set (X → Bool)) (xs : Fin m → X) :
    HypShatters H xs ↔ DichotomiesOn H xs = Finset.univ := by
  constructor
  · intro hsh
    ext y
    simp [DichotomiesOn, hsh y]
  · intro heq y
    have hy : y ∈ DichotomiesOn H xs := by rw [heq]; exact Finset.mem_univ y
    exact mem_dichotomiesOn.mp hy

lemma hypShatters_iff_card_dichotomiesOn {X : Type*} {m : ℕ}
    (H : Set (X → Bool)) (xs : Fin m → X) :
    HypShatters H xs ↔ (DichotomiesOn H xs).card = 2 ^ m := by
  rw [hypShatters_iff_dichotomiesOn_eq_univ]
  constructor
  · intro h
    rw [h, Finset.card_univ, Fintype.card_fun, Fintype.card_bool, Fintype.card_fin]
  · intro hcard
    apply Finset.eq_of_subset_of_card_le (Finset.subset_univ _)
    rw [hcard, Finset.card_univ, Fintype.card_fun, Fintype.card_bool, Fintype.card_fin]

lemma hypVCDimLe_mono {X : Type*} {H : Set (X → Bool)} {d₁ d₂ : ℕ}
    (h : HypVCDimLe H d₁) (hd : d₁ ≤ d₂) : HypVCDimLe H d₂ :=
  fun m xs hsh => (h m xs hsh).trans hd

lemma hypVCDimLe_of_subset {X : Type*} {H₁ H₂ : Set (X → Bool)} {d : ℕ}
    (hsub : H₁ ⊆ H₂) (hvc : HypVCDimLe H₂ d) : HypVCDimLe H₁ d := by
  intro m xs hsh
  apply hvc m xs
  intro y
  obtain ⟨h, hh, hy⟩ := hsh y
  exact ⟨h, hsub hh, hy⟩

lemma dichotomiesOn_mono {X : Type*} {m : ℕ} {H₁ H₂ : Set (X → Bool)}
    (hsub : H₁ ⊆ H₂) (xs : Fin m → X) :
    DichotomiesOn H₁ xs ⊆ DichotomiesOn H₂ xs := by
  intro y hy
  obtain ⟨h, hh, hval⟩ := mem_dichotomiesOn.mp hy
  exact mem_dichotomiesOn.mpr ⟨h, hsub hh, hval⟩

/-- **Sauer–Shelah–Perles Lemma for Hypothesis Classes:** If `HypVCDimLe H d`, then on any `m`
sample points `xs : Fin m → X`, `H` realizes at most `∑_{i=0}^{d} C(m, i)` dichotomies. -/
theorem sauer_shelah_dichotomies_le {X : Type*} {m d : ℕ}
    {H : Set (X → Bool)} (hvc : HypVCDimLe H d) (xs : Fin m → X) :
    (DichotomiesOn H xs).card ≤ sauerSum m d := by
  let toSet : (Fin m → Bool) → Finset (Fin m) :=
    fun y => Finset.univ.filter (fun i => y i = true)
  have hInj : Function.Injective toSet := by
    intro y₁ y₂ heq
    funext i
    have hiff : y₁ i = true ↔ y₂ i = true := by
      have := Finset.ext_iff.mp heq i
      simpa [toSet] using this
    cases h1 : y₁ i <;> cases h2 : y₂ i <;> simp_all
  let C : Finset (Finset (Fin m)) := (DichotomiesOn H xs).image toSet
  have hcard : (DichotomiesOn H xs).card = C.card :=
    (Finset.card_image_of_injective (DichotomiesOn H xs) hInj).symm
  rw [hcard]
  have hC_vc : VCDimLe C d := by
    intro A hA
    let e : Fin A.card ≃ A := (Fintype.equivFinOfCardEq (Fintype.card_coe A)).symm
    let xsA : Fin A.card → X := fun k => xs (e k).1
    apply hvc A.card xsA
    intro y
    let T : Finset (Fin m) := A.filter (fun i => ∃ h : i ∈ A, y (e.symm ⟨i, h⟩) = true)
    have hTA : T ⊆ A := Finset.filter_subset _ A
    obtain ⟨c, hcC, hcT⟩ := hA T hTA
    rcases Finset.mem_image.mp hcC with ⟨z, hzD, rfl⟩
    obtain ⟨h, hhH, hhval⟩ := mem_dichotomiesOn.mp hzD
    refine ⟨h, hhH, ?_⟩
    intro k
    have hkA : (e k).1 ∈ A := (e k).2
    have hmem : (e k).1 ∈ toSet z ∩ A ↔ (e k).1 ∈ T := by rw [hcT]
    have hlhs : (e k).1 ∈ toSet z ∩ A ↔ z (e k).1 = true := by
      simp [toSet, hkA]
    have hrhs : (e k).1 ∈ T ↔ y k = true := by
      simp only [T, Finset.mem_filter]
      constructor
      · rintro ⟨_, h', hy⟩
        simpa using hy
      · intro hy
        exact ⟨hkA, hkA, by simpa using hy⟩
    have hiff : h (xsA k) = true ↔ y k = true := by
      change h (xs (e k).1) = true ↔ y k = true
      rw [hhval (e k).1, ← hlhs, hmem, hrhs]
    cases h1 : h (xsA k) <;> cases h2 : y k <;> simp_all
  have hU := sauer_shelah_card_le (Finset.univ : Finset (Fin m)) C d
    (fun _ _ => Finset.subset_univ _) hC_vc
  simpa using hU

/-- **Strict Exponential Gap for Hypothesis Classes:** Whenever `d < m` and `HypVCDimLe H d`,
`H` realizes strictly fewer than `2 ^ m` dichotomies on any `m` points (and thus cannot shatter
them). -/
theorem sauer_shelah_strict_lt_pow_two {X : Type*} {m d : ℕ}
    {H : Set (X → Bool)} (hvc : HypVCDimLe H d) (h : d < m) (xs : Fin m → X) :
    (DichotomiesOn H xs).card < 2 ^ m :=
  lt_of_le_of_lt (sauer_shelah_dichotomies_le hvc xs) (sauerSum_strict_lt_pow_two h)

/-! ## Part II — Radon's Partition Theorem & Linear/Affine Halfspace VC Ceilings -/

/-- Standard Euclidean inner product on `Fin d → ℝ`. -/
def dotProd {d : ℕ} (w x : Fin d → ℝ) : ℝ :=
  ∑ j : Fin d, w j * x j

lemma dotProd_comm {d : ℕ} (w x : Fin d → ℝ) : dotProd w x = dotProd x w := by
  unfold dotProd
  refine Finset.sum_congr rfl (fun j _ => mul_comm (w j) (x j))

lemma dotProd_zero_right {d : ℕ} (w : Fin d → ℝ) : dotProd w 0 = 0 := by
  simp [dotProd]

lemma dotProd_neg_left {d : ℕ} (w x : Fin d → ℝ) : dotProd (-w) x = -dotProd w x := by
  simp [dotProd, Finset.sum_neg_distrib]

lemma dotProd_smul_right {d : ℕ} (w x : Fin d → ℝ) (a : ℝ) :
    dotProd w (a • x) = a * dotProd w x := by
  simp only [dotProd, Pi.smul_apply, smul_eq_mul, Finset.mul_sum]
  refine Finset.sum_congr rfl (fun j _ => ?_)
  ring

lemma dotProd_sum_right {ι : Type*} {d : ℕ} (s : Finset ι) (w : Fin d → ℝ)
    (f : ι → (Fin d → ℝ)) :
    dotProd w (∑ i ∈ s, f i) = ∑ i ∈ s, dotProd w (f i) := by
  simp only [dotProd, Finset.sum_apply, Finset.mul_sum]
  exact Finset.sum_comm

/-- **Radon's Partition Theorem (1921):** Any `d + 2` points in `ℝ^d` admit disjoint nonempty
index sets `P, N` and strictly positive convex weights `α` on `P ∪ N` such that
`∑ i ∈ P, α i = 1`, `∑ i ∈ N, α i = 1`, and `∑ i ∈ P, α i • x i = ∑ i ∈ N, α i • x i`. -/
theorem radon_partition_exists {d : ℕ} (x : Fin (d + 2) → (Fin d → ℝ)) :
    ∃ (P N : Finset (Fin (d + 2))) (α : Fin (d + 2) → ℝ),
      Disjoint P N ∧ P.Nonempty ∧ N.Nonempty ∧
      (∀ i ∈ P, 0 < α i) ∧ (∀ i ∈ N, 0 < α i) ∧
      (∑ i ∈ P, α i = 1) ∧ (∑ i ∈ N, α i = 1) ∧
      (∑ i ∈ P, α i • x i = ∑ i ∈ N, α i • x i) := by
  -- Lift each point `x i ∈ ℝ^d` to `v i = (1, x i) ∈ ℝ^{d+1}`
  let v : Fin (d + 2) → (Fin (d + 1) → ℝ) := fun i => Fin.cons (1 : ℝ) (x i)
  have hnotlin : ¬ LinearIndependent ℝ v := by
    intro hlin
    have hle := hlin.fintype_card_le_finrank
    simp only [Fintype.card_fin, Module.finrank_fin_fun] at hle
    omega
  obtain ⟨c, hsum_v, i₀, hi₀⟩ := Fintype.not_linearIndependent_iff.mp hnotlin
  have hsum_c : ∑ i : Fin (d + 2), c i = 0 := by
    have h0 := congr_fun hsum_v 0
    simp only [Finset.sum_apply, Pi.smul_apply, smul_eq_mul, Pi.zero_apply, v,
      Fin.cons_zero, mul_one] at h0
    exact h0
  have hsum_x : ∑ i : Fin (d + 2), c i • x i = 0 := by
    ext j
    have hj := congr_fun hsum_v j.succ
    simp only [Finset.sum_apply, Pi.smul_apply, smul_eq_mul, Pi.zero_apply, v,
      Fin.cons_succ] at hj
    simp only [Finset.sum_apply, Pi.smul_apply, smul_eq_mul, Pi.zero_apply]
    exact hj
  -- Partition indices by sign of `c i`
  let P : Finset (Fin (d + 2)) := Finset.univ.filter (fun i => 0 < c i)
  let N : Finset (Fin (d + 2)) := Finset.univ.filter (fun i => c i < 0)
  have hdisj : Disjoint P N := by
    rw [Finset.disjoint_left]
    intro i hiP hiN
    have h1 : 0 < c i := (Finset.mem_filter.mp hiP).2
    have h2 : c i < 0 := (Finset.mem_filter.mp hiN).2
    linarith
  -- Split sums over `P` and `N` (terms with `c i = 0` vanish)
  have hsplit_c : ∑ i ∈ P, c i + ∑ i ∈ N, c i = 0 := by
    rw [← Finset.sum_union hdisj]
    have hzero : ∀ i ∈ (Finset.univ : Finset (Fin (d + 2))), i ∉ P ∪ N → c i = 0 := by
      intro i _ hi
      simp only [P, N, Finset.mem_union, Finset.mem_filter, Finset.mem_univ, true_and,
        not_or, not_lt] at hi
      linarith
    rw [Finset.sum_subset (Finset.subset_univ _) hzero, hsum_c]
  have hsplit_x : ∑ i ∈ P, c i • x i + ∑ i ∈ N, c i • x i = 0 := by
    rw [← Finset.sum_union hdisj]
    have hzero : ∀ i ∈ (Finset.univ : Finset (Fin (d + 2))), i ∉ P ∪ N → c i • x i = 0 := by
      intro i _ hi
      simp only [P, N, Finset.mem_union, Finset.mem_filter, Finset.mem_univ, true_and,
        not_or, not_lt] at hi
      have hci : c i = 0 := by linarith
      rw [hci, zero_smul]
    rw [Finset.sum_subset (Finset.subset_univ _) hzero, hsum_x]
  let S : ℝ := ∑ i ∈ P, c i
  have hN_sum : ∑ i ∈ N, (-c i) = S := by
    rw [Finset.sum_neg_distrib]
    linarith
  have hS_pos : 0 < S := by
    rcases lt_or_gt_of_ne hi₀ with hneg | hpos
    · have hi₀N : i₀ ∈ N := Finset.mem_filter.mpr ⟨Finset.mem_univ _, hneg⟩
      rw [← hN_sum]
      exact Finset.sum_pos' (fun i hi => by linarith [(Finset.mem_filter.mp hi).2])
        ⟨i₀, hi₀N, by linarith⟩
    · have hi₀P : i₀ ∈ P := Finset.mem_filter.mpr ⟨Finset.mem_univ _, hpos⟩
      exact Finset.sum_pos' (fun i hi => le_of_lt (Finset.mem_filter.mp hi).2)
        ⟨i₀, hi₀P, hpos⟩
  have hP_ne : P.Nonempty := by
    by_contra h
    rw [Finset.not_nonempty_iff_eq_empty] at h
    have : S = 0 := by simp [S, h]
    linarith
  have hN_ne : N.Nonempty := by
    by_contra h
    rw [Finset.not_nonempty_iff_eq_empty] at h
    have : ∑ i ∈ N, (-c i) = 0 := by simp [h]
    linarith
  let α : Fin (d + 2) → ℝ := fun i => |c i| / S
  refine ⟨P, N, α, hdisj, hP_ne, hN_ne, ?_, ?_, ?_, ?_, ?_⟩
  · intro i hi
    have hci : 0 < c i := (Finset.mem_filter.mp hi).2
    exact div_pos (by rwa [abs_of_pos hci]) hS_pos
  · intro i hi
    have hci : c i < 0 := (Finset.mem_filter.mp hi).2
    exact div_pos (by rw [abs_of_neg hci]; linarith) hS_pos
  · have hPeq : ∑ i ∈ P, α i = (∑ i ∈ P, c i) / S := by
      rw [Finset.sum_div]
      refine Finset.sum_congr rfl (fun i hi => ?_)
      simp [α, abs_of_pos (Finset.mem_filter.mp hi).2]
    rw [hPeq, div_self (ne_of_gt hS_pos)]
  · have hNeq : ∑ i ∈ N, α i = (∑ i ∈ N, (-c i)) / S := by
      rw [Finset.sum_div]
      refine Finset.sum_congr rfl (fun i hi => ?_)
      simp [α, abs_of_neg (Finset.mem_filter.mp hi).2]
    rw [hNeq, hN_sum, div_self (ne_of_gt hS_pos)]
  · have hPvec : ∑ i ∈ P, α i • x i = S⁻¹ • ∑ i ∈ P, c i • x i := by
      rw [Finset.smul_sum]
      refine Finset.sum_congr rfl (fun i hi => ?_)
      rw [smul_smul]
      congr 1
      simp only [α, abs_of_pos (Finset.mem_filter.mp hi).2, div_eq_inv_mul]
    have hNvec : ∑ i ∈ N, α i • x i = S⁻¹ • ∑ i ∈ N, (-c i) • x i := by
      rw [Finset.smul_sum]
      refine Finset.sum_congr rfl (fun i hi => ?_)
      rw [smul_smul]
      congr 1
      simp only [α, abs_of_neg (Finset.mem_filter.mp hi).2, div_eq_inv_mul]
    have hxeq : ∑ i ∈ P, c i • x i = ∑ i ∈ N, (-c i) • x i := by
      have : ∑ i ∈ N, (-c i) • x i = -(∑ i ∈ N, c i • x i) := by
        simp [neg_smul, Finset.sum_neg_distrib]
      rw [this]
      exact eq_neg_of_add_eq_zero_left hsplit_x
    rw [hPvec, hNvec, hxeq]

/-- Convex-hull formulation of Radon's partition theorem: the convex hulls of the images of `P`
and `N` have nonempty intersection. -/
theorem radon_convexHull_inter_nonempty {d : ℕ} (x : Fin (d + 2) → (Fin d → ℝ)) :
    ∃ P N : Finset (Fin (d + 2)),
      Disjoint P N ∧ P.Nonempty ∧ N.Nonempty ∧
      (convexHull ℝ (x '' (P : Set (Fin (d + 2)))) ∩
        convexHull ℝ (x '' (N : Set (Fin (d + 2))))).Nonempty := by
  obtain ⟨P, N, α, hdisj, hP, hN, hαP, hαN, hsumP, hsumN, heq⟩ := radon_partition_exists x
  refine ⟨P, N, hdisj, hP, hN, ∑ i ∈ P, α i • x i, ?_, ?_⟩
  · exact Finset.centerMass_mem_convexHull P (fun i hi => le_of_lt (hαP i hi))
      (by linarith) (fun i hi => Set.mem_image_of_mem x hi) |> fun h => by
        simpa [Finset.centerMass, hsumP] using h
  · rw [heq]
    exact Finset.centerMass_mem_convexHull N (fun i hi => le_of_lt (hαN i hi))
      (by linarith) (fun i hi => Set.mem_image_of_mem x hi) |> fun h => by
        simpa [Finset.centerMass, hsumN] using h

/-- Homogeneous linear halfspace classifier `x ↦ (⟨w, x⟩ ≥ 0)`. -/
noncomputable def linearHalfspace {d : ℕ} (w : Fin d → ℝ) : (Fin d → ℝ) → Bool :=
  fun x => decide (0 ≤ dotProd w x)

/-- Affine halfspace classifier `x ↦ (⟨w, x⟩ + b ≥ 0)`. -/
noncomputable def affineHalfspace {d : ℕ} (w : Fin d → ℝ) (b : ℝ) : (Fin d → ℝ) → Bool :=
  fun x => decide (0 ≤ dotProd w x + b)

/-- Class of all homogeneous linear halfspaces in `ℝ^d`. -/
def LinearHalfspaceClass (d : ℕ) : Set ((Fin d → ℝ) → Bool) :=
  {h | ∃ w : Fin d → ℝ, h = linearHalfspace w}

/-- Class of all affine halfspaces in `ℝ^d`. -/
def AffineHalfspaceClass (d : ℕ) : Set ((Fin d → ℝ) → Bool) :=
  {h | ∃ (w : Fin d → ℝ) (b : ℝ), h = affineHalfspace w b}

/-- Homogeneous linear halfspaces in `ℝ^d` cannot shatter `d + 1` points. -/
theorem linear_halfspace_not_shatter {d : ℕ} (x : Fin (d + 1) → (Fin d → ℝ)) :
    ¬ HypShatters (LinearHalfspaceClass d) x := by
  intro hsh
  have hnotlin : ¬ LinearIndependent ℝ x := by
    intro hlin
    have hle := hlin.fintype_card_le_finrank
    simp only [Fintype.card_fin, Module.finrank_fin_fun] at hle
    omega
  obtain ⟨c₀, hsum₀, i₀, hi₀⟩ := Fintype.not_linearIndependent_iff.mp hnotlin
  -- Ensure at least one strictly negative coefficient by negating `c₀` if necessary
  obtain ⟨c, hsum, i₁, hi₁⟩ :
      ∃ c : Fin (d + 1) → ℝ, (∑ i, c i • x i = 0) ∧ ∃ i₁, c i₁ < 0 := by
    rcases lt_or_gt_of_ne hi₀ with hneg | hpos
    · exact ⟨c₀, hsum₀, i₀, hneg⟩
    · refine ⟨-c₀, ?_, i₀, by simpa using hpos⟩
      simp [neg_smul, Finset.sum_neg_distrib, hsum₀]
  let P : Finset (Fin (d + 1)) := Finset.univ.filter (fun i => 0 < c i)
  let N : Finset (Fin (d + 1)) := Finset.univ.filter (fun i => c i < 0)
  have hdisj : Disjoint P N := by
    rw [Finset.disjoint_left]
    intro i hiP hiN
    linarith [(Finset.mem_filter.mp hiP).2, (Finset.mem_filter.mp hiN).2]
  have hN_ne : N.Nonempty := ⟨i₁, Finset.mem_filter.mpr ⟨Finset.mem_univ _, hi₁⟩⟩
  have hsplit : ∑ i ∈ P, c i • x i = ∑ i ∈ N, (-c i) • x i := by
    have hu : ∑ i ∈ P, c i • x i + ∑ i ∈ N, c i • x i = 0 := by
      rw [← Finset.sum_union hdisj]
      have hzero : ∀ i ∈ (Finset.univ : Finset (Fin (d + 1))), i ∉ P ∪ N → c i • x i = 0 := by
        intro i _ hi
        simp only [P, N, Finset.mem_union, Finset.mem_filter, Finset.mem_univ, true_and,
          not_or, not_lt] at hi
        have hci : c i = 0 := by linarith
        rw [hci, zero_smul]
      rw [Finset.sum_subset (Finset.subset_univ _) hzero, hsum]
    have : ∑ i ∈ N, (-c i) • x i = -(∑ i ∈ N, c i • x i) := by
      simp [neg_smul, Finset.sum_neg_distrib]
    rw [this]
    exact eq_neg_of_add_eq_zero_left hu
  -- Realize the labeling `y i = (0 < c i)`
  let y : Fin (d + 1) → Bool := fun i => decide (0 < c i)
  obtain ⟨h, ⟨w, rfl⟩, hy⟩ := hsh y
  have hP_nonneg : 0 ≤ ∑ i ∈ P, c i * dotProd w (x i) := by
    apply Finset.sum_nonneg
    intro i hi
    have hci : 0 < c i := (Finset.mem_filter.mp hi).2
    have hval := hy i
    have htrue : linearHalfspace w (x i) = true := by
      rw [hval]; simp [y, hci]
    have hge : 0 ≤ dotProd w (x i) := by
      simpa [linearHalfspace] using htrue
    exact mul_nonneg (le_of_lt hci) hge
  have hN_neg : ∑ i ∈ N, (-c i) * dotProd w (x i) < 0 := by
    have hpos : 0 < ∑ i ∈ N, (c i) * dotProd w (x i) := by
      apply Finset.sum_pos
      · intro i hi
        have hci : c i < 0 := (Finset.mem_filter.mp hi).2
        have hval := hy i
        have hfalse : linearHalfspace w (x i) = false := by
          rw [hval]; simp [y, not_lt.mpr (le_of_lt hci)]
        have hlt : dotProd w (x i) < 0 := by
          simpa [linearHalfspace] using hfalse
        exact mul_pos_of_neg_of_neg hci hlt
      · exact hN_ne
    have hneg : ∑ i ∈ N, (-c i) * dotProd w (x i) = -(∑ i ∈ N, c i * dotProd w (x i)) := by
      simp [Finset.sum_neg_distrib]
    linarith
  have heq : ∑ i ∈ P, c i * dotProd w (x i) = ∑ i ∈ N, (-c i) * dotProd w (x i) := by
    calc ∑ i ∈ P, c i * dotProd w (x i)
        = ∑ i ∈ P, dotProd w (c i • x i) := by
          refine Finset.sum_congr rfl (fun i _ => (dotProd_smul_right w (x i) (c i)).symm)
      _ = dotProd w (∑ i ∈ P, c i • x i) := (dotProd_sum_right P w _).symm
      _ = dotProd w (∑ i ∈ N, (-c i) • x i) := by rw [hsplit]
      _ = ∑ i ∈ N, dotProd w ((-c i) • x i) := dotProd_sum_right N w _
      _ = ∑ i ∈ N, (-c i) * dotProd w (x i) := by
          refine Finset.sum_congr rfl (fun i _ => dotProd_smul_right w (x i) (-c i))
  linarith

/-- Homogeneous linear halfspaces in `ℝ^d` have VC dimension at most `d`. -/
theorem linear_halfspace_vc_le (d : ℕ) : HypVCDimLe (LinearHalfspaceClass d) d := by
  intro m xs hsh
  by_contra hgt
  have hle : d + 1 ≤ m := by omega
  let xs' : Fin (d + 1) → (Fin d → ℝ) := fun i => xs ⟨i.1, Nat.lt_of_lt_of_le i.2 hle⟩
  apply linear_halfspace_not_shatter xs'
  intro y
  let yFull : Fin m → Bool := fun j => if hj : j.1 < d + 1 then y ⟨j.1, hj⟩ else false
  obtain ⟨h, hh, hval⟩ := hsh yFull
  refine ⟨h, hh, fun i => ?_⟩
  have hval_i := hval ⟨i.1, Nat.lt_of_lt_of_le i.2 hle⟩
  dsimp only [yFull] at hval_i
  rw [dif_pos i.2] at hval_i
  exact hval_i

/-- **Affine Halfspace Non-Shattering via Radon's Theorem:** No family of affine halfspaces in
`ℝ^d` can shatter `d + 2` points. -/
theorem affine_halfspace_not_shatter {d : ℕ} (x : Fin (d + 2) → (Fin d → ℝ)) :
    ¬ HypShatters (AffineHalfspaceClass d) x := by
  intro hsh
  obtain ⟨P, N, α, hdisj, _, hN_ne, hαP, hαN, hsumP, hsumN, heq⟩ := radon_partition_exists x
  let y : Fin (d + 2) → Bool := fun i => decide (i ∈ P)
  obtain ⟨h, ⟨w, b, rfl⟩, hy⟩ := hsh y
  have hP_nonneg : 0 ≤ ∑ i ∈ P, α i * (dotProd w (x i) + b) := by
    apply Finset.sum_nonneg
    intro i hi
    have htrue : affineHalfspace w b (x i) = true := by
      rw [hy i]; simp [y, hi]
    have hge : 0 ≤ dotProd w (x i) + b := by simpa [affineHalfspace] using htrue
    exact mul_nonneg (le_of_lt (hαP i hi)) hge
  have hN_neg : ∑ i ∈ N, α i * (dotProd w (x i) + b) < 0 := by
    have hpos : 0 < ∑ i ∈ N, α i * (-(dotProd w (x i) + b)) := by
      apply Finset.sum_pos
      · intro i hi
        have hiNotP : i ∉ P := Finset.disjoint_right.mp hdisj hi
        have hfalse : affineHalfspace w b (x i) = false := by
          rw [hy i]; simp [y, hiNotP]
        have hlt : dotProd w (x i) + b < 0 := by simpa [affineHalfspace] using hfalse
        exact mul_pos (hαN i hi) (by linarith)
      · exact hN_ne
    have hneg : ∑ i ∈ N, α i * (-(dotProd w (x i) + b)) =
        -(∑ i ∈ N, α i * (dotProd w (x i) + b)) := by
      rw [← Finset.sum_neg_distrib]
      refine Finset.sum_congr rfl (fun i _ => by ring)
    linarith
  have hPeval : ∑ i ∈ P, α i * (dotProd w (x i) + b) =
      dotProd w (∑ i ∈ P, α i • x i) + b := by
    calc ∑ i ∈ P, α i * (dotProd w (x i) + b)
        = ∑ i ∈ P, (α i * dotProd w (x i) + α i * b) := by
          refine Finset.sum_congr rfl (fun i _ => by ring)
      _ = (∑ i ∈ P, α i * dotProd w (x i)) + (∑ i ∈ P, α i * b) := Finset.sum_add_distrib
      _ = (∑ i ∈ P, dotProd w (α i • x i)) + (∑ i ∈ P, α i) * b := by
          rw [Finset.sum_mul]
          congr 1
          refine Finset.sum_congr rfl (fun i _ => (dotProd_smul_right w (x i) (α i)).symm)
      _ = dotProd w (∑ i ∈ P, α i • x i) + b := by
          rw [← dotProd_sum_right, hsumP, one_mul]
  have hNeval : ∑ i ∈ N, α i * (dotProd w (x i) + b) =
      dotProd w (∑ i ∈ N, α i • x i) + b := by
    calc ∑ i ∈ N, α i * (dotProd w (x i) + b)
        = ∑ i ∈ N, (α i * dotProd w (x i) + α i * b) := by
          refine Finset.sum_congr rfl (fun i _ => by ring)
      _ = (∑ i ∈ N, α i * dotProd w (x i)) + (∑ i ∈ N, α i * b) := Finset.sum_add_distrib
      _ = (∑ i ∈ N, dotProd w (α i • x i)) + (∑ i ∈ N, α i) * b := by
          rw [Finset.sum_mul]
          congr 1
          refine Finset.sum_congr rfl (fun i _ => (dotProd_smul_right w (x i) (α i)).symm)
      _ = dotProd w (∑ i ∈ N, α i • x i) + b := by
          rw [← dotProd_sum_right, hsumN, one_mul]
  rw [hPeval, heq, ← hNeval] at hP_nonneg
  linarith

/-- **Affine Halfspace VC Ceiling:** Affine halfspaces in `ℝ^d` have VC dimension at most `d + 1`. -/
theorem affine_halfspace_vc_le (d : ℕ) : HypVCDimLe (AffineHalfspaceClass d) (d + 1) := by
  intro m xs hsh
  by_contra hgt
  have hle : d + 2 ≤ m := by omega
  let xs' : Fin (d + 2) → (Fin d → ℝ) := fun i => xs ⟨i.1, Nat.lt_of_lt_of_le i.2 hle⟩
  apply affine_halfspace_not_shatter xs'
  intro y
  let yFull : Fin m → Bool := fun j => if hj : j.1 < d + 2 then y ⟨j.1, hj⟩ else false
  obtain ⟨h, hh, hval⟩ := hsh yFull
  refine ⟨h, hh, fun i => ?_⟩
  have hval_i := hval ⟨i.1, Nat.lt_of_lt_of_le i.2 hle⟩
  dsimp only [yFull] at hval_i
  rw [dif_pos i.2] at hval_i
  exact hval_i

theorem linear_halfspace_dichotomies_le {d m : ℕ} (xs : Fin m → (Fin d → ℝ)) :
    (DichotomiesOn (LinearHalfspaceClass d) xs).card ≤ sauerSum m d :=
  sauer_shelah_dichotomies_le (linear_halfspace_vc_le d) xs

theorem affine_halfspace_dichotomies_le {d m : ℕ} (xs : Fin m → (Fin d → ℝ)) :
    (DichotomiesOn (AffineHalfspaceClass d) xs).card ≤ sauerSum m (d + 1) :=
  sauer_shelah_dichotomies_le (affine_halfspace_vc_le d) xs

/-- Sharpness witness: homogeneous linear halfspaces in `ℝ^d` shatter the `d` standard basis
vectors, matching the upper bound `d`. -/
theorem linear_halfspace_shatters_basis (d : ℕ) :
    HypShatters (LinearHalfspaceClass d) (fun i : Fin d => Pi.single i (1 : ℝ)) := by
  intro y
  let w : Fin d → ℝ := fun j => if y j then 1 else -1
  refine ⟨linearHalfspace w, ⟨w, rfl⟩, fun i => ?_⟩
  have hdot : dotProd w (Pi.single i (1 : ℝ)) = w i := by
    simp [dotProd, Pi.single_apply]
  rw [linearHalfspace, hdot]
  cases hy : y i <;> simp [w, hy]

/-- Vertices of the standard `d`-simplex in `ℝ^d`: vertex `0` is the origin and vertex `i + 1`
is the `i`-th standard basis vector `e_i`. -/
def simplexPoint (d : ℕ) : Fin (d + 1) → (Fin d → ℝ) :=
  Fin.cons (0 : Fin d → ℝ) (fun i : Fin d => Pi.single i (1 : ℝ))

/-- **Sharpness Witness for Affine Halfspaces:** Affine halfspaces in `ℝ^d` shatter the `d + 1`
simplex vertices `{0, e_0, ..., e_{d-1}}`, proving the Radon ceiling `d + 1` is tight. -/
theorem affine_halfspace_shatters_simplex (d : ℕ) :
    HypShatters (AffineHalfspaceClass d) (simplexPoint d) := by
  intro y
  let sgn : Bool → ℝ := fun b => if b then 1 else -1
  let b : ℝ := sgn (y 0)
  let w : Fin d → ℝ := fun i => sgn (y i.succ) - b
  refine ⟨affineHalfspace w b, ⟨w, b, rfl⟩, fun k => ?_⟩
  refine Fin.cases ?_ ?_ k
  · simp only [simplexPoint, Fin.cons_zero, affineHalfspace, dotProd_zero_right, zero_add, b, sgn]
    cases hy : y 0 <;> simp
  · intro i
    have hdot : dotProd w (Pi.single i (1 : ℝ)) = w i := by
      simp [dotProd, Pi.single_apply]
    simp only [simplexPoint, Fin.cons_succ, affineHalfspace, hdot, w, sub_add_cancel, sgn]
    cases hy : y i.succ <;> simp

/-! ## Part III — Veronese Feature-Map Lifting & Degree-`D` Polynomial Threshold VC Wall -/

/-- Feature-map linear threshold classifier `x ↦ (⟨θ, Φ(x)⟩ ≥ 0)`. -/
noncomputable def featureThreshold {X : Type*} {M : ℕ}
    (Φ : X → (Fin M → ℝ)) (θ : Fin M → ℝ) : X → Bool :=
  fun x => decide (0 ≤ dotProd θ (Φ x))

/-- Feature-map `≤ 0` threshold classifier `x ↦ (⟨θ, Φ(x)⟩ ≤ 0)`. -/
noncomputable def featureLeThreshold {X : Type*} {M : ℕ}
    (Φ : X → (Fin M → ℝ)) (θ : Fin M → ℝ) : X → Bool :=
  fun x => decide (dotProd θ (Φ x) ≤ 0)

/-- Affine feature-map threshold classifier `x ↦ (⟨θ, Φ(x)⟩ + b ≥ 0)`. -/
noncomputable def affineFeatureThreshold {X : Type*} {M : ℕ}
    (Φ : X → (Fin M → ℝ)) (θ : Fin M → ℝ) (b : ℝ) : X → Bool :=
  fun x => decide (0 ≤ dotProd θ (Φ x) + b)

/-- Class of homogeneous threshold functions over an `M`-dimensional feature map `Φ`. -/
def FeatureThresholdClass {X : Type*} {M : ℕ} (Φ : X → (Fin M → ℝ)) : Set (X → Bool) :=
  {h | ∃ θ : Fin M → ℝ, h = featureThreshold Φ θ}

/-- Class of `≤ 0` threshold functions over an `M`-dimensional feature map `Φ`. -/
def FeatureLeThresholdClass {X : Type*} {M : ℕ} (Φ : X → (Fin M → ℝ)) : Set (X → Bool) :=
  {h | ∃ θ : Fin M → ℝ, h = featureLeThreshold Φ θ}

/-- Class of affine threshold functions over an `M`-dimensional feature map `Φ`. -/
def AffineFeatureThresholdClass {X : Type*} {M : ℕ} (Φ : X → (Fin M → ℝ)) : Set (X → Bool) :=
  {h | ∃ (θ : Fin M → ℝ) (b : ℝ), h = affineFeatureThreshold Φ θ b}

/-- **Feature-Map Threshold VC Ceiling:** Any `M`-dimensional feature map induces a linear
threshold class of VC dimension at most `M`. -/
theorem feature_threshold_vc_le {X : Type*} {M : ℕ} (Φ : X → (Fin M → ℝ)) :
    HypVCDimLe (FeatureThresholdClass Φ) M := by
  intro m xs hsh
  apply linear_halfspace_vc_le M m (fun i => Φ (xs i))
  intro y
  obtain ⟨h, ⟨θ, rfl⟩, hy⟩ := hsh y
  exact ⟨linearHalfspace θ, ⟨θ, rfl⟩, fun i => by simpa [featureThreshold, linearHalfspace] using hy i⟩

theorem feature_threshold_dichotomies_le {X : Type*} {M m : ℕ}
    (Φ : X → (Fin M → ℝ)) (xs : Fin m → X) :
    (DichotomiesOn (FeatureThresholdClass Φ) xs).card ≤ sauerSum m M :=
  sauer_shelah_dichotomies_le (feature_threshold_vc_le Φ) xs

theorem feature_threshold_not_shatter_of_gt {X : Type*} {M m : ℕ}
    (Φ : X → (Fin M → ℝ)) (h : M < m) (xs : Fin m → X) :
    ¬ HypShatters (FeatureThresholdClass Φ) xs := by
  intro hsh
  have := feature_threshold_vc_le Φ m xs hsh
  omega

lemma featureLeThresholdClass_eq_featureThresholdClass {X : Type*} {M : ℕ}
    (Φ : X → (Fin M → ℝ)) :
    FeatureLeThresholdClass Φ = FeatureThresholdClass Φ := by
  ext h
  simp only [FeatureLeThresholdClass, FeatureThresholdClass, Set.mem_setOf_eq]
  constructor
  · rintro ⟨θ, rfl⟩
    refine ⟨-θ, ?_⟩
    funext x
    simp [featureLeThreshold, featureThreshold, dotProd_neg_left]
  · rintro ⟨θ, rfl⟩
    refine ⟨-θ, ?_⟩
    funext x
    simp [featureLeThreshold, featureThreshold, dotProd_neg_left]

theorem featureLe_threshold_vc_le {X : Type*} {M : ℕ} (Φ : X → (Fin M → ℝ)) :
    HypVCDimLe (FeatureLeThresholdClass Φ) M := by
  rw [featureLeThresholdClass_eq_featureThresholdClass]
  exact feature_threshold_vc_le Φ

theorem affineFeature_threshold_vc_le {X : Type*} {M : ℕ} (Φ : X → (Fin M → ℝ)) :
    HypVCDimLe (AffineFeatureThresholdClass Φ) (M + 1) := by
  intro m xs hsh
  apply affine_halfspace_vc_le M m (fun i => Φ (xs i))
  intro y
  obtain ⟨h, ⟨θ, b, rfl⟩, hy⟩ := hsh y
  exact ⟨affineHalfspace θ b, ⟨θ, b, rfl⟩,
    fun i => by simpa [affineFeatureThreshold, affineHalfspace] using hy i⟩

/-! ### Exact Monomial Dimension `C(p + D, D)` & Veronese Lifting -/

/-- All exponent multi-indices `α : Fin p → ℕ` of total degree `∑ i, α i ≤ D`. -/
def degLeFinset (p D : ℕ) : Finset (Fin p → ℕ) :=
  (Fintype.piFinset (fun _ : Fin p => Finset.range (D + 1))).filter
    (fun α => ∑ i : Fin p, α i ≤ D)

lemma mem_degLeFinset {p D : ℕ} {α : Fin p → ℕ} :
    α ∈ degLeFinset p D ↔ ∑ i : Fin p, α i ≤ D := by
  simp only [degLeFinset, Finset.mem_filter, Fintype.mem_piFinset, Finset.mem_range,
    and_iff_right_iff_imp]
  intro hsum i
  have hle : α i ≤ ∑ j : Fin p, α j :=
    Finset.single_le_sum (fun _ _ => Nat.zero_le _) (Finset.mem_univ i)
  omega

/-- **Exact Stars-and-Bars Monomial Dimension:** The number of `p`-variable monomials of total
degree at most `D` is `Nat.choose (p + D) D`. -/
theorem card_degLeFinset (p D : ℕ) : (degLeFinset p D).card = Nat.choose (p + D) D := by
  induction p generalizing D with
  | zero =>
    have heq : degLeFinset 0 D = {Fin.elim0} := by
      ext α
      simp only [mem_degLeFinset, Finset.mem_singleton]
      constructor
      · intro _
        funext i
        exact Fin.elim0 i
      · intro _
        simp
    rw [heq, Finset.card_singleton, zero_add, Nat.choose_self]
  | succ p ihp =>
    induction D with
    | zero =>
      have heq : degLeFinset (p + 1) 0 = {fun _ => 0} := by
        ext α
        simp only [mem_degLeFinset, Nat.le_zero, Finset.sum_eq_zero_iff, Finset.mem_univ,
          true_implies, Finset.mem_singleton]
        exact ⟨fun h => funext h, fun h i => by rw [h]⟩
      rw [heq, Finset.card_singleton, add_zero, Nat.choose_zero_right]
    | succ D ihD =>
      -- Partition `degLeFinset (p + 1) (D + 1)` by whether `α 0 = 0` or `α 0 ≥ 1`
      let S₀ := (degLeFinset (p + 1) (D + 1)).filter (fun α => α 0 = 0)
      let S₁ := (degLeFinset (p + 1) (D + 1)).filter (fun α => α 0 ≠ 0)
      have hpart : (degLeFinset (p + 1) (D + 1)).card = S₀.card + S₁.card :=
        (Finset.card_filter_add_card_filter_not
          (s := degLeFinset (p + 1) (D + 1)) (p := fun α => α 0 = 0)).symm
      -- Bijection `degLeFinset p (D + 1) ≃ S₀` via `β ↦ Fin.cons 0 β`
      have hS₀ : S₀.card = (degLeFinset p (D + 1)).card := by
        symm
        apply Finset.card_bij (fun (β : Fin p → ℕ) _ => Fin.cons 0 β)
        · intro β hβ
          rw [Finset.mem_filter, mem_degLeFinset]
          refine ⟨?_, by simp⟩
          rw [Fin.sum_univ_succ, Fin.cons_zero, zero_add]
          simpa [Fin.cons_succ] using mem_degLeFinset.mp hβ
        · intro β₁ _ β₂ _ heq
          funext i
          have := congr_fun heq i.succ
          simpa using this
        · intro α hα
          rcases Finset.mem_filter.mp hα with ⟨hαmem, hα0⟩
          refine ⟨fun i => α i.succ, ?_, ?_⟩
          · rw [mem_degLeFinset]
            have hsum := mem_degLeFinset.mp hαmem
            rw [Fin.sum_univ_succ, hα0, zero_add] at hsum
            exact hsum
          · funext i
            refine Fin.cases ?_ ?_ i
            · simp [hα0]
            · intro j; simp
      -- Bijection `degLeFinset (p + 1) D ≃ S₁` via `β ↦ Fin.cons (β 0 + 1) (β ∘ Fin.succ)`
      have hS₁ : S₁.card = (degLeFinset (p + 1) D).card := by
        symm
        apply Finset.card_bij (fun β _ => Fin.cons (β 0 + 1) (fun i => β i.succ))
        · intro β hβ
          rw [Finset.mem_filter, mem_degLeFinset]
          refine ⟨?_, by simp⟩
          have hsum := mem_degLeFinset.mp hβ
          rw [Fin.sum_univ_succ] at hsum ⊢
          simp only [Fin.cons_zero, Fin.cons_succ]
          omega
        · intro β₁ _ β₂ _ heq
          funext i
          refine Fin.cases ?_ ?_ i
          · have := congr_fun heq 0
            simp only [Fin.cons_zero] at this
            omega
          · intro j
            have := congr_fun heq j.succ
            simpa using this
        · intro α hα
          rcases Finset.mem_filter.mp hα with ⟨hαmem, hα0⟩
          refine ⟨Fin.cons (α 0 - 1) (fun i => α i.succ), ?_, ?_⟩
          · rw [mem_degLeFinset]
            have hsum := mem_degLeFinset.mp hαmem
            rw [Fin.sum_univ_succ] at hsum ⊢
            simp only [Fin.cons_zero, Fin.cons_succ]
            omega
          · funext i
            refine Fin.cases ?_ ?_ i
            · simp only [Fin.cons_zero]
              omega
            · intro j; simp
      rw [hpart, hS₀, hS₁, ihp (D + 1), ihD]
      have h1 : p + (D + 1) = p + D + 1 := by omega
      have h2 : p + 1 + D = p + D + 1 := by omega
      have h3 : p + 1 + (D + 1) = (p + D + 1) + 1 := by omega
      rw [h1, h2, h3, Nat.choose_succ_succ (p + D + 1) D, Nat.succ_eq_add_one]
      omega

/-- Equivalence indexing the `Nat.choose (p + D) D` monomials of degree `≤ D` in `p` variables. -/
noncomputable def veroneseIndexEquiv (p D : ℕ) :
    Fin (Nat.choose (p + D) D) ≃ degLeFinset p D :=
  (Fintype.equivFinOfCardEq (by rw [Fintype.card_coe, card_degLeFinset])).symm

/-- The Veronese monomial feature map `ℝ^p → ℝ^{C(p + D, D)}` evaluating every monomial of total
degree `≤ D` at `x`. -/
noncomputable def veroneseMap (p D : ℕ) (x : Fin p → ℝ) :
    Fin (Nat.choose (p + D) D) → ℝ :=
  fun j => ∏ i : Fin p, (x i) ^ ((veroneseIndexEquiv p D j).1 i)

/-- Coefficient vector of a multivariate polynomial `P` indexed by monomials of degree `≤ D`. -/
noncomputable def polyCoeffVec {p : ℕ} (D : ℕ) (P : MvPolynomial (Fin p) ℝ) :
    Fin (Nat.choose (p + D) D) → ℝ :=
  fun j => P.coeff (Finsupp.equivFunOnFinite.symm (veroneseIndexEquiv p D j).1)

/-- Every multivariate polynomial `P` of total degree `≤ D` evaluates as the inner product of
its coefficient vector `polyCoeffVec D P` with the Veronese monomial map `veroneseMap p D`. -/
theorem mvPolynomial_eval_eq_dotProd_veronese {p D : ℕ}
    (P : MvPolynomial (Fin p) ℝ) (hdeg : P.totalDegree ≤ D) (x : Fin p → ℝ) :
    MvPolynomial.eval x P = dotProd (polyCoeffVec D P) (veroneseMap p D x) := by
  rw [MvPolynomial.eval_eq']
  have hsub : P.support ⊆
      (degLeFinset p D).image (fun α => Finsupp.equivFunOnFinite.symm α) := by
    intro m hm
    refine Finset.mem_image.mpr ⟨fun i => m i, ?_, ?_⟩
    · rw [mem_degLeFinset]
      have hmdeg : (m.sum fun _ e => e) ≤ P.totalDegree :=
        Finset.le_sup (f := fun s : Fin p →₀ ℕ => s.sum fun _ e => e) hm
      have hsum_eq : (∑ i : Fin p, m i) = m.sum (fun _ e => e) := by
        rw [Finsupp.sum_fintype]
        intro _; rfl
      omega
    · ext i; rfl
  have hzero : ∀ m ∈ (degLeFinset p D).image (fun α => Finsupp.equivFunOnFinite.symm α),
      m ∉ P.support → P.coeff m * ∏ i : Fin p, x i ^ m i = 0 := by
    intro m _ hm
    have hcoeff : P.coeff m = 0 := MvPolynomial.notMem_support_iff.mp hm
    rw [hcoeff, zero_mul]
  rw [Finset.sum_subset hsub hzero]
  rw [Finset.sum_image (fun a _ b _ h => Finsupp.equivFunOnFinite.symm.injective h)]
  unfold dotProd veroneseMap polyCoeffVec
  symm
  rw [Equiv.sum_comp (veroneseIndexEquiv p D)
    (fun α : degLeFinset p D => MvPolynomial.coeff (Finsupp.equivFunOnFinite.symm α.1) P *
      ∏ i : Fin p, x i ^ α.1 i)]
  rw [Finset.sum_coe_sort (degLeFinset p D)
    (fun α => MvPolynomial.coeff (Finsupp.equivFunOnFinite.symm α) P * ∏ i : Fin p, x i ^ α i)]
  rfl

/-- Class of degree-`≤ D` polynomial threshold classifiers `{x | P(x) ≥ 0}` on `ℝ^p`. -/
def PolyThresholdClass (p D : ℕ) : Set ((Fin p → ℝ) → Bool) :=
  {h | ∃ P : MvPolynomial (Fin p) ℝ,
    P.totalDegree ≤ D ∧ h = fun x => decide (0 ≤ MvPolynomial.eval x P)}

/-- Class of degree-`≤ D` polynomial threshold classifiers `{x | P(x) ≤ 0}` on `ℝ^p`. -/
def PolyLeThresholdClass (p D : ℕ) : Set ((Fin p → ℝ) → Bool) :=
  {h | ∃ P : MvPolynomial (Fin p) ℝ,
    P.totalDegree ≤ D ∧ h = fun x => decide (MvPolynomial.eval x P ≤ 0)}

lemma polyThresholdClass_subset_featureThresholdClass (p D : ℕ) :
    PolyThresholdClass p D ⊆ FeatureThresholdClass (veroneseMap p D) := by
  rintro h ⟨P, hdeg, rfl⟩
  refine ⟨polyCoeffVec D P, ?_⟩
  funext x
  simp [featureThreshold, mvPolynomial_eval_eq_dotProd_veronese P hdeg x]

lemma polyLeThresholdClass_eq_polyThresholdClass (p D : ℕ) :
    PolyLeThresholdClass p D = PolyThresholdClass p D := by
  ext h
  simp only [PolyLeThresholdClass, PolyThresholdClass, Set.mem_setOf_eq]
  constructor
  · rintro ⟨P, hdeg, rfl⟩
    refine ⟨-P, by simpa [MvPolynomial.totalDegree_neg] using hdeg, ?_⟩
    funext x
    simp
  · rintro ⟨P, hdeg, rfl⟩
    refine ⟨-P, by simpa [MvPolynomial.totalDegree_neg] using hdeg, ?_⟩
    funext x
    simp

/-- **Degree-`D` Polynomial Threshold VC Wall:** Every degree-`≤ D` polynomial threshold class on
`ℝ^p` has VC dimension at most `Nat.choose (p + D) D`. -/
theorem polynomial_threshold_vc_le_monomial_dim (p D : ℕ) :
    HypVCDimLe (PolyThresholdClass p D) (Nat.choose (p + D) D) :=
  hypVCDimLe_of_subset (polyThresholdClass_subset_featureThresholdClass p D)
    (feature_threshold_vc_le (veroneseMap p D))

theorem polynomial_threshold_dichotomies_le {p D m : ℕ} (xs : Fin m → (Fin p → ℝ)) :
    (DichotomiesOn (PolyThresholdClass p D) xs).card ≤ sauerSum m (Nat.choose (p + D) D) :=
  sauer_shelah_dichotomies_le (polynomial_threshold_vc_le_monomial_dim p D) xs

theorem polynomial_threshold_not_shatter_of_gt {p D m : ℕ}
    (h : Nat.choose (p + D) D < m) (xs : Fin m → (Fin p → ℝ)) :
    ¬ HypShatters (PolyThresholdClass p D) xs := by
  intro hsh
  have := polynomial_threshold_vc_le_monomial_dim p D m xs hsh
  omega

/-- Sharpness at `D = 1`: degree-`≤ 1` polynomial thresholds on `ℝ^p` shatter the `p + 1 = C(p + 1, 1)`
simplex vertices. -/
theorem polyThreshold_one_shatters_simplex (p : ℕ) :
    HypShatters (PolyThresholdClass p 1) (simplexPoint p) := by
  have hsub : AffineHalfspaceClass p ⊆ PolyThresholdClass p 1 := by
    rintro h ⟨w, b, rfl⟩
    let P : MvPolynomial (Fin p) ℝ :=
      (∑ i : Fin p, MvPolynomial.C (w i) * MvPolynomial.X i) + MvPolynomial.C b
    refine ⟨P, ?_, ?_⟩
    · have hsum_deg :
          (∑ i : Fin p, MvPolynomial.C (w i) * MvPolynomial.X i).totalDegree ≤ 1 := by
        refine (MvPolynomial.totalDegree_finsetSum _ _).trans ?_
        apply Finset.sup_le
        intro i _
        calc (MvPolynomial.C (w i) * MvPolynomial.X i).totalDegree
            ≤ (MvPolynomial.C (w i)).totalDegree + (MvPolynomial.X i).totalDegree :=
              MvPolynomial.totalDegree_mul _ _
          _ ≤ 0 + 1 := by
              rw [MvPolynomial.totalDegree_C, MvPolynomial.totalDegree_X]
          _ = 1 := rfl
      calc P.totalDegree
          ≤ max (∑ i : Fin p, MvPolynomial.C (w i) * MvPolynomial.X i).totalDegree
              (MvPolynomial.C b).totalDegree := MvPolynomial.totalDegree_add _ _
        _ ≤ max 1 0 := by rw [MvPolynomial.totalDegree_C]; exact max_le_max hsum_deg le_rfl
        _ = 1 := rfl
    · funext x
      simp [P, affineHalfspace, dotProd, map_add, map_sum, MvPolynomial.eval_C, MvPolynomial.eval_X]
  intro y
  obtain ⟨h, hh, hy⟩ := affine_halfspace_shatters_simplex p y
  exact ⟨h, hsub hh, hy⟩

/-! ### Dual Parameter-Space Polynomial Threshold Classes over Arbitrary Input Spaces `X` -/

/-- For a fixed family of degree-`≤ D` parameter polynomials `G : X → MvPolynomial (Fin p) ℝ`,
the coefficient feature map `X → ℝ^{C(p + D, D)}` extracting the monomial coefficients of `G x`. -/
noncomputable def paramPolyCoeffMap {X : Type*} {p : ℕ}
    (G : X → MvPolynomial (Fin p) ℝ) (D : ℕ) (x : X) :
    Fin (Nat.choose (p + D) D) → ℝ :=
  polyCoeffVec D (G x)

/-- Dual linearization identity: if `(G x).totalDegree ≤ D`, then evaluating `G x` at any
parameter vector `Θ ∈ ℝ^p` equals `⟨veroneseMap p D Θ, paramPolyCoeffMap G D x⟩`. -/
theorem param_poly_eval_eq_dotProd {X : Type*} {p D : ℕ}
    (G : X → MvPolynomial (Fin p) ℝ) (hdeg : ∀ x, (G x).totalDegree ≤ D)
    (Θ : Fin p → ℝ) (x : X) :
    MvPolynomial.eval Θ (G x) = dotProd (veroneseMap p D Θ) (paramPolyCoeffMap G D x) := by
  rw [mvPolynomial_eval_eq_dotProd_veronese (G x) (hdeg x) Θ, dotProd_comm]
  rfl

/-- Parameter-space polynomial threshold class `{x ↦ (eval Θ (G x) ≤ 0) | Θ ∈ ℝ^p}` over an
arbitrary input domain `X`. -/
def ParamPolyThresholdClass {X : Type*} {p : ℕ}
    (G : X → MvPolynomial (Fin p) ℝ) : Set (X → Bool) :=
  {h | ∃ Θ : Fin p → ℝ, h = fun x => decide (MvPolynomial.eval Θ (G x) ≤ 0)}

/-- Parameter-space polynomial threshold class with a free real bailout threshold `t ∈ ℝ`:
`{x ↦ (eval Θ (G x) ≤ t) | Θ ∈ ℝ^p, t ∈ ℝ}`. -/
def ParamPolyAffineThresholdClass {X : Type*} {p : ℕ}
    (G : X → MvPolynomial (Fin p) ℝ) : Set (X → Bool) :=
  {h | ∃ (Θ : Fin p → ℝ) (t : ℝ), h = fun x => decide (MvPolynomial.eval Θ (G x) ≤ t)}

/-- **Dual Parameter-Space Polynomial VC Ceiling:** Over any input domain `X`, a `p`-parameter
degree-`≤ D` polynomial threshold family has VC dimension at most `Nat.choose (p + D) D`. -/
theorem param_poly_threshold_vc_le {X : Type*} {p D : ℕ}
    (G : X → MvPolynomial (Fin p) ℝ) (hdeg : ∀ x, (G x).totalDegree ≤ D) :
    HypVCDimLe (ParamPolyThresholdClass G) (Nat.choose (p + D) D) := by
  have hsub : ParamPolyThresholdClass G ⊆ FeatureLeThresholdClass (paramPolyCoeffMap G D) := by
    rintro h ⟨Θ, rfl⟩
    refine ⟨veroneseMap p D Θ, ?_⟩
    funext x
    simp [featureLeThreshold, param_poly_eval_eq_dotProd G hdeg Θ x]
  exact hypVCDimLe_of_subset hsub (featureLe_threshold_vc_le (paramPolyCoeffMap G D))

/-- With a free threshold parameter `t ∈ ℝ`, a `p`-parameter degree-`≤ D` polynomial threshold
family has VC dimension at most `Nat.choose (p + D) D + 1`. -/
theorem param_poly_affine_threshold_vc_le {X : Type*} {p D : ℕ}
    (G : X → MvPolynomial (Fin p) ℝ) (hdeg : ∀ x, (G x).totalDegree ≤ D) :
    HypVCDimLe (ParamPolyAffineThresholdClass G) (Nat.choose (p + D) D + 1) := by
  have hsub :
      ParamPolyAffineThresholdClass G ⊆ AffineFeatureThresholdClass (paramPolyCoeffMap G D) := by
    rintro h ⟨Θ, t, rfl⟩
    refine ⟨-(veroneseMap p D Θ), t, ?_⟩
    funext x
    simp only [affineFeatureThreshold, dotProd_neg_left, ← param_poly_eval_eq_dotProd G hdeg Θ x]
    congr 1
    exact propext ⟨fun hle => by linarith, fun hge => by linarith⟩
  exact hypVCDimLe_of_subset hsub (affineFeature_threshold_vc_le (paramPolyCoeffMap G D))

/-! ## Part IV — `H`-Fold Boolean Combinations & Procedural Boundary-Neuron Capacity Walls -/

/-- The `H`-fold Boolean combination of hypothesis classes `ℱ : Fin H → Set (X → Bool)` via an
arbitrary Boolean combiner `comb : (Fin H → Bool) → Bool`. -/
def BoolCombinationClass {X : Type*} {H : ℕ}
    (ℱ : Fin H → Set (X → Bool)) (comb : (Fin H → Bool) → Bool) : Set (X → Bool) :=
  {h | ∃ f : Fin H → (X → Bool),
    (∀ k : Fin H, f k ∈ ℱ k) ∧ h = fun x => comb (fun k => f k x)}

/-- The `H`-fold conjunction `⋀_{k < H} h_k(x)` of `H` hypothesis classes. -/
def ConjunctionClass {X : Type*} {H : ℕ} (ℱ : Fin H → Set (X → Bool)) : Set (X → Bool) :=
  BoolCombinationClass ℱ (fun b => decide (∀ k : Fin H, b k = true))

/-- **Product Growth Bound for `H`-Fold Boolean Combinations:** On any `m` sample points, an
`H`-fold Boolean combination of classes `ℱ_0, ..., ℱ_{H-1}` realizes at most
`∏_{k < H} |DichotomiesOn (ℱ k) xs|` distinct dichotomies. -/
theorem boolean_combination_dichotomies_le_prod {X : Type*} {H m : ℕ}
    (ℱ : Fin H → Set (X → Bool)) (comb : (Fin H → Bool) → Bool) (xs : Fin m → X) :
    (DichotomiesOn (BoolCombinationClass ℱ comb) xs).card ≤
      ∏ k : Fin H, (DichotomiesOn (ℱ k) xs).card := by
  let P : Finset (Fin H → (Fin m → Bool)) :=
    Fintype.piFinset (fun k : Fin H => DichotomiesOn (ℱ k) xs)
  let combine : (Fin H → (Fin m → Bool)) → (Fin m → Bool) :=
    fun y i => comb (fun k => y k i)
  have hsub : DichotomiesOn (BoolCombinationClass ℱ comb) xs ⊆ P.image combine := by
    intro z hz
    obtain ⟨h, ⟨f, hf, rfl⟩, hval⟩ := mem_dichotomiesOn.mp hz
    refine Finset.mem_image.mpr ⟨fun k i => f k (xs i), ?_, ?_⟩
    · rw [Fintype.mem_piFinset]
      intro k
      exact mem_dichotomiesOn.mpr ⟨f k, hf k, fun _ => rfl⟩
    · funext i
      exact hval i
  calc (DichotomiesOn (BoolCombinationClass ℱ comb) xs).card
      ≤ (P.image combine).card := Finset.card_le_card hsub
    _ ≤ P.card := Finset.card_image_le
    _ = ∏ k : Fin H, (DichotomiesOn (ℱ k) xs).card := by simp [P, Fintype.card_piFinset]

/-- **Product Growth Bound for `H`-Fold Conjunctions:** Specializes the Boolean combination
product bound to sequential conjunctions `⋀_{k < H} h_k(x)`. -/
theorem conjunction_dichotomies_le_prod {X : Type*} {H m : ℕ}
    (ℱ : Fin H → Set (X → Bool)) (xs : Fin m → X) :
    (DichotomiesOn (ConjunctionClass ℱ) xs).card ≤
      ∏ k : Fin H, (DichotomiesOn (ℱ k) xs).card :=
  boolean_combination_dichotomies_le_prod ℱ _ xs

/-- Combined Sauer–Shelah–Perles product ceiling for `H`-fold Boolean combinations. -/
theorem boolean_combination_sauer_bound {X : Type*} {H m : ℕ}
    {ℱ : Fin H → Set (X → Bool)} {d : Fin H → ℕ}
    (hvc : ∀ k : Fin H, HypVCDimLe (ℱ k) (d k))
    (comb : (Fin H → Bool) → Bool) (xs : Fin m → X) :
    (DichotomiesOn (BoolCombinationClass ℱ comb) xs).card ≤
      ∏ k : Fin H, sauerSum m (d k) := by
  refine (boolean_combination_dichotomies_le_prod ℱ comb xs).trans ?_
  exact Finset.prod_le_prod (fun _ _ => Nat.zero_le _)
    (fun k _ => sauer_shelah_dichotomies_le (hvc k) xs)

/-- Polynomial dichotomy envelope for `H`-fold Boolean combinations:
`|DichotomiesOn| ≤ (m + 1) ^ (∑ k, d k)`. -/
theorem boolean_combination_poly_bound {X : Type*} {H m : ℕ}
    {ℱ : Fin H → Set (X → Bool)} {d : Fin H → ℕ}
    (hvc : ∀ k : Fin H, HypVCDimLe (ℱ k) (d k))
    (comb : (Fin H → Bool) → Bool) (xs : Fin m → X) :
    (DichotomiesOn (BoolCombinationClass ℱ comb) xs).card ≤
      (m + 1) ^ (∑ k : Fin H, d k) := by
  refine (boolean_combination_sauer_bound hvc comb xs).trans ?_
  calc ∏ k : Fin H, sauerSum m (d k)
      ≤ ∏ k : Fin H, (m + 1) ^ (d k) :=
        Finset.prod_le_prod (fun _ _ => Nat.zero_le _) (fun k _ => sauerSum_le_succ_pow m (d k))
    _ = (m + 1) ^ (∑ k : Fin H, d k) := by rw [Finset.prod_pow_eq_pow_sum]

theorem conjunction_poly_bound {X : Type*} {H m : ℕ}
    {ℱ : Fin H → Set (X → Bool)} {d : Fin H → ℕ}
    (hvc : ∀ k : Fin H, HypVCDimLe (ℱ k) (d k)) (xs : Fin m → X) :
    (DichotomiesOn (ConjunctionClass ℱ) xs).card ≤
      (m + 1) ^ (∑ k : Fin H, d k) :=
  boolean_combination_poly_bound hvc _ xs

/-! ### Elementary Polynomial-vs-Exponential Crossing Thresholds -/

lemma two_mul_le_two_pow {a : ℕ} (ha : 2 ≤ a) : 2 * a ≤ 2 ^ a := by
  induction a with
  | zero => omega
  | succ a ih =>
    by_cases h2 : a = 1
    · subst h2; decide
    · have ha2 : 2 ≤ a := by omega
      have hih := ih ha2
      have hpow : 2 ^ (a + 1) = 2 * 2 ^ a := by rw [pow_succ]; ring
      omega

lemma sq_le_two_pow {a : ℕ} (ha : 4 ≤ a) : a ^ 2 ≤ 2 ^ a := by
  induction a with
  | zero => omega
  | succ a ih =>
    by_cases h4 : a = 3
    · subst h4; decide
    · have ha4 : 4 ≤ a := by omega
      have hih := ih ha4
      have h2a : 2 * a + 1 ≤ a ^ 2 := by nlinarith
      have hsq : (a + 1) ^ 2 = a ^ 2 + (2 * a + 1) := by ring
      have hpow : 2 ^ (a + 1) = 2 * 2 ^ a := by rw [pow_succ]; ring
      omega

/-- **Near-Linear Polynomial-vs-Exponential Crossing:** For every `D : ℕ`, whenever
`m ≥ D * (2 * Nat.log 2 D + 5) + 1`, we have `(m + 1) ^ D < 2 ^ m`. -/
theorem succ_pow_lt_two_pow_near_linear {D m : ℕ}
    (hm : D * (2 * Nat.log 2 D + 5) + 1 ≤ m) :
    (m + 1) ^ D < 2 ^ m := by
  cases D with
  | zero =>
    simp only [pow_zero]
    have h1 : 1 ≤ m := by omega
    have h2 : 2 ^ 1 ≤ 2 ^ m := Nat.pow_le_pow_right (by omega) h1
    omega
  | succ D' =>
    set D : ℕ := D' + 1
    have hD_pos : 0 < D := Nat.succ_pos D'
    set L : ℕ := Nat.log 2 D + 1
    have hD_lt : D < 2 ^ L := Nat.lt_pow_succ_log_self (by omega) D
    set q : ℕ := m / D
    have hq_ge : 2 * L + 3 ≤ q := by
      have hmul : D * (2 * L + 3) ≤ m := by
        have hL : 2 * L + 3 = 2 * Nat.log 2 D + 5 := by omega
        rw [hL]
        omega
      exact (Nat.le_div_iff_mul_le hD_pos).mpr (by rw [mul_comm]; exact hmul)
    have hm_lt : m + 1 ≤ D * (q + 1) := by
      have hdiv : D * q + m % D = m := Nat.div_add_mod m D
      have hmod : m % D < D := Nat.mod_lt m hD_pos
      have hring : D * (q + 1) = D * q + D := by ring
      omega
    set a : ℕ := q - L
    have ha_add : L + a = q := by omega
    have ha_ge : 2 ≤ a := by omega
    have hq1_le : q + 1 ≤ 2 ^ a := by
      have h1 : q + 1 ≤ 2 * a := by omega
      exact h1.trans (two_mul_le_two_pow ha_ge)
    have hbase : m + 1 < 2 ^ q := by
      calc m + 1 ≤ D * (q + 1) := hm_lt
        _ < 2 ^ L * (q + 1) := Nat.mul_lt_mul_of_pos_right hD_lt (Nat.succ_pos q)
        _ ≤ 2 ^ L * 2 ^ a := Nat.mul_le_mul_left (2 ^ L) hq1_le
        _ = 2 ^ (L + a) := (pow_add 2 L a).symm
        _ = 2 ^ q := by rw [ha_add]
    have hpow_lt : (m + 1) ^ D < (2 ^ q) ^ D := Nat.pow_lt_pow_left hbase (Nat.ne_of_gt hD_pos)
    have hqm : q * D ≤ m := by
      rw [mul_comm]
      exact Nat.mul_div_le m D
    calc (m + 1) ^ D < (2 ^ q) ^ D := hpow_lt
      _ = 2 ^ (q * D) := (pow_mul 2 q D).symm
      _ ≤ 2 ^ m := Nat.pow_le_pow_right (by omega) hqm

/-- Elementary quadratic crossing variant: `m ≥ D * (D + 4) + 1 → (m + 1) ^ D < 2 ^ m`. -/
theorem succ_pow_lt_two_pow_quad {D m : ℕ}
    (hm : D * (D + 4) + 1 ≤ m) :
    (m + 1) ^ D < 2 ^ m := by
  cases D with
  | zero =>
    simp only [pow_zero]
    have h1 : 1 ≤ m := by omega
    have h2 : 2 ^ 1 ≤ 2 ^ m := Nat.pow_le_pow_right (by omega) h1
    omega
  | succ D' =>
    set D : ℕ := D' + 1
    have hD_pos : 0 < D := Nat.succ_pos D'
    set q : ℕ := m / D
    have hq_ge : D + 4 ≤ q := by
      exact (Nat.le_div_iff_mul_le hD_pos).mpr (by rw [mul_comm]; omega)
    have hm_lt : m + 1 ≤ D * (q + 1) := by
      have hdiv : D * q + m % D = m := Nat.div_add_mod m D
      have hmod : m % D < D := Nat.mod_lt m hD_pos
      have hring : D * (q + 1) = D * q + D := by ring
      omega
    have hbase : m + 1 < 2 ^ q := by
      have hD_lt : D * (q + 1) < q ^ 2 := by nlinarith
      exact lt_of_le_of_lt hm_lt (lt_of_lt_of_le hD_lt (sq_le_two_pow (by omega)))
    have hpow_lt : (m + 1) ^ D < (2 ^ q) ^ D := Nat.pow_lt_pow_left hbase (Nat.ne_of_gt hD_pos)
    have hqm : q * D ≤ m := by
      rw [mul_comm]
      exact Nat.mul_div_le m D
    calc (m + 1) ^ D < (2 ^ q) ^ D := hpow_lt
      _ = 2 ^ (q * D) := (pow_mul 2 q D).symm
      _ ≤ 2 ^ m := Nat.pow_le_pow_right (by omega) hqm

/-- **Shattering Impossibility for `H`-Fold Boolean Combinations:** Once `m` crosses the
near-linear threshold `D_tot * (2 * log₂ D_tot + 5) + 1` (where `D_tot = ∑ k, d k`), no
`H`-fold Boolean combination of classes with VC ceilings `d k` can shatter `m` points. -/
theorem boolean_combination_cannot_shatter_large_m {X : Type*} {H m : ℕ}
    {ℱ : Fin H → Set (X → Bool)} {d : Fin H → ℕ}
    (hvc : ∀ k : Fin H, HypVCDimLe (ℱ k) (d k))
    (comb : (Fin H → Bool) → Bool)
    (hm : (∑ k : Fin H, d k) * (2 * Nat.log 2 (∑ k : Fin H, d k) + 5) + 1 ≤ m)
    (xs : Fin m → X) :
    ¬ HypShatters (BoolCombinationClass ℱ comb) xs := by
  intro hsh
  have hcard : (DichotomiesOn (BoolCombinationClass ℱ comb) xs).card = 2 ^ m :=
    (hypShatters_iff_card_dichotomiesOn _ xs).mp hsh
  have hle := boolean_combination_poly_bound hvc comb xs
  have hlt := succ_pow_lt_two_pow_near_linear hm
  omega

/-- **Explicit Finite VC Ceiling for `H`-Fold Boolean Combinations:**
`VC(BoolCombinationClass ℱ comb) ≤ D_tot * (2 * log₂ D_tot + 5)`. -/
theorem boolean_combination_vc_le {X : Type*} {H : ℕ}
    {ℱ : Fin H → Set (X → Bool)} {d : Fin H → ℕ}
    (hvc : ∀ k : Fin H, HypVCDimLe (ℱ k) (d k))
    (comb : (Fin H → Bool) → Bool) :
    HypVCDimLe (BoolCombinationClass ℱ comb)
      ((∑ k : Fin H, d k) * (2 * Nat.log 2 (∑ k : Fin H, d k) + 5)) := by
  intro m xs hsh
  by_contra hgt
  have hm : (∑ k : Fin H, d k) * (2 * Nat.log 2 (∑ k : Fin H, d k) + 5) + 1 ≤ m := by omega
  exact boolean_combination_cannot_shatter_large_m hvc comb hm xs hsh

/-! ### General `p`-Parameter Degree-`D_k` Procedural Conjunction Capacity Wall -/

/-- A `p`-parameter procedural conjunction class: a single shared parameter vector `Θ ∈ ℝ^p`
simultaneously evaluates `H` polynomial inequalities `eval Θ (G k x) ≤ 0`. -/
def ProceduralConjunctionClass {X : Type*} {p H : ℕ}
    (G : Fin H → X → MvPolynomial (Fin p) ℝ) : Set (X → Bool) :=
  {h | ∃ Θ : Fin p → ℝ,
    h = fun x => decide (∀ k : Fin H, MvPolynomial.eval Θ (G k x) ≤ 0)}

/-- Total Veronese feature dimension `∑_{k < H} C(p + D_k, D_k)` across `H` threshold steps. -/
def proceduralTotalDim (p : ℕ) {H : ℕ} (D : Fin H → ℕ) : ℕ :=
  ∑ k : Fin H, Nat.choose (p + D k) (D k)

lemma proceduralConjunctionClass_subset_conjunction {X : Type*} {p H : ℕ}
    (G : Fin H → X → MvPolynomial (Fin p) ℝ) :
    ProceduralConjunctionClass G ⊆ ConjunctionClass (fun k => ParamPolyThresholdClass (G k)) := by
  rintro h ⟨Θ, rfl⟩
  refine ⟨fun k x => decide (MvPolynomial.eval Θ (G k x) ≤ 0), fun k => ⟨Θ, rfl⟩, ?_⟩
  funext x
  simp

/-- **Dichotomy Ceiling for `p`-Parameter Procedural Conjunctions:** On any `m` inputs, a
`p`-parameter `H`-step procedural conjunction of degrees `D_k` realizes at most
`∏_{k < H} Φ(m, C(p + D_k, D_k))` dichotomies. -/
theorem procedural_conjunction_dichotomies_le {X : Type*} {p H m : ℕ}
    (G : Fin H → X → MvPolynomial (Fin p) ℝ) (D : Fin H → ℕ)
    (hdeg : ∀ k x, (G k x).totalDegree ≤ D k) (xs : Fin m → X) :
    (DichotomiesOn (ProceduralConjunctionClass G) xs).card ≤
      ∏ k : Fin H, sauerSum m (Nat.choose (p + D k) (D k)) := by
  have hmono := Finset.card_le_card
    (dichotomiesOn_mono (proceduralConjunctionClass_subset_conjunction G) xs)
  refine hmono.trans ?_
  exact boolean_combination_sauer_bound
    (fun k => param_poly_threshold_vc_le (G k) (hdeg k)) _ xs

theorem procedural_conjunction_dichotomies_le_pow {X : Type*} {p H m : ℕ}
    (G : Fin H → X → MvPolynomial (Fin p) ℝ) (D : Fin H → ℕ)
    (hdeg : ∀ k x, (G k x).totalDegree ≤ D k) (xs : Fin m → X) :
    (DichotomiesOn (ProceduralConjunctionClass G) xs).card ≤
      (m + 1) ^ proceduralTotalDim p D := by
  have hmono := Finset.card_le_card
    (dichotomiesOn_mono (proceduralConjunctionClass_subset_conjunction G) xs)
  refine hmono.trans ?_
  exact conjunction_poly_bound
    (fun k => param_poly_threshold_vc_le (G k) (hdeg k)) xs

/-- **Procedural Conjunction Shattering Wall:** Once `m` crosses
`M_tot * (2 * log₂ M_tot + 5) + 1` (with `M_tot = ∑_{k < H} C(p + D_k, D_k)`), no `p`-parameter
`H`-step degree-`D_k` procedural conjunction can shatter `m` inputs. -/
theorem procedural_conjunction_cannot_shatter_large_m {X : Type*} {p H m : ℕ}
    (G : Fin H → X → MvPolynomial (Fin p) ℝ) (D : Fin H → ℕ)
    (hdeg : ∀ k x, (G k x).totalDegree ≤ D k)
    (hm : proceduralTotalDim p D * (2 * Nat.log 2 (proceduralTotalDim p D) + 5) + 1 ≤ m)
    (xs : Fin m → X) :
    ¬ HypShatters (ProceduralConjunctionClass G) xs := by
  intro hsh
  have hsh' : HypShatters (ConjunctionClass (fun k => ParamPolyThresholdClass (G k))) xs := by
    intro y
    obtain ⟨h, hh, hy⟩ := hsh y
    exact ⟨h, proceduralConjunctionClass_subset_conjunction G hh, hy⟩
  exact boolean_combination_cannot_shatter_large_m
    (fun k => param_poly_threshold_vc_le (G k) (hdeg k)) _ hm xs hsh'

/-- Explicit finite VC ceiling for `p`-parameter `H`-step procedural conjunctions. -/
theorem procedural_conjunction_vc_le {X : Type*} {p H : ℕ}
    (G : Fin H → X → MvPolynomial (Fin p) ℝ) (D : Fin H → ℕ)
    (hdeg : ∀ k x, (G k x).totalDegree ≤ D k) :
    HypVCDimLe (ProceduralConjunctionClass G)
      (proceduralTotalDim p D * (2 * Nat.log 2 (proceduralTotalDim p D) + 5)) :=
  hypVCDimLe_of_subset (proceduralConjunctionClass_subset_conjunction G)
    (boolean_combination_vc_le (fun k => param_poly_threshold_vc_le (G k) (hdeg k)) _)

/-! ### Instantiation: Complex-Quadratic Escape-Time Procedural Boundary Neurons (`arXiv:2612.10752`) -/

/-- Exact complex quadratic iteration `z_0 = 0`, `z_{k+1} = z_k^2 + c`. -/
def quadIter (c : ℂ) : ℕ → ℂ
  | 0 => 0
  | k + 1 => (quadIter c k) ^ 2 + c

/-- Sequential escape-time boundedness predicate: `‖z_k(c)‖² ≤ R_k²` for all steps `1 ≤ k ≤ H`. -/
noncomputable def boundedThrough (H : ℕ) (R : Fin H → ℝ) (c : ℂ) : Bool :=
  decide (∀ k : Fin H, Complex.normSq (quadIter c (k.1 + 1)) ≤ (R k) ^ 2)

/-- An affine `p`-parameter complex aperture `c_Θ(x) ∈ ℂ` whose real and imaginary coordinates
are degree-`≤ 1` polynomials in the parameter vector `Θ ∈ ℝ^p` for every fixed input `x ∈ X`. -/
structure ParamComplexAperture (X : Type*) (p : ℕ) where
  rePoly : X → MvPolynomial (Fin p) ℝ
  imPoly : X → MvPolynomial (Fin p) ℝ
  re_deg_le : ∀ x, (rePoly x).totalDegree ≤ 1
  im_deg_le : ∀ x, (imPoly x).totalDegree ≤ 1

/-- Evaluate an affine `p`-parameter complex aperture at parameter `Θ` and input `x`. -/
noncomputable def ParamComplexAperture.eval {X : Type*} {p : ℕ}
    (A : ParamComplexAperture X p) (Θ : Fin p → ℝ) (x : X) : ℂ :=
  ⟨MvPolynomial.eval Θ (A.rePoly x), MvPolynomial.eval Θ (A.imPoly x)⟩

/-- Symbolic `(Re, Im)` polynomial pair in `MvPolynomial (Fin p) ℝ` representing `quadIter c k`
as a polynomial in the parameter vector `Θ`. -/
noncomputable def paramQuadIterPoly {p : ℕ}
    (re₀ im₀ : MvPolynomial (Fin p) ℝ) :
    ℕ → MvPolynomial (Fin p) ℝ × MvPolynomial (Fin p) ℝ
  | 0 => (0, 0)
  | k + 1 =>
    let uv := paramQuadIterPoly re₀ im₀ k
    (uv.1 ^ 2 - uv.2 ^ 2 + re₀, 2 * uv.1 * uv.2 + im₀)

/-- Symbolic squared-norm polynomial `u_k(Θ)² + v_k(Θ)²` representing `‖z_k(c_Θ)‖²`. -/
noncomputable def paramQuadNormSqPoly {p : ℕ}
    (re₀ im₀ : MvPolynomial (Fin p) ℝ) (k : ℕ) : MvPolynomial (Fin p) ℝ :=
  let uv := paramQuadIterPoly re₀ im₀ k
  uv.1 ^ 2 + uv.2 ^ 2

lemma eval_paramQuadIterPoly {p : ℕ} (re₀ im₀ : MvPolynomial (Fin p) ℝ) (Θ : Fin p → ℝ) :
    ∀ k : ℕ,
      let c : ℂ := ⟨MvPolynomial.eval Θ re₀, MvPolynomial.eval Θ im₀⟩
      MvPolynomial.eval Θ (paramQuadIterPoly re₀ im₀ k).1 = (quadIter c k).re ∧
      MvPolynomial.eval Θ (paramQuadIterPoly re₀ im₀ k).2 = (quadIter c k).im := by
  intro k
  induction k with
  | zero =>
    simp [paramQuadIterPoly, quadIter]
  | succ k ih =>
    rcases ih with ⟨hre, him⟩
    dsimp only [paramQuadIterPoly, quadIter]
    constructor
    · simp only [map_add, map_sub, sq, map_mul, hre, him, Complex.add_re, Complex.mul_re]
    · simp only [map_add, map_mul, map_ofNat, hre, him, Complex.add_im, sq, Complex.mul_im]
      ring

lemma eval_paramQuadNormSqPoly {p : ℕ} (re₀ im₀ : MvPolynomial (Fin p) ℝ)
    (Θ : Fin p → ℝ) (k : ℕ) :
    let c : ℂ := ⟨MvPolynomial.eval Θ re₀, MvPolynomial.eval Θ im₀⟩
    MvPolynomial.eval Θ (paramQuadNormSqPoly re₀ im₀ k) = Complex.normSq (quadIter c k) := by
  have ⟨hre, him⟩ := eval_paramQuadIterPoly re₀ im₀ Θ k
  dsimp only [paramQuadNormSqPoly]
  simp only [map_add, sq, map_mul, hre, him, Complex.normSq_apply]

lemma paramQuadIterPoly_totalDegree_le {p : ℕ} {re₀ im₀ : MvPolynomial (Fin p) ℝ}
    (hre : re₀.totalDegree ≤ 1) (him : im₀.totalDegree ≤ 1) :
    ∀ k : ℕ, 1 ≤ k →
      (paramQuadIterPoly re₀ im₀ k).1.totalDegree ≤ 2 ^ (k - 1) ∧
      (paramQuadIterPoly re₀ im₀ k).2.totalDegree ≤ 2 ^ (k - 1) := by
  intro k hk
  induction k with
  | zero => omega
  | succ k ih =>
    cases k with
    | zero =>
      simp only [paramQuadIterPoly, zero_pow (by norm_num : 2 ≠ 0), sub_self, zero_add,
        mul_zero, Nat.sub_self, pow_zero]
      exact ⟨hre, him⟩
    | succ k' =>
      have hk1 : 1 ≤ k' + 1 := Nat.succ_pos k'
      obtain ⟨hu, hv⟩ := ih hk1
      simp only [Nat.add_sub_cancel] at hu hv ⊢
      set u := (paramQuadIterPoly re₀ im₀ (k' + 1)).1
      set v := (paramQuadIterPoly re₀ im₀ (k' + 1)).2
      have hpow_ge : 1 ≤ 2 ^ (k' + 1) := Nat.one_le_pow _ _ (by omega)
      have hu2 : (u ^ 2).totalDegree ≤ 2 ^ (k' + 1) := by
        calc (u ^ 2).totalDegree
            ≤ 2 * u.totalDegree := MvPolynomial.totalDegree_pow u 2
          _ ≤ 2 * 2 ^ k' := Nat.mul_le_mul_left 2 hu
          _ = 2 ^ (k' + 1) := by rw [pow_succ']
      have hv2 : (v ^ 2).totalDegree ≤ 2 ^ (k' + 1) := by
        calc (v ^ 2).totalDegree
            ≤ 2 * v.totalDegree := MvPolynomial.totalDegree_pow v 2
          _ ≤ 2 * 2 ^ k' := Nat.mul_le_mul_left 2 hv
          _ = 2 ^ (k' + 1) := by rw [pow_succ']
      have huv : (2 * u * v).totalDegree ≤ 2 ^ (k' + 1) := by
        calc (2 * u * v).totalDegree
            ≤ (2 * u).totalDegree + v.totalDegree := MvPolynomial.totalDegree_mul _ _
          _ ≤ ((2 : MvPolynomial (Fin p) ℝ).totalDegree + u.totalDegree) + v.totalDegree :=
              Nat.add_le_add_right (MvPolynomial.totalDegree_mul _ _) _
          _ ≤ (0 + 2 ^ k') + 2 ^ k' := by
              have h2deg : (2 : MvPolynomial (Fin p) ℝ).totalDegree = 0 := by
                rw [show (2 : MvPolynomial (Fin p) ℝ) = MvPolynomial.C (2 : ℝ) from
                  (map_ofNat MvPolynomial.C 2).symm, MvPolynomial.totalDegree_C]
              rw [h2deg]
              exact Nat.add_le_add (Nat.add_le_add_left hu 0) hv
          _ = 2 ^ (k' + 1) := by rw [zero_add, pow_succ']; ring
      dsimp only [paramQuadIterPoly]
      constructor
      · refine (MvPolynomial.totalDegree_add _ _).trans (max_le ?_ (hre.trans hpow_ge))
        exact (MvPolynomial.totalDegree_sub _ _).trans (max_le hu2 hv2)
      · exact (MvPolynomial.totalDegree_add _ _).trans (max_le huv (him.trans hpow_ge))

/-- **Iterated Squaring Degree Bound in Parameter Space:** For any affine `p`-parameter complex
aperture, `‖z_k(c_Θ)‖²` is a polynomial in `Θ ∈ ℝ^p` of total degree at most `2 ^ k` (for `k ≥ 1`). -/
theorem paramQuadNormSqPoly_totalDegree_le {p : ℕ} {re₀ im₀ : MvPolynomial (Fin p) ℝ}
    (hre : re₀.totalDegree ≤ 1) (him : im₀.totalDegree ≤ 1)
    {k : ℕ} (hk : 1 ≤ k) :
    (paramQuadNormSqPoly re₀ im₀ k).totalDegree ≤ 2 ^ k := by
  obtain ⟨hu, hv⟩ := paramQuadIterPoly_totalDegree_le hre him k hk
  dsimp only [paramQuadNormSqPoly]
  have h2k : 2 * 2 ^ (k - 1) = 2 ^ k := by
    cases k with
    | zero => omega
    | succ k' => simp [pow_succ']
  refine (MvPolynomial.totalDegree_add _ _).trans (max_le ?_ ?_)
  · exact (MvPolynomial.totalDegree_pow _ 2).trans (by rw [← h2k]; exact Nat.mul_le_mul_left 2 hu)
  · exact (MvPolynomial.totalDegree_pow _ 2).trans (by rw [← h2k]; exact Nat.mul_le_mul_left 2 hv)

/-- Hypothesis class of `H`-step complex-quadratic escape-time boundedness predicates over an
affine `p`-parameter complex aperture `A` with step bailouts `R : Fin H → ℝ`. -/
def ComplexQuadEscapeClass {X : Type*} {p : ℕ}
    (A : ParamComplexAperture X p) (H : ℕ) (R : Fin H → ℝ) : Set (X → Bool) :=
  {h | ∃ Θ : Fin p → ℝ, h = fun x => boundedThrough H R (A.eval Θ x)}

/-- Total Veronese monomial dimension across steps `k = 1, ..., H` of a `p`-parameter
complex-quadratic boundary neuron: `∑_{k=1}^{H} C(p + 2^k, 2^k)`. -/
def complexQuadTotalDim (p H : ℕ) : ℕ :=
  proceduralTotalDim p (fun k : Fin H => 2 ^ (k.1 + 1))

private noncomputable def complexQuadStepPoly {X : Type*} {p H : ℕ}
    (A : ParamComplexAperture X p) (R : Fin H → ℝ) :
    Fin H → X → MvPolynomial (Fin p) ℝ :=
  fun k x => paramQuadNormSqPoly (A.rePoly x) (A.imPoly x) (k.1 + 1) - MvPolynomial.C ((R k) ^ 2)

private lemma complexQuadEscapeClass_eq_procedural {X : Type*} {p H : ℕ}
    (A : ParamComplexAperture X p) (R : Fin H → ℝ) :
    ComplexQuadEscapeClass A H R = ProceduralConjunctionClass (complexQuadStepPoly A R) := by
  ext h
  simp only [ComplexQuadEscapeClass, ProceduralConjunctionClass, Set.mem_setOf_eq]
  refine exists_congr (fun Θ => ?_)
  constructor <;> intro heq <;> subst heq <;> funext x
  · simp only [boundedThrough, complexQuadStepPoly, ParamComplexAperture.eval, map_sub,
      MvPolynomial.eval_C, eval_paramQuadNormSqPoly, sub_nonpos]
    exact decide_eq_decide.mpr Iff.rfl
  · simp only [boundedThrough, complexQuadStepPoly, ParamComplexAperture.eval, map_sub,
      MvPolynomial.eval_C, eval_paramQuadNormSqPoly, sub_nonpos]
    exact decide_eq_decide.mpr Iff.rfl

private lemma complexQuadStepPoly_deg_le {X : Type*} {p H : ℕ}
    (A : ParamComplexAperture X p) (R : Fin H → ℝ) (k : Fin H) (x : X) :
    (complexQuadStepPoly A R k x).totalDegree ≤ 2 ^ (k.1 + 1) := by
  dsimp only [complexQuadStepPoly]
  refine (MvPolynomial.totalDegree_sub _ _).trans (max_le ?_ ?_)
  · exact paramQuadNormSqPoly_totalDegree_le (A.re_deg_le x) (A.im_deg_le x) (Nat.succ_pos k.1)
  · rw [MvPolynomial.totalDegree_C]
    exact Nat.zero_le _

/-- **Complex-Quadratic Escape-Time Dichotomy Ceiling:** On any `m` inputs, a `p`-parameter
`H`-step complex-quadratic escape-time neuron realizes at most
`∏_{k=1}^{H} Φ(m, C(p + 2^k, 2^k))` dichotomies. -/
theorem complex_quad_escape_dichotomies_le {X : Type*} {p H m : ℕ}
    (A : ParamComplexAperture X p) (R : Fin H → ℝ) (xs : Fin m → X) :
    (DichotomiesOn (ComplexQuadEscapeClass A H R) xs).card ≤
      ∏ k : Fin H, sauerSum m (Nat.choose (p + 2 ^ (k.1 + 1)) (2 ^ (k.1 + 1))) := by
  rw [complexQuadEscapeClass_eq_procedural]
  exact procedural_conjunction_dichotomies_le (complexQuadStepPoly A R)
    (fun k : Fin H => 2 ^ (k.1 + 1)) (complexQuadStepPoly_deg_le A R) xs

/-- **Complex-Quadratic Escape-Time Shattering Wall:** Once `m` crosses
`M_tot * (2 * log₂ M_tot + 5) + 1` (with `M_tot = complexQuadTotalDim p H`), no `p`-parameter
`H`-step complex-quadratic escape-time neuron can shatter `m` inputs. -/
theorem complex_quad_escape_cannot_shatter_large_m {X : Type*} {p H m : ℕ}
    (A : ParamComplexAperture X p) (R : Fin H → ℝ)
    (hm : complexQuadTotalDim p H * (2 * Nat.log 2 (complexQuadTotalDim p H) + 5) + 1 ≤ m)
    (xs : Fin m → X) :
    ¬ HypShatters (ComplexQuadEscapeClass A H R) xs := by
  rw [complexQuadEscapeClass_eq_procedural]
  exact procedural_conjunction_cannot_shatter_large_m (complexQuadStepPoly A R)
    (fun k : Fin H => 2 ^ (k.1 + 1)) (complexQuadStepPoly_deg_le A R) hm xs

/-- Explicit finite VC ceiling for `p`-parameter `H`-step complex-quadratic escape-time neurons. -/
theorem complex_quad_escape_vc_le {X : Type*} {p H : ℕ}
    (A : ParamComplexAperture X p) (R : Fin H → ℝ) :
    HypVCDimLe (ComplexQuadEscapeClass A H R)
      (complexQuadTotalDim p H * (2 * Nat.log 2 (complexQuadTotalDim p H) + 5)) := by
  rw [complexQuadEscapeClass_eq_procedural]
  exact procedural_conjunction_vc_le (complexQuadStepPoly A R)
    (fun k : Fin H => 2 ^ (k.1 + 1)) (complexQuadStepPoly_deg_le A R)

/-- The 3-parameter axis-aligned `Quadro` complex aperture (`arXiv:2612.10752`):
`c_Θ(x₁, x₂) = (c_x + s x₁) + i(c_y + s x₂)` with `Θ = (c_x, c_y, s) ∈ ℝ^3`. -/
noncomputable def quadroAperture : ParamComplexAperture (ℝ × ℝ) 3 where
  rePoly x := MvPolynomial.X 0 + MvPolynomial.C x.1 * MvPolynomial.X 2
  imPoly x := MvPolynomial.X 1 + MvPolynomial.C x.2 * MvPolynomial.X 2
  re_deg_le x := by
    have hX0 : (MvPolynomial.X (0 : Fin 3) : MvPolynomial (Fin 3) ℝ).totalDegree ≤ 1 := by
      rw [MvPolynomial.totalDegree_X]
    have hX2 : (MvPolynomial.X (2 : Fin 3) : MvPolynomial (Fin 3) ℝ).totalDegree ≤ 1 := by
      rw [MvPolynomial.totalDegree_X]
    refine (MvPolynomial.totalDegree_add _ _).trans (max_le hX0 ?_)
    calc ((MvPolynomial.C x.1 : MvPolynomial (Fin 3) ℝ) * MvPolynomial.X 2).totalDegree
        ≤ (MvPolynomial.C x.1 : MvPolynomial (Fin 3) ℝ).totalDegree +
            (MvPolynomial.X (2 : Fin 3) : MvPolynomial (Fin 3) ℝ).totalDegree :=
          MvPolynomial.totalDegree_mul _ _
      _ ≤ 0 + 1 := by
          rw [MvPolynomial.totalDegree_C]
          exact Nat.add_le_add_left hX2 0
      _ = 1 := rfl
  im_deg_le x := by
    have hX1 : (MvPolynomial.X (1 : Fin 3) : MvPolynomial (Fin 3) ℝ).totalDegree ≤ 1 := by
      rw [MvPolynomial.totalDegree_X]
    have hX2 : (MvPolynomial.X (2 : Fin 3) : MvPolynomial (Fin 3) ℝ).totalDegree ≤ 1 := by
      rw [MvPolynomial.totalDegree_X]
    refine (MvPolynomial.totalDegree_add _ _).trans (max_le hX1 ?_)
    calc ((MvPolynomial.C x.2 : MvPolynomial (Fin 3) ℝ) * MvPolynomial.X 2).totalDegree
        ≤ (MvPolynomial.C x.2 : MvPolynomial (Fin 3) ℝ).totalDegree +
            (MvPolynomial.X (2 : Fin 3) : MvPolynomial (Fin 3) ℝ).totalDegree :=
          MvPolynomial.totalDegree_mul _ _
      _ ≤ 0 + 1 := by
          rw [MvPolynomial.totalDegree_C]
          exact Nat.add_le_add_left hX2 0
      _ = 1 := rfl

lemma eval_quadroAperture (Θ : Fin 3 → ℝ) (x : ℝ × ℝ) :
    quadroAperture.eval Θ x = ⟨Θ 0 + x.1 * Θ 2, Θ 1 + x.2 * Θ 2⟩ := by
  simp [ParamComplexAperture.eval, quadroAperture]

/-- `Quadro` 3-parameter escape-time dichotomy ceiling at horizon `H` and uniform bailout `R`. -/
theorem quadro_escape_dichotomies_le {H m : ℕ} (R : ℝ) (xs : Fin m → ℝ × ℝ) :
    (DichotomiesOn (ComplexQuadEscapeClass quadroAperture H (fun _ => R)) xs).card ≤
      ∏ k : Fin H, sauerSum m (Nat.choose (3 + 2 ^ (k.1 + 1)) (2 ^ (k.1 + 1))) :=
  complex_quad_escape_dichotomies_le quadroAperture (fun _ => R) xs

/-- `Quadro` 3-parameter escape-time shattering impossibility past the finite VC ceiling. -/
theorem quadro_escape_cannot_shatter_large_m {H m : ℕ} (R : ℝ)
    (hm : complexQuadTotalDim 3 H * (2 * Nat.log 2 (complexQuadTotalDim 3 H) + 5) + 1 ≤ m)
    (xs : Fin m → ℝ × ℝ) :
    ¬ HypShatters (ComplexQuadEscapeClass quadroAperture H (fun _ => R)) xs :=
  complex_quad_escape_cannot_shatter_large_m quadroAperture (fun _ => R) hm xs

/-- `Quadro` 3-parameter escape-time finite VC-dimension ceiling. -/
theorem quadro_escape_vc_le (H : ℕ) (R : ℝ) :
    HypVCDimLe (ComplexQuadEscapeClass quadroAperture H (fun _ => R))
      (complexQuadTotalDim 3 H * (2 * Nat.log 2 (complexQuadTotalDim 3 H) + 5)) :=
  complex_quad_escape_vc_le quadroAperture (fun _ => R)

end StandaloneProofs.OptimizationAndLearningTheory.PolynomialThresholdVCDimensionAndProceduralCapacityWalls
