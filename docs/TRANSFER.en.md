# From charged cost to observed cost

[Français](TRANSFER.md) · **English**

When does an arithmetic cost bound also apply to machine steps? These sufficient conditions leave implementation-specific assumptions to be checked separately.

## CT-01 · Scale and upper rate

For real sequences indexed by natural numbers, use a common scale $s_n\to+\infty$. The [Upper](../lean/ECDLP/CostTransfer.lean#L12) definition requires eventual strict positivity of $f_n$ and

$$
\forall r>p,\quad \frac{\log f_n}{s_n}<r
\quad\text{eventually, with the threshold allowed to depend on }r.
$$

The logarithm is natural. Scale divergence is a separate assumption used only where required. For eventually positive cost [of_limit](../lean/ECDLP/CostTransfer.lean#L17) passes from limit $p$ to the upper bound. [dominated](../lean/ECDLP/CostTransfer.lean#L22) transfers it to an eventually positive cost eventually bounded by the first one.

## CT-02 · Composition rules

Suppose $f,g$ have upper rates $p,q$ respectively.

| Operation | Guaranteed upper rate | Proof |
|---|---|---|
| $f_ng_n$ | $p+q$ | [product](../lean/ECDLP/CostTransfer.lean#L28) |
| $f_n+g_n$ | $\max(p,q)$ | [sum](../lean/ECDLP/CostTransfer.lean#L38) |
| Strictly positive constant | $0$ | [constant](../lean/ECDLP/CostTransfer.lean#L62) |
| Natural ceiling of $f_n$ | $\max(p,0)$ | [ceil_bound](../lean/ECDLP/CostTransfer.lean#L66) |

The ceiling result concerns rounding the cost itself. It does not justify rounding an internal parameter before exponentiation.

## CT-03 · Conditional transfer on finite traces

For each size $n$, take a natural length $L_n$. Each row $i<L_n$ carries a charge $a_{ni}$ and step count $t_{ni}$. Assume that eventually **all** rows and the total satisfy

$$
t_{ni}\le g_n a_{ni},\qquad
M_n\le\sum_{i<L_n}t_{ni}+B_n.
$$

If the sum of charges, uniform factor $g_n$ and overhead $B_n$ have upper rates $p,q,b$ respectively, then for eventually positive total cost [trace_bound](../lean/ECDLP/CostTransfer.lean#L72) gives

$$
\mathrm{Upper}(s,M,\max(q+p,b)).
$$

Thus if $q=0$ and $b\le p$, the upper rate $p$ transfers to the total cost. The individual rows are real and their signs are unrestricted in Lean. Physical step counts require valid accounting. Totals entering Upper must eventually be positive. Zero overhead can be bounded by one, yielding $b=0$.

## CT-04 · Equality of limits

For eventually positive costs $F_n,M_n$ with $\log F_n/s_n\to p$, [same_rate_iff](../lean/ECDLP/CostTransfer.lean#L101) proves

$$
\frac{\log M_n}{s_n}\to p\quad\Longleftrightarrow\quad
\frac{\log(M_n/F_n)}{s_n}\to0.
$$

## CT-05 · Exact counterexamples

[exp_rate](../lean/ECDLP/CostTransfer.lean#L84) gives the exact rate $r$ for $\exp(r s_n)$ for any real $r$. For $p>0$,

- [strict_majorant](../lean/ECDLP/CostTransfer.lean#L90) shows that $1\le\exp(p s_n)$ eventually while the constant cost one has a rate that does not converge to $p$.
- [missing_overhead](../lean/ECDLP/CostTransfer.lean#L119) shows that one admits upper rate zero while $1+\exp(p s_n)$ does not. Omitting overhead can invalidate the transfer.

## CT-06 · Documentary review

The [source table dated 16 December 2026](TRANSFER.md#ct-06--revue-documentaire-du-16-décembre-2026-utc) records the guide and public descriptions reviewed. It separates the estimates in Zhang's guide, the distinction between arithmetic charges and primitive instructions in proposal 4, and the conditional claims discussed in issue 5 and proposal 6.

The external repositories were not compiled. The local code defines no machine, ECDLP execution or correspondence with external specifications. CT-01 to CT-05 are general results.
