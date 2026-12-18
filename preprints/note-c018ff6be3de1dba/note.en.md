# BIP 340 — When Is the x-Coordinate Sufficient to Recover a Point?

## Research Question and Bitcoin Context

The [BIP 340](https://bips.dev/340/) specification represents a public key by the 32-byte encoding of its x-coordinate. During decoding, the `lift_x` function selects the point whose canonical y-coordinate is even. This convention is used in Schnorr signature verification and in the reconstruction of the Taproot internal key.

Two opposite points share the same x-coordinate. For which set of points does decoding recover the original point exactly after its y-coordinate has been discarded?

## Assumptions and Definitions

Let $p$ be an odd prime. We work in the field $\mathbb{F}_p$ of integers modulo $p$. For each element $a$ of this field, let $v(a)$ denote its canonical integer representative, characterized by $0\leq v(a)<p$.

Let $e(a)$ denote the remainder upon Euclidean division of $v(a)$ by $2$. Thus, $e(a)=0$ when the representative is even and $e(a)=1$ when it is odd.

Let $x$ be a natural number strictly less than $p$. Denote its residue class by $\bar{x}$ modulo $p$ and set

$$c=\bar{x}^3+7.$$

Consider an affine point $P=(\bar{x},y)$ satisfying $y^2=c$. Assume that a valid square root $r$ is supplied, so that $r^2=c$. No parity assumption is imposed on either $y$ or $r$.

The normalization of the y-coordinate is defined by

$$N(r)=\begin{cases}r & e(r)=0\\-r & e(r)=1\end{cases}$$

## Result

Normalization preserves the square and selects a y-coordinate whose canonical representative is even. If two elements $r$ and $y$ satisfy $r^2=y^2$, their normalized values coincide.

$$N(r)=N(y).$$

Under the preceding assumptions, the decoded point $(\bar{x},N(r))$ equals the original point $P$ if and only if $e(y)=0$.

Thus, provided that a valid square root is available, affine decoding is a left inverse of x-only encoding precisely on the set of admissible points whose canonical y-coordinate is even.

## Analytical Proof

**Preservation of the square.** Normalization selects either $r$ or $-r$. These two elements have the same square, so

$$N(r)^2=r^2.$$

**Parity of additive inverses.** If $r\neq 0$, its canonical representative satisfies $1\leq v(r)<p$. The representative of its additive inverse then satisfies

$$v(-r)=p-v(r).$$

Since $p$ is odd, the integers $v(r)$ and $v(-r)$ have opposite parity. Normalization selects the element whose representative is even.

**Zero root.** When $r=0$, the two additive inverses coincide and $N(0)=0$. The resulting representative is even. The preceding formula requires a nonzero root because applying it to zero would yield $p$, which lies outside the canonical interval.

**Uniqueness.** Suppose that $r^2=y^2$. Preservation of the square gives

$$N(r)^2-N(y)^2=0.$$

Factoring the difference of squares yields

$$(N(r)-N(y))(N(r)+N(y))=0.$$

The primality of $p$ ensures that there are no zero divisors. The two normalized values are therefore equal or additive inverses of each other. If they were nonzero additive inverses, their representatives would have opposite parity, contradicting the fact that both are even. If both values are zero, they are equal. Hence $N(r)=N(y)$ in every case.

**Recovery.** If the original point is recovered, then $y=N(r)$ and its representative is even. Conversely, if $v(y)$ is even, the definition gives $N(y)=y$. Uniqueness implies $N(r)=N(y)=y$, establishing recovery.

## Rejected Inputs

The model checks the upper bound on the x-coordinate and verifies the square of the supplied candidate.

For a natural-number input $x$ and a candidate $r$, rejection occurs if and only if $x\geq p$ or $r^2\neq\bar{x}^3+7$.

This condition includes the boundary case $x=p$. It prevents an out-of-range x-coordinate from being accepted merely through reduction modulo $p$.

If $\bar{x}^3+7$ has no square root in the field, every candidate is rejected. However, the failure of a single candidate does not establish that no valid square root exists.

## A Concrete Counterexample on secp256k1

Consider the modulus and generator point $G=(x_G,y_G)$ specified in [BIP 340, Specification](https://bips.dev/340/#specification). The modulus is

$$p=2^{256}-2^{32}-977.$$

Exact arithmetic on the published coordinates verifies that they lie within their canonical bounds and satisfy the following equality in the ring of integers modulo $p$.

$$y_G^2=x_G^3+7.$$

The representative of $y_G$ is even and nonzero. The representative of $-y_G$ is odd. The points $G$ and $-G$ are therefore distinct and share the same x-coordinate.

Their y-coordinates have the same normalized value.

$$N(y_G)=N(-y_G)=y_G.$$

Affine decoding therefore recovers $G$ in both cases. In particular, it fails to recover $-G$ when that is the original point. This example disproves universal recovery. Its arithmetic verification requires no assumption that the specific modulus is prime.

## Formal Theorem in Lean

The formalization distinguishes the normalization function `evenRoot` from the checking function `checkedLift`. The latter takes a natural number representing the x-coordinate and a candidate square root, then returns either an affine pair or a failure.

The theorems `evenRoot_sq`, `neg_even_iff`, and `evenRoot_even` establish, respectively, preservation of the square, opposite parity for the representatives of two nonzero additive inverses, and evenness of the normalized representative.

The theorem `evenRoot_unique` establishes independence of the choice of square root. The theorem `checkedLift_restore` formalizes both directions of the recovery equivalence for an odd prime modulus, a canonical x-coordinate, and two square roots of the same element. The parity of the original y-coordinate appears in the conclusion of this equivalence.

The theorems `evenRoot_zero`, `checkedLift_reject`, and `checkedLift_no_root` address, respectively, the zero root, the exact characterization of rejection, and the failure of every candidate when no square root exists.

The specialization `bip_restore` establishes the recovery criterion for the BIP 340 parameters under the explicit assumption that the modulus is prime. The theorems `bip_generator`, `bip_odd`, and `bip_opposites` separately verify the arithmetic properties required for the concrete counterexample.

All twelve theorems were checked by the Lean 4.8.0 kernel. The recorded axiomatic dependencies are `propext` and `Quot.sound`, with `Classical.choice` additionally required by nine declarations. No additional axiom introduced as a substitute for a proof was reported.

## Scope and Limitations

BIP 340 prescribes computing a candidate square root by modular exponentiation. In the field associated with the secp256k1 modulus, this step takes the form

$$r=c^{(p+1)/4}.$$

The formalization considered here takes a candidate as input. It establishes properties of the square check and the choice of sign. Proving that this exponentiation actually yields a square root for every admissible square remains a separate obligation.

The primality of the specific modulus remains an assumption of the specialized recovery theorem. Its oddness has been proved. The abstract treatment of the zero root does not establish that this case is impossible on secp256k1.

The model is restricted to affine coordinates. It does not cover the point at infinity, the full group law, or conversions between integers and 32-byte strings. The full correctness of `Verify`, complete Taproot validation, and the conformance of any deployed implementation remain outside its scope.

This result is a formalized corollary of the representation convention. It provides no guarantee of unforgeability or of the overall security of Bitcoin. No claim of international scientific priority is made.

## References

1. Pieter Wuille, Jonas Nick, and Tim Ruffing, [BIP 340 — Schnorr Signatures for secp256k1](https://bips.dev/340/), version accessed on 18 December 2026. *Design* section, selection of the even y-coordinate and note on parity, line 79 of the archived copy. *Specification* section, parameters, coordinates, and generator, lines 98–103. Encoding and definition of `lift_x`, lines 109–119. *Verification* section, lines 174–182.

2. Pieter Wuille, Jonas Nick, and Anthony Towns, [BIP 341 — Taproot: SegWit version 1 spending rules](https://bips.dev/341/), version accessed on 18 December 2026. *Specification* section, control block validation and reconstruction of the internal key using `lift_x`, lines 68–69 of the archived copy.

3. Mathlib, [factorization and equality of squares](https://github.com/leanprover-community/mathlib4/blob/b5eba595428809e96f3ed113bc7ba776c5f801ac/Mathlib/Algebra/Ring/Commute.lean#L259-L279), [canonical representative of the additive inverse](https://github.com/leanprover-community/mathlib4/blob/b5eba595428809e96f3ed113bc7ba776c5f801ac/Mathlib/Data/ZMod/Basic.lean#L1086-L1087), [parity of natural-number subtraction](https://github.com/leanprover-community/mathlib4/blob/b5eba595428809e96f3ed113bc7ba776c5f801ac/Mathlib/Algebra/Group/Nat.lean#L86-L129), and [characterization of oddness](https://github.com/leanprover-community/mathlib4/blob/b5eba595428809e96f3ed113bc7ba776c5f801ac/Mathlib/Algebra/Ring/Parity.lean#L253-L270).
