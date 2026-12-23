# Taproot and ANYONECANPAY — When Do Identical Messages Imply Identical Data?

In a Taproot key path spend, ANYONECANPAY includes the amount and script of the spent output in the signature message. For a fixed context, two providers that successfully produce the same message must have supplied identical data for the input in question. An exception arises when the comparison includes failures to construct the message. Under SINGLE, the absence of an output at the same index as the input causes both constructions to fail, even when the providers supply different amounts. This note characterizes that exception precisely in a functional model formalized in Lean.

## Framework and Assumptions

The [BIP 341, Common signature message](https://bips.dev/341/#common-signature-message) specification defines the construction of the common signature message `SigMsg`. Under ANYONECANPAY, the message includes an eight-byte amount and a thirty-five-byte serialized script. Under SINGLE, the transaction must have an output at the same index as the input under consideration.

Fix a transaction context $c$, a valid input index $i$, an output count $n$, and the outpoint $p$ identifying the output spent by this input. Indices start at zero. The context satisfies the `Frame` condition, which requires the version, lock time, outpoint, and sequence number to occupy four, four, thirty-six, and four bytes, respectively.

The signature hash type $t$ belongs to the following set.

$$
t\in\{129,130,131\}.
$$

These three values correspond to ANYONECANPAY combined with ALL, NONE, and SINGLE, respectively.

Each provider $f$ maps an outpoint to an optional response. A present response contains a natural-number amount $a$ and a Taproot script constructed from a thirty-two-byte program. The amount satisfies the following bound.

$$
0\leq a<256^8.
$$

Let $M(f)$ denote the optional result of constructing the message for the fixed context and signature hash type. A successful construction yields a byte sequence. Failure is represented by the absence of a result. Rejecting a construction when data are missing is a convention of the local model.

## Analytical Result

For any providers $d$ and $e$ in the model, the following equivalence characterizes equality of the optional results.

$$
M(d)=M(e)\iff d(p)=e(p)\lor(t=131\land n\leq i).
$$

When the exceptional condition is false, equality of the results is equivalent to agreement between the providers on the current outpoint. Their responses to other outpoints may differ.

## Analytical Proof

First suppose that both constructions succeed and produce the same byte sequence $b$. Each provider must have supplied a present response. The field lengths prescribed by the context allow the amount and serialized script to be recovered from $b$ at the same positions in both constructions.

Recovering the amount establishes equality of the two amounts. For the scripts, let $q$ and $s$ denote the Taproot programs and let $F$ denote the function that constructs their serialized field in the message. Equality of the extracted fields gives

$$
F(q)=F(s).
$$

Uniqueness of decoding for thirty-two-byte programs implies $q=s$. The raw scripts are therefore equal. The two present responses contain identical data, establishing $d(p)=e(p)$.

Now suppose that both constructions fail. If both providers return no response, their responses agree. If at least one response is present, failure of the corresponding construction requires both $t=131$ and $n\leq i$. These two cases establish the forward implication.

Conversely, if $d(p)=e(p)$, the deterministic construction uses the same response in the same context and produces the same optional result. Finally, if $t=131$ and $n\leq i$, a successful construction would require $i<n$, which is impossible. Both constructions therefore fail regardless of the responses supplied. This proves the equivalence.

## Counterexample to the Unqualified Converse

Consider a context satisfying the four length constraints, with an input at index $i=0$ and no outputs, so that $n=0$. Fix $t=131$. Both providers supply a present response, with the same Taproot script and respective amounts of $1$ and $2$.

The responses are distinct because their amounts differ. There is no output at index zero. Both constructions therefore fail and yield the same optional result.

$$
M(d)=M(e).
$$

This example establishes that the presence of both responses is insufficient to eliminate the SINGLE exception. The example is a context in the abstract model. No claim is made that it constitutes a valid Bitcoin transaction under all applicable rules.

## Formal Theorems

The Lean formalization establishes three complementary results.

The theorem `recover_coin` proves equality of the data in two present responses when the corresponding constructions succeed and produce the same byte sequence. Its proof combines recovery of the amount with uniqueness of the Taproot program.

The theorem `agreement_iff` establishes both directions of the characterization for all providers in the model under the `Frame` and `ACP` assumptions. Its proof distinguishes between present and absent results of the optional construction.

The theorem `masked_responses` explicitly constructs the context with no outputs, the two present responses with distinct amounts, and the failure of both constructions.

The axiom audit of these three declarations identifies `propext`, `Quot.sound`, and `Classical.choice`. The theorems concern the definitions and assumptions of the formalized model.

## Finite Checks

A supplementary check examines five signature hash types ranging from $128$ to $132$, two input indices, four output counts ranging from zero to three, and sixteen ordered pairs of responses. The four possible responses are an absent response, a response with an amount of one, a variant with an amount of two, and a variant with a different Taproot program and an unchanged amount.

The $640$ comparisons yield $388$ equalities and $252$ inequalities. For type $131$ and index $1$, the numbers of equalities among sixteen pairs are $16$, $16$, $4$, and $4$, respectively, as the output count increases from zero to three. The first two cases correspond precisely to the absence of an output at the required index.

Types $128$ and $132$ are rejected by the model and lie outside the domain of the theorem. These computations illustrate the boundaries of the statement. The formal proof establishes the general result.

## Scope and Limitations

The equivalence concerns the bytes of the common signature message before final hashing. It supports no conclusion about digest equality, signature validity, unforgeability, or overall compliance with consensus rules.

The agreement established here is pointwise. It guarantees neither that the providers are identical on their entire domain, nor that their responses faithfully represent all outputs actually available, nor that a software cache behaves correctly.

The eight-byte bound permits amounts exceeding Bitcoin’s admissible monetary range. Establishing correspondence with `CAmount` and `MoneyRange` would require additional restrictions and a separate proof.

Establishing correspondence with Bitcoin Core also requires specifying the relationship between the outpoint, the input index, the data available in the cache, and the behavior adopted when those data are missing.

The result clarifies the conditions for reconstructing the message for a Taproot key path spend. Full signature verification remains outside its scope. No claim of priority in the literature is made.

## References

- [BIP 341, Common signature message](https://bips.dev/341/#common-signature-message), definition of admissible types, rejection of SINGLE when the corresponding output is missing, fields specific to ANYONECANPAY, and commitment to the corresponding output.

- [BIP 341, Taproot key path spending signature validation](https://bips.dev/341/#taproot-key-path-spending-signature-validation), relationship between message construction and key path validation.

- [BIP 340, Verification](https://bips.dev/340/#verification), Schnorr verification procedure, whose guarantees lie outside the scope of this result.

- [Bitcoin Core 28.0, SignatureHashSchnorr](https://github.com/bitcoin/bitcoin/blob/v28.0/src/script/interpreter.cpp#L1478), reference implementation for studying correspondence with message construction.
