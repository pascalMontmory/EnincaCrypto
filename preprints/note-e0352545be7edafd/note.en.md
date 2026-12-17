# The Maximum of Bernoulli Random Variables and the Probability of a Union

## Assumptions and Result

Let $m \geq 1$ be an integer and let $p_1,\ldots,p_m \in [0,1]$. We consider all joint distributions of Bernoulli random variables $X_1,\ldots,X_m$ satisfying $\mathbb{P}(X_i=1)=p_i$. No independence assumption is imposed.

The attainable values of the expected maximum form precisely the interval

$$\left[\max_{1\leq i\leq m}p_i,\;\min\left(1,\sum_{i=1}^{m}p_i\right)\right].$$

Every value in this interval is attained by a distribution supported on at most $m+2$ binary vectors. This bound on the support size is sufficient, with no claim of minimality.

## Analytical Proof

Let $A_i=\{X_i=1\}$. For any binary vector, the maximum of its coordinates equals one if and only if their sum is at least one. Consequently,

$$\mathbb{E}\left[\max_i X_i\right]=\mathbb{P}\left(\bigcup_{i=1}^{m}A_i\right)=\mathbb{P}\left(\sum_{i=1}^{m}X_i\geq 1\right).$$

The union contains each of the events $A_i$. Its probability is therefore at least $\max_i p_i$. Boole’s inequality and the normalization of probabilities yield the upper bound $\min(1,\sum_i p_i)$.

To prove the converse, fix a value $t$ in the stated interval. If $t=0$, all marginal probabilities vanish, and a unit point mass at the zero vector suffices. Henceforth, assume that $t>0$.

Let $s_0=0$ and $s_i=\sum_{j=1}^{i}p_j$. On the circle of circumference $t$, represented by $[0,t)$, project, modulo $t$, the successive intervals $[s_{i-1},s_i)$. Their images are the sets

$$A_i=\{u\in[0,t)\mid \exists k\in\mathbb{Z}_{\geq 0},\;s_{i-1}\leq u+kt<s_i\}.$$

Each interval has length $p_i\leq t$. Projection preserves this length, including when the interval wraps around the origin of the circle. Since $s_m\geq t$, the successive intervals cover all of $[0,t)$ before projection. The union of their images therefore has length exactly $t$.

## Construction of a Finitely Supported Distribution

Define $r_i=s_i-t\lfloor s_i/t\rfloor$. Arrange the distinct elements of $\{0,t,r_1,\ldots,r_m\}$ in increasing order as $0=b_0<b_1<\cdots<b_n=t$. The indicator functions of the sets $A_i$ are constant on each interval $[b_j,b_{j+1})$.

Associate with each interval the vector $v_j=(\mathbf{1}_{A_i}(b_j))_{i=1}^{m}$ and the mass $b_{j+1}-b_j$. Assign an additional mass $1-t$ to the zero vector. After combining the masses assigned to identical vectors, the resulting distribution is given by

$$w(x)=(1-t)\mathbf{1}_{\{x=0\}}+\sum_{j:v_j=x}(b_{j+1}-b_j).$$

The masses are nonnegative and sum to $1-t+t=1$. For each coordinate $i$, the sum of the masses corresponding to $x_i=1$ equals the length of $A_i$, hence $p_i$. Since the sets cover the circle, each $v_j$ has at least one coordinate equal to one. The expected maximum is therefore $t$.

The partition consists of at most $m+1$ intervals. Including the additional zero vector, the support contains at most $m+2$ points. The construction accommodates real-valued marginal probabilities, including zero and one.

## Attribution of the Upper Bound

