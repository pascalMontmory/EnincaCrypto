# EnincaCrypto

[Français](README.md) · **English** · [Publications and abstracts](preprints/) · [Lean catalogue](docs/CATALOGUE.en.md) · [Programme](docs/PROGRAMME.en.md) · [Research graphs](docs/GRAPHES.en.md)

**What does a mathematical guarantee tell us about Bitcoin?** A transaction may look stable at one point in time. A computation may be inexpensive on average. In each case, what further assumptions make the guarantee hold across all observations or inputs under consideration?

## Bitcoin · When does a confirmation persist?

Alice sees a transaction in a block followed by six more blocks. Later, Bob checks his own chain. Will he find Alice’s block at the same position?

1. **Identify what must persist.** Removing the last six blocks of Alice’s chain leaves the part to compare with the start of Bob’s chain. This is the [prefix to preserve](preprints/note-f95bc88be9d2fde3/note.en.md).
2. **Connect the observations.** The model [traces an observed chain back to an honest adoption](preprints/note-bb14b65274b1dc10/note.en.md). This step determines whether a guarantee about adoptions applies to observed chains.
3. **Cover multiple observations.** If one event guarantees stability for all relevant observations, its failure bound applies to the whole collection. Separate guarantees may require adding up failure probabilities. [Read the overview](preprints/note-47083a21bb23e5fa/note.en.md) · [Check the coverage conditions](preprints/note-9244db78f0a7afc8/note.en.md)

**Scope.** The proofs establish implications in a finite model. Six is an example. These results do not estimate the risk of a reorganisation after six confirmations on the Bitcoin network.

## Computational cost · Is an average enough?

A computation costs 100 units in 1% of cases and zero otherwise. Its mean is 1. Multiplying the rare cost by ten and dividing its probability by ten leaves the mean unchanged while the worst case rises to 1,000.

[When does the mean control the worst case?](docs/MEAN-WORST.en.md) [When does one threshold work for every input?](preprints/uniform-thresholds-and-mean-cost/) [What happens if the probability distribution changes?](docs/programs/enincacrypto/EC-05.en.md)

