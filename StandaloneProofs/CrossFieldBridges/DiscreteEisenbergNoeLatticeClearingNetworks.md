# Discrete-Cent Galois Lattice Transfer for Eisenberg–Noe Clearing Networks

## Problem & Main Results

In the classical Eisenberg–Noe interbank clearing model, banks hold operating cash $e_i \ge 0$, nominal liabilities $\bar L_i$, and proportional obligations $\Pi_{ji}$, and the clearing payment vector $p^*$ solves the real fixed-point equation $p^* = \Phi(p^*) = \min(\bar L, e + \Pi^\top p^*)$. Real financial ledgers settle in discrete integer currency units (cents $k / 100$). Does rounding $\Phi$ onto integer cents preserve exact feasibility, can downward Tarski iteration terminate in finitely many steps with either the greatest clearing vector or an infeasibility certificate, and how badly can rounding diverge from continuous real clearing?

1. **Zero-imprecision $n$-ary Galois lattice transfer.** Given any strictly monotone grid decoding $\operatorname{val} : \mathbb{Z} \to \mathbb{R}$ with Galois right-adjoint floor $\operatorname{floorRank} : \mathbb{R} \to \mathbb{Z}$ (`GaloisConnection val floorRank`) and any coordinatewise monotone operator $F : (\mathrm{Fin}\,n \to \mathbb{R}) \to (\mathrm{Fin}\,n \to \mathbb{R})$, the induced discrete lattice operator $T(r)_i = \operatorname{floorRank}(F(\operatorname{val} \circ r)_i)$ is monotone (`galoisOp_monotone`) and incurs **zero imprecision** on sub-solutions:
   $$(\forall i,\, \operatorname{val}(r_i) \le F(\operatorname{val} \circ r)_i) \iff (\forall i,\, r_i \le T(r)_i)$$
   (`galois_nary_zero_imprecision_iff`, `galois_nary_greatest_real_iff_greatest_lattice`). Every exact real grid fixed point is also a discrete lattice fixed point (`galois_exact_real_fixed_is_lattice_fixed`).

2. **Finite synchronous box dichotomy and pre-fixed Tarski clearing.** Starting from an upper box corner $\mathrm{hi}$ and iterating synchronous downward relaxation `stepSync T r i := min (r i) (T r i)` terminates in at most $\operatorname{boxPotential}(\mathrm{lo}, \mathrm{hi}) + 1$ steps, returning either the unique pointwise-greatest discrete sub-solution in $[\mathrm{lo}, \mathrm{hi}]$ or a finite coordinate-drop refutation witness (`galois_nary_box_dichotomy_complete`). Whenever $\mathrm{hi}$ is pre-fixed ($F(\operatorname{val} \circ \mathrm{hi}) \le \operatorname{val} \circ \mathrm{hi}$), synchronous relaxation agrees with raw Tarski iteration $T^{[k]}(\mathrm{hi})$ and the feasible branch yields an exact discrete fixed point $T(r^*) = r^*$ (`galois_nary_prefixed_clearing_dichotomy`).

3. **Discrete-cent Eisenberg–Noe instantiation and 10× rounding contagion separation.** Instantiating $\operatorname{val}(k) = k / 100$ and $\operatorname{floorRank}(x) = \lfloor 100 x \rfloor$ (`cent_galoisConnection`) yields a complete discrete-cent clearing dichotomy (`eisenbergNoe_discrete_clearing_dichotomy`, `eisenbergNoe_obligation_cap_clearing_dichotomy`), verified on a 3-bank default cascade and separated sharply from continuous real clearing on a 2-bank leverage loop.

## How the Proof Works

The adjunction $\operatorname{val}(k) \le x \iff k \le \operatorname{floorRank}(x)$ applied coordinatewise translates real feasibility $\operatorname{val}(r_i) \le F(\operatorname{val} \circ r)_i$ into the integer inequality $r_i \le T(r)_i$ with zero rounding relaxation gap. Defining the nonnegative integer potential $\operatorname{boxPotential}(\mathrm{lo}, r) = \sum_i (r_i - \mathrm{lo}_i)_+$, every non-stationary synchronous step drops at least one coordinate strictly while remaining $\ge \mathrm{lo}$ (unless it exits the box, certifying infeasibility by monotonicity because any feasible $x \in [\mathrm{lo}, \mathrm{hi}]$ satisfies $x \le \mathrm{stepSync}^k(\mathrm{hi})$ inductively). Hence termination within $\operatorname{boxPotential}(\mathrm{lo}, \mathrm{hi}) + 1$ steps is guaranteed by well-founded descent on $\mathbb{N}$.