Padmanabhan, Ahipasaoglu, Ramachandra, and Natarajan define the class of joint distributions with prescribed marginals in [*Extremal Probability Bounds in Combinatorial Optimization*, arXiv:2109.01591v1, pp. 1–2](https://arxiv.org/pdf/2109.01591v1#page=1). They explicitly distinguish this optimization problem from computation under the product distribution.

For binary random variables, every admissible distribution determines the masses $w(x)=\mathbb{P}(X=x)$ on $\{0,1\}^m$. Conversely, nonnegative masses summing to one with marginal probabilities $p_i$ define such a distribution. The probability that coordinate $i$ equals zero is automatically $1-p_i$. This correspondence is bijective, even for degenerate marginals.

In [§ 2.2, p. 8](https://arxiv.org/pdf/2109.01591v1#page=8), the authors explicitly give the sharp bound

$$S(1,1)=\min\left(\sum_{i=1}^{m}p_i,1\right).$$

In their [equation (2.6), p. 9](https://arxiv.org/pdf/2109.01591v1#page=9), setting $r=1$ forces zero to be the only admissible index in the minimization. The denominator then equals one, and ordering the marginal probabilities preserves their sum. This yields exactly the upper endpoint of the interval established here.

This upper endpoint is therefore a known result. The cited passages are insufficient to establish historical priority for the complete characterization, the circular construction, or the bound on the support size.

## Importance of Dependence and the Threshold

Take $m=2$ and $p_1=p_2=1/2$. A distribution assigning mass $1/2$ to each of the vectors $(1,0)$ and $(0,1)$ makes the union a certain event. Under independence, the probability of the union is $1-(1-1/2)^2=3/4$. The coupling supported on $(0,0)$ and $(1,1)$ yields the value $1/2$.

These three distributions have the same marginals. They illustrate why the dependence structure affects the probability of the union. For the first coupling, replacing the threshold $\sum_i X_i\geq 1$ with the strict threshold $\sum_i X_i>1$ would also change the probability from one to zero.

## Scope of Formal Verification

The existing Lean theorems concerning the decomposition of a weighted mean, an upper bound on that mean in terms of a threshold, and an example with fixed tail mass apply to a given distribution.

In particular, for a finite family of nonnegative real weights and costs with weights summing to one, if the mass $a$ of costs strictly greater than $q$ satisfies $a\leq\delta$, their weighted contribution $R$ satisfies $R\leq aB$, and $q\leq B$, the formally proved bound is

$$\sum_i w_i c_i\leq q+\delta(B-q).$$

The characterization of the attainable values of the expected maximum and the construction of the circular witness are established here by the analytical proof. Their certification in Lean remains an open task. Compiling the existing theorems does not certify this construction.

## Limitations for Bitcoin Consensus

On a common probability space of protocol executions and over a finite horizon of $m$ observations, let $F_i$ denote a failure of the common prefix property at observation $i$. If only pointwise upper bounds $\mathbb{P}(F_i)\leq\varepsilon_i$ are available, then

$$\mathbb{P}\left(\bigcup_{i=1}^{m}F_i\right)\leq\min\left(1,\sum_{i=1}^{m}\varepsilon_i\right).$$

This inequality requires no independence assumption. In general, the pointwise upper bounds determine neither the exact failure probabilities nor the dependence structures realizable in an execution of the protocol. Sharpness over all abstract couplings therefore does not guarantee that this bound is attainable in Bitcoin.

A comparison with [Nakamoto, *Bitcoin: A Peer-to-Peer Electronic Cash System*, §§ 4 and 11](https://bitcoin.org/bitcoin.pdf) and [Garay, Kiayias, and Leonardos, *The Bitcoin Backbone Protocol: Analysis and Applications*, EUROCRYPT 2015](https://doi.org/10.1007/978-3-662-46803-6_10) requires specifying network synchrony, honest computational power, block production parameters, the time horizon, and the order of quantifiers.

Agreement among honest observers at a fixed round, simultaneous agreement over several rounds, and persistence of a transaction from one round to the next are distinct properties. In particular, it remains to be verified whether the common prefix theorem already covers all observations under consideration simultaneously. A further application of the union bound might then be unnecessary. This note establishes no additional guarantee of finality or security for Bitcoin consensus.
