# Eight-Byte Bitcoin Amounts and Monetary Validity

In the Taproot signature message, the `ANYONECANPAY` option requires the amount of the output spent by the current input to be represented in eight bytes. For a natural number less than $2^{64}$, signed interpretation recovers its value exactly if and only if that value is less than $2^{63}$. The monetary range check imposes a stricter inclusive upper bound of $2\,100\,000\,000\,000\,000$ satoshis. The Lean formalization establishes both equivalences and their application to the field extracted from the message under explicit assumptions concerning message construction and previous output lookup.

## Background and assumptions

The [BIP 341 specification, “Common signature message” section](https://bips.dev/341/#common-signature-message) describes the data incorporated into the signature message. When the `ANYONECANPAY` flag is set, the amount of the output spent by the current input occupies eight bytes in little-endian order, following the reference to that output and preceding its serialized `scriptPubKey`.

In [Bitcoin Core v28.0, amount.h, lines 11–27](https://github.com/bitcoin/bitcoin/blob/v28.0/src/consensus/amount.h#L11-L27), the `CAmount` type represents a signed 64-bit number of satoshis. The constant `COIN` equals $10^8$ satoshis. The upper bound `MAX_MONEY`, expressed in satoshis, is given by

$$M=21\,000\,000\times 10^8=2\,100\,000\,000\,000\,000.$$

The `MoneyRange` predicate, denoted by $R$, imposes two inclusive bounds.

$$R(z)\iff 0\leq z\leq M.$$

Consider a natural-number amount $u$ satisfying $0\leq u<256^8=2^{64}$. This assumption guarantees that the amount has an unsigned eight-byte representation. Monetary validity remains to be established.

## Signed interpretation of the 64-bit word

Let $s(u)$ denote the signed interpretation of the 64-bit word obtained from $u$. Over the domain under consideration, the two’s complement representation gives

$$s(u)=\begin{cases}u & 0\leq u<2^{63}\\u-2^{64} & 2^{63}\leq u<2^{64}\end{cases}$$

The two properties to be established are as follows.

$$s(u)=u\iff u<2^{63}.$$

$$R(s(u))\iff u\leq M.$$

## Analytical proof

When $u<2^{63}$, the most significant bit is zero and signed interpretation preserves the natural-number value. When $2^{63}\leq u<2^{64}$, signed interpretation yields $u-2^{64}<0$. The result therefore necessarily differs from $u$. These two cases establish the first equivalence.

For the second equivalence, observe that $M<2^{63}$. If $u\leq M$, the first equivalence gives $s(u)=u$, hence $0\leq s(u)\leq M$.

Conversely, suppose that $R(s(u))$ holds. The condition $s(u)\geq 0$ rules out the branch $u\geq 2^{63}$. It follows that $s(u)=u$, and the upper bound in the monetary predicate then gives $u\leq M$.

The distinction between the two properties becomes apparent as soon as the amount reaches $M+1$.

$$M+1=2\,100\,000\,000\,000\,001<2^{63}.$$

Its signed interpretation is exact, whereas the `MoneyRange` check fails.

## Preservation of all eight bytes

For each natural-number index $i$ satisfying $0\leq i\leq 8$, let $q_i$ and $r_i$ denote the quotient and remainder, respectively, in the Euclidean division of $u$ by $256^i$.

$$u=256^i q_i+r_i.$$

$$0\leq r_i<256^i.$$

At the initial index, division by $256^0=1$ gives $q_0=u$ and $r_0=0$. At the final index, the assumption $u<256^8$ gives $q_8=0$ and $r_8=u$.

For each natural-number index $i<8$, define the byte $b_i(u)$ at position $i$ in the little-endian representation as the remainder in the Euclidean division of $q_i$ by $256$.

$$0\leq b_i(u)<256.$$

Let $d$ denote the quotient of this division. Substituting $q_i=256d+b_i(u)$ into the decomposition of $u$ gives

$$u=256^{i+1}d+256^i b_i(u)+r_i.$$

The bounds on the byte and the remainder imply

$$0\leq 256^i b_i(u)+r_i<256^{i+1}.$$

Uniqueness of the Euclidean quotient therefore gives $d=q_{i+1}$. Thus, for each of the eight indices $i<8$, we have

$$q_i=256q_{i+1}+b_i(u).$$

In particular, for $i=7$, the equality $q_8=0$ gives $q_7=b_7(u)$. Working backwards through the eight relations from this last quotient recovers the complete decomposition of the amount.

$$u=\sum_{i=0}^{7}256^i b_i(u).$$

Now let $w$ denote the remainder in the Euclidean division of $s(u)$ by $2^{64}$. There exists an integer $a$ such that

$$s(u)=2^{64}a+w.$$

$$0\leq w<2^{64}.$$

In the lower branch, this decomposition holds with $a=0$ and $w=u$. In the upper branch, it holds with $a=-1$ and $w=u$. Uniqueness of the remainder therefore gives $w=u$ in both branches.

For each of the eight indices $i<8$, it follows that

$$b_i(w)=b_i(u).$$

Converting the signed word to its unsigned representative thus preserves every byte in the model, even when the signed interpretation is negative. The corresponding computational convention is documented in [Bitcoin Core v28.0, serialize.h, lines 78–82](https://github.com/bitcoin/bitcoin/blob/v28.0/src/serialize.h#L78-L82) and [line 263](https://github.com/bitcoin/bitcoin/blob/v28.0/src/serialize.h#L263), as well as in the [C++ draft standard, integral conversions, paragraph 3](https://eel.is/c%2B%2Bdraft/conv.integral#3).

## Formal theorem and application to the signature message

The Lean 4.8.0 formalization defines signed interpretation using `BitVec.ofNat 64` followed by `BitVec.toInt`. The general properties used in the proof appear in the [BitVec lemmas, line 139](https://github.com/leanprover/lean4/blob/v4.8.0/src/Init/Data/BitVec/Lemmas.lean#L139) and [lines 218–223](https://github.com/leanprover/lean4/blob/v4.8.0/src/Init/Data/BitVec/Lemmas.lean#L218-L223).

The theorems `signed_cases`, `signed_exact`, and `monetary_iff` establish the case distinction for signed interpretation and the two preceding equivalences, respectively. The theorem `digit_at` generalizes the positional formula to any natural-number width $k$ and any index $i<k$. The theorem `wire_byte` specializes it to the eight bytes obtained after signed conversion and reduction modulo $2^{64}$.

The theorem `extract_range` applies these results to the constructed message. It assumes that looking up the current input’s outpoint returns an output whose amount $u$ is less than $256^8$ and whose script corresponds to a native 32-byte Taproot program. It also requires the version and lock time to occupy four bytes each, the outpoint to occupy 36 bytes, and the sequence number to occupy four bytes.

The signature hash type must enable `ANYONECANPAY`, and message construction using the data from that output must succeed. In particular, this last assumption retains the specific conditions associated with `SINGLE` mode.

Let $v$ be the eight-byte slice reserved for the amount in the resulting message. Its zero-based starting offset in `SigMsg` is 78 for the signature hash type with decimal value 129 and 46 for the other types admitted by this branch of the model. Let $V(v)$ denote its little-endian interpretation as a natural number.

The preceding extraction and recovery results give $V(v)=u$. Combining them with the arithmetic theorems establishes the following three conclusions simultaneously.

$$|v|=8.$$

$$s(V(v))=u\iff u<2^{63}.$$

$$R(s(V(v)))\iff u\leq M.$$

The monetary validity of the amount is not among the assumptions of the theorem.

## Boundary values and domain of validity

The theorem `boundaries` verifies nine arithmetic witnesses. The amounts $0$, $1$, $M-1$, and $M$ satisfy the monetary predicate. The values $M+1$ and $2^{63}-1$ retain their natural-number values under signed interpretation and exceed the monetary upper bound.

The sign changes precisely at the following threshold.

$$s(2^{63})=-2^{63}.$$

$$s(2^{63}+1)=-2^{63}+1.$$

The last word in the unsigned range gives

$$s(2^{64}-1)=-1.$$

These witnesses illustrate the general equivalences. Their finite verification complements the universal proof.

The strict bound $u<2^{64}$ is essential to the monetary equivalence. If $u=2^{64}$ is allowed, constructing the 64-bit word reduces it to zero. Its signed interpretation then satisfies `MoneyRange`, even though the original natural-number amount exceeds $M$. Similarly, $2^{64}+1$ reduces to one. Both values lie outside the domain of the theorem.

## Scope and limitations

The selection of the spent output from the cache can be seen in [Bitcoin Core v28.0, interpreter.cpp, lines 1532–1535](https://github.com/bitcoin/bitcoin/blob/v28.0/src/script/interpreter.cpp#L1532-L1535). The structure and serialization order of the fields of that output are described in [transaction.h, lines 152–162](https://github.com/bitcoin/bitcoin/blob/v28.0/src/primitives/transaction.h#L152-L162).

Applying the formal result to this execution still requires establishing that the unspent output provider and the cache preserve the fields of the correct output at the same index, including when the cache is reused. Behavior in the presence of missing data must also correspond to the program’s various policies.

The byte preservation proof relies on conversion modulo $2^{64}$ followed by faithful little-endian serialization. The full correspondence between these mathematical operations and the execution of the C++ code remains to be established.

The results concern only the representation of the amount and its conditional extraction. They are insufficient to establish complete message reconstruction, signature validity, or transaction validity under the consensus rules. This formalization entails no claim of mathematical novelty.
