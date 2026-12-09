# Finite Boolean-Frame Descent, Zero-Extended Pullbacks, Atom Patching, and State Interchange

## Problem & Main Results

Alongside categorical Čech groupoid descent, finite localic and clopen Boolean-algebra covers govern how local guard domains, partial pullbacks, mask-stable function classes, and quotient state atlases glue globally without choosing representatives. This file mechanizes five self-contained finite clopen-descent constructions:

1. **Finite distributive-lattice / Boolean-frame descent.** Given a finite family of charts $U : I \to L$ in any bounded distributive lattice $L$ covering $\top$ ($\bigsqcup_i U_i = \top$), restriction $V \mapsto (V \sqcap U_i)_i$ into the matching corner `MatchingCorner U` and finite-join gluing $(V_i)_i \mapsto \bigsqcup_i V_i$ are mutually inverse bounded-lattice homomorphisms forming an order isomorphism $L \simeq_o \operatorname{MatchingCorner}(U)$ (`glue_restrict`, `restrict_glue`, `glue_unique`, `restrictionOrderIso`).

2. **Marked zero-extended pullbacks.** For a bottom-preserving partial Boolean pullback realized by an admitted partial map $G$ on `P.domain` with an explicit domain decider, the marked zero-extended pullback $G_{\text{ext}}(f)(x) = \text{if } x \in P.\text{domain then } f(G(x)) \text{ else } 0$ is independent of the decider (`zeroExtended_independent_of_domain_decider`), additive and multiplicative (`zeroExtended_add`, `zeroExtended_mul`), unital if and only if the domain is full (`zeroExtended_one_eq_one_iff`), injective up to agreement on the native image (`zeroExtended_eq_iff_agree_on_native_image`), and composes contravariantly over `P.domain ⊓ P Q.domain` (`zeroExtended_comp`).

3. **Representative-free finite Boolean atom patching and clopen flag descent.** For a finite concrete Boolean guard algebra $B$ on an arbitrary carrier $K$, representative-free class cells `classCell B q` form a disjoint atomic partition (`classCell_is_partition_atom`, `classCell_disjoint`). Any additive function class, subalgebra, or submodule closed under Boolean masks (`MaskStable`) satisfies exact local-to-global membership (`mem_iff_locallyExtendable`, `subalgebra_mem_iff_locallyExtendable`, `submodule_mem_iff_locallyExtendable`) with unique global reconstruction (`eq_of_eqOn_cover`), lifting to canonical algebraic and linear equivalences between local and global flags (`local_eq_global`, `localEquivGlobal`, `MarkedAlgebraFlags.all_exact`, `PointedModuleFlags.all_exact`).

4. **Strict-atlas state closure and descent interchange.** On a carrier $R$ covered by literal charts `chart : I → Set R` with a global setoid `global` and authored local setoids `authored` satisfying `actual i ≤ authored i`, the canonical two-leg quotient span
   $$\operatorname{Quotient}(\mathrm{authoredGenerated}) \leftarrow \operatorname{Quotient}(\mathrm{actualGenerated}) \rightarrow \operatorname{Quotient}(\mathrm{global})$$
   is exact (`ExactStateSpan`) if and only if both chartwise `LocalRecovery` (`localLeg_bijective_iff_localRecovery`) and `QuotientEffective` (`effectivityLeg_bijective_iff`) hold (`exactStateSpan_iff`), yielding a canonical representative-preserving bijection `exactEndpointEquiv` (`exists_bijective_globalToAuthored_iff`).

## How the Proof Works

In Section 2, distributivity of finite joins over meets proves both directions of `restrictionOrderIso` directly: `glue_restrict` computes $\bigsqcup_i (V \sqcap U_i) = V \sqcap \bigsqcup_i U_i = V \sqcap \top = V$, while `restrict_glue` uses the matching-corner condition $V_j \sqcap U_i = V_i \sqcap U_j \le V_i$ to collapse $(\bigsqcup_j V_j) \sqcap U_i = \bigsqcup_j (V_j \sqcap U_i) = V_i$. No Boolean complements or finiteness of $L$ are needed—only finiteness of the index set $I$.

