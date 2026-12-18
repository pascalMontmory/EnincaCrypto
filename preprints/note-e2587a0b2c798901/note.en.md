# Separation of Tagged Hash Inputs in Bitcoin

Tagged hashing in Bitcoin prepends two copies of a tag digest to the message. This construction allows an exact characterization of the tag–message pairs that produce the same byte sequence before the final hash operation.

## Construction and Assumptions

Let $B$ be the set of integers from $0$ to $255$ inclusive, representing bytes. Let $B^*$ denote the set of finite byte sequences and $e$ the empty sequence. Let $T$ be an arbitrary set of tags.

Consider a function $D$ that maps each tag to a sequence of 32 bytes. Thus, for every tag $t$ in $T$, we assume that

$$
|D(t)|=32.
$$

The symbol $+$ between two sequences denotes their concatenation in the indicated order. For every tag $t$ and every message $m$ in $B^*$, we define the input to the final hash operation by

$$
E(t,m)=D(t)+D(t)+m.
$$

No injectivity assumption on $D$ is required. Messages may have different lengths and may be empty.

## Characterization of Input Equality

**Proposition.** For all tags $t$ and $u$ and all messages $m$ and $n$, the following equivalence holds.

$$
E(t,m)=E(u,n)\iff D(t)=D(u)\land m=n.
$$

In particular, whenever the two tag digests differ, the inputs to the final hash operation differ for every choice of messages.

### Analytical Proof

Suppose that $E(t,m)=E(u,n)$. Each duplicated prefix is 64 bytes long. Equality of the two sequences implies equality of their first 64 bytes.

$$
D(t)+D(t)=D(u)+D(u).
$$

The remaining sequences are also equal.

$$
m=n.
$$

The first 32 bytes of the first prefix constitute precisely $D(t)$. Those of the second prefix constitute precisely $D(u)$. Equality of the prefixes therefore implies

$$
D(t)=D(u).
$$

Conversely, suppose that $D(t)=D(u)$ and $m=n$. Substituting these equalities into the definition of $E$ yields

$$
E(t,m)=E(u,n).
$$

This establishes both implications.

## Exact Injectivity Criterion

**Corollary.** On the full Cartesian product $T\times B^*$, the function $E$ is injective if and only if $D$ is injective.

### Analytical Proof

Suppose that $D$ is injective. If two inputs are equal, the proposition gives $D(t)=D(u)$ and $m=n$. Injectivity of $D$ implies $t=u$. The two pairs are therefore equal.

Conversely, suppose that $E$ is injective and consider two tags such that $D(t)=D(u)$. Pairing each tag with the empty message gives

$$
E(t,e)=E(u,e).
$$

Injectivity of $E$ then implies

$$
(t,e)=(u,e).
$$

Equality of the first components gives $t=u$, establishing the injectivity of $D$.

If the set of tags is empty, both injectivity properties hold because their respective domains are empty.

## Two Counterexamples Delimiting the Scope of the Result

### Distinct Tags May Have the Same Digest

Consider a set consisting of two distinct tags $a$ and $b$. Choose $D$ to be the constant function whose value is a sequence of 32 zero bytes.

The length condition is satisfied. Nevertheless, choosing two empty messages gives

$$
E(a,e)=E(b,e).
$$

Both inputs consist of 64 zero bytes. Distinct tags alone therefore do not guarantee distinct inputs. This example concerns an abstract function and does not constitute an observed SHA-256 collision.

### Variable Digest Lengths May Make Decomposition Ambiguous

Consider again two distinct tags $a$ and $b$. Drop the uniform length assumption. Let the digest of $a$ consist of a single zero byte and the digest of $b$ consist of two zero bytes.

$$
D(a)=[0].
$$

$$
D(b)=[0,0].
$$

The function $D$ is injective on this set because its two values have different lengths.

Choose $m=[0,0]$ as the first message and $n=e$ as the second. Duplicating the digests and then appending the messages gives

$$
E(a,m)=[0,0,0,0].
$$

$$
E(b,n)=[0,0,0,0].
$$

The digests differ and the messages differ, yet the inputs are identical. Injectivity of $D$ therefore no longer suffices to guarantee injectivity of $E$ when digest lengths may vary freely.

This counterexample refutes a generalization to all injective functions with variable-length outputs. It does not establish that uniform length is necessary for every particular family of digests.

## Formal Theorems in Lean

The Lean 4.8.0 formalization represents messages as finite lists of bytes of type `List UInt8`. The function `taggedInput` takes a tag–message pair as its argument.

