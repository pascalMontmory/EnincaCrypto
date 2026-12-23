# Exact Length of the Taproot Key-Path Signature Message

Bitcoin Improvement Proposal 341 specifies a maximum length of 206 bytes for the Taproot signature message. We prove in Lean an exact length formula for an abstract message constructor covering all seven permitted signature hash types, with or without an annex. We characterize the configurations that attain the maximum and establish that all fourteen configurations are realizable in the model. Two examples clarify the roles of the field width assumptions and the corresponding output in SINGLE mode. The result concerns the message length before hashing and excludes the epoch byte.

## Scope and Assumptions

The Common signature message section of [BIP 341](https://bips.dev/341/#common-signature-message) describes the construction of `SigMsg`. We consider a Taproot key-path spend with the extension flag set to zero. The message under consideration comprises the fields prescribed for this branch, including, where applicable, the hash of the output corresponding to the current input.

The signature hash type $t$ takes one of the seven permitted hexadecimal values, namely `00`, `01`, `02`, `03`, `81`, `82`, or `83`.

We assume that message construction succeeds. In particular, the SINGLE modes, with codes `03` and `83`, require an output whose index matches that of the current input. Each invocation of the abstract hash function produces exactly 32 bytes.

The transaction version and lock time each occupy 4 bytes. When the ANYONECANPAY option, abbreviated ACP, is disabled, the serialized index of the current input occupies 4 bytes. With ACP enabled, the outpoint, amount, serialized locking script, and sequence number occupy 36, 8, 35, and 4 bytes, respectively.

## Length Formula

We introduce three indicators $A$, $N$, and $X$, each taking the value zero or one. The indicator $A$ equals one when ACP is enabled. The indicator $N$ equals one when the signature hash mode is NONE. The indicator $X$ equals one when an annex is present. Each indicator is zero otherwise.

The length $L$ of the complete message, expressed in bytes, satisfies

$$
L=174-49A-32N+32X.
$$

Its maximum value is 206 bytes. This maximum is attained if and only if all three conditions $X=1$, $A=0$, and $N=0$ hold.

The only types that attain this bound are therefore `00`, `01`, and `03`, each with an annex present.

## Analytical Proof

The signature hash type, transaction version, lock time, and spend type byte contribute a fixed total of 10 bytes.

$$
1+4+4+1=10.
$$

Without ACP, the message contains four hashes of input-related data and the index of the current input. Their total contribution is 132 bytes.

$$
4\times 32+4=132.
$$

With ACP enabled, the constructor directly incorporates the four serialized fields of the current input. They contribute 83 bytes.

$$
36+8+35+4=83.
$$

Enabling this option therefore reduces the length by $132-83=49$ bytes.

The DEFAULT and ALL modes incorporate a hash of all outputs. The SINGLE mode incorporates the hash of the corresponding output alone at the end of the message. In all three modes, the outputs contribute 32 bytes. The NONE mode omits this contribution.

Finally, the presence of an annex adds its 32-byte hash, regardless of the length of its contents. Summing the contributions gives

$$
L=10+(132-49A)+32(1-N)+32X.
$$

Expanding this expression yields the stated formula. To characterize the maximum, we compute the difference between 206 bytes and the message length.

$$
206-L=49A+32N+32(1-X).
$$

All three terms on the right-hand side are nonnegative. Their sum vanishes exactly when $A=N=0$ and $X=1$. This identity establishes both the bound and the condition for equality.

## The Fourteen Configurations

For each group of types, the two lengths given below correspond to the absence and presence of an annex, respectively.

Types `00`, `01`, and `03` yield 174 and 206 bytes.

Type `02` yields 142 and 174 bytes.

Types `81` and `83` yield 125 and 157 bytes.

Type `82` yields 93 and 125 bytes.

These values cover all seven permitted types in both possible annex states. The minimum length is 93 bytes. It occurs in NONE mode with ACP enabled and no annex.

## Formal Theorems in Lean

The formalization distinguishes the constructor `buildSigMsg` from a description of the fields indexed directly by the seven permitted types. The theorem `build_exact` characterizes successful construction in terms of this description, which includes the requirement that the corresponding output exist in SINGLE mode. The theorem `payload_exact` identifies the portion of the message preceding the optional addition of this output’s hash.

In the `EnincaCrypto.KeyPath.SigMsgLength` namespace, the predicate `Widths` collects the width constraints specific to each branch. The width of hash outputs is specified in the constructor’s context.

The theorem `length_exact` establishes that, for every context $c$, every type $t$, and every byte list $b$, if `Widths c t` holds and `buildSigMsg c t` returns `some b`, then the length of $b$ is exactly the value given by the formula. The proof uses `build_exact`, distinguishes the seven admissible types, and considers both annex states.

The theorem `maximum` derives the 206-byte bound and the equivalence characterizing the cases of equality from this identity.

The theorem `realized` constructs a witness context for every permitted type and every optional value of the contents following the annex marker. In particular, it covers an annex that is present with empty contents following the marker. These witnesses satisfy the width constraints and allow the constructor to produce a message of the stated length.

The theorems `oversized` and `single` establish the two specific examples examined below.

## Two Examples Delineating the Scope of the Result

### Width of the Version Field

For type `00` with an annex, we retain all other fields of the witness context and vary the width $v$ of the version field. Counting the bytes gives

$$
L=202+v.
$$

Version field widths of 3, 4, and 5 bytes thus produce messages of 205, 206, and 207 bytes, respectively. The theorem `oversized` formalizes the third case. Construction succeeds even though the version field exceeds its prescribed width.

This example establishes that successful execution of the abstract constructor alone is insufficient to guarantee the bound. The version field width constraint plays an essential role in this guarantee. The 207-byte witness lies outside the serialization domain prescribed by BIP 341. It does not independently establish the necessity of each of the other width constraints.

### The Corresponding Output in SINGLE Mode

For type `03` without an annex, the fields preceding the hash of the corresponding output occupy 142 bytes. The complete message occupies 174 bytes.

$$
142+32=174.
$$

The theorem `single` establishes both lengths for the witness context and proves that the resulting message differs from the byte list representing the fields preceding the final addition. For type `83` without an annex, the same calculation gives $93+32=125$ bytes. This second value follows from the general formula.

The SINGLE and ALL modes each allocate 32 bytes to the output hash. Their output selection rules and the position of the hash differ. ALL selects every output and places their hash before the spend type byte. SINGLE selects the output corresponding to the current input and places its hash at the end of the message.

When the transaction has exactly one output and that output corresponds to the current input, both rules select the same bytes for hashing. The difference in the position of the hash within the message remains.

## Limitations and Correspondence with Bitcoin

The length formula and the upper bound already appear in BIP 341. The contribution of the formalization is to prove them for the constructor under consideration, characterize the cases of equality, and provide witnesses for the branches and limitations of the model.

The serialized fields are supplied to the constructor as byte lists. The proof assumes their conditional widths. In particular, it remains to derive the 35-byte width of the serialized locking script associated with the current input when ACP is enabled from the concrete serialization of the Taproot input.

The model requires hash outputs to be 32 bytes long. It does not verify the SHA-256 computation, the contents of the fields, or the general correctness of their encoding. The realizability witnesses are abstract contexts and do not constitute validated Bitcoin transactions.

The proof ends at the `SigMsg` message. The epoch byte, tagged hashing, Schnorr signature verification, and the remaining consensus rules require separate justifications. No general conclusion about cryptographic security or bibliographic priority follows from this result.

## References

[BIP 341 — Taproot, Common signature message](https://bips.dev/341/#common-signature-message). Lines 93–95 of the version examined specify the admissible types and the condition governing SINGLE. Lines 99–126 describe the fields and their order. Line 128 gives the length formula and the 206-byte bound.

[BIP 341 — Taproot, Taproot key path spending signature validation](https://bips.dev/341/#taproot-key-path-spending-signature-validation). Lines 142 and 143 of the version examined describe the construction of the message supplied to the tagged hash function, including the addition of the epoch byte.

[BIP 340 — Schnorr Signatures for secp256k1, Verification](https://bips.dev/340/#verification). This section defines signature verification, which lies outside the scope of the length theorem.