In Section 4, finiteness of the concrete Boolean algebra $B$ makes the guard-equivalence quotient finite (`finite_guardAlgebra_iff_guardQuotient`), so each atom `classCell B q` lies inside at least one cover chart (`classCell_le_some_chart`). Masking each local extension by the indicator of its atom and summing over the finite partition (`patchSum`) reconstructs the unique global function inside any `MaskStable` class without choosing representatives.

**Concrete boundary characterizations:**
- **Non-unitality and non-injectivity of partial zero-extensions (`zeroExtended_not_unital_of_exists_outside`, `zeroExtended_not_injective_of_missed_target`):** Whenever a single point lies outside `P.domain`, `zeroExtended 1` evaluates to $0$ there and fails unitality; whenever a target point is missed by the native image, two functions differing only at that target pull back identically, breaking injectivity.
- **Independence of the two strict-atlas obligations (`localLeg_bijective_iff_localRecovery`, `exactStateSpan_iff`):** Chartwise local recovery forces the left leg to be bijective (`actualGenerated = authoredGenerated`), while global quotient effectivity forces the right leg to be bijective (`actualGenerated = global`); both are required for the canonical endpoint bijection.

## Prior Art & Exact Scope

**Attribution.** Boolean-algebra atomic partitions and Stone clopen duality originate with Stone (*Trans. AMS* 1936); categorical effective descent and patching equalizers go back to Grothendieck (*FGA* Exp. 190, 1959–1960; *SGA 1*); distributive-lattice frames and localic clopen descent follow Johnstone (*Stone Spaces*, 1982). The marked zero-extended pullback calculus, representative-free finite atom patching, independent flag descent, and two-leg strict-atlas interchange span are mechanized directly in this file.

**Exact scope.** Pure theoretical result (no empirical model run). `restrictionOrderIso` assumes a finite cover index `Fintype I` (not arbitrary infinite frame joins). `mem_iff_locallyExtendable` and flag descent require a finite concrete Boolean guard algebra (`Finite B`) and explicit `MaskStable` closure (never inferred from subalgebra or submodule closure alone). `StrictStateAtlas` covers literal subset charts (`Subtype.val`) on one carrier, not general immersions or nonabelian Čech 1-cocycles.

## Research Context

Pure theoretical / structural result (no empirical model run); developed to complete the finite localic and Boolean-frame descent wing alongside Čech groupoid descent, establishing exact finite Boolean-frame descent, marked zero-extended pullbacks, finite Boolean atom patching, and strict-atlas state closure/descent interchange.

## Map to the Lean File

All results are mechanized in [FiniteBooleanFrameAndClopenInterchangeDescent.lean](./FiniteBooleanFrameAndClopenInterchangeDescent.lean) (`0 sorry`, standard Lean axioms only).

| Mathematical claim | Verified Lean declaration(s) |
|---|---|
| Finite distributive-lattice / Boolean-frame descent isomorphism | `MatchingCorner`, `glue_restrict`, `restrict_glue`, `glue_unique`, `restrictionOrderIso` |
| Marked zero-extended pullbacks, unitality, injectivity & composition | `MarkedAdmittedGuardMap`, `zeroExtended_independent_of_domain_decider`, `zeroExtended_add`, `zeroExtended_mul`, `zeroExtended_one_eq_one_iff`, `zeroExtended_not_unital_of_exists_outside`, `zeroExtended_eq_iff_agree_on_native_image`, `zeroExtended_not_injective_of_missed_target`, `zeroExtended_comp` |
| Finite Boolean atom partition & representative-free patching | `classCell_is_partition_atom`, `classCell_disjoint`, `AtomPatchData`, `mem_iff_locallyExtendable`, `eq_of_eqOn_cover`, `subalgebra_mem_iff_locallyExtendable`, `submodule_mem_iff_locallyExtendable` |
| Independent local-vs.-global clopen flag descent | `SubalgebraDatum`, `SubmoduleDatum`, `local_eq_global`, `localEquivGlobal`, `MarkedAlgebraFlags.all_exact`, `PointedModuleFlags.all_exact` |
| Strict-atlas two-leg state closure/descent interchange span | `StrictStateAtlas`, `localLeg_bijective_iff_localRecovery`, `exactStateSpan_iff`, `exists_bijective_globalToAuthored_iff`, `exactEndpointEquiv` |
