# Prefix Stability Under Simultaneous Reads

Does a common-prefix guarantee covering all strictly later observations suffice to ensure agreement between two honest miners at the same instant? In the finite deterministic model studied here, the answer is negative. An additional exact rereading condition nevertheless allows us to recover this agreement before the final observation.

## Research Question and Scientific Context

The stability of confirmations in Bitcoin depends in part on how the chains observed by honest miners are compared after the most recent blocks have been removed. Including the initial observation time in this comparison constitutes a separate mathematical obligation.

In their analysis of the Bitcoin and Prism protocols, Li and Guo define permanence starting at round $r$. Their Theorem 22 considers integers $1\le s<r$, a depth $k\ge 2q(r-s)$, and the event $G[s,r]$. The first-disagreement argument in their proof selects a round $r_2>r$ and invokes round $r_2-1$. This difference in quantification motivates a separate investigation of the simultaneous case [1, pp. 16–18, Definition 19 and Theorem 22].

## Assumptions and Notation

We fix a finite execution with $N$ miners and $H$ transitions. The observation times, called boundaries, are the integers $1\le r\le H+1$. Honest miners share a common genesis block, and their honesty status remains constant. At the first boundary, their chains consist solely of the genesis block. At each transition, they either adopt a chain or retain their previous chain. No block production law is imposed.

Let $L_r$ denote the set of full chains observed by honest miners at boundary $r$. For a chain $C$ of length $|C|$ and a natural number $k$ specifying the depth, let $P_k(C)$ denote the prefix consisting of the first $\max(|C|-k,0)$ blocks. The relation $A\preceq B$ means that $A$ is a prefix of $B$.

When $|C|\le k$, this convention yields the empty list. Li and Guo retain the genesis block in this case [1, p. 16]. Given a common genesis block, both conventions yield the same answer to the question of whether the resulting prefix is a prefix of a full honest chain. The resulting lists may nevertheless differ.

## Three Comparison Properties

All temporal quantifiers range over the admissible boundaries of the fixed execution.

The strict property $S_k$ requires the prefix obtained from each observed chain to be a prefix of every honest chain observed strictly later.

$$
S_k\iff\forall r,u,\quad r<u\Rightarrow\forall C\in L_r,\ \forall D\in L_u,\quad P_k(C)\preceq D.
$$

The simultaneous property $A_k(r)$ concerns all ordered pairs of chains observed at the same boundary.

$$
A_k(r)\iff\forall C,D\in L_r,\quad P_k(C)\preceq D.
$$

The inclusive property $I_k$ also allows the observation times to coincide.

$$
I_k\iff\forall r,u,\quad r\le u\Rightarrow\forall C\in L_r,\ \forall D\in L_u,\quad P_k(C)\preceq D.
$$

## Counterexample at an Interior Boundary

Let $H=2$, $N=2$, and $k=1$. Both miners are honest, and the genesis block is $0$. Let $C_r^{(0)}$ and $C_r^{(1)}$ denote the respective chains of miners $0$ and $1$ at boundary $r$.

At the first boundary, both miners hold only the genesis block.

$$
C_1^{(0)}=[0],\qquad C_1^{(1)}=[0].
$$

At the second boundary, miner $0$ has just adopted the longer chain. Miner $1$ retains its initial chain.

$$
C_2^{(0)}=[0,1,2],\qquad C_2^{(1)}=[0].
$$

At the third boundary, miner $1$ has also adopted the longer chain. Miner $0$ has retained its chain.

$$
C_3^{(0)}=[0,1,2],\qquad C_3^{(1)}=[0,1,2].
$$

This execution satisfies the initialization and transition conditions. Each individual chain evolves solely by extension.

### Analytical Proof

For comparisons from boundary $1$ to boundaries $2$ and $3$, removing the last block of the initial chain yields the empty list, which is a prefix of every chain.

For comparisons from boundary $2$ to boundary $3$, the two possible prefixes are $[0,1]$ and the empty list. Both are prefixes of $[0,1,2]$, the chain held by each miner at the third boundary. The property $S_1$ therefore holds.

At boundary $2$, choose $C=[0,1,2]$ as the source and $D=[0]$ as the target. We obtain

$$
P_1(C)=[0,1].
$$

If this prefix were a prefix of $D$, its length would be less than or equal to that of $D$. This would require $2\le 1$, which is impossible. Hence,

$$
S_1\land\neg A_1(2).
$$

The failure occurs before the final boundary, even though both miners provide a subsequent observation. Chain growth by extension alone therefore does not suffice to establish the desired implication.

## Comparison with an Earlier Adoption

The same separation persists when the source is defined by its adoption history. Suppose that an honest miner adopted a chain $C$ at a transition $t<r$. This chain is then observed at boundary $t+1$. For any target observation at a boundary $u>r$, we have

$$
t+1\le r<u.
$$

Applying the strict property at boundaries $t+1$ and $u$ yields the required comparison, even if the adopted chain has since been replaced. When the source consists solely of the genesis block, the comparison follows directly from the common genesis assumption.

In the counterexample, the longer chain was adopted at $t=1$. Its comparison with the shorter chain at $r=u=2$ is therefore admissible under the historical formulation. It fails for the same reason involving chain lengths. The adoption history of the source does not suffice to restore the simultaneous comparison.

