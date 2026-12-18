# Bitcoin · Assumptions and guarantees

[Français](BITCOIN.md) · **English** · [Research graphs](GRAPHES.en.md)

**A citation alone cannot transfer a security guarantee. The transfer requires justification.** Each study starts from a Bitcoin mechanism and distinguishes its specification, the published theorem and the assumptions that need checking.

## Reading the graph

[Footnote 2 of BIP 340](https://bips.dev/340/#footnotes) distinguishes the $(e,s)$ representation in the cited proofs from the variant encoding $(x(R),s)$. Applying an unforgeability guarantee requires checking the security game, input domain and assumptions of the reduction. The graph records a pending check. This implies neither a vulnerability nor an open problem in the literature.

```mermaid
graph TD
  A["BIP 340"] -->|cites| B["Kiltz, Masny and Pan, 2016"]
  A --> C["Signature encoding"]
  B --> D["Conditional theorem"]
  C --> E["EC-C01 · Justify the transfer"]
  D --> E
```

## Seven areas of defensive research

| Area | Subject | Check |
|---|---|---|
| EC-B01 | X-only keys | When does decoding recover the initial point given the parity convention? |
| EC-B02 | Computational hardness | Which premises of the [published proof](https://eprint.iacr.org/2016/191) are assumed in the chosen model? |
| EC-B03 | Schnorr signatures | Separate verification correctness from unforgeability. |
| EC-B04 | Tagged hashing | Distinguish input separation from output properties. |
| EC-B05 | Probabilistic consensus | Compare the time horizons and synchrony of the [common prefix model](https://doi.org/10.1007/978-3-662-46803-6_10) with the intended guarantees. |
| EC-B06 | Post-quantum transition | Document a transition rule before comparing it with [FIPS 204](https://csrc.nist.gov/pubs/fips/204/final). Indirect relevance. |
| EC-B07 | Formal verification | Compare message construction in [BIP 341](https://bips.dev/341/) with the verification preconditions in BIP 340. |

A proposal must specify the problem, its direct Bitcoin connection, verifiable references, a documented limitation, a falsifiable contribution and a feasible proof strategy. The research areas imply no claim of novelty.

## Results and limitations

The [first four studies](PROGRAMME.en.md) include nine Lean theorems. [EC-05](programs/enincacrypto/EC-05.en.md) gives an analytical proof about stability of means. Its scope remains mathematical. The limitations under study concern total variation alone, sharp constants, moments, the passage to maxima, dimension and applicability to real costs. None of these studies establishes a transfer to Bitcoin.
