# Taproot — Fidelity of the Input Index in the Signature Message

In a Taproot key path spend, the signature message must identify the input being spent. For the four signature hash types without ANYONECANPAY, we prove that the canonical four-byte encoding of the input index allows that index to be recovered exactly from the constructed message, subject to the strict upper bound $2^{32}$. The field starts at offset 170 or 138, depending on the signature hash type. A counterexample shows why checking the field length alone cannot guarantee its fidelity. This result establishes a local serialization property in a formal model of Bitcoin.

## Question and Specification

[BIP 341, Common signature message](https://bips.dev/341/#common-signature-message) defines the `SigMsg` message as a concatenation of ordered fields. In the absence of the `SIGHASH_ANYONECANPAY` flag, the four-byte `input_index` field represents the index of the input in the transaction's input vector. The first input has index zero.

The prescribed numerical convention is little-endian byte order. The least significant byte appears first. The question is whether we can jointly establish recovery of the numerical value, the exact position of the field, and successful construction of the message.

## Assumptions and Domain

Let $i$ be the natural-number index of an existing input. If $N$ denotes the number of inputs, this index satisfies both of the following conditions.

$$
0 \le i < N
$$

$$
i < 2^{32}
$$

The signature hash type $t$ takes one of the four integer values from zero to three. These correspond to `DEFAULT`, `ALL`, `NONE`, and `SINGLE`, respectively. The model considers key path spending with the extension flag set to zero.

The transaction version and lock time each occupy four bytes. The abstract hash function always produces 32 bytes. For `SINGLE`, an output with the same index must exist. If $M$ denotes the number of outputs, this additional condition is $i<M$ when $t=3$.

The annex may be present or absent. No assumptions are made about the fidelity or width of the original index representation before it is replaced by the canonical encoding.

## Analytical Proof of Recovery

Set $q_0=i$. For each integer $k$ from zero to three, Euclidean division of $q_k$ by 256 determines a natural-number quotient $q_{k+1}$ and a natural-number remainder $b_k$.

$$
q_k=256q_{k+1}+b_k
$$

$$
0 \le b_k < 256
$$

Each remainder fits in one byte. The canonical encoding is the ordered sequence of these four bytes.

$$
E(i)=(b_0,b_1,b_2,b_3)
$$

The little-endian decoder assigns the following value to this sequence.

$$
D(E(i))=b_0+256b_1+256^2b_2+256^3b_3
$$

Successively substituting the quotients into the Euclidean division identities gives

$$
i=b_0+256b_1+256^2b_2+256^3b_3+256^4q_4.
$$

Since $i<2^{32}=256^4$, the quotient $q_4$ is zero. It follows that

$$
D(E(i))=i.
$$

The bound is essential. For $i=2^{32}$, all four remainders are zero, and the encoding coincides with that of zero. Beyond the representable range, four bytes therefore no longer suffice to distinguish all natural numbers.

## Boundary Values

The following four equalities check the zero case, the transition from the first byte to the second, and the largest representable value.

$$
E(0)=(0,0,0,0)
$$

$$
E(255)=(255,0,0,0)
$$

$$
E(256)=(0,1,0,0)
$$

$$
E(2^{32}-1)=(255,255,255,255)
$$

These equalities concern the encoder directly. Verifying them requires no construction of a transaction containing several billion inputs.

## Analytical Proof of Field Placement

Offsets in `SigMsg` are zero-based. The index field is preceded by the signature hash type, the version, the lock time, four input-related hashes, and the `spend_type` field. Their combined width in bytes is

$$
1+4+4+32+32+32+32+1=138.
$$

For `DEFAULT` and `ALL`, the hash of all outputs adds 32 bytes before `spend_type`. The prefix length then reaches $138+32=170$ bytes. Over the domain of the four types considered, the starting offset of the field is therefore given by

$$
p(t)=\begin{cases}
170 & t<2 \\
138 & t\ge 2
\end{cases}
$$

The presence of the annex changes the value of `spend_type`, whose width remains one byte. The optional annex hash and the hash of the corresponding output for `SINGLE` appear after the index. They therefore leave the position of the field unchanged.

The epoch byte used to compute the signature hash lies outside `SigMsg`, in accordance with [BIP 341, Taproot key path spending signature validation](https://bips.dev/341/#taproot-key-path-spending-signature-validation). It is excluded from the preceding offset calculations.

## Construction and Extraction

Let $C$ be an admissible context and $C'$ the context obtained by replacing only its serialized index field with $E(i)$. The encoding occupies exactly four bytes. The remaining width constraints continue to hold because the other fields are unchanged. For `SINGLE`, the assumption concerning the corresponding output ensures that the constructor's final requirement is satisfied.

Construction therefore succeeds for each of the four types considered. The resulting message $B$ consists, in order, of a prefix of $p(t)$ bytes, the four bytes of $E(i)$, and a suffix.

Define $X(B,p)$ as the sequence obtained by dropping the first $p$ bytes of $B$ and retaining the next four. The decomposition of the message implies

$$
X(B,p(t))=E(i).
$$

The arithmetic recovery result established above then gives

$$
D(X(B,p(t)))=i.
$$

The existence of the message is part of the result. The proof establishes that the constructor succeeds before using the decomposition of the resulting message.

## Formal Theorem in Lean

The formalization distinguishes eight theorems. The declarations `byte` and `width` establish conversion modulo 256 and the constant length of the encoding, respectively. `restore` proves recovery under the strict upper bound. `boundaries` verifies the four boundary values.

The declaration `field_slice` establishes extraction of the supplied field for any continuation of the message, subject to the width constraints. The declaration `constructed` proves the existence of a successfully constructed message and the exact extraction of this field.

The theorem `canonical_message` combines the preceding results. For every context satisfying the stated assumptions, replacing only the `indexLE` field with the canonical encoding guarantees the existence of a message whose four bytes extracted at the prescribed offset are exactly those of the encoding. Decoding these bytes succeeds and recovers the natural-number index of the input.

Finally, `independent` formalizes the counterexample presented below.

All eight declarations were checked by the Lean 4.8.0 kernel. The theorems `byte` and `width` depend on no axioms. `boundaries` uses `propext`, while `field_slice` uses `propext` and `Quot.sound`. The remaining four theorems depend on `propext`, `Classical.choice`, and `Quot.sound`. No additional axioms were introduced.

## Counterexample to Automatic Fidelity

Consider two contexts, each containing a single input with index zero, no outputs, and no annex. They differ only in the four bytes supplied for the index.

$$
u=(0,0,0,0)
$$

$$
v=(1,0,0,0)
$$

For the `NONE` type, both constructions succeed. The fields extracted at offset 138 are $u$ and $v$, respectively. Their decoded values satisfy

$$
D(u)=0.
$$

$$
D(v)=1.
$$

The messages are distinct despite the equality of the natural-number indices. The second field even specifies an index outside the input vector. This example demonstrates the need to establish the connection between the index and its byte representation. It illustrates what the abstract context permits and describes no Bitcoin transaction whose validity has been established.

## Scope and Limitations

The result establishes the fidelity of the index field in the Taproot signature message when its representation is produced by the canonical encoder. It covers both the presence and absence of the annex and all four signature hash types without `ANYONECANPAY`.

The serialization of the other fields, the `CompactSize` contract, witness selection, and concrete cryptographic primitives remain to be justified. Types containing `ANYONECANPAY` follow a different message layout and remain outside the proven domain.

The proof provides no unforgeability bound, no long-term security guarantee, and no certification of an implementation or of Bitcoin consensus. The complete connection between a concrete transaction and the verification of its signature remains to be established in this formalization.

## References

- Pieter Wuille, Jonas Nick, and Anthony Towns, [BIP 341 — Taproot, Common signature message](https://bips.dev/341/#common-signature-message), definition of `SigMsg`, field order, `SINGLE` constraints, and encoding of `input_index`. Document version checked on 18 December 2026, lines 94–126.

- Pieter Wuille, Jonas Nick, and Anthony Towns, [BIP 341 — Taproot key path spending signature validation](https://bips.dev/341/#taproot-key-path-spending-signature-validation), construction of the message supplied to the signature hash function, lines 139–144 of the same document version.

- [Lean 4.8.0, unsigned integers](https://github.com/leanprover/lean4/blob/v4.8.0/src/Init/Data/UInt/Basic.lean#L12-L15), conversion to bytes.

- [Lean 4.8.0, Euclidean division of natural numbers](https://github.com/leanprover/lean4/blob/v4.8.0/src/Init/Data/Nat/Div.lean#L119-L189), properties of the remainder and quotient.
