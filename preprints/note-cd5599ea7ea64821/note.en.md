# Canonical Encoding of Taproot Annex Lengths

In Bitcoin, a Taproot annex, when present, begins with a marker byte that counts towards its length. This length is encoded in CompactSize format before the annex bytes. We prove that reading a canonical prefix recovers its exact value and preserves all subsequent bytes. Conversely, every successful read requires the canonical encoding. We determine the three thresholds at which excluding the marker from the length calculation reduces the prefix width, together with the length bound applicable before hashing. A Lean formalization establishes these properties and their application to a model of signature message construction.

## Assumptions and Conventions

The data consist of finite lists of eight-bit bytes. We write $|x|$ for the length of a list $x$. Juxtaposition $xy$ denotes the concatenation of lists $x$ and $y$. The notation $(a)$ denotes a list containing a single byte with decimal value $a$. Byte sequences in monospace type are expressed in hexadecimal.

The lengths to be serialized are natural numbers $n<2^{64}$. For a natural number $k$ and a value $n<256^k$, we write $L_k(n)$ for the list of the $k$ digits of $n$ in base $256$, ordered from least to most significant. Any zeros needed to attain the prescribed width are retained.

## Canonical Encoding

The CompactSize convention in Bitcoin Core 28.0, defined in `serialize.h`, lines 288–367, distinguishes four intervals. The canonical prefix is given by

$$
C(n)=\begin{cases}
(n) & 0\leq n<253 \\
(253)L_2(n) & 253\leq n<2^{16} \\
(254)L_4(n) & 2^{16}\leq n<2^{32} \\
(255)L_8(n) & 2^{32}\leq n<2^{64}
\end{cases}
$$

The corresponding widths are $1$, $3$, $5$ and $9$ bytes, respectively. We denote this width by $w(n)=|C(n)|$. Minimality means that the reader rejects any representation using a wider branch than the one prescribed for the decoded value.

## Characterization of Decoding

Let $R$ be the partial reader that checks whether the prefix bytes are available and whether the representation is minimal. A successful read returns a pair consisting of the decoded value and the remaining suffix.

For every finite byte stream $x$, every natural number $n<2^{64}$ and every finite list $t$, the following characterization holds.

$$
R(x)=(n,t)\iff x=C(n)t.
$$

Every value returned by a successful read is strictly less than $2^{64}$.

The reader $R_1$ additionally applies the range check enabled by default in the `ReadCompactSize` function of Bitcoin Core 28.0. For the same inputs, it satisfies

$$
R_1(x)=(n,t)\iff n\leq 2^{25}\land x=C(n)t.
$$

This second bound is $33554432$. It arises from the optional range check. It does not constitute a general validity condition for a Taproot annex.

## Analytical Proof

For a list $u$ of $k$ bytes whose digit at position $j$ is $b_j$, define numerical reconstruction by

$$
D_k(u)=\sum_{j=0}^{k-1}b_j256^j.
$$

Euclidean division yields a unique decomposition $n=b_0+256q$ with $0\leq b_0<256$. If $n<256^{k+1}$, then $q<256^k$. The digit list of $n$ begins with $b_0$ and continues with the digit list of $q$ at width $k$.

At width zero, the only admissible value is zero, and its representation is the empty list. Induction on the width therefore gives

$$
D_k(L_k(n))=n.
$$

Conversely, for every list $u$ of length $k$, each digit lies between $0$ and $255$, inclusive. The reconstructed value is therefore bounded above by

$$
D_k(u)\leq\sum_{j=0}^{k-1}255\cdot256^j=256^k-1.
$$

For a nonempty list, the remainder upon division of its reconstructed value by $256$ recovers the first byte. The quotient recovers the value of the remaining list. A second induction gives

$$
L_k(D_k(u))=u.
$$

In particular, this identity preserves the most significant zero digits required by the prescribed width.

The first byte then selects a unique branch. If it is less than $253$, it directly gives the value. Otherwise, the reader consumes exactly $2$, $4$ or $8$ bytes according to the discriminant. An insufficient number of bytes causes the read to fail. The lower bound of each branch excludes overlong encodings, while the body width guarantees the upper bound.

For a stream constructed in the form $C(n)t$, the first identity recovers the encoded value. Splitting the stream leaves the suffix $t$ intact.

Conversely, every successful read determines an admissible branch and a body that the second identity reconstructs byte for byte. The consumed prefix is therefore exactly $C(n)$. The additional check $n\leq 2^{25}$ yields the characterization of the range-limited reader.

The streams `fdfc00`, `feffff0000` and `ffffffffff00000000` illustrate the three cases of rejection for nonminimal encoding. They represent $252$, $65535$ and $4294967295$, respectively, using an excessively wide branch, even when the optional range check is disabled.

## Application to the Taproot Annex