The [elliptic curve discrete logarithm studies](docs/CATALOGUE.en.md#obstructions-9) examine limitations of specific projections. They establish no attack on Bitcoin keys.

## Reading and verification

[Abstracts and PDFs](preprints/) · [Bitcoin assumptions](docs/BITCOIN.en.md) · [Reviews](docs/REVUE.en.md) · [Credits](ATTRIBUTION.md) · [Licensing](LICENSING.md)

The [catalogue](docs/CATALOGUE.en.md) lists 329 theorems separately verified in Lean 4. The [historical timestamps](evidence/README.md) cover the original 44 only.

<details>
<summary>Reproduce the Lean checks</summary>

## Reproduce

With Git, Python 3.11 and Elan installed, run the following from the repository root.

```sh
python3 scripts/check_evidence.py
(cd lean && lake exe cache get)
python3 scripts/verify.py
```

[Verification report](verification/latest.json) · [Axiom audit](verification/axioms.txt) · [Credits](ATTRIBUTION.md#sources-and-attribution) · [Licensing](LICENSING.md)

</details>

<details>
<summary>Mathematical details on thresholds and costs</summary>

## [Uniform thresholds and mean cost in finite families](preprints/uniform-thresholds-and-mean-cost/)

[English PDF](preprints/uniform-thresholds-and-mean-cost/paper.pdf) · [PDF français](preprints/uniform-thresholds-and-mean-cost/paper.fr.pdf) · [Research programme](docs/PROGRAMME.en.md) · [Proof guide](preprints/uniform-thresholds-and-mean-cost/proof-guide.md)

| Study | Main result | Lean source |
|---|---|---|
| [EC-01](docs/programs/enincacrypto/EC-01.en.md) | A fixed finite family admits a common threshold. | [3 theorems](lean/EnincaCrypto/FiniteThreshold.lean) |
| [EC-02](docs/programs/enincacrypto/EC-02.en.md) | For varying families, a bound on supplied thresholds is sufficient and can fail to be necessary. | [2 theorems](lean/EnincaCrypto/VariableThreshold.lean) |
| [EC-03](docs/programs/enincacrypto/EC-03.en.md) | Tail mass alone cannot bound the mean. Controlling the tail contribution gives an explicit bound. | [3 theorems](lean/EnincaCrypto/QuantileMean.lean) |
| [EC-04](docs/programs/enincacrypto/EC-04.en.md) | Uniform convergence of the means to zero is equivalent to convergence at each fixed positive cutoff together with uniform control of the remainder. | [1 theorem](lean/EnincaCrypto/UniformTruncation.lean) |

For example, consider two equally probable costs, $0$ and $2t$, where $t>0$. The fraction exceeding zero stays fixed while the mean grows without bound.

$$
\Pr(C>0)=\frac12,\qquad \mathbb{E}[C]=t.
$$


## Uniformity

For a cost $f(i,n)$ and a scale $s_n$, the uniform upper rate $p$ means

$$
\begin{aligned}
&\forall r>p,\ \exists N\in\mathbb{N},\ \forall n\ge N,\ \forall i\in\mathbb{N},\\
&\qquad f(i,n)>0\quad\land\quad \frac{\log f(i,n)}{s_n}<r.
\end{aligned}
$$

The threshold may depend on $r$ but must work for all indices. [uniform_selection](lean/EnincaCrypto/Uniformity.lean#L10) transfers the bound to any sequence $i(n)$. [uniform_iff_selections](lean/EnincaCrypto/Uniformity.lean#L18) proves the converse by classical choice, which need not be computable.

[fixed_input](lean/EnincaCrypto/Uniformity.lean#L35) and [moving_input](lean/EnincaCrypto/Uniformity.lean#L43) distinguish a guarantee for each fixed input from a uniform one. Consider

$$
f(i,n)=
\begin{cases}
\exp(p\,s_n) & \text{if } i=n,\\
1 & \text{if } i\ne n.
\end{cases}
$$

Every fixed input eventually costs one. For $p>0$ and $s_n\to+\infty$, the diagonal has rate $p$ once the scale is positive. Thus the upper rate zero for each fixed input does not hold uniformly. Interpreting the quotient as a growth rate requires an eventually positive scale. The formal equivalence itself needs no growth assumption.

[From charged to observed cost](docs/TRANSFER.en.md) · [Expected cost and the worst case](docs/MEAN-WORST.en.md) · [Review history](docs/REVUE.en.md)

</details>

## Research notes

- [Confirmation Depth and Dispersion of Chain Lengths](preprints/note-a221164eff1bc718/note.en.md) · [PDF](preprints/note-a221164eff1bc718/paper.pdf)

- [Bitcoin Outpoint Identity and Agreement of Lookups](preprints/note-1aa0574277fcea08/note.en.md) · [PDF](preprints/note-1aa0574277fcea08/paper.pdf)

- [Exact Recovery of 32-Byte Words in BIP 340](preprints/note-d86beb2c01f1141f/note.en.md) · [PDF](preprints/note-d86beb2c01f1141f/paper.pdf)

- [Reading the Public Key Before Lifting in BIP 340](preprints/note-d08e2f013fb4fa29/note.en.md) · [PDF](preprints/note-d08e2f013fb4fa29/paper.pdf)

- [BIP 340 — Preserving Partial Reads and the Challenge Residue](preprints/note-c119e55e27e362e4/note.en.md) · [PDF](preprints/note-c119e55e27e362e4/paper.pdf)

- [Presence of Spent Outputs After Two Bitcoin Cache Lookups](preprints/note-894a26e4c23e83ea/note.en.md) · [PDF](preprints/note-894a26e4c23e83ea/paper.pdf)

- [Preservation of Cached Outputs in the Taproot Signature Message](preprints/note-79b00109b8579876/note.en.md) · [PDF](preprints/note-79b00109b8579876/paper.pdf)

- [Preserving Values and Rejections When Decoding BIP 340 Signatures](preprints/note-08ba56835a63cdd2/note.en.md) · [PDF](preprints/note-08ba56835a63cdd2/paper.pdf)

- [Taproot under ANYONECANPAY: Conditions for Agreement Between a Cache and a Data Provider](preprints/note-c0c7045fbf345b13/note.en.md) · [PDF](preprints/note-c0c7045fbf345b13/paper.pdf)

- [Eight-Byte Bitcoin Amounts and Monetary Validity](preprints/note-242db7ef174601ec/note.en.md) · [PDF](preprints/note-242db7ef174601ec/paper.pdf)

- [Taproot and ANYONECANPAY — When Do Identical Messages Imply Identical Data?](preprints/note-47be0cef69dafad1/note.en.md) · [PDF](preprints/note-47be0cef69dafad1/paper.pdf)

- [Taproot and ANYONECANPAY — Exact Conditions for Constructing the Signature Message](preprints/note-c436ad77b57fce9b/note.en.md) · [PDF](preprints/note-c436ad77b57fce9b/paper.pdf)

- [Exact Length of the Taproot Key-Path Signature Message](preprints/note-46e86f8783172a86/note.en.md) · [PDF](preprints/note-46e86f8783172a86/paper.pdf)

- [Canonical Encoding of Taproot Annex Lengths](preprints/note-cd5599ea7ea64821/note.en.md) · [PDF](preprints/note-cd5599ea7ea64821/paper.pdf)

- [Serializing the Length of a Taproot Annex](preprints/note-eab3a853f5d8f4c0/note.en.md) · [PDF](preprints/note-eab3a853f5d8f4c0/paper.pdf)

- [Taproot — Fidelity of the Input Index in the Signature Message](preprints/note-47380f7842e18eb5/note.en.md) · [PDF](preprints/note-47380f7842e18eb5/paper.pdf)

- [BIP 340 — When Is the x-Coordinate Sufficient to Recover a Point?](preprints/note-c018ff6be3de1dba/note.en.md) · [PDF](preprints/note-c018ff6be3de1dba/paper.pdf)

- [BIP 340 — Signature Correctness Before Self-Verification](preprints/note-9550a1dc0733fe83/note.en.md) · [PDF](preprints/note-9550a1dc0733fe83/paper.pdf)

- [Separation of Tagged Hash Inputs in Bitcoin](preprints/note-e2587a0b2c798901/note.en.md) · [PDF](preprints/note-e2587a0b2c798901/paper.pdf)

- [Does Future Chain Stability Imply Simultaneous Agreement?](preprints/note-f99bf66978ab79ec/note.en.md) · [PDF](preprints/note-f99bf66978ab79ec/paper.pdf)

- [Prefix Stability Under Simultaneous Reads](preprints/note-ff77bb96024e36a6/note.en.md) · [PDF](preprints/note-ff77bb96024e36a6/paper.pdf)

- [Removing the Last Blocks and Preserving the Prefix of a Chain](preprints/note-f95bc88be9d2fde3/note.en.md) · [PDF](preprints/note-f95bc88be9d2fde3/paper.pdf)

- [Temporal Provenance of Honest Chains and the Common Prefix Property](preprints/note-bb14b65274b1dc10/note.en.md) · [PDF](preprints/note-bb14b65274b1dc10/paper.pdf)

- [Temporal Coverage and Prefix Stability in a Blockchain Model](preprints/note-9244db78f0a7afc8/note.en.md) · [PDF](preprints/note-9244db78f0a7afc8/paper.pdf)

- [Common Prefix and Preservation of the Genesis Block](preprints/note-eb9313aa61069ffe/note.en.md) · [PDF](preprints/note-eb9313aa61069ffe/paper.pdf)

- [Stability of Bitcoin Confirmations over a Finite Horizon](preprints/note-47083a21bb23e5fa/note.en.md) · [PDF](preprints/note-47083a21bb23e5fa/paper.pdf)

- [The Maximum of Bernoulli Random Variables and the Probability of a Union](preprints/note-e0352545be7edafd/note.en.md) · [PDF](preprints/note-e0352545be7edafd/paper.pdf)
