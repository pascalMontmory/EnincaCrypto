# Temporal Coverage and Prefix Stability in a Blockchain Model

## 1. Problem and Motivation

The stability of confirmations in a blockchain depends on the preservation of sufficiently old blocks as honest participants continue to operate. One mathematical formulation requires the chain obtained by removing the most recent blocks to remain a prefix of subsequently observed honest chains.

In their analysis of the Bitcoin and Prism protocols, Li and Guo introduce a good event associated with an interval of rounds. Under the assumptions of their model, their Theorem 22 establishes a permanence property from a given time boundary onward.

The question studied here concerns multiple time boundaries. Under what conditions does a single good event simultaneously imply the events required for each of the observations under consideration?

We establish an exact characterization of this coverage for abstract families of events. We then derive a conditional simultaneous prefix preservation property. The proof distinguishes temporal constraints, depth thresholds, and individual permanence assumptions.

## 2. Definition of the Events

Let $\Omega$ be a set of outcomes. To each pair of natural numbers $(u,v)$ assign an elementary event $E(u,v)\subseteq\Omega$. Neither a probability law nor an independence assumption is required.

For $1\leq s<r$, define the good event by

$$
G_E[s,r]=\bigcap_{1\leq u\leq s}\bigcap_{v\geq r}E(u,v).
$$

This event requires all elementary events associated with intervals containing $[s,r]$ to occur. Rightward extensions have no upper bound.

This expression is a reindexing of Definition 11, equation (73), in Li and Guo, p. 12. In the notation of this note, their construction takes the following form, where $m$ and $n$ are natural numbers.

$$
G_E[s,r]=\bigcap_{0\leq m<s}\bigcap_{n\geq 0}E(s-m,r+n).
$$

The two expressions coincide. The substitutions $u=s-m$ and $v=r+n$ yield $1\leq u\leq s$ and $r\leq v$. Conversely, the substitutions $m=s-u$ and $n=v-r$ yield $0\leq m<s$ and $n\geq 0$. The index constraints ensure that the subtractions are valid in the natural numbers.

## 3. Simultaneous Coverage Theorem

Let $\Omega$ be a nonempty set and let $I$ be an arbitrary index set. Fix natural numbers $a,b$ such that $1\leq a<b$. For each $i\in I$, choose natural numbers $s_i,r_i$ such that $1\leq s_i<r_i$.

**Theorem.** The following two properties are equivalent.

**First property.** For every family of elementary events $E$ on $\Omega$, the following inclusion holds.

$$
G_E[a,b]\subseteq\bigcap_{i\in I}G_E[s_i,r_i].
$$

**Second property.** For each index $i\in I$, the interval endpoints satisfy the following inequalities.

$$
s_i\leq a<b\leq r_i.
$$

The first property quantifies over all functions assigning a subset of $\Omega$ to each pair of natural numbers. This universal quantification is part of the property being characterized.

Thus, a common event uniformly implies all individual events if and only if each individual interval contains the common interval $[a,b]$. No finiteness assumption on $I$ is required.

## 4. Analytical Proof

### 4.1. Sufficiency

Suppose that $s_i\leq a$ and $b\leq r_i$ for every $i\in I$. Fix a family $E$ and an outcome $w\in G_E[a,b]$.

For an arbitrary index $i$, consider two natural numbers $u,v$ satisfying $1\leq u\leq s_i$ and $r_i\leq v$. The assumptions separately yield

$$
1\leq u\leq s_i\leq a.
$$

$$
b\leq r_i\leq v.
$$

The pair $(u,v)$ therefore occurs in the intersection defining $G_E[a,b]$. It follows that $w\in E(u,v)$.

Since this argument applies to every pair occurring in the definition of $G_E[s_i,r_i]$, we obtain $w\in G_E[s_i,r_i]$.

Since the index $i$ was arbitrary, we conclude that

$$
w\in\bigcap_{i\in I}G_E[s_i,r_i].
$$

This implication remains valid when $\Omega$ is empty.

### 4.2. Necessity

Suppose that the simultaneous inclusion holds for every family $E$. Arguing by contradiction, suppose that there exists an index $j\in I$ such that $a<s_j$ or $r_j<b$.

Choose an outcome $w\in\Omega$, which is possible by assumption. Construct a family of events with exactly one empty member.

$$
E(u,v)=\begin{cases}
\varnothing & (u,v)=(s_j,r_j)\\
\Omega & (u,v)\neq(s_j,r_j)
\end{cases}
$$

The pair $(s_j,r_j)$ does not simultaneously satisfy the constraints $s_j\leq a$ and $b\leq r_j$. It therefore does not occur among the pairs in the intersection defining $G_E[a,b]$. Every event in this intersection is equal to $\Omega$.

