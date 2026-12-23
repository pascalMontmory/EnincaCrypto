# Confirmation Depth and Dispersion of Chain Lengths

When several honest participants simultaneously observe chains of different lengths, how many recent blocks must be removed from each chain for the retained portion to be a prefix of every other chain? The minimum depth is exactly the difference between the maximum chain length and the length of the longest common prefix. A temporal guarantee at depth $k$, together with a common subsequent honest observation, yields an upper bound on this depth in terms of the dispersion of chain lengths. Two counterexamples clarify the role of the assumptions. These results concern a deterministic model of chain observations.

## Setting and Assumptions

Fix an execution and a time boundary $r$. Let $\mathcal C_r$ be the nonempty finite family of all chains read by honest participants at this boundary. Repeated observations have no effect. All chains begin with the same genesis block, which is included in their length.

Write $A\preceq B$ when $A$ is a prefix of $B$. For a natural number $h$, let $T_h(C)$ denote the prefix obtained by removing the last $h$ blocks from $C$. If $h$ equals or exceeds the chain length, the result is the empty chain. All subtraction on natural numbers is truncated at zero.

$$|T_h(C)|=|C|-h$$

The simultaneous property at depth $h$ applies to all ordered pairs of current observations. Only the source chain is shortened. The target chain remains intact.

$$S_r(h)\iff\forall A,B\in\mathcal C_r,\quad T_h(A)\preceq B$$

Let $m$ and $M$ denote the minimum and maximum chain lengths in the family.

$$m=\min_{C\in\mathcal C_r}|C|$$

$$M=\max_{C\in\mathcal C_r}|C|$$

Let $L$ denote the length of the longest common prefix.

$$L=\max\{|P|\mid\forall C\in\mathcal C_r,\ P\preceq C\}$$

The dispersion of chain lengths is $\Delta=M-m$. We define the minimum simultaneous depth independently of the formula to be proved.

$$K_{\mathrm{sim}}=\min\{h\in\mathbb N\mid S_r(h)\}$$

## Exact Result

For every natural number $h$, the simultaneous property admits the following characterization.

$$S_r(h)\iff M-h\leq L$$

The minimum depth then decomposes into two terms.

$$K_{\mathrm{sim}}=M-L=\Delta+(m-L)$$

The first term measures the difference between the extreme chain lengths. The second measures the length of the portion of a shortest chain extending beyond the common prefix. Even when all chains have the same length, this second term can be strictly positive.

## Analytical Proof

Since the family is finite and nonempty, its minimum and maximum chain lengths are attained. The empty prefix is common to all chains, and every common prefix has length at most $m$. A common prefix of maximum length $L$ therefore exists. The common genesis block also implies

$$1\leq L\leq m\leq M.$$

Suppose that $S_r(h)$ holds and choose a chain $A$ of length $M$. Its prefix $T_h(A)$ is common to all chains in the family. Its length $M-h$ is therefore less than or equal to $L$.

Conversely, suppose that $M-h\leq L$. Let $P$ be a common prefix of length $L$. For every source chain $A$, both $T_h(A)$ and $P$ are prefixes of $A$. The length of $T_h(A)$ does not exceed that of $P$. Comparing prefixes of the same chain therefore gives $T_h(A)\preceq P$. By transitivity, $T_h(A)$ is a prefix of every target chain $B$.

Depth $M$ suffices because every shortened source chain is then empty. Hence the minimum exists. In natural number arithmetic, the condition $M-h\leq L$ is equivalent to $M-L\leq h$. The minimum is therefore $M-L$. Since $L\leq m\leq M$, the stated decomposition follows.

## Bound Under a Temporal Guarantee

Fix a natural number $k$. Suppose that, within the same execution, the following relation holds for every honest observation $A$ at a boundary $s$ and every honest observation $B$ at a boundary $t>s$.

$$T_k(A)\preceq B$$

Suppose further that there is at least one honest observation $D$ at a boundary $u>r$. This observation serves as a common target for all source chains observed at $r$.

Under these assumptions, the length of the common prefix satisfies

$$m-k\leq L.$$

The minimum simultaneous depth then satisfies

$$\Delta\leq K_{\mathrm{sim}}\leq\Delta+\min(k,m)\leq\Delta+k.$$

To prove this, choose a source chain $A_0$ of minimum length $m$. For each source chain $A$ observed at boundary $r$, the chains $T_k(A_0)$ and $T_k(A)$ are prefixes of the same chain $D$. Monotonicity of natural number subtraction gives

$$|T_k(A_0)|=m-k\leq |A|-k=|T_k(A)|.$$

Comparing prefixes of $D$ shows that $T_k(A_0)$ is a prefix of $T_k(A)$ and hence of $A$. It is therefore common to the entire family. Its length yields the bound $m-k\leq L$.

It follows that $m-L\leq k$. Since $m-L\leq m$, we also obtain

$$m-L\leq\min(k,m).$$

The exact decomposition of $K_{\mathrm{sim}}$ yields the stated inequalities. Taking the minimum with $m$ accounts for cases in which the temporal depth exceeds the length of a shortest chain.

## Boundary Cases

When $\Delta=0$, the bound gives $K_{\mathrm{sim}}\leq k$. Under the temporal guarantee and given a common subsequent observation, the simultaneous property therefore holds at depth $k$. There is no need to assume that every current chain will later be observed again in exactly the same form.

When $k\geq M$, every shortened source chain is empty. The simultaneous property then holds independently of any temporal guarantee.

