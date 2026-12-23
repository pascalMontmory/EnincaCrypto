# Reading the Public Key Before Lifting in BIP 340

Schnorr signature verification under BIP 340 begins by converting a 32-byte public key into a natural number and then attempting to lift that number to a point on the curve. Under what conditions can the reference conversion be replaced without changing the outcome of this step? An exact characterization follows from considering all partial operations that reject values greater than or equal to the field modulus. The reader must reproduce values below the modulus exactly and keep all other values at or above that threshold. An operation that always rejects its inputs illustrates why agreement after a single arbitrary operation is insufficient.

## Setting and Assumptions

The [BIP 340 specification](https://bips.dev/340/) defines integer decoding in big-endian order, with the most significant byte first. It sets the field modulus of secp256k1 to

$$p=2^{256}-2^{32}-977.$$

Let $X$ be the set of 32-byte words. For $x=(x_0,\ldots,x_{31})$ in $X$, the reference conversion is

$$D(x)=\sum_{i=0}^{31}x_i256^{31-i}.$$

Each byte satisfies $0\leq x_i<256$. It follows that $D(x)<256^{32}$. We also consider a total reader $d$ from byte lists to $\mathbb{N}$, with no bound imposed on its outputs. The comparison is restricted to inputs of length 32.

For any type $A$, a partial observation $L$ maps each natural number to either a value of $A$ or a rejection, represented by $\mathrm{some}(a)$ and $\mathrm{none}$, respectively. The only condition imposed on this observation is

$$\forall u\in\mathbb{N},\quad u\geq p\Rightarrow L(u)=\mathrm{none}.$$

An observation may therefore also fail below the threshold. We always apply the same function $L$ to both readings.

## Characterization of the Reader Contract

Define the natural-number witness that preserves the decoded value whenever it lies within the permitted range.

$$T_p(u)=\begin{cases}\mathrm{some}(u)&u<p\\\mathrm{none}&u\geq p\end{cases}$$

The reader contract requires the following equality to hold for every word under consideration.

$$\forall x\in X,\quad T_p(d(x))=T_p(D(x)).$$

**Proposition.** This contract is equivalent to the preservation of every partial observation satisfying the rejection condition. In other words, for every type $A$ and every admissible observation $L$ taking values in $\mathrm{Option}(A)$, we have

$$\forall x\in X,\quad L(d(x))=L(D(x)).$$

The equality concerns the complete outcome of the observation, including the value returned upon success.

## Analytical Proof

Assume that the contract holds and fix a 32-byte word $x$. If $D(x)<p$, the reference witness returns $\mathrm{some}(D(x))$. The equality required by the contract then implies $d(x)=D(x)$. Applying the same function $L$ immediately yields the desired equality.

If $D(x)\geq p$, the reference witness returns $\mathrm{none}$. The contract therefore implies $d(x)\geq p$. The rejection condition on $L$ gives

$$L(d(x))=\mathrm{none}=L(D(x)).$$

These two cases exhaust the possible values of $D(x)$ and establish the forward implication.

Conversely, suppose that all admissible observations are preserved. Take $A=\mathbb{N}$ and $L=T_p$. This choice satisfies the rejection condition. The resulting equality is precisely the one required by the contract, establishing the converse.

The natural-number witness therefore suffices to characterize the contract. The other observations need neither be injective nor always succeed below the threshold.

## Why a Single Arbitrary Observation Is Insufficient

Consider a reader that reproduces values below the modulus and replaces all other values with zero.

$$R(x)=\begin{cases}D(x)&D(x)<p\\0&D(x)\geq p\end{cases}$$

For every natural number $u<256^{32}$, let $E(u)$ denote its 32-byte big-endian encoding. Let $n$ denote the order of the secp256k1 group, as defined in the [BIP 340 specification](https://bips.dev/340/). The constants in that specification satisfy $n<p$.

The round-trip property under consideration applies to natural numbers $u$ satisfying $u<p$ or $u<n$. For each such natural number, we have $D(E(u))=u$ and $u<p$. The definition of $R$ therefore gives

$$R(E(u))=u.$$

Now consider the constant observation $L_0(u)=\mathrm{none}$ taking values in $\mathrm{Option}(\mathbb{N})$. It satisfies the rejection condition and yields the same outcome after either reading for every 32-byte word.

$$\forall x\in X,\quad L_0(R(x))=L_0(D(x)).$$

However, since $0<p<256^{32}$, the word $E(p)$ exists and its reference decoding yields $p$. The modified reader returns zero on this word. The natural-number observations therefore differ at the threshold.

$$T_p(R(E(p)))=\mathrm{some}(0).$$

$$T_p(D(E(p)))=\mathrm{none}.$$

Agreement after a single arbitrary observation, even when combined with the round-trip property on permitted values, is therefore insufficient to establish the contract.

## Boundary Checks

The natural numbers $p-1$ and $p$ both have encodings of length exactly 32. Their first 24 bytes are all `FF`. Their final eight bytes are `FFFFFFFEFFFFFC2E` and `FFFFFFFEFFFFFC2F`, respectively, in hexadecimal notation.

The round-trip property of the reference reader and the definition of the witness give

$$T_p(D(E(p-1)))=\mathrm{some}(p-1).$$

$$T_p(D(E(p)))=\mathrm{none}.$$

The success of the witness at $p-1$ establishes that this value lies within the permitted range. Whether a point on the curve has this x-coordinate is a separate question.

## Formal Theorems

The Lean formalization establishes three distinct results.

The first proves the universal equivalence for a total reader from byte lists to natural numbers and for every result type in the first type universe. It uses the pointwise characterization of the contract and then selects the natural-number witness to prove the converse.

The second simultaneously establishes the rejection condition for the constant observation, its agreement on all inputs of length 32, the round-trip property of the modified reader on natural numbers in the prescribed domain, and the violation of the contract by that reader.

The third certifies the lengths of both boundary encodings and the outcomes of the natural-number witness after reference decoding. The hexadecimal representations given above provide an additional documentary check.

## Conditional Application to Schnorr Verification

In the [Verification section of BIP 340](https://bips.dev/340/#verification), the first verification step applies `lift_x` to the result of `int(pk)`. The procedure fails if the lift fails. The preceding characterization applies to this composition whenever the reader under consideration satisfies the contract and the common lifting function satisfies the rejection condition for the same modulus $p$.

The specification defines `lift_x` on unsigned 256-bit integers. The abstract reader may produce natural numbers exceeding this bit width. Requiring rejection of every natural number greater than or equal to $p$ therefore explicitly extends the condition in the specification to the broader domain of the model.

A law guaranteeing the recovery of certain points from their x-coordinates does not by itself establish this rejection property. Applying the theorem to a concrete model still requires identifying its modulus, establishing its reader contract, and justifying the behavior of its lifting function over the entire required domain.

## Scope and Limitations

The result is a corollary of the pointwise characterization of decoding with a threshold check. It concerns the composition of deterministic functions on public bytes. The correctness of the concrete lifting function, the other conversions, the challenge computation, and complete signature verification remain open.

The result certifies no Bitcoin or Taproot implementation and establishes no unforgeability property. Whether this characterization has appeared previously in the specialized literature remains undetermined.

## References

- [BIP 340, Schnorr Signatures for secp256k1](https://bips.dev/340/), Specification section, definitions of the modulus $p$ and the group order $n$, integer encoding conventions, and definition of `lift_x`. Source snapshot dated 18 December 2026, lines 98–99 and 109–118.

- [BIP 340, Verification](https://bips.dev/340/#verification), input definitions and first step of `Verify`. Same source snapshot, lines 177–182.
