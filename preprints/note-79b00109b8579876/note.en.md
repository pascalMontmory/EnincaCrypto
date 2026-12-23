# Preservation of Cached Outputs in the Taproot Signature Message

When a Bitcoin transaction reuses cached information about the outputs it spends, under what conditions does that information remain consistent with a subsequent lookup? In a functional model of Taproot key-path spending, this consistency depends precisely on the stability of the data at the outpoints actually accessed. The mere availability of the outputs is insufficient. A Lean formalization establishes this criterion and determines its consequences for the amount and script included in the signature message. It also identifies a situation in which two identical failures can conceal a discrepancy in the underlying data.

## Background and research question

The [BIP 341 common signature message specification](https://bips.dev/341/#common-signature-message) defines the information included in the signature message `SigMsg`. When `ANYONECANPAY` is enabled, the message includes, among other fields, the amount and locking script of the output spent by the current input.

In Bitcoin Core v28.0, [collecting spent outputs](https://github.com/bitcoin/bitcoin/blob/v28.0/src/validation.cpp#L2158-L2170) and [reading the output at the current index](https://github.com/bitcoin/bitcoin/blob/v28.0/src/script/interpreter.cpp#L1532-L1535) are two distinct operations. If the cached data initially agree with a reference view, which properties of that view ensure that the data remain consistent with it upon a subsequent lookup?

## Model and assumptions

Consider a fixed transaction with $n$ inputs, indexed by natural numbers $i$ satisfying $0 \leq i < n$. Let $J$ be a set of valid input indices under observation. For each index $j$, the function $p$ returns the reference to the output being spent, called an *outpoint* in the Bitcoin specification.

The cached vector $C$ assigns to each index an output converted to a common representation. Such an output consists of an integer amount $a$ satisfying $0 \leq a < 2^{64}$ and a native Taproot script constructed from a sequence of 32 bytes.

The partial functions $u$ and $v$ represent the initial and subsequent views, respectively. For each outpoint, a lookup either returns a converted output or indicates that the output is absent. The transaction, the outpoints and the vector $C$ remain fixed throughout the comparison.

We assume that, for every index $j$ in $J$, the initial lookup succeeds and returns exactly the cached output.

$$u(p(j))=C(j).$$

This equality expresses initial alignment. It makes no assumption about subsequent preservation. Throughout the remainder of this article, equality between a lookup and an output always denotes a successful lookup returning that output.

## Preservation criterion

Let $p(J)$ denote the set of outpoints reached from the observed indices. Under the initial alignment assumption, the following two properties are equivalent.

The first property expresses the consistency of the cached vector with the subsequent view. For every index $j$ in $J$, we have

$$v(p(j))=C(j).$$

The second property expresses agreement between the views. For every outpoint $x$ in $p(J)$, we have

$$u(x)=v(x).$$

Global equality of the views is unnecessary. A change confined to outpoints outside $p(J)$ preserves the consistency of the vector at the observed indices.

## Analytical proof

First, suppose that the vector remains consistent with the subsequent view. For every outpoint $x$ in $p(J)$, there exists an index $j$ in $J$ such that $x=p(j)$. Initial alignment and subsequent consistency then give

$$u(x)=u(p(j))=C(j)=v(p(j))=v(x).$$

The two views therefore agree at every observed outpoint.

Conversely, suppose that the views agree on $p(J)$. For every index $j$ in $J$, the outpoint $p(j)$ belongs to this set. Agreement between the views and initial alignment give

$$v(p(j))=u(p(j))=C(j).$$

The vector therefore remains consistent with the subsequent view. The two implications establish the equivalence.

The proof remains valid when several indices refer to the same outpoint. Initial alignment then requires the corresponding cached outputs to be equal. If $J$ is empty, both properties hold vacuously.

## Formal theorem and cache access

The Lean formalization establishes both implications of the criterion by applying the [Mathlib lemma Set.eqOn_range](https://github.com/leanprover-community/mathlib4/blob/b5eba595428809e96f3ed113bc7ba776c5f801ac/Mathlib/Data/Set/Function.lean#L249-L252) to the function that maps indices belonging to $J$ to their outpoints. It then uses initial alignment to substitute the values of the cached vector.

For a current index $i$ belonging to $J$, specializing the theorem establishes that the consistency of the current entry is equivalent to agreement between the two views at the outpoint $p(i)$.

Connecting this result to a cache read requires three additional assumptions. The raw vector must be present, its readiness state must permit the read, and conversion of its current entry must succeed and yield $C(i)$.

Under these assumptions, Lean establishes that the read returns the expected raw entry and that its conversion yields exactly the value of the initial view at $p(i)$. This identification concerns only the current lookup. It establishes no general correspondence between the raw vector and a complete view of the available outputs.

## Consequence for the signature message

Consider signature hash types $t$ with values 129, 130 and 131, corresponding respectively to `ALL`, `NONE` and `SINGLE` combined with `ANYONECANPAY`. The model assumes that the version and locktime fields each occupy 4 bytes, that the current outpoint occupies 36 bytes and that the sequence number of the current input occupies 4 bytes.

Let $m$ denote the number of transaction outputs, $M_C$ the optional result of constructing the message from the cache and $M_v$ the corresponding result obtained from the subsequent view. An absent result represents a failure in this model.

Under the preceding assumptions, the formal theorem establishes that the equality $M_C=M_v$ holds if and only if at least one of the following two conditions is satisfied.

The first condition is consistency of the current entry with the subsequent view.

$$v(p(i))=C(i).$$

The second condition is that the signature hash type satisfies $t=131$ and the number of outputs satisfies $m \leq i$.

This second condition expresses the `SINGLE` rule described in [BIP 341](https://bips.dev/341/#common-signature-message). When the transaction has no output at the index corresponding to the current input, message construction fails. Equality of the optional results can therefore arise from two failures even when the lookups disagree.

When the views agree on $p(J)$ and the transaction has an output at the current index whenever $t=131$, the formalization proves the existence of a common message successfully produced by both reads. It also identifies the bytes encoding the amount and the script in that message.

## Field offsets

The amount occupies 8 bytes in little-endian order. The serialized Taproot script occupies 35 bytes, including its length prefix. Offsets in `SigMsg` are zero-based.

For $t=129$, the amount begins at byte 78 and the script at byte 86. For $t=130$ or $t=131$, the corresponding offsets are 46 and 54.

Let $d$ denote the offset of the amount and $B$ the common message. Let $S(B,k,r)$ denote the sequence of $r$ bytes of $B$ starting at offset $k$. Let $a_i$ and $s_i$ denote the amount and script, respectively, of the output cached at the current index.

The function $L$ encodes an amount using 8 bytes in little-endian order. The function $P$ serializes the script with its length prefix. The two proven identities can be stated separately.

$$S(B,d,8)=L(a_i).$$

$$S(B,d+8,35)=P(s_i).$$

## Availability, disappearance and failure

A first formalized example keeps the cached vector and the script unchanged while replacing an amount of 1 with an amount of 2 in the subsequent view. The output remains available in both views. With $t=129$, both message constructions succeed and produce distinct messages. Availability alone is therefore insufficient to guarantee the consistency of the cached data.

If the current outpoint disappears from the subsequent view, alignment is lost. Under the partial lookup policy of the model, message construction then fails for all three signature hash types considered.

Another example retains the discrepancy between the amounts with $t=131$ and no corresponding output. Both message constructions fail despite the disagreement between the lookups. Observing the failures alone therefore provides insufficient information to infer cache consistency.

The boundary of this condition is also verified at index $i=1$. For $m=0$ and $m=1$, the `SINGLE` requirement is not satisfied. For $m=2$, it is satisfied. A successful read of the cached entry can thus precede a failure to construct the message.

## Scope and limitations

The preservation criterion is a functional corollary of agreement between two functions on an image set. Its formalization establishes conditional preservation, its connection to a read from a prepared cache and its consequences for two message fields. It makes no claim to generalize the Mathlib lemma employed.

The comparison concerns outputs after conversion. If the conversion is not injective, equality of the converted representations does not guarantee equality of the raw objects. The bound $2^{64}$ characterizes the capacity of the chosen encoding. It provides no proof of monetary validity under Bitcoin rules.

Applying the result to an actual execution of Bitcoin Core still requires identifying the relevant reference view each time the cache is reused, proving its stability at the observed outpoints and justifying the fidelity of the conversions employed. Checking the size of the vector is insufficient to establish these properties. Local failure in the absence of data does not necessarily describe the behavior of an assertion in the C++ program.

The proven examples belong to the abstract model. They establish neither the feasibility of a corresponding transition in Bitcoin Core nor a defect in the software. The cryptographic verification procedure defined in [BIP 340, Verification](https://bips.dev/340/#verification) and the full set of consensus rules remain outside the scope of this proof.
