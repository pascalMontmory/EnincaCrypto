# Taproot under ANYONECANPAY: Conditions for Agreement Between a Cache and a Data Provider

When constructing a Taproot signature message, a data provider and a cache may return different outcomes for the same input. This note establishes necessary and sufficient conditions for agreement in an abstract model of Bitcoin Core 28.0. It distinguishes ordinary failure from assertion failure and specifies the assumptions under which the amount and script can be recovered from the constructed message. Counterexamples show why data availability does not guarantee data identity.

## Framework and assumptions

The [BIP 341 common signature message specification](https://bips.dev/341/#common-signature-message) describes the fields of the `SigMsg` message. Under `ANYONECANPAY`, the message includes, among other fields, the outpoint of the spent output, its amount, its script, and the sequence number of the current input.

Consider a Taproot key-path spend, a fixed transaction with $n$ inputs and $m$ outputs, and a current index $i$ satisfying $0 \le i < n$. The signature hash type $t$ is 129, 130, or 131. These three values correspond respectively to the combinations of `ANYONECANPAY` with `ALL`, `NONE`, and `SINGLE`.

The correspondence with Bitcoin Core assumes an index representable as an unsigned 32-bit integer, enabled assertions, consistent auxiliary data, and an initially fresh cache. The vector of spent outputs is either absent or complete. The model takes a Boolean value indicating whether the need for Taproot precomputation has been detected.

## Availability and readiness

Each logical condition is represented by a number equal to 1 when the condition holds and 0 otherwise. The products and subtractions below are arithmetic operations on these values.

Let $D$ denote the availability of the data requested from the provider for the current outpoint and $R$ the readiness of the cache for this lookup.

Let $V$ denote the presence of the complete vector, $F$ a request for forced precomputation, and $T$ the detection of a need for Taproot precomputation. Readiness requires the presence of the vector and at least one of the two precomputation conditions.

$$R=V(1-(1-F)(1-T)).$$

Let $G$ denote satisfaction of the condition concerning the corresponding output. For $t=131$, its value is 1 exactly when $i<m$. For the other two types considered, its value is always 1.

These conditions reflect the distinctions made in Bitcoin Core 28.0 during [data precomputation](https://github.com/bitcoin/bitcoin/blob/v28.0/src/script/interpreter.cpp#L1400-L1453) and [signature message construction](https://github.com/bitcoin/bitcoin/blob/v28.0/src/script/interpreter.cpp#L1497-L1564).

## Analytical agreement theorem

The abstract provider has two possible outcomes, success and failure. The cache model also distinguishes assertion failure. Agreement means that the outcomes obtained in the same context are equal.

The provider's success indicator is $DG$. The cache's success indicator is $RG$ under both policies studied.

Under the `FAIL` policy, a lack of readiness results in ordinary failure. Agreement holds exactly when $G=0$ or when $D=R$. Its indicator $A_F$ is given by

$$A_F=1-G(D-R)^2.$$

Under the `ASSERT_FAIL` policy, a lack of readiness triggers an assertion failure. Agreement requires the cache to be ready and the provider to have the requested data whenever the condition concerning the corresponding output holds. Its indicator $A_A$ is given by

$$A_A=R(1-G(1-D)).$$

Both policies are described in [Bitcoin Core 28.0, handling of missing data](https://github.com/bitcoin/bitcoin/blob/v28.0/src/script/interpreter.cpp#L1465-L1475).

## Analytical proof

Under `FAIL`, both models have only two possible outcomes, success and failure. Agreement is therefore equivalent to equality of their success indicators.

$$DG=RG.$$

When $G=0$, both lookups result in failure. When $G=1$, they agree exactly when $D=R$.

Since $D$ and $R$ each take values in 0 or 1, the square $(D-R)^2$ equals 1 exactly when they differ. The product $G(D-R)^2$ therefore indicates disagreement. Its complement gives the stated formula for $A_F$.

Under `ASSERT_FAIL`, when $R=0$, the cache triggers an assertion failure that the abstract provider cannot produce. Readiness is therefore necessary.

When $R=1$, the cache succeeds exactly when $G=1$. If $G=0$, both models fail. If $G=1$, the provider must have the current data. Thus, for a ready cache, the indicator of disagreement between the two outcomes is $G(1-D)$. Multiplying the complement of this indicator by $R$ gives the stated formula for $A_A$.

Of the eight Boolean combinations of $R$, $G$, and $D$, six satisfy the agreement criterion under `FAIL` and three satisfy it under `ASSERT_FAIL`. This count concerns the logical states of the model. Establishing that the concrete initialization process can realize these states would require further justification.

## Success transfers

Under `FAIL`, the two directions of success transfer can be studied separately.

The transfer of success from the provider to the cache fails exactly when the provider succeeds and the cache is not ready. The necessary and sufficient condition for this transfer is therefore

$$DG(1-R)=0.$$

In the reverse direction, the transfer fails exactly when the cache succeeds and the provider lacks the requested data. The necessary and sufficient condition for this transfer is

$$RG(1-D)=0.$$

When $G=1$, the first condition requires the cache to be ready whenever the data are available. The second requires the data to be available whenever the cache is ready. When $G=0$, both transfer conditions hold because both models fail.

## Projecting the cache onto a provider

Let $L$ denote the optional result of reading the cache at the current index. When the cache is ready, this read returns the value stored at index $i$ in the vector. Otherwise, it returns no value.

The projected provider maps the current outpoint to the result of converting the value read from the cache. Assume that this conversion is defined for every value actually read. The projection represents only the current lookup.

Vector completeness and index validity guarantee a successful read when $R=1$. The conversion assumption then guarantees the availability of the projected data. Conversely, available projected data must originate from a successful read, which requires readiness.

Writing $D_P$ for the availability of the projected provider, we obtain

$$D_P=R.$$

Substituting this equality into the two agreement criteria gives, under `FAIL`,

$$A_F=1.$$

Under `ASSERT_FAIL`, the same substitution gives

$$A_A=R.$$

Under the stated assumptions, the projection therefore preserves all outcomes under `FAIL`. Under `ASSERT_FAIL`, it preserves them exactly when the cache is ready.

## Identity of data and serialized fields

Agreement of outcomes is insufficient to establish message identity. To study this property, assume that the version and lock time each occupy four bytes, the outpoint of the spent output occupies thirty-six bytes, and the sequence number occupies four bytes.

Further assume that the current read returns $y$, its conversion returns $x$, and the original provider successfully constructs a message $b$. Let $o$ denote the offset of the amount in this message, $a$ the amount in $x$, and $s$ its script.

In the formal model, equality of the messages constructed by the original and projected providers is equivalent to the conjunction of three conditions. The original provider returns exactly $x$ for the current outpoint. The eight amount bytes match its little-endian encoding. The following thirty-five bytes match the serialization of the native Taproot script.

Let $B(b,u,k)$ denote the slice of length $k$ starting at offset $u$ in message $b$, $E(a)$ the eight-byte little-endian encoding of the amount, and $S(s)$ the serialization of the script. The two conditions on the slices can be written separately as

$$B(b,o,8)=E(a).$$

$$B(b,o+8,35)=S(s).$$

Success of the original provider establishes that $G=1$. The message agreement criterion at the current index then allows the identity of the supplied data to be inferred from equality of the messages. Field extraction yields the two slice equalities. Conversely, identity of the supplied data implies equality of the constructed messages.

## Counterexamples and boundary cases

Consider two inputs, current index zero, one output, and type $t=129$. The condition $G=1$ holds. A provider with the current data may succeed when the cache is absent. A ready cache may also succeed when the provider has no data for the requested outpoint. These two configurations refute success transfers that assume no relationship between the respective availability conditions.

Now consider two inputs, index $i=1$, type $t=131$, a provider with the requested data, and a cache that is not ready. With only one output, the provider fails because there is no corresponding output. Under `FAIL`, the cache fails because it is not ready. The outcomes coincide despite their different causes. With two outputs, the provider succeeds while the cache continues to fail. Under `ASSERT_FAIL`, the lack of readiness triggers an assertion failure in both configurations.

Another witness combines a successful read at the current index with a failure due to `SINGLE`. The actual order of operations is shown in [Bitcoin Core 28.0, reading the current fields and checking SINGLE](https://github.com/bitcoin/bitcoin/blob/v28.0/src/script/interpreter.cpp#L1532-L1545).

Finally, swapping amounts 1 and 2 in a vector whose scripts are identical preserves readiness under forced precomputation and success under both policies. The projected messages nevertheless differ. This construction deliberately removes the ordering assumption imposed by the [Bitcoin Core 28.0 contract for the vector of spent outputs](https://github.com/bitcoin/bitcoin/blob/v28.0/src/script/interpreter.h#L179). It illustrates why data alignment must be checked to establish message identity.

## Formal theorems in Lean

The formalization comprises eleven theorems in the `EnincaCrypto.KeyPath.Cache` namespace. The preceding arithmetic formulas provide an analytical presentation of the logical conditions proved in Lean.

`normal_form` characterizes provider success and failure. `fail_transfers` establishes the two directional conditions. `fail_iff` and `assert_iff` prove the agreement equivalences. `assertion_iff` characterizes assertion failure exactly as the conjunction of the `ASSERT_FAIL` policy and a lack of readiness.

`projection` establishes the properties of the provider derived from the cache under the assumption that conversion is defined at the index read. `fields` proves the message equality criterion and the recovery of the two serialized slices under the previously stated assumptions on field widths, reading, conversion, and success.

`availability`, `single_boundary`, `read_before_refusal`, and `permutation` provide the finite witnesses. The theorem concerning the read jointly establishes the value read and the outcome of the model. The execution order of the C++ program is established through examination of the source code.

The proofs proceed by case analysis on optional values, readiness states, and the condition associated with `SINGLE`, followed by composition with earlier results on message construction and extraction.

The recorded axiomatic dependencies are `propext` alone for four theorems and `propext`, `Quot.sound`, and `Classical.choice` for the remaining seven. The 384 supplementary finite checks are distinct from the general proofs.

## Limits of the correspondence with Bitcoin Core

The bounded index type used in Lean guarantees that the index lies within the input list. Its machine representation remains to be justified. The model takes the detection result as a Boolean value and excludes nonempty vectors of incorrect length. It does not fully formalize the Bitcoin Core initialization procedure.

A conversion defined at the index read guarantees the availability of its result. It may nevertheless alter the data. Preservation of the nonnegative signed amount, the actual script, and their concrete serialization requires an additional proof. The abstract data type requires a natural-number amount strictly less than $2^{64}$ and the native form of the script under study.

Cache reuse also requires preservation, at every admissible index, of the transaction, the outpoint of the spent output, and the data obtained from the same view of the unspent transaction outputs. The relevant passage appears in [Bitcoin Core 28.0, input validation](https://github.com/bitcoin/bitcoin/blob/v28.0/src/validation.cpp#L2158-L2170). Preserving the vector length is insufficient to establish this property.

The constructed witnesses use synthetic contexts. They are neither observations of a Bitcoin node nor validated transactions. The result concerns the outcomes and fields of the model studied. Certification of the C++ executable, complete reconstruction of `SigMsg`, signature verification, consensus rules, and cryptographic security guarantees remain outside its scope.
