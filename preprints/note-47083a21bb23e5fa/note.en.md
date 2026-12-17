# Stability of Bitcoin Confirmations over a Finite Horizon

Will a transaction observed in a sufficiently deep block retain its position in subsequent observations? Answering this question requires distinguishing three properties. Observers may agree in a given round, chains may preserve their prefixes across rounds, and transactions may retain their positions in the ledger.

This note establishes the relationships among these properties in an abstract model of finitely many observations. It then examines the conditions required to apply published guarantees concerning Bitcoin consensus.

## 1. Assumptions and Definitions

Fix three natural numbers $k$, $H$ and $N$, representing the depth under consideration, the number of rounds and the number of observers, respectively. Each observation associates a finite chain of blocks with an observer and a round. We distinguish honest observations and, among them, those that result in a report.

For a chain $C$ of length $L$, let $P_k(C)$ denote the chain obtained by removing its last $k$ blocks. Its length is $L-k$ when $L>k$ and zero otherwise. Write $C\preceq D$ to indicate that $C$ is a prefix of $D$.

Agreement within a round requires that, for every pair of honest chains $C$ and $D$ observed in that round, both of the following relations hold simultaneously.

$$P_k(C)\preceq D,\qquad P_k(D)\preceq C.$$

The ordered prefix property requires that, for every honest chain $C$ observed in round $r$ and every honest chain $D$ observed in round $s$ such that $r\leq s$, the following relation hold.

$$P_k(C)\preceq D.$$

To define local persistence, fix a deterministic function that assigns an ordered list of transactions to each block. Block and transaction indices start at zero. Whenever two honest observations result in reports, every sufficiently deep transaction in the first must appear at the same position in the second, provided that the second observation occurs in the same or a later round.

For a block with valid index $a$ in a chain of length $L$, the distance from the end is $L-1-a$. A depth strictly greater than $k$ therefore corresponds to the condition

$$a+k+1<L.$$

When $a+k+1=L$, the block survives the removal of the last $k$ blocks, but its distance from the end is exactly $k$. The local persistence condition does not apply to this block.

## 2. From the Ordered Prefix Property to Persistence

Two theorems verified in Lean establish that the ordered prefix property implies both agreement in every round and local persistence for any fixed deterministic readout function.

To prove the first implication, take $r=s$ in the definition of the ordered prefix property. Interchanging the two observers yields the two prefix relations required for agreement in that round.

To prove the second implication, consider a transaction at position $b$ within a block of index $a$ satisfying $a+k+1<L$. This inequality implies $a<L-k$. The block therefore belongs to the retained prefix. Since this prefix is also a prefix of the later chain, the block at index $a$ is identical in both chains. The readout function assigns the same list of transactions to that block. The transaction at position $b$ thus retains its position $(a,b)$.

A counterexample verified in Lean shows that the converse fails even when agreement and local persistence both hold. Take $k=1$, two rounds and a single honest observer who always reports the observed chain. Consider the successive observations

$$C=[0,0,0],\qquad D=[0,1,1].$$

Each block $z$ contains the single transaction $z$. Agreement holds in every round because there is only one observer. Only the first block lies at a distance strictly greater than $1$ from the end. It remains unchanged, ensuring local persistence.

However, $P_1(C)=[0,0]$, whereas the first two blocks of $D$ are $[0,1]$. The ordered prefix property fails.

This counterexample concerns abstract observations. Whether such a transition can occur in a valid execution of the Bitcoin protocol remains to be established.

## 3. From a Pointwise Guarantee to a Simultaneous Guarantee

Let $F_r$ be the event that agreement among honest observers fails in round $r$. Suppose that all observations are defined on a common space of executions equipped with a normalized outer measure $M$. For each round $r$, assume that $M(F_r)\leq e_r$.

Let $F$ denote the event that agreement fails in at least one round, and let $S$ denote the sum of the individual bounds.

$$F=\bigcup_{0\leq r<H}F_r,\qquad S=\sum_{0\leq r<H}e_r.$$

For $H=0$, the union is empty and the sum is zero.

The formal finite union theorem gives

$$M(F)\leq\min(1,S).$$

The proof uses finite subadditivity, which bounds the outer measure of the union by the sum of the outer measures of the events $F_r$. The individual assumptions bound this sum by $S$. Monotonicity and normalization also yield the bound $1$. No independence assumption is required.

When all individual bounds are bounded above by a common value $e$, we obtain $M(F)\leq\min(1,He)$. Interpreting these expressions as probabilities requires a common probability law and a proof that the relevant events are measurable.

An exact calculation verified in Lean illustrates the potential loss. On a space with two equally likely outcomes, consider the two complementary singleton events. Their individual probabilities are $1/2$, and the probability of their union is $1$. A pointwise bound may therefore cease to hold when several guarantees are required simultaneously.

Even if agreement holds simultaneously in every round, the counterexample in Section 2 shows that preserving prefixes across rounds requires additional justification.

## 4. When a Common Event Suffices

Suppose that an event $G$ guarantees the ordered prefix property for all selected honest observations in a single execution. Let $A$ denote agreement in every round and $P$ denote local persistence. Let $B$ be the event that at least one of these two properties fails.