**Concrete worked witnesses:**
- **3-bank cyclic default cascade (`threeBank_exact_discrete_clearing_witness`):** A 3-bank liability cycle $0 \to 1 \to 2 \to 0$ converges under finite downward Tarski iteration to its unique greatest discrete-cent clearing fixed point $(280\text{¢}, 210\text{¢}, 140\text{¢})$.
- **Continuous-vs.-discrete 10× rounding collapse (`twoBank_continuous_vs_discrete_separation_witness`):** In a 2-bank high-leverage loop, the exact continuous Eisenberg–Noe clearing vector $p^* = (\frac{1}{19}, \frac{9}{190}) \approx (5.26\text{¢}, 4.74\text{¢})$ lies strictly inside the box $[(5\text{¢}, 4\text{¢}), (6\text{¢}, 5\text{¢})]$. Yet **zero** discrete-cent clearing vectors exist anywhere in $[(5\text{¢}, 4\text{¢}), (100\text{¢}, 100\text{¢})]$ (refuted in 3 downward steps from $(6\text{¢}, 5\text{¢})$), and over $[(0\text{¢}, 0\text{¢}), (100\text{¢}, 100\text{¢})]$ downward cent rounding cascades all the way down to $(1\text{¢}, 0\text{¢})$—a $10\times$ collapse from continuous clearing.

## Prior Art & Exact Scope

**Attribution.** The static proportional-repayment interbank clearing fixed-point model $p^* = \min(\bar L, e + \Pi^\top p^*)$ is due to Eisenberg & Noe (*Management Science* 47(2), 2001), built on Knaster–Tarski monotone fixed-point theory. The $n$-ary zero-imprecision Galois rank-transfer theorem, finite box-potential dichotomy, and discrete-cent separation witnesses are mechanized directly in this file.

**Exact scope.** Covers the static Eisenberg–Noe operator $\Phi_i(p) = \min(\bar L_i, e_i + \sum_j \Pi_{ji} p_j)$ with nonnegative operating cash $e_i \ge 0$ and column-substochastic relative liability matrix $\Pi$ on any strictly monotone Galois-connected discrete grid. Does not model bankruptcy costs (Rogers–Veraart extensions), fire-sale price impact, cross-holdings, or multi-period liquidity dynamics.

## Research Context

Pure theoretical / structural result (no empirical model run); developed as a cross-field application of Tarski lattice fixed-point theory and zero-imprecision Galois rank transfer to discrete-cent Eisenberg–Noe financial liability clearing networks, proving exact greatest-and-least clearing-vector fixed points, monotone systemic default cascades, and a concrete 2-bank witness separating continuous real clearing from discrete integer-cent clearing.

## Map to the Lean File

All results are mechanized in [DiscreteEisenbergNoeLatticeClearingNetworks.lean](./DiscreteEisenbergNoeLatticeClearingNetworks.lean) (`0 sorry`, standard Lean axioms only).

| Mathematical claim | Verified Lean declaration(s) |
|---|---|
| Zero-imprecision $n$-ary Galois equivalence & fixed-point preservation | `galois_floor_val_eq`, `galoisOp_monotone`, `galois_nary_zero_imprecision_iff`, `galois_nary_real_feasible_iff_lattice_feasible`, `galois_nary_greatest_real_iff_greatest_lattice`, `galois_exact_real_fixed_is_lattice_fixed` |
| Finite box-potential descent & synchronous box dichotomy | `boxPotential_lt_of_strict_step`, `nary_box_dichotomy_complete`, `galois_nary_box_dichotomy_complete`, `nary_prefixed_fixed_point_dichotomy`, `galois_nary_prefixed_clearing_dichotomy` |
| Discrete-cent Eisenberg–Noe clearing network & dichotomy | `EisenbergNoeNetwork`, `eisenbergNoeOp`, `eisenbergNoeOp_monotone`, `cent_galoisConnection`, `eisenbergNoe_discrete_clearing_dichotomy`, `eisenbergNoe_obligation_cap_clearing_dichotomy` |
| 3-bank default cascade & 2-bank continuous-vs.-discrete witness | `threeBank_exact_discrete_clearing_witness`, `twoBank_continuous_vs_discrete_separation_witness` |
