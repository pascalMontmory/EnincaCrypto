# Does an expected cost bound control the worst case?

[Français](MEAN-WORST.md) · **English**

**The mean alone is insufficient without control of the probability of maximal outcomes.** Two outcomes of strictly positive probability suffice to show this. The seven results below concern finite sums and real sequences.

## MW-01 · An exact separation

Fix $R>1$. The following distribution has mean cost one.

| Outcome | Probability | Cost |
|---|---|---|
| 0 | $1/R$ | $R$ |
| 1 | $1-1/R$ | $0$ |

[rare_pair](../lean/ECDLP/MeanWorst.lean#L68) checks positivity, normalization, maximum cost and mean. For $p>0$ and a real scale $s_n\to+\infty$, set $R_n=\exp(p s_n)$. These weights define a distribution whenever $s_n>0$, hence eventually. [separation](../lean/ECDLP/MeanWorst.lean#L87) gives the mean an upper rate of zero while the maximum has exact rate $p$. The maximum therefore has no upper rate of zero.

## MW-02 · An exact condition for all costs

For a finite set $S$ of natural numbers, let $E_w(c)=\sum_{i\in S}w_ic_i$ with $w_i\ge0$. The probabilistic interpretation requires the weights to sum to one. Under that normalization [mean_le_cap](../lean/ECDLP/MeanWorst.lean#L14) shows that $c_i\le M$ everywhere implies $E_w(c)\le M$.

Conversely, for $K\ge0$, [uniform_factor_iff](../lean/ECDLP/MeanWorst.lean#L29) gives the following equivalence even without normalization.

$$
\left(\forall c\ge0,\ \forall i\in S,\ c_i\le K E_w(c)\right)
\iff \left(\forall i\in S,\ K w_i\ge1\right).
$$

For necessity, concentrate cost on a single index. For sufficiency, each contribution is bounded by the sum. Quantifying over **all costs** is essential. For a fixed distribution on a nonempty finite set with positive weights, the best uniform factor is the reciprocal of the smallest weight. A single zero weight rules out any finite factor when that outcome counts toward the maximum.

## MW-03 · What the mean controls

For $A\subseteq S$, nonnegative weights and costs, and $c_i\ge M$ on $A$, [event_bound](../lean/ECDLP/MeanWorst.lean#L21) gives the finite form of Markov's inequality.

$$
M\sum_{i\in A}w_i\le E_w(c).
$$

The next two results allow sets, weights and costs to vary with $n$. The sign and inclusion conditions hold eventually. Suppose the mean has [upper rate](TRANSFER.en.md) $p$ on the scale $s_n\to+\infty$, with natural logarithms.

- [tail_decay](../lean/ECDLP/MeanWorst.lean#L104). If costs on $A_n$ are at least $\exp(qs_n)$, then for every $0<d<q-p$, the mass of $A_n$ is eventually strictly below $\exp(-ds_n)<1$. The rank can depend on $d$. Zero mass is allowed. This result gives no maximum bound.
- [peak_rate](../lean/ECDLP/MeanWorst.lean#L48). If costs on $A_n$ are at least $m_n>0$ and $k_n\sum_{i\in A_n}w_{ni}\ge1$ with $k_n$ of upper rate $r$, then $m_n$ has upper rate $p+r$. Taking all maximizers as $A_n$ transfers this bound to the worst case under the same assumptions, including eventual positivity of the maximum and sufficient mass at the peak.

## MW-04 · Sources and limits

The [abstract of Eike Kiltz's preprint v1, p. 1](https://hexagonmath.org/pdf/2612.03048v1#page=1), consulted on 16 December 2026, distinguishes a deterministic worst-case guarantee with order information from expected time and per-run space bounds in its absence. The quantifiers differ. [Zhang's guide](TRANSFER.en.md#ct-06--documentary-review) discusses a deterministic bound.

The finite law concerns outcomes for one fixed input. It does not model an average over inputs or an unbounded sequence of draws. No mass assumption for these algorithms was proved here. No external proof was compiled here. The mean and Markov inequalities are classical. No mathematical priority is claimed.