According to [BIP 341, sections “Script validation rules” and “Common signature message”](https://bips.dev/341/), an annex, when present, includes its initial marker `50`. Let $r$ be the list of bytes following this marker. The total annex length is $s=1+|r|$. Under the assumption $s<2^{64}$, the bytes supplied to the annex hash function are

$$
M(r)=C(s)(80)r.
$$

The decimal integer $80$ represents the hexadecimal byte `50`. The preceding characterization implies

$$
R(M(r))=(s,(80)r).
$$

A present annex with an empty tail thus produces `0150`. The sequence `0050` would declare a zero length while leaving the marker in the suffix. When the annex is absent, the associated hash field is absent from the signature message.

## Effect of Counting the Marker

Counting only the bytes following the marker amounts to writing $C(s-1)$ instead of $C(s)$. These two prefixes are always distinct because reading them recovers two different integers.

The width is constant within each of the four encoding intervals. For $1\leq s<2^{64}$, its change is therefore given by

$$
w(s)-w(s-1)=\begin{cases}
2 & s=253 \\
2 & s=65536 \\
4 & s=4294967296 \\
0 & s\notin\{253,65536,4294967296\}
\end{cases}
$$

Excluding the marker from the calculation therefore always changes the prefix value. Its width decreases by two bytes at each of the first two thresholds and by four bytes at the third. Everywhere else, the width remains unchanged.

## Message Length Domain Before Hashing

[RFC 6234, Section 1, page 4](https://www.rfc-editor.org/rfc/rfc6234.txt) specifies a message length strictly less than $2^{64}$ bits for SHA-256. The CompactSize prefix is itself part of the byte sequence supplied to the hash function. The applicable condition is therefore

$$
8(s+w(s))<2^{64}.
$$

For $s<2^{32}$, this condition holds automatically. For $2^{32}\leq s<2^{64}$, the prefix occupies nine bytes. The condition becomes $s+9<2^{61}$. Since $s$ is an integer, we obtain the following equivalence throughout the domain under consideration.

$$
8|M(r)|<2^{64}\iff s\leq 2^{61}-10.
$$

At the greatest admissible length, the message contains $2^{61}-1$ bytes. At the next length, it reaches exactly $2^{64}$ bits and falls outside the specified domain.

## Formal Theorems in Lean

The formalization uses finite lists of `UInt8` bytes. The theorems `recover` and `reconstruct` establish the two reconstruction identities in base $256$. The theorem `body_exact` characterizes the reading of a fixed-width body, including verification of the lower bound and preservation of the suffix.

The theorems `restore` and `read_exact` establish recovery with an arbitrary suffix and the converse characterization of successful reads. The theorem `limited_exact` establishes the characterization with range checking. The theorem `fe_body` separately identifies the four-byte body of the `fe` branch.

The theorems `width`, `jumps` and `bit_domain` establish the widths, their changes and the strict bit-length bound. The theorem `marked` specializes these results to the marked annex under the assumption $|r|+1<2^{64}$. The theorem `boundaries` verifies several boundary cases for decoding and serialization.

For each of the seven signature hash types allowed in the model, the theorem `tables` establishes a decomposition common to both message constructions. Given a context, an allowed signature hash type and a tail $r$, there exist two lists $p$ and $i$ such that, in the presence of the annex, both constructions yield

$$
p(1)iH(M(r)).
$$

In the absence of the annex, both constructions yield, with the same lists $p$ and $i$,

$$
p(0)i.
$$

The symbol $H$ denotes an abstract function producing 32 bytes. The decomposition precedes the possible addition of the field specific to `SINGLE` mode.

The sixteen theorems were checked using Lean 4.8.0. Three have no axiomatic dependencies, three use only `propext`, and ten use `propext`, `Classical.choice` and `Quot.sound`. No additional axioms were introduced.

## Limitations

The prefix reader preserves an arbitrary suffix. It can therefore succeed even when the number of bytes available after the prefix is smaller than the declared length. Checking the declared payload remains a separate obligation.

The composition theorem uses an abstract hash function and does not itself impose the bit-length bound. Applying it to SHA-256 therefore requires separate verification of this bound and of the correspondence between the abstract function and the concrete primitive.

Annex selection within the witness, reconstruction of the complete signature message, conformance of the executed Bitcoin Core code and transaction validity remain outside the scope of these results. The established properties are insufficient to certify Bitcoin consensus or the overall security of Taproot.

## References and Prior Work

[BIP 341, “Taproot: SegWit version 1 spending rules”](https://bips.dev/341/), sections “Script validation rules” and “Common signature message”. The passages concerning the annex define its marker, the inclusion of that marker in the length and the `sha_annex` field.

Bitcoin Core, version 28.0, `serialize.h`, lines 288–367, functions `WriteCompactSize` and `ReadCompactSize`. These definitions specify the discriminants, widths, minimality conditions and optional range check.

[RFC 6234, “US Secure Hash Algorithms”](https://www.rfc-editor.org/rfc/rfc6234.txt), September 2011, Section 1, page 4. This section specifies the message length limit for SHA-256.

Cai et al., [“Vest: Verified, Secure, High-Performance Parsing and Serialization for Rust”](https://www.usenix.org/system/files/usenixsecurity25-cai-yi.pdf), USENIX Security 2025, Section 4.1, page 6924, and Section 6.1, pages 6926–6927, Figure 7. This publication provides a point of comparison for the inversion properties of binary formats and the handling of Bitcoin variable-length integers. The exact correspondence between the statements remains to be established. Scientific priority for the formalization presented here remains undetermined.
