# EnincaCrypto

[Français](README.md) · **English**

The programme studies the mathematical foundations and long-term security of Bitcoin. See the [Bitcoin research framework](docs/BITCOIN.en.md) and [analytical note EC-05](docs/programs/enincacrypto/EC-05.en.md) on total variation. Lean formalization remains pending.

**When does a cost bound for each input hold uniformly across a family?** EnincaCrypto studies this question with Lean 4. The results address abstract costs and finite probability distributions. They establish no running time for a concrete cryptographic algorithm.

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

The [catalogue](docs/CATALOGUE.en.md) lists 57 theorems, including 44 historical results, four [uniformity results](lean/EnincaCrypto/Uniformity.lean) and the nine above. The [historical timestamps](evidence/README.md) cover the original 44 only.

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

## Reproduce

With Git, Python 3.11 and Elan installed, run the following from the repository root.

```sh
python3 scripts/check_evidence.py
(cd lean && lake exe cache get)
python3 scripts/verify.py
```

[Verification report](verification/latest.json) · [Axiom audit](verification/axioms.txt) · [Credits](ATTRIBUTION.md#sources-and-attribution) · [Licensing](LICENSING.md)

## Research notes

- [Removing the Last Blocks and Preserving the Prefix of a Chain](preprints/note-f95bc88be9d2fde3/note.en.md) · [PDF](preprints/note-f95bc88be9d2fde3/paper.pdf)

- [Temporal Provenance of Honest Chains and the Common Prefix Property](preprints/note-bb14b65274b1dc10/note.en.md) · [PDF](preprints/note-bb14b65274b1dc10/paper.pdf)

- [Temporal Coverage and Prefix Stability in a Blockchain Model](preprints/note-9244db78f0a7afc8/note.en.md) · [PDF](preprints/note-9244db78f0a7afc8/paper.pdf)

- [Common Prefix and Preservation of the Genesis Block](preprints/note-eb9313aa61069ffe/note.en.md) · [PDF](preprints/note-eb9313aa61069ffe/paper.pdf)

- [Stability of Bitcoin Confirmations over a Finite Horizon](preprints/note-47083a21bb23e5fa/note.en.md) · [PDF](preprints/note-47083a21bb23e5fa/paper.pdf)

- [The Maximum of Bernoulli Random Variables and the Probability of a Union](preprints/note-e0352545be7edafd/note.en.md) · [PDF](preprints/note-e0352545be7edafd/paper.pdf)
