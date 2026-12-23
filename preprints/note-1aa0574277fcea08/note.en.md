# Bitcoin Outpoint Identity and Agreement of Lookups

A Bitcoin outpoint pairs a transaction identifier with an output index. When the identifier consists of 32 bytes in wire order and the index fits in an unsigned 32-bit integer, two outpoints have identical fields if and only if every lookup function returns the same result for their serialized representations. The proof relies on recovering the fields and constructing a function that distinguishes two different representations. It explains why a single lookup is insufficient and why the numerical bound matters. Application of this abstract result to the Taproot signature message remains conditional.

## Background and assumptions

The [BIP 341 specification, “Common signature message” section](https://bips.dev/341/#common-signature-message) specifies a 36-byte `outpoint` field for the current input when the `ANYONECANPAY` flag is set. It consists of a 32-byte transaction identifier and a four-byte little-endian output index.

The definition of [`COutPoint` in Bitcoin Core v28.0, lines 27–52](https://github.com/bitcoin/bitcoin/blob/v28.0/src/primitives/transaction.h#L27-L52) pairs the fields `hash` and `n`. The latter denotes the position of the output in the `vout` vector of the referenced transaction. This position is distinct from the position of the current input in the transaction spending that output.

Let $B$ be the set of finite byte lists. Consider two identifiers $h$ and $g$ in $B$, already expressed in wire order, and two natural-number indices $i$ and $j$.

Both identifiers are 32 bytes long.

$$|h|=|g|=32.$$

The indices satisfy the following two bounds.

$$i<2^{32}.$$

$$j<2^{32}.$$

For every natural number $n$, let $E(n)$ denote the list of its four least significant bytes, ordered from least to most significant. For each integer $k$ from 0 to 3 inclusive, the byte at position $k$ is the remainder modulo 256 of the integer quotient of $n$ by $256^k$.

Define $K(h,i)$ as the list obtained by appending the four bytes of $E(i)$ to the bytes of $h$.

$$|K(h,i)|=32+4=36.$$

This length property holds for every natural-number index, including those outside the domain of exact recovery.

## Analytical statement

A lookup is a total function from $B$ to a set of responses containing a value denoting absence and at least one value denoting presence. In the formal model, the response type is `Option Coin`. A present response contains a bounded amount and a script of the form specified by the model.

Let $D$ denote the set of all such functions. Under the preceding assumptions, the following three propositions are equivalent.

1. The identifiers are equal, $h=g$, and the indices are equal, $i=j$.
2. The representations are equal, $K(h,i)=K(g,j)$.
3. For every lookup $d$ in $D$, the responses are equal, $d(K(h,i))=d(K(g,j))$.

The third proposition compares the responses of the same function to the two arguments, for every possible function. Absence of a result is among the responses compared.

## Analytical proof

Equality of the fields implies equality of the representations by substitution.

Conversely, suppose that the two representations are equal. Taking their first 32 bytes yields $h=g$. Dropping those same bytes yields $E(i)=E(j)$.

For a four-byte list $b$ with positions numbered from zero, the little-endian decoding function is given by

$$L(b)=b_0+256b_1+256^2b_2+256^3b_3.$$

The base-256 expansion ensures that, for every natural number $n<2^{32}$,

$$L(E(n))=n.$$

Indeed, the four least significant digits suffice to represent every natural number strictly less than $256^4=2^{32}$. Applying this identity to the two equal suffixes yields $i=j$. The first two propositions are therefore equivalent.

Now consider two arbitrary lists $x$ and $y$ in $B$. If $x=y$, every lookup function returns the same response for both arguments.

To prove the converse, fix a present response $c$ and let $a$ denote the response indicating absence. These two values are distinct. Define the pointwise lookup associated with $x$ by

$$p_x(z)=\begin{cases}c&z=x\\a&z\neq x\end{cases}$$

When the lists $x$ and $y$ are distinct, this function satisfies $p_x(x)=c$ and $p_x(y)=a$. It belongs to $D$ and thus distinguishes the two lists. Agreement of all lookups therefore implies $x=y$.

This equivalence holds for all byte lists. Applying it to the two outpoint representations establishes the equivalence of the second and third propositions. Together with the field recovery established above, this completes the proof.

## Formal theorems in Lean

The formalization comprises eight theorems in the namespace `EnincaCrypto.KeyPath.OutpointKey`.

`width` establishes the 36-byte length under the sole assumption concerning the length of the identifier.

`fields` proves the equivalence between equality of the representations and equality of the fields under the two length assumptions and the two numerical bounds. The proof uses list projections and the `InputIndex.restore` theorem for recovery from little-endian encoding.

`observations` establishes, for any two lists, the equivalence between their equality and universal agreement of lookups. The formal pointwise function returns `some unitCoin` on the chosen list and `none` elsewhere.

`criterion` composes the preceding two equivalences. Under the length assumptions and numerical bounds, it establishes that agreement of all functions of type `AmountOrigin.Lookup` on the two keys is equivalent to simultaneous equality of the identifiers and indices.

The remaining four theorems, `outputs`, `identifiers`, `exchanged`, and `boundary`, establish the witnesses and boundary cases detailed below.

The dependency audit shows that `exchanged` depends on no axioms. The theorems `width`, `observations`, and `identifiers` use `propext`. The theorems `fields`, `criterion`, `outputs`, and `boundary` use `propext`, `Classical.choice`, and `Quot.sound`.

## Separating witnesses and boundary cases

For a fixed admissible identifier, indices 1 and 256 produce the following suffixes in wire order.

$$E(1)=(1,0,0,0).$$

$$E(256)=(0,1,0,0).$$

The theorem `outputs` establishes that a pointwise lookup distinguishes the two representations. The constant lookup `fixed` returns the same response for both. Agreement of a single lookup therefore does not, in general, suffice to establish identity of the fields.

The theorem `exchanged` verifies that swapping the first two bytes interchanges these two suffixes. After this permutation, little-endian decoding of the first suffix yields 256 and decoding of the second yields 1. This example illustrates the role of byte order in recovering the index.

The theorem `identifiers` considers two distinct 32-byte identifiers paired with the same natural-number index. A pointwise lookup distinguishes their representations. This separation depends entirely on the prefixes and remains valid without an upper bound on the common index.

The theorem `boundary` establishes exact recovery of the largest admissible index.

$$L(E(2^{32}-1))=2^{32}-1.$$

The corresponding value is $4294967295$. Its arithmetic representability is compatible with the use of that same value in Bitcoin Core’s `NULL_INDEX` convention. Representability alone does not determine the validity of an outpoint.

At the first value beyond the admissible range, the four least significant bytes are zero.

$$E(2^{32})=E(0)=(0,0,0,0).$$

Little-endian decoding then yields zero.

$$L(E(2^{32}))=0.$$

Consequently, for every prefix $h$,

$$K(h,2^{32})=K(h,0).$$

All lookups then return the same response for two distinct natural-number indices. This witness demonstrates why exact recovery requires a restriction on the numerical domain. It describes truncation in the model defined over the natural numbers. In Bitcoin Core v28.0, the field `n` is declared with type `uint32_t`.

## Scope of application to the Taproot signature message

Application to BIP 341 requires establishing that the bytes of the current input’s `outpoint` field actually correspond to $K(h,i)$ for the identifier and index of the output under consideration. Under this assumption, when `ANYONECANPAY` is set, the proven criterion applies to the key used for the lookup.

Checking the field length is insufficient to establish this correspondence. The provenance and order of the bytes, together with the fidelity of the lookup to the referenced output, remain to be justified.

When `ANYONECANPAY` is unset, the `input_index` field denotes the position of the current input. The criterion concerning the output index does not transfer directly to this field.

For a restricted family of lookups, the converse requires a separation property. For every pair of distinct keys, at least one member of the family must distinguish them. A concrete view of unspent transaction outputs requires an independent justification of this property.

The result is a corollary of recovery from bounded encoding, the projection properties of lists, and separation by a pointwise function. No particular claim of scientific priority is made.

The proof does not certify the provenance of unspent transaction outputs, cache fidelity, the monetary validity of responses, the conformance of the C++ serializer, or equality of complete signature messages. Signature verification, cryptographic guarantees, and comprehensive validation of consensus rules remain outside its scope.

## References

[BIP 341 — Taproot, “Common signature message” section](https://bips.dev/341/#common-signature-message), passages concerning integer representation, `ANYONECANPAY`, the `outpoint` field, and `input_index`.

[Bitcoin Core v28.0 — `COutPoint`, lines 27–52](https://github.com/bitcoin/bitcoin/blob/v28.0/src/primitives/transaction.h#L27-L52), field definitions, serialization order, comparison, and the null convention.

[BIP 340 — Schnorr Signatures for secp256k1, “Verification” section](https://bips.dev/340/#verification), for the placement of signature verification after message construction.