When the family contains only one distinct chain, we have $L=m=M$ and $K_{\mathrm{sim}}=0$.

At depth zero, the simultaneous property requires every complete chain to be a prefix of every other chain. Considering both orders of each pair forces all chains to be equal.

The empty family is excluded. At a terminal boundary, the exact formula remains valid for every nonempty family. The conditional bound requires a strictly later observation, which may be unavailable at such a boundary.

## Two Counterexamples

### An Interior Boundary Where Dispersion Matters

Consider two honest participants and three successive boundaries. Let $g$ denote the genesis block and choose two distinct blocks $a$ and $b$. At the first boundary, both participants read the chain $(g)$. At the second, they read $(g,a)$ and $(g,b,c)$, respectively. At the third, both read $(g,b,c)$.

The strict temporal guarantee holds at depth $k=1$. Shortening the initial chains yields the empty chain. At the intermediate boundary, the retained prefixes are $(g)$ and $(g,b)$. Both are prefixes of the subsequent chain.

At this intermediate boundary, the parameters are

$$M=3,\quad m=2,\quad L=1,\quad\Delta=1.$$

The exact formula gives

$$K_{\mathrm{sim}}=2=k+\Delta.$$

The simultaneous property fails at depth $1$ because $(g,b)$ is not a prefix of $(g,a)$. The upper bound is attained. The chain $(g,a)$ never reappears. This example rules out a general guarantee at unchanged depth when chain lengths differ.

### A Terminal Boundary Without a Subsequent Observation

Consider two boundaries and two distinct blocks $a$ and $b$. Both participants initially read $(g)$ and then read $(g,a)$ and $(g,b)$, respectively, at the final boundary.

The strict temporal guarantee holds at depth $k=0$ because the initial chain is a prefix of both final chains. At the final boundary, however, the parameters are

$$M=m=2,\quad L=1,\quad\Delta=0.$$

It follows that

$$K_{\mathrm{sim}}=1>k.$$

No subsequent observation provides a common target within which the final prefixes can be compared. Equal chain lengths and the strict temporal guarantee are therefore insufficient to establish the simultaneous property at the final boundary.

## Formal Theorems in Lean

The formalization represents honest observations within an execution using a finite set of participants. It distinguishes the simultaneous property, the temporal guarantee between strictly ordered boundaries, and the exact recurrence of chains.

Ten theorems formalize the derivation. The first four establish the existence of the extrema, the characterization at every depth, the identification and decomposition of the minimum, and the full conditional bound. The minimality property is defined independently of the formula proved.

Three further theorems address zero dispersion, shortening to the empty chain, and the case in which only one distinct chain is observed. The final three compute the extrema of the example families and verify the two abstract executions that delimit the scope of the bound.

The theorem concerning chains shortened to the empty chain depends only on `propext`. The other nine depend on `propext`, `Classical.choice`, and `Quot.sound`.

The extrema are characterized by their mathematical properties, and their existence is proved. The formalization does not certify an executable algorithm for computing confirmations.

## Scope for Bitcoin Consensus

The distinction between a strict temporal guarantee and a simultaneous guarantee matters when interpreting the results of Li and Guo. Their Lemma 13 relies on assumptions of common visibility and adoption of a longest chain. Their Definition 19 includes the initial boundary $r$, whereas the proof of Theorem 22 introduces a first disagreement strictly after that boundary.

Applying their proof directly to the simultaneous property still requires establishing the correspondence between the historical adoption of a chain and its current observation, then justifying coverage of the initial boundary under the published assumptions. The conditional bound proved here specifies what a strictly temporal guarantee entails when chain lengths differ.

The result is deterministic. It provides no estimate of the probability of a chain reorganization, no model of block propagation, and no universal confirmation depth. A conclusion valid at a fixed boundary is insufficient to establish a uniform guarantee over an entire time horizon.

Any comparison with a probabilistic consensus model must specify the synchrony assumptions, honest computational power, block production parameters, time horizon, and order of quantification over observations.

Block validity, block production, block propagation, and actual chain selection remain outside the formalization. The two counterexamples are executions of the abstract model. Whether they can occur under the Bitcoin protocol remains unestablished.

## References

Li and Guo, [analysis of Nakamoto consensus, version 2](https://arxiv.org/pdf/1907.05016v2), Lemma 13 on p. 13, conventions for short chains on p. 16, Definition 19 and Theorem 22 on p. 17, continuation of the proof and Figure 5 on p. 18.

Garay, Kiayias, and Leonardos, [The Bitcoin Backbone Protocol: Analysis and Applications](https://doi.org/10.1007/978-3-662-46803-6_10), EUROCRYPT 2015, Theorem 1, for the probabilistic common-prefix framework.

Satoshi Nakamoto, [Bitcoin: A Peer-to-Peer Electronic Cash System](https://bitcoin.org/bitcoin.pdf), Sections 4 and 11, for proof of work and the probabilistic analysis of confirmations.

Mathlib, [extrema of finite sets, lines 1525–1555](https://github.com/leanprover-community/mathlib4/blob/b5eba595428809e96f3ed113bc7ba776c5f801ac/Mathlib/Data/Finset/Lattice.lean#L1525-L1555) and [properties of list prefixes, line 297](https://github.com/leanprover-community/mathlib4/blob/b5eba595428809e96f3ed113bc7ba776c5f801ac/Mathlib/Data/List/Infix.lean#L297).

Batteries, *Data.List.Lemmas*, lines 845 and 2268, for list properties and the comparison of list prefixes.
