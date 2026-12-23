# Serializing the Length of a Taproot Annex

In a Taproot key path spend, the construction of the signature message accounts for the possible presence of an annex. Its length includes the initial marker and is encoded as a CompactSize prefix. Comparing the BIP 341 specification with Bitcoin Core 28.0 establishes the exact bytes of this prefix, its minimality requirements, and the thresholds at which its width changes. Counting only the bytes following the marker always changes the prefix. This study also establishes the message length restriction required by SHA-256. The CompactSize encoding properties presented here are proved analytically.

## Assumptions and Conventions

We consider finite sequences of eight-bit bytes. The notation $|x|$ denotes the number of bytes in the sequence $x$. Juxtaposition $xy$ denotes the concatenation of the sequences $x$ and $y$, in that order. Bytes written explicitly in serialization expressions are represented in hexadecimal. Lengths and numerical bounds are expressed in decimal.

The correspondence with Bitcoin Core 28.0 assumes an `unsigned` type with 32 value bits, byte-order conversions that conform to the specified operations, and a stream that supplies all requested bytes. These conventions are documented in [the Bitcoin Core 28.0 build assumptions, lines 26–31](https://github.com/bitcoin/bitcoin/blob/v28.0/src/compat/assumptions.h#L26-L31) and [the byte-order conversions, lines 18–71](https://github.com/bitcoin/bitcoin/blob/v28.0/src/compat/endian.h#L18-L71).

## Presence and Length of the Annex

According to the sections “Script validation rules” and “Common signature message” of [BIP 341](https://bips.dev/341/), a witness stack consisting of a single element $w$ contains no annex, even when that element begins with the byte `50`. In the key path case, a two-element stack $w,A$ contains an annex when the second element begins with that byte.

Let $p$ denote the sequence consisting solely of the marker `50` and let $r$ denote the sequence of bytes that follow it. The annex and its total length then satisfy

$$A=pr.$$

$$n=|A|=1+|r|.$$

If $C(n)$ denotes the CompactSize encoding of $n$, the message used to compute the `sha_annex` field is

$$M=C(n)pr.$$

An annex consisting solely of the marker therefore yields the message `0150`. When the annex is absent, the `sha_annex` field is omitted. An empty sequence $r$ thus represents a situation distinct from the absence of an annex. A second `50` byte, if present, belongs to $r$.

## Definition of the CompactSize Encoding

For $0\leq n<256^k$, let $L_k(n)$ denote the sequence of $k$ bytes representing $n$ in little-endian order. Successive Euclidean divisions by $256$ determine its bytes $b_j$, from least to most significant. For each integer $j$ between $0$ and $k-1$, the byte $b_j$ is the remainder upon division by $256$ of the integer quotient of $n$ by $256^j$.

Let $d$, $e$, and $f$ denote the single-byte sequences corresponding to the hexadecimal values `fd`, `fe`, and `ff`, respectively. The four branches of the `WriteCompactSize` function in [Bitcoin Core 28.0, lines 288–367](https://github.com/bitcoin/bitcoin/blob/v28.0/src/serialize.h#L288-L367) define the following encoding.

$$C(n)=\begin{cases}L_1(n)&0\leq n<253\\dL_2(n)&253\leq n<2^{16}\\eL_4(n)&2^{16}\leq n<2^{32}\\fL_8(n)&2^{32}\leq n<2^{64}\end{cases}$$

The total width $h(n)=|C(n)|$ includes the discriminant when present. Its respective values are one, three, five, and nine bytes.

$$h(n)=\begin{cases}1&0\leq n<253\\3&253\leq n<2^{16}\\5&2^{16}\leq n<2^{32}\\9&2^{32}\leq n<2^{64}\end{cases}$$

## Analytical Proof of Round-Trip Correctness and Minimality

Let $q_j$ be the integer quotient of $n$ by $256^j$. For each index $j$ under consideration, Euclidean division gives

$$q_j=b_j+256q_{j+1}.$$

Since $q_0=n$, successive substitutions yield

$$n=\sum_{j=0}^{k-1}b_j256^j+256^kq_k.$$

In each encoding branch, the upper bound on $n$ implies $n<256^k$ for the width of the numeric payload. The quotient $q_k$ is therefore zero. Reading the bytes in little-endian order recovers $n$ exactly. The corresponding read and write operations appear in [Bitcoin Core 28.0, lines 54–118](https://github.com/bitcoin/bitcoin/blob/v28.0/src/serialize.h#L54-L118).

The first byte unambiguously determines the width of the payload to be read. For the discriminants `fd`, `fe`, and `ff`, the `ReadCompactSize` function imposes the respective lower bounds $253$, $2^{16}$, and $2^{32}$ on the decoded value. Any representation using a wider branch than the one prescribed for that value is rejected.

The payload width also imposes the upper bound specific to each branch. The resulting intervals are disjoint and cover all integers from $0$ to $2^{64}-1$. The uniqueness of base-$256$ digits then guarantees that each integer in this domain has a unique canonical representation.

## Effect of Omitting the Marker from the Length Calculation

Consider a present annex of total length $s$, with $1\leq s<2^{64}$. Counting only the bytes following the marker amounts to replacing $C(s)$ with $C(s-1)$ while retaining the entire annex in the message.

The round-trip property proved above implies that the encoding is injective. If the two prefixes were equal, decoding them would yield both $s$ and $s-1$, which is impossible. The prefix therefore changes whenever an annex is present.

The decrease in width follows from the four intervals defining the encoding. It is two bytes when $s=253$ or $s=65536$, four bytes when $s=4294967296$, and zero in all other cases.

At the first threshold, the prefix `fdfd00` becomes `fc`. At the second threshold, `fe00000100` becomes `fdffff`. At the third threshold, `ff0000000001000000` becomes `feffffffff`. The respective widths decrease from three to one, five to three, and nine to five bytes.

For $s=254$, the correct prefix `fdfe00` becomes `fdfd00`. Both representations occupy three bytes. This example shows that checking the prefix width alone is insufficient to verify the encoded length.

## Range Checking and the SHA-256 Input Domain

The numerical domain of CompactSize is $0\leq n<2^{64}$. When reading with the default settings, Bitcoin Core 28.0 also applies a bound of $33554432$ defined by [the MAX_SIZE constant, line 32](https://github.com/bitcoin/bitcoin/blob/v28.0/src/serialize.h#L32). Disabling this range check leaves the minimality checks in place. This decoding bound does not establish a general maximum permissible annex length in a transaction.

The SHA-256 specification requires the message length before padding to be strictly less than $2^{64}$ bits, as stated in [RFC 6234, Section 1, page 4](https://www.rfc-editor.org/rfc/rfc6234.txt). For the message $M$, this condition takes the form

$$8(n+h(n))<2^{64}.$$

The quantity $n+h(n)$ is strictly increasing in $n$ because the width $h(n)$ is nondecreasing. The two consecutive values $2^{61}-10$ and $2^{61}-9$ belong to the final encoding branch, in which the prefix occupies nine bytes.

The first value gives

$$8(2^{61}-10+9)=2^{64}-8.$$

The second value gives

$$8(2^{61}-9+9)=2^{64}.$$

The first length therefore satisfies the strict inequality, whereas the second reaches the excluded value. By monotonicity, the necessary and sufficient condition for a present annex within the numerical domain under consideration is

$$1\leq n\leq 2^{61}-10.$$

This bound characterizes only the length of the message supplied to SHA-256. Transaction size constraints and validation requirements must be examined separately.

## Scope of the Formal Theorems

The Lean results considered here characterize abstract witness selection for the key path and distinguish the absence of an annex from the presence of an annex with an empty sequence following the marker. An additional result establishes the round-trip property for a natural number encoded in four bytes under the assumption $n<2^{32}$.

In the formalization of message composition, the CompactSize serialization function remains a free parameter. Both abstract constructions use the total annex length. They can agree even if the supplied function always returns an empty sequence. Their agreement is therefore insufficient to establish encoding conformance.

The piecewise definition, general round-trip property, minimality, and changes in width are established by the analytical proof presented above. Their complete formalization and the connection to the actual byte sequences supplied to the hash function remain to be established within the scope of this study.

## Limitations and Further References

The fourteen numerical test vectors examined document the boundaries of the encoding and the range check. The Bitcoin Core 28.0 tests are available in [the serialization tests, lines 157–174](https://github.com/bitcoin/bitcoin/blob/v28.0/src/test/serialize_tests.cpp#L157-L174) and [the canonical decoding tests, lines 207–241](https://github.com/bitcoin/bitcoin/blob/v28.0/src/test/serialize_tests.cpp#L207-L241). These individual checks complement the proof by intervals.

A difference between two prefixes establishes a difference between the messages before hashing. It does not imply that their digests differ. This study establishes neither signature validity nor full transaction compliance with consensus rules, and it provides no general guarantee of cryptographic security.

The composition rules are drawn from Pieter Wuille, Jonas Nick, and Anthony Towns, [BIP 341, Taproot – SegWit version 1 spending rules](https://bips.dev/341/), 2020. The hash input length bound is drawn from D. Eastlake 3rd and T. Hansen, [US Secure Hash Algorithms, RFC 6234](https://www.rfc-editor.org/rfc/rfc6234.txt), May 2011, Section 1, page 4.