We thus obtain

$$
G_E[a,b]=\Omega.
$$

However, the pair $(s_j,r_j)$ occurs in the definition of $G_E[s_j,r_j]$, since $1\leq s_j$. One of the terms in this intersection is empty. Consequently,

$$
G_E[s_j,r_j]=\varnothing.
$$

The outcome $w$ therefore belongs to the common event and does not belong to the individual event indexed by $j$. This contradiction establishes the necessity of both inequalities for each index.

### 4.3. Independence of the Two Conditions

Both temporal conditions are necessary for the universal inclusion. Let $\Omega$ be a singleton and choose the common interval $[2,5]$.

For the individual interval $[3,6]$, the condition $5\leq 6$ holds, whereas $3\leq 2$ is false. Set $E(3,6)=\varnothing$ and let all other events be equal to $\Omega$. The common event is then equal to $\Omega$, whereas $G_E[3,6]=\varnothing$.

For the individual interval $[1,4]$, the condition $1\leq 2$ holds, whereas $5\leq 4$ is false. This time, set $E(1,4)=\varnothing$ and let all other events be equal to $\Omega$. The common event is again equal to $\Omega$, whereas $G_E[1,4]=\varnothing$.

The first example isolates the necessity of the condition on the left endpoint. The second isolates the necessity of the condition on the right endpoint.

### 4.4. Boundary Cases and Scope of the Quantifiers

When $I=\varnothing$, the intersection of the individual events is equal to $\Omega$. The inclusion and the coverage conditions then both hold, even if $\Omega$ is empty.

When $\Omega=\varnothing$, all events are empty. The inclusion holds automatically, even if an individual interval does not contain $[a,b]$. The nonemptiness of $\Omega$ is therefore used in the proof of necessity.

Finally, for a fixed family such that $E(u,v)=\Omega$ for every pair, all inclusions hold regardless of the intervals. The necessity established here applies precisely to the universal inclusion over all families $E$. It does not necessarily characterize the events that can arise in a particular protocol.

## 5. Conditional Application to Prefix Preservation

Represent a chain as a finite list of blocks. For a chain $c$ of length $|c|$ and a natural number $k$, let $P_k(c)$ denote the list consisting of its first $\max(|c|-k,0)$ blocks.

A list $x$ is a prefix of a list $y$ if the initial elements of $y$, taken in order and in a number equal to the length of $x$, form exactly $x$. The empty list is a prefix of every list.

Consider two abstract predicates. The predicate $A(w,t,c)$ expresses the adoption of chain $c$ by an honest participant during round $t$ of execution $w$. The predicate $L(w,u,d)$ expresses the reading of an honest chain $d$ at time boundary $u$ of that same execution.

A pair of observations is admissible for index $i$ when both predicates $A(w,t,c)$ and $L(w,u,d)$ hold and the observation times satisfy

$$
t<r_i\leq u.
$$

The boundary $r_i$ occurs after round $r_i-1$. This convention includes the case $t=r_i-1$ and $u=r_i$. It excludes adoption during round $r_i$ and a reading at boundary $r_i-1$. It follows the timing convention described by Li and Guo on p. 6, after equation (6).

### 5.1. Individual Assumptions

Let $q$ be a real number. For each index $i\in I$, fix a natural number $k_i$ representing the depth. Retain the interval validity and coverage assumptions and suppose that each depth satisfies

$$
k_i\geq 2q(r_i-s_i).
$$

Depths count blocks. The differences $r_i-s_i$ count rounds. The numerical comparison is performed in the real numbers without intermediate rounding.

**Individual permanence assumption.** For each index $i$ satisfying the validity and depth conditions, assume that every outcome $w\in G_E[s_i,r_i]$ and every pair of observations admissible for that index have the following property. The list $P_{k_i}(c)$ is a prefix of $d$.

This individual property is an explicit assumption of the composition argument. Establishing it in a consensus model requires a separate proof.

### 5.2. Simultaneous Permanence Corollary

**Corollary.** Under the preceding assumptions, for every outcome $w\in G_E[a,b]$, every index $i\in I$, and every pair of observations admissible for that index, the list $P_{k_i}(c)$ is a prefix of $d$.

**Analytical proof.** Fix $w\in G_E[a,b]$. The sufficiency direction of the coverage theorem gives, for each index $i$,

$$
w\in G_E[s_i,r_i].
$$

The depth condition then allows us to apply the individual assumption to that same outcome $w$. The prefix property follows for all admissible observations associated with the index under consideration. Since the argument applies to every index, the conclusion holds simultaneously.

