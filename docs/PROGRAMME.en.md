# Research programme

[Français](PROGRAMME.md) · **English** · [Studies and proofs](programs/enincacrypto/README.en.md)

[Bitcoin research framework](BITCOIN.en.md) · [Verification history](REVUE.en.md)

## Bitcoin consensus

When does a block seen by one honest participant remain at the same position in another participant’s chain? The [confirmation study](../preprints/note-47083a21bb23e5fa/note.en.md) separates guarantees at one round from guarantees over time. The [consensus notes](../preprints/README.md#bitcoin--consensus) explain the assumptions needed to compare chains. The [Lean results on simultaneous observations](CATALOGUE.en.md#simultaneous-10) examine when a guarantee across distinct rounds extends to the same round.

## Computational costs

[EC-05](programs/enincacrypto/EC-05.en.md) studies how a change of distribution affects mean cost. Its analytical proof awaits Lean formalisation.

The [proof guide](../preprints/uniform-thresholds-and-mean-cost/proof-guide.md) connects nine Lean theorems to the four sections of the note. The initiatives below are research questions.

## Studies EC-01 to EC-04

### [EC-01 · Uniformity over a fixed finite family](programs/enincacrypto/EC-01.en.md)

Show that if each predicate $P(i,n)$ in a fixed finite family eventually holds, one threshold works for all indices. Apply the result to strict real cost bounds and include the empty family.

### [EC-02 · Varying families and supplied thresholds](programs/enincacrypto/EC-02.en.md)

Identify a sufficient condition for varying finite sets. Test the converse when the supplied thresholds need not be minimal. This builds on the quantifier distinction in EC-01.

### [EC-03 · Quantiles and mean cost](programs/enincacrypto/EC-03.en.md)

Bound the mean of a nonnegative finite cost distribution using a quantile and a bound on the contribution of the tail. Separate tail mass from tail cost, including masses zero and one.

### [EC-04 · Uniform control of tails](programs/enincacrypto/EC-04.en.md)

Use EC-03 to characterize uniform convergence of the means to zero by truncating the costs. Specify the order of quantifiers over cutoffs, sizes and laws. The result is restricted to finite laws.

## Further questions

- **EC-I1.** How does the rank depend on the family? Finiteness at every rank does not provide a fixed set.
- **EC-I2.** What happens on zero-weight outcomes? The maximum may differ from the essential supremum.
- **EC-I3.** Which uniform bound on the remainder permits a change in the order of limits? Pointwise convergence alone is insufficient.
