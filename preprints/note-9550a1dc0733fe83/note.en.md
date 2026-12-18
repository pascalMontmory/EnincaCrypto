# BIP 340 — Signature Correctness Before Self-Verification

## 1. Scope of the Result

The [BIP 340 — Schnorr Signatures for secp256k1](https://bips.dev/340/) specification describes an algorithm that constructs a 64-byte signature and then verifies it before returning it. The question addressed here is whether the intermediate signature already satisfies all verification conditions.

This distinction avoids circular reasoning. Assuming that the signing algorithm has terminated successfully would incorporate the success of its self-verification into the premises. The property under investigation concerns precisely the signature constructed at line 157 of the version examined, before the check at line 158.

Under the assumptions stated below, acceptance of this signature follows from the group algebra, the parity conventions, and the serialization properties.

## 2. Mathematical Framework and Assumptions

Consider an abelian group written additively, with identity element $O$, containing an element $G$ of exact order $n>0$. The number $p$ represents the modulus of the base-field coordinates in the intended interpretation. The roles of $p$ and $n$ are distinct.

For every finite point $Q$, meaning a point distinct from $O$, we have an integer x-coordinate $x(Q)$ between $0$ and $p-1$, inclusive. Let $b(Q)$ denote the parity bit of its canonical y-coordinate. Its value is $0$ when this coordinate is even and $1$ when it is odd.

We assume that negation preserves the x-coordinate and reverses the parity of the y-coordinate for finite points.

$$x(-Q)=x(Q)$$

$$b(-Q)=1-b(Q)$$

Let $L$ denote the operation of lifting an x-coordinate, called `lift_x` in BIP 340. For every finite point $Q$ with an even y-coordinate, we assume that lifting succeeds and returns that point.

$$L(x(Q))=Q$$

Let $B$ denote the encoding of natural numbers as byte strings and $I$ the decoding of byte strings into natural numbers. For every natural number $u$ satisfying $u<p$ or $u<n$, the model assumes exactly the following two properties.

$$|B(u)|=32$$

$$I(B(u))=u$$

The first property specifies the length of the encoding. The second guarantees that decoding after encoding recovers the original integer. No assumption is required that an arbitrary byte string $w$ is recovered by the composition $B(I(w))$.

The secret key and the auxiliary input are each 32 bytes long. The integer $d_0$ obtained by decoding the key satisfies $0<d_0<n$. The message $m$ is a finite byte string, possibly empty. The reduced nonce $k_0$ obtained during signing satisfies $0<k_0<n$.

All computations are assumed to be exact. Nonce generation and challenge computation remain abstract. The signer and the verifier use the same challenge function. We will prove that their serialized inputs are identical. The proof makes no assumption of collision resistance or unforgeability.

## 3. Signature Construction

The initial points associated with the key and the nonce are given by

$$P_0=d_0G$$

$$R_0=k_0G$$

The exact order of $G$ and the bounds imposed on $d_0$ and $k_0$ guarantee that both points are distinct from $O$.

For every integer $a$ satisfying $0<a<n$, we define its normalization using the parity bit of the y-coordinate of the point $aG$.

$$N(a)=\begin{cases}a & b(aG)=0 \\ n-a & b(aG)=1\end{cases}$$

We normalize the secret scalar and the nonce separately.

$$d=N(d_0)$$

$$k=N(k_0)$$

The corresponding points are

$$P=dG$$

$$R=kG$$

Since $nG=O$, replacing $a$ with $n-a$ maps $aG$ to its additive inverse. The two normalizations therefore ensure that $P$ and $R$ have even y-coordinates while preserving their respective x-coordinates. They also preserve the strict bounds on the scalars.

The serialized public key is $B(x(P_0))$, which equals $B(x(P))$. The first component of the signature is determined by

$$r=x(R_0)=x(R)$$

Let $C$ denote the concatenation of byte strings in argument order and $H$ the abstract function representing the BIP 340 tagged challenge hash. For a natural number $u$, let $D(u)$ denote the remainder upon Euclidean division by $n$.

The reduced challenge is

$$e=D(I(H(C(B(r),B(x(P_0)),m))))$$

The scalar response is

$$s=D(k+ed)$$

The intermediate signature under consideration is then

$$\sigma=C(B(r),B(s))$$

## 4. Analytical Proof of Acceptance

### Public Key Recovery

The point $P$ is finite and has an even y-coordinate. Normalization preserves the x-coordinate. Since $x(P_0)<p$, decoding the encoding of this x-coordinate recovers its original value. The lifting contract therefore gives

$$L(I(B(x(P_0))))=L(x(P))=P$$

The public key is 32 bytes long, and lifting succeeds. This rules out the verifier’s first rejection condition.

### Splitting and Bounds

The bound on x-coordinates and the reduction of the response give

$$0\leq r<p$$

$$0\leq s<n$$

Both components of $\sigma$ therefore fall within the domain of the serialization contract. Each occupies 32 bytes. The signature is exactly 64 bytes long.

Splitting the signature after the first 32 bytes recovers the two original encodings. Decoding them yields $r$ and $s$, respectively. Both of the verifier’s range checks are satisfied.

### Equality of the Challenges

The verifier has recovered $r$ and lifted the public key to $P$. Since $x(P)=x(P_0)$, the byte strings used to compute the challenge are identical.

$$C(B(r),B(x(P)),m)=C(B(r),B(x(P_0)),m)$$

Applying the same hash function, decoding operation, and reduction therefore recovers $e$.

### Point Reconstruction

The verifier computes

$$R'=sG-eP$$

By the definition of the remainder in Euclidean division, there exists a natural number $q$ such that

$$k+ed=qn+s$$

Since $nG=O$, the term $qnG$ vanishes. It follows that

$$sG=(k+ed)G$$

Distributivity of the scalar action gives

$$sG=kG+e(dG)$$

Using $P=dG$, we finally obtain

$$R'=kG+e(dG)-e(dG)=kG=R$$

The reconstructed point is finite because $0<k<n$ and $G$ has exact order $n$. Its y-coordinate is even by normalization, and its x-coordinate is $r$ by construction. The final three grounds for rejection are therefore ruled out.

All six BIP 340 checks concerning lifting, the two bounds, and the three properties of the reconstructed point are satisfied. The verifier accepts the intermediate signature without any assumption that self-verification succeeds.

## 5. Role of Normalization and Special Cases

The key and nonce normalizations are independent. When the y-coordinates of $P_0$ and $R_0$ are both even, the selected representatives are $(P_0,R_0)$. When only the second is odd, they are $(P_0,-R_0)$. When only the first is odd, they are $(-P_0,R_0)$. When both are odd, they are $(-P_0,-R_0)$. The same reconstruction identity holds in all four cases.

### Omission of Nonce Normalization

With the nonce held fixed, if the initial point $R_0$ has an odd y-coordinate and the response uses $k_0$ directly, the verifier reconstructs $R_0$. It then rejects the signature at the parity check, even though the x-coordinate is correct.

### Omission of Key Normalization

Suppose that $P_0$ has an odd y-coordinate and that the signer uses $d_0$ directly, while the verifier lifts the x-coordinate to $-P_0$. With the nonce held fixed, the reconstructed point becomes

$$R'=kG+2eP_0$$

An abstract witness is given by $d_0=n-1$, $k=1$, and $e=1$, provided that $n>1$ and the y-coordinate of $G$ is even. We then have $P_0=-G$, and the response computed without key normalization is zero. The calculation gives

$$R'=G-2G=-G$$

The resulting point has an odd y-coordinate, causing rejection. This witness depends on the specified challenge. It does not establish the existence of a concrete SHA-256 input producing that challenge. A change in key processing may also alter the nonce actually generated.

### Zero Challenge

When $e=0$, the honest response is $k$ and the reconstructed point is $kG$. In this case, omitting key normalization has no effect on the reconstruction identity.

### Zero Response

The condition $s=0$ is compatible with the bound imposed by BIP 340. If the honest computation satisfies $D(k+ed)=0$, the reconstruction identity gives

$$-eP=kG$$

The reconstructed point therefore remains finite, with an even y-coordinate and the correct x-coordinate.

In particular, suppose that $n>1$, that the y-coordinate of $G$ is even, that $d_0=k_0=1$, and that the resulting challenge is $e=n-1$. The honest response is then

$$s=D(1+(n-1))=0$$

The verifier reconstructs $G$ and accepts the signature. This example is conditional on the value of the challenge. It shows that a zero response alone does not constitute grounds for rejection.

## 6. Formal Theorem in Lean

The formalization comprises thirteen theorems concerning an abstract signature model. Under the model’s contracts, the main theorem `sig_before_selfcheck` establishes acceptance of the intermediate signature for every valid 32-byte secret key, every finite message, and every 32-byte auxiliary input yielding a nonzero reduced nonce.

The theorem `sig_normalized` establishes the properties of representatives with even y-coordinates. The theorem `sig_split` proves the splitting and decoding properties. The theorem `sig_lift_challenge` relates public key recovery to equality of the challenges. The theorem `sig_reconstruct` establishes the reconstruction identity in the group. The theorem `sig_guards` brings together the acceptance conditions.

The formal proof uses natural-number multiples of a group element, reduction modulo its order, and properties of byte-list splitting. It contains no premise asserting that the signing algorithm or the verifier has already succeeded.

All thirteen declarations have been checked by the Lean kernel. The recorded axiomatic dependencies are limited to `Classical.choice`, `propext`, and `Quot.sound`.

The analytical proof in Section 4 explains the mathematical mechanism underlying the result. The Lean theorem certifies its abstract formulation under the stated assumptions. Full correspondence between these assumptions and the concrete operations of BIP 340 remains to be established.

## 7. Scope and Limitations

The result concerns the functional correctness of the intermediate signature when the model assumptions hold. Inputs rejected because of an invalid secret key or a zero reduced nonce are excluded from the main statement.

A complete instantiation on secp256k1 still requires justification of the concrete order of $G$, the correspondence with affine coordinates, the parity properties, and the actual lifting computation. It also requires verification of the 256-bit big-endian conversions and a demonstration that the concrete bounds on $p$ and $n$ are compatible with the serialization domains.

The serialization contract suffices to handle the encodings produced by the signer. It does not characterize the decoder’s behavior on every possible byte string.

The internal operations of nonce generation, XOR, the implementation of SHA-256, and the full behavior on invalid inputs remain outside the scope of the formal result presented here. The examples involving omitted normalizations are conditional and do not constitute attacks on the specified protocol.

This proof provides no guarantee of unforgeability, fault resistance, or the security of a deployed implementation.

The connection to Bitcoin is direct for Schnorr signature verification. For a Taproot key-path spend, [BIP 341](https://bips.dev/341/) invokes BIP 340 verification. The construction of the output key, the determination of the signature message, and the handling of 65-byte signatures require further justification. Full Taproot validity therefore does not follow from this result alone.

## 8. References

1. Pieter Wuille, Jonas Nick, and Tim Ruffing, [BIP 340 — Schnorr Signatures for secp256k1](https://bips.dev/340/), sections Specification, Default Signing, and Verification. MediaWiki version examined on 18 December 2026, lines 98–120 for conventions and lifting, 140–159 for signing, and 177–194 for verification. Lines 157–158 distinguish signature construction from self-verification.

2. Pieter Wuille, Jonas Nick, and Anthony Towns, [BIP 341 — Taproot: SegWit version 1 spending rules](https://bips.dev/341/), passage on key-path spend validation, lines 142–144 of the MediaWiki version examined. This passage specifies how the BIP 340 verifier is invoked for 64-byte and 65-byte signatures.

Line numbers refer to the document versions examined. BIP 340 states the correctness property at line 192 and explains the role of lifting to a point with an even y-coordinate at line 194. These passages do not present the detailed algebraic proof given in Section 4. This note develops that proof and describes the formalization of its intermediate obligations under explicit assumptions, without claiming scientific priority.