The formal theorem concerning a common event establishes the bound

$$M(B)\leq M(G^c).$$

Indeed, by Section 2, every execution in $G$ satisfies both $A$ and $P$. Hence

$$G\subseteq A\cap P,\qquad B=(A\cap P)^c\subseteq G^c.$$

Monotonicity of the outer measure yields the stated bound.

This implication preserves the failure bound associated with an event that already covers all required observations. Applying this reasoning to a protocol still requires identifying such an event and proving that it indeed guarantees the desired ordered prefix property.

## 5. Scope of the Results of Garay, Kiayias and Leonardos

In [The Bitcoin Backbone Protocol: Analysis and Applications, EUROCRYPT 2015](https://doi.org/10.1007/978-3-662-46803-6_10), Garay, Kiayias and Leonardos study a synchronous model with a random oracle. Definition 2, p. 297, specifies the common prefix property. Theorem 1, p. 300, considers the set of honest parties in a fixed round.

The model comprises $n$ parties, of which $t$ may be corrupted, with $q$ queries per round and a success probability of $p$ per query. The authors’ parameters satisfy the relations

$$\alpha=pq(n-t),\qquad \beta=pqt,$$

$$\gamma=\alpha-\alpha^2,\qquad f=\alpha+\beta.$$

The relevant assumptions include the following conditions, given on pp. 298 and 300.

$$f<1,\qquad 0<\delta<1,\qquad \lambda\geq1,$$

$$\gamma\geq(1+\delta)\lambda\beta,\qquad \lambda^2-f\lambda-1\geq0.$$

The security analysis also requires the total running time to be polynomial in the security parameter $\kappa$, as specified on p. 296. A finite horizon alone does not ensure that this condition holds.

Writing $Q$ for the total number of queries, one must retain the assumption concerning distinct oracle inputs and the exceptional term associated with nonces, bounded above by $Q^2 2^{-\kappa}$ in the applicable analysis.

The published Theorem 1 states a failure bound that decreases exponentially in $\delta^3k$ under the model assumptions. It already covers every pair of honest parties in the round under consideration.

Given a common execution law and bounds applicable to the selected rounds, Section 3 provides an upper bound on the probability that simultaneous agreement over the horizon fails. No additional factor accounting for the number of pairs of honest parties is required.

This analytical consequence leaves the preservation of prefixes across rounds unresolved. A numerical security assessment would additionally require justification of the constants in the exponential bound and their uniformity over the domain under consideration.

Definition 5 and Lemma 5, p. 303, address transaction persistence directly. A transaction reported at a distance strictly greater than $k$ must be returned at the same position by every honest party from the round in question onward, including at the subsequent reads specified in the definition.

The lemma states that the probability of a persistence failure decreases exponentially in $\delta^3k$. Future readouts are already covered by this property. Restricting it to a finite horizon therefore provides no justification for summing again over these readouts.

Local persistence as defined in Section 1 assumes two reports. If the second report is absent, the implication holds without guaranteeing that a read request received a response.

Establishing correspondence with the published property still requires proving that every admissible request produces a valid readout and that the readout preserves the exact order of transactions within each block. The ledger representation and readout rules are described in Algorithm 4, p. 297, and Section 5.1, pp. 301–303.

## 6. A Common Event for Multiple Observations in Li and Guo

In their [paper, version 2, arXiv:1907.05016](https://arxiv.org/abs/1907.05016v2), Li and Guo study a synchronous model with stationary binomial block production and temporal independence. Computing power is either equal across participants or divided into equal units. The parameters in this paper have their own distinct meanings.

Pages 5–7, equations (1)–(5) and (10), together with p. 9, equation (39), give, in particular, the following relations.

$$\beta=\frac{t}{n}<\frac12,\qquad 0<p<1,$$

$$q=1-(1-p)^{n-t},\qquad \xi=\frac{1-2\beta}{1-\beta},$$

$$q\leq\frac{\xi}{6},\qquad \eta=\frac{\xi^2q}{180}.$$

For two positive integers $s$ and $r$ such that $s<r$, Definition 11, equation (73), p. 12, introduces an event $G[s,r]$. This event requires that all events $E[u,v]$ in the published definition occur whenever $1\leq u\leq s$ and $v\geq r$.

The reindexing can be justified analytically. The offsets in the published definition are integers $m$ and $n$ satisfying $0\leq m<s$ and $n\geq0$. Setting $u=s-m$ and $v=r+n$ yields exactly the preceding indices. Conversely, every admissible pair gives $m=s-u$ and $n=v-r$. Thus,

$$G[s,r]=\bigcap_{1\leq u\leq s}\ \bigcap_{v\geq r} E[u,v].$$

The index $v$ remains unbounded above even when only finitely many observations are selected.

Lemma 12, equation (74), pp. 12–13, gives the published bound

$$\Pr(G[s,r])>1-5\eta^{-2}e^{-\eta(r-s)}.$$

Definitions 19 and 20 and Theorem 22, pp. 16–18, establish a prefix preservation property on $G[s,r]$ when $k\geq2q(r-s)$, for an honest chain adopted no later than the end of round $r-1$. The future observations covered by this theorem fall under the same event.

The timing convention on pp. 5–6 is important when applying this result. At boundary $r$, the completed rounds extend through $r-1$. An observation made after processing round $i$ therefore corresponds to boundary $r=i+1$. At boundary $r=1$, no positive integer $s$ satisfies $s<r$.

Another difference concerns chains of length at most $k$. Li and Guo retain the genesis block, p. 16. In the formal model presented here, removing the blocks yields the empty list. The empty list is a prefix of every list. The corresponding formal result therefore provides no guarantee that the genesis blocks are identical.

### 6.1. Event Inclusion

The theorem verified in Lean concerns two intervals $[s,r]$ and $[a,b]$ satisfying

$$1\leq s\leq a<b\leq r.$$

Under these assumptions, we have

$$G[a,b]\subseteq G[s,r].$$

To prove this, observe that every index $u$ between $1$ and $s$ also lies between $1$ and $a$. Every index $v$ greater than or equal to $r$ is also greater than or equal to $b$. All conditions imposed by $G[s,r]$ are therefore among those imposed by $G[a,b]$.

### 6.2. Analytical Consequence for a Family of Starting Points

Consider a family of intervals $[s_i,r_i]$ that all contain a common interval $[a,b]$ of strictly positive length. Suppose that the following conditions hold for each starting point $i$.

$$1\leq s_i\leq a<b\leq r_i,\qquad k\geq2q(r_i-s_i).$$

The preceding inclusion shows that $G[a,b]$ implies all events $G[s_i,r_i]$ simultaneously. Under the remaining assumptions of Theorem 22, each corresponding individual conclusion then holds on this same event.

If these conclusions indeed cover all required observations, the failure event $F$ for their conjunction satisfies

$$\Pr(F)<5\eta^{-2}e^{-\eta(b-a)}.$$

To establish this analytical consequence, observe that each individual conclusion holds on $G[a,b]$. Their conjunction therefore holds on that event. Every failure belongs to the complement of this common event. Applying Lemma 12 to $[a,b]$ then gives

$$\Pr(F)\leq1-\Pr(G[a,b])<5\eta^{-2}e^{-\eta(b-a)}.$$

This deduction introduces no additional factor accounting for the number of starting points or future observations thus covered. It remains conditional on verifying the individual assumptions and establishing the correspondence between the observations and the conclusions of the published theorem.

The depth threshold must be checked for each interval. A depth satisfying only $k\geq2q(b-a)$ may be insufficient when some intervals are longer. Shifted intervals of equal length may also have no common interval of positive length. In that case, this argument provides no single guarantee for the entire family.

It remains to verify that adoption and read times correspond to the formalized observations, particularly when two observers are considered at the same time index.

## 7. Scope of Formal Verification

The eight results verified in Lean concern block removal in short chains, the two implications of the ordered prefix property, the counterexample separating the properties, the union bound over rounds, the bound derived from a common event, the inclusion relation between interval-defined events and the exact calculation for the two-outcome probabilistic counterexample.

The reindexing of equation (73) and the derivation of a common bound for multiple starting points are analytical arguments in this note. The formally verified event inclusion supplies one step in this reasoning.

The probabilistic proofs in the cited publications are external results. Applying them to the observations of the abstract model still requires justification of the execution law, event measurability, depth conventions, read times, response validity and coverage of every admissible starting point.

When $H=0$ or $N=0$, some universally quantified properties hold vacuously. When the chain is too short or a report is missing, local persistence may likewise hold without any sufficiently deep transaction actually having been returned.

The extended version of the paper by Garay, Kiayias and Leonardos dated 11 June 2020 is excluded from this analysis because the copy under consideration could not be authenticated.

## Conclusion

A guarantee obtained separately for each round may require summing failure probabilities. A common event that already implies all the desired properties allows its own failure bound to be retained. The appropriate argument depends on the quantifiers in the statement and on which observations are actually covered.

For Bitcoin confirmations, the formal results establish precise implications among abstract properties. Full correspondence with protocol readouts has yet to be established in this analysis. These results imply neither absolute transaction finality nor certification of the security of the deployed Bitcoin network.

## References

1. Satoshi Nakamoto, [Bitcoin: A Peer-to-Peer Electronic Cash System](https://bitcoin.org/bitcoin.pdf), 2008, Sections 4 and 11. Background on proof of work and confirmation calculations.

2. Juan Garay, Aggelos Kiayias and Nikos Leonardos, [The Bitcoin Backbone Protocol: Analysis and Applications](https://doi.org/10.1007/978-3-662-46803-6_10), EUROCRYPT 2015, pp. 281–310. Passages used on pp. 292, 296–298 and 300–304, Algorithm 4, Definition 2, Theorem 1, Definition 5 and Lemma 5.

3. Li and Guo, [arXiv:1907.05016v2, full text](https://arxiv.org/pdf/1907.05016v2), pp. 5–7, 9, 12–13 and 16–18, equations (1)–(5), (10), (39), (73) and (74), Definition 11, Lemma 12, Definitions 19–20 and Theorem 22.