The theorem `tagged_input_eq_iff` establishes the characterization of input equality under the assumption that every digest is exactly 32 bytes long. Its proof applies the lemma `List.append_inj` twice, first at the 64-byte boundary and then at the 32-byte boundary.

The theorem `tagged_input_injective_iff` establishes, under the same uniform length assumption of 32 bytes, the equivalence between injectivity of the encoding on the full Cartesian product and injectivity of the function mapping tags to their digests.

The theorems `tagged_constant_empty` and `tagged_variable_width` formalize the counterexample with a constant 32-byte digest and the counterexample with digests of different lengths, respectively. In both cases, the two tags are represented by the two values of the Boolean type.

The Lean kernel has checked all four declarations. The two equivalences depend solely on the axiom of propositional extensionality, `propext`. Both counterexamples are established without axiomatic dependencies.

The result is a corollary of the lemma on decomposing equalities between concatenated lists, specialized to the construction studied here.

## Correspondence with the Bitcoin Specifications

### Tagged Hashing in BIP 340

In the sections “Tagged Hashes” and “Specification”, [BIP 340](https://bips.dev/340/) defines the digest of a tag by applying SHA-256 to its UTF-8 encoding.

Writing $U$ for UTF-8 encoding and $S$ for the SHA-256 function, we can express this construction as

$$
D(t)=S(U(t)).
$$

Tagged hashing then applies SHA-256 to the byte sequence studied in this note.

$$
H_t(m)=S(E(t,m)).
$$

The default signing procedure in BIP 340 uses the three tags `BIP0340/aux`, `BIP0340/nonce` and `BIP0340/challenge`. They are used respectively to process auxiliary randomness, generate the nonce and compute the challenge.

Individual verification and batch verification both use the tag `BIP0340/challenge` to recompute the challenge associated with each signature. The specification’s serialization rules determine the messages supplied to the various hash operations.

Establishing input separation for these specific tag names still requires verifying that their digests are pairwise distinct and that the byte sequences under consideration conform to the prescribed serializations.

### Signature Message in BIP 341

In the sections “Common signature message” and “Taproot key path spending signature validation”, [BIP 341](https://bips.dev/341/) uses the tag `TapSighash` for key path signature validation.

Let $M(h,0)$ denote the byte sequence produced by `SigMsg` for hash type $h$ with `ext_flag` set to zero, holding all other data required for its construction fixed. The message supplied to the tagged hash begins with the epoch byte `0x00`.

$$
m=[0]+M(h,0).
$$

For a 64-byte signature, the implicit hash type is `SIGHASH_DEFAULT`, whose value is `0x00`. For a 65-byte signature, the last byte explicitly specifies the hash type and must differ from `0x00`. Verification then operates on the first 64 bytes of the signature. Any other length results in failure.

The epoch byte remains `0x00` in both branches. It is distinct from the parameter that determines the hash type.

The construction of `SigMsg` remains subject to the conditions specified in BIP 341, particularly those governing the hash type, the possible presence of an annex and the transaction data to be serialized.

## Scope and Limitations

The injectivity criterion has been proved on the full Cartesian product of tags and messages. If the admissible messages depend on the tag, the necessity proof using the empty message may lose its premise. An application to a restricted domain therefore requires additional justification.

When two digests are equal, the corresponding inputs coincide exactly when the messages are equal. When the digests are distinct, the inputs are distinct for all messages.

The correspondence with BIPs 340 and 341 is documentary. Pairwise distinctness of the SHA-256 digests of the selected tag names, fidelity to the prescribed serializations and conformance of a transaction validation implementation remain to be established.

The result concerns exclusively the byte sequences supplied to the final hash operation. Two different inputs may in principle produce the same output. The proof therefore provides no guarantee of distinct outputs, collision resistance, independence of ideal oracles or signature unforgeability.

## References

1. Pieter Wuille, Jonas Nick and Tim Ruffing, [BIP 340 — Schnorr Signatures for secp256k1](https://bips.dev/340/), sections “Tagged Hashes”, “Specification”, “Default Signing”, “Verification” and “Batch Verification”. Version accessed on 18 December 2026.

2. Pieter Wuille, Jonas Nick and Anthony Towns, [BIP 341 — Taproot: SegWit version 1 spending rules](https://bips.dev/341/), sections “Common signature message” and “Taproot key path spending signature validation”. Version accessed on 18 December 2026.

3. Lean 4.8.0, [lemma `List.append_inj`, lines 77–81](https://github.com/leanprover/lean4/blob/v4.8.0/src/Init/Data/List/Lemmas.lean#L77-L81). This lemma decomposes an equality between concatenated lists when the two initial lists have equal lengths.
