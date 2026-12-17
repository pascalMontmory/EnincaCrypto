# Research programme

[Français](PROGRAMME.md) · **English**

The programme studies the mathematical foundations and long-term security of Bitcoin. See the [Bitcoin research framework](BITCOIN.en.md) and [analytical note EC-05](programs/enincacrypto/EC-05.en.md) on total variation. Lean formalization remains pending.

The [proof guide](../preprints/uniform-thresholds-and-mean-cost/proof-guide.md) connects nine Lean theorems to the four sections of the note. The initiatives below are research questions.

## Studies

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