Keeping the same outcome throughout these applications is essential. It allows observations from a single execution to be compared. The family of elementary events $E$ is also common to all indices.

### 5.3. Finite Family and Common Depth

For a family of $n$ intervals and a common natural number depth $K$, the corollary applies by setting $k_i=K$ for each index.

For each natural number $i<n$, the individual condition must be retained.

$$
K\geq 2q(r_i-s_i).
$$

When $n=0$, the index set is empty and the conclusion holds vacuously. When $n>0$, the prefix property at depth $K$ holds for every admissible observation under the same common event.

Temporal coverage therefore leaves the depth threshold for each interval to be verified separately.

## 6. Formal Theorems Verified in Lean

The formalization distinguishes the reindexing of events, the universal characterization of coverage, and the composition of individual prefix properties.

Seven theorems have been checked. They establish, respectively, the equivalence of the two indexing schemes, the construction of a separating family, the coverage equivalence on a nonempty space, the two independent counterexamples, the empty-family case, and conditional prefix preservation.

The formal proof of sufficiency uses the monotonicity of the good event with respect to interval inclusion and the Mathlib lemma `Set.subset_iInter_iff`. The latter allows individual inclusions to be combined into an inclusion in the indexed intersection.

The specialization to finite families with a common depth is an instance of the general statement. It retains each individual depth condition and also covers the empty family.

The checked axiomatic dependencies are limited to `propext`, `Classical.choice`, and `Quot.sound`.

The formal composition theorem takes individual permanence as one of its assumptions. It establishes that these individual implications can be applied simultaneously under the common event when the coverage and depth conditions hold. Proving individual permanence within the protocol remains outside the scope of this theorem.

## 7. Limitations of the Transfer to Bitcoin Consensus

The coverage theorem is a set-theoretic result. It involves no distribution over executions, no assumptions about participants' computational power, and no synchrony assumption. The separating families used in the proof of necessity are abstract constructions. Whether they can arise from the random processes of a consensus protocol remains unestablished.

The model of Li and Guo includes synchrony assumptions, an adversarial fraction $\beta<1/2$, and the condition $q\leq\xi/6$ given by equation (10), p. 7. In the formal composition presented here, $q$ is a free real parameter. Its correspondence with the block production parameter of the published model remains to be justified.

Theorem 22 of Li and Guo already covers the future observations under consideration for a fixed starting point under their good event. The additional question addressed here concerns the possibility of sharing a common event across multiple starting points.

Lemma 12, equation (74), of Li and Guo provides a probability bound in their model. This bound remains outside the scope of the present result. Set-theoretic coverage alone provides no estimate of the probability of permanence. Applying that bound requires identifying the corresponding events, parameters, and probability law.

The representation of short chains also requires particular attention. The convention published on p. 16 retains the genesis block, whereas the removal operation formalized on lists yields the empty list when $k\geq |c|$. An exact correspondence requires explicitly addressing this difference and justifying the presence of a common genesis block.

Finally, the adoption and reading predicates do not guarantee the existence of admissible observations. Their realization by honest protocol states, the representation of long chains, and the treatment of the initial time boundary remain to be established.

These limitations preclude any conclusion of absolute finality, any general certification of Bitcoin consensus, or any empirical extrapolation from the corollary alone.

## 8. Conclusion

On a nonempty outcome space, a common good event universally implies all individual events if and only if each individual interval contains the common interval.

This characterization allows individual permanence guarantees to be composed within a single execution. It distinguishes three mathematical obligations that must remain explicit in any application to consensus, namely interval coverage, satisfaction of the depth thresholds, and validity of the individual permanence implications.

The established contribution concerns the first obligation and the conditional composition of all three. The full transfer to actual protocol observations remains open.

## References

1. Jing Li and Dongning Guo, [*On Analysis of the Bitcoin and Prism Backbone Protocols*](https://arxiv.org/pdf/1907.05016v2), arXiv:1907.05016v2, October 20, 2019. See p. 6, Definitions 1 and 2 and the convention following (6), p. 7, equation (10), p. 12, Definition 11 (73) and Lemma 12 (74), p. 16, the convention for short chains, p. 17, Definition 19 and Theorem 22, and p. 18, the continuation of the proof.

2. The Mathlib Community, [*Mathlib, Data.Set.Lattice*](https://github.com/leanprover-community/mathlib4/blob/b5eba595428809e96f3ed113bc7ba776c5f801ac/Mathlib/Data/Set/Lattice.lean#L268), lemma `Set.subset_iInter_iff`, line 268. This lemma characterizes inclusion in an indexed intersection in terms of inclusion in each of its members.
