# Taproot and ANYONECANPAY — Exact Conditions for Constructing the Signature Message

In a Taproot key path spend, ANYONECANPAY requires knowledge of the amount and script of the spent output. SINGLE additionally requires a transaction output at the same index as the input being verified. We characterize exactly when a message builder succeeds when querying a provider that may return no data. The proof distinguishes two mutually exclusive causes of failure and shows that only the provider’s response for the current outpoint affects the result. These properties are formalized in Lean. The actual provenance of the data and the validity of the signature remain to be established separately.

## Framework and assumptions

The [BIP 341 specification](https://bips.dev/341/#common-signature-message) distinguishes two outputs that serve different purposes. The first belongs to an earlier transaction. The current input spends it, and the builder uses its amount and locking script. The second belongs to the transaction under verification. SINGLE requires this output to have the same index as the current input.

Fix a context $c$ with a current input at a valid index $i$. Indices start at zero. Let $n$ denote the number of transaction outputs and $p$ the outpoint identifying the previous output spent by this input. The hash function supplied by the context produces 32-byte results.

Let $B$ be the set of byte lists. A value of type `Coin` contains a natural-number amount $a$ and a native Taproot script associated with a 32-byte program. The amount satisfies the bound

$$
a<256^8.
$$

Let $C$ denote the set of such values. For any set $X$, let $O(X)$ denote the set of optional responses with values in $X$. A present response is written $P(x)$ with $x\in X$. An absent response is written $A$. These two forms are mutually exclusive.

The provider $d$ is a function from $B$ to $O(C)$. For each outpoint, it returns a value or reports its absence.

The model adopts a local convention under which an absent response causes message construction to fail.

For the success and failure equivalences, the signature hash type byte $t$ takes one of the following three decimal values.

$$
t\in\{129,130,131\}.
$$

These values correspond respectively to ALL, NONE and SINGLE combined with ANYONECANPAY.

Let $D$ denote the availability of data for the current outpoint. This condition means that there exists a value $x\in C$ such that

$$
d(p)=P(x).
$$

Let $G$ denote the condition imposed by SINGLE. When $t=131$, it requires $i<n$. For types 129 and 130, it is always satisfied.

## Message construction

Let $F(c,x)$ denote the context obtained by populating the amount and script fields of the current input from the same value $x$. The amount is encoded in eight bytes in little-endian order. The script is serialized. This operation preserves the current index and the output list.

Let $S(c,t)$ denote the signature message builder operating on a populated context. It returns a response of type $O(B)$.

The partial builder $M$ queries the provider before calling $S$. It is defined by

$$
M(c,d,t)=\begin{cases}
A & d(p)=A \\
S(F(c,x),t) & d(p)=P(x)
\end{cases}
$$

This operation corresponds to composition through `Option.bind` in Lean. The lookup concerns only the outpoint $p$.

## Analytical result

For each of the three admissible signature hash types, the builder produces a message if and only if the data are available and the SINGLE condition is satisfied.

$$
(\exists b\in B,\ M(c,d,t)=P(b))\iff D\land G.
$$

Failure also admits an exact characterization.

$$
M(c,d,t)=A\iff d(p)=A\lor(D\land t=131\land n\le i).
$$

In the first case, the provider returns no data for the current outpoint. In the second, it returns a value, but SINGLE requires an output whose index is greater than or equal to the number of available outputs.

These two causes are mutually exclusive. When both the previous output data and the corresponding transaction output are missing, failure falls exclusively under the first case. This distinction follows from the order of operations.

An additional property holds for every byte $t$, including values outside the three types considered above. Consider two providers $d_1$ and $d_2$ that return the same response for the current outpoint.

$$
d_1(p)=d_2(p).
$$

For a fixed context and type, their results are identical.

$$
M(c,d_1,t)=M(c,d_2,t).
$$

This equality concerns the complete response. In particular, when construction succeeds, it guarantees equality of the resulting byte lists.

## Analytical proof

### Criterion for a populated context

The earlier result `AmountOrigin.success` provides the starting point. Suppose that the provider returns a value $x$ for the current outpoint and that the signature hash type is one of the three admissible ANYONECANPAY types. The builder operating on the populated context then satisfies the equivalence

$$
(\exists b\in B,\ S(F(c,x),t)=P(b))\iff G.
$$

This result assumes a successful lookup. It remains to determine how the builder behaves for an arbitrary provider response.

### Characterization of success

Suppose that the builder produces a message $b$.

$$
M(c,d,t)=P(b).
$$

The definition of optional composition implies the existence of a value $x$ satisfying the following two equalities.

$$
d(p)=P(x).
$$

$$
S(F(c,x),t)=P(b).
$$

The first establishes $D$. The second implies $G$ by the criterion for a populated context. Every successful construction therefore satisfies both conditions.

Conversely, suppose that $D$ and $G$ hold. Choose a value $x$ witnessing $D$. Applying the preceding criterion to this value and to $G$ yields a message $b$. Optional composition preserves this present response. The builder therefore succeeds, establishing the converse.

### Characterization of failure

Consider the two possible provider responses.

If $d(p)=A$, failure follows immediately from the definition of $M$.

If $d(p)=P(x)$, condition $D$ holds. By the success equivalence, failure then rules out $G$. Among the three admissible types, this occurs precisely when the type is SINGLE and the corresponding output is missing.

$$
\neg G\iff t=131\land n\le i.
$$

Conversely, suppose that the data are available, that $t=131$ and that $n\le i$. The result `AmountOrigin.single_refused` establishes that the builder fails on the populated context. Optional composition preserves this failure.

The two causes are disjoint because a response cannot be both absent and present. Together, they account for every failure among the three admissible types.

### Agreement between providers

The definition of $M$ uses the provider only once, at outpoint $p$. When two providers return the same response there, optional composition receives the same initial value and applies the same operation to any present value.

The results are therefore equal. This argument requires no assumption about the signature hash type byte.

## Two counterexamples

Both conditions for success are necessary. Two finite contexts show that either condition can hold in isolation without the builder producing a message.

### A corresponding output is insufficient

Take type $t=131$, an input at index $i=0$ and a transaction with one output, so that $n=1$. The provider always returns an absent response.

The condition $i<n$ holds. Nevertheless, the lookup fails and the builder produces no message.

### Available data are insufficient

Retain type $t=131$ and index $i=0$, and take an empty output list, so that $n=0$. The provider returns a value whose amount is one and whose Taproot program consists of 32 zero bytes.

The lookup succeeds. However, the condition $i<n$ is false and the builder produces no message.

These witnesses refute both sufficiency claims in the abstract model. Their construction does not require the contexts to satisfy every Bitcoin transaction validity rule.

## Formal theorems in Lean

The formalization uses Lean 4.8.0. In the `EnincaCrypto.KeyPath.Lookup` namespace, the definition `message` implements the optional composition studied here. The analytical notation $A$ and $P(x)$ corresponds respectively to `none` and `some x`.

### Success and failure

The theorem `success_iff` establishes the success equivalence under the hypothesis `ACP t`. Data availability forms part of the necessary and sufficient condition. The theorem does not assume availability in advance.

The theorem `refusal_iff` establishes the failure equivalence under the same hypothesis. It distinguishes an unsuccessful lookup from the absence of a corresponding output following a successful lookup.

### Mutual exclusion and pointwise agreement

The theorem `disjoint` proves that an absent response precludes the existence of a present response for the same lookup.

The theorem `agreement` proves that agreement between two providers at the current outpoint suffices to guarantee equality of the complete result for every type byte.

### Witnesses to insufficiency

The theorems `guard_insufficient` and `presence_insufficient` construct the two preceding counterexamples, respectively.

### Dependencies and finite checks

The proofs of `success_iff`, `refusal_iff` and `presence_insufficient` depend on `propext`, `Quot.sound` and `Classical.choice`. The other three theorems depend only on `propext`. The module contains no additional axioms or unfinished proofs.

A supplementary check combined the five decimal type values from 128 through 132, indices 0 and 1, output counts from 0 through 3 and both provider availability states.

$$
5\times 2\times 4\times 2=80.
$$

The 80 cases yielded 21 successes and 59 failures. Values 128 and 132 provide checks on two neighboring excluded types. The general validity of the equivalences rests on the formal proofs.

## Scope and limitations

The result follows from the construction criterion for a populated context and the properties of optional composition. It accounts for unsuccessful lookups, distinguishes the causes of failure and specifies how the result depends on the provider. Whether an equivalent specialized formalization predates this work remains undetermined.

### Data availability and provenance

BIP 341 specifies the fields required to construct the message. Failure upon encountering missing data is part of the local definition of the builder.

The presence of a value guarantees neither its authenticity nor its correspondence to the output actually being spent. Applying this result to Bitcoin Core requires a proof of how data availability in the unspent transaction output cache and the policy for handling missing data correspond to the function $d$. The provenance of the returned values must also be verified.

### Representation of amounts

The bound $a<256^8$ guarantees that the natural-number amount can be encoded in eight bytes. It does not establish compliance with Bitcoin’s monetary constraints. Correspondence with `CAmount` and `MoneyRange` requires a domain restriction and a representation proof.

### Context fidelity and signature verification

The context requires a valid input index and a width of 32 bytes for hash results. These conditions do not guarantee the fidelity of the digests or of every serialization. The established equivalences do not require the full set of length constraints on the other fields.

The construction studied here precedes the final hashing of the signature message. Digest correctness, transaction validity, Schnorr verification and the full set of consensus rules remain outside the scope of the proofs.

The general question of which cryptographic verification preconditions are guaranteed by the Taproot key path spending rule remains open in this formalization.

## References

1. Pieter Wuille, Jonas Nick and Anthony Towns, [BIP 341 — Taproot: SegWit version 1 spending rules](https://bips.dev/341/), sections “Common signature message” and “Taproot key path spending signature validation”. The relevant clauses define the admissible types, the SINGLE condition, the current input fields under ANYONECANPAY and the invocation of key path signature verification.

2. Pieter Wuille, Jonas Nick and Tim Ruffing, [BIP 340 — Schnorr Signatures for secp256k1](https://bips.dev/340/), section “Verification”. This reference situates cryptographic verification after message construction and hashing.

3. Mathlib, [Data.Option.Basic, lines 92–115](https://github.com/leanprover-community/mathlib4/blob/b5eba595428809e96f3ed113bc7ba776c5f801ac/Mathlib/Data/Option/Basic.lean#L92-L115). The composition rules used are `bind_eq_some'`, `some_bind'`, `none_bind'` and `bind_congr'`.

4. EnincaCrypto Lean formalization, `Composition.lean`, lines 18–28 and 87–91, and `ScriptPubKey.lean`, line 80. These passages define the context, the message builder and the admissible ANYONECANPAY types.

5. EnincaCrypto Lean formalization, `AmountOrigin.lean`, lines 10–24 and 116–141. These passages define the data retrieved by the lookup, the population of the context and the success and failure criteria following a successful lookup.

6. EnincaCrypto Lean formalization, `SigMsgLength.lean`, lines 41–52, and `Lookup.lean`, lines 9–74. These passages provide the context for the counterexamples, the partial builder and the six theorems studied here.