## A Sufficient Condition Based on Exact Rereading

At a boundary $r$, introduce the property $R(r)$ requiring every observed target chain to be observed again unchanged at a later boundary in the same execution.

$$
R(r)\iff\forall D\in L_r,\ \exists v,\quad r<v\le H+1\land D\in L_v.
$$

The time $v$ and the miner providing this subsequent observation may depend on $D$. No particular miner is required to retain the chain continuously.

### Proposition

For every natural number $k$ specifying the depth and every admissible boundary $r$,

$$
S_k\land R(r)\Rightarrow A_k(r).
$$

### Analytical Proof

Let $C,D\in L_r$. By $R(r)$, there exists a boundary $v>r$ at which exactly the same chain $D$ is observed. Applying $S_k$ to the source $C$ observed at $r$ and the target $D$ observed at $v$ yields $P_k(C)\preceq D$. This conclusion applies to the original target because the list observed again is identical to it.

The same argument applies to a previously adopted source. We retain its original adoption time and shift only the target observation. The exact rereading condition is sufficient. This proof does not establish its necessity.

## The Final Boundary

At boundary $H+1$, no strictly later observation is possible. The condition $R(H+1)$ therefore holds exactly when there are no honest miners.

Now assume $S_k$ and exact rereading at every boundary $1\le r<H+1$. Under these assumptions, we have the equivalence

$$
I_k\iff A_k(H+1).
$$

### Analytical Proof

The inclusive property immediately implies the simultaneous comparison at the final boundary. Conversely, pairs satisfying $r<u$ are covered by $S_k$. Pairs satisfying $r=u<H+1$ are covered by the exact rereading proposition. The only remaining case is $r=u=H+1$, which is precisely the case covered by the terminal assumption.

To show that this last assumption does not follow from the others, truncate the counterexample after its first transition. We then have $H=1$. The chain $[0]$ observed at the first boundary is observed again at the second boundary by the second miner. All strict comparisons and all interior rereading conditions hold. Nevertheless, the simultaneous comparison fails at the second boundary.

If $H=0$, the initial boundary is also the final boundary. If $N=0$, there are no honest observations, and the universal comparison properties hold vacuously.

## Results Formally Proved in Lean

The ten formalized theorems establish the comparison results in the finite model described above. The proof of the interior counterexample includes verification of the transitions, all strict comparisons, the existence of subsequent observations, and the failure of the simultaneous comparison. It also covers the formulation based on adoption history.

The general results establish the transfer through exact rereading, its historical variant, the characterization of rereading at the final boundary, and the equivalence between the inclusive property and the terminal comparison under the stated assumptions. A truncated execution establishes the independence of this last obligation.

The correspondence between executions of the finite model and executions of the published protocol remains to be established. It is outside the scope of the formally proved conclusions.

## Supplementary Analytical Argument Based on Equal Chain Lengths

Lemma 13 of Li and Guo requires honest chains to have equal lengths within the same round in their model [1, p. 13]. At the second boundary of the counterexample, the respective lengths are $3$ and $1$. A direct correspondence between these observations and those of the published model therefore excludes this execution.

This observation permits a further analytical deduction. Assume $S_k$, two chains $C,D\in L_r$ of equal length, and the existence of an honest chain $E\in L_v$ at a boundary $v>r$. The strict property separately yields

$$
P_k(C)\preceq E.
$$

$$
P_k(D)\preceq E.
$$

Since $|C|=|D|$, the two truncated prefixes have equal lengths. Two prefixes of equal length of the same list are equal. It follows that

$$
P_k(C)=P_k(D)\preceq D.
$$

If these assumptions hold for all honest chains at an interior boundary, they establish the simultaneous comparison at that boundary without requiring exact rereading of every target.

This deduction is analytical. It falls outside the scope of the ten Lean theorems examined here. It requires an actual subsequent observation and leaves the question of the final boundary unresolved.

## Scope and Limitations

The counterexample refutes a deterministic implication in a finite model that permits transitions without a block production law. It refutes neither Theorem 22 of Li and Guo nor the security of Bitcoin consensus.

Transferring the result to the published model still requires establishing the correspondence between observation times, chains, synchrony and block production assumptions, depth, and the probabilistic event under consideration. Equality of chain lengths provides additional information relevant to this comparison.

These results yield no estimate of the probability of a chain reorganization, no guarantee of absolute finality, and no validation of a Bitcoin implementation.

## Reference

[1] Jing Li and Dongning Guo, On Analysis of the Bitcoin and Prism Backbone Protocols, [arXiv:1907.05016v2](https://arxiv.org/pdf/1907.05016v2), 22 October 2019. See [Lemma 13, p. 13](https://arxiv.org/pdf/1907.05016v2#page=13), the [truncation convention, p. 16](https://arxiv.org/pdf/1907.05016v2#page=16), [Definition 19 and Theorem 22, p. 17](https://arxiv.org/pdf/1907.05016v2#page=17), and the [continuation of the proof and Figure 5, p. 18](https://arxiv.org/pdf/1907.05016v2#page=18).
